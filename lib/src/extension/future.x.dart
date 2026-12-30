import 'dart:async';

import 'package:decorated_flutter/decorated_flutter.dart';
import 'package:material_ui/material_ui.dart';

typedef LoadingBuilder = Widget Function(
  BuildContext context,
  String loadingText,
);

/// 全局的是否在loading中的stream
final _loadingStreamController = StreamController<Object?>.broadcast();

extension FutureX<T> on Future<T> {
  static LoadingBuilder? loadingWidgetBuilder;
  static Color? backgroundColor;
  static bool loadingCancelable = false;
  static String defaultLoadingText = '加载中...';
  // 默认无超时
  static Duration defaultTimeLimit = const Duration(days: 1);

  /// loading的entry
  ///
  /// 开放访问可以让外部系统自行决定loading的层级
  static OverlayEntry? _loadingEntry;
  static OverlayEntry? get loadingEntry => _loadingEntry;

  static Stream<bool> get inLoading {
    return _loadingStreamController.stream.map((tag) => tag != null);
  }

  static Stream<Object?> get inLoadingTag {
    return _loadingStreamController.stream;
  }

  /// 从调用扩展开始计时，完成时记录耗时并透传结果或异常
  Future<T> logElapsed(String label) {
    final stopwatch = Stopwatch()..start();
    return whenComplete(() {
      try {
        final seconds = stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
        L.i('$label 耗时 ${seconds.toStringAsFixed(3)} s');
      } catch (_) {
        // 日志失败不能覆盖业务结果或异常
      }
    });
  }

  /// 造型为[R]类型
  Future<R> cast<R>() {
    return then((data) => data as R);
  }

  /// 显示loading
  ///
  /// [tag]可以用来区分是谁在loading
  Future<T> loading({
    bool? cancelable,
    Duration? timeLimit,
    String? loadingText,
    Color? backgroundColor,
    bool modal = true,
    Object tag = '__default__',
  }) {
    final context = gNavigatorKey.currentContext;
    if (context == null) {
      throw '请在MaterialApp/CupertinoApp中设置navigatorKey为gNavigatorKey';
    }

    if (modal && _loadingEntry != null) {
      L.i('[DECORATED_FLUTTER] 当前已在Loading中, 跳过此次Loading请求');
      return this;
    }

    _loadingStreamController.add(tag);

    AnimationController? controller;
    OverlayEntry? entry;
    bool entryInserted = false;
    bool removed = false;

    Future<void> __removeLoading() async {
      if (removed) return;
      removed = true;

      final currentController = controller;
      final currentEntry = entry;
      try {
        if (currentController != null &&
            currentController.status != .dismissed) {
          await currentController.reverse();
        }
      } catch (e, s) {
        L.w('[DECORATED_FLUTTER] Loading关闭动画出现异常: $e, 堆栈信息: $s');
      }

      // OverlayEntry.remove() 在 entry mounted 前调用也是安全的。立即失败的
      // Future 可能在下一帧前进入清理逻辑，此时检查 mounted 会留下透明的
      // Overlay，内部 AbsorbPointer 仍会拦截用户输入。
      if (currentEntry != null && entryInserted) currentEntry.remove();
      if (identical(_loadingEntry, currentEntry)) {
        _loadingEntry = null;
      }
      currentController?.dispose();
      controller = null;
    }

    if (modal) {
      final overlay =
          Overlay.maybeOf(context, rootOverlay: true) ?? gNavigator.overlay;
      if (overlay == null) {
        L.w('[DECORATED_FLUTTER] 无法获取到有效的Overlay! 请检查Widget树结构!');
      }

      final theme = Theme.of(context);
      final loadingController = AnimationController(
        duration: const Duration(milliseconds: 128),
        vsync: Navigator.of(context),
      );
      controller = loadingController;
      final opacityAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(loadingController);
      final text = loadingText ?? defaultLoadingText;
      final isCancelable = cancelable ?? loadingCancelable;
      final loadingWidget =
          loadingWidgetBuilder?.call(context, text) ?? ModalLoading(text);
      final loadingEntry = OverlayEntry(
        builder: (context) {
          return Theme(
            data: theme,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: opacityAnimation,
                child: PopScope(
                  canPop: isCancelable,
                  child: GestureDetector(
                    onTap: isCancelable ? __removeLoading : null,
                    child: loadingWidget,
                  ),
                ),
                builder: (context, child) {
                  return Opacity(opacity: opacityAnimation.value, child: child);
                },
              ),
            ),
          );
        },
      );
      entry = loadingEntry;
      _loadingEntry = loadingEntry;

