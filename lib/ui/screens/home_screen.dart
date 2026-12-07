import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../../theme/theme.dart';
import '../app_shell.dart';
import '../components/background.dart';
import '../components/common.dart';
import '../navigation.dart';
import 'settings_sheet.dart';

/// Item whose photo fills the Home header.
const _heroItemId = 'angkor_wat';

class _CategorySummary {
  _CategorySummary(this.category, this.itemCount, this.learnedCount, this.cover);
  final CultureCategory category;
  final int itemCount;
  final int learnedCount;
  final CulturalItem? cover;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  bool _headerScrolledAway = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final away = _scroll.offset > 200;
      if (away != _headerScrolledAway) setState(() => _headerScrolledAway = away);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final nav = context.read<AppNavigator>();
    final s = context.s;
    final items = state.items;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays + 1;

    final hero = items.where((i) => i.id == _heroItemId).firstOrNull ?? items.where((i) => i.isFeatured).firstOrNull;
    final featured = items.where((i) => i.isFeatured).toList();
    final recent = [for (final id in state.recentIds) ?state.itemById(id)];
    final categories = [
      for (final c in CultureCategory.values)
        () {
          final inCategory = items.where((i) => i.category == c).toList();
          return _CategorySummary(
            c,
            inCategory.length,
            inCategory.where((i) => state.learnedIds.contains(i.id)).length,
            inCategory.where((i) => i.isFeatured).firstOrNull ?? inCategory.firstOrNull,
          );
        }(),
    ];
    final festivals = items.where((i) => i.category == CultureCategory.festivals).toList();
    final nextFestival = FestivalCalendar.nextFestival(festivals, now.month);
    final withFacts = items.where((i) => i.funFacts.isNotEmpty).toList();
    final factItem = withFacts.isEmpty ? null : withFacts[dayOfYear % withFacts.length];
    final factIndex = factItem == null ? 0 : dayOfYear % factItem.funFacts.length;

    void openItem(CulturalItem item) => nav.openDetail(item.id, fromList: false);
    const sectionPadding = EdgeInsets.fromLTRB(20, 28, 8, 8);

    final look = KhmerTheme.of(context).style.homeHeader;
    final lightIcons = look != HomeHeaderLook.plain && !_headerScrolledAway;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightIcons || dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Stack(children: [
        ListView(
          controller: _scroll,
          padding: EdgeInsets.only(bottom: bottomListPadding(context)),
          children: [
            _HomeHeader(hero: hero, totalItems: items.length),
            if (recent.isNotEmpty) ...[
              SectionHeader(title: s.recentlyViewed, subtitle: s.recentlyViewedSubtitle),
              _HorizontalList(children: [
                for (final item in recent) CompactItemCard(item: item, onTap: () => openItem(item)),
              ]),
            ],
            if (featured.isNotEmpty) ...[
              SectionHeader(title: s.featured, subtitle: s.featuredSubtitle),
              SizedBox(
                height: 180,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: featured.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => SizedBox(
                    width: 260,
                    child: FeaturedCard(item: featured[i], onTap: () => openItem(featured[i])),
                  ),
                ),
              ),
            ],
            SectionHeader(title: s.exploreByCategory, subtitle: s.exploreByCategorySubtitle, padding: sectionPadding),
            for (var i = 0; i < categories.length; i += 2)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(children: [
                  Expanded(child: _CategoryTile(summary: categories[i])),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < categories.length ? _CategoryTile(summary: categories[i + 1]) : const SizedBox(),
                  ),
                ]),
              ),
            SectionHeader(title: s.moreToDiscover, subtitle: s.moreToDiscoverSubtitle, padding: sectionPadding),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                _ShortcutCard(icon: Icons.quiz_rounded, title: s.quizTitle, subtitle: s.quizTeaser, onTap: () => nav.open(QuizRoute())),
                const SizedBox(height: 10),
                _ShortcutCard(icon: Icons.map_rounded, title: s.mapTitle, subtitle: s.mapTeaser, onTap: () => nav.open(MapRoute())),
                const SizedBox(height: 10),
                _ShortcutCard(
                  icon: Icons.translate_rounded,
                  title: s.phrasebookTitle,
                  subtitle: s.phrasebookTeaser,
                  onTap: () => nav.open(PhrasebookRoute()),
                ),
              ]),
            ),
            if (nextFestival != null) ...[
              SectionHeader(
                title: s.nextFestival,
                subtitle: s.nextFestivalSubtitle,
                actionLabel: s.allFestivals,
                onAction: () => nav.selectTab(TopLevelTab.festivals),
                padding: sectionPadding,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _NextFestivalCard(festival: nextFestival, onTap: () => openItem(nextFestival)),
              ),
            ],
            if (factItem != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: _FactOfTheDayCard(item: factItem, index: factIndex, onTap: () => openItem(factItem)),
              ),
          ],
        ),
        // Once the photo header has scrolled off, a translucent bar keeps the status bar readable.
        _StatusBarScrim(visible: _headerScrolledAway, color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92)),
      ]),
    );
  }
}

