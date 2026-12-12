import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/widgets/async_list_view.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/person.dart';
import '../../data/providers.dart';

/// Kadro: oyuncular, teknik ekip ve talent'lar; dokununca profil açılır.
class RosterScreen extends ConsumerWidget {
  const RosterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('KADRO')),
      body: AsyncListView<Person>(
        provider: rosterProvider,
        emptyText: 'Kadro bilgisi yok',
        builder: (context, people) => [
          ..._section('Oyuncular', people, PersonRole.player),
          ..._section('Teknik ekip', people, PersonRole.coach),
          ..._section('Talent', people, PersonRole.talent),
        ],
      ),
    );
  }

  /// Bir başlık + o roldeki kişiler. Kimse yoksa hiçbir şey eklemez.
  List<Widget> _section(String title, List<Person> all, PersonRole role) {
    final people = all.where((p) => p.role == role).toList();
    if (people.isEmpty) return const [];
    return [
      SectionHeader(title),
      for (final p in people) _PersonRow(person: p),
    ];
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/kadro/${person.id}'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.hairline)),
        ),
        child: Row(
          children: [
            PersonMark(person: person, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trUpper(person.nickname), style: condensedCaps(22)),
                  const SizedBox(height: 2),
                  Text(
                    [person.position, person.realName].whereType<String>().join(' · '),
                    style: archivo(size: 13, color: AppColors.chalkDim),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.chalkDim),
          ],
        ),
      ),
    );
  }
}

/// Fotoğraf yerine yer tutucu: baş harf, forma numarası stilinde.
class PersonMark extends StatelessWidget {
  const PersonMark({super.key, required this.person, required this.size});

  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.panelHigh,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(trUpper(person.nickname.characters.first),
            style: jerseyNumeral(size * 0.62)),
      ),
    );
  }
}
