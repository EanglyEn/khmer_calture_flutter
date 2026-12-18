import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/web_cards.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/search_matcher.dart';
import 'package:khmer_calture/features/explore/explore_screen.dart';
import 'package:khmer_calture/l10n/localized.dart';

class WebExplorePage extends ConsumerStatefulWidget {
  const WebExplorePage({super.key, required this.route});

  final ExploreRoute route;

  @override
  ConsumerState<WebExplorePage> createState() => _WebExplorePageState();
}

class _WebExplorePageState extends ConsumerState<WebExplorePage> {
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
    final items = ref.watch(appStateProvider).items;
    final query = _search.text.trim();
    final filtered = items
        .where(
          (i) =>
              (_category == null || i.category == _category) &&
              (_era == null || _era!.matches(i.historicalEra)) &&
              SearchMatcher.matches(i, query),
        )
        .toList();

    return WebPage(
      sections: [
        WebPageHeader(
          eyebrow: s.exploreSubtitle,
          title: _category?.localName(context) ?? s.exploreTitle,
          intro: context.lang == Lang.en ? _category?.description : null,
        ),
        WebContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        : IconButton(
                            tooltip: s.clearSearch,
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: _search.clear,
                          ),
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text(s.filterAll),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final c in CultureCategory.values)
                    ChoiceChip(
                      avatar: c.icon(
                        size: 18,
                        color: _category == c ? t.colorScheme.onPrimary : t.colorScheme.onSurfaceVariant,
                      ),
                      label: Text(c.shortName(s)),
                      showCheckmark: false,
                      selected: _category == c,
                      selectedColor: t.colorScheme.primary,
                      labelStyle: _category == c ? TextStyle(color: t.colorScheme.onPrimary) : null,
                      onSelected: (_) => setState(() => _category = _category == c ? null : c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  EraFilter(selected: _era, onSelect: (e) => setState(() => _era = e)),
                  const SizedBox(width: 16),
                  Text(
                    s.resultCount(filtered.length),
                    style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                  const Spacer(),
                  if (_hasFilters)
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.close_rounded),
                      label: Text(s.clear),
                    ),
                ],
              ),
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
                ),
            ],
          ),
        ),
      ],
      grid: [for (final item in filtered) WebItemCard(key: ValueKey(item.id), item: item)],
    );
  }
}
