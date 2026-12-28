# FocusTrail 图标库全面迁移至 Kubai Icons · 第一性原理分析与执行计划

> 创建日期：2026-12-28。状态：**B0–B4 代码、文档与 16 张 Windows golden 基准已实施并合并 `master`**；Chrome 热重载点击动效人工走查待完成。决策见 [ADR-0013](decisions/0013-kubai-icons-migration.md)。（2026-12-29 更新）
> 适用对象：`focustrail_flutter/`（产品功能真源）；`web/` 在 Flutter v1 冻结期只跟随数据，不纳入本计划。
> 决策依据：官网 https://icons.kubai.design/、Flutter 包文档 https://icons.kubai.design/docs/flutter/、官方 skill https://icons.kubai.design/skill/，以及本仓库 `DesignTokens` / `MotionTokens` / `travel-journal-design.md`。

---

## 1. 为什么要重做风格选择

最初的迁移思路是「旧库是 Lucide 线性图标，所以继续选 Kubai Line」，这是**路径依赖**，不是设计判断。本计划从产品本质重新推导，结论修正为**按语义层级混用 Kubai 的 Line 与 Two-tone 两种风格，并以统一的线宽/变体/配色规范收口**；目标仍是 100% 使用 Kubai Icons。

### 1.1 第一性原理拆解

| 维度 | FocusTrail 的事实 | 对图标的约束 |
|---|---|---|
| 产品本质 | 「在真实世界地图上徒步的专注训练工具」：徒步、专注计时、地图/地球探索、旅记、护照贴纸、明信片与海报导出 | 兼具**工具效率**与**地点记忆/成就叙事**两种气质，不是纯表单后台 |
| 视觉体系 | `DesignTokens` 9 个中性黑白灰 token + 低饱和 success/warning/danger；无品牌彩色；`travel-journal-design.md` §6 要求「克制纸感、不做高度拟物、禁止散落十六进制色」 | 任何风格都必须从 token 派生配色；**禁止使用 Kubai 官网默认的蓝/靛**（`kubaiBlue` / `kubaiIndigo`）与彩色色板 |
| 动效性格 | `MotionTokens` 按频率门禁：高频 Tab 切换「近不可察、不表演」，按压 100ms，尊重 `MediaQuery.disableAnimationsOf` | Kubai 的「物体动作」动效应绑定在**点击 / 状态变化**上，不做常驻表演；减弱动效时必须静止 |
| 图标职责 | ① 高频功能控件（返回/关闭/加号/勾选/箭头/筛选/搜索/分享/下载/删除）与文字并排，14–24px；② 对象与叙事（山、足迹、地球、帐篷、邮票、奖杯、地标、POI 类别）独立出现在卡片、里程碑、护照、空态与结算 | 两类职责的视觉重量不同：**控件重识别速度，对象重物件感与记忆点** |

### 1.2 领域专业人士会怎么做

成熟设计系统（SF Symbols、Material Symbols）与 Kubai 官网自身都强调「同一套绘制语法，按区域/职责分配视觉重量」，官网明确建议 *"keep one style per area"*，并给出三风格定位：

| 风格 | 网格 / 尺寸 | 官方定位 | 在 FocusTrail 的位置 |
|---|---|---|---|
| **Line** | 24 网格，16–32px，线宽 0.5–3，四变体 | 与文字并排的界面图标：工具栏、菜单、表单 | 功能控件、文本旁图标、小尺寸操作 |
| **Two-tone** | 16 网格实心，16–48px，浅色主体 + 主色点缀 | 导航、按钮、列表、标签页 | 对象/叙事图标；底部导航 5 tab 区域统一 |
| **Layered** | 前后分层 + 外描边 + 投影，24–96px | 网页、营销页、需要质感与动效的地方 | 暂不用于通用界面；如后续用于护照主徽章，须用 `KubaiIconVariant.soft` + 中性主色并留出投影边距 |

### 1.3 覆盖率实测与约束

现有 109 个 Lucide 图标按名称规范化后，在 Kubai 三风格中的实测覆盖（2026-12-28，基于 `kubai-icons` v3.11.1 / `kubai_icons` 0.35.2 源文件）：

