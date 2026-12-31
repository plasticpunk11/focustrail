# 手帐成就页 · 贴纸手帐改造执行计划

> 版本 v1.3 · 2026-12-31 · 状态：**T0–T6 已实施**（实施偏差见 §11）；**v2 已按源项目最新版整体替换为单页贴纸墙**（见 §12）；**v3 改为 2-1 贴纸拼贴墙 + 全屏轮播详情**（见 §13）
>
> 目标一句话：把 `focustrail_flutter/` 的「旅记 → 成就」从纵向列表式图鉴，改造成 `D:\360Downloads\拾光手账-·-wandernote` 里的 **7 页可翻页贴纸手帐**（1 页牛皮纸扉页目录 + 6 页内页、每页 4 枚大尺寸模切贴纸），保留 FocusTrail 现有数据层、领取校验、四语言与奖励体系。

---

## 0. 文档定位与真源

- **是**：从目标原型到 Flutter 的施工图，写清改哪些文件、每步完成标准、怎么验证、有哪些坑。
- **不是**：产品设计文档；成就体系口径仍以 `docs/achievement-design.md` 为准。
- **不改代码**：评审通过后按 T 阶段逐块实施。
- **参考真源**：

| 用途 | 位置 |
|---|---|
| 目标页面实现 | `D:\360Downloads\拾光手账-·-wandernote\src\components\AchievementPassportView.tsx`（916 行） |
| 目标贴纸卡 | `...\src\components\HoloStickerCard.tsx`（331 行） |
| 目标成就数据与页映射 | `...\src\data\achievements.ts`（564 行，24 枚、`STICKER_PAGES`） |
| 目标视觉样式 | `...\src\index.css`（纸张纹理、和纸胶带、撕纸边、模切描边、动效） |
| 目标外层壳 | `...\src\components\TravelogueHub.tsx`（`拾光旅记` + 手账本/成就分段 + 创作按钮） |
| 当前实现 | `focustrail_flutter/lib/features/journal/ui/passport/achievement_passport_view.dart`（284 行）、`holo_sticker_card.dart`（226 行） |
| 当前数据与校验 | `lib/domain/services/journal_achievement_defs.dart`（24 枚）、`lib/features/journal/controller/journal_achievements_controller.dart` |
| 当前文案映射 | `lib/features/journal/ui/passport/journal_achievement_l10n.dart` |
| 外层入口 | `lib/features/journal/ui/journal_page.dart`（`_SectionSwitch`、`AchievementPassportView` 挂载点） |
| 导出能力 | `lib/features/journal/ui/export/journal_export_service.dart`、`journal_export_coordinator.dart` |
| 工程规范 | `AGENTS.md`、`docs/flutter-migration-plan.md`、`docs/page-transition-motion-design.md` |

冲突优先级：**数据/判定/领取口径**以 FocusTrail 现网为准；**视觉与页面结构**以目标原型为准；**工程写法与本地化**以 FocusTrail 仓库规则为准。

---

## 1. 已确认决策（2026-12-16）

| 项 | 决策 |
|---|---|
| 改动范围 | **只改 `focustrail_flutter/`**；`web/`（Next.js）按 AGENTS 规则在 Flutter v1 冻结前不新增功能 |
| 纸张明暗 | 成就页**始终使用浅色纸张**（实体手帐观感，不随全局深色主题变暗）；深色模式下仅外层 `JournalPage` 顶栏/底栏沿用全局深色 token |
| 导出能力 | **一期就要做**：①「存此页」导出当前手帐页 PNG；②详情内「导出单图 PNG」导出单枚透明底贴纸 |
| 成就文本 | 保留 FocusTrail 现有成就名称/描述/判定口径；章节名、页脚批注、按钮等新增文案由中文翻译进四语言 ARB，不照搬目标 demo 的成就文案 |
| 数据 | 全部走现有统计聚合、drift 领取表与 `journalAchievementActionsProvider.claim()` 二次校验；不引入目标项目的 localStorage/演示基线 |

---

## 2. 现状与目标差异

### 2.1 页面结构

| 维度 | 现状 FocusTrail | 目标 拾光手账 |
|---|---|---|
| 主体 | `ListView` 纵向滚动：黑色头衔卡 + 4 个域标题 + 24 张横排卡片 | 7 页可翻页手帐（1 扉页 + 6 内页），4 枚/页，2×2 网格 |
| 头衔展示 | 黑色圆角卡（`FT-TRAIL-01` / 初踏山路旅人 / 0 / 24） | 扉页牛皮纸点阵底 + 和纸胶带 + 居中标题「专注山径贴纸集」+ 头衔/点亮数 |
| 封面 | 无 | 黄色便签统计（专注时长/徒步 km/手记篇数/完成百分比进度条）、可解锁撕纸提醒、24 枚贴纸 6 页目录（每行 4 枚 40px 小贴纸，点击翻页）、手写页脚 |
| 内页 | 无 | 6 页，每页章节码 + 章节名 + 独立纸张纹理 + 2×2 贴纸网格（只显示名字）+ 手写页脚批注 + 涂鸦图标 |
| 翻页 | 无 | 左右滑动、左右箭头、底部 7 个圆点（可解锁页红点）、封面目录跳转；初始落在首个可领取页 |
| 底部操作条 | 无（按钮内联在卡片） | 三按钮：扉页目录 / 待解锁(N) 或 去创作台 / 存此页 |
| 顶部分段「成就」 | 无角标（底栏有可领取数） | 「成就」标签带可领取数量红点角标 |

