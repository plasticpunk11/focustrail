# 旅记手账 Flutter 复刻执行计划（wandernote → 第 4 Tab）

> 状态：**v1.3 产品/存档复核修订（2026-12-13）；T1/T2 已完成，后续实施以 `.trae/specs/journal-flutter-replica/` 的 `spec.md` + `tasks.md` 为验收与任务真源**。
> 源项目：`d:\360Downloads\拾光手账-·-wandernote`（React 19 + TS + Tailwind 4，约 7800 行）。
> 目标：复刻为 Flutter「旅记」体系，整体取代第 4 个 Tab「基地」（CozyRoom，`/cabin`）。
> 本文档保留调研与历史决策；若下文与 v1.3 修订或 spec/tasks 冲突，**以 v1.3 和 spec/tasks 为准**。
>
> **v1.1 复核修订**：①架构归属修正（模型/纯逻辑进 lib/domain，feature 只留 ui/controller）；②stickerCutout 由「绕过」改为「开发期预烘焙 24 张贴纸资产」；③下线清单补全 features/cabin、catalog 成就链、settlement 奇遇联动；④T8 验收口径纳入既有测试基线红灯；⑤补纸纹理程序化直译清单与翻页书成本下调；⑥l10n 工作量策略显式化。
>
> **v1.2 前提更新（2026-12-12 用户确认：软件仍在开发阶段，无需兼容旧数据）**：⑦推翻 v1.1「旧数据表保留归档」的保守决策——v11 迁移直接 **DROP 全部死表**（8 张）+ CREATE 新表，表定义文件同步删除，schema 零死表零死代码；⑧下线清单补专注页途中奇遇提示（`focusSessionEncounter*`）与 `encounters.json`/`TrailCatalog.encounters` 的摘除边界（landmarks 是否幸存由 T0 全局确认）。
>
> **v1.3 第一性原理复核（2026-12-13）**：⑨用户确认仍选择**严格全量复刻**，不改为按日期自动归组的轻阅读档案；⑩NO.20/NO.21 不再依赖已删除的奇遇/纪念品，分别改为累计 10 条画笔笔迹、成功导出 3 次；⑪首版不接相册，仅使用路线/叙事图片，且必须标明其为路线素材，不冒充用户实拍；⑫已保存页和草稿必须持久化完整 `TripData` 快照 + `styleVariant`，不得只存 routeId/摘要；⑬创作累计统计独立持久化、只增不减，领取状态重启/删页后不回退，取消参考项目的演示初始值与默认领取；⑭先补 repository/接线并修复 T3 编译错误，再继续手势与护照；⑮专注页“随笔/照片已保存”的虚假反馈必须在 T10 接通或移除。

---

## 1. 已确认决策（2026-12-12 用户拍板）

| # | 决策 | 内容 |
|---|------|------|
| D1 | CozyRoom 整体废弃 | 第 4 Tab 完全变为「旅记」；纪念品陈列柜、山行日记、衣柜、宝箱奖励、基地档案（含 `features/cabin` 基地档案体系）全部下线，相关代码与测试后续清理 |
| D2 | 接 FocusTrail 36 条路线 | 手账 trip 数据源从真实路线数据派生（照片用路线封面图），不保留 wandernote 京都/冰岛/多洛米蒂演示数据 |
| D3 | 成就护照对接真实数据 | 24 个成就直接读 FocusTrail 真实数据（会话/里程/连击），**替代**现有成就/收集品/奇遇体系 |
| D4 | 视觉适配黑白灰 token | 布局与交互复刻，配色/控件改用项目黑白灰明亮 token，**手写字体保留** |
| D5 | 全量复刻、按阶段验收 | 创作台 + 排版引擎 + 翻页书 + 成就护照 + 导出一次做完，每阶段可验收 |

---

## 2. 涉及领域与专家视角

这次复刻不是「换一个页面」，而是移植一个**自由画布编辑器 + 程序化排版引擎 + 数据游戏化系统**，三个领域各有专家打法：

### 2.1 自由画布编辑器（最大工程量）
- **对象**：420×700 逻辑画布（`trips.ts:14-15`）、12 种元素（header/map/photo/highlights/schedule/editorial-prose/minimal-caption/sticky-note/torn-note/ticket/stamp/doodle）、拖拽/选中/图层上下移/旋转（工具坞 RotateCcw/RotateCw 控件）、画笔涂鸦（荧光笔 multiply 混合 + 普通笔）、30 步撤销重做。
- **专家做法**：不可变元素模型 + 全量快照式历史栈（源项目 `DraftSnapshot` + `pastHistory/futureHistory` 已验证此路线，直接沿用）；渲染分 4 层（纸底 → 元素 → 笔迹 → 选中框/手势层）；命中测试自上而下按 zIndex 逆序。
- **Flutter 对应**：`CustomPainter` 分层绘制 + `GestureDetector` 外层统一手势（不逐元素套 Widget，避免 12 类元素各写一套手势）+ `FittedBox` 把逻辑画布 420×700 缩放到可用舞台；荧光笔用 `Paint.blendMode = BlendMode.multiply`（对应源 `mixBlendMode: 'multiply'`）。

