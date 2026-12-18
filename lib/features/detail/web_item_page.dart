import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/hover.dart';
import 'package:khmer_calture/app/web/widgets/web_cards.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/app/web/widgets/web_theme.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/detail/widgets/audio_card.dart';
import 'package:khmer_calture/features/detail/widgets/details_section.dart';
import 'package:khmer_calture/features/detail/widgets/fun_facts.dart';
import 'package:khmer_calture/features/detail/widgets/learned_button.dart';
import 'package:khmer_calture/features/detail/widgets/photo_credit_line.dart';
import 'package:khmer_calture/features/detail/widgets/quick_facts.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:khmer_calture/services/share_card.dart';

class WebItemPage extends ConsumerStatefulWidget {
  const WebItemPage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<WebItemPage> createState() => _WebItemPageState();
}

class _WebItemPageState extends ConsumerState<WebItemPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(appStateProvider);
      if (state.itemById(widget.itemId) != null) ref.read(appStateProvider.notifier).markViewed(widget.itemId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final item = state.itemById(widget.itemId);

    if (item == null) {
      return WebPage(
        sections: [
          const SizedBox(height: 80),
          Center(
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: s.itemNotFound,
              message: s.itemNotFoundMessage,
              actionLabel: s.tabExplore,
              onAction: () => nav.selectTab(TopLevelTab.explore),
            ),
          ),
        ],
      );
    }

    final related = state.items.where((i) => i.category == item.category && i.id != item.id).toList()
      ..sort((a, b) => (b.isFeatured ? 1 : 0) - (a.isFeatured ? 1 : 0));
    final inWishlist = state.wishlistIds.contains(item.id);

    return WebPage(
      sections: [
        WebContainer(
          child: Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 32),
            child: _Breadcrumb(item: item),
          ),
        ),
        WebContainer(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(webRadius),
                        child: ItemPhoto(item: item, fallbackIconSize: 280),
                      ),
                    ),
                    if (item.imageCredit != null) ...[
                      const SizedBox(height: 8),
                      PhotoCreditLine(credit: item.imageCredit!),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 56),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        item.category.icon(size: 18, color: t.colorScheme.primary),
                        const SizedBox(width: 8),
                        Flexible(child: Text(item.category.localName(context).toUpperCase(), style: t.webEyebrow)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(item.localTitle(context), style: t.webPageTitle),
                    const SizedBox(height: 6),
                    Text(
                      item.otherTitle(context),
                      style: t.textTheme.headlineSmall?.copyWith(color: t.colorScheme.primary),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      item.localShortDescription(context),
                      style: t.webLead.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(item.id),
                          icon: Icon(inWishlist ? Icons.favorite_rounded : Icons.favorite_border_rounded),
                          label: Text(inWishlist ? s.removeFromWishlist : s.addToWishlist),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              ShareCard.share(context, item: item, lang: context.lang, accent: t.colorScheme.primary),
                          icon: const Icon(Icons.ios_share_rounded),
                          label: Text(s.shareItem(item.localTitle(context))),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LearnedButton(
                      learned: state.learnedIds.contains(item.id),
                      onPressed: () => ref.read(appStateProvider.notifier).toggleLearned(item.id),
                    ),
                    const SizedBox(height: 24),
                    QuickFacts(item: item),
                    if (item.audioUrl != null) ...[
                      const SizedBox(height: 16),
                      AudioCard(url: item.audioUrl!, credit: item.audioCredit),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        WebContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              Text(s.overview, style: t.webSectionTitle),
              const SizedBox(height: 16),
              Text(item.localDescription(context), style: t.webBody),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: WebCard(
                  color: t.colorScheme.primaryContainer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.whyItMatters, style: t.webCardTitle.copyWith(color: t.colorScheme.onPrimaryContainer)),
                      const SizedBox(height: 10),
                      Text(
                        item.localSignificance(context),
                        style: t.webBody.copyWith(color: t.colorScheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              DetailsSection(details: item.localDetails(context)),
              if (item.funFacts.isNotEmpty) ...[
                const SizedBox(height: 40),
                FunFacts(facts: item.localFunFacts(context)),
              ],
              if (item.tags.isNotEmpty) ...[
                const SizedBox(height: 40),
                Text(s.relatedTopics, style: t.webCardTitle),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in item.tags)
                      ActionChip(
                        label: Text(tag),
                        onPressed: () => nav.openExplore(query: tag),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (related.isNotEmpty) ...[
          const SizedBox(height: webSectionGap),
          WebContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WebSectionHeader(
                  eyebrow: item.category.localName(context),
                  title: s.moreLikeThis,
                  actionLabel: s.tabExplore,
                  onAction: () => nav.openExplore(category: item.category),
                ),
                WebGrid(children: [for (final r in related.take(4)) WebItemCard(item: r)]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Breadcrumb extends ConsumerWidget {
  const _Breadcrumb({required this.item});

  final CulturalItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final nav = ref.read(navigatorProvider.notifier);
    final muted = t.colorScheme.onSurfaceVariant;
    Widget link(String label, VoidCallback onTap) => HoverBuilder(
      onTap: onTap,
      builder: (h) => Text(
        label,
        style: t.textTheme.bodyMedium?.copyWith(
          color: h ? t.colorScheme.primary : muted,
          decoration: h ? TextDecoration.underline : null,
        ),
      ),
    );
    Widget sep() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Icon(Icons.chevron_right_rounded, size: 18, color: muted),
    );
    return Row(
      children: [
        link(context.s.tabHome, () => nav.selectTab(TopLevelTab.home)),
        sep(),
        link(item.category.localName(context), () => nav.openExplore(category: item.category)),
        sep(),
        Flexible(
          child: Text(
            item.localTitle(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
