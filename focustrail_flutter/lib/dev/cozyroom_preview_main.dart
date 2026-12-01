import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app/theme/app_shad_theme.dart';
import '../core/theme/design_tokens.dart';
import 'cozyroom_preview_page.dart';

/// CozyRoom 阶段 6/7 独立预览入口。
///
/// 运行：`flutter run -t lib/dev/cozyroom_preview_main.dart -d chrome`
/// 不注册生产路由；Web 使用内存 Provider，便于验证完整卧室与合并页面。
void main() {
  runApp(
    ProviderScope(
      child: ShadApp(
        theme: AppShadTheme.light,
        home: const DesignTokensScope(
          tokens: DesignTokens.light,
          child: CozyRoomPreviewPage(),
        ),
      ),
    ),
  );
}
