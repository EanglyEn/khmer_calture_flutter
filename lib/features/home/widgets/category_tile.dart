import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class CategorySummary {
  CategorySummary(this.category, this.itemCount, this.learnedCount, this.cover);

  final CultureCategory category;
  final int itemCount;
  final int learnedCount;
  final CulturalItem? cover;
}

class CategoryTile extends ConsumerWidget {
  const CategoryTile({super.key, required this.summary});

  final CategorySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context);
    final s = context.s;
    final count = s.itemCount(summary.itemCount);
    final overlay = Stack(
      fit: StackFit.expand,
      children: [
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.category.localName(context),
                style: t.textTheme.titleSmall?.copyWith(color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                summary.learnedCount > 0 ? s.tileLearned(count, summary.learnedCount) : count,
                style: t.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
      ],
    );
    return SizedBox(
      height: 116,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(k.style.cornerMedium),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => ref.read(navigatorProvider.notifier).openExplore(category: summary.category),
            child: summary.cover != null
                ? ItemPhoto(item: summary.cover!, fallbackIconSize: 110, overlay: overlay)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      CategoryArtwork(category: summary.category, watermarkSize: 110, showBadgeIcon: false),
                      overlay,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