/// A solid bar behind the status bar, so scrolling content doesn't show through the clock.
class _StatusBarScrim extends StatelessWidget {
  const _StatusBarScrim({required this.visible, required this.color});
  final bool visible;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Container(height: MediaQuery.paddingOf(context).top, color: color),
          ),
        ),
      );
}

class _HorizontalList extends StatelessWidget {
  const _HorizontalList({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 12), children[i]],
          ]),
        ),
      );
}

/// The top of Home in the style's look: the Angkor Wat photo, a patterned colour banner, or plain.
/// Each has the title, settings button, intro and a search bar.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.hero, required this.totalItems});
  final CulturalItem? hero;
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context);
    final s = context.s;
    final look = k.style.homeHeader;
    final onDark = look != HomeHeaderLook.plain;
    final content = onDark ? Colors.white : t.colorScheme.onSurface;
    final fadeTo = backgroundTopColor(context);
    final nav = context.read<AppNavigator>();

    final Widget? backdrop = switch (look) {
      HomeHeaderLook.photo => Stack(fit: StackFit.expand, children: [
          if (hero != null) ItemPhoto(item: hero!, fallbackIconSize: 220),
          // Darkens the photo at the top (status bar, text) and fades into the page background.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.35, 0.72, 0.86, 1],
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.45),
                  fadeTo.withValues(alpha: 0.6),
                  fadeTo,
                ],
              ),
            ),
          ),
        ]),
      HomeHeaderLook.banner => ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(k.style.cornerLarge)),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: k.artwork.gradient),
            child: PatternOverlay(art: k.style.background, color: Colors.white.withValues(alpha: 0.14)),
          ),
        ),
      HomeHeaderLook.plain => null,
    };

    final credit = hero?.imageCredit;
    final column = Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 12,
        8,
        switch (look) { HomeHeaderLook.photo => 72, HomeHeaderLook.banner => 28, HomeHeaderLook.plain => 12 },
      ),
      child: IconTheme(
        data: IconThemeData(color: content),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: content),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const AppLogo(size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.homeTitle, style: t.textTheme.headlineSmall?.copyWith(color: content)),
                  Text(s.homeTitleSubtitle,
                      style: t.textTheme.titleSmall?.copyWith(
                          color: onDark ? Colors.white.withValues(alpha: 0.85) : t.colorScheme.primary)),
                ]),
              ),
              IconButton(
                tooltip: s.settings,
                icon: Icon(Icons.settings_rounded, color: content),
                onPressed: () => showSettingsSheet(context),
              ),
            ]),
            const SizedBox(height: 36),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(s.homeIntro(totalItems), style: t.textTheme.titleMedium?.copyWith(color: content)),
            ),
            const SizedBox(height: 18),
            // Looks like a search field; opens Explore where the real search lives.
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Material(
                color: onDark ? Colors.white.withValues(alpha: 0.2) : t.colorScheme.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(k.style.cornerLarge),
                  side: onDark ? BorderSide(color: Colors.white.withValues(alpha: 0.4)) : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => nav.openExplore(focusSearch: true),
                  child: SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(children: [
                        Icon(Icons.search_rounded, color: content),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.homeSearchHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.textTheme.bodyLarge?.copyWith(color: content.withValues(alpha: onDark ? 0.9 : 0.7)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            // Photo credit, only when the photo is shown (required by its licence).
            if (credit != null && look == HomeHeaderLook.photo) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 12),
                child: Text(
                  s.photoCredit(credit.author, credit.license),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                ),
              ),
            ],
          ]),
        ),
      ),
    );

    if (backdrop == null) return column;
    return Stack(children: [Positioned.fill(child: backdrop), column]);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.summary});
  final _CategorySummary summary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context);
    final s = context.s;
    final count = s.itemCount(summary.itemCount);
    final overlay = Stack(fit: StackFit.expand, children: [
      // Tinted at the bottom so the white text is always readable.
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withValues(alpha: 0.15), k.artwork.end.withValues(alpha: 0.92)],
          ),
        ),
      ),
      Positioned(left: 14, top: 14, child: summary.category.icon(size: 26, color: Colors.white)),
      Positioned(
        left: 14,
        right: 14,
        bottom: 14,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(summary.category.localName(context),
              style: t.textTheme.titleSmall?.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          Text(summary.learnedCount > 0 ? s.tileLearned(count, summary.learnedCount) : count,
              style: t.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
        ]),
      ),
    ]);
    return SizedBox(
      height: 116,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(k.style.cornerMedium),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.read<AppNavigator>().openExplore(category: summary.category),
            child: summary.cover != null
                ? ItemPhoto(item: summary.cover!, fallbackIconSize: 110, overlay: overlay)
                : Stack(fit: StackFit.expand, children: [
                    CategoryArtwork(category: summary.category, watermarkSize: 110, showBadgeIcon: false),
                    overlay,
                  ]),
          ),
        ),
      ),
    );
  }
}