### 2.2 贴纸与详情

| 维度 | 现状 | 目标 |
|---|---|---|
| 贴纸尺寸 | 58px 小图 | 内页 162px、详情 176px、目录 40px |
| 姿态 | 无固定倾角，hover 轻微 3D | 固定错落倾角（-3° / 2.4° / 2.2° / -2.6°），指针 3D 倾斜 ±15°、放大 1.06、动态投影、虹彩高光，可领取呼吸 + 星芒，刚领取弹跳 |
| 详情 | 无 | 模态详情卡：大贴纸、`NO.xx · 域名 · 节奏`、名称、条件、当前/目标、已收录日期、锁定进度条、奖励样品预览、操作按钮、导出单图 |
| 领取入口 | 卡片内联「领取」 | 详情卡「揭开贴纸并收录」，领取后弹跳反馈 + Toast |
| 奖励展示 | 已领取后才出现「去使用」 | 详情内展示奖励样品卡（纸/贴纸缩略，未解锁置灰）；已领取可「去创作台使用」 |
| 条件/进度 | 每张卡常驻显示 | 内页只显示名称，细节收进详情卡 |

### 2.3 视觉系统

| 现状 | 目标 |
|---|---|
| 中性黑白灰 token（`bgCanvas #F6F6F4`、`inkPrimary #111112`） | 成就页独立暖色色板：底色 `#F7F5F0`、纸面 `#FCFBF7`、墨绿 `#1F2924`、朱红 `#C83E37`、便签黄 `#F8E27A`、各页强调色（`#395A4F` `#2B4C65` `#C79238` `#C83E37` `#9E5B24`） |
| 白底圆角卡 + 细描边 | 纸张纹理、4 种和纸胶带、撕纸边、模切白边投影、手写体（Ma Shan Zheng）+ 文学宋体（Noto Serif SC） |
| 锁定卡整体 `Opacity 0.62` | 锁定贴纸去饱和，白边保留；文字按状态单独配色 |

### 2.4 可直接复用（不重做）

- 24 枚成就定义与顺序（`journal_achievement_defs.dart`）与目标页映射一致：按索引每 4 枚一页正好分成目标 6 页。
- 24 张预烘焙透明 PNG（`assets/journal/stickers/ach-*.png`，RGBA、尺寸各异且带 10px 透明边）。目标用雪碧图 + 运行时抠图，**Flutter 不需要移植抠图**，直接复用 PNG，仅补模切投影与高光。
- 字体已打包：`MaShanZheng.ttf`、`NotoSerifSC.ttf`、`ZCOOLXiaoWei.ttf`、`PlayfairDisplay-Variable.ttf`。
- 统计聚合、领取落库与二次校验、四语言 ARB 流程、截图导出（`captureJournalCanvas` + `JournalExportService`）。

### 2.5 不能照搬的部分

- 目标中文硬编码在 JSX；FocusTrail 所有用户可见文案必须进 ARB（`dart run tool/i18n.dart` 会扫描 `lib/` 中裸中文字面量并失败）。
- 目标用 CSS 实现纸张/胶带/撕边；Flutter 用 `CustomPainter` / `ClipPath` 实现，不加新依赖。
- 现有 `JournalPaperPainter` / `JournalCanvasPalette` 已按 D4 做过黑白灰重映射，`JournalDoodleGraphic` 内部也会灰化颜色；**成就页不复用这些灰化画法，另建暖色实现**（避免影响旅记画布 golden）。
- 目标用 `transform: scale` 整体缩放 420×700 画布，小屏上 10px 小字会缩到 4–5px；Flutter 改为响应式排版（见 §6 风险）。

---

## 3. 目标信息架构

### 3.1 页映射（索引从 0 起，按 `kJournalAchievementDefinitions` 顺序）

| 页 | 标题 | 章节码 | 含成就索引 | 纸张 | 强调色 | 涂鸦 | 页脚批注（zh） |
|---|---|---|---|---|---|---|---|
| 1 | 扉页目录 | — | 目录（全部 24） | 牛皮纸点阵 | 朱红 | 罗盘 | 记录走过的路，而非考核自己 |
| 2 | 启程与心境 | DOMAIN A · 01 | 0–3（专注前 4 枚） | 米白点阵 | `#395A4F` | 罗盘 | 专注本身就是旅行，慢慢走也很好。 |
| 3 | 深林与步履 | DOMAIN A & B | 4–7 | 薄荷点阵 | `#2B4C65` | 星芒 | 穿过林间光影，每一步都算数。 |
| 4 | 晨昏与节律 | DOMAIN B · 02 | 8–11 | 亚麻格 | `#C79238` | 星 | 保持松弛而持久的节律，不赶时间。 |
| 5 | 山脊与里程 | DOMAIN C · 03 | 12–15 | 鼠尾草 | `#C83E37` | 图钉 | 翻过山脊，每一条小径都有回响。 |
| 6 | 远方与奇遇 | DOMAIN C & D | 16–19 | 报纸 | `#2B4C65` | 罗盘 | 偶遇山间信件，记下不期而遇的惊喜。 |
| 7 | 行囊与拾光 | DOMAIN D · 04 | 20–23 | 米白点阵 | `#9E5B24` | 星 | 把走过的山径与光影，温柔收进册页。 |

