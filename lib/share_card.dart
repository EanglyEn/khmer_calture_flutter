import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'data/models.dart';
import 'l10n/strings.dart';

/// Shares an item as a picture card: its photo, its name in both languages, the short description
/// and the app's name, in a 4:5 image that fits Facebook, Instagram and Telegram.
class ShareCard {
  ShareCard._();

  static const _width = 1080.0;
  static const _height = 1350.0;
  static const _photoHeight = 800.0;
  static const _margin = 64.0;
  static const _panel = Color(0xFF1E1912);

  /// Draws the card and opens the share menu. [khmer] puts the Khmer name first; [accent]
  /// colours the second name and the footer.
  static Future<void> share(BuildContext context,
      {required CulturalItem item, required bool khmer, required Color accent}) async {
    final s = S(khmer);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final photo = await _loadPhoto(item.imageUrl);
    final png = await _draw(item, photo, khmer, accent, s.shareFooter);
    final title = khmer ? item.khmerTitle : item.title;
    final text = khmer ? item.khmer?.shortDescription ?? item.shortDescription : item.shortDescription;
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(png, mimeType: 'image/png', name: '${item.id}.png')],
      text: '$title — $text\n\n${s.shareFooter}',
      title: s.shareItem(title),
      sharePositionOrigin: origin,
    ));
  }

  /// The item's photo from the image cache (downloaded if needed); null if it can't load.
  static Future<ui.Image?> _loadPhoto(String url) async {
    final completer = Completer<ui.Image?>();
    final stream = CachedNetworkImageProvider(url).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!completer.isCompleted) completer.complete(info.image.clone());
        stream.removeListener(listener);
      },
      onError: (_, _) {
        if (!completer.isCompleted) completer.complete(null);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return completer.future.timeout(const Duration(seconds: 15), onTimeout: () => null);
  }

  static Future<Uint8List> _draw(CulturalItem item, ui.Image? photo, bool khmer, Color accent, String footer) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(const Rect.fromLTWH(0, 0, _width, _height), Paint()..color = _panel);

    const photoRect = Rect.fromLTWH(0, 0, _width, _photoHeight);
    if (photo != null) {
      // Cropped to fill the top part.
      final src = Size(photo.width.toDouble(), photo.height.toDouble());
      final fitted = applyBoxFit(BoxFit.cover, src, photoRect.size);
      final source = Alignment.center.inscribe(fitted.source, Offset.zero & src);
      canvas.drawImageRect(photo, source, photoRect, Paint()..filterQuality = FilterQuality.high);
    }
    // Fade the photo into the dark panel underneath.
    canvas.drawRect(
      photoRect,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, _photoHeight * 0.55),
          const Offset(0, _photoHeight),
          [_panel.withValues(alpha: 0), _panel],
        ),
    );

    final first = khmer ? item.khmerTitle : item.title;
    final second = khmer ? item.title : item.khmerTitle;
    final description = khmer ? item.khmer?.shortDescription ?? item.shortDescription : item.shortDescription;
    var y = _photoHeight - 130;
    y += _text(canvas, first, 76, Colors.white, y, maxLines: 2, bold: true);
    y += 8;
    y += _text(canvas, second, 46, accent, y, maxLines: 1, bold: true);
    y += 28;
    _text(canvas, description, 40, const Color(0xFFE8DED2), y, maxLines: 5);
    final footerPainter = _painter(footer, 32, accent, maxLines: 1, bold: true);
    footerPainter.paint(canvas, Offset(_margin, _height - _margin - footerPainter.height));

    final image = await recorder.endRecording().toImage(_width.toInt(), _height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  static TextPainter _painter(String text, double size, Color color, {required int maxLines, bool bold = false}) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontSize: size, color: color, height: 1.25, fontWeight: bold ? FontWeight.bold : null),
        ),
        textDirection: TextDirection.ltr,
        maxLines: maxLines,
        ellipsis: '…',
      )..layout(maxWidth: _width - 2 * _margin);

  /// Draws wrapped text at [top]; returns the height it took.
  static double _text(Canvas canvas, String text, double size, Color color, double top,
      {required int maxLines, bool bold = false}) {
    final p = _painter(text, size, color, maxLines: maxLines, bold: bold);
    p.paint(canvas, Offset(_margin, top));
    return p.height;
  }
}
