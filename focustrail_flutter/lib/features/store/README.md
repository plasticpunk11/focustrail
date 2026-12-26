# store

对应 Web 源：components/StoreModal.tsx（Pro 激活、单路线解锁、恢复购买 demo）

> 默认 `IAP_ENABLED=false`（ADR-0011 明确免费策略）：只展示「全部路线免费开放」说明与路线列表，不出现价格/试用/买断/恢复购买入口；`--dart-define=IAP_ENABLED=true` 才走原有 demo 付费路径。

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。
