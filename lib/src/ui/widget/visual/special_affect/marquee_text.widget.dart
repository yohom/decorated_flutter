import 'package:material_ui/material_ui.dart';

/// 单行文本超出可用宽度时自动往返滚动。
class MarqueeText extends StatefulWidget {
  const MarqueeText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  double? _lastOverflow;

  @override
  void didUpdateWidget(covariant MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _lastOverflow = null;
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = DefaultTextStyle.of(context).style.merge(widget.style);
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final text = Text(
      widget.text,
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: 1,
      overflow: .clip,
      softWrap: false,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) return text;

        final textPainter = TextPainter(
          text: TextSpan(text: widget.text, style: textStyle),
          textDirection: textDirection,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        final textWidth = textPainter.width;
        textPainter.dispose();

        final overflow = textWidth - constraints.maxWidth;
        _updateAnimation(overflow);
        if (overflow <= 0) return text;

        return ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            child: SizedBox(width: textWidth, child: text),
            builder: (_, child) => Transform.translate(
              offset: Offset(-overflow * _controller.value, 0),
              child: child,
            ),
          ),
        );
      },
    );
  }

  void _updateAnimation(double overflow) {
    if (_lastOverflow == overflow) return;
    _lastOverflow = overflow;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lastOverflow != overflow) return;
      if (overflow <= 0) {
        _controller
          ..stop()
          ..value = 0;
        return;
      }

      final durationMilliseconds = (overflow / 24 * 1000).round().clamp(
        1600,
        12000,
      );
      _controller
        ..duration = Duration(milliseconds: durationMilliseconds)
        ..repeat(reverse: true);
    });
  }
}
