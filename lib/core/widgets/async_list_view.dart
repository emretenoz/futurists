import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Bir FutureProvider'dan gelen listeyi gösterir ve
/// yükleniyor / hata / boş durumlarını tek yerde ele alır.
/// Aşağı çekince (pull-to-refresh) veriyi yeniler.
class AsyncListView<T> extends ConsumerWidget {
  const AsyncListView({
    super.key,
    required this.provider,
    required this.itemBuilder,
    required this.emptyText,
    this.filter,
  });

  final FutureProvider<List<T>> provider;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;

  /// İsteğe bağlı: listeyi ekranda süzmek için (ör. Geçmiş filtreleri).
  final List<T> Function(List<T> items)? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);

    final Widget child = switch (async) {
      AsyncValue(:final value?) => _buildList(context, filter?.call(value) ?? value),
      AsyncValue(:final error?) => _Message(
          icon: Icons.error_outline,
          text: 'Veriler yüklenemedi.\n$error',
          action: TextButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('Tekrar dene'),
          ),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: child,
    );
  }

  Widget _buildList(BuildContext context, List<T> items) {
    if (items.isEmpty) {
      return _Message(icon: Icons.inbox_outlined, text: emptyText);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) => itemBuilder(context, items[i]),
    );
  }
}

/// Ortalanmış ikon + mesaj. ListView içinde, böylece boş ekranda da
/// aşağı çekip yenileme çalışır.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
        if (action != null) Center(child: action),
      ],
    );
  }
}
