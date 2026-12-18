import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/widgets/date_badge.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/festivals/season.dart';
import 'package:khmer_calture/l10n/localized.dart';

class FestivalsScreen extends ConsumerStatefulWidget {
  const FestivalsScreen({super.key, this.selectedItemId});

  final String? selectedItemId;

  @override
  ConsumerState<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends ConsumerState<FestivalsScreen> {
  Season _season = Season.all;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final month = DateTime.now().month;
    final all = ref.watch(appStateProvider).items.where((i) => i.category == CultureCategory.festivals).toList();
    final next = FestivalCalendar.nextFestival(all, month);
    final festivals = FestivalCalendar.sortByUpcoming(all.where((i) => matchesSeason(i, _season)).toList(), month);

    String label(Season season) => switch (season) {
      Season.all => s.seasonAll,
      Season.dry => s.seasonDry,
      Season.monsoon => s.seasonMonsoon,
      Season.lunar => s.seasonLunar,
    };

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
                Text(s.festivalsTitle, style: t.textTheme.headlineMedium),
                Text(s.festivalsSubtitle, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
                const SizedBox(height: 4),
                Text(s.festivalsIntro, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                for (final season in Season.values) ...[
                  if (season != Season.all) const SizedBox(width: 8),
                  FilterChip(
                    label: Text(label(season)),
                    selected: _season == season,
                    onSelected: (_) => setState(() => _season = season),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: festivals.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: s.noFestivalsTitle,
                      message: s.noFestivalsMessage,
                      actionLabel: s.showAll,
                      onAction: () => setState(() => _season = Season.all),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, bottomListPadding(context)),
                    itemCount: festivals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => FestivalCard(
                      key: ValueKey(festivals[i].id),
                      item: festivals[i],
                      isNext: festivals[i].id == next?.id,
                      isSelected: festivals[i].id == widget.selectedItemId,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class FestivalCard extends ConsumerWidget {
  const FestivalCard({super.key, required this.item, required this.isNext, required this.isSelected});

  final CulturalItem item;
  final bool isNext;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final details = item.details;
    return StyledCard(
      onTap: () => ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: true),
      color: isSelected ? t.colorScheme.primaryContainer : null,
      borderColor: isNext ? t.colorScheme.primary : null,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DateBadge(festival: item),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isNext)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      context.s.comingUpNext,
                      style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.primary),
                    ),
                  ),
                Text(item.localTitle(context), style: t.textTheme.titleMedium),
                Text(item.otherTitle(context), style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
                const SizedBox(height: 6),
                Text(
                  item.localShortDescription(context),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
                if (details is FestivalDetails) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule_rounded, size: 14),
                        const SizedBox(width: 4),
                        Text(context.s.dayCount(details.durationDays), style: t.textTheme.labelMedium),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
