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