### 2.2 程序化排版引擎（最大移植风险）
- **对象**：`layoutEngine.ts` 1748 行——10 种模板 × 3 变体 × 随机 remix（`pickHighContrastTemplate` 防与近 5 次重复）。已核实**无 DOM/浏览器依赖**，纯数据变换，纯函数移植成立。
- **专家做法**：纯函数移植，`TripData × templateId × variant → List<JournalElement>`，与 UI 零耦合；每个模板单独单测，用固定 seed 对拍 TS 版输出（坐标/尺寸/层级逐一断言）。
- **验证口径**：移植期以 TS 版为黄金参照，做 10 模板 × 3 变体 × 2 示例 trip 的全组合快照测试。

### 2.3 数据与游戏化
- **对象**：三份持久化（总手账本/创作台草稿/成就领取状态）、24 个成就 `evaluate({savedPages, stats})` 纯函数（部分成就同时看 savedPages 计数，聚合器必须覆盖）、成就解锁贴纸/纸张奖励回路。
- **专家做法**：成就评估保持纯函数，由数据聚合服务喂入 `AchievementStats`；成就状态只存 `claimedMap`（领取时间），解锁与否每次实时计算，不落库避免双写不一致。
- **贴纸资产链（v1.1 修正）**：24 个成就共享 6 张 sprite sheet（`focustrail_ach_sheet_1..6.jpg`，资产齐全已核实）；源 `stickerCutout.ts`（493 行：象限裁剪 + marching-squares 轮廓 + Chaikin 平滑 + die-cut 白边）是**纯资产预处理**，不需要移植运行时代码——开发期用 Node 脚本跑一次源逻辑，产出 24 张透明 PNG 进 assets，Flutter 运行时零图像处理代码。HoloStickerCard 的 3D 视差/光泽/星光为运行时动效，Flutter 用 `Transform`(perspective) + 指针跟踪 + 渐变叠加复刻。

### 2.4 横切领域
| 领域 | 源实现 | Flutter 方案 |
|------|--------|--------------|
| 图片导出 | `modern-screenshot` DOM 截图 ×2.5 | `RepaintBoundary.toImage(scale: 2.5)` → 保存（更简单，属降级红利） |
| 纸张/胶带纹理 | `index.css` 10 种纸底 + 4 种胶带，**全部程序化 CSS 渐变，无位图** | CustomPainter 直译参数（颜色/渐变/间距逐条照抄），见 T3 清单 |
| 撕纸边/胶片齿孔 | `clip-path` polygon（44 点）/ repeating-gradient | `Path` 直译 / 渐变直译 |
| 手写字体 | Google Fonts CDN：Ma Shan Zheng / ZCOOL KuaiLe / ZCOOL XiaoWei / Noto Serif SC（均 OFL） | 下载 ttf 进 `assets/fonts` + pubspec；拉丁字体（Plus Jakarta Sans/Caveat/Playfair）**不搬**，UI 壳用项目字体 |
| 贴纸抠图 | `stickerCutout.ts` 493 行 | **预烘焙**（§2.3），运行时零移植 |
| 持久化 | localStorage ×3 | drift 新表 + schema v10→v11；Web 端内存实现（沿用 providers_web 模式） |
| 翻页书动效 | motion 淡入+位移 0.18s（**非 3D 翻页，假翻页**） | `AnimatedSwitcher`/PageView 即可，成本低 |

---

## 3. 现状盘点（两轮探索核实，2026-12-12）

### 3.1 Flutter 侧落点
| 事项 | 现状 | 位置 |
|------|------|------|
| Tab 枚举 | 5 Tab，第 4 个 `cabin('/cabin', 'cabin')`，图标 `assets/icons/tabbar/home.svg` | `lib/core/navigation/app_tab.dart:11,35` |
| Tab→视图映射 | `AppTab.cabin => const CozyRoomBaseView()` | `lib/app/router.dart:53` |
| BottomNav | **无徽标能力**（需新增红点数字） | `lib/core/widgets/bottom_nav.dart` |
| drift schema | `schemaVersion => 10`，逐版本 `if (from < N)` 迁移，迁移测试照 `database_test.dart` v9→v10 模式逐版本补 | `lib/data/database/app_database.dart:62`、`test/data/database_test.dart:399` |
| FocusSession 字段 | `effectiveSeconds`（**无 effectiveMinutes**）、`endedAt`、`routeId`、`tagId`、`distractCount`、`timerMode` | `lib/domain/models/focus_session.dart:6-73` |
| Trek 字段 | `walkedMeters`、`focusSecondsTotal`、`finishedAt`、`hitMilestoneIndices`、`status` | `lib/domain/models/trek.dart:6-54` |
| streak | `StreakEngine.nextStreakDays`，结算时落库 | `lib/domain/services/streak_engine.dart`、`lib/data/store/io_focus_store.dart:277-308` |
| 路线数据 | `assets/data/routes.json` 36 条；标题字段是 **`name`**（非 title）；封面 `assets/images/route_cover_<slug>.jpg`（36 条 0 缺失） | `lib/domain/models/route.dart:48-173` |
| Provider 模式 | `providers.dart` 条件导出 io/web；仓库链式依赖 watch `databaseProvider` | `lib/data/providers_io.dart:53-95` |
| 全屏页模式 | `OverlayAPI.openPage()` + `overlay_host.dart` 组合渲染 | `lib/core/overlay/overlay_api.dart:24` |
| BookOverlay | 定义在 **core 层** `overlay_controller.dart:108-113`，host 按 kind 渲染 3 个 collection view | `lib/app/overlay_host.dart:121-129` |
| 成就 catalog 链 | `content_schema.dart:131` TranslatableDoc → `catalog_repository.dart:86,109,119` 加载 achievements.json → `TrailCatalog.achievements` → `derived_providers.dart:47 achievementProgressProvider`（AchievementEngine.progress）→ 消费方为 collection 3 个 view + cabin 2 处 | 见 §7 |
| settlement 联动 | `settlement_view.dart:324` 跳奇遇图鉴；`settlement_engine.dart:106 souvenirToAward`；奇遇/纪念品发放同在一个落库事务 | `lib/features/settlement/ui/settlement_view.dart`、`lib/data/store/io_focus_store.dart:285` |
| l10n | arb 5 语言（zh 模板/en/ja/zh-Hant/zh-XA），`flutter gen-l10n` 生成入库 | `lib/l10n/arb/` |
| 既有测试基线 | **存在红灯**：focus_flow 3 个 60x 计时测试、catalog_validation/explore 36 条断言旧 10 条、fuji 里程演进、主题浅色等（详见记忆 project_test_baseline_failures） | 全量测试不可能全绿，验收口径见 T8 |

