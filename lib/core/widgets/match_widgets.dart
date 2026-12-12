import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/models/match.dart';
import '../date_format.dart';

/// Ekranın en önemli maçı için tam genişlik kırmızı panel.
/// Yaklaşan maçta dev başlama saatini, canlı/bitmiş maçta dev skoru gösterir.
class HeadlineMatchPanel extends StatelessWidget {
  const HeadlineMatchPanel({super.key, required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final upcoming = match.status == MatchStatus.upcoming;

    return Container(
      width: double.infinity,
      color: AppColors.red,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.tournament,
                  style: archivo(size: 13, weight: 600, color: AppColors.onRedDim),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (match.status == MatchStatus.live) const LiveBadge(onRed: true),
              if (match.status != MatchStatus.live)
                Text('Bo${match.bestOf}',
                    style: archivo(size: 13, weight: 700, color: AppColors.onRedDim)),
            ],
          ),
          const SizedBox(height: 14),
          if (upcoming) ..._upcomingBody() else ..._scoreBody(),
        ],
      ),
    );
  }

  List<Widget> _upcomingBody() => [
        Text(trUpper('FUT  –  ${match.opponent}'),
            style: condensedCaps(24, color: Colors.white)),
        const SizedBox(height: 8),
        // İmza öğe: forma numarası gibi basılmış başlama saati.
        Text(formatTime(match.startTime),
            style: jerseyNumeral(104, color: Colors.white, under: AppColors.ink)),
        const SizedBox(height: 10),
        Text(formatRelativeDay(match.startTime),
            style: archivo(size: 15, weight: 600, color: Colors.white)),
        const SizedBox(height: 2),
        Text('${formatCountdown(match.startTime)} kaldı · TSİ',
            style: archivo(size: 13, color: AppColors.onRedDim)),
      ];

  List<Widget> _scoreBody() {
    final big = jerseyNumeral(104, color: Colors.white, under: AppColors.ink);
    final name = condensedCaps(18, color: Colors.white);
    return [
      // Skorlar ve ayraç aynı satırda, dikeyde ortalı.
      Row(
        children: [
          Text('${match.futMapWins}', style: big),
          Expanded(
            child: Center(
              child: Text('–',
                  style: jerseyNumeral(104, color: AppColors.onRedDim, under: AppColors.redDeep)),
            ),
          ),
          Text('${match.opponentMapWins}', style: big),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text('FUT', style: name)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(trUpper(match.opponent), style: name, textAlign: TextAlign.end, maxLines: 2),
          ),
        ],
      ),
      if (match.maps.isNotEmpty) ...[
        const SizedBox(height: 16),
        for (final map in match.maps) _PanelMapRow(map: map),
      ],
    ];
  }
}

class _PanelMapRow extends StatelessWidget {
  const _PanelMapRow({required this.map});

  final MapResult map;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.redDeep)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(map.mapName.toUpperCase(),
                style: condensedCaps(16, color: Colors.white, weight: 700)),
          ),
          if (!map.isFinished)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text('oynanıyor', style: archivo(size: 12, color: AppColors.onRedDim)),
            ),
          Text(
            '${map.futScore}–${map.opponentScore}',
            style: archivo(size: 17, width: 75, weight: 800, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Liste satırı: zemine çizgiyle ayrılmış, kart değil.
/// Solda tarih/rakip/turnuva, sağda saat ya da skor (sağa yaslı).
class MatchRow extends StatelessWidget {
  const MatchRow({super.key, required this.match, this.showMaps = false});

  final Match match;
  final bool showMaps;

  @override
  Widget build(BuildContext context) {
    final upcoming = match.status == MatchStatus.upcoming;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      upcoming ? formatCompactDay(match.startTime) : formatShortDate(match.startTime),
                      style: archivo(size: 12, weight: 600, color: AppColors.chalkDim),
                    ),
                    const SizedBox(height: 3),
                    Text(trUpper('vs ${match.opponent}'),
                        style: condensedCaps(20), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text('${match.tournament} · Bo${match.bestOf}',
                        style: archivo(size: 12, color: AppColors.chalkDim),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (upcoming)
                Text(formatTime(match.startTime), style: jerseyNumeral(36))
              else ...[
                Text('${match.futMapWins}–${match.opponentMapWins}', style: jerseyNumeral(36)),
                const SizedBox(width: 10),
                if (match.status == MatchStatus.live)
                  const LiveBadge()
                else
                  ResultBadge(won: match.futWon),
              ],
            ],
          ),
          if (showMaps && match.maps.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [for (final map in match.maps) _InlineMap(map: map)],
            ),
          ],
        ],
      ),
    );
  }
}

/// "BIND 13–8" — FUT'un kazandığı harita parlak, kaybettiği soluk.
class _InlineMap extends StatelessWidget {
  const _InlineMap({required this.map});

  final MapResult map;

  @override
  Widget build(BuildContext context) {
    final strong = map.futWon || !map.isFinished;
    final color = strong ? AppColors.chalk : AppColors.chalkDim;
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: '${map.mapName.toUpperCase()} ',
          style: archivo(size: 13, width: 75, weight: 600, color: AppColors.chalkDim),
        ),
        TextSpan(
          text: '${map.futScore}–${map.opponentScore}',
          style: archivo(size: 13, width: 75, weight: strong ? 800 : 500, color: color),
        ),
      ]),
    );
  }
}

/// G (galibiyet) / M (mağlubiyet) etiketi.
class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required this.won});

  final bool won;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: won ? 'Galibiyet' : 'Mağlubiyet',
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: won ? AppColors.red : Colors.transparent,
          border: Border.all(color: won ? AppColors.red : AppColors.chalkDim),
          borderRadius: BorderRadius.circular(3),
        ),
        child: ExcludeSemantics(
          child: Text(won ? 'G' : 'M',
              style: archivo(size: 13, weight: 800, color: won ? Colors.white : AppColors.chalkDim)),
        ),
      ),
    );
  }
}

/// "CANLI" etiketi, nabız gibi yanıp sönen nokta ile.
/// Sistemde animasyonlar kapalıysa nokta sabit durur.
class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key, this.onRed = false});

  final bool onRed;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.onRed ? Colors.white : AppColors.red;
    final fg = widget.onRed ? AppColors.red : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeOutExpo).drive(Tween(begin: 0.25, end: 1)),
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 6),
          Text('CANLI', style: archivo(size: 12, weight: 800, color: fg, letterSpacing: 0.6)),
        ],
      ),
    );
  }
}

/// Liste bölüm başlığı: "SONRAKİ MAÇLAR".
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Text(trUpper(text), style: condensedCaps(15, color: AppColors.chalkDim)),
    );
  }
}