目录短标题：专注深度 / 深林初行 / 节律晨昏 / 路线探索 / 远方奇遇 / 收藏手记。

### 3.2 数据流（不变）

```
sessions/treks/routes/pages/creativeStats
  → journalAchievementStatsProvider
  → journalAchievementEvaluationsProvider（24 条 current/target/unlocked/claimedAt）
  → 页面层派生：claimedCount、claimableCount、rank、progressPercent
  → 领取：journalAchievementActionsProvider.claim(id)（写库前二次校验）
```

封面便签数值口径：
- 专注时长：`stats.effectiveMinutesTotal / 60`，保留 1 位小数 + `h`；
- 徒步里程：`stats.walkedKm`，整数不带小数、否则 1 位小数 + `km`；
- 手记：`stats.savedPageCount`；
- 完成百分比：`(claimedCount / 24 * 100).round()`。

---

## 4. 视觉规范（Flutter 落地参数）

### 4.1 色板（成就页专属，不改全局 `DesignTokens`）

| 名称 | 值 | 用途 |
|---|---|---|
| `canvas` | `#F7F5F0` | 成就页底色 |
| `ink` | `#1F2924` | 主文字/深色强调 |
| `inkSecondary` | `#55544D` | 条件说明 |
| `inkMuted` | `#7A7469` | 次级提示/页码 |
| `accent` | `#C83E37` | 可领取/主按钮/进度条 |
| `hairline` | `#D7D1C3` | 分隔线/卡片描边 |
| `paperSurface` | `#FCFBF7` | 目录卡/详情卡/提醒条 |
| `stickyYellow` | `#F8E27A` | 扉页便签 |
| `tornNoteShadow` | `#1F2924` 18% | 卡片投影 |

纸张纹理参数：
- 牛皮纸点阵：底 `#EFE5D4`，点 `rgba(125,96,65,0.25)`，半径 1.15、间距 16。
- 米白点阵：底 `#FAF6EE`，点 `rgba(166,146,118,0.28)`，同上。
- 薄荷点阵：底 `#F1F6F2`，点 `rgba(116,138,128,0.28)`，同上。
- 亚麻格：底 `#FCFBF8`，线 `rgba(160,155,144,0.14)`，间距 18。
- 鼠尾草：底 `#E6ECE7`，线 `rgba(84,108,95,0.09)`，间距 24。
- 报纸：底 `#F6F3EC`，点 `rgba(120,110,96,0.08)` 半径 0.8 间距 10，叠加竖向白 35% → `rgba(232,224,210,0.25)` 渐变。

### 4.2 装饰

- 和纸胶带 4 种：黄底白点、蓝斜条纹、鼠尾草竖纹、红格纹。
- 撕纸边：按目标 CSS `clip-path` 多边形归一化点集实现 `CustomClipper`。
- 涂鸦：成就页自带暖色 painter，支持 compass / star / spark / pin。
- 字体：手写批注 `MaShanZheng`，章节/标题 `NotoSerifSC`，数字与系统正文 `PlusJakartaSans`。

### 4.3 动效

- 翻页：`PageController`（左右滑动 + 箭头 + 圆点 + 目录跳转），程序翻页 180–220ms、强 ease-out；降低动效时 `Duration.zero`。
- 贴纸：可领取呼吸 2.2s（缩放 ±1.8%）、星芒闪烁；指针视差 ±15°（详情 ±19°）；刚领取 800ms 放大 1.09；降低动效时全部静止。
- 详情卡：遮罩淡入 160ms，卡片 200ms 缩放 0.94→1 + 上移 12→0。
- Toast 沿用 `showJournalFeedback`（底部胶囊），不另起浮层体系。

---

## 5. 文件改造清单

### 5.1 新增（均在 `focustrail_flutter/lib/features/journal/ui/passport/`）

| 文件 | 内容 | 预估 |
|---|---|---|
| `passport_palette.dart` | 成就页暖色色板、纸张参数表 `PassportPaperSpec`、每页主题常量 | ~130 行 |
| `passport_paper.dart` | `PassportPaper`（CustomPaint 纸底）、`PassportTape`、`TornNoteClipper`、`PassportDoodle`、`DashedDivider` | ~230 行 |
| `journal_passport_pages.dart` | `PassportChapter` 枚举、`kPassportItemsPerPage=4`、切页纯函数（页内成就、首个可领取页、页索引） | ~110 行 |
| `journal_passport_l10n.dart` | 章节、节奏、单位、奖励、域名文案到 ARB getter 的映射（仿 `journal_achievement_l10n.dart`） | ~180 行 |
| `passport_cover_page.dart` | 扉页：标题、便签统计、可解锁提醒、目录、页脚 | ~300 行 |
| `passport_sticker_page.dart` | 内页：章节头、2×2 贴纸网格、名称与“点击解锁贴纸”、页脚 | ~190 行 |
| `passport_page_dots.dart` | 7 个圆点导航（当前/可解锁/普通三态） | ~70 行 |
| `passport_action_bar.dart` | 底部三按钮操作条（含导出中状态） | ~130 行 |
| `passport_sticker_detail.dart` | 贴纸详情对话框（大贴纸、元信息、进度、奖励样品、操作、单图导出） | ~340 行 |

