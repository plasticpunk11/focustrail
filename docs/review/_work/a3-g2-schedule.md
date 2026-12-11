# A3-g2 子批审查报告：features/schedule（19 文件 / 7909 行）与 features/party（4 文件 / 2403 行）

范围：`lib/features/schedule/**`（含其消费的 domain/services 下 plan_* 、timeline_layout、occurrence_packing、schedule_stats，及 app/plan_reminder_coordinator 交付链路）、`lib/features/party/**`（含 shared/party/*）。方法：逐文件通读 + 「UI → controller/state → provider → store/repository → DB」全链路对账；每条发现均已用 Read 核实到真实行号。已知问题按编号引用，不重复展开。

---

## 一、模块结构概述

**schedule**：
- 页面入口 `ui/schedule_view.dart`（日/三日/周网格 + 全屏周视图），头部 `schedule_header.dart`（标题即菜单），周条 `schedule_week_strip.dart`，「现在条」`schedule_now_bar.dart`。
- 状态/控制器：`controller/schedule_view_controller.dart`（ScheduleViewState + 视图模式/锚点日期/折叠/筛选 + 一组派生 Provider）；写操作集中在 `controller/schedule_actions.dart`（完成/跳过/移动/缩放/拆分/删除 + 撤销）；`controller/schedule_undo.dart`（最近一次撤销命令，5 秒过期）。
- 网格交互：`schedule_grid.dart`（长按拖动改期、底边缩放、折叠空白段、空档卡、幽灵槽）；编辑器 `schedule_editor_sheet.dart`（1733 行，新建/编辑/作用范围/速记解析）；辅以 overlap/flexible/scope/filter/tag_manager 五个 sheet。
- 领域引擎：`PlanOccurrenceExpander`（重复规则→实例 + override 合并）、`plan_item_split`（拆分/清理 override）、`PlanReminderPlanner`（结构化提醒请求）、`timeline_layout`/`occurrence_packing`（布局与重叠分列）。
- 数据链路：StreamProvider（planItems/planOccurrenceOverrides/sessions/focusTags，providers_io.dart:222-264）→ 纯领域展开 → UI；写路径 UI → schedule_actions → `FocusStore.savePlanItem/splitPlanItem`（IoFocusStore 事务，io_focus_store.dart:465-493）→ drift。

**party**：
- 三个覆盖层页面：`party_create_sheet.dart`（创建房间）、`party_waiting_view.dart`（邀请/等待厅 + 倒计时）、`party_settle_view.dart`（合影结算/海报）。
- 状态机在 shared 层：`shared/party/party_controller.dart`（Notifier<PartyState?> 门面）→ `LocalPartySource`（内存假数据源，机器人队友匀速推进里程）；模型在 `domain/models/party.dart`。
- 与专注链路的耦合点：focus_session_view 通过 `updateSelfMeters` 注入本机里程（本批不展开 focus_session 内部）。

---

## 二、schedule 发现

### A3-schedule-01（P1）提醒重排串行链一次异常后永久停摆
`app/plan_reminder_coordinator.dart:37-39`：
```dart
void _reschedule() {
  _tail = _tail.then((_) => _doReschedule());
}
```
本质原因：`_doReschedule` 无 try/catch，若 `schedulePlanReminders`（平台通道）抛错，`_tail` 变成 rejected future；后续每次 `_reschedule` 在 rejected future 上 `.then`，回调被静默跳过——重排从此永久失效（直到 provider 重建），且产生未处理异步异常。
改前→改后示意：
```dart
// 改前
_tail = _tail.then((_) => _doReschedule());
// 改后
_tail = _tail.then((_) => _doReschedule())
    .catchError((Object e, StackTrace s) {/* log */});
