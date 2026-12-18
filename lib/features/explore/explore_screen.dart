import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/item_cards.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/search_matcher.dart';
import 'package:khmer_calture/l10n/localized.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, required this.route, this.selectedItemId});

  final ExploreRoute route;

  final String? selectedItemId;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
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
    final k = KhmerTheme.of(context);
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

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.exploreTitle, style: t.textTheme.headlineMedium),
                Text(s.exploreSubtitle, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _search,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _focus.unfocus(),
              decoration: InputDecoration(
                hintText: s.exploreSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: s.clearSearch,
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: _search.clear,
                      ),
                filled: true,
                fillColor: t.colorScheme.surfaceContainerHighest.withValues(alpha: _focus.hasFocus ? 0.85 : 0.7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(k.style.cornerLarge),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: Text(s.filterAll),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in CultureCategory.values) ...[
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text(c.shortName(s)),
                    avatar: c.icon(size: 18, color: _category == c ? Colors.white : t.colorScheme.onSurfaceVariant),
                    showCheckmark: false,
                    selected: _category == c,
                    selectedColor: k.artwork.start,
                    labelStyle: _category == c ? const TextStyle(color: Colors.white) : null,
                    onSelected: (_) => setState(() => _category = _category == c ? null : c),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(
              children: [
                Flexible(
                  child: EraFilter(selected: _era, onSelect: (e) => setState(() => _era = e)),
                ),
                const Spacer(),
                Text(
                  s.resultCount(filtered.length),
                  maxLines: 1,
                  style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
                if (_hasFilters)
                  TextButton(onPressed: _clearFilters, child: Text(s.clear))
                else
                  const SizedBox(width: 8),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: s.nothingFound,
                      message: s.nothingFoundMessage,
                      actionLabel: s.clearFilters,
                      onAction: _clearFilters,
                    ),
                  )
                : ListView.separated(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(16, 8, 16, bottomListPadding(context)),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      return ItemRow(
                        key: ValueKey(item.id),
                        item: item,
                        selected: item.id == widget.selectedItemId,
                        onTap: () {
                          _focus.unfocus();
                          ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: true);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class EraFilter extends StatelessWidget {
  const EraFilter({super.key, required this.selected, required this.onSelect});

  final HistoricalPeriod? selected;
  final ValueChanged<HistoricalPeriod?> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: () => onSelect(null), child: Text(s.anyEra)),
        for (final p in HistoricalPeriod.values) MenuItemButton(onPressed: () => onSelect(p), child: Text(p.label(s))),
      ],
      builder: (context, controller, _) => FilterChip(
        selected: selected != null,
        showCheckmark: false,
        avatar: const Icon(Icons.history_rounded, size: 18),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(selected?.label(s) ?? s.anyEra, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const Icon(Icons.arrow_drop_down_rounded, size: 18),
          ],
        ),
        onSelected: (_) => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
