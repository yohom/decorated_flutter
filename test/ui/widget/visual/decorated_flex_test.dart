import 'package:decorated_flutter/src/ui/widget/nonvisual/nil.widget.dart'
    show NIL;
import 'package:decorated_flutter/src/ui/widget/visual/decorated/buttons.widget.dart';
import 'package:decorated_flutter/src/ui/widget/visual/decorated/decorated_flex.widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Align, Directionality, Key, SizedBox;

void main() {
  testWidgets('DecoratedRow 默认保持原有点击方式', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      Directionality(
        textDirection: .ltr,
        child: DecoratedRow(
          mainAxisSize: .min,
          onPressed: (_) => pressed = true,
          children: const [SizedBox(width: 50, height: 50)],
        ),
      ),
    );

    expect(find.byType(SpringContainer), findsNothing);
    await tester.tap(find.byType(DecoratedRow));
    expect(pressed, isTrue);
  });

  testWidgets('DecoratedRow 配置 spring 时使用 SpringContainer', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      Directionality(
        textDirection: .ltr,
        child: DecoratedRow(
          pressStyle: .spring,
          mainAxisSize: .min,
          onPressed: (_) => pressed = true,
          children: const [SizedBox(width: 50, height: 50)],
        ),
      ),
    );

    expect(find.byType(SpringContainer), findsOneWidget);
    await tester.tap(find.byType(SpringContainer));
    await tester.pump();
    expect(pressed, isTrue);
  });

  testWidgets('DecoratedRow 使用 Flutter 内置 spacing 排列子项', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: DecoratedRow(
          spacing: 12,
          mainAxisSize: .min,
          children: [
            SizedBox(key: Key('first'), width: 10, height: 10),
            SizedBox(key: Key('second'), width: 10, height: 10),
          ],
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(const Key('second'))).dx, 22);
  });

  testWidgets('DecoratedColumn 的 itemSpacing 保持兼容', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: DecoratedColumn(
          itemSpacing: 8,
          mainAxisSize: .min,
          children: [
            SizedBox(key: Key('first'), width: 10, height: 10),
            SizedBox(key: Key('second'), width: 10, height: 10),
          ],
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(const Key('second'))).dy, 18);
  });

  testWidgets('reverse 后 spacing 保持在相邻子项之间', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: Align(
          alignment: .topLeft,
          child: DecoratedRow(
            reverse: true,
            spacing: 4,
            mainAxisSize: .min,
            children: [
              SizedBox(key: Key('first'), width: 10, height: 10),
              SizedBox(key: Key('second'), width: 10, height: 10),
            ],
          ),
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(const Key('second'))).dx, 0);
    expect(tester.getTopLeft(find.byKey(const Key('first'))).dx, 14);
  });

  testWidgets('childrenFlex 会扣除 spacing 后分配剩余宽度', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: Align(
          alignment: .topLeft,
          child: DecoratedRow(
            width: 100,
            spacing: 8,
            childrenFlex: .expanded(),
            children: [
              SizedBox(key: Key('first'), height: 10),
              SizedBox(key: Key('second'), height: 10),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('first'))).width, 46);
    expect(tester.getTopLeft(find.byKey(const Key('second'))).dx, 54);
  });

  testWidgets('ignoreNil 移除占位间距并保留子项的 flex 权重', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: Align(
          alignment: .topLeft,
          child: DecoratedRow(
            width: 100,
            spacing: 10,
            ignoreNil: true,
            childrenFlex: .expanded([1, 2, 3]),
            children: [
              SizedBox(key: Key('first'), height: 10),
              NIL,
              SizedBox(key: Key('second'), height: 10),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('first'))).width, 22.5);
    expect(tester.getTopLeft(find.byKey(const Key('second'))).dx, 32.5);
    expect(tester.getSize(find.byKey(const Key('second'))).width, 67.5);
  });

  testWidgets('divider 保持优先于 spacing', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: .ltr,
        child: DecoratedColumn(
          spacing: 8,
          divider: SizedBox(height: 3),
          mainAxisSize: .min,
          children: [
            SizedBox(key: Key('first'), width: 10, height: 10),
            SizedBox(key: Key('second'), width: 10, height: 10),
          ],
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(const Key('second'))).dy, 13);
  });
}
