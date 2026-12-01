# FocusTrail Flutter 架构评审报告（v2 · 已核实）

> 评审范围：`focustrail_flutter/lib`（185 个 Dart 文件，含 `main.dart`）
> 初版：2026-11-26　｜　v2 核实修订：2026-11-26
> 结论先行：**整体仍是健康的模块化分层架构，domain 纯净、feature 零交叉、测试扎实。但初版把问题归因为"文件放错位置"，实际根因是"层边界缺少 CI 强制约束"；初版多条修复建议不可行或与既定计划冲突，已在本版替换。**

---

## 〇、v1 → v2 修订说明（核实结果）

本版逐条核对了 v1 的全部数字与结论，改动如下。

### 0.1 数字勘误

| 项 | v1 声明 | 实测 | 处理 |
|---|---|---|---|
| 相对 import 条数 | 867 | **1158**（另有 package import 23、相对 export 5、part 1） | 已更正 |
| 超过阈值的文件数 | 5 个 | **18 个**（>500 行、非生成代码；其中 11 个 >20KB） | 已补全 |
| 测试用例数 | 约 210 | 207（41 个文件） | 已更正为 207 |
| `core/widgets` 依赖主题的范围 | "全部" | 20 个中 10 个 | 已更正 |
| `core→app` 的构成 | 仅 theme | theme 16 + `navigation_tab` 1 | 已补全 |
| 每层 README | "每个子目录都有" | `app/`、`dev/`、`features/` 无 | 已更正 |
| 反向依赖总数 | 共 ~160 处 | 指向 `app` 实为 133 处（features 102 + core 17 + shared 4 + dev 10）；另 `core→domain` 1、`app→shared` 1 | 已更正 |

已核实无误、保留原样的数字：185 个文件；各层 23/33/27/31/52/14/4；`app→data 16 / domain 41 / core 6`；`data→domain 66 / core 3`；`core→app 17`；`shared→app 4`；`shared→domain 23`；`features→app 102`；`domain→core 3`；Riverpod 涉及 45 个文件；domain 零 Flutter 依赖。

### 0.2 结论勘误

| v1 结论 | 核实结果 |
|---|---|
| 主题下沉后 `core→app`、`shared→app` 归零 | ❌ `bottom_nav.dart` 仍依赖 `app/navigation_tab.dart`；且 `app_shad_theme.dart` 依赖 `shad_color_scheme.dart`，只移 4 个文件会留下新的 core→app |
| Overlay 整体下沉 `core/`，风险最小 | ❌ `overlay_controller.dart` 依赖 3 个 domain 模型，下沉后 core→domain 增至 4，与既有 domain→core 形成双向；且迁移计划 §3 明确把它放 `app/` |
| `dev/` 会被打进生产包 | ❌ `main.dart` 未引用 dev，`app.dart` 仅注释提及；不可达库不参与构建 |
| 在 `analysis_options.yaml` 加 import 规则 | ❌ 内置 linter 无此能力，custom_lint 已因 Dart 3.11 崩溃移除；CI 已有 `tool/check_layers.dart` 可扩展 |
| 统一为 package import（867 处） | ❌ 数字错误，且非最优（见 §5 末节） |
| `home` 的 controller 逻辑内嵌在 view | ❌ `home_view.dart` 是纯 `StatelessWidget`，无 Provider/Controller |

### 0.3 新增漏判

1. CI 已有 `tool/check_layers.dart`，但**没有**任何 `core/shared/features → app` 的方向规则，反向依赖无法防回归（本版升为第一优先级）。
2. `app ↔ features` 是**双向**依赖（app→features 19 处，features→app 102 处）。
3. `core → domain` 已存在（`core/utils/geo.dart` → `domain/models/route.dart`），core 并非"最底层"。
4. `shared/route_access.dart` 依赖 `domain/services/trek_progress_engine.dart`，**业务规则寄居在 shared 层**，比"map 依赖模型"严重。
5. `design_tokens.dart` ⇄ `design_tokens_scope.dart` 循环 import。
6. `app/theme/motion.dart` 仅被 `dev/theme_preview_page.dart` 引用，属生产死代码。
7. `dev/` 不在 `check_layers.dart` 扫描列表内，完全无约束。
8. `app→shared` 1 处（`derived_providers.dart` → `shared/route_access.dart`）。
9. features 之间交叉依赖实测 **0 处**，是真实强项，v1 未记录。

