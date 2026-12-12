import 'package:material_ui/material_ui.dart';

import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_card.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';

/// Skorlar: devam eden maçlar ve son 7 günde bitenler, harita bazında.
class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Canlı ve Son Skorlar')),
      body: AsyncListView<Match>(
        provider: liveAndRecentMatchesProvider,
        emptyText: 'Şu an canlı ya da yeni bitmiş maç yok.',
        itemBuilder: (_, match) => MatchCard(match: match, showMaps: true),
      ),
    );
  }
}
