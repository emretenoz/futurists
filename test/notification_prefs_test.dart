import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futuristapp/app/prefs.dart';
import 'package:futuristapp/data/models/game.dart';
import 'package:futuristapp/features/settings/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test için sahte bildirim servisi: izni verip vermeyeceğimizi seçeriz,
/// hangi konulara abone olunduğunu kaydeder.
class FakeService implements NotificationService {
  FakeService({required this.grant});
  final bool grant;
  final topics = <String>{};

  @override
  Future<bool> requestPermission() async => grant;

  @override
  Future<void> setSubscribed(String topic, bool subscribed) async =>
      subscribed ? topics.add(topic) : topics.remove(topic);
}

/// Her abonelik isteği gecikmeli dönen servis (yavaş ağ).
class SlowService implements NotificationService {
  int calls = 0;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> setSubscribed(String topic, bool subscribed) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    calls++;
  }
}

Future<(ProviderContainer, FakeService, SharedPreferences)> setup({required bool grant}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final service = FakeService(grant: grant);
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    notificationServiceProvider.overrideWithValue(service),
  ]);
  addTearDown(c.dispose);
  return (c, service, prefs);
}

void main() {
  test('varsayılan: iki bildirim de kapalı, tüm kadrolar seçili', () async {
    final (c, _, _) = await setup(grant: true);
    final p = c.read(notificationPrefsProvider);
    expect(p.beforeMatch, isFalse);
    expect(p.matchStart, isFalse);
    expect(p.games, Game.values.toSet());
  });

  test('açınca konuya abone olur ve tercihi kaydeder', () async {
    final (c, service, prefs) = await setup(grant: true);
    final n = c.read(notificationPrefsProvider.notifier);
    final ok = await n.setBeforeMatch(true);
    expect(ok, isTrue);
    await n.pendingSync;
    expect(c.read(notificationPrefsProvider).beforeMatch, isTrue);
    expect(service.topics, {for (final g in Game.values) 'mac-oncesi-${g.id}'});
    expect(prefs.getBool('notif_before_match'), isTrue);

    await n.setBeforeMatch(false);
    await n.pendingSync;
    expect(service.topics, isEmpty);
  });

  test('kadro çıkarınca sadece o kadronun konusu bırakılır', () async {
    final (c, service, prefs) = await setup(grant: true);
    final n = c.read(notificationPrefsProvider.notifier);
    await n.setMatchStart(true);
    await n.setGame(Game.fortnite, false);
    await n.pendingSync;
    expect(service.topics.contains('mac-basladi-fortnite'), isFalse);
    expect(service.topics.contains('mac-basladi-valorant'), isTrue);
    expect(service.topics.length, Game.values.length - 1);
    expect(prefs.getStringList('notif_games'), isNot(contains('fortnite')));
  });

  test('ekran abonelikleri beklemez: yavaş ağda bile tercih hemen değişir', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final slow = SlowService();
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationServiceProvider.overrideWithValue(slow),
    ]);
    addTearDown(c.dispose);
    final n = c.read(notificationPrefsProvider.notifier);
    await n.setMatchStart(true);
    expect(c.read(notificationPrefsProvider).matchStart, isTrue);
    expect(slow.calls, 0); // abonelikler henüz bitmedi
    await n.pendingSync;
    expect(slow.calls, Game.values.length);
  });

  test('izin reddedilirse kapalı kalır, abone olmaz', () async {
    final (c, service, prefs) = await setup(grant: false);
    final ok = await c.read(notificationPrefsProvider.notifier).setMatchStart(true);
    expect(ok, isFalse);
    expect(c.read(notificationPrefsProvider).matchStart, isFalse);
    expect(service.topics, isEmpty);
    expect(prefs.getBool('notif_match_start'), isNull);
  });
}
