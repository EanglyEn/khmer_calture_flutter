import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/item_cards.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/l10n/localized.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key, this.selectedItemId});

  final String? selectedItemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final items = state.items.where((i) => state.wishlistIds.contains(i.id)).toList()
      ..sort((a, b) => a.title.compareTo(b.title));

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.wishlistTitle, style: t.textTheme.headlineMedium),
                Text(s.wishlistSubtitle, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
                if (items.isNotEmpty)
                  Text(
                    s.itemCount(items.length),
                    style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: s.wishlistEmptyTitle,
                      message: s.wishlistEmptyMessage,
                      actionLabel: s.startExploring,
                      onAction: () => nav.selectTab(TopLevelTab.explore),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, bottomListPadding(context)),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return ItemRow(
                        key: ValueKey(item.id),
                        item: item,
                        selected: item.id == selectedItemId,
                        onTap: () => nav.openDetail(item.id, fromList: true),
                        trailing: IconButton(
                          tooltip: s.removeNamedFromWishlist(item.localTitle(context)),
                          icon: Icon(Icons.favorite_rounded, color: t.colorScheme.primary),
                          onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(item.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