```
（或 `_doReschedule` 内部整体 try/catch。）

### A3-schedule-02（P1）专注期间提醒被整体取消，且错过的触发点不补发
`domain/services/plan_reminder_planner.dart:35`（`if (!enabled || inFocus) return const []`）与 `:70`（`if (!trigger.isAfter(now)) continue;`），配合 `plan_reminder_coordinator.dart:66`（`inFocus: state?.activeFocusSnapshot != null`）。
本质原因：进入专注时请求列表为空 → 通知层取消全部日程提醒；专注结束后重排时，凡触发时刻已过去的提醒被 `isAfter(now)` 过滤——若一次 60 分钟专注覆盖了下一个日程的提醒时刻，该提醒被静默丢弃（直到下次重复实例）。设计上「专注中不打扰」合理，但「专注中到达的提醒」应有补发或显式放弃的决策，而不是无声丢失。建议：`inFocus` 时保留请求但延后 `triggerAt` 至专注结束，或至少记录被跳过的提醒。

### A3-schedule-03（P1）「整个系列」改期平移锚点后，保留的完成/跳过覆盖全部错位
`controller/schedule_actions.dart:272-278`（`_applyAll` 日期分支：`next.startDate = anchor + delta`，`delta = daysBetween(occurrence.originalDate, date)`），配合 `domain/services/plan_item_split.dart:134-158`（`cleanSeriesOverrides` 保留 completionOverride/skippedAt/tagId/reminder）。
本质原因：override 的键是 `itemId@originalDate`（plan_occurrence_override.dart:48）。把周一实例拖到周三并选「整个系列」时，系列锚点平移 2 天，此后展开出的 originalDate 全部平移 2 天；`cleanSeriesOverrides` 特意保留的完成/跳过覆盖仍挂在旧 originalDate 上——旧日期永远不再展开，完成历史等于被清空（统计、首页完成态同步丢失）。
改前→改后示意：`_applyAll` 日期分支在平移锚点的同时，应把保留类覆盖（completionOverride/skippedAt/tagId/reminderMinutesBefore）的 `originalDate` 同步平移 delta（或在 cleanSeriesOverrides 中随锚点 delta 迁移键），而非原样 upsert。

### A3-schedule-04（P1）重叠集群 sheet 内勾选完成：UI 不重建且用 stale 对象反复写库
`ui/widgets/schedule_overlap_sheet.dart:31-49`（`show()` 把快照传入构造器）、`:83-87`（`onToggle: () => setOccurrenceCompleted(ref, occurrence, !occurrence.isCompleted)`）、`:163-174`（勾选圈读 `occurrence.isCompleted`）。
本质原因：`ScheduleOverlapSheet` 只 watch `focusTagsProvider`，不 watch `scheduleDayOccurrencesProvider`；occurrence 是打开时的快照。点击勾选后 DB 已写但 UI 不变（用户以为失败再点，第二击仍基于同一 stale 对象计算 `!isCompleted`，重复写同一值）；只有关掉 sheet 才能在网格看到结果。与 `schedule_flexible_sheet.dart:41-43`（watch provider、状态实时刷新）形成对比，属跨层断链：sheet 与最新状态脱钩。
改法：把 sheet 改为按日期 watch `scheduleDayOccurrencesProvider(date)`，用 occurrenceId 从最新列表取行数据。

### A3-schedule-05（P2）`daysBetween` 用 `difference().inDays`，DST 春令时日返回 0
`domain/models/schedule_date.dart:29-30`：`dateOnly(to).difference(dateOnly(from)).inDays`。本地时间跨夏令时切换时，两个「午夜」相差 23 或 25 小时，`inDays` 截断得 0/1，`daysBetween(+1d)` 会返回 0。影响 `_applyAll`/`saveScheduleEntry` 的锚点平移 delta（schedule_actions.dart:275, 494）与速记提示的「今天/明天」判定（schedule_editor_sheet.dart:645）。中国无夏令时，风险限定在海外 locale；修法：按 y/m/d 差值计算而非时长差。对照地 `addDays`（schedule_date.dart:26-27）用 `DateTime(y,m,d+days)` 构造，DST 安全——两者口径不一致正是隐患来源。

### A3-schedule-06（P2）折叠布局的「占用分钟」跨列合并，多日视图互相牵连
`domain/services/timeline_layout.dart:116-133`（`buildTimelineLayout` 把全部可见实例的占用分钟并入同一条 24h 轴），`ui/schedule_view.dart:39-43` 把全范围 occurrences 一次性传入。三日/周视图中，B 列 9:00-11:00 有块会让 A 列同小时的空白也保持展开（不折叠）；反之 A 列的空白小时可能被折叠条盖住 B 列的块间空隙。属共享轴的刻意简化，但与按列折叠的直觉不符，建议至少加注释或按列求占用。

### A3-schedule-07（P2）周条 7 个 family provider，展开引擎每次 rebuild 重复执行 8 次
`ui/widgets/schedule_week_strip.dart:57-73` 在 build 中对 7 天逐个 `ref.watch(scheduleDayOccurrencesProvider(...))`，叠加主视图的 `scheduleVisibleOccurrencesProvider`（schedule_view.dart:36-38），同帧内 `PlanOccurrenceExpander.expand` 至少跑 8 遍（每遍 O(items×days) + sessions 聚合）。数据源任一变化（如专注期 5 秒快照写 sessions，见 A1-04）都会放大为 8 次重展开。建议周条汇总一个「周展开」Provider 复用。

### A3-schedule-08（P2）编辑器提醒初值取系列值，不取生效值
`ui/widgets/schedule_editor_sheet.dart:119`：`_reminder = occurrence?.item.reminderMinutesBefore;`——若该实例的 override 已设单次提醒（`occurrence.reminderMinutesBefore` 已合并 override 与系列回退，plan_occurrence.dart:56-61），编辑器打开时显示的是系列值，保存（scope=all）会把用户未动过的字段按系列值覆盖回写。应改为 `occurrence?.reminderMinutesBefore`（注意 -1 语义已在该 getter 内转义，需还原为 UI 的 -1 关闭态）。

### A3-schedule-09（P2）全屏入口改共享控制器状态，全屏页周条永不显示
`ui/schedule_view.dart:132-155`（`_openFullscreen` 先 `controller.setMode(week)` 再 push，pop 时 `whenComplete` 恢复）与 `:180`（`_FullscreenSchedule` 中 `if (view.mode == ScheduleViewMode.day) const ScheduleWeekStrip()`）。全屏期间 mode 已被改成 week，故全屏页的周条分支永远为 false——要么是死代码，要么意图是全屏也要周条（则现实现有 bug）。且共享控制器的 mode 被入口突变，底层页面在全屏页出现前的首帧会闪切为周视图。

### A3-schedule-10（P2）跨午夜结束时刻的三套格式化口径
同一 `end = start + durationMinutes` 溢出 1440（编辑器 `onDelta` 只钳 start ≤1425、不钳 end，schedule_editor_sheet.dart:361-366，时长 480 时可到 31:45）：
- `occurrenceTimeLabel`（schedule_view_controller.dart:266-273）与块卡 `_timeLabel`（schedule_block_tile.dart:135-138）显示 `25:30`；
- 集群卡 `_dayBlocks`（schedule_grid.dart:529-532）小时取 `% 24`、分钟不取 → 显示 `01:30`（时段被凭空挪到次日凌晨 1 点）；
- 编辑器 `_TimeRow`（schedule_editor_sheet.dart:356）clamp 到 1440 显示 `24:00`。
三种显示互不一致，跨天块（schedule 命门之一）应统一为 `24:00+` 或显式「次日 HH:mm」。

---

## 三、party 发现

### A3-party-01（P1）分享与二维码是纯占位假功能
`ui/party_waiting_view.dart:66-71`：`_share` 只弹「已生成」toast，无任何分享行为；`:798-845` `_FakeQrPainter` 是固定图案的假二维码（注释明示第一期占位）。邀请链路实际只有复制邀请码可用。这些是产品可感知的「假开关」：用户点分享得到成功反馈但什么都没发生。建议至少把分享按钮置灰或标注「即将上线」，避免假成功反馈。

### A3-party-02（P1）等待厅无超时/失效路径，倒计时是纯 UI 状态
`domain/models/party.dart:5` 的 `PartyStatus.countdown` 在数据源中从未使用（`LocalPartySource.start` 直接 waiting→running，local_party_source.dart:355-369）；倒计时只存在于 `_PartyWaitingViewState._countdown`（party_waiting_view.dart:73-87）。结果：a) 倒计时中途按返回/关闭，房间停留 waiting、无任何清理或超时；b) 状态机与 UI 状态分裂——外部（如未来接入真实后端）无法感知「正在倒计时」。等待厅生命周期（房间过期、成员长时间不就绪、对端掉线超时）当前完全没有路径，`state == null` 兜底（party_waiting_view.dart:133-160）只覆盖「控制器从未创建/已 reset」一种情况。第一期本地原型可接受，但应把 countdown 落到 PartyStatus 或明确删掉该枚举（死枚举）。

### A3-party-03（P2）结算页本机里程/分钟三套口径并存
`ui/party_settle_view.dart:185`（本机里程取 `_result.session.metersEarned`）、`:233`（本机分钟取 `_result.session.effectiveSeconds / 60`），而目标进度内部（local_party_source.dart:434）本机分钟取 `_selfRunWalkedMeters / kMetersPerFocusMinute`（即 100 米/分钟反推）。同一「本机本场贡献」三种推导路径，若 metersEarned 与里程折算口径有任何偏差（A1-09 的分钟三份口径在 party 的复刻），合影/进度/平均专注分钟会互相矛盾。建议结算页统一取 `_result.session` 一处，或在 PartyState 上暴露单一 selfMinutes。

### A3-party-04（P2）`_fire` 硬编码兜底 tagId 与「任意选第一个标签」
`ui/party_waiting_view.dart:101-107`：`tagId = tags.isNotEmpty ? tags.first.id : 'tag-work'`。a) 用第一个标签兜底并非用户意图（与出发配置表单的标签选择完全脱节）；b) 'tag-work' 与 `clearPlanItemTag` 的兜底（io_focus_store.dart:508）一样是「内置标签一定存在」的隐含假设，用户删空标签后会产生悬空 tagId 引用。建议 party 出发沿用 `PendingScheduleDeparture` 同款预填结构并在 DepartureConfig 层做标签校验。

### A3-party-05（P2）倒计时遮罩不拦截指针，倒计时中底层按钮仍可点
`ui/party_waiting_view.dart:231-237`：`Positioned.fill(child: _CountdownOverlay(...))` 的根是 `ColoredBox`，无 GestureDetector/Barrier，命中测试穿透——倒计时 2.1 秒窗口内用户可继续点「返回」（触发 `_back` 关闭等待厅，倒计时 Timer 随 dispose 取消尚属安全）或再点出发（`_countdown != null` guard 防重入，party_waiting_view.dart:74）。无崩溃，但遮罩语义不完整；应加 opaque 手势层。

### A3-party-06（P2）每次 `stateAt` 都生成新快照且 `updatedAt: now`，watch 全量重建
`shared/party/local_party_source.dart:225`（`updatedAt: now`）+ `domain/models/party.dart:131-140`（TeammateSnapshot `==` 含 updatedAt）→ 每次 `tick()/updateSelfMeters` 产出的 PartyState 必不相等，focus_session_view 等任何 watch 方全量 rebuild。里程每秒注入时这是稳定开销。建议 updatedAt 仅在状态真实变化时更新，或 `==` 忽略 updatedAt。

### A3-party-07（P2）「再来一次/回首页」先 reset 后关层，结算页会闪一帧「已结束」占位
`ui/party_settle_view.dart:61-69, 71-79`：`_again/_goHome` 都先 `_resetParty()`（state=null）再 `closeIfContains`；reset 的瞬间结算页 build 走 party==null 分支（:269-293）渲染「结伴已结束 + 回首页」占位一帧，随后层才被关闭。交换顺序（先关层再 reset）即可消除。

---

## 四、纵向数据流对账结论

**schedule（UI → controller → provider → store → DB）**：读路径 `ScheduleView/ScheduleGrid` → `scheduleViewProvider`(Notifier) + `scheduleVisibleOccurrencesProvider`/`scheduleDayOccurrencesProvider`(Provider) → `PlanOccurrenceExpander`(纯领域) ← `planItemsProvider`/`planOccurrenceOverridesProvider`/`sessionsProvider`(StreamProvider, providers_io.dart:222-264) → `IoFocusStore.watch*` → drift。写路径 UI → `schedule_actions` → `FocusStore.savePlanItem/splitPlanItem`（事务、先 item 后 override，io_focus_store.dart:465-493；`_applyOverrideMutations` 先 upsert 后 delete，io_focus_store.dart:513-527）→ drift → StreamProvider 回灌 UI。**全链路无断链**；override 的「单次例外写在 override、系列改动清 timing 类 override」的同步策略在 expander/split/cleanup 三处键语义一致（`itemId@originalDate`），唯一实质裂缝是 A3-schedule-03 的锚点平移不迁键。提醒链路写库后经 StreamProvider → `PlanReminderCoordinator`(app 层) → notificationService，监听完备（重排风暴见 A1-04；串行链脆弱见 A3-schedule-01）。`departure_config_sheet`（focus_session 批）通过 `pendingScheduleDepartureProvider`（core/services/pending_schedule_departure.dart:28）接收日程预填、消费后置空（departure_config_sheet.dart:81-84），交互面闭环正确。分层小瑕疵：tag manager sheet（schedule_tag_manager_sheet.dart:88,139-146,206）在 UI 层直连 `focusStoreProvider`，与「UI→actions controller→store」的主流路径不一致（同层调用、非越界 DB，建议收敛）。

**party（UI → controller → source，无 DB）**：三个页面 → `PartyController`(shared, Notifier 门面，校验 `_requireActive`) → `PartySource`（内存，不落库、重启清空是显式设计 local_party_source.dart:69-71）。链路短且自洽，无断链；与专注页的耦合只有 `updateSelfMeters` 单向注入。异常路径现状：重复加入/满员幂等（local_party_source.dart:304-309）、对端离线保留最后里程（stateAt 对 offline 不推进、快照保留）已有；缺的是房间超时与倒计时状态外露（A3-party-02）。

---

## 五、「明确不用改」确认清单

**schedule：**
1. `addDays`/`dateOnly` 用 `DateTime(y,m,d+days)` 构造（schedule_date.dart:23-27），DST 安全——勿「优化」成 `add(Duration(days))`（那才会引入 23/25 小时日）。
2. `occurrenceId = itemId@originalDate` 稳定键 + expander 双循环 `putIfAbsent` 去重（plan_occurrence_expander.dart:57、86-96）：窗口外改期进入窗口的实例与窗口内原日期实例不会重复，勿改键格式。
3. `_applyOverrideMutations` 先 upsert 后 delete（io_focus_store.dart:513-527）：split 场景 upsert 是新 itemId、delete 是旧 itemId，两个 id 集不相交，顺序无碍——不要按直觉改成「先删后插」并顺手「统一顺序」。
4. `PlanOccurrenceOverride.copyWith` 的 `clearXxx` 显式清除位设计（plan_occurrence_override.dart:53-101）：三态（沿用/null/清除）靠 flag 区分，是本文件最容易被「简化」掉的机制，勿动。
5. `_applyThisAndFuture` 拆分失败时回退「整个系列」的降级（schedule_actions.dart:191-210、saveScheduleEntry:587-595）与 `deleteScheduleEntry` thisAndFuture 丢弃迁移 upsert 的删除语义（schedule_actions.dart:692-695）都是刻意行为。
6. 撤销命令捕获「改动前 override/整份旧 item」再原样回写（schedule_actions.dart:371-399、_applyAll undo:296-301），before==null 时删 afterId 的分支正确。
7. 拖拽期间禁用垂直/横向滚动物理（schedule_grid.dart:205-209、255-259）与拖动后 320ms 吞掉 tap（:476-480、646-650）防误触，勿移除。
8. `_startMove` 的 grabOffset 钳制（schedule_grid.dart:803-806）与 move 的 `start ≤ 1440-duration` 钳制（:870-872）保证块永不跨出当日轴。
9. 完成态优先级链「跳过 > 手动 > 实际达标 > 部分 > 待执行」（plan_occurrence.dart:87-95）与「手动 false 回 pending」（:91）是产品语义，勿按布尔简化。
10. 编辑器速记解析按 locale 注入、未支持语言隐藏提示条（schedule_editor_sheet.dart:563-567）符合 D7/R6 约定。
11. `scheduleNowProvider` 无初始值的问题已被消费端 `valueOrNull ?? clock()` 兜底（schedule_view.dart:44-46），无需给流加起始事件。
12. tag manager 删除前的二次确认（schedule_tag_manager_sheet.dart:87-98）与被引用标签的归档策略保持现状。
13. `_scrollToNow` 仅在现在时刻不处于折叠段时执行（schedule_grid.dart:145-163）且首帧后一次性，避免每帧抢滚动——勿改为监听式。

**party：**
1. `addMember` 的重复/满员幂等保护（local_party_source.dart:304-309）与 `removeMember` 禁删自己/房主（:338-342）——重复加入、越权移除两条异常路径已正确处理。
2. `start/finish` 的状态幂等（非 waiting/running 直接返回当前态，local_party_source.dart:355-380）。
3. 结算页对 party==null 的占位兜底（party_settle_view.dart:269-293）与 teammates memberId 缺失时的昵称/头像 fallback（:206,224,209）——对「party 数据残缺」的容错已到位。
4. 结算页用 postFrame 冻结机器人里程（party_settle_view.dart:47-54）而非 initState 直改，避免 build 期改状态——写法正确，勿内联进 initState。
5. `_fire` 对房间被清空的兜底（party_waiting_view.dart:89-93）。
6. PartyCreateSheet 对 catalog loading 与 route==null 的两条容错（party_create_sheet.dart:83-88, 176-177）。
7. `PartyState` 的 unmodifiable 列表与深比较（party.dart:230-231, 296-304）——除 A3-party-06 的 updatedAt 外，值语义正确。
8. 数据源「内存、不落库、重启清空」的定位注释（local_party_source.dart:69-71）与 `partySourceProvider` 可注入测试替身的设计（party_controller.dart:8-11）保持现状。
