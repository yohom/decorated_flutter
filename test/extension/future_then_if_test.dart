import 'dart:async';

import 'package:decorated_flutter/src/extension/future.x.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('thenIfNonNull 等待异步回调并返回结果', () async {
    final result = Completer<int>();
    final future = Future<String?>.value('头像').thenIfNonNull((value) {
      expect(value, '头像');
      return result.future;
    });

    result.complete(1);
    expect(await future, 1);
  });

  test('thenIfNonNull 遇到空值时跳过回调', () async {
    final future = Future<String?>.value().thenIfNonNull((value) {
      fail('空值不应执行回调');
    });

    expect(await future, isNull);
  });

  test('thenIf 在 Future 成功后执行回调', () async {
    var called = false;

    final future = Future<void>.value().thenIf(true, () => called = true);

    expect(called, isFalse);
    await future;
    expect(called, isTrue);
  });

  test('thenIf 在 Future 失败时不执行回调并继续传播异常', () async {
    var called = false;

    final future = Future<void>.error('校验失败').thenIf(true, () => called = true);

    await expectLater(future, throwsA('校验失败'));
    expect(called, isFalse);
  });
}
