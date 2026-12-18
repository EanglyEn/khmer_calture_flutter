import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, required this.onTap, this.selected = false, this.trailing});

  final CulturalItem item;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context).style;
    return StyledCard(
      onTap: onTap,
      radius: k.cornerMedium,
      color: selected ? t.colorScheme.primaryContainer : null,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(k.cornerSmall),
            child: SizedBox(width: 84, height: 84, child: ItemPhoto(item: item, fallbackIconSize: 72)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.localTitle(context),
                  style: t.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item.otherTitle(context),
                  style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item.localShortDescription(context),
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.location != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 14, color: t.colorScheme.secondary),
                      const SizedBox(width: 2),
                      Text(
                        item.location!.province,
                        style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.secondary),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class FeaturedCard extends StatelessWidget {
  const FeaturedCard({super.key, required this.item, required this.onTap});

  final CulturalItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(KhmerTheme.of(context).style.cornerLarge),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ItemPhoto(
            item: item,
            fallbackIconSize: 180,
            overlay: Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.category.shortName(context.s).toUpperCase(),
                      style: t.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    ),
                    Text(
                      item.localTitle(context),
                      style: t.textTheme.titleLarge?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item.otherTitle(context),
                      style: t.textTheme.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CompactItemCard extends StatelessWidget {
  const CompactItemCard({super.key, required this.item, required this.onTap});

  final CulturalItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      width: 168,
      child: StyledCard(
        onTap: onTap,
        radius: KhmerTheme.of(context).style.cornerMedium,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: ItemPhoto(item: item, fallbackIconSize: 96),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.localTitle(context),
                    style: t.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.otherTitle(context),
                    style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
