import 'dart:ui' as ui;

import 'package:decorated_flutter/src/ui/painter/gradient_border.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('渐变边框从左到右变色，中心保持透明', () async {
    const border = GradientBorder(
      gradient: LinearGradient(colors: [Color(0xFFFF0000), Color(0xFF0000FF)]),
      width: 2,
    );
    final recorder = ui.PictureRecorder();
    border.paint(Canvas(recorder), const Rect.fromLTWH(0, 0, 20, 20));
    final picture = recorder.endRecording();
    final image = await picture.toImage(20, 20);
    final pixels = (await image.toByteData())!;
    expect(pixels.getUint8(10 * 20 * 4), greaterThan(240));
    expect(pixels.getUint8((10 * 20 + 19) * 4 + 2), greaterThan(240));
    expect(pixels.getUint8((10 * 20 + 10) * 4 + 3), 0);
    image.dispose();
    picture.dispose();
  });
}