### 5.2 修改

| 文件 | 改动 |
|---|---|
| `passport/achievement_passport_view.dart` | 重写为 `ConsumerStatefulWidget` 宿主：`PageController`、当前页、选中成就、刚领取 ID、每页 `GlobalKey` + `RepaintBoundary`；组装翻页区/圆点/操作条/详情；保留 `onUseReward`，新增 `onGoToStudio` |
| `passport/holo_sticker_card.dart` | 向后兼容升级：新增 `tiltDeg`、`maxTilt`、`interactive`、`justClaimed`、`showSparkles`、`onTap`；模切 `ImageFilter.dropShadow`、指针 3D 倾斜与缩放、虹彩/高光叠层、星芒闪烁；保留锁定去饱和与 `disableAnimations` 分支 |
| `journal_page.dart` | 挂载处传入 `onGoToStudio: () => _createOrContinue(draft)`；`_SectionSwitch` 的「成就」段增加可领取数量红点角标（`journal-claimable-badge` 仅在底栏保留，分段用新 key `journal-section-claimable-badge`） |
| `ui/export/journal_export_service.dart` | 新增 `exportAssetPng(String assetPath, {required String name})`：`rootBundle` 读 PNG → 网关保存；**不计入导出成就计数**（与目标一致） |
| `ui/export/journal_export_coordinator.dart` | 可选：新增单枚贴纸导出辅助，统一成功/失败 Toast（若不新增则在详情卡内调用 service 并处理反馈） |
| `lib/l10n/arb/app_zh.arb`、`app_en.arb`、`app_ja.arb`、`app_zh_Hant.arb` | 新增约 95 个 `journalPassport*` key（见 §7） |
| `app_zh_XA.arb`、`lib/l10n/generated/**` | 仅由命令生成，禁止手改 |

### 5.3 不修改

- 领域层 `domain/services/journal_achievement_defs.dart`、`journal_stats_aggregator.dart`
- 控制器 `controller/journal_achievements_controller.dart`
- 数据库表与存储实现
- 旅记画布 `ui/canvas/**`（含灰化纸底与涂鸦，避免影响既有 golden）
- 仓库根 `web/`（Next.js）
- 创作台与工具抽屉逻辑

---

## 6. 分阶段执行步骤

### T0 · 基线与文案准备（0.5 天）

1. 记录当前基线：`git status --short`、现有成就页证据截图位置（`test/features/journal/journal-evidence/passport-*.png`、`journal-screen-preview/passport.png`）。
2. 四份真实 ARB 追加 `journalPassport*` key；`app_zh.arb` 为占位符写 `@key.placeholders` 元数据；其余三语言不含 `@` 元数据即可。
3. 执行：
   ```bash
   dart run tool/i18n.dart pseudo
   flutter gen-l10n
   ```
4. 完成标准：`flutter analyze` 无新增错误；`lib/l10n/arb/untranslated.json` 无新增缺失；四语言都能生成 getter。

### T1 · 页面配置与纯函数（0.5 天）

1. `journal_passport_pages.dart`：定义 6 个 `PassportChapter`（含纸张、强调色、涂鸦、文案 key 映射），提供：
   - `passportItemsForPage(int pageIndex)`（0 = 扉页，1..6 = 内页，返回 4 条定义）；
   - `passportPageOfAchievement(int definitionIndex)`；
   - `firstClaimablePassportPage(List<JournalAchievementEvaluation>)`（无则返回 null）；
   - `passportPageHasClaimable(...)`。
2. `journal_passport_l10n.dart`：节奏（5）、单位（14）、奖励（8 组名称/描述）、章节（6 组）映射。
3. 单元测试（新增 `test/features/journal/journal_passport_pages_test.dart`）：
   - 24 枚按 4/页 得到 6 页且不重不漏；
   - 索引 0/3/4/23 对应页正确；
   - 首个可领取页：无、仅首页、跨页时取最小页；
   - 每页 `hasClaimable`。
4. 完成标准：新增单测通过；分层检查通过（feature 内引用仅 domain/l10n）。

### T2 · 纸感视觉基础组件（1 天）

1. `passport_palette.dart` + `passport_paper.dart`：
   - `PassportPaper(style, child)`：`CustomPaint` 画点阵/网格/渐变，参考 `JournalPaperPainter` 的循环结构但使用 §4.1 暖色参数；
   - `PassportTape(style, width, height, angle)`：黄点、蓝斜、鼠尾草竖、红格；
   - `TornNoteClipper`、`DashedDivider`、`PassportDoodle`（compass/star/spark/pin，暖色不灰化）。
2. 升级 `holo_sticker_card.dart`：
   - 保留 `assetPath/claimed/claimable/size/semanticLabel` 原签名默认值；
   - 锁定态：`Color(0xFF8A8A84)` + `BlendMode.saturation`；
   - 模切投影：`ImageFilter.dropShadow`（或同效 painter），跟随指针偏移；
   - 交互：`MouseRegion` + `Listener`，指针 3D 倾斜（`maxTilt` 度）、放大 1.06、高光/虹彩叠层；
   - 可领取：呼吸 + 星芒；刚领取：放大 1.09；`disableAnimations` 时全部静止；
   - `onTap` 包裹语义按钮；`interactive=false` 时不响应指针与点击。
