# ADR-0015：保留 9 个 DesignTokens 契约，新增语义 token 层

- 状态：已接受
- 日期：2027-01-01
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §3.2、[design.md](../design.md) §3.3 / §7.2、[ui-ux-redesign-execution-plan.md](../ui-ux-redesign-execution-plan.md) B4、[ADR-0003](0003-web-frozen-data-only.md)

## 背景

`DesignTokens` 的 9 个颜色（`bgCanvas` / `bgSurface` / `bgElevated` / `inkPrimary` / `inkSecondary` / `inkMuted` / `hairline` / `ctaBg` / `ctaInk`）与根目录 `web/src/index.css` 的 CSS 变量逐项 1:1 对齐，由 `test/theme/design_tokens_test.dart` 守护。B0 基线发现 legacy `inkMuted`（light/dark `#6E6E76`）在 light `bgElevated` 4.27:1、dark 三个表面 3.92 / 3.67 / 3.36:1，不满足 WCAG AA 4.5:1；同时 `shad_color_scheme.dart` 另有一套 destructive / success 色值，危险按钮前景仅 3.36 / 3.59:1（B0 A1 / A2 P0）。

本轮范围冻结 `web/` 不动，且 `DesignTokens` 9 项被 web 契约与既有 golden 依赖。

## 决策

1. **保留 9 个 legacy token 的字段与值不变**（含 `inkMuted`），继续与 `web/src/index.css` 1:1 对齐；不改 `web/`。
2. 新增 `AppSemanticTokens`（`lib/core/theme/semantic_tokens.dart`）承载 `docs/design.md` §3.3.1 的语义色：`text.muted`（light `#66666E` / dark `#8E8E96`）、`action.destructive` / `action.destructiveInk`、`border.control`、`status.*Soft`、`state.*`、`overlay.badge` 等；`DesignTokens` 通过扩展 getter（`tokens.textMuted` 等）读取，light/dark 同源派生。
3. `inkMuted` 仅保留给 web 契约与过渡期兼容；所有启用状态文字改用 `text.muted`（B4 起共享组件、主题与页面调用点迁移，B24 静态检查禁止新增 `tokens.inkMuted` 文字使用）。
4. `shad_color_scheme.dart` 的 `destructive` / `success` / `mutedForeground` 收敛到语义 token（`action.destructive` / `status.success` / `text.muted`），不再保留两套红 / 绿。
5. 毛玻璃、间距 / 圆角 / 阴影、动效分别由 `GlassTokens` + `GlassSurface`、`layout.dart` 的 `AppSpacing` / `AppRadii` / `AppShadows` / `AppBorders`、`MotionTokens` 承载；新增语义 token 走 `docs/design.md` §4.5 的 minor 流程。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 直接修改 `DesignTokens.inkMuted` 的值 | 改动最小 | 破坏与 `web/src/index.css` 的 1:1 契约；本轮不动 `web/`，需要同步漂移确认 | 违反设计系统 §7.2 的 legacy 契约 |
| 把新语义字段塞进 `DesignTokens` | 单类读取 | 9 项契约与 web 映射测试失效，语义与 legacy 混杂 | 新增 `AppSemanticTokens` 分层更清晰 |
| 在页面继续用 `inkMuted`，B22 统一修 | 不动页面 | P0 A2 会拖延到全量 QA，期间启用文字持续低于 4.5:1 | P0 必须首批关闭 |

## 后果

- 正面：P0 A1 / A2 可在 B4 首批关闭；light/dark 语义色集中、可测；`DesignTokens` 与 web 契约零破坏；主题与共享组件先吃到新 token，页面按批次收敛。
- 负面/代价：theme 层多一个语义层与扩展 getter；B4 需要把现有 `tokens.inkMuted` 调用点迁移到 `tokens.textMuted`（字体迁移会带来预期内的 golden 更新）。
- 后续动作：B5 试点屏 / B6 壳层使用 `GlassSurface`；B24 加静态检查禁止新增 `inkMuted` 与硬编码色值。
- 验证方式：`test/theme/contrast_matrix_test.dart`、`test/theme/design_tokens_test.dart`、`test/core/widgets/app_button_test.dart`、`node tool/run_gates.mjs --smoke`。

## 状态变更记录

| 日期 | 变更 | 说明 |
|---|---|---|
| 2027-01-01 | 创建并落地 | B4 语义 token 层 + P0 A1/A2 修复 |