---

## 一、架构现状总览

```
lib/
├── app/        23 文件   组合根：router、providers(io/web 条件导出)、overlay、theme
├── core/       33 文件   通用 widgets / services / utils / clock
├── data/       27 文件   drift 数据库、repository、seed、平台 focus_store
├── domain/     31 文件   纯模型 + 业务引擎（analytics/settlement/trek_progress）
├── features/   52 文件   10 个功能模块（archive 4、cabin 18、collection 5、explore 7、
│                          focus_session 12、home 1、onboarding 2、settings 1、settlement 1、store 1）
├── shared/     14 文件   map、painting、route_access 等跨 feature 复用
├── dev/         4 文件   主题/组件/地图冒烟页，含独立入口 web_map_smoke_main.dart
└── main.dart    1 文件
```

### 做得好的地方（保持不变）

| 项 | 证据与评价 |
|---|---|
| feature 自治 | feature 之间交叉 import **0 处**，由 `check_layers.dart` 规则 2 强制 |
| domain 纯净 | `lib/domain` 对 `package:flutter/` 与 `dart:ui` 的依赖为 **0**，可独立测试 |
| 状态管理统一 | 45 个文件使用 Riverpod，无混用 |
| 平台隔离 | `app/providers.dart` 条件导出 `providers_io / providers_web`，业务代码不感知平台 |
| 数据层 | Repository 模式 + drift 类型安全数据库，生成代码隔离在 `.g.dart` |
| 测试 | 41 个测试文件、207 个用例，覆盖 domain 引擎、repository、controller、widget 与 golden parity |
| 受控 API | `check_layers.dart` 规则 5 禁止 feature 直接使用 `Scaffold/ScaffoldMessenger/SnackBar/showDialog/showModalBottomSheet/showShadDialog/showShadSheet`，统一走 overlay/toast |
| 注释/文档 | domain/data/core/shared 与 10 个 feature 子目录均有 README |

---

## 二、实测层间依赖

> 口径：按 `import` 语句条数统计（不含 `export`/`part`；全库另有相对 export 5 处、package export 0 处、part 1 处）。脚本 `tools/analyze_deps.ps1` 与本文数字一致，但该脚本不扫描 `export`，也不检查方向约束。

### 2.1 方向正确的依赖

```
app      → data 16, domain 41, core 6, features 19, shared 1   ← 组合根装配，符合预期
data     → domain 66, core 3
features → domain / core / shared（各 feature 0~34 条）
shared   → core 5
domain   → core 3（仅 date_key.dart、format.dart 纯工具）
```

### 2.2 反向依赖（指向 `app` 共 133 处）

| 反向依赖 | 处数 | 构成（实测） |
|---|---|---|
| `features → app` | 102 | `providers.dart` 24、`app_theme.dart` 23、`design_tokens.dart` 21、`overlay_controller.dart` 17、`navigation_tab.dart` 5、`feedback/toast.dart` 5、`derived_providers.dart` 3、`overlay/app_confirm.dart` 2、`app_tab_scope.dart` 2 |
| `core → app` | 17 | `design_tokens.dart` 10、`app_theme.dart` 6、`navigation_tab.dart` 1（来自 `core/widgets/bottom_nav.dart`） |
| `shared → app` | 4 | `trail_map.dart`、`elevation_profile_painter.dart` 各 2，全部指向 theme |
| `dev → app` | 10 | theme、app_shad_theme 等，仅开发页使用 |

