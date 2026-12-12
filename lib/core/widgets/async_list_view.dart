import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../date_format.dart';

/// Bir FutureProvider'dan gelen listeyi gösterir ve
/// yükleniyor / hata / boş durumlarını tek yerde ele alır.
/// Aşağı çekince (pull-to-refresh) veriyi yeniler.
///
/// [builder] listeyi alır ve ekranda alt alta dizilecek widget'ları döndürür
/// (ör. önce kırmızı panel, sonra satırlar).
class AsyncListView<T> extends ConsumerWidget {
  const AsyncListView({
    super.key,
    required this.provider,
    required this.builder,
    required this.emptyText,
    this.filter,
  });

  final FutureProvider<List<T>> provider;
  final List<Widget> Function(BuildContext context, List<T> items) builder;
  final String emptyText;

  /// İsteğe bağlı: listeyi ekranda süzmek için (ör. Geçmiş filtreleri).
  final List<T> Function(List<T> items)? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);

    final Widget child = switch (async) {
      AsyncValue(:final value?) => _buildList(context, filter?.call(value) ?? value),
      AsyncValue(:final error?) => StateMessage(
          icon: Icons.cloud_off_outlined,
          title: 'Veriler yüklenemedi',
          detail: 'Bağlantını kontrol edip tekrar dene.\n($error)',
          action: OutlinedButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('Tekrar dene'),
          ),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return RefreshIndicator(
      color: AppColors.red,
      backgroundColor: AppColors.panel,
      onRefresh: () => ref.refresh(provider.future),
      child: child,
    );
  }

  Widget _buildList(BuildContext context, List<T> items) {
    if (items.isEmpty) {
      return StateMessage(icon: Icons.event_busy_outlined, title: emptyText);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: builder(context, items),
    );
  }
}

/// Boş / hata durumları için ortalanmış mesaj. ListView içinde,
/// böylece boş ekranda da aşağı çekip yenileme çalışır.
class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.icon, required this.title, this.detail, this.action});

  final IconData icon;
  final String title;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 40, color: AppColors.chalkDim),
        const SizedBox(height: 16),
        Text(trUpper(title), textAlign: TextAlign.center, style: condensedCaps(20)),
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text(detail!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (action != null) ...[
          const SizedBox(height: 16),
          Center(child: action),
        ],
      ],
    );
  }
}
