import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// ignore: depend_on_referenced_packages
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../domain/models/enums.dart';
import '../domain/models/user_settings.dart';
import 'app_frame.dart';
import 'providers.dart';
import 'router.dart';
import 'theme/app_shad_theme.dart';
import 'theme/app_theme.dart';

/// 开发预览页（`lib/dev/theme_preview_page.dart`）专用的手动主题开关。
final NotifierProvider<ThemeModeController, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  void setMode(ThemeMode mode) {
    state = mode;
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

/// 应用主题单一来源：`settings.theme`（Phase 7 与持久化打通）。
final Provider<ThemeMode> appThemeModeProvider = Provider<ThemeMode>((ref) {
  final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;
  if (settings == null || settings.theme == AppThemeMode.dark) {
    return ThemeMode.dark;
  }
  return ThemeMode.light;
});

class FocusTrailApp extends ConsumerWidget {
  const FocusTrailApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(appThemeModeProvider);
    final GoRouter router = ref.watch(routerProvider);

    // P2 根集成：ShadApp.router 共享现有 GoRouter routerConfig。
    //
    // shadcn_ui 0.61.2 依赖独立 material_ui 包，其 ThemeMode 与
    // flutter/material.dart 的同名类型不兼容，故转换后传入。
    // ShadApp.router 内部用 WidgetsApp.router —— 天然提供 Directionality、
    // Localizations、HeroControllerScope（custom + 裸 Router 会缺失这些，
    // 导致 Overlay/Dialog/TextField 抛 No Directionality/MaterialLocalizations）。
    //
    // 两套主题来源同一份 DesignTokens、跟随同一 mode：
    //   - shadcn 控件：AppShadTheme（theme / darkTheme）
    //   - 旧 Material 页面：builder 内 flutter Theme(data: AppTheme)（P11 移除）
    // ShadToaster + ShadSonner 由 ShadApp router 模式自动挂载。
    final mui.ThemeMode shadMode = switch (mode) {
      ThemeMode.dark => mui.ThemeMode.dark,
      ThemeMode.light => mui.ThemeMode.light,
      ThemeMode.system => mui.ThemeMode.system,
    };
    final ThemeData materialTheme = mode == ThemeMode.dark
        ? AppTheme.dark
        : AppTheme.light;

    return ShadApp.router(
      title: 'FocusTrail',
      debugShowCheckedModeBanner: false,
      theme: AppShadTheme.light,
      darkTheme: AppShadTheme.dark,
      themeMode: shadMode,
      routerConfig: router,
      // shadcn 注入的是 material_ui 版 MaterialLocalizations，旧页面
      // flutter/material 的 TextField/DropdownButton 找的是 flutter 版，
      // 故在 builder 内层再包一份 flutter 版 delegate 覆盖。
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[Locale('zh', 'CN'), Locale('en', 'US')],
      builder: (BuildContext context, Widget? child) => Theme(
        data: materialTheme,
        child: AppFrame(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
