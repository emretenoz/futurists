import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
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
                RecordSummary(matches: matches),
                for (final m in matches) MatchRow(match: m, showMaps: true, showGame: game == null),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Filtrelenmiş maçların özeti: "12 G – 5 M · %71".
/// Battle royale turnuvaları ayrı sayılır: "3 turnuva · en iyi 2."
class RecordSummary extends StatelessWidget {
  const RecordSummary({super.key, required this.matches});

  final List<Match> matches;

  @override
  Widget build(BuildContext context) {
    final versus = matches.where((m) => !m.isBattleRoyale).toList();
    final wins = versus.where((m) => m.futWon).length;
    final losses = versus.length - wins;
    final br = matches.where((m) => m.isBattleRoyale).toList();
    final placements = br.map((m) => m.br?.placement).whereType<int>().toList()..sort();

    final label = archivo(size: 12, weight: 600, color: AppColors.chalkDim);
    final big = jerseyNumeral(34);

    Widget stat(String value, String caption, {Color? color}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: color == null ? big : jerseyNumeral(34, color: color)),
            const SizedBox(height: 4),
            Text(caption, style: label),
          ],
        );

    return Semantics(
      label: [
        if (versus.isNotEmpty) '$wins galibiyet, $losses mağlubiyet',
        if (br.isNotEmpty) '${br.length} turnuva',
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: const BoxDecoration(
          color: AppColors.panel,
          border: Border(bottom: BorderSide(color: AppColors.hairline)),
        ),
        child: Wrap(
          spacing: 28,
          runSpacing: 12,
          children: [
            if (versus.isNotEmpty) ...[
              stat('$wins', 'GALİBİYET', color: AppColors.red),
              stat('$losses', 'MAĞLUBİYET'),
              stat('%${(wins * 100 / versus.length).round()}', 'KAZANMA'),
            ],
            if (br.isNotEmpty) ...[
              stat('${br.length}', 'TURNUVA'),
              if (placements.isNotEmpty) stat('${placements.first}.', 'EN İYİ SIRA'),
            ],
          ],
        ),
      ),
    );
  }
}
