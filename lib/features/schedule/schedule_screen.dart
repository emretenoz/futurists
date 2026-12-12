import 'package:material_ui/material_ui.dart';

import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';

/// Takvim: en yakın maç kırmızı panelde, sonrakiler altta satır satır.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TAKVİM')),
      body: AsyncListView<Match>(
        provider: upcomingMatchesProvider,
        emptyText: 'Planlanmış maç yok',
        skeletonHeadline: true,
        builder: (_, matches) => [
          HeadlineMatchPanel(match: matches.first),
          if (matches.length > 1) ...[
            const SectionHeader('Sonraki maçlar'),
            for (final m in matches.skip(1)) MatchRow(match: m),
          ],
        ],
      ),
    );
  }
}
