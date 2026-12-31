# 契约：覆盖层（AppOverlay / OverlayHost / OverlayStage）

> 基线：`1a341fa`（2026-12-25）；2026-12-27 增补漫游覆盖层（M2）、漫游专注页（M3）与完整漫游结算页（M4）；2026-12-28 增补 `DiaryDetailOverlay` / `PostcardDetailOverlay`（旅记日记本）；2026-12-31 增补 `AchievementDetailOverlay`（成就全屏轮播详情）。源码真源：`focustrail_flutter/lib/shared/overlay/overlay_controller.dart`、`lib/shared/overlay/overlay_motion.dart`、`lib/shared/overlay/overlay_presentation.dart`、`lib/app/overlay_host.dart`、`lib/app/overlay_stage.dart`。
> 相关：[architecture.md](../architecture.md) §5–§6、[ADR-0001](../decisions/0001-overlay-not-in-router.md)、[ADR-0005](../decisions/0005-core-domain-layer-migration.md)。

## 1. 当前实测清单：16 个 `AppOverlay` 类型

| 类型 | 载荷字段 | 运动语法 | `overlayFrameKey` | `OverlayHost` 分支（widget / key） |
|---|---|---|---|---|
| `RouteDetailOverlay` | `routeId: String` | `drill` | `detail-$routeId` | `RouteDetailSheet(key: detail-$routeId)` |
| `DepartureConfigOverlay` | `routeId: String` | `panel` | `departure-$routeId` | `DepartureConfigSheet(key: departure-$routeId)` |
| `RoamDepartureConfigOverlay` | `placeId: String`、`initialDurationMinutes: int = 15`、`initialTimerMode: TimerMode = countdown`、`initialPomoPeriod: int = 25` | `panel` | `roam-departure-$placeId` | `RoamDepartureConfigSheet(key: roam-departure-$placeId)` |
| `RoamSessionOverlay` | `spec: RoamSessionSpec` | `task` | `roam-session-${spec.routeId}` | `FocusSessionView(key: roam-session-..., routeId: spec.routeId, config: spec.config, roamSpec: spec, roamGraph: roamGraphProvider(spec.placeId))`（M3 起为真正漫游专注页；载荷不变） |
| `RoamSettleOverlay` | `session: RoamSession`、`placeId: String` | `result` | `roam-settle-${session.id}` | `RoamSettlementView(key: roam-settle-..., session: session, placeId: placeId)`（M4 起为完整漫游结算页：时长/里程/路过/手账预览/海报/再漫游） |
| `PartyCreateOverlay` | `routeId: String` | `panel` | `party-create-$routeId` | `PartyCreateSheet(key: party-create-$routeId)` |
| `PartyWaitingOverlay` | 无 | `task` | `party-waiting` | `PartyWaitingView()` |
| `FocusSessionOverlay` | `routeId: String`、`config: DepartureConfig`、`restoredSnapshot: ActiveFocusSnapshot?`、`isParty: bool = false` | `task` | `focus-$routeId-${restoredSnapshot?.savedAtMs ?? 0}` | `FocusSessionView(key: focus-...)` |
| `PartySettleOverlay` | `result: SettlementResult` | `result` | `party-settle-${result.session.id}` | `PartySettleView(key: party-settle-...)` |
| `SettlementOverlay` | `result: SettlementResult` | `result` | `settlement-${result.session.id}` | `SettlementView(key: settlement-...)` |
| `TrekReportOverlay` | `trekId: String` | `drill` | `report-$trekId` | `TrekReportView(key: report-$trekId)` |
| `StoreOverlay` | 无 | `drill` | `store` | `StoreView()` |
| `SettingsOverlay` | 无 | `drill` | `settings` | `SettingsView(key: settings)` |
| `DiaryDetailOverlay` | `diaryId: String` | `drill` | `diary-$diaryId` | `DiaryDetailView(key: diary-$diaryId, diaryId: diaryId)`（翻页同类型原位替换载荷） |
| `PostcardDetailOverlay` | `postcardId: String` | `drill` | `postcard-$postcardId` | `PostcardDetailView(key: postcard-$postcardId, postcardId: postcardId)` |
| `AchievementDetailOverlay` | `achievementId: String` | `drill` | `achievement-$achievementId` | `PassportStickerDetail(key: achievement-$achievementId, achievementId: achievementId)`（全屏贴纸轮播，左右滑动切换成就） |

