import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.festival});

  final CulturalItem festival;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context);
    final days = FestivalCalendar.dayBadge(festival);
    return ClipRRect(
      borderRadius: BorderRadius.circular(k.style.cornerSmall),
      child: Container(
        width: 68,
        color: t.colorScheme.surfaceContainerLowest,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(gradient: k.artwork.gradient),
              alignment: Alignment.center,
              child: Text(
                FestivalCalendar.monthBadge(festival, context.s.shortMonths),
                style: t.textTheme.labelMedium?.copyWith(color: Colors.white),
                maxLines: 1,
              ),
            ),
            if (days != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(days, style: t.textTheme.titleMedium, maxLines: 1),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.dark_mode_rounded, size: 14, color: k.artwork.start),
                    const SizedBox(width: 3),
                    Flexible(child: Text(context.s.lunar, style: t.textTheme.labelMedium, maxLines: 1)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
