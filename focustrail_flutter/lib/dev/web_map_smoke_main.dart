import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/app_theme.dart';
import 'map_style_smoke_page.dart';

/// Phase 0 Web 冒烟入口（仅用于 `flutter build web -t` 验证地图样式）。
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      child: MaterialApp(
        title: 'FocusTrail map smoke',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const MapStyleSmokePage(),
      ),
    ),
  );
}
