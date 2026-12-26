import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// 应用级错误上报回调：框架错误、平台错误与 Zone 未捕获异步错误都汇总到这里。
typedef AppErrorReporter =
    void Function(Object error, StackTrace stack, {String source});

/// 默认最小日志上报：只写结构化日志，不引入第三方监控 SDK（依赖决策后再接）。
void logAppError(Object error, StackTrace stack, {String source = 'app'}) {
  developer.log(
    '[$source] $error',
    name: 'focustrail.error',
    error: error,
    stackTrace: stack,
  );
}

/// 安装全局错误边界：
/// - `FlutterError.onError`：框架/构建/绘制错误，上报后仍交给原有处理器；
/// - `PlatformDispatcher.instance.onError`：引擎层未捕获错误，上报并标记已处理，
///   避免进程直接退出。
///
/// 返回还原函数（测试或热重启场景用）。
void Function() installAppErrorHandlers({AppErrorReporter? reporter}) {
  final AppErrorReporter report = reporter ?? logAppError;
  final FlutterExceptionHandler? previousFlutter = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    report(
      details.exception,
      details.stack ?? StackTrace.current,
      source: 'flutter',
    );
    previousFlutter?.call(details);
  };
  final ErrorCallback? previousPlatform = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    report(error, stack, source: 'platform');
    return true;
  };
  return () {
    FlutterError.onError = previousFlutter;
    PlatformDispatcher.instance.onError = previousPlatform;
  };
}

/// 在受保护 Zone 中执行启动逻辑：同步抛出与未处理异步错误都会进入 [reporter]，
/// 其余逻辑与普通调用一致。
T? runGuardedApp<T>(
  T Function() body, {
  AppErrorReporter? reporter,
  ZoneSpecification? zoneSpecification,
}) {
  final AppErrorReporter report = reporter ?? logAppError;
  return runZonedGuarded<T>(
    body,
    (Object error, StackTrace stack) => report(error, stack, source: 'zone'),
    zoneSpecification: zoneSpecification,
  );
}