> 口径：本节只统计"指向 app"的反向依赖（133 处）。另有 2 处非标准方向（`core→domain` 1：`core/utils/geo.dart` → `domain/models/route.dart`；`app→shared` 1：`app/derived_providers.dart` → `shared/route_access.dart`），见 §2.3 的双向关系。

### 2.3 双向与循环（v1 未记录）

| 关系 | 现状 | 影响 |
|---|---|---|
| `app ↔ features` | app→features 19，features→app 102 | 无法把 app 或 features 单独抽包 |
| `domain ↔ core` | domain→core 3，core→domain 1 | core 不是最底层，"core 只依赖 domain 以下"的假设不成立 |
| `shared → domain(services)` | `route_access.dart` 依赖 `TrekProgressEngine` | shared 承载业务准入规则；而 app 又反向依赖它 |
| `design_tokens ⇄ design_tokens_scope` | 两文件互相 import | 拆分粒度不当，移动时应合并 |

### 2.4 `features → app/theme` 的 44 处真实性质

`app/theme/app_theme.dart` 实测只包含 `AppFonts` 与 `AppTextStyles`（字体/文字样式工厂），**不含 ThemeData 装配**；真正的 ThemeData 在 `app_shad_theme.dart`。因此：

- 23 处 `app_theme` 依赖 = 取字体常量（`AppTextStyles.sans/mono/editorial`）；
- 21 处 `design_tokens` 依赖 = 取 `context.tokens`。

这两类都是纯设计令牌，下沉到 `core/theme` 无概念争议。v1 把它们统称"主题"，掩盖了 `app_theme.dart` 命名误导的问题（应改名为 `text_styles.dart`）。

---

## 三、问题清单（按影响排序）

### P1：层边界没有 CI 强制约束（真正的第一问题）

`tool/check_layers.dart` 已实现 5 条规则（domain 零 Flutter、feature 交叉、feature 禁 data/domain 子目录、Material ratchet、feature 禁用路由级 API），并已接入 `.github/workflows/flutter-ci.yml` 的 "Layer boundaries" 步骤。但它**不检查**：

- `core` / `shared` / `domain` / `data` 是否 import `app/**`；
- `features` 是否 import `app/**`；
- `lib/dev` 是否被非 dev 文件引用；
- `export` / `part` 的方向：现有规则 1/2 会命中它们，但新增规则 6~8 需显式覆盖，否则可用 export 绕过检查。

**后果**：本次发现的 133 处 →app 反向依赖全部"合法"通过 CI，且会继续增长。这不是文件位置问题，而是治理缺失——移动文件只能治一次，规则才能治长期。

### P2：主题与平台 Provider 归属错位（真实，但需修正范围）

| 现状 | 实测 | 问题 |
|---|---|---|
| `design_tokens.dart` / `design_tokens_scope.dart` / `app_theme.dart` 在 `app/theme/` | core 反向依赖 16 处、shared 4 处、features 44 处 | 设计令牌是底层基础设施，却放在组合根 |
| `app/providers.dart` 条件导出 | 被 features 直接引用 24 处 | 它本质是平台适配层，不是"应用装配"；`providers_io.dart` 实测只 import core/data/domain，可整体下沉 |
| `app/derived_providers.dart` | 被 features 引用 3 处 | 派生业务 provider 放在组合根，同样造成反向依赖 |
| `app/navigation_tab.dart` | 被 core 1 处、features 5 处引用 | 4 Tab 枚举属于共享导航词汇，应下沉 |
| `app/app_tab_scope.dart` | 被 features 2 处引用 | Tab 作用域属于共享 UI 设施 |

**注意**：`design_tokens.dart` 与 `design_tokens_scope.dart` 互相 import，移动时应合并为单文件（tokens + `DesignTokensScope` + `context.tokens` 扩展），否则循环会跟着搬到 core。

### P3：Overlay 归属（v1 的"下沉 core"方案不成立）

`app/overlay_controller.dart` 依赖 3 个 domain 模型：

