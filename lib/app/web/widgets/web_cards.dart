import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/hover.dart';
import 'package:khmer_calture/app/web/widgets/web_theme.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class WebItemCard extends ConsumerWidget {
  const WebItemCard({super.key, required this.item, this.badge});

  final CulturalItem item;

  final Widget? badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return HoverBuilder(
      semanticLabel: item.localTitle(context),
      onTap: () => ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: false),
      builder: (hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ZoomPhoto(
              item: item,
              zoomed: hovered,
              overlay: badge == null ? null : Align(alignment: Alignment.topRight, child: badge),
            ),
          ),
          const SizedBox(height: 16),
          Text(item.category.shortName(context.s).toUpperCase(), style: t.webEyebrow.copyWith(fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            item.localTitle(context),
            style: t.webCardTitle.copyWith(
              decoration: hovered ? TextDecoration.underline : null,
              decorationColor: t.colorScheme.primary,
              decorationThickness: 2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            item.otherTitle(context),
            style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            item.localShortDescription(context),
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.5),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class WebPhotoTile extends StatelessWidget {
  const WebPhotoTile({
    super.key,
    required this.item,
    required this.title,
    required this.onTap,
    this.eyebrow,
    this.subtitle,
    this.large = false,
    this.icon,
  });

  final CulturalItem item;
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback onTap;
  final bool large;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return HoverBuilder(
      semanticLabel: title,
      onTap: onTap,
      builder: (hovered) => ZoomPhoto(
        item: item,
        zoomed: hovered,
        overlay: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.35, 1],
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.78)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(large ? 32 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ?icon,
                const Spacer(),
                if (eyebrow != null)
                  Text(
                    eyebrow!.toUpperCase(),
                    style: t.webEyebrow.copyWith(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                  ),
                Text(
                  title,
                  style: (large ? t.webSectionTitle : t.webCardTitle).copyWith(color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: t.textTheme.titleSmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WebCard extends StatelessWidget {
  const WebCard({super.key, required this.child, this.onTap, this.color, this.padding = const EdgeInsets.all(28)});

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget card(bool hovered) => AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      transform: Matrix4.translationValues(0, hovered && onTap != null ? -3 : 0, 0),
      decoration: BoxDecoration(
        color: color ?? t.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(webRadius),
        border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: hovered && onTap != null
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 24, offset: const Offset(0, 10))]
            : null,
      ),
      child: child,
    );
    if (onTap == null) return card(false);
    return HoverBuilder(onTap: onTap, builder: card);
  }
}

int webColumns(double width, {double minCard = 260, int max = 4}) =>
    gridColumns(width, minTileWidth: minCard, minColumns: 2, maxColumns: max);

class WebGrid extends StatelessWidget {
  const WebGrid({super.key, required this.children, this.minCard = 260, this.maxColumns = 4, this.gap = 32});

  final List<Widget> children;
  final double minCard;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => TileGrid(
      columns: webColumns(constraints.maxWidth, minCard: minCard, max: maxColumns),
      spacing: gap,
      children: children,
    ),
  );
}
