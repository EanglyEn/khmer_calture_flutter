import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/web_cards.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/l10n/localized.dart';

class WebWishlistPage extends ConsumerWidget {
  const WebWishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final items = state.items.where((i) => state.wishlistIds.contains(i.id)).toList()
      ..sort((a, b) => a.title.compareTo(b.title));

    return WebPage(
      sections: [
        WebPageHeader(
          eyebrow: s.wishlistSubtitle,
          title: s.wishlistTitle,
          intro: items.isEmpty ? null : s.itemCount(items.length),
        ),
        if (items.isEmpty)
          WebContainer(
            child: Center(
              child: EmptyState(
                icon: Icons.favorite_border_rounded,
                title: s.wishlistEmptyTitle,
                message: s.wishlistEmptyMessage,
                actionLabel: s.startExploring,
                onAction: () => nav.selectTab(TopLevelTab.explore),
              ),
            ),
          ),
      ],
      grid: [
        for (final item in items)
          WebItemCard(
            key: ValueKey(item.id),
            item: item,
            badge: Padding(
              padding: const EdgeInsets.all(10),
              child: IconButton.filled(
                tooltip: s.removeNamedFromWishlist(item.localTitle(context)),
                style: IconButton.styleFrom(backgroundColor: t.colorScheme.surface.withValues(alpha: 0.9)),
                icon: Icon(Icons.favorite_rounded, color: t.colorScheme.primary),
                onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(item.id),
              ),
            ),
          ),
      ],
    );
  }
}
