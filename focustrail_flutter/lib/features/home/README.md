# home

对应 Web 源：components/HomeView.tsx（目标环、继续徒步、快照恢复卡、推荐路线）

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## Phase 3 交付说明

- 快照恢复卡（丢弃 / 恢复计时 → `FocusSessionOverlay`，保留进度与暂停时长）。
- 当前旅程卡（封面反相、里程/下一里程碑/进度）、快速开始（继续徒步 / 换路线）、今日目标环与 streak。
- 设置入口当前打开 Phase 7 骨架；路线详情为 Phase 4 骨架。

## B5 试点（2027-01-01）

- 今日卡（`HomeTodayBar`）：今日专注 `24/800` 数字 + 山径进度线 + 连续天数 + 查看日程；无 <11px 文本。
- 当前旅程卡（`HomeJourneyEntry`）：3dp 暖白画框缩略图 + 里程/进度；200% 下标题完整换行。
- 时令策展大卡（`HomeSeasonCard`）：5dp 暖白画框 + 季节短标签（ARB `homeSeason1Season..4`）+ `photo.scrim` 44/66/84% 保护渐变 + `text.onMedia`；编辑精选/路线/世界卡统一 3dp 暖白画框（`HomePhotoFrame`）。
- 语义 token：白框 `AppSemanticTokens.photoFrame`（light `#FFFFFF` / dark `#F5F5F3`）、遮罩基色 `photoScrim`；文案走 4 语言 ARB 精简版。
- 验证：`test/features/ui_ux_pilot_test.dart`、`test/features/pilot_overflow_test.dart`、`test/golden/pilot_screens_golden_test.dart`；证据见 `docs/review/ui-ux-pilot-2027-01.md`。

## B7 首页铺开（2027-01-02）

- 首屏唯一主 CTA：`HomePrimaryCta`（有进行中旅程「继续旅程」→ `DepartureConfigOverlay`；否则「开始一段旅程」→ 探索 Tab；有未结算快照时让位给恢复卡）。
- 状态完整：`HomeLoadingSkeleton`（骨架）、`HomeErrorState`（错误 + 重试 invalidate catalog/treks）、`HomeEmptyState`（空态 + 去探索）；四语言 ARB 新增 `homeContinueJourney` / `homeLoadError*` / `homeEmpty*` / `homeExploreCta` / `homeWorldMeta` / `homeDistanceUnit`。
- 分区「全部」改为 ≥44dp 可点击入口（`HomeSectionHead.onMore` → 探索 Tab）；各分区无数据时不渲染空标题，全部为空回落空态。
- 卡片复核：时令大卡自适应高度、标题不截断（关闭 B5 200% 省略遗留）；路线卡标题最多 3 行；`camino-sarria` → `camino-frances`；世界路线 / 成就单位走 ARB；间距统一 `AppSpacing`；首页无毛玻璃 / 硬编码色值 / `<11px` 文本。
- 验证：`test/features/home/home_b7_test.dart`（7 项）+ 首页既有测试、`pilot_overflow_test`、`ui_ux_pilot_test`、`contrast_matrix_test`、`pilot_home_{light,dark}.png`、`test/manual/ui_ux_home_screenshots_test.dart`（7 张截图）；证据见 `docs/review/ui-ux-home-2027-01.md`。
