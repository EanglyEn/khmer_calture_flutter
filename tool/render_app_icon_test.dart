// Draws assets/images/logo.svg as a 1024×1024 PNG for the iOS and web app icons.
// Run with: flutter test tool/render_app_icon_test.dart
// then:     dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('render app icon', () async {
    const size = 1024.0;
    final svg = File('assets/images/logo.svg').readAsStringSync();
    final info = await vg.loadPicture(SvgStringLoader(svg), null);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.scale(size / info.size.width, size / info.size.height);
    canvas.drawPicture(info.picture);
    final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('assets/images/app_icon.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
