import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';
import '../games/game_selection.dart';

/// Skorlar: canlı maç (yoksa en son biten) kırmızı panelde, harita harita;
/// son 7 günün diğer maçları altta.
class ScoresScreen extends ConsumerWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(selectedGameProvider);
    final all = game == null;
    return Scaffold(
      appBar: AppBar(title: const Text('SKORLAR'), bottom: const GameStrip()),
      body: AsyncListView<Match>(
        provider: liveAndRecentMatchesProvider(game),
        emptyText: 'Canlı ya da yeni bitmiş maç yok',
        skeletonHeadline: true,
        builder: (_, matches) {
          // Liste en yeni önce sıralı; canlı maç varsa o başa geçer.
          // (Tümü'de birden çok canlı maç olabilir; diğerleri listede CANLI etiketiyle.)
          final headline = matches.firstWhere(
            (m) => m.status == MatchStatus.live,
            orElse: () => matches.first,
          );
          final rest = matches.where((m) => m != headline).toList();
          return [
            HeadlineMatchPanel(match: headline, showGame: all),
            if (rest.isNotEmpty) ...[
              const SectionHeader('Son 7 gün'),
              for (final m in rest) MatchRow(match: m, showMaps: true, showGame: all),
            ],
          ];
        },
      ),
    );
  }
}
