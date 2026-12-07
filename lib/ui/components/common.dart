import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../../theme/theme.dart';

// ---------------------------------------------------------------------------------------------
// Icons

/// The app's own Khmer-themed icons (assets/icons), tinted like Material icons.
class KhmerIcon extends StatelessWidget {
  const KhmerIcon(this.name, {super.key, this.size, this.color});

  /// File name without extension, e.g. "lotus".
  final String name;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: s,
      height: s,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

/// Icon for each category: temple prang, Apsara dancer, clay jar, krama, lotus, rice bowl, roneat,
/// Bokator fighter, palm-leaf manuscript, spirit house. Categories differ by icon, not colour.
extension CategoryIcon on CultureCategory {
  String get iconName => switch (this) {
        CultureCategory.architecture => 'prang',
        CultureCategory.dance => 'apsara',
        CultureCategory.fineArts => 'clay_jar',
        CultureCategory.clothing => 'krama',
        CultureCategory.festivals => 'lotus',
        CultureCategory.cuisine => 'rice_bowl',
        CultureCategory.instruments => 'roneat',
        CultureCategory.martialArts => 'fighter',
        CultureCategory.literature => 'palm_leaf',
        CultureCategory.beliefs => 'spirit_house',
      };

  Widget icon({double? size, Color? color}) => KhmerIcon(iconName, size: size, color: color);
}

// ---------------------------------------------------------------------------------------------
// Card looks

/// Card colour for the current style.
Color cardColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return switch (KhmerTheme.of(context).style.cardLook) {
    CardLook.glass => scheme.surfaceContainerLow.withValues(alpha: 0.86),
    CardLook.raised => scheme.surfaceContainerLowest,
    CardLook.outlined => scheme.surface,
    CardLook.flat => scheme.surfaceContainer,
    CardLook.liquid => scheme.surfaceContainerLowest.withValues(alpha: 0.55),
  };
}

/// Light catching the top edge of a pane of glass.
const glassHighlight = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x99FFFFFF), Color(0x0FFFFFFF)],
);

/// A card drawn the current style's way: glassy, raised, outlined, flat or liquid glass.
/// A tappable card shows the pointer cursor and, under a mouse, an accent edge and a lift.
class StyledCard extends StatefulWidget {
  const StyledCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius,
    this.color,
    this.borderColor,
    this.borderWidth = 1.5,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Corner radius; the style's large corner by default.
  final double? radius;

  /// Overrides the style's card colour (e.g. selected rows).
  final Color? color;

  /// Overrides the style's edge with a solid one (e.g. the next festival).
  final Color? borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry padding;

  @override
  State<StyledCard> createState() => _StyledCardState();
}

class _StyledCardState extends State<StyledCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final StyledCard(:child, :onTap, :radius, :color, :borderColor, :borderWidth, :padding) = widget;
    final k = KhmerTheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final r = BorderRadius.circular(radius ?? k.style.cornerLarge);
    final look = k.style.cardLook;
    final hovered = _hovered && onTap != null;
    BoxBorder? border;
    if (borderColor != null) {
      border = Border.all(color: borderColor, width: borderWidth);
    } else if (look == CardLook.glass) {
      border = Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45));
    } else if (look == CardLook.outlined) {
      border = Border.all(color: scheme.outline.withValues(alpha: 0.55), width: 1.5);
    } else if (look == CardLook.liquid) {
      border = const GradientBoxBorder(gradient: glassHighlight);
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: color ?? cardColor(context),
        borderRadius: r,
        border: border,
        boxShadow: hovered
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 14, offset: const Offset(0, 4))]
            : look == CardLook.raised
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))]
                : null,
      ),
      // Drawn over the card, so the accent edge doesn't move what's inside.
      foregroundDecoration: hovered && borderColor == null
          ? BoxDecoration(
              borderRadius: r,
              border: Border.all(color: scheme.primary.withValues(alpha: 0.6), width: 1.5),
            )
          : null,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onHover: (h) => setState(() => _hovered = h),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A 1px border painted with a gradient (the liquid-glass edge).
class GradientBoxBorder extends BoxBorder {
  const GradientBoxBorder({required this.gradient, this.width = 1});
  final Gradient gradient;
  final double width;

  @override
  BorderSide get top => BorderSide.none;
  @override
  BorderSide get bottom => BorderSide.none;
  @override
  bool get isUniform => true;
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);
  @override
  ShapeBorder scale(double t) => GradientBoxBorder(gradient: gradient, width: width * t);

  @override
  void paint(Canvas canvas, Rect rect,
      {TextDirection? textDirection, BoxShape shape = BoxShape.rectangle, BorderRadius? borderRadius}) {
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final inner = rect.deflate(width / 2);
    if (shape == BoxShape.circle) {
      canvas.drawCircle(inner.center, inner.shortestSide / 2, paint);
    } else if (borderRadius != null) {
      canvas.drawRRect(borderRadius.toRRect(inner), paint);
    } else {
      canvas.drawRect(inner, paint);
    }
  }
}

// ---------------------------------------------------------------------------------------------
// Logo, headers, empty states

