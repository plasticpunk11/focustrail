import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/design_tokens.dart';
import '../app/theme/design_tokens_scope.dart';
import 'map_style_smoke_page.dart';

/// Phase 0 Web 冒烟入口（仅用于 `flutter build web -t` 验证地图样式）。
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DesignTokensScope(
          tokens: DesignTokens.light,
          child: MapStyleSmokePage(),
        ),
      ),
    ),
  );
}
