import 'package:flutter/material.dart';

import 'package:khmer_calture/core/theme/theme.dart';

class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  late final _opacity = Tween(
    begin: 0.45,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    child: FadeTransition(
      opacity: _opacity,
      child: ExcludeSemantics(child: widget.child),
    ),
  );
}

enum SkeletonCorner { small, medium, large, round }

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.corner = SkeletonCorner.medium});

  const SkeletonBox.line({super.key, this.width, this.height = 14}) : corner = SkeletonCorner.round;

  final double? width;
  final double height;
  final SkeletonCorner corner;

  @override
  Widget build(BuildContext context) {
    final style = KhmerTheme.of(context).style;
    final radius = switch (corner) {
      SkeletonCorner.small => style.cornerSmall,
      SkeletonCorner.medium => style.cornerMedium,
      SkeletonCorner.large => style.cornerLarge,
      SkeletonCorner.round => height / 2,
    };
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