      try {
        overlay?.insert(loadingEntry);
        entryInserted = overlay != null;
        loadingController.forward();
      } catch (e, s) {
        L.w(
          '[DECORATED_FLUTTER] Loading时出现异常, 跳过此次Loading请求, 错误信息: $e, 堆栈信息: $s',
        );
        unawaited(__removeLoading());
      }
    }

    return timeout(timeLimit ?? defaultTimeLimit).whenComplete(() async {
      await __removeLoading();
      _loadingStreamController.add(null);
    });
  }

  /// apply一个回调, 然后返回当前对象
  Future<T> apply<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) async {
    await then(onValue, onError: onError);
    return this;
  }

  /// 根据[condition]判断是否要执行[action]
  Future<T> thenIf(bool condition, VoidCallback action) {
    if (!condition) return this;
    return then((value) {
      action();
      return value;
    });
  }

  /// 根据[condition]判断是否要执行[action]
  Future<T> thenIfNot(bool condition, VoidCallback action) {
    if (condition) return this;
    return then((value) {
      action();
      return value;
    });
  }

  /// 延迟一段时间
  Future<T> delay(Duration duration) async {
    return then((value) async {
      await Future.delayed(duration);
      return value;
    });
  }

  /// 当前 Future 正常结束后返回，单页返回时等待 maybePop 完成。
  Future<void> thenPop<R>({
    String? until,
    R? withValue,
    BuildContext? context,
  }) {
    return then((_) async {
      final navigator = context?.navigator ?? gNavigatorKey.currentState;
      if (until == null) {
        await navigator?.maybePop<R>(withValue);
      } else {
        navigator?.popUntil(ModalRoute.withName(until));
      }
    });
  }

  /// 当前Future正常结束后执行pop
  Future<void> thenPopToRoot() {
    return then((_) => gNavigatorKey.currentState?.clearToRoot());
  }

  /// 当前Future正常结束后推入route
  Future<void> thenPushNamed(String routeName, {Object? arguments}) {
    return then(
      (_) => gNavigatorKey.currentState?.pushNamed(
        routeName,
        arguments: arguments,
      ),
    );
  }

  /// 当前Future正常结束后推入route
  Future<void> thenReplaceNamed(String routeName, {Object? arguments}) {
    return then(
      (_) => gNavigatorKey.currentState?.pushReplacementNamed(
        routeName,
        arguments: arguments,
      ),
    );
  }
}

extension StringFutureX on Future<String> {
  Future<String> operator +(String text) async {
    return (await this) + text;
  }
}

extension IterableFutureX<T> on Future<Iterable<T>> {
  Future<T?> get thenFirstOrNull {
    return then((value) => value.firstOrNull);
  }

  Future<T> get thenFirst {
    return then((value) => value.first);
  }

  Future<List<T>> thenTake(int count) {
    return then((value) => value.take((count)).toList());
  }

  Future<List<R>> thenMap<R>(R Function(T) mapper) {
    return then((value) => value.map(mapper).toList());
  }

  Future<List<T>> thenSkip(int count) {
    return then((value) => value.skip((count)).toList());
  }

  Future<List<T>> thenDistinct({Object Function(T e)? by}) {
    return then((value) {
      if (by == null) return value.toSet().toList();

      final keys = <Object>{};
      return value.where((element) => keys.add(by(element))).toList();
    });
  }
}

extension List2DFutureX<T> on Future<List<List<T>>> {
  Future<List<T>> thenExpand() {
    return then((value) => value.expand((e) => e).toList());
  }
}

extension NullableFutureX<T> on Future<T?> {
  /// 值非空时执行 [action] 并等待结果，值为空时返回 null。
  Future<R?> thenIfNonNull<R>(FutureOr<R> Function(T) action) {
    return then<R?>((value) => value == null ? null : action(value));
  }

  /// 根据值是否为null判断是否要执行[action]
  Future<T?> applyIfNonNull(ValueChanged<T> action) {
    return then((value) {
      if (value != null) {
        action(value);
      }
      return value;
    });
  }
}
