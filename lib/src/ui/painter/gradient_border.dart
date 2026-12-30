import 'package:flutter/painting.dart';

/// 沿盒子内侧绘制渐变边框，圆角和形状由 BoxDecoration 指定。
final class GradientBorder extends BoxBorder {
  const GradientBorder({required this.gradient, this.width = 1})
    : assert(width >= 0);

  final Gradient gradient;
  final double width;

  @override
  BorderSide get top => BorderSide(width: width);

  @override
  BorderSide get bottom => top;

  @override
  bool get isUniform => true;

  @override
  EdgeInsets get dimensions => .all(width);

  @override
  GradientBorder scale(double t) =>
      GradientBorder(gradient: gradient, width: top.scale(t).width);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    if (rect.isEmpty || width == 0) return;

    final outer = shape == BoxShape.circle
        ? RRect.fromRectAndRadius(
            Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
            Radius.circular(rect.shortestSide / 2),
          )
        : (borderRadius ?? BorderRadius.zero).toRRect(rect);
    final paint = Paint()
      ..shader = gradient.createShader(rect, textDirection: textDirection);

    if (width * 2 >= rect.shortestSide) {
      canvas.drawRRect(outer, paint);
    } else {
      canvas.drawDRRect(outer, outer.deflate(width), paint);
    }
  }
}