### 3.2 源项目结构（移植映射）
| wandernote | 行数 | → Flutter 归宿 |
|------------|------|----------------|
| `utils/layoutEngine.ts` | 1748 | `lib/domain/services/journal_layout_engine.dart`（纯函数） |
| `types/journal.ts` | 303 | `lib/domain/models/journal_models.dart` |
| `data/achievements.ts` | 564 | `lib/domain/services/journal_achievement_defs.dart`（24 条 + evaluate 内聚；**不进 assets json**——evaluate 是代码逻辑，JSON 无法表达，这也是旧 achievement_engine + achievements.json 双轨被替代的原因） |
| `utils/stickerCutout.ts` + 6 张 sheet | 493 | 开发期 Node 预烘焙脚本 → 24 张透明 PNG 资产，运行时零代码 |
| `components/JournalCanvas.tsx` | 960 | `features/journal/ui/canvas/`（painter + 手势 + SVG 笔迹层 → Path 层） |
| `components/BottomToolDock.tsx` | 865 | `ui/studio/bottom_tool_dock.dart` + 5 抽屉（含旋转控件） |
| `components/AchievementPassportView.tsx` | 916 | `ui/passport/` |
| `components/MasterFlipbookView.tsx` | 464 | `ui/flipbook/`（假翻页：AnimatedSwitcher + 进度条） |
| `components/HoloStickerCard.tsx` | 331 | `ui/passport/holo_sticker_card.dart`（3D 视差 + 光泽/星光动效） |
| `components/DoodleAndStamp.tsx` | 287 | `ui/canvas/doodle_painter.dart`（SVG 涂鸦 → Path 直译） |
| `components/RouteMapCard.tsx` | 191 | `ui/canvas/` 地图元素绘制（等高线/城镇点程序化） |
| `components/TravelogueHub.tsx` | 147 | `ui/journal_page.dart`（Tab 内 hub：分段导航 + 创作按钮） |
| `data/trips.ts` | 582 | **不移植**，改为路线派生（§5）；仅取 CANVAS 420×700 常量 |
| `MobileShell / GlobalTabBar / PlaceholderTabView` | — | **明确不移植**（Flutter 已有壳与导航） |
| `App.tsx` | 1209 | `ui/journal_page.dart` + `controller/journal_controller.dart` |
| 演示资产 kyoto/iceland/dolomites 照片 | — | 不搬运（D2） |

---

## 3a. T0 复核结论（2026-12-12，已回写正文）

- **encounters.json 混载 focusTags（5 个内置专注标签）**——不能整文件删。方案：拆出 `focus_tags.json`（content_schema 新增 TranslatableDoc），删 encounters section 与 encounters.json；同步清理 `assets/data/l10n/*/encounters.json` 覆盖文件与 i18n allowlist（tool/i18n 按 ContentSchema.docs 遍历）。
- **landmarks 与奇遇零耦合**：landmarks/regionPresets/routeShortPlaceLabels 全在 `trail_landmarks.json`，专注页（focus_map.html drawLandmarks）与探索页地图不受奇遇下线影响。§7 原「encounters.json 的奇遇地标」表述已修正。
- **achievementProgressProvider** 消费方实为 collection 1 view + cabin 2 处（base_stats_modal、base_overview_controller）+ 2 测试。
- **行号修正**：BookOverlay 定义 `overlay_controller.dart:108-117`、host switch `:121-133`、落库事务本体 `settlement_repository.dart:23-59`（io_focus_store.dart:299 调用）。
- **执行顺序修正（依赖决定）**：死表被 settings_view 导出、demo_seeder、focus_store 等保留代码引用，**§7 下线整体前置并入 T1**（先建 journal 骨架页接 router，再删 3 组 feature，随后数据层换血）；T7 只剩导出 + 正式图标/l10n 收尾。
- **新增下线点**：`demo_seeder.dart:492-499` 写 4 死表、`shared/painting/postcard_painter.dart`（奇遇明信片渲染器）、`app_locale.dart:88-91 displayCozyDiaryTitle`、`settings_controller.dart:36-40` invalidate cozy providers、`settlement_view.dart:315-326` cabin 跳转与 moments 逻辑、`CabinPropKey`（enums.dart:308，仅 encounter 消费）、`AchievementEngine` 被 seed_test/golden_parity 直连、`trek_progress_engine.dart:46-65 newlyUnlockedEncounters`（专注里程碑奇遇解锁判定）。
- 测试基线：catalog 校验实为 `test/data/catalog_test.dart`（`:44` achievements hasLength(6)、`:76-84` encounters 里程碑断言）；`assets_test.dart` 不断言这两个 json；迁移测试模式 = 原生 sqlite3 建旧库→PRAGMA user_version→打开断言。