| 风格 | 精确命中 | 缺失的关键图标 |
|---|---|---|
| Line | **108 / 109** | 仅 `xxx` 等极少数 |
| Two-tone | **74 / 109** | `chevron*`、`arrow*`、`plus`、`check`、`x`、`minus`、`circle`、`square`、`footprints`、`stamp`、`palette`、`brush` 等 35 个 |
| Layered | 源文件为 JS 绘制定义，非同名 JSON 清单 | — |

这条数据直接否决了「全库 Two-tone」：缺失的 35 个恰好是最基础的界面控件，硬套要么用官方 `kubai-duotone` skill 补画 35 个（成本高、14px 下实心块面反而不如线形清晰），要么在同一界面混两套命名。因此**控件层必须是 Line，对象层才用 Two-tone**，既符合官方定位，也把补画成本降为零。

---

## 2. 官方资产与安装现状

| 项 | 结论 |
|---|---|
| Flutter 包 | `kubai_icons: 0.35.2`（pub.dev 最新，2026-12-27 发布；Dart `^3.8.0`、Flutter `>=3.32.0`，项目固定 3.47.9 / Dart 3.13.7 兼容；零传递依赖，纯 `CustomPaint` 原生绘制，不打包 SVG 或字体） |
| 官方 skill | 已安装至 `C:\Users\tianc\.workbuddy-ai\skills\kubai-icons`（`git clone --depth 1 https://github.com/kubai087/kubai-icons.git`，`SKILL.md` 已确认存在）。包含 `PROMPT.md`、`styles/duotone/SKILL.md`、`styles/line/SKILL.md`、自检脚本 `scripts/check.mjs` 与导出脚本；许可为 Kubai Icons License（source-available） |
| 导入方式 | 单一入口 `package:kubai_icons/kubai_icons.dart` 导出三风格；按名导出 `KubaiLineIcons.*` / `KubaiDuotoneIcons.*` / `KubaiIcons.*`，拼错在编译期失败 |
| 交互 API | 图标自带 `PointerWatcher`，hover 播放、touch tap 播放一次；`KubaiMotionArea` 监听整个按钮区域的 hover/tap/键盘聚焦（`Focus` + `MouseRegion` + `Listener`，不夺取手势）；`active` 驱动开关/选中态，`trigger` 按值变化播一次，`progress` 定格 0–1，`interactive: false` 关闭；`MediaQuery.disableAnimationsOf` 时自动静止 |

### 2.1 当前工作区状态（如实记录）

为验证技术可行性，工作区已存在**第一轮全库 Line 迁移的未提交改动**，尚未执行本计划的分层风格与参数规范：

- `pubspec.yaml`：已加 `kubai_icons: 0.35.2`，已移除 `lucide_icons_flutter` 与 `flutter_svg`；`assets/icons/tabbar/` 5 个 SVG 已删除。
- `AppTab.iconAsset: String` → `AppTab.icon: KubaiLineIconData`；`BottomNav` 改用 `KubaiLineIcon` + `KubaiMotionArea`；`bottom_nav_test.dart` 同步更新。
- 新增 `lib/core/widgets/app_icon.dart`：通过 `IconTheme` 向 Kubai 图标注入 `size`/`color`。
- 24 处 `IconData` 公共接口改为 `Widget`，61 处 `Icon(...)` → `AppIcon(...)`，109 个图标名完成映射（含 11 个语义映射：`barChart3→chartBar`、`building2→building`、`drama→landmark`、`house→home`、`maximize2→maximize`、`refreshCw→rotateCw`、`refreshCcw→rotateCcw`、`repeat2→repeat`、`rows3→rows`、`slidersHorizontal→sliders`、`trash2→trash`）；测试 finder 改为 `find.byWidgetPredicate`。
- 已接入 `KubaiMotionArea`：`AppIconButton`、`AppButton`、`AppPressable`、`BottomNav`；回放按钮加 `active: _isReplaying`。
- 验证现状：`flutter analyze lib test` 0 error/0 warning（2 条 info）；`dart run tool/check_layers.dart` 通过。全量测试与 golden 尚未执行。

