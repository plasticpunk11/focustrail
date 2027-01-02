# FocusTrail UI/UX B8 · 专注会话改造记录（2027-01）

> 批次：P2 · B8 专注会话 `focus_session`（出发配置 / 进行中 / 暂停与结束确认 / 漫游出发配置）  
> 日期：2027-01-02  
> 依据：[UI/UX 改版执行计划](../ui-ux-redesign-execution-plan.md)、[design.md](../design.md) v1.4、[B0 基线报告](ui-ux-baseline-2027-01.md)、[B5 试点对拍记录](ui-ux-pilot-2027-01.md)、[B7 首页记录](ui-ux-home-2027-01.md)、[HTML 样张 v5](../../design-demo/ui-ux-direction-demo.html)  
> 范围：`focustrail_flutter/lib/features/focus_session/**`、专注会话测试 / manual 截图、共享 `AppScrubber` 与覆盖层返回钩子；基于 B6 壳层 + B7 首页（`capy/b8-focus-session`）；不改 `web/`、`server/`、不改主题 token 与设计规范值  
> 截图证据：`docs/review/assets/ui-ux-focus-2027-01/`（14 张）  
> Golden：`focustrail_flutter/test/golden/goldens/pilot_focus_{light,dark}.png`（B5 基准，本批无视觉变化，6/6 复验通过）

---

## 0. 结论摘要

**B8 专注会话铺开完成，自动化验证通过。**

- 出发配置与漫游出发配置统一为 `GlassSurface(glass.thick)` 顶部圆角 24dp + 36×4 grabber；全部标签 / 删除 / 邀请 / 开发者折叠 / 开关 / 主次按钮热区 ≥44 / 48dp；`AppScrubber` 从旧 token 与 10/10.5px 小字迁到语义字阶（数字 700 tabular、刻度 11px、单位 caption）并支持减弱动效。
- 专注进行中：顶栏 `glass.regular` + 底部控制坞 `glass.thick` 保持同屏 2 层；暂停遮罩在 `solid` 回退下改纯色遮罩；模态（结束确认 / 放弃抽屉 / 混音 Sheet）进入 `FocusScope` 焦点域，初始焦点在安全按钮（继续专注 / 返回专注），场景与横幅在模态期间 `ExcludeFocus` / `ExcludeSemantics`；Esc 与 Android 返回键只关模态，不再直接关闭整个会话。
- 暂停 / 恢复加入轻触觉（`lightImpact`），确认结束加入中触觉（`mediumImpact`）；暂停时底部控制坞不可点 / 不可聚焦 / 无读屏，焦点落到暂停卡「继续行进」。
- 结束确认与放弃抽屉支持 200% 字号滚动；出发配置在 4 语言 × 1.3× / 2.0× 下修复标签头、开发者折叠、倍速行、计时模式头、漫游目标里程与标尺数值的溢出。
- 自动化：B8 新增 7 项专项测试 + 8 项 4 语言 × 1.3×/2.0× 溢出测试通过；focus_session + pilot + 壳层 + 导航 + AppScrubber / 漫游地点卡共 73/73 通过；pilot golden 6/6 通过；manual 11 个用例生成 14 张截图；analyze 0 issue；`check_layers` / `check_docs_links` 通过。
- 未包含：真机帧时间、TalkBack / VoiceOver 实机走查、iOS 边缘右滑（专注页为 `task` 动效，不适用下钻边缘手势）留 B20–B23。

---

## 1. 改动清单

### 1.1 出发配置 Sheet（`DepartureConfigSheet` / 漫游 `RoamDepartureConfigSheet`）

- 面板从纯色 `bgSurface` + 26 圆角 + 硬编码阴影改为 `GlassSurface(variant: GlassVariant.thick)` + `AppRadii.lg` 顶部圆角 + `AppShadows.glass` 回退；grabber 36×4，关闭按钮保持 44dp 热区，左侧占位 44dp 使步骤圆点居中。
- 出发倒计时全屏遮罩改 `photoScrim` + `textOnMedia` token；倒计时数字 `numeric` 72/800 tabular，标题与路线名走 `label` / `editorial`，并声明 `liveRegion`。
- 加载态改 `Semantics(commonLoading, liveRegion: true)`；缺失路线 / 地点回退走 `DepartureMissingRoute` 语义正文与返回按钮。
- 第 1 步：路线 / 地点摘要、邀请好友行（`AppPressable` 44dp + 语义标签）、计时模式分段 44dp、时长 / 番茄数值改用 `numeric`、提示 `caption`、模式头改 `Wrap` 防 200% 溢出。
- 第 2 步：标签芯片改 44dp 高，主芯片与删除按钮拆为两个独立 `AppPressable`（删除按钮 44×44、语义 `删除 + 标签名`），选中态 `actionPrimary` / `actionPrimaryInk`；「新建标签」按钮 44dp、输入与添加按钮 44dp；标签头改 `Wrap`，开发者折叠行 44dp，开关 44dp 热区，倍速行标题可换行；开发者选项 / 新增标签 / 删除按钮均保留独立 Key 供测试定位。
- 漫游出发配置同步：玻璃 Sheet、语义 token、44dp 热区、倒计时 72/800，保留「无目的地 / 无终点 / 无下一站」文案与断言；目标里程行改 `Expanded` 支持换行。