---

## 4. 目标架构（v1.1 修正：遵守项目分层约定）

项目成文约定（cozyroom README 边界）：**feature 只允许 `ui/`、`controller/`、`scene/`；domain 模型/catalog/规则位于 `lib/domain/`，持久化位于 `lib/data/`**。v1.0 曾把 domain/engine 放进 feature，已修正：

```
lib/domain/models/
└── journal_models.dart            # JournalElement sealed class / PaperStyle / FontStyle /
                                   # TemplateId / BrushStroke / SavedJournalPage / TripData
lib/domain/services/
├── journal_layout_engine.dart     # 10 模板 × 3 变体 + remix（纯函数）
├── journal_trip_factory.dart      # Route + 会话历史 → TripData（纯函数）
├── journal_achievement_defs.dart  # 24 成就定义 + evaluate 纯函数
└── journal_stats_aggregator.dart  # FocusSession/Trek/streak/savedPages → AchievementStats
lib/data/
├── database/tables/               # 新增 3 表（§6）
└── repositories/journal_repository.dart
lib/features/journal/
├── controller/journal_controller.dart   # 快照历史栈 / 草稿 debounce / 保存 / 领取状态
└── ui/
    ├── journal_page.dart          # Tab 入口：hub（手账本 N / 成就 分段）+ 创作按钮
    ├── studio/                    # 创作台：顶栏、舞台、工具坞、5 抽屉
    ├── canvas/                    # 舞台缩放 + 手势分发 + 元素/纸底/涂鸦 painter
    ├── flipbook/master_flipbook_view.dart
    └── passport/                  # 护照 + holo_sticker_card
```

- 边界：feature 经 `lib/data/providers.dart` 访问 Provider；全屏子页走 `OverlayAPI.openPage()`（创作台是 Tab 内沉浸态，非 overlay——与源一致）；l10n 走 arb。
- 视觉（D4）：画布内元素（相框/胶带/贴纸/纸张）颜色重映射为黑白灰明亮 token，纸张质感与手写字体保留；主按钮红 `#C83E39` → 黑主按钮；底色 `#F7F5F0` → 项目白底 token。

---

## 5. trip 数据源改造（D2 核心）

wandernote 的 `TripPreset`（582 行手写文案数据）不直接移植，改为**从 FocusTrail 真实数据派生**：

```
TripData = f(Route, 用户该路线的 Trek/FocusSession 历史)
```

| TripPreset 字段 | 派生来源 |
|------|----------|
| `id` | `route.id` |
| `title/location/regionTag` | `Route.name` / `region` / `country` |
| `dateLabel/dayNumber` | 用户最近一次该路线会话的 `endedAt`（无会话则路线入库时间） |
| `photos[]` | `assets/images/route_cover_<slug>.jpg` 封面 + 里程碑时刻占位卡（无真实照片是 App 现实，封面即素材；aspect 统一按封面竖图处理） |
| `routeStops/mapTowns` | `Route.milestones`（L1 硬规则：首=0、末=distanceKm）按里程比例归一化 x/y |
| `mapTerrain` | `Route.terrain` 枚举映射 |
| `routeDistance` | `Route.distanceKm` |
| `schedule/highlights/editorialProse/stickyQuote/tornNote/…` | 复用路线叙事段（narrativesFor）+ 通用文案模板库兜底（**逐条手写 36 条不现实**，走「模板 + 参数」路线，与收集品系统同一哲学；批量生成前先出 2–3 条样例验收） |
| `stampMain/stampSub/ticketTitle` | 路线名 + 地区派生 |

**原则**：派生是纯函数、可对任意路线工作（路线 36→N 扩充不改代码）；文案密度不足时模板兜底，不阻断。

---

## 6. 数据层设计（drift v10 → v11）

| 新表 | 内容 | 对应源 |
|------|------|--------|
| `journal_pages` | SavedJournalPage 全量（elements/strokes JSON 列 + templateId/paperStyle/fontStyle/savedAt/updatedAt） | STORAGE_KEY 总本 |
| `journal_draft` | 单行草稿快照（editingPageId/isDirty/elements/strokes…） | DRAFT_STORAGE_KEY（150ms debounce 保留） |
| `journal_claimed_achievements` | achievementId → claimedAt | ACHIEVEMENT_STORAGE_KEY（stats 不落库，实时计算） |