**本计划是在此基础上继续收口，不是推翻重做。** 若希望从干净基线开始，可先 `git checkout -- <图标迁移涉及文件>` 再按 B0 重放（注意工作区内另有其他 unrelated 未提交改动，禁止整体回滚）。

---

## 3. 目标风格与参数规范

### 3.1 风格分层矩阵

| 层级 | 风格 | 覆盖范围 | 命名 |
|---|---|---|---|
| 功能控件 | **Line**（`KubaiLineIcon` / `KubaiLineIcons`） | 全部 `arrow*`、`chevron*`、`chevrons*`、`plus`、`check`、`x`、`minus`、`circle*`、`square`、`xxx`、`redo2`、`undo2`、`filter`、`sliders`、`rows`、`moreHorizontal`、`search`、`settings`、`info`、`copy`、`download`、`share`、`highlighter`、`pencil`、`trash`、`eye`、`history`、`maximize`、`repeat`、`shuffle`、`pause`、`play`、`rotateCcw`、`rotateCw`、`triangleAlert`、`circleCheck`、`volumeX`，以及仅 Line 可用的对象图标 `footprints`、`stamp`、`palette`、`brush`、`frame`、`bird`、`cakeSlice`、`croissant`、`cloudDrizzle`、`mountainSnow`、`languages`、`userPlus`、`shieldCheck`、`volume2` | 与现状一致 |
| 对象与叙事 | **Two-tone**（`KubaiDuotoneIcon` / `KubaiDuotoneIcons`） | 48 个（见 §3.2），含底部导航 5 tab 区域统一 | 同名直接切换 |
| 情感焦点（可选，后续批次） | **Layered**（`KubaiIcon` / `KubaiIcons`） | 仅在成就护照主徽章等高光位置评估；需带 `variant: KubaiIconVariant.soft`、`color: tokens.inkPrimary` 并留出投影边距 | 按需补画/映射 |

### 3.2 Two-tone 对象图标清单（48 个，均已在 `icons-duotone` 中验证存在；其中 44 个在业务代码中实际使用，共 74 处调用点）

- 底部导航区域统一（5）：`compass`、`search`、`calendar`、`home`、`route`
- 自然与地理（13）：`mountain`、`globe`、`map`、`mapPin`、`trees`、`leaf`、`snowflake`、`waves`、`wind`、`flame`、`sun`、`moon`、`landmark`
- 户外、活动与成就（12）：`tent`、`flag`、`target`、`timer`、`trophy`、`gift`、`coffee`、`utensils`、`wine`、`shoppingBag`、`zap`、`sparkles`
- 物件与内容（13）：`bookOpen`、`image`、`imagePlus`、`bell`、`calendarCheck`、`calendarClock`、`calendarDays`、`smartphone`、`chartBar`、`blocks`、`layoutTemplate`、`bug`、`usersRound`
- 语义实体容器（5）：`shield`、`lock`、`inbox`、`tag`、`tags`

> 仅 Line 可用的对象图标（`footprints`、`stamp`、`palette`、`brush`、`frame` 等）保持 Line，不为了风格统一而降级语义；如未来需要统一，用已安装的 `kubai-duotone` skill 按官方规则补画并通过 `scripts/check.mjs` 自检后再加入。

### 3.3 线宽、变体与配色规范（核心参数体系）

统一收口到 `lib/core/widgets/app_icon.dart`，让调用方只声明「哪个图标 + 语义尺寸」，参数由规范中心派生：

**Line 风格**
- `strokeWidth` 按官网「线宽跟文字字重」规则与视觉尺寸绑定：
  - `size ≤ 16`（14–16px 小图标，配 11–12px 辅助字）→ `2.25`（细线不发虚）
  - `size = 18–20` → `2.0`（与常规正文匹配）
  - `size ≥ 24`（24px 底栏/导航/独立图标）→ `1.75`（克制纸感、整像素对齐）