3. 完成标准：临时组件预览页可渲染 6 种纸 + 4 种胶带 + 贴纸三态；`flutter test test/features/journal/journal_evidence_capture_test.dart`（仅手动开启时）不报错。

### T3 · 页面主体（1.5 天）

1. `passport_cover_page.dart`：
   - 顶部两角和纸胶带；
   - `FOCUSTRAIL · {passportCode}`、标题、`{rank} · 已点亮 n / 24 枚`；
   - 黄色便签（-0.8° 旋转）：标题、统计行、百分比、进度条；
   - 可解锁撕纸提醒（仅 `claimableCount > 0`）：点击跳首个可领取页；
   - 目录卡：标题 + 提示 + 6 行（`P.0n`、`· 可解锁`、短标题、4 枚 40px 小贴纸）；整行点击翻页；
   - 页脚：罗盘 + 格言 + `01 / 07 · 扉页`；
   - 高度不足或字号放大时内部可纵向滚动。
2. `passport_sticker_page.dart`：
   - 章节头（章节码着色、章节名、页码）；
   - 2×2 网格：`LayoutBuilder` 按可用宽高计算贴纸边长（约 `min((w-gap)/2, (h-rowGap)/2)`，范围 96–162），每个贴纸固定倾角；
   - 贴纸 + 名称按钮（状态配色）；可领取时下方显示“点击解锁贴纸”；
   - 页脚：涂鸦 + 批注 + `{claimed}/{24}`。
3. `passport_page_dots.dart`、`passport_action_bar.dart`。
4. 重写 `achievement_passport_view.dart`：
   - 根 `ColoredBox(color: PassportPalette.canvas)`，不继承深色页面背景；
   - `PageView.builder` 7 页 + 覆盖左右箭头（≥48 热区）+ 初始页 = 首个可领取页；
   - 每页 `RepaintBoundary(key: _pageKeys[i])`；
   - 操作条：扉页目录 / 待解锁(N) 或 去创作台 / 存此页；
   - “存此页”调用 `exportJournalCurrentPage`（2.5× 捕获、记录 export 计数、成功/失败 Toast）。
5. 完成标准：390×844 下 7 页可翻页；状态随 provider 实时更新；320×700、文本缩放 1.3 无溢出异常。

### T4 · 详情卡与奖励（1 天）

1. `passport_sticker_detail.dart`：
   - `showGeneralDialog`（遮罩 `#181B18` 45%，点击遮罩/关闭按钮/返回键关闭）；
   - 内部用 `Consumer` 监听评估，领取后原地切换为已收录态；
   - 内容：黄色点胶带、关闭按钮、176px 可倾斜贴纸、提示语、`NO.xx · 域名 · 节奏`、名称、条件说明、`当前进度：x / y 单位`、已收录日期、锁定进度条、奖励样品卡（纸：色块 + 画纸；贴纸：图标 + 贴纸）、操作行；
   - 按钮逻辑：
     - 可领取：`揭开贴纸并收录` → `claim()` 成功 → `recentClaimId` 弹跳 + Toast「已揭开并收录『名称』」；
     - 已收录且有奖励：`去创作台使用` → 关闭并 `onUseReward(target)`（沿用 `_rewardTarget` 映射，可移到 `journal_passport_l10n.dart` 或保留）；
     - 锁定：`去记录手账` → 关闭并 `onGoToStudio`；
     - 有贴纸资源时：`导出单图 PNG` → `exportAssetPng` → Toast「已导出透明底贴纸『名称.png』」，失败用 `journalExportFailed`。
2. 详情奖励文案映射：`rewardId` → `rewardLabel/rewardDesc` ARB。
3. 完成标准：领取后 provider 更新、按钮切换；奖励回调参数正确；导出 fake gateway 收到 1 次 PNG bytes。

### T5 · 外层细节与对齐（0.5 天）

1. `journal_page.dart`：
   - 传入 `onGoToStudio`；
   - `_SectionSwitch` 加可领取角标（红色圆点数字），不改变 180ms 分段切换动效与现有 `journal_section_switch_test` 断言。
2. 深色模式验证：成就页内部仍为浅色纸张，无白字白底/黑字黑底混用；外层顶栏沿用深色。
3. 完成标准：深色/浅色、reduce-motion 下均可渲染且无异常。

### T6 · 测试、截图基线、文档与门禁（1 天）

1. 测试更新/新增：
   - `test/features/journal/journal_passport_pages_test.dart`（T1 新增）；
   - `test/features/journal/journal_achievements_flow_test.dart`：改为详情卡领取流程；覆盖三态、翻页、目录跳转、待解锁按钮、奖励回调、锁定按钮、领取后角标消失；
   - `test/features/journal/journal_accessibility_layout_test.dart`：深色护照用例改为检查仍渲染浅色纸与 Holo 卡片；新增 320×700 + 四语言 + 1.3 字号的成就页无溢出、语义按钮存在用例；
   - `test/features/journal/journal_export_test.dart`：新增 `exportAssetPng` 保存且不增加 `exportCount` 用例；
   - `test/features/journal/journal_evidence_capture_test.dart`、`journal_screen_preview_test.dart`：更新成就页截图步骤（去掉旧的列表滚动，改拍扉页/内页/详情/四语言），重新生成 `journal-evidence/passport-*.png` 与 `journal-screen-preview/passport.png` 并人工核对；
   - 新增成就页黄金测试（`test/features/journal/passport_golden_test.dart`，`@Tags(['golden'])`，Windows 基准），覆盖扉页、内页、详情三态；只在确认视觉预期后更新基准。