- `AppOverlay` 是 `sealed class`；`OverlayHost._semanticLabel` 为 16 个类型各提供语义标题（`motionOverlay*` / 页面标题 ARB；漫游三型用 `roamDepartureTitle` / `roamFocusTitle` / `roamSettleTitle`）。
- `OverlayController` 提供 `open`（同 `runtimeType` 只保留一个并置顶）、`close`、`closeTop`、`closeIfContains<T>`、`closeAll`；`AppOverlayState` 暴露 `layers`、`top`、`isEmpty`、`contains<T>`。

## 2. 状态机与呈现契约

- 覆盖层**不注册路由**；路由只承载 5 个主 Tab（`StatefulShellRoute`）。
- `OverlayStage` 四相位：`entering`（控制器 0→1）、`active`、`exiting`（保留到控制器回 0 再卸载）、`covered`（被全屏新层盖住，静止到覆盖者到位/退场/移除）。
- 逻辑栈为空时 `OverlayHost` 仍构建 `OverlayStage`，保证退场动画播完。
- 退场中再次打开同一层：复用帧，从当前值继续向前；同 `runtimeType` 载荷替换：复用活帧槽位，不播动画。
- 呈现态 scope：`OverlayFrameScope.isTopOf`（该帧是否舞台最后活帧）、`OverlayPresentationScope.isEmptyOf`（舞台是否无任何帧，含退场/被覆盖帧）；资源门禁读呈现态，不读业务栈。
- Android 返回键按栈关闭；`useFadeForwardsDrill` 仅 Android 非 Web 生效。

## 3. `overlay_motion` 映射

| `OverlayMotion` | 类型 | 语法 |
|---|---|---|
| `drill` | `RouteDetailOverlay`、`TrekReportOverlay`、`StoreOverlay`、`SettingsOverlay`、`DiaryDetailOverlay`、`PostcardDetailOverlay`、`AchievementDetailOverlay` | 自右推入；下层视差/淡出（`DrillLowerStyle`） |
| `panel` | `DepartureConfigOverlay`、`RoamDepartureConfigOverlay`、`PartyCreateOverlay` | 自底升起 |
| `task` | `FocusSessionOverlay`、`RoamSessionOverlay`、`PartyWaitingOverlay` | 自底升起，更重 |
| `result` | `SettlementOverlay`、`PartySettleOverlay`、`RoamSettleOverlay` | 覆盖淡入 + 小位移 |
| `fade` | 仅淡入淡出（Onboarding 容器等，当前无 `AppOverlay` 映射） | — |

- `overlayFrameKey` 是稳定业务匹配键（帧复用/复活只看它，不作为 widget key）；`OverlayHost` 的 widget key 与 frame key 保持一致。
- B4.4 已把 `overlay_controller.dart` + `overlay_motion.dart` + `overlay_presentation.dart` 迁至 `shared/overlay/`；**不改载荷字段**。

## 4. 变更规则

1. 新增覆盖层必须同时改：`AppOverlay` 子类、`OverlayHost._buildLayer` 分支与 key、`_semanticLabel`、`overlayMotionOf`、`overlayFrameKey`、本契约、`test/core/overlay_controller_test.dart` / `test/app/overlay_stage_test.dart`（按需）。
2. 禁止在 feature 内使用 `Scaffold` / `ScaffoldMessenger` / `SnackBar` / `showDialog` / `showModalBottomSheet` / `showShadDialog` / `showShadSheet`；统一走 `OverlayController` + `core/feedback/toast.dart`。
3. 覆盖层不注册路由；不新增第二套导航源。
4. 载荷字段变更属于契约变更：先改本文件与 ADR，再改实现与调用点；不改载荷字段。
5. 同类型只保留一个实例；需要多实例时先改 `OverlayController` 语义并更新契约。

## 5. 验证方式

```bash
cd focustrail_flutter
flutter test test/core/overlay_controller_test.dart test/app/overlay_stage_test.dart
flutter test --exclude-tags golden
flutter test --tags golden
dart run tool/check_layers.dart
```

- 覆盖层转场视觉：`test/golden/` 相关 golden（Windows 参考环境）。
- 新增类型后检查 `overlayMotionOf` / `overlayFrameKey` 的 switch 是否穷尽（Dart sealed 编译期检查）。
