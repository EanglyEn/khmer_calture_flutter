import 'package:flutter/material.dart';
import 'package:khmer_calture/app/web/widgets/web_theme.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/data/models.dart';

class HoverBuilder extends StatefulWidget {
  const HoverBuilder({super.key, required this.builder, this.onTap, this.semanticLabel});

  final Widget Function(bool hovered) builder;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (h) => setState(() => _hovered = h),
        onShowFocusHighlight: (f) => setState(() => _focused = f),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(webRadius),
              border: _focused ? Border.all(color: t.colorScheme.primary, width: 2.5) : null,
            ),
            child: widget.builder(_hovered || _focused),
          ),
        ),
      ),
    );
  }
}

class ZoomPhoto extends StatelessWidget {
  const ZoomPhoto({super.key, required this.item, required this.zoomed, this.overlay, this.radius = webRadius});

  final CulturalItem item;
  final bool zoomed;
  final Widget? overlay;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedScale(
          scale: zoomed ? 1.06 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          child: ItemPhoto(item: item, fallbackIconSize: 160),
        ),
        ?overlay,
      ],
    ),
  );
}