2. 文档：
   - 更新 `docs/achievement-design.md`：补充「展示：贴纸手帐（7 页）」与入口说明；
   - 如基线/行数门禁变化，更新 `docs/dev-iteration-speed-plan.md`；
   - 更新本计划状态为已实施。
3. 门禁（在 `focustrail_flutter/` 下，串行执行）：
   ```bash
   node tool/run_gates.mjs --smoke        # 快速冒烟
   node tool/run_gates.mjs --skip-builds  # 提交前全量（含 golden）
   ```
   其中包含：`dart format --set-exit-if-changed`、`flutter analyze --no-pub`、`dart run tool/check_layers.dart`、`dart run tool/fn_scan.dart --max-lines=200`、`flutter test --no-pub --exclude-tags golden`、golden 测试。
   CI 还会校验 ARB 生成物与伪语言同步，务必提交生成后的 `lib/l10n/generated/**` 与 `app_zh_XA.arb`。
4. 完成标准：上述门禁全绿；截图证据人工确认与目标观感一致。

---

## 7. i18n 新增文案清单（`journalPassport*`，约 95 key）

| 分组 | Key 模式 | 说明 |
|---|---|---|
| 封面 | `CoverTitle`、`CoverSubtitle(rank,claimed,total)`、`StatsTitle`、`StatsLine(hours,km,journals)`、`ClaimableReminder(count)`、`GoReveal`、`DirectoryTitle(total)`、`DirectoryHint`、`DirectoryUnlockTag`、`FooterMotto`、`CoverLabel`、`CoverPageCounter(total,label)` | 占位符在 `app_zh.arb` 写 `@key.placeholders` |
| 章节 ×6 | `Chapter{1..6}Code`、`Chapter{1..6}Short`、`Chapter{1..6}Title`、`Chapter{1..6}Note` | 24 key，中文以目标原型为准 |
| 内页 | `TapToUnlock`、`PageCounter(page,total)` | — |
| 操作条 | `ActionCover`、`ActionPending(count)`、`ActionStudio`、`ActionSavePage`、`ActionSaving` | — |
| 详情 | `DetailLockedHint`、`DetailHint`、`DetailProgress(current,target,unit)`、`ClaimedOn(date)`、`RewardTitle(label)`、`ClaimReveal`、`GoJournal`、`UseReward`、`ExportSticker`、`StickerExported(title)`、`CloseDetail`、`RewardPaper`、`RewardSticker`、`ClaimSuccess(title)` | 日期用本地 `YYYY-MM-DD` 格式化后传入 |
| 节奏 ×5 | `RhythmFirstDay`、`RhythmFirstWeek`、`RhythmFirstMonth`、`RhythmMidTerm`、`RhythmLongTerm` | 详情元信息行 |
| 单位 ×14 | `UnitSessions`、`UnitMinutes`、`UnitZeroDistractSessions`、`UnitDays`、`UnitDawnSessions`、`UnitNightSessions`、`UnitRoutes`、`UnitKilometers`、`UnitRevisits`、`UnitRouteRuns`、`UnitStrokes`、`UnitExports`、`UnitJournalPages`、`UnitPhotos` | 与 `JournalAchievementUnit` 枚举一一对应 |
| 奖励 ×8×2 | `Reward{Daisy,Cyanotype,BoardingPass,Parchment,StarOrbit,PostPigeon,WaxSeal,Sakura}{Label,Desc}` | 与现有 `rewardId` 对应 |

流程：只改 4 份真实 ARB → `dart run tool/i18n.dart pseudo` → `flutter gen-l10n`；不手改生成物。

---

## 8. 风险与应对

| 风险 | 应对 |
|---|---|
| 小屏/大字号：目标整体缩放会导致小字不可读；封面内容在 320×700 + 1.3 倍字号可能超屏 | 响应式排版（不整体缩放），贴纸按 `LayoutBuilder` 自适应，封面内部可滚动，标题/批注最多 2 行省略；测试覆盖 320×700 × 四语言 × 1.3 字号 |
| 深色模式白底黑字混用 | 成就页根固定 `PassportPalette.canvas`，所有文字显式指定暖色板颜色，不继承 `DefaultTextStyle` 的 `inkPrimary` |
| 动画性能：一页 4 枚贴纸同时呼吸/视差 | 仅可领取贴纸启动呼吸控制器，指针离开/不可见即停止；`disableAnimations` 直接静态 |
| 现有测试耦合旧列表结构 | 计划内更新 `journal_achievements_flow_test`、证据/预览截图步骤；`journal_section_switch_test` 仅保持分段动效断言不变 |
| 目标 PNG 尺寸不一（283×415 到 405×363） | Holo 卡继续 `BoxFit.contain`，按原比例绘制，阴影/高光按绘制区；不要强行裁成正方形 |
| `ImageFilter.dropShadow` 在测试环境/低版本渲染差异 | 若测试环境不支持或像素不稳，退回 `Stack` + 偏移阴影/BoxShadow 方案，并在 T2 验证后定案 |
| 现有 `JournalDoodleGraphic` / `JournalPaperPainter` 会灰化颜色 | 成就页单独实现暖色 painter，不改旧组件，避免旅记画布/黄金基线受影响 |
| ARB 量大、四语言不一致 | 用脚本/表格批量追加并 `json.loads` 校验；`flutter gen-l10n` 后检查 `untranslated.json` 与 `test/l10n` 相关测试 |
| 门禁扫描裸中文 | 新增代码中的用户可见文案全部走 ARB；注释可含中文；导出文件名用 ASCII |
| 导出测试依赖平台通道 | widget 测试覆盖 `journalExportServiceProvider`（fake gateway/capturer），不触碰真实相册 |

