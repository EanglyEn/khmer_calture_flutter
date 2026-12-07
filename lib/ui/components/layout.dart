import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Widest the page content gets (Home); past this it stays centred instead of stretching.
const contentMaxWidth = 1200.0;

/// Widest for screens that are mostly reading (Detail, About, Phrasebook, Quiz).
const readingMaxWidth = 760.0;

/// Width from which the navigation rail shows its labels beside the icons.
const extendedRailMinWidth = 1280.0;

/// Side padding that keeps content at most [maxWidth] wide and centred in [available] width,
/// and never less than [min].
double centeredSidePadding(double available, double maxWidth, {double min = 16}) =>
    math.max(min, (available - maxWidth) / 2);

/// Hands [builder] the side padding that keeps content at most [maxWidth] wide and centred in the
/// space it gets, so a scrolling list can pad itself and keep its scrollbar at the window's edge.
class CenteredSides extends StatelessWidget {
  const CenteredSides({super.key, required this.maxWidth, this.min = 16, required this.builder});
  final double maxWidth;
  final double min;
  final Widget Function(BuildContext context, double side) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) =>
            builder(context, centeredSidePadding(constraints.maxWidth, maxWidth, min: min)),
      );
}

/// Columns for a grid of tiles at least [minTileWidth] wide, between [minColumns] and [maxColumns].
int gridColumns(double width, {required double minTileWidth, int minColumns = 1, required int maxColumns}) =>
    (width / minTileWidth).floor().clamp(minColumns, maxColumns);

/// [children] laid out in rows of [columns], each row as tall as its tallest tile.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.columns, required this.children, this.spacing = 12});
  final int columns;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var row = 0; row < children.length; row += columns) ...[
          if (row > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = row; i < row + columns; i++) ...[
                if (i > row) SizedBox(width: spacing),
                Expanded(child: i < children.length ? children[i] : const SizedBox()),
              ],
            ]),
          ),
        ],
      ]);
}

/// Lets a mouse drag horizontal rows (Featured, chips) as well as touch, so they can be scrolled
/// on a computer without a trackpad.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {...super.dragDevices, PointerDeviceKind.mouse};
}
