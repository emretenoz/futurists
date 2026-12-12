import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futuristapp/main.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('Alt menü 5 sekmeyi gösterir ve sekmeler arası geçiş çalışır', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FutFanApp()));
    await tester.pumpAndSettle();

    for (final label in ['Takvim', 'Skorlar', 'Geçmiş', 'Kadro', 'Ayarlar']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Maç Takvimi'), findsOneWidget);
    expect(find.text('Örnek Takım A'), findsOneWidget);

    await tester.tap(find.text('Kadro'));
    await tester.pumpAndSettle();
    expect(find.text('Oyuncu1'), findsOneWidget);

    // Profil sayfasına git
    await tester.tap(find.text('Oyuncu1'));
    await tester.pumpAndSettle();
    expect(find.text('Sosyal Medya'), findsOneWidget);

    await tester.tap(find.text('Skorlar'));
    await tester.pumpAndSettle();
    expect(find.text('CANLI'), findsOneWidget);
  });
}
