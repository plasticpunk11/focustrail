# settings

对应 Web 源：components/SettingsModal.tsx（12 项设置，主题联动 mapStyle）

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。