```dart
import '../domain/models/active_focus_snapshot.dart';
import '../domain/models/departure_config.dart';
import '../domain/models/settlement_result.dart';
```

它是覆盖层单一导航源（迁移计划 §3 规则 6），`AppOverlay` sealed 类里携带 `DepartureConfig`、`routeId`、`restoredSnapshot` 等业务载荷。若整体移到 `core/`：

- core→domain 由 1 增至 4，与既有 domain→core 形成双向；
- 与迁移计划 §3 的目录定义直接冲突；
- `core` 被迫承载应用会话状态机，概念更混乱。

因此 v1 的"风险最小"判断不成立。

### P4：超大文件（完整清单）

按"单文件 >500 行（约 14–22KB）应拆分"的口径，实测非生成代码共 **18 个**（其中 11 个 >20KB）：

| 文件 | 行数 | 大小 | v1 是否列入 |
|---|---|---|---|
| `shared/map/trail_map.dart` | 2166 | 67.5 KB | ✅ |
| `features/settlement/ui/settlement_view.dart` | 1398 | 46.0 KB | ✅ |
| `features/explore/ui/route_detail_sheet.dart` | 1370 | 46.5 KB | ✅ |
| `features/focus_session/ui/focus_session_view.dart` | 1269 | 40.8 KB | ✅ |
| `features/focus_session/ui/departure_config_sheet.dart` | 1211 | 38.7 KB | ✅ |
| `features/cabin/ui/painters/furniture_painter.dart` | 797 | 21.9 KB | ❌ 漏 |
| `features/archive/ui/widgets/focus_analytics_panel.dart` | 738 | 25.7 KB | ❌ 漏 |
| `features/home/ui/home_view.dart` | 729 | 24.8 KB | ❌ 漏 |
| `features/onboarding/ui/onboarding_flow.dart` | 670 | 21.8 KB | ❌ 漏 |
| `domain/services/analytics_engine.dart` | 608 | 18.0 KB | ❌ 漏 |
| `features/cabin/ui/modals/photo_album_modal.dart` | 596 | 20.2 KB | ❌ 漏 |
| `features/settings/ui/settings_view.dart` | 570 | 21.7 KB | ❌ 漏 |
| `data/seed/demo_seeder.dart` | 543 | 15.9 KB | ❌ 漏 |
| `features/focus_session/controller/focus_session_controller.dart` | 527 | 16.0 KB | ❌ 漏 |
| `features/store/ui/store_view.dart` | 514 | 17.1 KB | ❌ 漏 |
| `shared/painting/postcard_painter.dart` | 505 | 13.6 KB | ❌ 漏 |
| `features/archive/ui/archive_view.dart` | 504 | 17.0 KB | ❌ 漏 |
| `features/cabin/ui/cabin_view.dart` | 501 | 16.8 KB | ❌ 漏 |

口径说明：`data/database/app_database.g.dart`（262.4 KB / 7911 行）为生成代码，不参与拆分评估，但 v1 未声明排除口径。

### P5：features 内部结构不均衡

| feature | 文件数 | 结构 |
|---|---|---|
| `cabin` | 18 | controller + ui + painters + modals，规范 |
| `focus_session` | 12 | controller + ui + audio，规范 |
| `explore` | 7 | 无 controller，逻辑在 view |
| `collection` | 5 | controller + ui + widgets，规范 |
| `archive` | 4 | controller + ui + widgets，基本规范 |
| `onboarding` | 2 | controller(0.9KB) + ui(21.8KB)，头轻脚重 |
| `home` | 1 | 纯 `StatelessWidget`，只读 provider，**不需要 controller** |
| `settings` | 1 | view 内直接 `ref.read(focusStoreProvider).updateSettings/resetDemoData/clearAllData` |
| `settlement` | 1 | view 内直接调 `savePngToGallery/sharePng`、`overlayControllerProvider` |
| `store` | 1 | view 内直接调 `unlockRoute/restorePurchases` |

