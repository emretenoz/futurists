import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/person.dart';
import '../../data/providers.dart';

/// Oyuncu / koç / talent profil sayfası.
class PersonProfileScreen extends ConsumerWidget {
  const PersonProfileScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text(person.value?.nickname ?? 'Profil')),
      body: switch (person) {
        AsyncValue(:final value?) => _Profile(person: value),
        AsyncValue(:final error?) => Center(child: Text('Profil yüklenemedi.\n$error')),
        AsyncValue(isLoading: true) => const Center(child: CircularProgressIndicator()),
        _ => const Center(child: Text('Kişi bulunamadı.')),
      },
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.person});

  final Person person;

  static const _roleLabels = {
    PersonRole.player: 'Oyuncu',
    PersonRole.coach: 'Teknik Ekip',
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
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Yer tutucu avatar (gerçek fotoğraf kullanmıyoruz).
        Center(
          child: CircleAvatar(
            radius: 48,
            child: Text(person.nickname.characters.first, style: const TextStyle(fontSize: 36)),
          ),
        ),
        const SizedBox(height: 12),
        Center(child: Text(person.nickname, style: theme.textTheme.headlineSmall)),
        if (person.realName != null) Center(child: Text(person.realName!)),
        const SizedBox(height: 16),
        _InfoRow(label: 'Rol', value: _roleLabels[person.role]!),
        if (person.position != null) _InfoRow(label: 'Görev', value: person.position!),
        if (person.country != null) _InfoRow(label: 'Ülke', value: person.country!),
        if (person.bio != null) ...[
          const SizedBox(height: 12),
          Text(person.bio!),
        ],
        if (person.socials.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Sosyal Medya', style: theme.textTheme.titleMedium),
          for (final s in person.socials)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.open_in_new),
              title: Text(s.platform),
              subtitle: Text(s.url),
              onTap: () => _open(context, s.url),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
