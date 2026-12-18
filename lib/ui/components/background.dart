import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';

/// Top colour of the app background (a hint of the colour theme, or plain surface for the
/// minimal style); Home's photo header fades into it.
Color backgroundTopColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  if (KhmerTheme.of(context).style.background == BackgroundArt.plain) return scheme.surface;
  final dark = scheme.brightness == Brightness.dark;
  return Color.lerp(scheme.surface, scheme.primaryContainer, dark ? 0.3 : 0.45)!;
}

/// The app-wide background for the current style: a soft gradient from a hint of the colour
/// theme to the surface colour, two soft glows, and a faint repeating pattern (flower lattice,
/// silk weave or carved stone). The plain style is one calm colour. It doesn't scroll.
class KhmerBackground extends StatelessWidget {
  const KhmerBackground({super.key, this.art});

  /// Overrides the current style's art (for the style previews in Settings).
  final BackgroundArt? art;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final a = art ?? KhmerTheme.of(context).style.background;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BackgroundPainter(
          art: a,
          top: a == BackgroundArt.plain
              ? scheme.surface
              : Color.lerp(scheme.surface, scheme.primaryContainer, dark ? 0.3 : 0.45)!,
          bottom: scheme.surface,
          glowGold: scheme.primary.withValues(alpha: dark ? 0.18 : 0.14),
          glowBronze: scheme.secondary.withValues(alpha: dark ? 0.12 : 0.07),
          pattern: scheme.onSurface.withValues(alpha: dark ? 0.05 : 0.045),
        ),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({
    required this.art,
    required this.top,
    required this.bottom,
    required this.glowGold,
    required this.glowBronze,
    required this.pattern,
  });

  final BackgroundArt art;
  final Color top, bottom, glowGold, glowBronze, pattern;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (art == BackgroundArt.plain) {
      canvas.drawRect(rect, Paint()..color = bottom);
      return;
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [top, bottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.6],
        ).createShader(rect),
    );
    void glow(Color c, Offset center, double radius) => canvas.drawRect(
          rect,
          Paint()..shader = RadialGradient(colors: [c, c.withValues(alpha: 0)]).createShader(
              Rect.fromCircle(center: center, radius: radius)),
        );
    glow(glowGold, Offset(size.width * 0.95, size.height * 0.12), size.width * 0.9);
    glow(glowBronze, Offset(0, size.height * 0.6), size.width * 0.85);
    paintPattern(canvas, size, art, pattern);
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.art != art || old.top != top || old.bottom != bottom || old.pattern != pattern || old.glowGold != glowGold;
}

/// Repeats the style's pattern tile over [size]. Also used by the Home banner.
void paintPattern(Canvas canvas, Size size, BackgroundArt art, Color color) {
  if (art == BackgroundArt.plain) return;
  final (double w, double h) = switch (art) {
    BackgroundArt.lattice => (64, 64),
    BackgroundArt.silk => (40, 40),
    BackgroundArt.stone => (96, 48),
    BackgroundArt.plain => (1, 1),
  };
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  for (double y = 0; y < size.height; y += h) {
    for (double x = 0; x < size.width; x += w) {
      canvas.save();
      canvas.translate(x, y);
      switch (art) {
        case BackgroundArt.lattice:
          _lattice(canvas, w, color);
        case BackgroundArt.silk:
          _silk(canvas, w, color);
        case BackgroundArt.stone:
          _stone(canvas, w, h, color);
        case BackgroundArt.plain:
          break;
      }
      canvas.restore();
    }
  }
  canvas.restore();
}

/// A diamond (neighbouring tiles join into a lattice) around a four-petal "phka" flower.
void _lattice(Canvas canvas, double tile, Color color) {
  final stroke = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  canvas.drawPath(
    Path()
      ..moveTo(tile / 2, 0)
      ..lineTo(tile, tile / 2)
      ..lineTo(tile / 2, tile)
      ..lineTo(0, tile / 2)
      ..close(),
    stroke,
  );
  final r = tile * 0.22, pw = tile * 0.09;
  final petal = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(pw, -r / 2, 0, -r)
    ..quadraticBezierTo(-pw, -r / 2, 0, 0)
    ..close();
  canvas.save();
  canvas.translate(tile / 2, tile / 2);
  for (var angle = 0; angle < 360; angle += 90) {
    canvas.save();
    canvas.rotate((angle + 45) * math.pi / 180);
    canvas.drawPath(petal, stroke);
    canvas.restore();
  }
  canvas.drawCircle(Offset.zero, tile * 0.035, Paint()..color = color);
  canvas.restore();
}

/// Crossing diagonal threads with a small solid ikat diamond where they meet, like hol silk.
void _silk(Canvas canvas, double s, Color color) {
  final thread = Paint()
    ..color = color
    ..strokeWidth = 1;
  canvas.drawLine(Offset.zero, Offset(s, s), thread);
  canvas.drawLine(Offset(s, 0), Offset(0, s), thread);
  final r = s * 0.12;
  canvas.drawPath(
    Path()
      ..moveTo(s / 2, s / 2 - r)
      ..lineTo(s / 2 + r, s / 2)
      ..lineTo(s / 2, s / 2 + r)
      ..lineTo(s / 2 - r, s / 2)
      ..close(),
    Paint()..color = color.withValues(alpha: (color.a * 1.6).clamp(0, 1)),
  );
  final weft = Paint()
    ..color = color.withValues(alpha: color.a * 0.6)
    ..strokeWidth = 0.7;
  canvas.drawLine(Offset(0, s / 2), Offset(s * 0.3, s / 2), weft);
  canvas.drawLine(Offset(s * 0.7, s / 2), Offset(s, s / 2), weft);
}

/// Two rows of staggered sandstone blocks, each with a carved groove, like temple walls.
void _stone(Canvas canvas, double w, double h, Color color) {
  final line = Paint()
    ..color = color
    ..strokeWidth = 1;
  final groove = Paint()
    ..color = color.withValues(alpha: color.a * 0.7)
    ..strokeWidth = 0.8;
  final ring = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final row = h / 2;
  canvas.drawLine(Offset.zero, Offset(w, 0), line);
  canvas.drawLine(Offset(0, row), Offset(w, row), line);
  canvas.drawLine(Offset.zero, Offset(0, row), line);
  canvas.drawLine(Offset(w / 2, row), Offset(w / 2, h), line);
  canvas.drawLine(Offset(w * 0.15, row * 0.7), Offset(w * 0.85, row * 0.7), groove);
  canvas.drawCircle(Offset(w / 2, row * 0.38), row * 0.12, ring);
  canvas.drawLine(Offset(w * 0.65, row * 1.7), Offset(w, row * 1.7), groove);
  canvas.drawLine(Offset(0, row * 1.7), Offset(w * 0.35, row * 1.7), groove);
  canvas.drawCircle(Offset(0, row * 1.38), row * 0.12, ring);
  canvas.drawCircle(Offset(w, row * 1.38), row * 0.12, ring);
}

/// The style's pattern over a widget, e.g. the Home banner.
class PatternOverlay extends StatelessWidget {
  const PatternOverlay({super.key, required this.art, required this.color});
  final BackgroundArt art;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _PatternPainter(art, color), size: Size.infinite);
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.art, this.color);
  final BackgroundArt art;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintPattern(canvas, size, art, color);

  @override
  bool shouldRepaint(_PatternPainter old) => old.art != art || old.color != color;
}
