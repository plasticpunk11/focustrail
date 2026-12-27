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
- 此刻的远方 P1：首页心愿卡（`ui/widgets/home_aspiration_card.dart`，随地点型 / 事件型 / 已达成 / 空态变化）、心愿覆盖层（`ui/aspirations_overlay.dart`，含未来信封存与达成回显）、世界时令志月度卡（`ui/widgets/home_world_almanac_card.dart`）、世界信箱入口（顶栏 `home-mailbox-entry`）。
