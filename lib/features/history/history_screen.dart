import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date_format.dart';
import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';
import '../games/game_selection.dart';

/// Geçmiş: bitmiş maçlar, turnuva ve yıl filtresiyle.
///
/// ConsumerStatefulWidget: hem Riverpod verisini okuyabilen (ref)
/// hem de kendi yerel durumunu (seçili filtreler) tutan widget.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _tournament; // null = tümü
  int? _year; // null = tümü

  int _yearOf(Match m) => toTurkeyTime(m.startTime).year;

  @override
  Widget build(BuildContext context) {
    // Filtre seçeneklerini yüklenmiş veriden çıkar (veri yoksa boş liste).
    final game = ref.watch(selectedGameProvider);
    final provider = matchHistoryProvider(game);
    final all = ref.watch(provider).value ?? const <Match>[];
    final tournaments = all.map((m) => m.tournament).toSet().toList()..sort();
    final years = all.map(_yearOf).toSet().toList()..sort((a, b) => b.compareTo(a));
    // Oyun değişince eski seçim yeni listede yoksa "Tümü" say.
    final tournament = tournaments.contains(_tournament) ? _tournament : null;
    final year = years.contains(_year) ? _year : null;

    return Scaffold(
      appBar: AppBar(title: const Text('GEÇMİŞ'), bottom: const GameStrip()),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String?>(
                    // key: oyun değişince seçim sıfırlanınca kutu da yenilensin.
                    key: ValueKey('t-${game?.id}-$tournament'),
                    initialValue: tournament,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Turnuva'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Tümü')),
                      for (final t in tournaments)
                        DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => setState(() => _tournament = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int?>(
                    key: ValueKey('y-${game?.id}-$year'),
                    initialValue: year,
                    decoration: const InputDecoration(labelText: 'Yıl'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Tümü')),
                      for (final y in years) DropdownMenuItem(value: y, child: Text('$y')),
                    ],
                    onChanged: (v) => setState(() => _year = v),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncListView<Match>(
              provider: provider,
              emptyText: 'Bu filtreye uyan maç yok',
              filter: (items) => items
                  .where((m) => tournament == null || m.tournament == tournament)
                  .where((m) => year == null || _yearOf(m) == year)
                  .toList(),
              builder: (_, matches) => [
                const Divider(),
                for (final m in matches) MatchRow(match: m, showMaps: true, showGame: game == null),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
