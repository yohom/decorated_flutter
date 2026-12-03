import 'package:decorated_flutter/src/ui/widget/visual/special_affect/pull_down_dismissible.widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('短下拉回弹，超过阈值后松手才关闭', (tester) async {
    var dismissCount = 0;
    await tester.pumpWidget(
      PullDownDismissible(
        onDismissed: () => dismissCount++,
        child: const SizedBox.expand(),
      ),
    );

    final page = find.byType(PullDownDismissible);
    await tester.drag(page, const Offset(0, 50));
    await tester.pumpAndSettle();
    expect(dismissCount, 0);
    expect(
      tester
          .widget<FractionalTranslation>(find.byType(FractionalTranslation))
          .translation,
      Offset.zero,
    );

    final gesture = await tester.startGesture(tester.getCenter(page));
    await gesture.moveBy(const Offset(0, 150));
    await tester.pump();
    expect(dismissCount, 0);
    await gesture.up();
    expect(dismissCount, 1);
  });
}
