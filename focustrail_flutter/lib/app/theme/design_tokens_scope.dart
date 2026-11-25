// DesignTokens 访问入口（迁移计划 §5.1 路径占位）。
//
// 实现决策：项目采用 Flutter ThemeExtension<DesignTokens> 注入，
// 由 AppTheme.light/dark 与 AppShadTheme 同源派生，比另建 InheritedWidget
// 少一层且已支撑全部 context.tokens 调用。本文件只做门面：
// - 继续导出 DesignTokens 与 DesignTokensContext，避免 feature 直接依赖
//   app_theme.dart 的 Material ThemeData 实现细节。
// - 后期若需替换注入机制，只改此文件，feature 零改动。
export 'design_tokens.dart' show DesignTokens, DesignTokensContext;