### 1.2 专注进行中与浮层

- 视图背景 `bgCanvas` → `surfaceCanvas`；缺失路线文案走 `AppTextStyles.body`；加载语义补 `liveRegion`。
- 场景层与浮层层级：模态打开（混音 / 结束确认 / 放弃抽屉）时场景 `ExcludeFocus` + `ExcludeSemantics`；非模态横幅与错误条在模态期间同样排除焦点与语义。
- 模态焦点：`FocusSessionEndConfirmDialog` / `FocusSessionMoreMenu` / `FocusSessionMixerPopover` 包 `FocusScope(autofocus: true)`（默认 closedLoop 循环），结束确认初始焦点在「继续专注」、放弃抽屉在「返回专注」；混音 Sheet 打开时焦点进入 Sheet；暂停卡「继续行进」自动获焦。
- 返回 / Esc：`FocusSessionView` 通过 `CallbackShortcuts` 处理 Esc，通过 `OverlayController.backHandler` 向 `AppShell` 注册返回键拦截；`AppShell` 的 `handleEscape` 与 `PopScope.onPopInvokedWithResult` 先询问 `backHandler`，已消费时不再 `closeTop()`。结果：模态打开时 Esc / 系统返回只关模态，模态关闭后恢复原有「返回关闭专注覆盖层」。
- 暂停态：`FocusSessionPauseMask` 在 `GlassQuality.solid` 时用 `surfaceScrim` 纯色回退，其余走原去饱和矩阵并排除语义；底部控制坞 `IgnorePointer` + `ExcludeFocus` + `ExcludeSemantics`（暂停时不可点 / 不可聚焦 / 无读屏）。
- 浮层安全区：提醒 / 遇见 / 达标横幅顶部改 `MediaQuery.paddingOf(context).top + 84`，错误条底部叠加安全区；结算加载 `liveRegion`。
- 结束确认与放弃抽屉：`SingleChildScrollView` + 最大高度约束（抽屉 0.9 屏高）支持 200% 字号；抽屉正文改 `textSecondary`、grabber 改 `textMuted` 45%；确认 / 取消按钮 48dp，初始焦点取消。
- 触觉：`FocusSessionController.togglePause` 触发 `HapticFeedback.lightImpact()`；`finish(abandoned: false)` 触发 `HapticFeedback.mediumImpact()`（与既有里程碑 / 遇见触觉一致，不滥用）。
- 结伴条 / 目标条 / 错误条 / 遇见 toast / 达标卡全部迁语义 token；遇见 toast 副标题从 85% 透明改为实色 `actionPrimaryInk` 提升对比度。

### 1.3 共享组件与壳层

- `lib/core/widgets/app_scrubber.dart`（出发配置 / 漫游 / 探索地点卡共用）：旧 `inkPrimary` / `inkSecondary` / `hairline` → 语义 token；数值改 `AppTextStyles.numeric` 700 tabular，单位改 `caption`，刻度改 `numeric` 11px；数值行改 `Wrap` 防 200% 溢出；吸附动画改用 `MotionTokens.viewIn` / `easeOutStrong`，减弱动效时直接 `jumpTo`。
- `lib/shared/overlay/overlay_controller.dart`：`OverlayController` 增加 `backHandler` 字段（不触发 Riverpod 状态变更，可在 `initState` / `dispose` 安全设置）；新增 `OverlayBackHandler` typedef。
- `lib/app/app_shell.dart`：Esc 与系统返回在 `closeTop()` 前先调用 `backHandler`；无拦截器时行为与 B6 完全一致。

### 1.4 测试与证据

