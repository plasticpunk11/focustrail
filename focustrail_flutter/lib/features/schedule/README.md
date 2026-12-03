# 课表计划（Schedule）

课表页让用户把「周三晚 8 点写 45 分钟代码」这类安排记下来。采用**条目级范式**：
- **计划条目**（填了星期+开始时刻+时长+标签）= 进时间轴、到点提醒；
- **自由条目**（只有时长+标签）= 进「自由专注」区、不提醒、只记「想做多久」。

同一天两种条目可混排，不按整天贴「计划日/自由日」标签。

## 结构

- `controller/schedule_controller.dart`：瞬态状态 `scheduleFilterProvider`（选中星期）+ 派生
  `scheduleWeekOverviewProvider`（周概览计数）/ `scheduleDayDataProvider`（当天 plan/free/目标进度）。
- `ui/schedule_view.dart`：唯一取数 + 布局（头部 / 理念条 / 周概览 / 时间轴 / 自由专注区 / FAB）。
  时间轴：可视 06:00–24:00，每小时 54px，重叠并排（demo `assignSchCols` 移植）。
- 数据经 `FocusStore` 接口（`planBlocksProvider` 来自 `focusStoreProvider.watchPlanBlocks()`），
  不直接依赖 drift repository；IO 落 drift `plan_blocks` 表，Web 内存态。

## 视觉真源

`design-demo/index.html` 的 `#schedule`（1075）+ `renderSchedule()`（1769）+ 相关 CSS（689–822）。
本页为只读渲染第一版；编辑抽屉见后续（`schedule_editor_sheet.dart`）。
## 二期：到点提醒 + 预填出发（2026-12-03）

- **到点提醒**：`NotificationService.schedulePlanReminders`；IO 端用 `timezone`（默认 Asia/Shanghai）为未来 7 天逐次排程，重排前取消 payload 以 `schedule:` 开头的旧通知；Web 为 Noop。
- **抑制**：总开关关闭 / 正在专注不排；某条目当天已出发（`app_state.plan_started_json`）当天跳过。
- **点击通知 / 抽屉「出发」**：写入 `pendingScheduleDepartureProvider`（时长+标签，10 分钟有效）→ 跳探索页选路线 → 出发配置自动预填（倒计时模式）。
- **设置页**新增「课表与提醒」开关 + 系统通知权限申请；课表页顶部 pill 仍保留。
- **体验收尾**：时刻线每 20 秒自动推进（`scheduleTickProvider`，测试覆盖为空流）；删除条目支持撤销条；出发配置标尺已切换公共 `AppScrubber`。
- **Android**：manifest 已声明 `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver` 与 `RECEIVE_BOOT_COMPLETED`。
- **已知限制**：时区默认固定 Asia/Shanghai（未接设备时区插件）；闹钟使用 `inexactAllowWhileIdle`，Doze 下可能延迟；如需准点可改精确闹钟并加权限。