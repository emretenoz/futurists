import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futuristapp/main.dart';
import 'package:futuristapp/features/settings/notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('Alt menü 5 sekmeyi gösterir ve sekmeler arası geçiş çalışır', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FutFanApp(),
    ));
    // Sahte veri 400 ms gecikmeyle gelir; iskelet ekranı hareketsiz olduğu için
    // pumpAndSettle beklemez, zamanı elle ilerletiyoruz.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    for (final label in ['Takvim', 'Skorlar', 'Geçmiş', 'Kadro', 'Ayarlar']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('TAKVİM'), findsOneWidget);
    expect(find.text('FUT  –  ÖRNEK TAKIM A'), findsOneWidget);

    await tester.tap(find.text('Kadro'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('OYUNCU1'), findsOneWidget);

    // Profil sayfasına git
    await tester.tap(find.text('OYUNCU1'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('SOSYAL MEDYA'), findsOneWidget);

    // Skorlar'daki CANLI noktası sürekli yanıp söndüğü için ekran hiç
    // "durmaz"; pumpAndSettle yerine belirli süre ilerletiyoruz.
    await tester.tap(find.text('Skorlar'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('CANLI'), findsOneWidget);

    await tester.tap(find.text('Ayarlar'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('BİLDİRİMLER'), findsOneWidget);
  });
}
