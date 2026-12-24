import 'package:decorated_flutter/src/ui/widget/visual/preferred/preferred_tab_controller.widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('从指定页签开始，重复点击不回调，页签数量变化后仍能监听滑动', (tester) async {
    final notifier = ValueNotifier<int>(1);
    addTearDown(notifier.dispose);
    final changes = <int>[];
    Widget page(int length) => MaterialApp(
      home: PreferredTabController(
        notifier: notifier,
        initialIndex: 1,
        length: length,
        onTabChanged: changes.add,
        child: Scaffold(
          appBar: TabBar(
            tabs: [for (var i = 0; i < length; i++) Tab(text: '页签$i')],
          ),
          body: TabBarView(
            children: [for (var i = 0; i < length; i++) Text('内容$i')],
          ),
        ),
      ),
    );

    await tester.pumpWidget(page(2));
    expect(find.text('内容1'), findsOneWidget);
    await tester.tap(find.text('页签1'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);

    await tester.tap(find.text('页签0'));
    await tester.pumpAndSettle();
    expect(changes, [0]);
    expect(notifier.value, 0);

    await tester.pumpWidget(page(3));
    await tester.fling(find.byType(TabBarView), const Offset(-600, 0), 1200);
    await tester.pumpAndSettle();
    expect(changes, [0, 1]);
    expect(notifier.value, 1);

    notifier.value = 0;
    await tester.pumpAndSettle();
    expect(find.text('内容0'), findsOneWidget);
    expect(changes, [0, 1, 0]);
  });
}