---

## 9. 明确不做

- 不改 `web/`（Next.js）。
- 不改成就定义、判定口径、解锁阈值、奖励映射数据。
- 不改旅记画布、创作台、探索、首页。
- 不做贴纸运行时抠图（沿用预烘焙透明 PNG）。
- 不做成就页深色纸张变体。
- 不新增第三方依赖。

---

## 10. 工作量与交付顺序

| 阶段 | 内容 | 预估 |
|---|---|---|
| T0 | 基线 + ARB + 生成 | 0.5 天 |
| T1 | 页配置纯函数 + 单测 | 0.5 天 |
| T2 | 纸感组件 + Holo 贴纸升级 | 1 天 |
| T3 | 封面/内页/圆点/操作条/宿主页 | 1.5 天 |
| T4 | 详情卡 + 奖励 + 导出 | 1 天 |
| T5 | 外层角标 + 深色验证 | 0.5 天 |
| T6 | 测试/截图/文档/门禁 | 1 天 |
| **合计** | | **约 6 个工作日** |

验收总标准：
1. 成就页呈现目标原型的 7 页贴纸手帐结构、纸感视觉与交互（翻页、目录、详情、领取、奖励、存此页、导出单图）。
2. 24 枚成就判定、领取校验、持久化与四语言文案不回归。
3. 320×700 / 390×844、四语言、深色模式、减少动态效果下无溢出、无异常、关键操作热区 ≥48dp。
4. `node tool/run_gates.mjs --skip-builds` 全绿，证据截图人工核对通过。

---

## 11. 变更记录

| 日期 | 版本 | 说明 |
|---|---|---|
| 2026-12-16 | v1 | 初稿；范围、浅色纸张、导出、文案口径已与用户确认 |
| 2026-12-18 | v1.1 | T0–T6 实施完成；记录 3 处落地偏差与验证结果 |

### 11.1 实施偏差（2026-12-18）

| 计划 | 落地 | 原因 |
|---|---|---|
| 翻页箭头覆盖在纸页左右边缘 | 箭头移入页码行两端（48dp 热区） | 纸页占满宽度时浮层箭头会遮住目录缩略图与贴纸名称 |
| 锁定态用 `BlendMode.saturation` 去饱和 | 改用亮度 `ColorFilter.matrix` + `Opacity(0.92)` | saturation 混合会把透明像素 alpha 抬到 1，锁定贴纸背后出现实心灰矩形 |
| ARB 约 95 key | 追加 `journalPassportPreviousPage` / `journalPassportNextPage` | 箭头需要无障碍标签；仍只改 4 份真实 ARB 后重新生成 |

### 11.2 验证记录

- 新增/更新测试：`journal_passport_pages_test`、`journal_achievements_flow_test`、`journal_accessibility_layout_test`、`journal_export_test`、`passport_golden_test`。
- 截图证据：`journal-evidence/passport-{cover,inner,detail,en,ja,zh-hant,dark}.png`、`journal-screen-preview/passport-{cover,inner,detail}.png` 已重新生成并人工核对。
- 黄金基准：`test/features/journal/passport-golden/{cover,inner,detail}.png`（Windows，关闭动效）。

---

## 12. v2 同步：源项目贴纸墙与传感器倾斜（2026-12-18）

> 源项目最新版成就页由「7 页翻页贴纸手帐」改为「单页可滚动贴纸墙 + 详情弹层」。
> 经用户确认，整体替换 Flutter 现有 7 页版，且不做任何导出。

### 12.1 决策

| 项 | 决策 |
|---|---|
| 页面结构 | 单页可滚动：摘要头部（头衔 / 已收数 / `{hours}h · {km}km · {journals}篇` / 进度条）+ 4 状态筛选（全部 / 待揭 / 已收 / 未解）+ 4 领域分组 2 列贴纸墙 + 空态；点击贴纸打开详情弹层 |
| 导出 | **不做任何导出**：不提供「存此页」、单枚贴纸 PNG、全套贴纸图鉴导出 |
| 传感器 | 新增 `sensors_plus`；加速度计重力方向换算为源项目 `DeviceOrientation` beta/gamma 等价倾角，基线 `0.985/0.015` 缓慢回正，±22°→[-1,1]；全页共享订阅 + 引用计数；桌面与 `flutter test` 不订阅 |
| 数据/文案 | 24 枚成就定义、判定、领取二次校验、奖励映射与四语言沿用 FocusTrail 现网；新增页面文案 10 个 key 进 4 份真实 ARB |
| iOS | `Info.plist` 与 4 份 `InfoPlist.strings` 新增 `NSMotionUsageDescription` |

### 12.2 文件

