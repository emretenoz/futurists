import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/config.dart';

/// FCM konu (topic) adları. Backend (functions/src/notifications.ts)
/// aynı adlara gönderir; değiştirirsen iki tarafta da değiştir.
abstract final class NotificationTopics {
  static const beforeMatch = 'mac-oncesi';
  static const matchStart = 'mac-basladi';
}

/// Bildirim tercihleri. Telefonda kalıcı saklanır (shared_preferences).
class NotificationPrefs {
  const NotificationPrefs({this.beforeMatch = false, this.matchStart = false});

  final bool beforeMatch; // maçtan ~15 dk önce
  final bool matchStart; // maç başladığında

  NotificationPrefs copyWith({bool? beforeMatch, bool? matchStart}) => NotificationPrefs(
        beforeMatch: beforeMatch ?? this.beforeMatch,
        matchStart: matchStart ?? this.matchStart,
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

/// main() içinde SharedPreferences yüklenip buraya verilir (override).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('main() içinde override edilmeli'),
);

/// Bir anahtarı açınca izin isteyen, konuya abone olan ve tercihi kaydeden Notifier.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  static const _kBefore = 'notif_before_match';
  static const _kStart = 'notif_match_start';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  NotificationService get _service => ref.read(notificationServiceProvider);

  @override
  NotificationPrefs build() => NotificationPrefs(
        beforeMatch: _prefs.getBool(_kBefore) ?? false,
        matchStart: _prefs.getBool(_kStart) ?? false,
      );

  /// Sonuç: true = istenen duruma geçildi; false = izin verilmedi.
  Future<bool> setBeforeMatch(bool enabled) =>
      _set(enabled, NotificationTopics.beforeMatch, _kBefore, (p) => p.copyWith(beforeMatch: enabled));

  Future<bool> setMatchStart(bool enabled) =>
      _set(enabled, NotificationTopics.matchStart, _kStart, (p) => p.copyWith(matchStart: enabled));

  Future<bool> _set(
    bool enabled,
    String topic,
    String key,
    NotificationPrefs Function(NotificationPrefs) apply,
  ) async {
    if (enabled && !await _service.requestPermission()) return false;
    await _service.setSubscribed(topic, enabled);
    await _prefs.setBool(key, enabled);
    state = apply(state);
    return true;
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);