- 迁移（**v1.2**：开发阶段无兼容负担，一步到位）：`app_database.dart` `if (from < 11)` 块 = **DROP 8 张死表** + `migrator.createAll` 建新表；死表清单见 §7。表定义文件（`lib/data/database/tables/` 下对应 8 个 `.dart`）与 DriftDatabase 类中的表引用同步删除。
- 迁移测试照 `test/data/database_test.dart` v9→v10 模式补 v10→v11 用例：断言死表已不存在、3 张新表已建且可增删改查。
- Web 端：`providers_web.dart` 内存实现（刷新即失，与 plan_items 同模式），`WebMemoryCozyRoomStore` 等内存实现同步删除。
- 命名注意：新表 `journal_pages` 与被删旧表 `journal_entries`（山行日记）名称相近，代码评审时防混用。
- 保留表（8 张）：`app_settings`、`app_state`、`focus_sessions`、`focus_tags`、`plan_items`、`plan_occurrence_overrides`、`treks`、`unlocked_routes`（路线解锁属探索/路线库系统，不随收集品下线）。

---

## 7. CozyRoom / cabin / 旧成就收集品下线清单（D1/D3，v1.2 定稿）

**连带面比 v1.0 估计的更大**，逐项列出：

| 类别 | 清单项 |
|------|--------|
| features/cozyroom | `lib/features/cozyroom/` 全部（scene/controller/ui）+ `test/features/cozyroom/` 6 个测试 + `test/golden/cozyroom_golden_test.dart` + goldens + dev/ 下 cozyroom 预览页 |
| features/cabin | `lib/features/cabin/`（基地档案 BaseStatsModal、山行日记 JournalModal、照片相册 PhotoAlbumModal、base_overview_controller）——v1.0 漏判，它与 cozyroom 是两个 feature 但同属基地体系；对应测试一并下线 |
| features/collection | `lib/features/collection/`（3 个 book view + controller + widgets）+ 测试 |
| 成就 catalog 链 | `content_schema.dart:131` achievements TranslatableDoc 与 `:181` 列表项 → `catalog_repository.dart:86,109,119` 加载逻辑 → `TrailCatalog.achievements` 字段 → `derived_providers.dart:47 achievementProgressProvider` → `providers_web.dart:120` 空 list → `assets/data/achievements.json` 文件本身 → `catalog_validation` 测试相应断言 |
| 奇遇 catalog 链（v1.2） | **奇遇不只挂基地**：专注页途中里程碑解锁奇遇卡（l10n `focusSessionEncounterUnlocked/Subtitle`）→ 结算页奇遇卡（`settlementEncounterPostcards`）→ 图鉴（`unlocked_encounters` 表 + collection view）。摘除范围 = `assets/data/encounters.json` → `catalog_repository.dart:119 encountersRaw` → `TrailCatalog.encounters` → 专注页途中提示 UI → 结算卡；`encounters.json` 的奇遇地标（landmarks）是否被专注页地图独立使用由 **T0 全局确认**后定去留 |
| core 层 | `overlay_controller.dart:108-113` BookOverlay/BookKind 枚举与 `overlay_host.dart:121-129` switch 分支（仅当 3 个 collection view 全下线后删，避免悬空） |
| settlement | `settlement_engine.dart:106 souvenirToAward` 纪念品判定 + **奇遇（encounter）判定/发放**（v1.0 漏判：`settlement_view.dart:324` 跳奇遇图鉴、`io_focus_store.dart:285` 落库事务含日记/照片/奇遇/纪念品字段）→ 事务收窄为「会话/trek/streak」后回归专注结算全链路 |
| 接线 | `router.dart:53` 换 `JournalPage`；`app_tab.dart` 图标（kubai.design 选型）与 `tabCabin` 文案改「旅记」；BottomNav **新增徽标能力**（成就可领红点数字，现无此能力） |
| l10n | cozy*/cabin*/collection*/settlement 收集品文案 + `focusSessionEncounter*` + `settlementEncounter*` 全部移除（5 个 arb）+ `flutter gen-l10n` |
| 数据表（v1.2：直接删除） | **DROP 8 张死表**：`cozy_diary_entries`、`cozy_furniture`、`cozy_profiles`、`cozy_unlocked_collectibles`、`souvenirs`、`unlocked_encounters`、`journal_entries`（山行日记）、`trip_photos`（日记照片）；表定义 `.dart` 文件与 DriftDatabase 引用同步删除。保留 8 张见 §6 |

结算页腾出的「收藏反馈」位改为引导去旅记（如「这趟旅程已可入册」跳转创作台，O1）。

---

## 8. 分阶段任务（T0–T9，全量一次计划、逐阶段验收）

> 执行约定：每阶段跑 `flutter analyze` + **新增/受影响**测试全绿再进下一阶段；关键阶段后由子智能体复查；环境注意——flutter 命令用 PowerShell + 大 timeout，统一 `D:\flutter-3.47.9`。

### T0 只读确认（不改码）✅ 已完成（2026-12-12）
- 子智能体复核完成，结论已并入 §3a；landmarks 与奇遇零耦合、encounters.json 混载 focusTags 需拆分等 8 项差异已修正。
- **执行顺序修正落地**：因死表被保留代码引用，§7 下线整体前置并入 T1。

