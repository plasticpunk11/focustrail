# settings

对应 Web 源：components/SettingsModal.tsx（12 项设置，主题联动 mapStyle）

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## B5 试点（2027-01-01）

- Header（`SettingsHeader`）：返回圆钮 + 28/700 标题 + 本地优先徽章；`textScale > 1.3` 时徽章下移堆叠。
- 账号卡（`SettingsProfileCard`）：山野头像 + 昵称 + 账号状态 + 连接同步；200% 按钮下移。
- 分组卡（`SettingsSectionCard`）+ 行（`SettingsRow` / `SettingsActionRow`）：36 圆角图标块 + 标题/副标题 + trailing；200% trailing 自动下移不挤压标题。
- 控件回归共享组件：删除自建 `SettingsSegmented` / `SettingsSwitch`，统一 `AppSegmentedControl` / `AppSwitch`；步进按钮改 44×44 `AppIconButton`；主题卡 `AppPressable` + 2px 选中边框 + 44 swatch（E4 例外）。
- 文案：删除英文眉标与冗余解释，4 语言 ARB 精简；验证见 `test/features/ui_ux_pilot_test.dart`、`test/features/pilot_overflow_test.dart`、`docs/review/ui-ux-pilot-2027-01.md`。
