import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:futuristapp/main.dart';
import 'package:futuristapp/app/prefs.dart';
import 'package:futuristapp/app/router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sahte veri 400 ms gecikmeyle gelir. Önce bir kare çiz (yeni ekran veriyi
/// istesin), sonra saati ilerlet; iskelet hareketsiz olduğu için
/// pumpAndSettle tek başına beklemez.
Future<void> loadMock(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('Alt menü 5 sekmeyi gösterir ve sekmeler arası geçiş çalışır', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FutFanApp(),
    ));
    await loadMock(tester);

    for (final label in ['Takvim', 'Skorlar', 'Geçmiş', 'Kadro', 'Ayarlar']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('TAKVİM'), findsOneWidget);
    // Varsayılan "Tümü": en yakın maç EA FC'den, oyun etiketiyle.
    expect(find.text('TÜMÜ'), findsOneWidget);
    expect(find.text('FUT  –  ÖRNEKOYUNCU9'), findsOneWidget);

    // Şeritten Valorant seçilince sadece Valorant maçları.
    await tester.tap(find.text('VALORANT'));
    await loadMock(tester);
    expect(find.text('FUT  –  ÖRNEK TAKIM A'), findsOneWidget);

    // Seçim diğer sekmelere de geçer: Kadro'da sadece Valorant kadrosu.
    await tester.tap(find.text('Kadro'));
    await loadMock(tester);
    expect(find.text('VAL-OYUNCU1'), findsOneWidget);
    expect(find.text('CS-OYUNCU1'), findsNothing);
    expect(prefs.getString('selected_game'), 'valorant');

    // Profil sayfasına git
    await tester.tap(find.text('VAL-OYUNCU1'));
    await loadMock(tester);
    expect(find.text('SOSYAL MEDYA'), findsOneWidget);
    expect(find.text('Valorant'), findsOneWidget); // Kadro satırı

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

  testWidgets('Maç satırına dokununca detay sayfası açılır', (tester) async {
    // Telefon boyutunda ekran: satır görünür alanda olsun.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'selected_game': 'valorant'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FutFanApp(),
    ));
    // appRouter uygulama genelinde tek; önceki test Ayarlar'da bırakmış olabilir.
    appRouter.go('/takvim');
    await loadMock(tester);
    // Valorant'ta ikinci yaklaşan maç: Örnek Takım B (satır).
    await tester.tap(find.text('VS ÖRNEK TAKIM B'));
    await loadMock(tester);
    expect(find.text('Takvime ekle'), findsOneWidget);
    expect(find.text('Bo3'), findsWidgets);
    expect(find.text('Örnek Takım B'), findsOneWidget); // Rakip satırı
  });

  testWidgets('Geçmiş ekranında galibiyet/mağlubiyet özeti', (tester) async {
    SharedPreferences.setMockInitialValues({'selected_game': 'valorant'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FutFanApp(),
    ));
    appRouter.go('/gecmis');
    await loadMock(tester);
    expect(find.text('GALİBİYET'), findsOneWidget);
    expect(find.text('MAĞLUBİYET'), findsOneWidget);
    expect(find.text('KAZANMA'), findsOneWidget);
  });
}
