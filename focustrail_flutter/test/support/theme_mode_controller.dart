import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focustrail_flutter/domain/models/enums.dart';

/// 开发预览页（`test/support/theme_preview_page.dart`）专用的手动主题开关。
///
/// 生产主题的单一来源是 `app/app.dart` 的 `appThemeModeProvider`（读设置项）；
/// 本开关只影响预览页与 golden 测试，属测试基准，故随预览页放在 `test/support/`。
final NotifierProvider<ThemeModeController, AppThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeController, AppThemeMode>(
      ThemeModeController.new,
    );

class ThemeModeController extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.light;

  void setMode(AppThemeMode mode) {
    state = mode;
  }

  void toggle() {
    state = state == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark;
  }
}
