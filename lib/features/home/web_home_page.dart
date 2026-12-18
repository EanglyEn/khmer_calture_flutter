import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/hover.dart';
import 'package:khmer_calture/app/web/widgets/web_cards.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/app/web/widgets/web_theme.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/widgets/date_badge.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

const _heroItemId = 'angkor_wat';

class WebHomePage extends ConsumerWidget {
  const WebHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final s = context.s;
    final items = state.items;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays + 1;

    final hero = items.where((i) => i.id == _heroItemId).firstOrNull ?? items.where((i) => i.isFeatured).firstOrNull;
    final featured = items.where((i) => i.isFeatured).toList();
    final recent = [for (final id in state.recentIds) ?state.itemById(id)];
    final festivals = items.where((i) => i.category == CultureCategory.festivals).toList();
    final nextFestival = FestivalCalendar.nextFestival(festivals, now.month);
    final withFacts = items.where((i) => i.funFacts.isNotEmpty).toList();
    final factItem = withFacts.isEmpty ? null : withFacts[dayOfYear % withFacts.length];
    final factIndex = factItem == null ? 0 : dayOfYear % factItem.funFacts.length;

    return WebPage(
      sections: [
        if (hero != null) _Hero(hero: hero, totalItems: items.length),
        if (featured.isNotEmpty) ...[
          const SizedBox(height: webSectionGap),
          WebContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WebSectionHeader(
                  eyebrow: s.featuredSubtitle,
                  title: s.featured,
                  actionLabel: s.tabExplore,
                  onAction: () => nav.selectTab(TopLevelTab.explore),
                ),
                _FeaturedBento(items: featured.take(5).toList()),
              ],
            ),
          ),
        ],
        const SizedBox(height: webSectionGap),
        WebContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WebSectionHeader(eyebrow: s.exploreByCategorySubtitle, title: s.exploreByCategory),
              TileGrid(
                columns: 5,
                spacing: 20,
                children: [
                  for (final c in CultureCategory.values)
                    if (_cover(items, c) case final cover?)
                      AspectRatio(
                        aspectRatio: 0.9,
                        child: WebPhotoTile(
                          item: cover,
                          title: c.localName(context),
                          subtitle: _countLine(context, items, state.learnedIds, c),
                          icon: c.icon(size: 28, color: Colors.white),
                          onTap: () => nav.openExplore(category: c),
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: webSectionGap),
          WebContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WebSectionHeader(eyebrow: s.recentlyViewedSubtitle, title: s.recentlyViewed),
                WebGrid(children: [for (final item in recent.take(4)) WebItemCard(item: item)]),
              ],
            ),
          ),
        ],
        const SizedBox(height: webSectionGap),
        WebContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WebSectionHeader(eyebrow: s.moreToDiscoverSubtitle, title: s.moreToDiscover),
              TileGrid(
                columns: 3,
                spacing: 24,
                children: [
                  _ToolCard(
                    icon: Icons.quiz_rounded,
                    title: s.quizTitle,
                    text: s.quizTeaser,
                    onTap: () => nav.open(QuizRoute()),
                  ),
                  _ToolCard(
                    icon: Icons.map_rounded,
                    title: s.mapTitle,
                    text: s.mapTeaser,
                    onTap: () => nav.open(MapRoute()),
                  ),
                  _ToolCard(
                    icon: Icons.translate_rounded,
                    title: s.phrasebookTitle,
                    text: s.phrasebookTeaser,
                    onTap: () => nav.open(PhrasebookRoute()),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (nextFestival != null || factItem != null) ...[
          const SizedBox(height: webSectionGap),
          WebContainer(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (nextFestival != null)
                    Expanded(
                      child: _NextFestival(festival: nextFestival, onAll: () => nav.selectTab(TopLevelTab.festivals)),
                    ),
                  if (nextFestival != null && factItem != null) const SizedBox(width: 24),
                  if (factItem != null)
                    Expanded(
                      child: _Fact(item: factItem, index: factIndex),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  static CulturalItem? _cover(List<CulturalItem> items, CultureCategory c) {
    final inCategory = items.where((i) => i.category == c);
    return inCategory.where((i) => i.isFeatured).firstOrNull ?? inCategory.firstOrNull;
  }

  static String _countLine(BuildContext context, List<CulturalItem> items, Set<String> learned, CultureCategory c) {
    final inCategory = items.where((i) => i.category == c).toList();
    final count = context.s.itemCount(inCategory.length);
    final done = inCategory.where((i) => learned.contains(i.id)).length;
    return done > 0 ? context.s.tileLearned(count, done) : count;
  }
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.hero, required this.totalItems});

  final CulturalItem hero;
  final int totalItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final nav = ref.read(navigatorProvider.notifier);
    final height = (MediaQuery.sizeOf(context).height * 0.78).clamp(520.0, 720.0);
    final credit = hero.imageCredit;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ItemPhoto(item: hero, fallbackIconSize: 320),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.78),
                  Colors.black.withValues(alpha: 0.35),
                  Colors.transparent,
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.6, 1],
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
              ),
            ),
          ),
          WebContainer(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.homeTitleSubtitle.toUpperCase(),
                        style: t.webEyebrow.copyWith(color: const Color(0xFFF3C148), fontSize: 15),
                      ),
                      const SizedBox(height: 16),
                      Text(s.homeTitle, style: t.webDisplay.copyWith(color: Colors.white, fontSize: 72)),
                      const SizedBox(height: 20),
                      Text(
                        s.homeIntro(totalItems),
                        style: t.webLead.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 21),
                      ),
                      const SizedBox(height: 36),
                      _HeroSearch(onTap: () => nav.openExplore(focusSearch: true)),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => nav.selectTab(TopLevelTab.explore),
                            icon: const Icon(Icons.explore_rounded),
                            label: Text(s.startExploring),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                              textStyle: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => nav.open(QuizRoute()),
                            icon: const Icon(Icons.quiz_rounded),
                            label: Text(s.quizTitle),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                              textStyle: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (credit != null)
            Positioned(
              right: 24,
              bottom: 16,
              child: Text(
                s.photoCredit(credit.author, credit.license),
                style: t.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroSearch extends StatelessWidget {
  const _HeroSearch({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    const ink = Color(0xFF3A3A3A);
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: context.s.homeSearchHint,
      builder: (hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 64,
        constraints: const BoxConstraints(maxWidth: 560),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: hovered ? 0.35 : 0.2),
              blurRadius: hovered ? 28 : 18,
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: ink, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                context.s.homeSearchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.titleMedium?.copyWith(color: ink.withValues(alpha: 0.7)),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black26),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('Ctrl K', style: t.textTheme.labelMedium?.copyWith(color: ink.withValues(alpha: 0.7))),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedBento extends ConsumerWidget {
  const _FeaturedBento({required this.items});

  final List<CulturalItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.read(navigatorProvider.notifier);
    final s = context.s;
    Widget tile(CulturalItem item, {bool large = false}) => WebPhotoTile(
      item: item,
      large: large,
      eyebrow: item.category.shortName(s),
      title: item.localTitle(context),
      subtitle: item.otherTitle(context),
      onTap: () => nav.openDetail(item.id, fromList: false),
    );
    final rest = items.skip(1).toList();
    return SizedBox(
      height: 560,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: tile(items.first, large: true)),
          if (rest.isNotEmpty) ...[
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  for (var row = 0; row < rest.length; row += 2) ...[
                    if (row > 0) const SizedBox(height: 20),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: tile(rest[row])),
                          const SizedBox(width: 20),
                          Expanded(child: row + 1 < rest.length ? tile(rest[row + 1]) : const SizedBox()),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.icon, required this.title, required this.text, required this.onTap});

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return WebCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: t.colorScheme.primaryContainer, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 28, color: t.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(height: 24),
          Text(title, style: t.webCardTitle),
          const SizedBox(height: 8),
          Text(text, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.5)),
          const SizedBox(height: 20),
          Icon(Icons.arrow_forward_rounded, color: t.colorScheme.primary),
        ],
      ),
    );
  }
}