v1 把 `home` 一并列为"controller 逻辑内嵌"属误判；真正需要补 controller 的是 `settings`、`settlement`、`store`。

### P6：轻微问题

| 项 | 核实结果 | 评价 |
|---|---|---|
| `dev/` 是否进生产包 | **不会**：`main.dart` 未引用，`app.dart` 仅注释提及 | v1 的判断错误；真实风险是误 import 与死代码 |
| `app/theme/motion.dart` | 仅被 `dev/theme_preview_page.dart` 引用 | 生产死代码，建议删除或并入 tokens |
| `dev/` 约束 | 不在 `check_layers.dart` 扫描列表 | 应加"非 dev 文件禁止 import lib/dev" |
| `shared/route_access.dart` | 依赖 `domain/services/trek_progress_engine.dart` | 业务规则寄居 shared，建议下沉 domain 或改为纯查询函数 |
| `shared → domain` 其余部分 | 19 处为 map/painting 引用模型 | 属合理妥协，保留 |
| import 风格 | 相对 1158 / package 23 | 现状是"几乎全相对"，不是"混用"；不建议全量改（见 §5 末节） |
| README 同步风险 | 各 README 只描述边界，不列文件数 | v1 的"文件数未同步"无实证，删除 |

---

## 四、可维护性评分

| 维度 | 评分 | 说明 |
|---|---|---|
| 模块化 | ★★★★☆ | 分层清晰、feature 零交叉；扣分在 app↔features 双向与 core 非底层 |
| 可测试性 | ★★★★★ | domain 纯逻辑 + Riverpod 可替换 + 207 用例 + golden |
| 一致性 | ★★★★☆ | 命名与 Riverpod 用法统一、feature 无交叉；扣分在 4 个单文件 feature 的逻辑内嵌 |
| 演进成本 | ★★★☆☆ | 指向 app 的反向依赖 133 处且无规则约束，直接拆包会连锁改动 |
| **综合** | **B+** | 骨架优秀；补上边界规则并完成 §5 的 P0 后可达 A- |

v1 的"演进成本 ★★★★☆"偏高：修完 P0 后 `features→app` 仍有 34 处，不能"任意拆包"。

---

## 五、优先级重构清单（已替换为可执行方案）

### P0（先做规则，再做搬迁）

**1. 扩展 `tool/check_layers.dart`（最高性价比，改 1 个文件）**

新增规则，沿用现有 allowlist ratchet 机制：

- 规则 6：`lib/core/**`、`lib/shared/**`、`lib/data/**`、`lib/domain/**` 禁止 import `lib/app/**`；`data`/`domain` 当前为 0，可直接硬禁，`core`(17)、`shared`(4) 过渡期写入 allowlist；
- 规则 7：`lib/features/**` 禁止 import `lib/app/**`（过渡期用 allowlist 记录现有 102 处，只减不增）；
- 规则 8：非 `lib/dev/**` 文件禁止 import `lib/dev/**`；
- 规则 9：允许 `lib/features/**` import `lib/data/providers.dart`（若采纳 P1-4 的 provider 下沉，需同时写进规则，避免规则与代码互斥）。

> 迁移计划 §10.1 与 `check_layers.dart` 注释需同步补这 4 条，否则规则无出处。

**2. 主题下沉（补全 v1 的清单）**

| 动作 | 文件 |
|---|---|
| 移到 `core/theme/` 并合并 | `design_tokens.dart` + `design_tokens_scope.dart` → 单文件（消除循环） |
| 移到 `core/theme/` 并改名 | `app_theme.dart` → `text_styles.dart`（只含 `AppFonts` / `AppTextStyles`） |
| 移到 `core/theme/` | `motion.dart`（或直接删除，当前仅 dev 引用） |
| 视依赖决定 | `app_shad_theme.dart`、`shad_color_scheme.dart` 依赖 `shadcn_ui`，建议保留在 `app/theme/`，只依赖 `core/theme` |

