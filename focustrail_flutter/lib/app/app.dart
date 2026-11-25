import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/enums.dart';
import '../domain/models/user_settings.dart';
import 'app_frame.dart';
import 'providers.dart';
import 'router.dart';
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

    return MaterialApp.router(
      title: 'FocusTrail',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: router,
      builder: (BuildContext context, Widget? child) =>
          AppFrame(child: child ?? const SizedBox.shrink()),
    );
  }
}
