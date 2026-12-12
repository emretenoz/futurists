import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/person.dart';
import '../../data/providers.dart';
import 'roster_screen.dart';

/// Oyuncu / koç / talent profil sayfası.
class PersonProfileScreen extends ConsumerWidget {
  const PersonProfileScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personProvider(id));

    return Scaffold(
      appBar: AppBar(),
      body: switch (person) {
        AsyncValue(:final value?) => _Profile(person: value),
        AsyncValue(:final error?) => StateMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Profil yüklenemedi',
            detail: '$error',
          ),
        AsyncValue(isLoading: true) => const Center(child: CircularProgressIndicator()),
        _ => const StateMessage(icon: Icons.person_off_outlined, title: 'Kişi bulunamadı'),
      },
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.person});

  final Person person;

  static const _roleLabels = {
    PersonRole.player: 'Oyuncu',
    PersonRole.coach: 'Teknik ekip',
    PersonRole.talent: 'Talent',
  };

  Future<void> _open(BuildContext context, String url) async {
    // Bağlantıyı telefonun tarayıcısında / ilgili uygulamada açar.
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        // Başlık: forma sırtındaki isim baskısı gibi.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trUpper(person.nickname), style: jerseyNumeral(56)),
                    if (person.realName != null) ...[
                      const SizedBox(height: 8),
                      Text(person.realName!, style: archivo(size: 16, weight: 500)),
                    ],
                  ],
                ),
              ),
              PersonMark(person: person, size: 72),
            ],
          ),
        ),
        if (person.game != null) _InfoRow(label: 'Kadro', value: person.game!.label),
        _InfoRow(label: 'Rol', value: _roleLabels[person.role]!),
        if (person.position != null) _InfoRow(label: 'Görev', value: person.position!),
        if (person.country != null) _InfoRow(label: 'Ülke', value: person.country!),
        if (person.bio != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(person.bio!, style: Theme.of(context).textTheme.bodyMedium),
          ),
        if (person.socials.isNotEmpty) ...[
          const SectionHeader('Sosyal medya'),
          for (final s in person.socials)
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.hairline)),
              ),
              child: ListTile(
                minTileHeight: 60,
                title: Text(s.platform, style: archivo(size: 16, weight: 600)),
                subtitle: Text(s.url, style: archivo(size: 12, color: AppColors.chalkDim)),
                trailing: const Icon(Icons.open_in_new, size: 20),
                onTap: () => _open(context, s.url),
              ),
            ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: archivo(size: 13, weight: 600, color: AppColors.chalkDim)),
          ),
          Expanded(child: Text(value, style: archivo(size: 15, weight: 500))),
        ],
      ),
    );
  }
}