**3. 导航词汇下沉**

`app/navigation_tab.dart` → `core/navigation/app_tab.dart`（enum + 图标），`app_shell`、`router`、`core/widgets/bottom_nav` 全部改为依赖 core。

**验收**：`core→app`、`shared→app` 归零；`dev→app` 可保留（dev 不在生产路径）。

### P1（1~2 个迭代）

**4. 平台 Provider 下沉**

`app/providers_io.dart` / `app/providers_web.dart` → `data/providers_io.dart` / `data/providers_web.dart`，`data/providers.dart` 做条件导出；`app/providers.dart` 删除或保留为过渡 re-export。实测 `providers_io.dart` 只 import core/data/domain，搬迁无需改依赖。

同时把 `activeTrekProvider`、`todayMinutesProvider` 这类派生口径归入 `app/derived_providers.dart` 或 domain，避免 data 层承载业务派生。

**代价**：features 会新增 24 处 `features→data`。必须在规则 9 中显式允许，否则与"features 只依赖 domain/core/shared"的旧表述冲突（Riverpod 全局 provider 无法绕开这一层，这是务实选择，不是退步）。

**5. Overlay 拆分（不要整体下沉）**

推荐做法：

- `AppOverlay` sealed 类改为只携带 `routeId` + 枚举 + 必要纯值，移到 `domain/overlay/app_overlay.dart`（零 Flutter 依赖）；
- `OverlayController` 移到 `core/overlay/overlay_controller.dart`，只依赖 domain 的纯数据；
- `app/overlay/*`（presenter/api/confirm）移到 `core/overlay/`；
- `app/feedback/toast.dart` 移到 `core/feedback/`；若 P0 主题下沉已完成，`app/confirm` 的 `app/theme/...` import 同步改为 `core/theme/...`；
- feature 显示 overlay 时自行 `ref.read` 所需 config/snapshot，不再把 domain 模型塞进 overlay 载荷。

若不想改载荷结构，则保留 `overlay_controller.dart` 在 `app/`，仅在 `core/overlay/` 提供抽象 API 供 feature 依赖——此时只能消除 toast/confirm 的 7 处，`overlay_controller.dart` 的 17 处仍在。

**6. 拆小 feature 并补 controller（一石二鸟）**

先拆 `home_view.dart`（729 行，纯 UI 拆分，无需 controller）与 `settings_view.dart`（570 行）、`store_view.dart`（514 行，同时把 `updateSettings/resetDemoData/clearAllData/unlockRoute/restorePurchases` 抽到 `controller/`）。`settlement_view.dart`（1398 行）随后处理，它同时需要把 `savePngToGallery/sharePng` 的调用收进 controller/service。

### P2（有余力时）

**7. 拆 `trail_map.dart`（放最后）**

2166 行、涉及 golden 与地图渲染，拆为图层/手势/样式/数据映射四个子组件，目标 ≤300 行/文件。它是收益最大但回归风险也最大的一个，应在 P0/P1 完成、边界规则生效后再动。

**8. 其余 >500 行文件**

`route_detail_sheet`(1370)、`focus_session_view`(1269)、`departure_config_sheet`(1211)、`furniture_painter`、`focus_analytics_panel`、`onboarding_flow`、`photo_album_modal`、`analytics_engine`、`demo_seeder`、`focus_session_controller`、`postcard_painter`、`archive_view`、`cabin_view` 按 §3 P4 清单逐个评估；painter 类优先抽私有方法而非拆文件。至此 P4 的 18 个文件全部有归属：`trail_map` 见 P2-7，`settlement`/`home`/`settings`/`store` 见 P1-6，其余 13 个在本条。

**9. `dev/` 治理**

不打包，无需条件编译。只做两件事：规则 8 禁止生产代码 import dev；删除仅 dev 使用的 `motion.dart`（若 P0-2 已删除则跳过）。

**10. `shared/route_access.dart` 归位**