### T1 数据层 ✅ 已完成（2026-12-12，双子智能体并行 + 统一验证）
- T1a 骨架：`features/journal/ui/journal_page.dart` 占位页 + `router.dart` 接线 + `AppTab.cabin`→`AppTab.journal('/journal','journal')` + arb `tabJournal`/`journalHubTitle`/`journalHubEmptyHint`（5 语言）。
- T1b/c/d：删 features/cozyroom、cabin、collection 三组 + 6 测试文件 + dev 预览 + integration_test；删 8 死表定义 + drift_cozy_room_store/web_memory_cozy_room_store/cozy_room_seeder/旧 journal/photo/encounter repository；v11 迁移 DROP 8 死表 + CREATE 3 新表（build_runner 重生成通过）；encounters.json→focus_tags.json 拆分（含 l10n 覆盖文件迁移）、achievements.json/AchievementEngine/CabinPropKey/postcard_painter/Souvenir/TrailEncounter 链删除；settlement_view 结构改写（moments/奇遇卡/纪念品卡删，`_continue` 按 justFinished 跳 `/journal`）；settings_view 导出收窄；settlementContinueSouvenir/settingsClearAllMessage 文案更新（5 语言）。
- 验证：test/data 42/42 绿、bottom_nav 23 绿、catalog/models/settlement_engine/trek_progress_engine 等 42 用例绿；全量 analyze 在本任务范围内 **error 归零**。
- **遗留 1**：`focus_session_controller.dart` 正被外部进程重构（引用尚不存在的 `core/utils/geo.dart`、`CumulativeTrack`/`TrackPosition`），产生 12 个与本项目无关的 error，阻塞 onboarding/settings/settlement 三个 harness 测试加载；本任务仅做了最小干预（删 :511 已删参数 `pendingMoments` 传参）。外部重构落地后该 12 error 自愈、3 测试可跑。
- **遗留 2**：controller 内 PendingMoment 拾光链（:73/:101/:166/:202/:337/:484/:550）已无落库去处，待外部重构完成后整体收窄（NarrativeEngine 保留叙述段 API）。
- **遗留 3**：`lib/domain/models/trail_moment.dart`/`journal_render_ref.dart`/`achievement.dart` 与 enums 中 EncounterKind/WildlifeMotif/SouvenirSymbol/AchievementCategory 待收窄删除（achievement.dart 已无消费方可直接删）。

### T2 领域模型 + 排版引擎移植 ✅ 已完成（2026-12-12，含子智能体复查修复）

- **T2a** `lib/domain/models/journal_models.dart`：13 枚举（wire 对齐 TS）+ `JournalElement` sealed class（12 子类，基类 `==`/hashCode 走 toJson 深比较，可选字段 null 不输出）+ `TripData`（含 fromJson/toJson）+ `SavedJournalPage`/`JournalBrushStroke` + 9 条版式蓝图与 4 条混排预设常量；`deepJsonEquals` 公共导出（元素比较与测试共用）。
- **T2b** `lib/domain/services/journal_layout_engine.dart`：layoutEngine.ts 1748 行逐段移植（9 模板 × 3 变体 + clamp + 抽取 + compose + 反相似洗牌）。随机对齐 = TS 侧 `Math.random` monkeypatch mulberry32、Dart 侧注入 `Mulberry32` 同种子（uid/jitter/shift 消耗次数与顺序逐一对齐）；`Math.round` → `_tsRound`、`toFixed(1)` → `toStringAsFixed(1)`；元素 id 因 JS `toString(36)` 不可复刻，对拍两侧剔除（文档约定）。
  - **黄金参照**：`tools/gen_journal_golden.mjs`（用 web 工程 typescript 的 transpileModule 转译源 TS 为 CJS 跑全组合）→ `test/domain/fixtures/journal_layout_golden.json`；`node tools/gen_journal_golden.mjs` 可再生成。
  - **对拍规模**：版式 false/true 模式各 90 组（3 trip × 10 rawId × 3 变体）+ 抽取 28 组（含 fallback header）+ compose 18 组 + 洗牌 27 组 + next 9 组 + 纸张/字体连抽，`test/domain/journal_layout_golden_test.dart` 16 用例全绿。
- **T2c** `lib/domain/services/journal_trip_factory.dart`：`TripData = f(Route, NarrativeSegment[], JournalTripHistory)` 纯函数（dayNumber=dateLabel 跟随会话历史、里程碑→途经点/城镇/日程、TerrainTag→地图三档、叙事段 photoUrl/captions/journalTitles 驱动文案与照片池、src 去重、坐标度分格式化、无叙事段走结构兜底）；样例输出脚本 `tools/journal_trip_sample.dart`（`dart run` 直跑），**3 条样例（wugongshan-classic / camino-frances / tre-cime 兜底）待用户验收后全量 36 条**。
- **子智能体复查修复（3 真实缺陷 + 盲区锁定）**：① compose 空 textBlocks 的 `sublist` RangeError → `_slice` 安全切片（TS slice 语义）；② compose 0 图/2 图分支 map height 未按 TS 强制覆盖（196/202）→ `_relocateMap`；③ `estimateTextHeight` minimal-caption meta 空串 falsy 判断。fixture 相应扩充（0 图有/无地图、map 高度 214、空 textBlocks、meta=''、recent>3、true 模式 90 组），compose 输入改为 fixture 直录 bag 结构。
- **设计取舍记录**：`JournalElement.fromJson` 对未知 type 保持 fail-fast（严格 schema 与 json_utils 一致；历史存档导入属未来需求）；golden 脚本硬编码源目录/TS 库绝对路径（一次性对拍工具，换机需改两行）。
- **验证**：flutter analyze 本任务文件 0 issue（外部进程遗留 12 error 仍在）；`test/domain` 全目录 195 用例全绿（基线红灯清单未扩大）。

