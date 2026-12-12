import 'package:material_ui/material_ui.dart';

import '../../data/models/match.dart';
import '../date_format.dart';

/// Takvim, Skorlar ve Geçmiş ekranlarının ortak maç kartı.
/// [showMaps] true ise harita bazında skorları da listeler.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, this.showMaps = false});

  final Match match;
  final bool showMaps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst satır: turnuva + durum etiketi
            Row(
              children: [
                Expanded(
                  child: Text(
                    match.tournament,
                    style: theme.textTheme.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _StatusChip(match: match),
              ],
            ),
            const SizedBox(height: 10),
            // Orta satır: FUT  skor/saat  Rakip
            Row(
              children: [
                const Expanded(
                  child: Text('FUT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                _CenterInfo(match: match),
                Expanded(
                  child: Text(
                    match.opponent,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${formatShortDate(match.startTime)} · ${formatTime(match.startTime)} (TSİ) · Bo${match.bestOf}',
              style: theme.textTheme.bodySmall,
            ),
            if (showMaps && match.maps.isNotEmpty) ...[
              const Divider(height: 20),
              for (final map in match.maps) _MapRow(map: map),
            ],
          ],
        ),
      ),
    );
  }
}

class _CenterInfo extends StatelessWidget {
  const _CenterInfo({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    if (match.status == MatchStatus.upcoming) {
      return Column(
        children: [
          Text(formatTime(match.startTime),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(formatCountdown(match.startTime), style: Theme.of(context).textTheme.bodySmall),
        ],
      );
    }
    return Text(
      '${match.futMapWins} - ${match.opponentMapWins}',
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (match.status) {
      MatchStatus.live => ('CANLI', Colors.red),
      MatchStatus.upcoming => ('YAKLAŞAN', Colors.blueGrey),
      MatchStatus.finished when match.futWon => ('KAZANDI', Colors.green),
      MatchStatus.finished => ('KAYBETTİ', Colors.grey),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _MapRow extends StatelessWidget {
  const _MapRow({required this.map});

  final MapResult map;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(map.mapName)),
          if (!map.isFinished)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text('oynanıyor', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
          Text(
            '${map.futScore} - ${map.opponentScore}',
            style: TextStyle(
              fontWeight: map.futWon ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
