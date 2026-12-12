import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/widgets/match_widgets.dart';

/// Bildirim tercihleri. Şimdilik sadece bellekte tutuluyor (uygulama
/// kapanınca sıfırlanır); Aşama 4'te kalıcı hale gelip FCM'e bağlanacak.
class NotificationPrefs {
  const NotificationPrefs({this.beforeMatch = true, this.matchStart = true});

  final bool beforeMatch; // maçtan 15 dk önce
  final bool matchStart; // maç başladığında

  NotificationPrefs copyWith({bool? beforeMatch, bool? matchStart}) => NotificationPrefs(
        beforeMatch: beforeMatch ?? this.beforeMatch,
        matchStart: matchStart ?? this.matchStart,
      );
}

/// Notifier: değiştirilebilen durum + onu değiştiren metotlar.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  @override
  NotificationPrefs build() => const NotificationPrefs();

  void setBeforeMatch(bool v) => state = state.copyWith(beforeMatch: v);
  void setMatchStart(bool v) => state = state.copyWith(matchStart: v);
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('AYARLAR')),
      body: ListView(
        children: [
          const SectionHeader('Bildirimler'),
          SwitchListTile(
            title: const Text('Maçtan önce hatırlat'),
            subtitle: const Text('Maç başlamadan 15 dakika önce'),
            value: prefs.beforeMatch,
            onChanged: notifier.setBeforeMatch,
          ),
          SwitchListTile(
            title: const Text('Maç başladığında'),
            value: prefs.matchStart,
            onChanged: notifier.setMatchStart,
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
