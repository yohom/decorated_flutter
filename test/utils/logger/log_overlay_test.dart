import 'package:decorated_flutter/src/utils/logger/io_logger.dart' show Logger;
import 'package:decorated_flutter/src/utils/objects.dart' show gNavigatorKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('日志浮窗可选工具栏操作，隐藏恢复后保留展开状态', (tester) async {
    final logger = Logger();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: gNavigatorKey, home: const Scaffold()),
    );
    var count = 0;
    for (final withAction in [false, true]) {
      final closed = logger.openOverlay(
        action: withAction
            ? IconButton(
                onPressed: () => count++,
                icon: const Icon(Icons.bug_report_outlined),
              )
            : null,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.article_outlined));
      await tester.pumpAndSettle();
      expect(find.byTooltip('分享日志'), findsOneWidget);
      final action = find.byIcon(Icons.bug_report_outlined);
      if (withAction) {
        await tester.tap(action);
        expect(count, 1);
        logger.overlayVisible.value = false;
        await tester.pump();
        expect(action, findsNothing);
        logger.overlayVisible.value = true;
        await tester.pump();
        expect(action, findsOneWidget);
      } else {
        expect(action, findsNothing);
      }
      await tester.tap(find.byTooltip('关闭日志'));
      await tester.pumpAndSettle();
      await closed;
    }
  });
}