- 新增 `test/features/focus_session/focus_b8_test.dart`（7 项）：出发配置玻璃 Sheet / 44dp 热区 / 语义字阶 / 自定义标签删除 44；模态安全默认与 Esc / 返回键只关模态 / 场景 inert / 混音焦点 / 暂停 dock 排除；`reduceTransparencyProvider` solid 回退（暂停遮罩无 `BackdropFilter` + 减弱动效）；暂停 / 恢复轻震与确认结束中震；出发向导圆点减弱动效直接终态；漫游出发配置玻璃 Sheet / 44dp / 无终点语义；专注会话源码扫描（无旧 token、硬编码色值、裸 `fontSize`、<11px 字号、旧 `sans/mono` 工厂；仅 HUD 暂停遮罩允许直接 `BackdropFilter`）。
- 新增 `test/features/focus_session/focus_b8_overflow_test.dart`（8 项）：zh / en / ja / zh_Hant × 1.3× / 2.0× 覆盖出发配置第 1/2 步 + 开发者展开、漫游出发配置第 1/2 步、专注主界面、结束确认、放弃抽屉、混音 Sheet。
- 新增 `test/manual/ui_ux_focus_screenshots_test.dart`（manual tag，11 个用例 / 14 张）：`focus_{light,dark}`、`focus_{paused,mixer,end_confirm,more}`、`focus_solid_light`、`departure_{light,dark}`、`departure_tags_light`、`roam_departure_light`、`departure_{en,ja}_200`、`focus_zh_Hant_200`。
- 既有 `pilot_screens_golden_test` 6/6 通过（专注 light/dark 基准无变化）；`ui_ux_pilot_test`、`pilot_overflow_test`、`app_scrubber_test`、`roam_place_sheet_test`、`ui_ux_shell_test`、`navigation_test` 与 focus_session 全套共 73/73 通过。

---

## 2. 前后对比

| 项目 | B5 试点 / 之前 | B8 专注会话 |
|---|---|---|
| 出发配置 Sheet | 纯色 `bgSurface`、26 圆角、硬编码阴影与色值 | `GlassSurface(glass.thick)` + `AppRadii.lg` + `AppShadows.glass` 回退 |
| 标签芯片 / 删除 | 38dp 高、删除嵌套在芯片 `GestureDetector`、旧 token | 44dp 高、主芯片与 44×44 删除独立可聚焦 / 可读屏、语义 token |
| 邀请好友行 / 开发者折叠 / 新建标签 | 32–40dp、raw `GestureDetector`、11–12.5px 小字 | 44dp `AppPressable`、语义标签 / 独立 Key、`label` / `caption` 语义字阶 |
| 出发标尺（`AppScrubber`） | mono 数字、10 / 10.5px 刻度与单位、旧 token、200ms 硬编码动画 | numeric 700 tabular、刻度 11px、单位 caption、语义 token、减弱动效直接跳位、数值行可换行 |
| 出发配置 200% | 标签头 / 开发者行 / 倍速行 / 计时模式头溢出 | 全部 `Wrap` / `Expanded` 自适应，4 语言 × 1.3×/2.0× 通过 |
| 专注模态 | 无焦点域、初始焦点不确定、Esc / 返回键直接关闭整个会话 | `FocusScope` 循环焦点、安全默认焦点、场景 / 横幅 inert、Esc / 返回键只关模态 |
| 暂停态控制坞 | `IgnorePointer` 但仍可聚焦 / 可读屏 | `IgnorePointer` + `ExcludeFocus` + `ExcludeSemantics`，焦点落到暂停卡「继续行进」 |
| 暂停遮罩 | 固定去饱和矩阵，无回退 | `solid` 回退纯色 `surface.scrim`，全量走原去饱和并排除语义 |
| 结束确认 / 放弃抽屉 200% | 固定高度，en 2.0 溢出 300px / 164px | 滚动容器 + 最大高度，4 语言 × 1.3×/2.0× 通过 |
| 触觉 | 仅里程碑 / 遇见 | 暂停 / 恢复轻震、确认结束中震 |
| 源码卫生 | 旧 token、`Color(0x…)`、`AppTextStyles.sans/mono`、<11px 残留 | `focus_session/ui` 扫描 0 处旧 token / 硬编码色 / 裸字号 / <11px / 旧字体工厂 |

截图：`docs/review/assets/ui-ux-focus-2027-01/`（14 张）；B5 对照仍保留在 `docs/review/assets/ui-ux-pilot-2027-01/`。

---

## 3. 客观验证记录

