import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';
import '../games/game_selection.dart';

/// Takvim: en yakın maç kırmızı panelde, sonrakiler altta satır satır.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(selectedGameProvider);
    final all = game == null;
    return Scaffold(
      appBar: AppBar(title: const Text('TAKVİM'), bottom: const GameStrip()),
      body: AsyncListView<Match>(
        provider: upcomingMatchesProvider(game),
        emptyText: 'Planlanmış maç yok',
        skeletonHeadline: true,
        builder: (_, matches) => [
          HeadlineMatchPanel(match: matches.first, showGame: all),
          if (matches.length > 1) ...[
            const SectionHeader('Sonraki maçlar'),
            for (final m in matches.skip(1)) MatchRow(match: m, showGame: all),
          ],
        ],
      ),
    );
  }
}
