import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/festivals/festivals_screen.dart';
import 'package:khmer_calture/features/festivals/season.dart';
import 'package:khmer_calture/l10n/localized.dart';

class WebFestivalsPage extends ConsumerStatefulWidget {
  const WebFestivalsPage({super.key});

  @override
  ConsumerState<WebFestivalsPage> createState() => _WebFestivalsPageState();
}

class _WebFestivalsPageState extends ConsumerState<WebFestivalsPage> {
  Season _season = Season.all;

  @override
  Widget build(BuildContext context) {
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

    return WebPage(
      sections: [
        WebPageHeader(eyebrow: s.festivalsSubtitle, title: s.festivalsTitle, intro: s.festivalsIntro),
        WebContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final season in Season.values)
                    ChoiceChip(
                      label: Text(label(season)),
                      selected: _season == season,
                      onSelected: (_) => setState(() => _season = season),
                    ),
                ],
              ),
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
                ),
            ],
          ),
        ),
      ],
      gridMinCard: 380,
      gridMaxColumns: 2,
      gridGap: 24,
      grid: [
        for (final f in festivals)
          FestivalCard(key: ValueKey(f.id), item: f, isNext: f.id == next?.id, isSelected: false),
      ],
    );
  }
}
