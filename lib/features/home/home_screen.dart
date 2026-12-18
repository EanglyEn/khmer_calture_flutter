import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/item_cards.dart';
import 'package:khmer_calture/core/widgets/section_header.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/home/widgets/category_tile.dart';
import 'package:khmer_calture/features/home/widgets/home_cards.dart';
import 'package:khmer_calture/features/home/widgets/home_header.dart';
import 'package:khmer_calture/l10n/localized.dart';

const _heroItemId = 'angkor_wat';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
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
          return CategorySummary(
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

    final look = KhmerTheme.of(context).style.homeHeader;
    final lightIcons = look != HomeHeaderLook.plain && !_headerScrolledAway;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final shortcuts = [
      ShortcutCard(
        icon: Icons.quiz_rounded,
        title: s.quizTitle,
        subtitle: s.quizTeaser,
        onTap: () => nav.open(QuizRoute()),
      ),
      ShortcutCard(
        icon: Icons.map_rounded,
        title: s.mapTitle,
        subtitle: s.mapTeaser,
        onTap: () => nav.open(MapRoute()),
      ),
      ShortcutCard(
        icon: Icons.translate_rounded,
        title: s.phrasebookTitle,
        subtitle: s.phrasebookTeaser,
        onTap: () => nav.open(PhrasebookRoute()),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightIcons || dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final side = centeredSidePadding(constraints.maxWidth, contentMaxWidth, min: 20);
              final inner = constraints.maxWidth - 2 * side;
              final roomy = inner >= 720;
              final twoColumns = inner >= 960;
              final headerPadding = EdgeInsets.fromLTRB(side, 8, side - 12, 8);
              final sectionPadding = EdgeInsets.fromLTRB(side, 28, side - 12, 8);
              final sides = EdgeInsets.symmetric(horizontal: side);
              final centred = side > 20;
              final carouselOuter = centred ? sides : EdgeInsets.zero;
              final carouselInner = centred ? EdgeInsets.zero : sides;

              final nextFestivalSection = nextFestival == null
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: s.nextFestival,
                          subtitle: s.nextFestivalSubtitle,
                          actionLabel: s.allFestivals,
                          onAction: () => nav.selectTab(TopLevelTab.festivals),
                          padding: twoColumns ? const EdgeInsets.fromLTRB(0, 28, 0, 8) : sectionPadding,
                        ),
                        Padding(
                          padding: twoColumns ? EdgeInsets.zero : sides,
                          child: NextFestivalCard(festival: nextFestival, onTap: () => openItem(nextFestival)),
                        ),
                      ],
                    );
              final factCard = factItem == null
                  ? null
                  : FactOfTheDayCard(item: factItem, index: factIndex, onTap: () => openItem(factItem));

              return ListView(
                controller: _scroll,
                padding: EdgeInsets.only(bottom: bottomListPadding(context)),
                children: [
                  HomeHeader(hero: hero, totalItems: items.length, side: side),
                  if (recent.isNotEmpty) ...[
                    SectionHeader(title: s.recentlyViewed, subtitle: s.recentlyViewedSubtitle, padding: headerPadding),
                    Padding(
                      padding: carouselOuter,
                      child: _HorizontalList(
                        padding: carouselInner,
                        children: [for (final item in recent) CompactItemCard(item: item, onTap: () => openItem(item))],
                      ),
                    ),
                  ],
                  if (featured.isNotEmpty) ...[
                    SectionHeader(title: s.featured, subtitle: s.featuredSubtitle, padding: headerPadding),
                    Container(
                      height: roomy ? 220 : 180,
                      padding: carouselOuter,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: carouselInner,
                        itemCount: featured.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => SizedBox(
                          width: roomy ? 320 : 260,
                          child: FeaturedCard(item: featured[i], onTap: () => openItem(featured[i])),
                        ),
                      ),
                    ),
                  ],
                  SectionHeader(
                    title: s.exploreByCategory,
                    subtitle: s.exploreByCategorySubtitle,
                    padding: sectionPadding,
                  ),
                  Padding(
                    padding: sides.copyWith(top: 6),
                    child: TileGrid(
                      columns: roomy ? 5 : 2,
                      children: [for (final c in categories) CategoryTile(summary: c)],
                    ),
                  ),
                  SectionHeader(title: s.moreToDiscover, subtitle: s.moreToDiscoverSubtitle, padding: sectionPadding),
                  Padding(
                    padding: sides,
                    child: roomy
                        ? TileGrid(columns: 3, children: shortcuts)
                        : Column(
                            children: [
                              for (final (i, card) in shortcuts.indexed) ...[
                                if (i > 0) const SizedBox(height: 10),
                                card,
                              ],
                            ],
                          ),
                  ),
                  if (twoColumns && nextFestivalSection != null && factCard != null)
                    Padding(
                      padding: sides,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: nextFestivalSection),
                          const SizedBox(width: 16),
                          Expanded(child: factCard),
                        ],
                      ),
                    )
                  else ...[
                    ?nextFestivalSection,
                    if (factCard != null) Padding(padding: sides.copyWith(top: 28), child: factCard),
                  ],
                ],
              );
            },
          ),
          _StatusBarScrim(
            visible: _headerScrolledAway,
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
          ),
        ],
      ),
    );
  }
}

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
  const _HorizontalList({required this.padding, required this.children});

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: padding,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 12), children[i]],
        ],
      ),
    ),
  );
}
