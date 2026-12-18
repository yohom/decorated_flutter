import 'dart:async';

import 'package:decorated_flutter/decorated_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '_dio_logger_filter.dart';
import '_log_overlay.widget.dart';

final _kDivider = '\n${'-' * 80}\n';

class Logger extends ILogger {
  late final _talker = TalkerFlutter.init(
    settings: TalkerSettings(enabled: enabled),
  );
  Completer<void>? _overlayCompleter;

  /// 截图时可暂时隐藏浮层，保留窗口位置和展开状态。
  final overlayVisible = ValueNotifier(true);

  String get _context {
    try {
      final stackTrace = StackTrace.current;
      final callerFrame = stackTrace.toString().split('\n')[2];
      final classMethodName = callerFrame.substring(8).trim();
      return '[$classMethodName]';
    } catch (_) {
      return '[unknown]';
    }
  }

  @override
  void d(Object content) {
    if (!enabled) return;
    _talker.debug('$_context$_kDivider$content');
  }

  @override
  void w(Object content) {
    if (!enabled) return;
    _talker.warning('$_context$_kDivider$content');
  }

  @override
  void i(Object content) {
    if (!enabled) return;
    _talker.info('$_context$_kDivider$content');
  }

  @override
  void e(Object content) {
    if (!enabled) return;
    _talker.error('$_context$_kDivider$content');
  }

  @override
  void v(Object content) {
    if (!enabled) return;
    _talker.verbose('$_context$_kDivider$content');
  }

  @override
  void openPanel() {
    gNavigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => AnnotatedRegion(
          value: SystemUiOverlayStyle.light,
          child: TalkerScreen(talker: _talker),
        ),
      ),
    );
  }

  @override
  Future<void> openOverlay({Widget? action}) {
    final currentCompleter = _overlayCompleter;
    if (currentCompleter != null) return currentCompleter.future;

    final overlay = gNavigatorKey.currentState?.overlay;
    if (overlay == null) return Future.value();

    final completer = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => ValueListenableBuilder<bool>(
        valueListenable: overlayVisible,
        builder: (_, visible, child) =>
            Offstage(offstage: !visible, child: child),
        child: LogOverlay(
          action: action,
          talker: _talker,
          onClose: () {
            entry.remove();
            _overlayCompleter = null;
            completer.complete();
          },
        ),
      ),
    );
    _overlayCompleter = completer;
    overlay.insert(entry);
    return completer.future;
  }

  @override
  Interceptor dioLogger({List<String>? whitelist, List<String>? blacklist}) {
    final filter = DioLoggerFilter(whitelist: whitelist, blacklist: blacklist);
    return enabled
        ? filter.wrap(
            TalkerDioLogger(
              talker: _talker,
              settings: const TalkerDioLoggerSettings(
                printRequestHeaders: true,
                printResponseHeaders: true,
                printResponseMessage: true,
                printRequestData: true,
                printResponseData: true,
              ),
            ),
          )
        : const Interceptor();
  }

  @override
  NavigatorObserver get navigatorObserver => TalkerRouteObserver(_talker);
}
