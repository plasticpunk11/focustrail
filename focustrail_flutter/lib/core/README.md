# core — 跨 feature 通用能力

> core 是基础设施层：**不得 import `lib/domain/**`**（规则 11；历史文件见
> `tool/core_domain_allowlist.txt`）。几何/轨迹算法已迁到
> `lib/domain/services/track_geometry.dart`。

- `utils/format.dart`：`formatDistance` / `formatDurationCompact` / `formatTimerMmSs`（≥1h 出 HH:MM:SS）。
- `utils/date_key.dart`：本地日期 key（`YYYY-MM-DD`）、昨日判定、seed 相对日期生成。
- `theme/layout.dart`：画框宽度 `kAppMaxWidth` 与 Sheet 高度比例（`kSheetHeightRatio`
  / `kSheetFrameHeightRatio`），页面骨架与抽屉统一引用。
- `theme/design_tokens.dart`：9 个颜色 token + success/warning/danger，浅/深两套
  （值相等即 `==`，`DesignTokensScope` 只在 token 真正变化时通知）。
- `widgets/`：跨 feature 组件。可交互表面统一走 `AppPressable`（Focus + 键盘激活键
  Enter/Space/小键盘 Enter/Select + 按压反馈 + Semantics），不要各自实现
  Focus/GestureDetector。
- `widgets/app_sheet.dart`：两个 Sheet 入口共用同一套圆角/barrier/宽度约束与拖动条。
- `widgets/bottom_nav.dart`：玻璃托盘与选中态颜色都来自 `context.tokens`，深浅主题通用。
- 单测：`test/domain/geo_format_test.dart`、`test/core/`、`test/theme/`。