class _NextFestival extends ConsumerWidget {
  const _NextFestival({required this.festival, required this.onAll});

  final CulturalItem festival;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    return WebCard(
      onTap: () => ref.read(navigatorProvider.notifier).openDetail(festival.id, fromList: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.nextFestivalSubtitle.toUpperCase(), style: t.webEyebrow),
          const SizedBox(height: 8),
          Text(s.nextFestival, style: t.webSectionTitle.copyWith(fontSize: 26)),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateBadge(festival: festival),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(festival.localTitle(context), style: t.webCardTitle),
                    Text(
                      festival.otherTitle(context),
                      style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      festival.localShortDescription(context),
                      style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(height: 20),
          WebArrowLink(label: s.allFestivals, onTap: onAll),
        ],
      ),
    );
  }
}

class _Fact extends ConsumerWidget {
  const _Fact({required this.item, required this.index});

  final CulturalItem item;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final facts = item.localFunFacts(context);
    final on = t.colorScheme.onPrimaryContainer;
    return WebCard(
      color: t.colorScheme.primaryContainer,
      onTap: () => ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: on),
              const SizedBox(width: 10),
              Text(context.s.didYouKnow, style: t.webSectionTitle.copyWith(fontSize: 26, color: on)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            index < facts.length ? facts[index] : item.funFacts[index],
            style: t.webLead.copyWith(color: on, fontSize: 20),
          ),
          const Spacer(),
          const SizedBox(height: 20),
          WebArrowLink(
            label: item.localTitle(context),
            color: on,
            onTap: () {
              ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: false);
            },
          ),
        ],
      ),
    );
  }
}
