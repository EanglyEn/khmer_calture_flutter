import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';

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

const glassHighlight = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x99FFFFFF), Color(0x0FFFFFFF)],
);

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

  final double? radius;

  final Color? color;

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
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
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
