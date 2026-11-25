# settlement

对应 Web 源：components/SettlementView.tsx（结算、明信片、日记照片、海报分享）

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## Phase 3 交付说明

- `ui/settlement_view.dart`：结算统计、进度、随笔/照片卡片与 lightbox、奇遇明信片、里程碑回退卡、纪念品卡片翻转、海报预览/保存相册/分享、回首页/再来一次。
- 海报 720×960：`shared/painting/share_poster_painter.dart` + `export.dart`（`gal` / `share_plus`）。
- 海拔剖面暂缓至 Phase 4；明信片 720×900 导出暂缓至 Phase 7（已登记附录 A）。
