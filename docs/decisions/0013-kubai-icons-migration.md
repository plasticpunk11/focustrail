# ADR-0013：图标库迁移至 Kubai Icons 并按语义分层混用 Line / Two-tone

- 状态：已接受
- 日期：2026-12-28
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §3.2、[testing.md](../testing.md)、[travel-journal-design.md](../travel-journal-design.md) §6、[kubai-icons-migration-plan.md](../kubai-icons-migration-plan.md)

## 背景

2026-12-28 实测：业务代码使用 109 个 Lucide 图标（`lucide_icons_flutter 4.0.3`），另有 5 个 bottom nav SVG（`assets/icons/tabbar/`）与 `flutter_svg 2.5.1`。最初的迁移思路是「Lucide 是线性图标，所以继续选 Kubai Line」，但这是路径依赖而非设计判断。

FocusTrail 兼具**工具效率**（高频返回、关闭、加号、勾选、箭头、筛选、搜索、分享、下载、删除，14–24px 与文字并排）与**地点记忆/成就叙事**（山、足迹、地球、帐篷、邮票、奖杯、地标，卡片/护照/空态/结算独立出现）两种气质；`DesignTokens` 是 9 个中性黑白灰 token 加低饱和语义色，`travel-journal-design.md` §6 要求「克制纸感、不做高度拟物、禁止散落十六进制色」，`MotionTokens` 要求高频切换「近不可察、不表演」并尊重 `MediaQuery.disableAnimationsOf`。

基于 `kubai_icons 0.35.2` / `kubai-icons` v3.11.1 源文件实测：Line 精确命中 108/109，Two-tone 命中 74/109（缺失 `chevron*`、`arrow*`、`plus`、`check`、`x`、`minus`、`circle`、`square`、`footprints`、`stamp`、`palette`、`brush` 等 35 个基础界面控件）。这组数据否决了「全库 Two-tone」。

## 决策

1. 以 `kubai_icons: 0.35.2`（精确锁定，零传递依赖、纯 `CustomPaint` 原生绘制）替换业务代码中的 `lucide_icons_flutter` 与 `flutter_svg`，单一入口 `package:kubai_icons/kubai_icons.dart`。
2. 按语义层级混用风格，遵守官网 *keep one style per area*：
   - **功能控件与仅 Line 可用的对象图标**用 Line：全部 `arrow*` / `chevron*` / `plus` / `check` / `x` / `filter` / `search` / `share` 等，以及 `footprints` / `stamp` / `palette` / `brush` / `frame` 等；
   - **底栏 5 Tab**用 Line + 选中墨点：选中 2.25、未选中 2.0 线宽，选中项在图标下方叠加 4dp 墨点（2026-12-31 调整，原为 Two-tone）；图标语义为 `compass` / `telescope` / `calendar-days` / `notebook-pen` / `route`；
   - **对象与叙事图标**用 Two-tone：48 个已验证存在的清单，共 44 个实际使用、74 处调用点；
   - **Layered** 暂不启用，仅在成就护照主徽章等高光位置另行评估。
3. 参数收口到 `lib/core/widgets/app_icon.dart`：Line 按视觉尺寸派生 `strokeWidth`（≤16 → 2.25、18–20 → 2.0、≥24 → 1.75），`variant` 默认 `outline`（选中态可用 `solidTint` / `lineDuo`），`background` 随主题取 `tokens.bgSurface`（浅）/`tokens.bgCanvas`（深）；Two-tone 的 `color` 回落到 `tokens.inkPrimary`、`lightColor` 取 `tokens.bgElevated`。**禁止** Kubai 官网默认 `kubaiBlue` / `kubaiIndigo` 及彩色色板。所有 `active` / `trigger` / `progress` / `interactive` / `semanticLabel` 等调用点参数完整保留。
4. 点击/悬停/键盘聚焦动效由 `KubaiMotionArea`（`AppIconButton`、`AppButton`、`AppPressable`、`BottomNav`）与图标自身 `PointerWatcher` 触发，不做常驻表演；持续状态用 `active`、一次性事件用 `trigger`，减弱动效时自动静止。
5. 公共组件图标参数由 `IconData` 改为 `Widget`（24 处），调用点统一 `AppIcon(KubaiLineIcon(...) / KubaiDuotoneIcon(...), size:, color:)`；测试以 `find.byWidgetPredicate` 取代 `find.byIcon` 并移除 Lucide `FontLoader`。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 全库 Line | 覆盖率 108/109、零补画、改变量最小 | 对象/成就叙事缺少物件感与记忆点，底栏与卡片视觉重量无层次 | 第一轮的中间态，非最终风格判断 |
| 全库 Two-tone | 底栏与卡片风格绝对统一 | 缺 35 个基础控件，需用 `kubai-duotone` skill 补画且 14px 下实心块面不如线形清晰 | 成本与清晰度双输 |
| 全库 Layered | 质感与动效最强 | 24–96px 与投影边距要求，不适合 14px 文本旁控件 | 网格与职责不匹配 |
| 保留 Lucide | 无迁移成本 | 无原生动效、风格与 Kubai 体系不统一，需维护两套图标资产 | 目标为 100% Kubai Icons |

## 后果

- 正面：控件层识别速度不变，对象层获得双色物件感；无新增第三方传递依赖；动效与 `MotionTokens` 对齐；`kubai_icons` 编译期按名导出，拼错图标名即编译失败。
- 负面/代价：`IconData` → `Widget` 是公共接口 breaking change；golden 属预期视觉变更需按 Windows 基准更新；`kubai_icons` 为 0.x 版本，重命名/删除图标属 breaking change。
- 残留依赖：`shadcn_ui 0.61.2` 仍把 `lucide_icons_flutter` 作为传递依赖，业务代码不直接引用；`THIRD_PARTY_NOTICES.md` 如实登记直接依赖并说明传递依赖与许可。
- 验证方式：`dart format`（改动文件）、`flutter analyze lib test`、`dart run tool/check_layers.dart`、`node tool/run_gates.mjs --fast` 及受影响 feature 定向单测；视觉与 golden 走 Chrome 热重载走查与 GitHub Actions Windows golden。

## 状态变更记录

| 日期 | 变更 | 说明 |
|---|---|---|
| 2026-12-28 | 创建并落地 B0–B4 代码/文档 | 依据 [kubai-icons-migration-plan.md](../kubai-icons-migration-plan.md)；golden 基准与 CI 全量构建按仓库轻量本地策略另行收口 |
| 2026-12-31 | 底栏 5 Tab 改为纯线 + 选中墨点 | 底栏从 Two-tone 改为 Kubai Line：选中 2.25 / 未选中 2.0 线宽，选中项图标下方叠加 4dp 墨点；图标语义更新为 `compass` / `telescope` / `calendar-days` / `notebook-pen` / `route`；玻璃托盘、选中胶囊、文字揭示与动效时间线不变，其余对象/叙事 Two-tone 分层不变 |
