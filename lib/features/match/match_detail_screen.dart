import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/match.dart';
import '../../data/providers.dart';

/// Maç detayı: büyük panel (saat ya da skor, harita harita), maç bilgileri,
/// yaklaşan maçta "Takvime ekle". Listeden ve bildirimden açılır.
class MatchDetailScreen extends ConsumerWidget {
  const MatchDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(matchProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(match.value?.game.tag ?? 'MAÇ')),
      body: switch (match) {
        AsyncValue(:final value?) => _Detail(match: value),
        AsyncValue(:final error?) => StateMessage(
          icon: Icons.cloud_off_outlined,
          title: 'Maç yüklenemedi',
          detail: '$error',
        ),
        AsyncValue(isLoading: true) => const SkeletonList(headline: true),
        _ => const StateMessage(
          icon: Icons.event_busy_outlined,
          title: 'Maç bulunamadı',
        ),
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.match});

  final Match match;

  String get _status => switch (match.status) {
    MatchStatus.upcoming => 'Yaklaşan · ${formatTimeLeft(match.startTime)}',
    MatchStatus.live => 'Canlı',
    MatchStatus.finished when match.isBattleRoyale =>
      match.br?.placement != null
          ? 'Bitti · ${match.br!.placement}. sıra'
          : 'Bitti',
    MatchStatus.finished =>
      match.futWon ? 'Bitti · Galibiyet' : 'Bitti · Mağlubiyet',
  };

  Future<void> _addToCalendar(BuildContext context) async {
    final title = match.isBattleRoyale
        ? '${match.game.futName} · ${match.tournament}'
        : '${match.game.futName} – ${match.opponent} (${match.game.label})';
    final ok = await Add2Calendar.addEvent2Cal(
      Event(
        title: title,
        description: '${match.tournament}\nFUT Fan uygulamasından eklendi.',
        startDate: match.startTime.toLocal(),
        // Süre bilinmiyor; takvimde yer tutsun diye seri uzunluğuna göre tahmin.
        endDate: match.startTime.toLocal().add(
          Duration(hours: match.isBattleRoyale ? 4 : match.bestOf.clamp(1, 5)),
        ),
      ),
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Takvim uygulaması bulunamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        HeadlineMatchPanel(match: match, showGame: true, linkToDetail: false),
        if (match.status == MatchStatus.upcoming &&
            match.startTime.isAfter(DateTime.now().toUtc()))
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: OutlinedButton.icon(
              onPressed: () => _addToCalendar(context),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Takvime ekle'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppColors.chalk,
                side: const BorderSide(color: AppColors.hairline),
              ),
            ),
          ),
        const SizedBox(height: 8),
        InfoRow(label: 'Kadro', value: match.game.label),
        InfoRow(label: 'Turnuva', value: match.tournament),
        if (!match.isBattleRoyale)
          InfoRow(label: 'Rakip', value: match.opponent),
        InfoRow(label: 'Tarih', value: formatDay(match.startTime)),
        InfoRow(
          label: 'Saat',
          value: '${formatTime(match.startTime)} (Türkiye saati)',
        ),
        InfoRow(
          label: 'Format',
          value: match.isBattleRoyale
              ? (match.br?.teamCount != null
                    ? '${match.br!.teamCount} takım'
                    : 'Battle royale')
              : 'Bo${match.bestOf}',
        ),
        if (match.isBattleRoyale && match.br?.points != null)
          InfoRow(label: 'Puan', value: '${match.br!.points}'),
        InfoRow(label: 'Durum', value: _status),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Text(
            'Veri: Liquipedia (CC-BY-SA 3.0)',
            style: archivo(size: 12, color: AppColors.chalkDim),
          ),
        ),
      ],
    );
  }
}
