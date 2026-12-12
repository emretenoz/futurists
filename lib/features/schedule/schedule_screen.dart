import 'package:material_ui/material_ui.dart';

import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_card.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';

/// Takvim: FUT'un yaklaşan maçları (Türkiye saatiyle).
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maç Takvimi')),
      body: AsyncListView<Match>(
        provider: upcomingMatchesProvider,
        emptyText: 'Planlanmış maç yok.',
        itemBuilder: (_, match) => MatchCard(match: match),
      ),
    );
  }
}
