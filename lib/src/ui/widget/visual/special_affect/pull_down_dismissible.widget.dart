// 下拉手势与变换改编自 dismissible_page 1.0.2。
/*
Free of charge
The MIT License (MIT)
Copyright (c) 2022 Tornike Kurdadze

Permission is hereby granted, free of charge, to any
person obtaining a copy of this software and associated
documentation files (the "Software"), to deal in the
Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute,
sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall
be included in all copies or substantial portions of
the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
*/

import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';

/// 单指向下拖动时缩小并移动内容，松手后关闭或回弹。
class PullDownDismissible extends StatefulWidget {
  const PullDownDismissible({
    required this.onDismissed,
    required this.child,
    super.key,
  });

  final VoidCallback onDismissed;
  final Widget child;

  @override
  State<PullDownDismissible> createState() => _PullDownDismissibleState();
}

class _PullDownDismissibleState extends State<PullDownDismissible>
    with SingleTickerProviderStateMixin {
  late final _drag = AnimationController(vsync: this);
  double _dragExtent = 0;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onVerticalDragCancel: _handleDragCancel,
      child: AnimatedBuilder(
        animation: _drag,
        child: widget.child,
        builder: (_, child) {
          final dragFraction = _drag.value * 0.7;
          return ColoredBox(
            color: const Color(0xff000000).withValues(alpha: 1 - dragFraction),
            child: FractionalTranslation(
              translation: Offset(0, dragFraction.clamp(0.0, 0.4)),
              child: Transform.scale(
                scale: lerpDouble(1, 0.85, dragFraction)!,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    lerpDouble(7, 30, dragFraction)!,
                  ),
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleDragStart(_) {
    _drag.stop();
    _dragExtent = _drag.value * context.size!.height;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final height = context.size!.height;
    if (height <= 0) return;

    // 上拉只能收回已经产生的位移。
    _dragExtent = (_dragExtent + details.delta.dy).clamp(0.0, double.infinity);
    _drag.value = (_dragExtent / height).clamp(0.0, 1.0);
  }

  void _handleDragEnd(_) {
    if (_drag.value > 0.15) {
      widget.onDismissed();
    } else {
      _handleDragCancel();
    }
  }

  void _handleDragCancel() {
    if (_drag.isDismissed) return;

    _drag.animateBack(0, duration: const Duration(milliseconds: 200));
  }
}