/// The app logo (same art as the launcher icon).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
        child: SvgPicture.asset('assets/images/logo_round.svg',
            width: size, height: size, semanticsLabel: context.s.logoDescription),
      );
}

/// Section title with an optional subtitle (the other language) and a trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 8, 8),
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: padding,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.titleLarge),
            if (subtitle != null)
              Text(subtitle!, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
          ]),
        ),
        if (actionLabel != null && onAction != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ]),
    );
  }
}

/// Friendly empty/no-results message with an optional button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
          child: Icon(icon, size: 40, color: t.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(height: 20),
        Text(title, style: t.textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(message,
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 20),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    );
  }
}

/// Header for full screens opened from Home or Settings (About, Quiz, Map, Phrasebook).
class ScreenTopBar extends StatelessWidget {
  const ScreenTopBar({super.key, required this.title, required this.onBack, this.subtitle});
  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
        child: Row(children: [
          IconButton(onPressed: onBack, icon: const BackButtonIcon(), tooltip: context.s.back),
          const SizedBox(width: 4),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: t.textTheme.titleLarge),
              if (subtitle != null)
                Text(subtitle!, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// Photos and artwork

/// The category artwork: the colour theme's gradient with a large faded icon off the corner.
/// Shown while a photo loads or when it can't.
class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({super.key, required this.category, this.watermarkSize = 140, this.showBadgeIcon = true});
  final CultureCategory category;
  final double watermarkSize;
  final bool showBadgeIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: KhmerTheme.of(context).artwork.gradient),
      clipBehavior: Clip.hardEdge,
      child: Stack(fit: StackFit.expand, children: [
        Positioned(
          right: -watermarkSize / 4,
          bottom: -watermarkSize / 4,
          child: Transform.rotate(
            angle: -12 * 3.14159 / 180,
            child: category.icon(size: watermarkSize, color: Colors.white.withValues(alpha: 0.16)),
          ),
        ),
        if (showBadgeIcon)
          Center(child: category.icon(size: watermarkSize * 0.32, color: Colors.white.withValues(alpha: 0.92))),
      ]),
    );
  }
}

/// The item's real photo, with the category artwork while it loads or if it can't (offline and
/// not cached yet), so there's never an empty grey box. [overlay] draws on top.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.item, this.fallbackIconSize = 120, this.overlay});
  final CulturalItem item;
  final double fallbackIconSize;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final artwork = CategoryArtwork(category: item.category, watermarkSize: fallbackIconSize);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Stack(fit: StackFit.expand, children: [
      LayoutBuilder(builder: (context, constraints) {
        // Decoded only as large as shown, in a few fixed sizes so they share the image cache.
        final needed = constraints.biggest.longestSide * dpr;
        final decodeWidth = _decodeSizes.firstWhere((w) => w >= needed, orElse: () => _decodeSizes.last);
        return CachedNetworkImage(
          imageUrl: item.imageUrl,
          fit: BoxFit.cover,
          memCacheWidth: needed.isFinite ? decodeWidth : null,
          fadeInDuration: const Duration(milliseconds: 250),
          placeholder: (_, _) => artwork,
          errorWidget: (_, _, _) => artwork,
        );
      }),
      ?overlay,
    ]);
  }

  static const _decodeSizes = [256, 512, 960];
}

// ---------------------------------------------------------------------------------------------
// Item cards

/// A list row: photo on the left, title, other-language title, summary and province.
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
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(k.cornerSmall),
          child: SizedBox(width: 84, height: 84, child: ItemPhoto(item: item, fallbackIconSize: 72)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.localTitle(context), style: t.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(item.otherTitle(context),
                style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(item.localShortDescription(context),
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (item.location != null) ...[
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.location_on_rounded, size: 14, color: t.colorScheme.secondary),
                const SizedBox(width: 2),
                Text(item.location!.province,
                    style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.secondary), maxLines: 1),
              ]),
            ],
          ]),
        ),
        ?trailing,
      ]),
    );
  }
}

/// Large card with the title over the photo, for the "Featured" carousel.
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
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.category.shortName(context.s).toUpperCase(),
                      style: t.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                  Text(item.localTitle(context),
                      style: t.textTheme.titleLarge?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(item.otherTitle(context),
                      style: t.textTheme.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small card for horizontal "More like this" and "Recently viewed" rows.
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 96, width: double.infinity, child: ItemPhoto(item: item, fallbackIconSize: 96)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.localTitle(context), style: t.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(item.otherTitle(context),
                  style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Calendar-style badge: month on top, days below (or a moon for lunar festivals).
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
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(gradient: k.artwork.gradient),
            alignment: Alignment.center,
            child: Text(FestivalCalendar.monthBadge(festival, context.s.shortMonths),
                style: t.textTheme.labelMedium?.copyWith(color: Colors.white), maxLines: 1),
          ),
          if (days != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(days, style: t.textTheme.titleMedium, maxLines: 1),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.dark_mode_rounded, size: 14, color: k.artwork.start),
                const SizedBox(width: 3),
                Flexible(child: Text(context.s.lunar, style: t.textTheme.labelMedium, maxLines: 1)),
              ]),
            ),
        ]),
      ),
    );
  }
}
