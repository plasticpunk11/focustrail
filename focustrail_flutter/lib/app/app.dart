import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// ignore: depend_on_referenced_packages
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/theme/design_tokens.dart';
import '../data/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/user_settings.dart';
import 'app_frame.dart';
import 'notification_bootstrap.dart';
import 'router.dart';
import 'theme/app_shad_theme.dart';

/// 开发预览页（`lib/dev/theme_preview_page.dart`）专用的手动主题开关。
/// 使用领域枚举 `AppThemeMode`，与设置项单一来源一致。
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

/// 应用主题单一来源：`settings.theme`（Phase 7 与持久化打通）。
final Provider<AppThemeMode> appThemeModeProvider = Provider<AppThemeMode>((
  ref,
) {
  final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;
  return settings?.theme ?? AppThemeMode.light;
});

class FocusTrailApp extends ConsumerWidget {
  const FocusTrailApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppThemeMode mode = ref.watch(appThemeModeProvider);
    final GoRouter router = ref.watch(routerProvider);

    // P2 根集成：ShadApp.router 共享现有 GoRouter routerConfig。
    //
    // shadcn_ui 0.61.2 依赖独立 material_ui 包，其 ThemeMode 与
    // flutter 的同名类型不兼容，故从领域枚举 AppThemeMode 转换后传入。
    // ShadApp.router 内部用 WidgetsApp.router —— 天然提供 Directionality、
    // Localizations、HeroControllerScope（custom + 裸 Router 会缺失这些，
    // 导致 Overlay/Dialog/TextField 抛 No Directionality/MaterialLocalizations）。
    //
    // P11：业务 Material 控件已清零，builder 不再包 flutter Theme 兼容桥；
    // 旧页面 49 处 Theme.of 已全部迁移到 ShadTheme / DesignTokensScope。
    // ShadToaster + ShadSonner 由 ShadApp router 模式自动挂载。
    final mui.ThemeMode shadMode = switch (mode) {
      AppThemeMode.dark => mui.ThemeMode.dark,
      AppThemeMode.light => mui.ThemeMode.light,
    };

    return ShadApp.router(
      title: 'FocusTrail',
      debugShowCheckedModeBanner: false,
      theme: AppShadTheme.light,
      darkTheme: AppShadTheme.dark,
      themeMode: shadMode,
      routerConfig: router,
      // shadcn 注入的是 material_ui 版 MaterialLocalizations，framework
      // 覆盖层（TextInput 等）找的是 flutter 版，故显式注入 flutter 版
      // 三个默认 delegate 覆盖。
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[Locale('zh', 'CN'), Locale('en', 'US')],
      builder: (BuildContext context, Widget? child) => DesignTokensScope(
        tokens: mode == AppThemeMode.dark
            ? DesignTokens.dark
            : DesignTokens.light,
        child: NotificationBootstrap(
          child: AppFrame(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