- 新增：`passport_wall.dart`（状态 / 分组纯函数）、`passport_tilt.dart`、`passport_tilt_platform_io.dart`、`passport_tilt_platform_stub.dart`
- 重写：`achievement_passport_view.dart`（贴纸墙）、`holo_sticker_card.dart`（指针优先 + 传感器倾斜、动态投影、虹彩、斜向高光、聚光、星芒）
- 修改：`passport_sticker_detail.dart`（336 宽、172 贴纸、移除导出与提示、关闭按钮置于滚动层之上）、`journal_passport_l10n.dart`（移除 7 页章节映射）
- 删除：`passport_cover_page.dart`、`passport_sticker_page.dart`、`passport_page_dots.dart`、`passport_action_bar.dart`、`journal_passport_pages.dart`、`journal_passport_pages_test.dart`

### 12.3 验证（2026-12-18）

- 新增 `test/features/journal/journal_passport_wall_test.dart`：24 枚映射、缺记录补齐、领域分组与状态筛选、倾斜计算（基线 / 夹取 / 回正）与共享订阅。
- 更新：`journal_achievements_flow_test.dart`、`journal_accessibility_layout_test.dart`、`passport_golden_test.dart`、`journal_evidence_capture_test.dart`、`journal_screen_preview_test.dart`。
- 黄金基准：`test/features/journal/passport-golden/{wall,filter,detail}.png`。
- 证据：`journal-evidence/passport-{wall,filter,detail,dark,en,ja,zh-hant}.png`、`journal-screen-preview/passport{,-filter,-detail}.png`。
- 门禁：`node tool/run_gates.mjs --skip-builds`。
- 未在真机验证传感器倾斜（Windows 测试环境无传感器，真机手感需手动确认）。

---

## 13. v3：贴纸拼贴墙 + 全屏轮播详情（2026-12-31）

> 按用户提供参考图 1 / 图 2 改造：成就墙排列改为错落贴纸拼贴；点击成就进入全屏详情页（非弹层），
> 当前成就放大、左右邻贴纸缩小露边，左右滑动切换，保留 3D 倾斜；不提供穿戴/分享功能，仅展示。

### 13.1 决策

| 项 | 决策 |
|---|---|
| 成就墙 | 移除领域分组标题与卡片文字，改为 2-1 错落贴纸拼贴（每 3 枚一组：左右两枚错落 + 居中一枚叠压），保留摘要头部与 4 状态筛选；锁定/可揭/已收视觉沿用 HoloStickerCard |
| 详情 | 移除 `showPassportStickerDetail` 弹层；新增 `AchievementDetailOverlay`（drill 全屏覆盖层），`PassportStickerDetail` 重写为全屏轮播：`PageView` viewportFraction 0.66、中心放大、邻页缩小 60% 并向内平移露出边缘、叠加 `rotateY` 透视；左右滑动或点击侧边贴纸切换 |
| 3D 倾斜 | `HoloStickerCard` 新增 `tiltWhenLocked`（详情传 true），锁定贴纸也可响应指针/传感器倾斜；中心与侧边贴纸均开启 |
| 详情内容 | 保留头部（返回 / 当前贴纸头像 / 成就计数）、轮播、代码·领域·节奏、标题、说明、当前进度、已收录日期与既有「揭开并收录」；移除奖励样品、去创作台使用、去记录手账按钮（不提供穿戴/分享/奖励使用/导出） |
| 回调 | 移除 `AchievementPassportView` 的 `onUseReward` / `onGoToStudio` 与 `PassportStickerDetail` 的宿主回调；关闭经 `overlayControllerProvider.closeTop()`，领取经 `journalAchievementActionsProvider.claim()` |
| 纯函数 | `passport_wall.dart` 新增 `filterPassportWallItems`（平铺筛选）与 `groupPassportCollage`（3 枚一块）；保留领域分组函数供兼容测试 |

### 13.2 文件

- 修改：`overlay_controller.dart`（`AchievementDetailOverlay`）、`overlay_motion.dart`（drill + frame key）、`overlay_host.dart`（挂载与语义标题）、`holo_sticker_card.dart`（`tiltWhenLocked`）、`passport_wall.dart`、`achievement_passport_view.dart`、`passport_sticker_detail.dart`、`journal_page.dart`（移除奖励/创作台回调）
- 文档：`docs/contracts/overlay.md`、`docs/architecture.md`、`focustrail_flutter/lib/features/journal/README.md`、`docs/achievement-design.md`、本文件
- 测试：`journal_passport_wall_test.dart`、`journal_achievements_flow_test.dart`、`journal_accessibility_layout_test.dart`、`passport_golden_test.dart`

### 13.3 验证（2026-12-31）

- `journal_passport_wall_test.dart`：新增拼贴筛选与 3 枚切块断言。
- `journal_achievements_flow_test.dart`：拼贴排列、筛选、全屏详情、不提供奖励/导出/去手账入口、领取、左右滑动切换、锁定详情纯展示。
- `journal_accessibility_layout_test.dart`：4 语言 320×700 大字号下拼贴墙、全屏轮播与滑动无溢出。
- `passport_golden_test.dart`：重新生成 `passport-golden/{wall,filter,detail}.png`。
- 门禁：本地 `flutter analyze`（改动文件）、上述定向测试与 golden 更新；全量门禁交 CI `flutter-ci.yml`。