- `variant`：`outline` 为常态；选中/激活态优先用 `KubaiLineVariant.solidTint` 或 `lineDuo`（例如分段控件选中项、设置页选中态），不靠换图标表达状态。
- `background`：浅色主题传 `tokens.bgSurface`，深色主题传 `tokens.bgCanvas`，让 `lineDuo` / `solidTint` 的浅色向当前画布混合，而不是固定混白。

**Two-tone 风格**
- `color`：未显式指定时取 `tokens.inkPrimary`（浅色 `#111112` / 深色 `#F5F5F3`）。
- `lightColor`：`tokens.bgElevated`（浅色 `#ECECE8` / 深色 `#1C1C20`），构成同体系「浅灰主体 + 墨色点缀」双色；**禁止** `kubaiIndigo` 与官网蓝灰/青瓷等彩色色板。
- 尺寸：16–24px；底栏 24px，卡片/里程碑/POI 类别 20–24px，不使用 `badgeColor` / `variant`（Two-tone 不支持）。

**统一规则**
- 通过 `IconTheme.data.copyWith(size:, color:)` 注入，保留 `active` / `trigger` / `progress` / `interactive` / `semanticLabel` 等调用点参数，不覆盖显式设置。
- `AppIcon` 作为 `core/widgets` 叶子组件，只依赖 `flutter/widgets` 与 `kubai_icons`，读取 `context.tokens`（同层 `core/theme`），不引入 `domain` 依赖，符合 `check_layers.dart`。

### 3.4 交互效果规范

| 场景 | 机制 | 说明 |
|---|---|---|
| 可点击图标按钮 / 带图标按钮 / 可点击行 | `KubaiMotionArea(enabled: isEnabled)` | 已接入 `AppIconButton`、`AppButton`、`AppPressable`、`BottomNav`；整块热区（含文字与内边距）的 hover / touch tap / 键盘聚焦都触发一次动效；不拦截原手势 |
| 持续状态（回放中、连接中、选中态） | `active: bool` | 如 `trek_report_view.dart` 回放按钮 `active: _isReplaying`；状态切换时播放进入/退出动效 |
| 一次性事件（未读数变化、重新生成） | `trigger: Object?` | 值变化时播放一次并回到静止（按 `KubaiIconWidget.didUpdateWidget` 语义，前后值非 null 才触发） |
| 减弱动效 | `MediaQuery.disableAnimationsOf(context)` | Kubai 自动跳转终态/保持静止，与 `MotionTokens` 一致；无需额外开关 |
| 静态装饰图标 | `interactive: false`（按需） | 仅当某处图标不参与任何交互且动效会干扰高频阅读时使用 |

---

## 4. 执行批次

> 原则：每批独立验收、独立回滚；不与其他未提交改动混提交。所有命令在 `focustrail_flutter/` 下执行，Flutter 固定 3.47.9 wrapper，不并发跑两个 `flutter test` / `flutter build`。

### B0 · 基线冻结与规范中心落地
- 范围：`lib/core/widgets/app_icon.dart` 升级为参数规范中心（Line 线宽/变体/background，Two-tone color/lightColor），保留全部交互参数；`AppIconButton`、`AppButton`、`AppPressable`、`BottomNav` 的 `KubaiMotionArea` 复核。
- 验收：`dart format`（改动文件）、`flutter analyze lib test` 0 error/0 warning、`dart run tool/check_layers.dart`、`node tool/run_gates.mjs --fast`。
- 回滚：还原上述 5 个 core 文件。

### B1 · 对象类图标切换 Two-tone
- 范围：按 §3.2 的 49 个清单，将对应调用点从 `KubaiLineIcon(KubaiLineIcons.X)` 切换为 `KubaiDuotoneIcon(KubaiDuotoneIcons.X)`；同步更新测试中 `find.byWidgetPredicate` 的类型与 `bottom_nav_test.dart` 的 `tester.widget<KubaiDuotoneIcon>`；`AppTab.icon` 返回类型改为 `KubaiDuotoneIconData`。
- 命令：`dart format` → `flutter analyze lib test` → `dart run tool/check_layers.dart` → `node tool/run_gates.mjs --fast` → 受影响 feature 非 golden 单测（至少 archive / explore / journal / settlement / home / core widgets）。
- 验收：0 error/0 warning；底栏 5 tab 均为 Two-tone；对象图标颜色在深浅主题下均来自 token。
- 回滚：按调用点回切 `KubaiLineIcon`。

