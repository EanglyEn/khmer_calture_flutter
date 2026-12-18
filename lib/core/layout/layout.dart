import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

const contentMaxWidth = 1200.0;

const readingMaxWidth = 760.0;

const wideLayoutMinWidth = 600.0;

const extendedRailMinWidth = 1280.0;

double centeredSidePadding(double available, double maxWidth, {double min = 16}) =>
    math.max(min, (available - maxWidth) / 2);

class CenteredSides extends StatelessWidget {
  const CenteredSides({super.key, required this.maxWidth, this.min = 16, required this.builder});

  final double maxWidth;
  final double min;
  final Widget Function(BuildContext context, double side) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => builder(context, centeredSidePadding(constraints.maxWidth, maxWidth, min: min)),
  );
}

int gridColumns(double width, {required double minTileWidth, int minColumns = 1, required int maxColumns}) =>
    (width / minTileWidth).floor().clamp(minColumns, maxColumns);

class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.columns, required this.children, this.spacing = 12});

  final int columns;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < children.length; row += columns) ...[
        if (row > 0) SizedBox(height: spacing),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = row; i < row + columns; i++) ...[
                if (i > row) SizedBox(width: spacing),
                Expanded(child: i < children.length ? children[i] : const SizedBox()),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {...super.dragDevices, PointerDeviceKind.mouse};
}

class BottomBarPadding extends InheritedWidget {
  const BottomBarPadding({super.key, required this.value, required super.child});

  final double value;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<BottomBarPadding>()?.value ?? 0;

  @override
  bool updateShouldNotify(BottomBarPadding old) => old.value != value;
}

double bottomListPadding(BuildContext context, [double extra = 24]) => extra + BottomBarPadding.of(context);
