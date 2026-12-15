import 'package:decorated_flutter/src/ui/widget/visual/special_affect/marquee_text.widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MarqueeText 溢出时自动滚动单行文字', (tester) async {
    const text = '这是一段超出容器宽度后会自动走马灯滚动的倒计时文案';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            child: MarqueeText(text, style: TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
    await tester.pump();

    final textFinder = find.text(text);
    final initialLeft = tester.getTopLeft(textFinder).dx;
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.getTopLeft(textFinder).dx, lessThan(initialLeft));
    expect(tester.takeException(), isNull);
  });
}