### T3 画布渲染层 + 资产预烘焙
- **预烘焙脚本**（先做）：Node 跑源 `stickerCutout.ts` 逻辑 × 24 成就 `stickerArt(src=sheet, region)` → 24 张透明 die-cut PNG 进 `assets/journal/stickers/`；运行时零图像处理代码。
- 4 款手写字体 ttf 入库（OFL；走代理 127.0.0.1:7897 或手动下载）+ 加载测试；拉丁字体不搬。
- `paper_painter`：10 纸底参数直译（颜色/渐变/间距逐条照抄 index.css:26-103，配色替换为黑白灰 token，保留质感层级：点阵/格纹/暗片/星点/横线信纸）；`element_painter`（12 元素，含 7 相框/4 胶带/胶片齿孔/撕纸边 Path 直译/地图卡）；`doodle_painter`（11 涂鸦 + 邮票/票据/便签/蜡封，SVG → Path）。
- golden：固定 trip + 模板组合出基准图。

### T4 交互层
- 选择/拖拽/图层/删除/旋转（工具坞 ± 步进）/画笔（荧光笔 BlendMode.multiply + 普通笔）/撤销重做（30 步快照栈）/工具坞 5 抽屉。
- **手感硬指标**：拖拽必须实时跟手（手势同步数学换算，不接受异步跳位——项目既有约束）。
- Chrome 预览人工验收拖拽与抽屉。

### T5 保存 + 总手账本翻页书
- 保存/更新/删除 + 草稿 150ms debounce 持久化 + `MasterFlipbookView` 复刻（源为假翻页：淡入+位移+进度条，AnimatedSwitcher 实现；含空态、继续草稿、示例引导）。

### T6 成就护照 + 真实数据聚合
- `journal_stats_aggregator`：FocusSession/Trek/streak/savedPages → `AchievementStats`（会话数、有效分钟、零分心、连击、晨/夜专注、完赛路线、里程、路线重走、手账数/照片数…24 字段逐一映射源定义；`effectiveSeconds`÷60 出分钟）。
- `journal_achievement_defs`（24 条 + evaluate 纯函数）+ 护照 UI + HoloStickerCard（Transform perspective 视差 + 光泽扫过 + 星光闪烁 + 呼吸动效，prefers-reduced-motion 对应 MediaQuery disableAnimations）+ 奖励回路（解锁贴纸/纸张进创作台抽屉）。
- Tab 徽标（可领数量红点，BottomNav 新增能力）。

### T7 导出 + Tab 替换 + 下线
- `RepaintBoundary` 导出 PNG ×2.5（保存/分享方式按依赖现状定）。
- `router.dart:53` 替换 + `app_tab.dart` 改名改图标 + §7 下线清单逐项执行（顺序：先接新 Tab → 摘 catalog 成就链 → 摘 settlement 联动 → 删三组 feature 与测试 → 删 core BookOverlay → 清 l10n → `gen-l10n`）。
- **l10n 量级**：wandernote 硬编码中文文案数百条（工具坞 865 行 + 护照 916 行），策略=zh 模板全量 key 先行，en/ja/zh-Hant 首轮直译、未译项走 untranslated.json 流程，不阻塞验收。

### T8 全链路验证
- `flutter analyze` 0 issue；新增/受影响测试全绿；golden 更新。
- **验收口径（v1.1 修正）**：仓库存在既有基线红灯（focus_flow 3 个、catalog_validation/explore 旧断言等），**不要求全量测试全绿**，要求=新增/受影响全绿 + 基线红灯清单不扩大；catalog_validation 断言随成就摘除同步更新。
- 结算页摘除纪念品/奇遇后的结算全链路回归（落库事务收窄是高危点 R3）。
- 子智能体复查（自查后启动 sub agent 复查、修复、统一 analyze+测试）。
- Chrome 预览逐屏对拍（黑白灰版口径 + 手感）。

### T9 收尾
- 本文档回写实际差异；O1–O4 处置结论；`features/journal/README.md`（含边界说明，格式照 cozyroom README）。

---

## 9. 风险与开放问题

**风险**
- R1 排版引擎对拍工作量大（1748 行纯逻辑），是最大单点——T2 预留最重，允许模板逐个交付验收。
- R2 12 种元素的视觉复刻——**v1.1 下调**：纸纹理/胶带/齿孔/撕纸边全部是程序化 CSS（参数可直译），贴纸涂鸦是 SVG Path（可直译），真正需手工设计的是黑白灰配色重映射的观感；验收时人工确认。
- R3 结算页摘除纪念品+奇遇发放涉及落库事务收窄（io_focus_store.dart:285 一次落库链），需回归专注结算全链路。
- R4 字体下载受网络限制（GitHub 不可达），走代理或手动下载，T3 前备齐。
- R5 CozyRoom/cabin/collection golden、性能测试与 dev/ 预览页删除后，需确认 integration_test 无引用残留；**v1.2 追加**：DROP 8 张死表后 `unlocked_routes`（保留）与其他活表的迁移测试须全通过，防止误删活表。
- R6 l10n 文案量大（数百 key × 5 语言），首轮允许 en/ja/zh-Hant 走未译流程，伪语言 zh-XA 由生成器自动处理。
- R7 成就聚合器口径：wandernote 字段（activeDaysIn7/hasDawnSession 等）需确认与 FocusTrail 现有数据可精确推导，无法推导的（如 maxDailyMinutes）按 endedAt 聚合自算，T6 首项任务即逐字段核对。

