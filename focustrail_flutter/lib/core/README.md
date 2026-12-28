# core — 跨 feature 通用能力

> core 是基础设施层：**不得 import `lib/domain/**`**（规则 11，无豁免）。几何/轨迹算法已迁到
> `lib/domain/services/track_geometry.dart`；日期/格式化工具已迁到 `lib/domain/support/`。

- `l10n/app_locale.dart`、`l10n/app_locale_pref.dart`：locale 解析与语言偏好枚举。
- `overlay/app_confirm.dart`：统一确认框（覆盖层状态机在 `shared/overlay/`）。
- `services/`：通知权限、屏幕常亮、日程出发预填（通知服务在 `shared/notifications/`）。
- `theme/layout.dart`：画框宽度 `kAppMaxWidth` 与 Sheet 高度比例（`kSheetHeightRatio`
  / `kSheetFrameHeightRatio`），页面骨架与抽屉统一引用。
- `theme/design_tokens.dart`：9 个颜色 token + success/warning/danger，浅/深两套
  （值相等即 `==`，`DesignTokensScope` 只在 token 真正变化时通知）。
- `widgets/`：跨 feature 组件。可交互表面统一走 `AppPressable`（Focus + 键盘激活键
  Enter/Space/小键盘 Enter/Select + 按压反馈 + Semantics），不要各自实现
  Focus/GestureDetector。
- `widgets/app_icon.dart`：图标参数规范中心。Line 线宽/变体/background 与 Two-tone
  color/lightColor 由本组件按 `context.tokens` 派生，调用方只声明图标与语义尺寸；
  公共组件图标参数统一为 `Widget`，详见 [ADR-0013](../../../docs/decisions/0013-kubai-icons-migration.md)。
- `widgets/app_sheet.dart`：两个 Sheet 入口共用同一套圆角/barrier/宽度约束与拖动条。
- `widgets/bottom_nav.dart`：玻璃托盘与选中态颜色都来自 `context.tokens`，5 tab 图标统一
  Kubai Two-tone，深浅主题通用。
- 单测：`test/domain/geo_format_test.dart`、`test/core/`、`test/theme/`。