class _NextFestivalCard extends StatelessWidget {
  const _NextFestivalCard({required this.festival, required this.onTap});
  final CulturalItem festival;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return StyledCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        DateBadge(festival: festival),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(festival.localTitle(context), style: t.textTheme.titleMedium),
            Text(festival.otherTitle(context), style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
            const SizedBox(height: 4),
            Text(festival.localShortDescription(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
      ]),
    );
  }
}

class _FactOfTheDayCard extends StatelessWidget {
  const _FactOfTheDayCard({required this.item, required this.index, required this.onTap});
  final CulturalItem item;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final facts = item.localFunFacts(context);
    final onContainer = t.colorScheme.onPrimaryContainer;
    return StyledCard(
      onTap: onTap,
      color: t.colorScheme.primaryContainer,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.lightbulb_rounded, size: 20, color: t.colorScheme.primary),
          const SizedBox(width: 8),
          Text(context.s.didYouKnow, style: t.textTheme.titleSmall?.copyWith(color: onContainer)),
        ]),
        const SizedBox(height: 10),
        Text(index < facts.length ? facts[index] : item.funFacts[index],
            style: t.textTheme.bodyLarge?.copyWith(color: onContainer)),
        const SizedBox(height: 10),
        Text(context.s.factFrom(item.localTitle(context)),
            style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
      ]),
    );
  }
}

/// A shortcut to a learning screen: icon, title and one line about it.
class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return StyledCard(
      onTap: onTap,
      radius: KhmerTheme.of(context).style.cornerMedium,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
          child: Icon(icon, color: t.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.titleMedium),
            Text(subtitle, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
      ]),
    );
  }
}
