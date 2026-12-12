import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/config.dart';
import '../../app/prefs.dart';
import '../../data/models/game.dart';

/// FCM konu (topic) adları: tür + oyun, ör. "mac-oncesi-valorant".
/// Backend (functions/src/notifications.ts) aynı adlara gönderir;
/// değiştirirsen iki tarafta da değiştir.
abstract final class NotificationTopics {
  static const beforeMatch = 'mac-oncesi';
  static const matchStart = 'mac-basladi';

  static String of(String kind, Game game) => '$kind-${game.id}';
}

/// Bildirim tercihleri. Telefonda kalıcı saklanır (shared_preferences).
class NotificationPrefs {
  const NotificationPrefs({
    this.beforeMatch = false,
    this.matchStart = false,
    this.games = const {...Game.values},
  });

  final bool beforeMatch; // maçtan ~15 dk önce
  final bool matchStart; // maç başladığında

  /// Hangi kadroların maçları için bildirim gelsin (varsayılan: hepsi).
  final Set<Game> games;

  /// Bu tercihlerle abone olunması gereken konular.
  Set<String> get topics => {
        for (final g in games) ...[
          if (beforeMatch) NotificationTopics.of(NotificationTopics.beforeMatch, g),
          if (matchStart) NotificationTopics.of(NotificationTopics.matchStart, g),
        ],
      };

  NotificationPrefs copyWith({bool? beforeMatch, bool? matchStart, Set<Game>? games}) => NotificationPrefs(
        beforeMatch: beforeMatch ?? this.beforeMatch,
        matchStart: matchStart ?? this.matchStart,
        games: games ?? this.games,
      );
}

/// Bildirim altyapısıyla konuşan katman. Firebase kurulmadan da uygulama
/// çalışsın diye iki uygulaması var.
abstract class NotificationService {
  /// Android 13+ bildirim iznini ister. İzin verildiyse true.
  Future<bool> requestPermission();

  /// Konuya abone ol / aboneliği bırak.
  Future<void> setSubscribed(String topic, bool subscribed);
}

/// Gerçek: Firebase Cloud Messaging.
class FcmNotificationService implements NotificationService {
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<bool> requestPermission() async {
    final settings = await _fcm.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<void> setSubscribed(String topic, bool subscribed) =>
      subscribed ? _fcm.subscribeToTopic(topic) : _fcm.unsubscribeFromTopic(topic);
}

/// Firebase yokken: hiçbir şey göndermez, izni "verilmiş" sayar.
/// Böylece Ayarlar ekranı sahte veri modunda da denenebilir.
class PreviewNotificationService implements NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> setSubscribed(String topic, bool subscribed) async {}
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => kUseFirebase ? FcmNotificationService() : PreviewNotificationService(),
);

/// Bir tercihi değiştirince: gerekirse izin ister, konu aboneliklerini
/// yeni duruma göre ekler/çıkarır ve tercihi kaydeder.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  static const _kBefore = 'notif_before_match';
  static const _kStart = 'notif_match_start';
  static const _kGames = 'notif_games';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  NotificationService get _service => ref.read(notificationServiceProvider);

  @override
  NotificationPrefs build() {
    final savedGames = _prefs.getStringList(_kGames);
    return NotificationPrefs(
      beforeMatch: _prefs.getBool(_kBefore) ?? false,
      matchStart: _prefs.getBool(_kStart) ?? false,
      games: savedGames == null ? {...Game.values} : savedGames.map(Game.fromId).whereType<Game>().toSet(),
    );
  }

  /// Sonuç: true = istenen duruma geçildi; false = izin verilmedi.
  Future<bool> setBeforeMatch(bool enabled) => _apply(state.copyWith(beforeMatch: enabled), askPermission: enabled);

  Future<bool> setMatchStart(bool enabled) => _apply(state.copyWith(matchStart: enabled), askPermission: enabled);

  Future<bool> setGame(Game game, bool enabled) {
    final games = {...state.games};
    enabled ? games.add(game) : games.remove(game);
    return _apply(state.copyWith(games: games), askPermission: false);
  }

  Future<bool> _apply(NotificationPrefs next, {required bool askPermission}) async {
    if (askPermission && !await _service.requestPermission()) return false;

    final before = state.topics;
    final after = next.topics;
    for (final t in after.difference(before)) {
      await _service.setSubscribed(t, true);
    }
    for (final t in before.difference(after)) {
      await _service.setSubscribed(t, false);
    }

    await _prefs.setBool(_kBefore, next.beforeMatch);
    await _prefs.setBool(_kStart, next.matchStart);
    await _prefs.setStringList(_kGames, [for (final g in next.games) g.id]);
    state = next;
    return true;
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);
