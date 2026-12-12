import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/prefs.dart';
import '../../app/theme.dart';
import '../../data/models/game.dart';

/// Seçili oyun (null = Tümü). Tüm sekmeler aynı seçimi kullanır ve
/// seçim telefonda saklanır; uygulama açılınca kaldığın oyundan devam eder.
class SelectedGameNotifier extends Notifier<Game?> {
  static const _key = 'selected_game';

  @override
  Game? build() => Game.fromId(ref.read(sharedPreferencesProvider).getString(_key));

  void select(Game? game) {
    state = game;
    final prefs = ref.read(sharedPreferencesProvider);
    game == null ? prefs.remove(_key) : prefs.setString(_key, game.id);
  }
}

final selectedGameProvider = NotifierProvider<SelectedGameNotifier, Game?>(SelectedGameNotifier.new);

/// AppBar'ın altındaki yatay oyun şeridi: TÜMÜ · VALORANT · CS2 · ...
/// Seçili olan beyaz ve altı kırmızı çizgili; diğerleri soluk.
class GameStrip extends ConsumerStatefulWidget implements PreferredSizeWidget {
  const GameStrip({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  ConsumerState<GameStrip> createState() => _GameStripState();
}

class _GameStripState extends ConsumerState<GameStrip> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Seçili oyun ekranın dışındaysa açılışta görünür yap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _selectedKey.currentContext;
      // Sekme arka planda (henüz yerleşmemiş) olabilir; o zaman kaydırma.
      final box = ctx?.findRenderObject();
      if (ctx != null && box is RenderBox && box.hasSize) {
        Scrollable.ensureVisible(ctx, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedGameProvider);
    final notifier = ref.read(selectedGameProvider.notifier);

    Widget tab(String text, Game? game) {
      final isSelected = game == selected;
      return Semantics(
        selected: isSelected,
        button: true,
        child: InkWell(
          key: isSelected ? _selectedKey : null,
          onTap: () => notifier.select(game),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: isSelected ? AppColors.red : Colors.transparent, width: 3),
              ),
            ),
            child: Text(
              text,
              style: condensedCaps(15, color: isSelected ? AppColors.chalk : AppColors.chalkDim),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 48,
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.hairline))),
      // ListView yerine Row: 10 sekme hep çizilir, böylece açılışta seçili
      // sekmeye kaydırma (ensureVisible) ekranın dışındakiler için de çalışır.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            tab('TÜMÜ', null),
            for (final g in Game.values) tab(g.tag, g),
          ],
        ),
      ),
    );
  }
}