**开放问题（执行中定，不阻塞启动）**
- O1 结算页与专注页的「奇遇/纪念品反馈位」替代形态：结算页「可入册」引导（提示卡 or toast）；专注页里程碑途中反馈改型（原奇遇卡删除后，改为成就进度提示 or 静默）。
- O2 手账照片素材仅路线封面是否够、是否后续接里程碑时刻卡图库。
- O3 ~~贴纸抠图移植~~ **已定案（v1.1）**：开发期预烘焙 24 张 PNG，运行时零移植；若后续做「用户自选照片生成贴纸」新需求再评估 dart:ui 方案。
- O4 成就护照与 Web 引流版（P2 结算页/P4 图鉴候选）口径是否拉齐——本轮只做 App，Web 端 achievements 已下线需同步知会 web 工程（`providers_web` 侧）。
---

## 10. 执行偏差与平台限制（2026-12-13 收尾回写）

> 本节记录「计划写的」与「实际做的」之间的差异，供 reviewer 判断影响面。验收口径以 `.trae/specs/journal-flutter-replica/` 的 spec/tasks 为准。

### 10.1 结构偏差

| 计划 | 实际 | 原因 |
| --- | --- | --- |
| 10 种模板 | 9 个真实模板 + 1 个展示别名 | `postcardCutout` 在 `journal_layout_engine.dart:66` 被归一化为 `vintagePostcard`；UI 上仍以 10 个入口呈现 |
| 24 张贴纸按 6 张 sprite sheet 运行时抠图 | 24 张预烘焙透明 PNG + 轮廓 Path 内联 | 按 v1.1 定案的「开发期预处理」，运行时零图像算法 |
| 成就 ID 语义照原站 | `ach-ten-encounters` = 10 条笔迹、`ach-five-souvenirs` = 3 次导出 | 原「奇遇/纪念品」体系已下线，保留稳定 ID 以免破坏领取记录与贴纸映射 |
| 独立 `JournalRepository` 直连 drift | `JournalStore` 接口 + drift / Web 内存双实现 | 复用项目既有 providers_io/providers_web 模式，测试可注入 `MemoryJournalStore` |
| schema v10→v11 只建新表 | v11 额外幂等补齐开发期中间版本的列/表 | v11 未发布，本机已有中间态库，必须可升级 |

### 10.2 平台与能力限制

- **导出**：单页/整本 PNG 合成走 `RepaintBoundary.toImage` + 离屏逐页宿主，测试用真实解码验证（单页 484×838、空页 484×174）。**相册保存/Web 下载未在真实平台跑通**（见 tasks.md Task 9 TR-9.2）。Web 降级为 `share_plus` 触发浏览器下载，失败抛 `JournalExportShareCancelled` 且不计数。
- **手感**：拖动/命中/手势冲突均有 widget 测试，但没有 Chrome/真机录屏（Task 5 TR-5.3）。
- **字体**：`assets/fonts/NotoSans{SC,TC,JP}-Subset.ttf` 是子集产物，未覆盖全部繁体/日文用字（例如「獨」「徑」）。真机由系统字体兜底；截图环境额外加载 `C:/Windows/Fonts/msyh.ttc` 补位，避免出现「假性缺字」。要与真机完全一致需在具备 `build/i18n/fonts-src/` 源字体（约 91 MB，未入库）的机器上重跑 `tool/fonts/subset_fonts.py`。
- **首次进入**：首版只用路线封面/叙事图片（`Non-Goals` 已确认），拍照、相册、裁剪均未接。

### 10.3 本轮（收尾）实际改动

1. 旧体系清理：`lib/domain` 11 个 cozy 文件、`SouvenirSymbol`/`EncounterKind`/`WildlifeMotif` 三个死枚举、`content_schema.dart` 的 3 个 souvenir 字段、4 份 routes JSON 的 36×4 个 souvenir 对象。
2. ARB：5 份文件同步删除 390 个旧体系 key + 4 个「结束后可查看」死 key，补 `zh_XA.journalLockedRewardCondition`；重跑 `gen-l10n`；`tool/i18n_baseline.txt` 收缩 4 条清零行。
3. 视觉修复：旅记 8 处主按钮显式 `labelColor: tokens.ctaInk`（原先文字与底色同为深色，不可见）；`app_button.dart` 按构建时的 `AppFonts.sansCjkFallback` 覆盖 fallback，修复日文/繁体按钮缺字。
4. 证据：新增 `test/features/journal/journal_evidence_capture_test.dart`（21 张，`--dart-define=JOURNAL_EVIDENCE=true` 才执行）；给 `journal_visual_preview_test.dart` 补图片预解码，模板截图不再出现空白照片。
5. 文档：`tasks.md` 回填 Task 3–12 状态与证据；新增 `docs/journal-ac-verification.md`。

### 10.4 未改动但需要知会的并行问题

- `i18n_overflow_test` 的 Home 溢出、`focus_flow_test` 的切后台提示、`locale_golden_test` 的探索页基线、`test/features/schedule` 的 7 项（`schedule_undo` 5s 定时器泄漏），均来自并行首页/专注/探索/日程改动，本轮不修、不回滚。已用「临时回退本次 app_button.dart 改动 → 复跑仍失败」确认与旅记改动无关。
- 引导页文案仍提到「基地/纪念品」，属 onboarding 改版范围（AC-8 的遍历范围不含引导页）。