| 检查 | 命令 / 文件 | 结果 |
|---|---|---|
| B8 专项测试 | `flutter test --no-pub test/features/focus_session/focus_b8_test.dart` | 7/7 通过 |
| B8 4 语言 × 1.3× / 2.0× 溢出 | `flutter test --no-pub test/features/focus_session/focus_b8_overflow_test.dart` | 8/8 通过 |
| 专注 + 试点 + 壳层 + 导航回归 | `flutter test --no-pub test/features/focus_session test/features/ui_ux_pilot_test.dart test/features/pilot_overflow_test.dart test/core/widgets/app_scrubber_test.dart test/features/explore/roam_place_sheet_test.dart test/features/ui_ux_shell_test.dart test/features/navigation_test.dart` | 73/73 通过 |
| Pilot Golden | `flutter test --no-pub --tags golden test/golden/pilot_screens_golden_test.dart` | 6/6 通过（专注 light/dark 基准无变化） |
| Manual 截图 | `flutter test --no-pub --tags manual test/manual/ui_ux_focus_screenshots_test.dart --update-goldens` | 11/11 用例通过，生成 14 张截图 |
| Analyze | `flutter analyze --no-pub lib/features/focus_session lib/core/widgets/app_scrubber.dart lib/app/app_shell.dart lib/shared/overlay/overlay_controller.dart test/features/focus_session/focus_b8_test.dart test/features/focus_session/focus_b8_overflow_test.dart test/manual/ui_ux_focus_screenshots_test.dart` | No issues found |
| 分层 | `dart run tool/check_layers.dart` | 通过：domain 零 Flutter 依赖、feature 无交叉 import、Material ratchet 无新增 |
| 文档链接 | `node tools/check_docs_links.mjs` | 通过：160 个文件 / 542 个相对链接 / 0 断链（放行 14 个历史链接） |
| 日常门禁 | `node tool/run_gates.mjs --smoke` | 通过：format-check / check-layers / fn-scan / i18n / lint / 25 项冒烟测试 |

### 3.1 触控与可访问性

- 出发配置：关闭 44×44、邀请好友行 ≥44、标签芯片 / 删除 44×44、新建 / 添加标签 44、开发者折叠 44、开关 44 热区、上一步 / 出发 48；漫游出发关闭 44、出发 48。
- 专注会话：暂停 / 继续 / 结束按钮 48；混音 9 行 52 高 + 滑块 44 热区；结束确认取消 / 确认 48；放弃抽屉返回 48；顶栏返回 / 混音 / 更多 / 倍速 44。
- 模态：`FocusScope(autofocus)` 循环焦点；结束确认初始焦点取消、放弃抽屉初始焦点返回专注、暂停卡初始焦点继续行进；场景与非模态横幅在模态期间 `ExcludeFocus` / `ExcludeSemantics`；加载态 `liveRegion`；向导圆点装饰排除语义；标签删除按钮语义含标签名。
- 对比度：遇见 toast 副标题改实色；抽屉正文改 `textSecondary`；全部文本走语义 token（`contrast_matrix_test` 回归通过）。
- 200%：4 语言 × 1.3× / 2.0× 覆盖出发配置 / 漫游出发配置 / 专注 / 结束确认 / 放弃抽屉 / 混音 Sheet；`focus_zh_Hant_200`、`departure_en_200`、`departure_ja_200` 截图确认无溢出、计时 104px 上限生效。

---

## 4. B0 问题闭环（专注会话范围）

