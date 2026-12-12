import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/config.dart';
import '../../app/theme.dart';
import '../../core/widgets/match_widgets.dart';
import 'notifications.dart';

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
        ],
      ),
    );
  }
}
