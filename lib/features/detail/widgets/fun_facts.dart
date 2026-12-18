import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/l10n/localized.dart';

class FunFacts extends StatelessWidget {
  const FunFacts({super.key, required this.facts});

  final List<String> facts;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(context.s.didYouKnow, style: t.textTheme.titleLarge),
        ),
        for (final (i, fact) in facts.indexed) ...[
          const SizedBox(height: 10),
          StyledCard(
            radius: KhmerTheme.of(context).style.cornerMedium,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primary),
                  child: Text('${i + 1}', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onPrimary)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(fact, style: t.textTheme.bodyMedium)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
