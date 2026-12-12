import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../date_format.dart';

/// Bir StreamProvider'dan gelen listeyi gösterir ve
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
    this.skeletonHeadline = false,
  });

  final StreamProvider<List<T>> provider;
  final List<Widget> Function(BuildContext context, List<T> items) builder;
  final String emptyText;

  /// İsteğe bağlı: listeyi ekranda süzmek için (ör. Geçmiş filtreleri).
  final List<T> Function(List<T> items)? filter;

  /// Yüklenirken üstte büyük panel iskeleti gösterilsin mi (Takvim, Skorlar).
  final bool skeletonHeadline;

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
      _ => SkeletonList(headline: skeletonHeadline),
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

/// Yüklenirken gerçek düzenin gri taslağı (iskelet). Böylece veri gelince
/// sayfa "zıplamaz". Hareketsizdir: uygulamadaki tek animasyon CANLI etiketi.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.headline = false});

  final bool headline;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(color: AppColors.panelHigh, borderRadius: BorderRadius.circular(3)),
        );

    Widget row() => Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.hairline))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [bar(70, 10), const SizedBox(height: 8), bar(180, 18), const SizedBox(height: 8), bar(140, 10)],
                ),
              ),
              bar(64, 30),
            ],
          ),
        );

    return Semantics(
      label: 'Yükleniyor',
      child: ExcludeSemantics(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (headline) Container(height: 250, color: AppColors.panel),
            for (var i = 0; i < 5; i++) row(),
          ],
        ),
      ),
    );
  }
}
