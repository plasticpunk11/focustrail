import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/feedback/toast.dart';
import '../core/l10n/app_locale.dart';
import '../core/l10n/app_locale_pref.dart';
import '../core/theme/design_tokens.dart';
import '../core/theme/glass_tokens.dart';
import '../core/theme/text_styles.dart';
import '../data/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/user_settings.dart';
import '../features/journal/ui/journal_feedback.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_frame.dart';
import 'notification_bootstrap.dart';
import 'router.dart';
import 'theme/app_shad_theme.dart';

/// 应用主题单一来源：`settings.theme`（Phase 7 与持久化打通）。
final Provider<AppThemeMode> appThemeModeProvider = Provider<AppThemeMode>((
  ref,
) {
  final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;
  return settings?.theme ?? AppThemeMode.light;
});

/// 根级「减弱透明度」信号（B6 挂到根；B16 接设置页开关）。
///
/// 为 true 时所有 [GlassSurface] 走 `solid` 回退（`surface.default`）。
final Provider<bool> reduceTransparencyProvider = Provider<bool>(
  (ref) => false,
);

/// 根级低端机 / 低性能回退信号（B6 挂到根；B21/B23 实测后按设备或页面降级）。
final Provider<bool> lowEndDeviceProvider = Provider<bool>((ref) => false);

class FocusTrailApp extends ConsumerWidget {
  const FocusTrailApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppThemeMode mode = ref.watch(appThemeModeProvider);
    final GoRouter router = ref.watch(routerProvider);
    final AppLocalePref localePref =
        ref.watch(settingsProvider).valueOrNull?.locale ?? AppLocalePref.system;
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);
    final bool lowEndDevice = ref.watch(lowEndDeviceProvider);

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
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: kSupportedAppLocales,
      // 手选语言优先；「跟随系统」时用自定义解析处理 zh-TW/zh-HK 这类
      // 不带 script 的系统 locale（默认匹配会落到简体）。
      // 伪语言构建（--dart-define=I18N_PSEUDO=true）强制 qps 便于溢出巡检。
      locale: kPseudoLocaleEnabled
          ? kPseudoAppLocale
          : appLocaleOverride(localePref),
      localeResolutionCallback: resolveAppLocale,
      builder: (BuildContext context, Widget? child) {
        // P5/D9：CJK 字形按当前 locale 选择（ja→JP、zh_Hant→TC、其余→SC）。
        // 在 builder 里更新，子树随后构建时取到新的字体链。
        AppFonts.applyLocale(Localizations.maybeLocaleOf(context));
        return DesignTokensScope(
          tokens: mode == AppThemeMode.dark
              ? DesignTokens.dark
              : DesignTokens.light,
          child: GlassQualityScope(
            reduceTransparency: reduceTransparency,
            lowEndDevice: lowEndDevice,
            child: NotificationBootstrap(
              child: JournalFeedbackHost(
                child: AppToastHost(
                  child: AppFrame(child: child ?? const SizedBox.shrink()),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
