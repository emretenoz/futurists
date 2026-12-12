import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/person.dart';
import '../../data/providers.dart';

/// Kadro: oyuncular, koç ve talent'lar; dokununca profil açılır.
class RosterScreen extends ConsumerWidget {
  const RosterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(rosterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kadro')),
      body: switch (roster) {
        AsyncValue(:final value?) => ListView(
            children: [
              _section(context, 'Oyuncular', value, PersonRole.player),
              _section(context, 'Teknik Ekip', value, PersonRole.coach),
              _section(context, 'Talent', value, PersonRole.talent),
            ],
          ),
        AsyncValue(:final error?) => Center(child: Text('Kadro yüklenemedi.\n$error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  /// Bir başlık + o roldeki kişilerin listesi. Kimse yoksa hiçbir şey göstermez.
  Widget _section(BuildContext context, String title, List<Person> all, PersonRole role) {
    final people = all.where((p) => p.role == role).toList();
    if (people.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        for (final p in people)
          ListTile(
            leading: CircleAvatar(child: Text(p.nickname.characters.first)),
            title: Text(p.nickname),
            subtitle: Text([p.realName, p.position].whereType<String>().join(' · ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/kadro/${p.id}'),
          ),
      ],
    );
  }
}
