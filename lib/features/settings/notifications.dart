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

/// Bir tercihi değiştirince ekran HEMEN güncellenir ve tercih kaydedilir;
/// FCM konu abonelikleri (ağ isteği, birkaç saniye sürebilir) arka planda
/// sırayla yapılır. Hangi konulara gerçekten abone olunduğu ayrıca saklanır;
/// bir istek başarısız olursa sonraki değişiklikte / açılışta tekrar denenir.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  static const _kBefore = 'notif_before_match';
  static const _kStart = 'notif_match_start';
  static const _kGames = 'notif_games';
  static const _kSubscribed = 'notif_subscribed_topics';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  NotificationService get _service => ref.read(notificationServiceProvider);

  Future<void> _sync = Future.value();

  /// Arka plandaki abonelik işlerinin bitmesi (testler için).
  Future<void> get pendingSync => _sync;

  @override
  NotificationPrefs build() {
    final savedGames = _prefs.getStringList(_kGames);
    final prefs = NotificationPrefs(
      beforeMatch: _prefs.getBool(_kBefore) ?? false,
      matchStart: _prefs.getBool(_kStart) ?? false,
      games: savedGames == null ? {...Game.values} : savedGames.map(Game.fromId).whereType<Game>().toSet(),
    );
    // Açılışta yarım kalmış abonelik varsa tamamla.
    _scheduleSync();
    return prefs;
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

    state = next;
    // Kayıt yerel ve hızlı; beklemeye gerek yok.
    _prefs.setBool(_kBefore, next.beforeMatch);
    _prefs.setBool(_kStart, next.matchStart);
    _prefs.setStringList(_kGames, [for (final g in next.games) g.id]);
    _scheduleSync();
    return true;
  }

  /// İşleri sıraya koyar: arka arkaya hızlı dokunuşlarda istekler karışmaz,
  /// her iş o anki en son tercihe göre çalışır.
  void _scheduleSync() {
    _sync = _sync.then((_) => _syncTopics());
  }

  Future<void> _syncTopics() async {
    final subscribed = (_prefs.getStringList(_kSubscribed) ?? const <String>[]).toSet();
    final wanted = stateOrNull?.topics ?? const <String>{};
    final toAdd = wanted.difference(subscribed);
    final toRemove = subscribed.difference(wanted);
    if (toAdd.isEmpty && toRemove.isEmpty) return;

    // İstekler paralel; biri başarısız olursa diğerleri yine kaydedilir.
    final done = {...subscribed};
    await Future.wait([
      for (final t in toAdd)
        _service.setSubscribed(t, true).then((_) => done.add(t), onError: (Object _) {}),
      for (final t in toRemove)
        _service.setSubscribed(t, false).then((_) => done.remove(t), onError: (Object _) {}),
    ]);
    await _prefs.setStringList(_kSubscribed, done.toList());
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);
