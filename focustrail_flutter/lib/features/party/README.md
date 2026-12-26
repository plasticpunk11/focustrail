# party（结伴徒步）

> 结伴创建、邀请等待厅、合影结算。入口：`ui/party_create_sheet.dart`、`ui/party_waiting_view.dart`、`ui/party_settle_view.dart`。
> 总图见 [docs/architecture.md](../../../../docs/architecture.md) §3；设计见 [docs/party-trek-focus-design.md](../../../../docs/party-trek-focus-design.md)。

## 职责

- 创建房间（半屏抽屉）：路线摘要、共同目标（时长/距离/无）、同行人数、说明。
- 邀请与等待厅（全屏）：邀请码、成员墙、准备/出发倒计时、复制邀请码。
  - B8e 已拆 section（`ui/widgets/`）：`party_waiting_invite_section.dart`（邀请码/分享工具）、`party_waiting_member_section.dart`（成员墙/计划卡）、`party_waiting_chrome_section.dart`（顶栏/底栏/倒计时）。
- 结伴合影结算：`party_settle_view.dart` 保留状态、海报动作与队伍摘要装配；区块拆至 `party_settle_hero_section.dart`、`party_settle_stats_section.dart`、`party_settle_member_section.dart`、`party_settle_actions_section.dart` 与纯模型 `party_settle_models.dart`（B8e）。
- 结伴专注：通过 `FocusSessionOverlay(isParty: true)` 进入，地图显示队友头像/队伍条，本场里程从 0 起。
- 合影结算：复用 `SettlementResult`，从 `PartyController` 读取队友里程与队伍汇总，生成多人海报（`shared/painting/party_poster_painter.dart`）。
- 本地机器人数据源：`shared/party/local_party_source.dart`（当前无真实联机）。

## 非职责

- 不实现组队状态机/数据源（在 `shared/party/party_controller.dart`、`local_party_source.dart`）。
- 不实现结算数值/海报绘制（在 `domain/services/`、`shared/painting/`）。
- 不注册路由：三个视图分别由 `PartyCreateOverlay` / `PartyWaitingOverlay` / `PartySettleOverlay` 驱动（见 [overlay 契约](../../../../docs/contracts/overlay.md)）。
- 不直接访问 drift/repository；不 import 其他 feature。

## 依赖

- `core/`（主题、组件、overlay、toast、navigation）、`domain/`（party/route/settlement 模型与进度）、`data/providers.dart`、`shared/party/`、`shared/painting/`、`l10n/generated`。
- 无 `controller/` 目录：状态在 `shared/party/PartyController` 与视图局部状态。

## 测试

- Widget/流程：`test/features/party/`（`party_flow_test`、`party_focus_settle_test`、`party_i18n_test`、`party_poster_test`）。
- 共享层：`test/shared/party_controller_test.dart`、`party_source_test.dart`、`party_teammate_markers_test.dart`。
- 地图队友标记：`test/shared/map/` 相关用例；视觉变更跑 golden。

## 常见改动

- 改创建选项/文案：`ui/party_create_sheet.dart` + ARB + `party_flow_test` / `party_i18n_test`。
- 改等待厅/出发倒计时：`ui/party_waiting_view.dart` + `party_flow_test`；注意与 `departure_config_sheet` 的倒计时行为一致。
- 改合影结算：`ui/party_settle_view.dart` + `shared/painting/party_poster_painter.dart` + `party_poster_test`。
- 改组队数据源/机器人：`shared/party/` + `test/shared/party_*`；真实联机不在当前范围。
