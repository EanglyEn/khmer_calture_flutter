import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../data/search_matcher.dart';
import '../../l10n/localized.dart';
import '../components/common.dart';
import '../navigation.dart';
import '../screens/explore_screen.dart';
import '../screens/festivals_screen.dart';
import 'web_widgets.dart';

/// Explore on the website: a large search field, category and era filters, and a grid of cards.
class WebExplorePage extends StatefulWidget {
  const WebExplorePage({super.key, required this.route});
  final ExploreRoute route;

  @override
  State<WebExplorePage> createState() => _WebExplorePageState();
}

class _WebExplorePageState extends State<WebExplorePage> {
  late final _search = TextEditingController(text: widget.route.query);
  final _focus = FocusNode();
  late CultureCategory? _category = widget.route.category;
  HistoricalPeriod? _era;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    if (widget.route.focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _hasFilters => _search.text.trim().isNotEmpty || _category != null || _era != null;

  void _clearFilters() => setState(() {
        _search.clear();
        _category = null;
        _era = null;
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final items = context.watch<AppState>().items;
    final query = _search.text.trim();
    final filtered = items
        .where((i) =>
            (_category == null || i.category == _category) &&
            (_era == null || _era!.matches(i.historicalEra)) &&
            SearchMatcher.matches(i, query))
        .toList();

    return WebPage(children: [
      WebPageHeader(
        eyebrow: s.exploreSubtitle,
        title: _category?.localName(context) ?? s.exploreTitle,
        // Category descriptions are only written in English.
        intro: context.isKhmer ? null : _category?.description,
      ),
      WebContainer(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: TextField(
              controller: _search,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              style: t.textTheme.titleMedium,
              decoration: InputDecoration(
                hintText: s.exploreSearchHint,
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Icon(Icons.search_rounded, size: 26),
                ),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(tooltip: s.clearSearch, icon: const Icon(Icons.clear_rounded), onPressed: _search.clear),
                filled: true,
                fillColor: t.colorScheme.surfaceContainerHigh,
                contentPadding: const EdgeInsets.symmetric(vertical: 22),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: t.colorScheme.primary, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            ChoiceChip(
              label: Text(s.filterAll),
              selected: _category == null,
              onSelected: (_) => setState(() => _category = null),
            ),
            for (final c in CultureCategory.values)
              ChoiceChip(
                avatar: c.icon(size: 18, color: _category == c ? t.colorScheme.onPrimary : t.colorScheme.onSurfaceVariant),
                label: Text(c.shortName(s)),
                showCheckmark: false,
                selected: _category == c,
                selectedColor: t.colorScheme.primary,
                labelStyle: _category == c ? TextStyle(color: t.colorScheme.onPrimary) : null,
                onSelected: (_) => setState(() => _category = _category == c ? null : c),
              ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            EraFilter(selected: _era, onSelect: (e) => setState(() => _era = e)),
            const SizedBox(width: 16),
            Text(s.resultCount(filtered.length),
                style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const Spacer(),
            if (_hasFilters) TextButton.icon(onPressed: _clearFilters, icon: const Icon(Icons.close_rounded), label: Text(s.clear)),
          ]),
          const SizedBox(height: 40),
          if (filtered.isEmpty)
            Center(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: s.nothingFound,
                message: s.nothingFoundMessage,
                actionLabel: s.clearFilters,
                onAction: _clearFilters,
              ),
            )
          else
            WebGrid(children: [for (final item in filtered) WebItemCard(key: ValueKey(item.id), item: item)]),
        ]),
      ),
    ]);
  }
}

/// Festivals on the website: season filters and a grid of festival cards, the next one first.
class WebFestivalsPage extends StatefulWidget {
  const WebFestivalsPage({super.key});

  @override
  State<WebFestivalsPage> createState() => _WebFestivalsPageState();
}

class _WebFestivalsPageState extends State<WebFestivalsPage> {
  Season _season = Season.all;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final month = DateTime.now().month;
    final all = context.watch<AppState>().items.where((i) => i.category == CultureCategory.festivals).toList();
    final next = FestivalCalendar.nextFestival(all, month);
    final festivals = FestivalCalendar.sortByUpcoming(all.where((i) => matchesSeason(i, _season)).toList(), month);

    String label(Season season) => switch (season) {
          Season.all => s.seasonAll,
          Season.dry => s.seasonDry,
          Season.monsoon => s.seasonMonsoon,
          Season.lunar => s.seasonLunar,
        };

    return WebPage(children: [
      WebPageHeader(eyebrow: s.festivalsSubtitle, title: s.festivalsTitle, intro: s.festivalsIntro),
      WebContainer(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final season in Season.values)
              ChoiceChip(
                label: Text(label(season)),
                selected: _season == season,
                onSelected: (_) => setState(() => _season = season),
              ),
          ]),
          const SizedBox(height: 40),
          if (festivals.isEmpty)
            Center(
              child: EmptyState(
                icon: Icons.event_busy_rounded,
                title: s.noFestivalsTitle,
                message: s.noFestivalsMessage,
                actionLabel: s.showAll,
                onAction: () => setState(() => _season = Season.all),
              ),
            )
          else
            WebGrid(
              minCard: 380,
              maxColumns: 2,
              gap: 24,
              children: [
                for (final f in festivals)
                  FestivalCard(key: ValueKey(f.id), item: f, isNext: f.id == next?.id, isSelected: false),
              ],
            ),
        ]),
      ),
    ]);
  }
}

/// The wishlist on the website: the hearted items as cards, each with a heart to remove it.
class WebWishlistPage extends StatelessWidget {
  const WebWishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final state = context.watch<AppState>();
    final nav = context.read<AppNavigator>();
    final items = state.items.where((i) => state.wishlistIds.contains(i.id)).toList()
      ..sort((a, b) => a.title.compareTo(b.title));

    return WebPage(children: [
      WebPageHeader(
        eyebrow: s.wishlistSubtitle,
        title: s.wishlistTitle,
        intro: items.isEmpty ? null : s.itemCount(items.length),
      ),
      WebContainer(
        child: items.isEmpty
            ? Center(
                child: EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: s.wishlistEmptyTitle,
                  message: s.wishlistEmptyMessage,
                  actionLabel: s.startExploring,
                  onAction: () => nav.selectTab(TopLevelTab.explore),
                ),
              )
            : WebGrid(children: [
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
                        onPressed: () => state.toggleWishlist(item.id),
                      ),
                    ),
                  ),
              ]),
      ),
    ]);
  }
}