### B2 · 选中态变体与状态动效补齐
- 范围：`app_segmented_control.dart` 选中项图标用 `variant: KubaiLineVariant.solidTint`；未读徽标 / 重新生成类按钮按需加 `trigger`；核对所有 `AppIconButton` / `AppButton` 的 `enabled` 与 `KubaiMotionArea.enabled` 一致。
- 验收：相关 widget 单测 + 点击动效手动走查（Chrome 热重载 `tool\use-flutter.cmd run -d chrome`，验证 hover、点击、键盘聚焦、减弱动效）。
- 回滚：还原所选调用点。

### B3 · Golden、文档与合规收口
- 范围：确认视觉变更为预期后按 Windows 基准更新受影响的 golden（`docs/testing.md` 政策）；同步更新 `docs/architecture.md` §3.2、`focustrail_flutter/README.md`、相关模块 README；新增 `docs/decisions/0013-kubai-icons-migration.md`（ADR：背景/决策/替代方案/后果/状态）并登记 `docs/decisions/README.md`；更新 `focustrail_flutter/THIRD_PARTY_NOTICES.md`（`lucide_icons_flutter` ISC → `kubai_icons` Kubai Icons License，source-available，明确图标不得作为通用图标库再发布）。
- 命令：`node tools/check_docs_links.mjs`（0 断链）、`node tool/run_gates.mjs --skip-builds`；CI 全量以 `gh run list --workflow=flutter-ci.yml` 为准。
- 回滚：golden 基准与文档按独立提交回退。

### B4 · 清理与发布前核验
- 范围：确认 `pubspec.lock` 中不再有 `lucide_icons_flutter` / `flutter_svg` 直接依赖；全库 grep `LucideIcons` / `lucide_icons_flutter` / `iconAsset` / `SvgPicture` 为 0；`assets/icons/tabbar/` 已移除；核对 Web/APK 构建（发布前门禁 `node tool/run_gates.mjs`）。
- 验收：上述 grep 全 0，CI 全绿。

---

## 5. 风险与未决项

| 风险 / 未决 | 处理 |
|---|---|
| `kubai_icons` 为 0.x 版本，重命名/删除图标属 breaking change | 锁定 `0.35.2` 精确版本；升级时按官网 `flutter pub upgrade --major-versions kubai_icons` 并跑全量门禁 |
| Two-tone 缺失 35 个基础控件 | 本计划用 Line 承担控件层，不补画；若后续要求全库 Two-tone，用已安装的 `kubai-duotone` skill 补画并跑 `scripts/check.mjs`（需 Node 18+ 与 Chrome） |
| 图标变化导致 golden 大面积失效 | 属预期视觉变更，B3 按 Windows 基准更新；不把失败产物 `test/**/failures/` 提交 |
| Kubai 原生绘制 `CustomPaint` 取代字体图标 | 测试中 `find.byIcon(IconData)` 与 `FontLoader('packages/lucide_icons_flutter/Lucide')` 已改为 `find.byWidgetPredicate` 并移除字体加载；`journal_evidence_capture_test.dart` 截图基准需复核 |
| `shadcn_ui` 仍把 `lucide_icons_flutter` 作为传递依赖 | 可接受：业务代码不直接引用，打包只包含实际使用到的图标；`THIRD_PARTY_NOTICES.md` 需如实说明传递依赖与许可 |
| Layered 风格暂未启用 | 若后续在护照/品牌高光引入，须单独评估投影边距与 `soft` 变体，不默认扩展 |

---

## 6. 相关文档

- [architecture.md](architecture.md) §2–§3、§6、§8：分层与公共接口改动规范
- [testing.md](testing.md)：golden 更新政策与失败产物路径
- [travel-journal-design.md](travel-journal-design.md) §6：克制纸感与配色约束
- [decisions/README.md](decisions/README.md)：ADR 索引
