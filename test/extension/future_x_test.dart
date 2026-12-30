import 'dart:async';

import 'package:decorated_flutter/src/extension/future.x.dart' show FutureX;
import 'package:decorated_flutter/src/ui/widget/visual/placeholder/loading.widget.dart'
    show ModalLoading;
import 'package:decorated_flutter/src/utils/objects.dart' show gNavigatorKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('计时等待原任务完成并透传原对象', () async {
    final task = Completer<Object>();
    final value = Object();
    var completed = false;
    final result = task.future.logElapsed('成功任务')..then((_) => completed = true);
    await Future<void>.delayed(Duration.zero);
    expect(completed, isFalse);
    task.complete(value);
    expect(await result, same(value));
  });

  test('计时保留原异常和堆栈', () async {
    final error = StateError('失败');
    final stack = StackTrace.current;
    try {
      await Future<void>.error(error, stack).logElapsed('失败任务');
      fail('应抛出原异常');
    } catch (e, trace) {
      expect(e, same(error));
      expect(trace, same(stack));
    }
  });

  testWidgets('thenPop 等待当前页面返回后再执行后续回调', (tester) async {
    await tester.pumpWidget(
      MaterialApp(navigatorKey: gNavigatorKey, home: const SizedBox()),
    );
    final navigator = gNavigatorKey.currentState!;
    final result = navigator.push(
      MaterialPageRoute<bool>(builder: (_) => const Text('写评价')),
    );
    await tester.pumpAndSettle();

    await Future<void>.value().thenPop(withValue: true).then((_) {
      expect(navigator.canPop(), isFalse);
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const Text('评价成功')),
      );
    });
    await tester.pumpAndSettle();

    expect(await result, isTrue);
    expect(find.text('评价成功'), findsOneWidget);
  });

  testWidgets('立即失败的 Future 清理 loading Overlay 后不再拦截点击', (tester) async {
    var targetTapCount = 0;
    const triggerKey = Key('trigger_loading');
    const targetKey = Key('target_button');

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: gNavigatorKey,
        home: Column(
          children: [
            TextButton(
              key: triggerKey,
              onPressed: () {
                unawaited(
                  Future<void>.error('校验失败').loading().catchError((_) {}),
                );
              },
              child: const Text('触发 loading'),
            ),
            TextButton(
              key: targetKey,
              onPressed: () => targetTapCount += 1,
              child: const Text('目标按钮'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(triggerKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(ModalLoading), findsNothing);

    await tester.tap(find.byKey(targetKey));
    expect(targetTapCount, 1);
  });
}
