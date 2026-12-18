import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/date_badge.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class NextFestivalCard extends StatelessWidget {
  const NextFestivalCard({super.key, required this.festival, required this.onTap});

  final CulturalItem festival;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return StyledCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          DateBadge(festival: festival),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(festival.localTitle(context), style: t.textTheme.titleMedium),
                Text(
                  festival.otherTitle(context),
                  style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  festival.localShortDescription(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class FactOfTheDayCard extends StatelessWidget {
  const FactOfTheDayCard({super.key, required this.item, required this.index, required this.onTap});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, size: 20, color: t.colorScheme.primary),
              const SizedBox(width: 8),
              Text(context.s.didYouKnow, style: t.textTheme.titleSmall?.copyWith(color: onContainer)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            index < facts.length ? facts[index] : item.funFacts[index],
            style: t.textTheme.bodyLarge?.copyWith(color: onContainer),
          ),
          const SizedBox(height: 10),
          Text(
            context.s.factFrom(item.localTitle(context)),
            style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

class ShortcutCard extends StatelessWidget {
  const ShortcutCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});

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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
            child: Icon(icon, color: t.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.textTheme.titleMedium),
                Text(subtitle, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
