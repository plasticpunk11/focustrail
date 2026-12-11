import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';

/// 测试环境统一固定为简体中文。
///
/// 迁移前的测试断言直接查找中文文案；CI/开发机的系统语言可能是英文，
/// 若跟随系统会让同一批测试因宿主语言不同而失败。需要验证其他语言的用例
/// 通过 `pumpSeededApp(locale: AppLocalePref.en/ja/zhHant)` 显式覆盖。
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();
  binding.platformDispatcher.localeTestValue = const Locale('zh', 'CN');
  binding.platformDispatcher.localesTestValue = const <Locale>[
    Locale('zh', 'CN'),
  ];
  // AppFonts 的语言状态是进程级静态字段，用例之间必须复位。
  setUp(AppFonts.resetForTest);
  await testMain();
}