把准入判断下沉到 `domain/services`（纯函数），shared 只保留 UI 适配。这是 v1 未识别的问题，收益高于"shared 是否只依赖 core"的纯风格讨论。

### 明确不建议动

- `providers_io / providers_web` 条件导出机制——优点，保留；
- `shared → domain` 的 map/painting 模型依赖（19 处）——拆收益低、动静大；
- 全量 import 风格迁移——见下。

### 为什么不做全量 import 风格迁移

- 实测 1158 处相对对 23 处 package，改造成本与 diff 噪音极高；
- Flutter 官方风格允许包内相对 import，`always_use_package_imports` 并非默认最佳；
- 拆包取决于各包的 `pubspec` 与 public API，与包内 import 写法无关，v1 的"为拆包做准备"因果关系不成立。

建议只在 CONTRIBUTING 中约定"新文件可用 package 前缀"（不强制、不加 lint），不做批量替换。

---

## 六、修复验收口径

| 阶段 | 验收命令/指标 |
|---|---|
| 规则先行 | `dart run tool/check_layers.dart` 输出新增 4 条规则的基线；CI "Layer boundaries" 步骤通过 |
| 主题下沉 | `shared→app = 0`，`core→app = 1`（仅剩 `bottom_nav → navigation_tab`，由 P0-3 清零）；`flutter analyze` 0 issue；`flutter test --exclude-tags golden` 全绿；golden 通过 |
| 导航下沉 | `core→app` 仍为 0（`bottom_nav` 已改依赖 core） |
| Provider 下沉 | `features→app/providers` 归零，`features→data/providers` = 24（规则 9 允许） |
| Overlay 拆分 | `features→app/overlay*` 归零，`core→domain` 不增加（或仅保留既有 1 处） |
| P0 完成后 | `features→app = 53`（providers 24、overlay 17、toast 5、confirm 2、derived 3、app_tab_scope 2） |
| P1 完成后 | `features→app = 5`（derived 3、app_tab_scope 2）；再归位这两项后为 0 |

> 说明：v1 称"修完 P1 可任意拆包"不成立。实际执行顺序为 theme/navigation → providers → overlay，完成后 `features→app` 为 5；剩余 `derived_providers`(3) 与 `app_tab_scope`(2) 需单独归位才能归零。

---

## 七、执行记录（2026-11-26）

### 7.1 已完成

| 阶段 | 内容 | 结果 |
|---|---|---|
| P0-1 | `tool/check_layers.dart` 新增规则 6~9，新增 `tool/layer_allowlist.txt`（`--update-baseline` 可收缩） | 规则已接入现有 CI |
| P0-2 | 主题令牌下沉：`core/theme/design_tokens.dart`（合并原 tokens + scope，去掉 Material `ThemeExtension`）、`core/theme/text_styles.dart`（原 `app_theme.dart`）、`core/theme/motion.dart` | `core→app` 主题依赖清零 |
| P0-3 | `core/navigation/app_tab.dart`（原 `navigation_tab.dart`） | `core→app` 归零 |
| P1-4 | `data/providers.dart` / `providers_io.dart` / `providers_web.dart`（条件导出机制不变） | `features→app/providers` 归零 |
| P1-5 | `core/overlay/`（controller / api / confirm / presenter）、`core/feedback/toast.dart`；`app/overlay_host.dart` 保留在组合根 | `features→app/overlay*`、`toast`、`confirm` 归零 |
| P1-6（部分） | 新增 `features/settings/controller/settings_controller.dart`、`features/store/controller/store_controller.dart`，持久化调用从 view 收口 | view 只保留展示与瞬态状态 |

### 7.2 验证结果