| B0 ID | 级别 | 专注会话范围状态 | 证据 |
|---|---|---|---|
| A1 主按钮不可见 | P0 | 已关闭（继承 B4；出发 / 确认 / 暂停 / 混音均走 `AppButton`） | `app_button_test`、B8 截图 |
| A2 muted 对比度 | P0 | 已关闭（专注 UI 全部语义 token；源码扫描 0 旧 token） | `contrast_matrix_test`、`focus_b8_test` 源码扫描 |
| I1 触控 <44dp | P0 | 已关闭（新增热区均 ≥44/48；B8 专项断言） | `focus_b8_test`、`ui_ux_pilot_test` |
| T1 小字号泛滥 | P1 | 已关闭（`AppScrubber` 10/10.5px → 11/12；专注 UI 无 <11px） | `focus_b8_test` 源码扫描、`_expectNoTinyText` |
| T2 语义字阶 | P1 | 已关闭（出发 / 漫游 / 专注 / 浮层全部走 `AppTextStyles` 语义入口；无 `sans/mono` 旧工厂） | 源码扫描、B8 截图 |
| V3 硬编码色值 | P1 | 已关闭（`focus_session/ui` 0 处 `Color(0x…)`；倒计时 / 结伴 / 错误条迁语义） | 源码扫描 |
| M1 动效常量 | P1 | 出发圆点 / 标尺吸附 / 顶栏切换 / 浮层切换均走 `MotionTokens` | 代码 / `focus_b8_test` |
| M2 减弱动效 | P1 | 出发向导圆点直接终态、标尺直接跳位、暂停卡 / 计时卡 120ms 淡入、混音 Sheet 淡入 | `focus_b8_test`、`ui_ux_pilot_test` |
| M5 毛玻璃回退 | P2 | 专注顶栏 / 控制坞走 `GlassSurface` solid 回退；暂停遮罩 solid 改纯色，测试断言无 `BackdropFilter` | `focus_b8_test`、`focus_solid_light.png` |
| I2 触觉不一致 | P2 | 暂停 / 恢复轻震、确认结束中震；既有里程碑 / 遇见触觉保留 | `focus_b8_test` |
| A4 语义覆盖 | P2 | 标签删除语义含标签名、邀请行合并语义、模态初始焦点、场景 inert、加载 `liveRegion`、装饰圆点排除语义 | `focus_b8_test` |
| V5 间距尺度 | P2 | 出发 / 漫游 / 专注浮层间距统一 `AppSpacing` | 代码 |
| Q1 Golden 覆盖 | P1 | B5 pilot 专注 light/dark golden 复验通过；B8 新增 14 张状态 / 200% 截图 | `pilot_screens_golden_test`、`docs/review/assets/ui-ux-focus-2027-01/` |
| L2 4 语言与缩放 | P1 | 4 语言 × 1.3× / 2.0× 溢出 8/8；新增 3 张 200% 截图 | `focus_b8_overflow_test` |
| B0 专注小字（9.5 / 11） | P1 | 已关闭（顶栏 / 混音 / 出发 / 标尺 / 单位全部 ≥11px） | 源码扫描、`_expectNoTinyText` |

---

## 5. 已知边界与后续

- **真机性能与读屏**：未做真机帧时间 / TalkBack / VoiceOver 走查，按计划留 B20–B23；`focus_solid_light.png` 为 `reduceTransparency` 回退证据。
- **触觉完整规则**：B8 只补暂停 / 恢复 / 确认结束三处主路径；全局按钮按压触觉与分级规则仍按 B20 审计统一。
- **iOS 边缘右滑**：专注会话为 `OverlayMotion.task`（非下钻），不适用 B6 的下钻边缘右滑；返回键 / Esc 语义已覆盖。
- **共享文件改动**：本批改动了 `lib/core/widgets/app_scrubber.dart`、`lib/shared/overlay/overlay_controller.dart` 与 `lib/app/app_shell.dart`（仅新增返回拦截钩子，不改变无拦截器时的 B6 行为）；`web/`、`server/`、主题 token 未动。
- **pilot golden**：B8 主视觉与 B5 一致，未更新 `pilot_focus_{light,dark}.png`；状态变化由 manual 截图与 B8 专项测试锁定。

---

## 6. B8 人工走查清单（供验收使用）

- [ ] 出发配置（路线 / 漫游）：Sheet 为毛玻璃 + 顶部 24 圆角；返回、邀请好友、标签、删除、新建 / 添加标签、开发者折叠、开关、上一步 / 出发热区舒适不误触。
- [ ] 出发配置 200%：en / ja 下标签头、开发者区、倍速行、计时模式头与标尺不溢出；`departure_en_200.png` / `departure_ja_200.png` 对照。
- [ ] 专注进行中：顶栏 / 计时卡 / 控制坞层级清晰；计时 64/800 tabular；暂停后地图去饱和、暂停卡出现、底部 dock 不可操作；`focus_paused.png`。
- [ ] 结束确认：初始焦点在「继续专注」，Esc / Android 返回键先关确认框而不是直接结束会话；`focus_end_confirm.png`。
- [ ] 放弃抽屉：初始焦点在「返回专注」，滑杆可拖动；`focus_more.png`。
- [ ] 混音 Sheet：9 行 ≥44dp、焦点进入 Sheet、Esc 只关 Sheet；`focus_mixer.png`。
- [ ] 减弱透明度 / 低端机回退：顶栏 / 控制坞 / 暂停遮罩为纯色，无模糊；`focus_solid_light.png`。
- [ ] 浅色 / 深色 / zh_Hant 200% 截图与 `design-demo/ui-ux-direction-demo.html` 专注会话风格一致。
