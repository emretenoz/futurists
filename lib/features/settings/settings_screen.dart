import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/config.dart';
import '../../app/theme.dart';
import '../../core/widgets/match_widgets.dart';
import '../../data/models/game.dart';
import 'notifications.dart';

/// GitHub Pages'te yayınlanan gizlilik politikası (docs/gizlilik.md).
const kPrivacyPolicyUrl = 'https://emretenoz.github.io/futurists/gizlilik/';

Future<void> _openUrl(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);

    /// Anahtar değişince: izin reddedilirse kullanıcıya nedenini söyle.
    Future<void> toggle(Future<bool> Function(bool) setter, bool value) async {
      final ok = await setter(value);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Bildirim izni verilmedi. Telefon Ayarları → Uygulamalar → FUT Fan → '
              'Bildirimler bölümünden açabilirsin.'),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AYARLAR')),
      body: ListView(
        children: [
          const SectionHeader('Bildirimler'),
          SwitchListTile(
            title: const Text('Maçtan önce hatırlat'),
            subtitle: const Text('Maç başlamadan yaklaşık 15 dakika önce'),
            value: prefs.beforeMatch,
            onChanged: (v) => toggle(notifier.setBeforeMatch, v),
          ),
          SwitchListTile(
            title: const Text('Maç başladığında'),
            value: prefs.matchStart,
            onChanged: (v) => toggle(notifier.setMatchStart, v),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text('Hangi kadroların maçları?', style: archivo(size: 14, weight: 700)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in Game.values)
                  FilterChip(
                    label: Text(g.label),
                    selected: prefs.games.contains(g),
                    showCheckmark: false,
                    selectedColor: AppColors.red,
                    backgroundColor: AppColors.panel,
                    side: BorderSide(color: prefs.games.contains(g) ? AppColors.red : AppColors.hairline),
                    labelStyle: archivo(
                      size: 13,
                      weight: 700,
                      color: prefs.games.contains(g) ? Colors.white : AppColors.chalkDim,
                    ),
                    onSelected: (v) => notifier.setGame(g, v),
                  ),
              ],
            ),
          ),
          if (!kUseFirebase)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Önizleme: bildirimler sunucu kurulunca gelmeye başlayacak. '
                'Tercihin şimdiden kaydediliyor.',
                style: archivo(size: 12, color: AppColors.chalkDim),
              ),
            ),
          const SectionHeader('Hakkında'),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.red),
            title: Text('Gayriresmi fan uygulaması', style: archivo(size: 16, weight: 700)),
            subtitle: const Text(
              'Bu uygulama FUT Esports ile bağlantılı değildir ve '
              'kulüp tarafından onaylanmamıştır.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.dataset_outlined),
            title: Text('Veri kaynağı'),
            subtitle: Text('Liquipedia (CC-BY-SA 3.0)'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Gizlilik politikası'),
            subtitle: const Text('Kişisel veri toplanmaz'),
            trailing: const Icon(Icons.open_in_new, size: 18, color: AppColors.chalkDim),
            onTap: () => _openUrl(context, kPrivacyPolicyUrl),
          ),
        ],
      ),
    );
  }
}