| 检查 | 结果 |
|---|---|
| `flutter analyze` | **No issues found** |
| `flutter test --exclude-tags golden` | **213 passed** |
| `flutter test --tags golden` | **6 passed** |
| `dart format --set-exit-if-changed` | 通过 |
| `dart run tool/check_layers.dart` | ok；层方向基线剩余 **5 条** |
| 依赖实测 | `features→app = 5`；`core→app = 0`；`shared→app = 0`；`data/domain→app = 0`；`features→data` 仅 `providers.dart`（规则 9 允许） |

### 7.3 执行后的结构

```
lib/app/       组合根：app/router/app_shell/overlay_host/scaffolding/theme(app_shad_theme+shad_color_scheme)
lib/core/      theme(tokens+text_styles+motion) / navigation / overlay / feedback + 既有 widgets/utils
lib/data/      providers*.dart（条件导出）+ database/repositories/seed/store
```

顺带修复：`tool/legacy_material_allowlist.txt` 中原有 9 条基线已全部失效（文件早已不 import Material），已清空，避免 CI 报"基线已清理"。

### 7.4 遗留事项（未在本轮执行）

1. **P1-6 的 UI 拆分**：`home_view`(729)、`settings_view`(570)、`store_view`(514)、`settlement_view`(1398) 仍未拆为 ≤300 行子组件；本轮只完成了 controller 抽取，未改动 widget 树（golden 安全）。
2. **最后 5 条基线**：`app/derived_providers.dart`(3) 与 `app/app_tab_scope.dart`(2)。建议 `app_tab_scope` 直接下沉 `core/widgets`；`derived_providers` 需先决定归属（domain 纯函数 + feature 本地 provider，避免 core/shared 反向依赖）。
3. **`overlay_api.dart` / `overlay_presenter.dart` 未被挂载**：当前 feature 的确认框走 `showAppConfirm` 直调，`OverlayAPI.confirm` 打开 `ConfirmOverlay` 后没有 presenter 呈现（会挂起）。建议下一步在 `app_shell` 挂载 `OverlayPresenter`，或删除这两个死文件。这是本轮执行中发现的既有问题。
4. **P2**：`trail_map.dart`(2166) 等 18 个 >500 行文件未拆。

---

## 附录 A：v1 声明与实测对照

| # | v1 声明 | 实测 | 判定 |
|---|---|---|---|
| 1 | 185 个 Dart 文件 | 185 | ✅ |
| 2 | app/core/data/domain/features/shared/dev = 23/33/27/31/52/14/4 | 一致 | ✅ |
| 3 | app→data 16、domain 41、core 6 | 一致 | ✅ |
| 4 | data→domain 66、core 3 | 一致 | ✅ |
| 5 | core→app 17（全部 theme） | 17，但含 navigation_tab 1 | ⚠️ 部分 |
| 6 | shared→app 4（全部 theme） | 一致 | ✅ |
| 7 | features→app ~102 | 102 | ✅ |
| 8 | shared→domain 23 | 23 | ✅ |
| 9 | domain→core 3（date_key/format） | 一致 | ✅ |
| 10 | 相对 import 867 | 1158 | ❌ |
| 11 | Riverpod 45 文件 | 45 | ✅ |
| 12 | 测试 41 文件约 210 用例 | 41 / 207 | ⚠️ 略高 |
| 13 | 超大文件 5 个 | 18 个（>500 行） | ❌ |
| 14 | core/widgets 全部依赖 theme | 20 中 10 | ❌ |
| 15 | 每层都有 README | app/dev/features 无 | ❌ |
| 16 | 主题下沉后 core/shared→app 归零 | 不可能（navigation_tab） | ❌ |
| 17 | overlay 下沉风险最小 | 依赖 domain，且违反计划 §3 | ❌ |
| 18 | dev 进生产包 | 不会 | ❌ |
| 19 | analysis_options 可加层规则 | 不可行，应用 check_layers | ❌ |
| 20 | home 逻辑内嵌 | 纯 StatelessWidget | ❌ |

*依赖统计口径：`tools/analyze_deps.ps1`（相对 import 解析到层），数字为 import 语句条数；本文另用一次性脚本核对 export/part 与文件行数。*