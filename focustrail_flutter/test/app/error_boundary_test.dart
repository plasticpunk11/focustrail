import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/error_boundary.dart';

void main() {
  group('installAppErrorHandlers', () {
    test('FlutterError 上报并继续交给原处理器', () {
      final List<(Object, String)> reported = <(Object, String)>[];
      int previousCalls = 0;
      final FlutterExceptionHandler? original = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails details) =>
          previousCalls += 1;
      final void Function() restore = installAppErrorHandlers(
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {
          reported.add((error, source));
        },
      );
      addTearDown(() {
        restore();
        FlutterError.onError = original;
      });

      final StateError error = StateError('widget boom');
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: StackTrace.current),
      );

      expect(reported, hasLength(1));
      expect(reported.single.$1, same(error));
      expect(reported.single.$2, 'flutter');
      expect(previousCalls, 1);
    });

    test('PlatformDispatcher 错误上报后返回已处理', () {
      final List<(Object, String)> reported = <(Object, String)>[];
      final ErrorCallback? original = PlatformDispatcher.instance.onError;
      final void Function() restore = installAppErrorHandlers(
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {
          reported.add((error, source));
        },
      );
      addTearDown(() {
        restore();
        PlatformDispatcher.instance.onError = original;
      });

      final ArgumentError error = ArgumentError('platform boom');
      final bool handled = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(reported, hasLength(1));
      expect(reported.single.$1, same(error));
      expect(reported.single.$2, 'platform');
    });

    test('还原函数恢复原处理器', () {
      final FlutterExceptionHandler? originalFlutter = FlutterError.onError;
      final ErrorCallback? originalPlatform =
          PlatformDispatcher.instance.onError;
      final void Function() restore = installAppErrorHandlers(
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {},
      );
      expect(FlutterError.onError, isNot(same(originalFlutter)));
      restore();
      expect(FlutterError.onError, same(originalFlutter));
      expect(PlatformDispatcher.instance.onError, same(originalPlatform));
    });
  });

  group('runGuardedApp', () {
    test('正常返回 body 结果', () {
      final int? result = runGuardedApp<int>(
        () => 42,
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {},
      );
      expect(result, 42);
    });

    test('捕获未处理异步错误并标注 zone 来源', () async {
      final List<(Object, String)> reported = <(Object, String)>[];
      final int? result = runGuardedApp<int>(
        () {
          Future<void>.microtask(() => throw StateError('async boom'));
          return 7;
        },
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {
          reported.add((error, source));
        },
      );
      expect(result, 7);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reported, hasLength(1));
      expect(reported.single.$1, isA<StateError>());
      expect(reported.single.$2, 'zone');
    });

    test('同步抛出时返回 null 且错误交给 Zone 处理', () {
      final List<Object> reported = <Object>[];
      final int? result = runGuardedApp<int>(
        () => throw StateError('sync boom'),
        reporter: (Object error, StackTrace stack, {String source = 'app'}) {
          reported.add(error);
        },
      );
      expect(result, isNull);
      expect(reported, hasLength(1));
      expect(reported.single, isA<StateError>());
    });
  });
}
