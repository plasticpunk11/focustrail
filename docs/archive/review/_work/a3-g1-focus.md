# A3-G1 子批：features 逐模块审查（home / focus_session / settlement）

范围：`lib/features/home/ui/home_view.dart`（1720 行）、`lib/features/focus_session/`（controller 1 + ui 2 + audio 5，共 8 文件 4039 行）、`lib/features/settlement/ui/settlement_view.dart`（1454 行）。
方法：只读逐行审查 + 「UI → controller/state → provider → store/repository → DB」纵向对账（IoFocusStore.settle、SettlementRepository.apply、providers_io.dart、focus_timer_engine.dart、narrative_engine.dart 全部核对到行）；已排除 A1-01~A1-22 / A2-01~A2-15 已知项，遇同类仅引用编号。

---

## 模块一：lib/features/home/

### 结构概述
单文件纯展示页 `_HomeViewState`（无 controller）：品牌栏 + 今日卡 + 未结算恢复卡 + 当前旅程条 + 结伴入口 + 四组横滑策展 + 手记轮换 + 成就三格。数据全部来自 `ref.watch`（catalog/treks/appState/settings/todayMinutes/planItems/overrides/sessions），事件通过 OverlayController 打开 RouteDetail / Settings / FocusSession(带 restoredSnapshot) / PartyCreate。

### 发现

**A3-home-01（P1，性能）** `StatefulShellRoute.indexedStack` 使 HomeView 常驻不销毁（router.dart:20），而 `_quoteTimer` 每 3.6s `setState` 触发**整页**重建（home_view.dart:59-62），build 内还顺带重算 `_expandToday`（:87 → :342-357，PlanOccurrenceExpander 对 planItems+overrides+sessions 全量展开）。用户切到其他 Tab 后该定时器与整页重建仍在后台持续。本质：轮换文案只是一个局部动画，却以「整个 ConsumerState rebuild」为载体。建议：把轮换下沉到 `_QuoteBlock` 自持 State/ValueNotifier，或用 AppLifecycleListener/Visibility 暂停。

**A3-home-02（P2，正确性边界）** 恢复卡条件 `snapshot != null && snapshotRoute != null`（:196）：若 `snapshot.routeId` 在当前目录查不到（路线下线/目录重建），整卡静默消失，孤儿快照从此在 home 无任何清理或恢复入口，只能等同 routeId 的新会话覆盖。另：卡内分钟 `math.max(1, (effectiveSeconds/60).round())`（:1665-1667）是 A1-09「分钟三份口径」的第三个落点（引用 A1-09）。

**A3-home-03（P2，可维护性）** 路线 id 硬编码耦合：`'wugongshan-classic'` 回退（:95-98）、`_editorialPickIds`/`_worldShelfIds`/`_seasonalPicks`/`_moods`（:407-454）。目录改名/删线后对应卡静默消失（`routeOf(...)!= null` 过滤），无任何告警或测试锚点。建议集中在 catalog 层常量并加 seed 校验。

**A3-home-04（P2，分层备注）** UI 直接 `ref.read(focusStoreProvider).clearSnapshot()`（:203）绕过任何 controller。因 FocusStore 是 domain 门面而非 DB，不算「UI 直连 DB」，但与「UI 只读 state、动作走 controller」的既定分层不一致，与 departure sheet 的 `addFocusTag/deleteFocusTag` 直连属同类，建议统一收敛。

### 「明确不用改」确认清单
- 所有 watch 均有 `valueOrNull ?? const []` 空态兜底（:78-87），catalog 未加载时页面可渲染。
- `_quoteTimer` 有 `mounted` 守卫且 dispose 取消（:56-69）。
- 恢复卡「放弃」走 showAppConfirm 确认弹窗（:1709-1719），destructive 语义齐全。
- 品牌行 FittedBox 防大字号溢出（:154-168）、`_Rail` 空列表降级（:1015）、`_EditorialCollage` <3 张回退 shrink（:1138-1140）。
- `_PartyBanner` 带 Semantics+Key（:858-864）。
- 今日分钟跨午夜口径走 `todayKey`（providers_io.dart:275-282），home 侧无自造日期逻辑。
- `_PartyBanner` 容器缩进异常（:866-868、:947-948）仅为格式问题，不影响行为。

### 纵向数据流核对结论
UI → Riverpod providers（StreamProvider← drift watch）→ repositories → DB，链路完整；恢复卡的增删由 appStateProvider 流驱动（discard → clearSnapshot → watch 即时消失），未发现 watch 缺失或「写库不失效」断链。

---

## 模块二：lib/features/focus_session/（本子批核心）

### 结构概述
- `FocusSessionArgs`（不可变入参，含 ==/hashCode 只取 route.id/config/savedAtMs/isParty）→ autoDispose family `FocusSessionController`（计时状态机编排：tick/暂停/离场/快照/里程碑/达标/结算，UI 全部经由 `FocusSessionState` 只读）。
- `FocusSessionView`（1726 行）：地图层（WebView 真 3D + 原生伪 3D 回退）+ HUD + 混音器 + 达标/离场提示 + 结束确认 + 放弃滑条；结伴模式走 PartyController 旁路。
- `DepartureConfigSheet`（1338 行）：两步向导（计时模式/时长 → 标签/开发者选项）+ 3-2-1 倒计时出发。
- `audio/`：App 级 AmbientAudioService 串行副作用队列 + Soloud 后端（9 循环声部 + 2 铃音）+ 静默后端（Web/测试）。
- 引擎 `FocusTimerEngine`：纯状态机，墙钟差值 × 倍速、小数余量保留、宽限离场判定、5s 快照桶、番茄阶段推进。

### 发现

**A3-focus-01（P1，正确性，口径待产品确认）** 分心监测关闭（或 graceSeconds=0）时，后台离场时长被**全额计入专注**，而引擎为该场景专门写的「不补计」分支是死代码。证据链：controller `_onAway`（focus_session_controller.dart:477 `if (_awayActive || !_monitorEnabled) return;`）未暂停时不 onLeave；`_onReturn`（:485 `if (... || !_awayActive) return;`）因此也 return；后台期间 Timer 挂起，回前台下一次 `_tick` 的 `deltaMs` 覆盖整个离场时长（engine.tick :150-174 按 `realDelta × speedMultiplier` 累加，60× 演示速度时再放大 60 倍）。而 `FocusTimerEngine.onReturn`（focus_timer_engine.dart:276-284）明明写了「graceSeconds<=0 || !focusModeSync → 重置 `_lastWall` 丢弃离场时长」，但因控制器的 `_awayActive` gating 该分支永远不可达。两层语义必有一错。
改前 → 改后（若以引擎文档「离开 ≤ 宽限计入；> 宽限不补」为准）：

```dart
// controller _onAway（改前）
if (_engine.isPaused) { _engine.tick(_now); return; }
if (_awayActive || !_monitorEnabled) return;
// 改后：所有未暂停离场统一走 onLeave，是否补计交给引擎
if (_engine.isPaused) { _engine.tick(_now); return; }
if (_awayActive) return;
_engine.tick(_now);
_awayActive = true;
_engine.onLeave(_now);
if (_monitorEnabled) _persistSnapshot();   // monitor-off 时省一次无意义快照
```

**A3-focus-02（P1，正确性）** `AmbientAudioService._hasAnyLevel` 只检查 7/9 通道，漏 `snowwind`、`crickets`（ambient_audio_service.dart:106-113；对照 `FocusSessionState.hasAnySound` controller:123-132 是全 9 通道）。后果：混音中只有雪风或虫鸣（用户在调音台单独推这两路、或 soundscape 首个目标即为此）时走 `setVolumes` 分支而**永远不触发 `backend.start()`**；Soloud 的 `setVolumes` 在未初始化时直接 no-op（ambient_audio_backend_soloud.dart:77 `if (!_initialized || _disposed) return;`），结果是彻底静音，且 UI 音量图标仍显示有声。修复：两个集合补齐通道，取同一常量表。

**A3-focus-03（P1，性能）** 每 500ms tick 的整页 rebuild 中重复做重活：`_FocusSessionViewState.build` 里 `buildCumulativeTrack(route.coordinates, ...)`（focus_session_view.dart:167）每帧对全部路线坐标做 O(n) haversine 重算（geo.dart:34-56），且 `NarrativeEngine(catalog: catalog)`（:175）每帧新建；而控制器 build 时已构造同一条 `_track`（controller:222-225）却未暴露给 UI。route 坐标数百点时这是每秒两次的重复三角计算。建议：track/NarrativeEngine 在 State 或 provider 层缓存一次（catalog 不变即复用）。

**A3-focus-04（P2，杀进程恢复）** 快照 schema 缺 `overtimeAccepted`（active_focus_snapshot.dart 全字段核对无此键）：用户达标记「继续超时」后杀进程，恢复时 `targetReached` 被正确还原（engine.restore :84-86）、`_targetNotified` 同步（controller:239），但 `overtimeAccepted` 恒为 false → `targetPromptVisible`（view:121）立即重新弹「已达目标」询问。与 A1-21（isPaused 同样未持久化）同族，建议随快照 schema 一并补字段。

**A3-focus-05（P2，失败恢复不完整）** `finish()` 失败分支（controller:549-555）只复位 `_settling/_finished`、重启 ticker、写错误文案；但此前已执行 `_audio.stop()`（把服务端 `_mix` 清空，service:58-64）与 `ScreenAwake.disable()`（:518-519），失败恢复后环境音与屏幕常亮不会回来（音频要等 `_maybeUpdateSoundscape` 或用户再动混音才复活）。且 `_errorMessage` 无自动清除路径，错误 banner（view:390-396）常驻到下次 finish 成功。

**A3-focus-06（P2，异步时序）** 会话期配置一次性读取：controller:208 `_graceSeconds = ref.read(settingsProvider).valueOrNull?.graceSeconds ?? 0`。从 home 恢复卡冷启动直达会话时，settings 流可能尚未 emit，graceSeconds 静默落到 0 → 分心监测整场禁用（尽管设置里开着）；`_screenAlwaysOn`（:188-189）同款读法但默认 true 危害小。建议对 settings 用 await firstValue 或 build 内 watch。

**A3-focus-07（P2，竞态窗口）** `finish()` await settle 期间 provider 若被提前 dispose（onDispose :261-263 的守卫是 `!_finished`，此刻仍 false）会执行 `_persistSnapshot()` 重写快照；若该写落在 `SettlementRepository.apply` 事务的 `clearActiveFocusSnapshot`（settlement_repository.dart:52-58）之后，home 将出现**已结算会话**的「未结算恢复卡」，继续将同批里程二次结算（A1-13 session insert 非幂等使重复无痕迹）。窗口窄（结算页打开前 overlay 栈不可干预），建议 onDispose 守卫加 `&& !_settling`。

**A3-focus-08（P2，UI 卡死边界）** 出发倒计时全屏遮罩无退出路径：`_startCountdown`（departure_config_sheet.dart:156-173）→ `_launch`（:180-183）中 `route == null` 仅复位 `_launching` 并 return，`_countdown` 停在 0，黑色全屏层（:343-380）覆盖关闭按钮，页面永久卡死。仅 catalog 中途丢失触发，低成本修法：route==null 时复位 `_countdown = null`。

一句话引用已知项：A1-04（5s 快照写触发提醒重排）、A1-09（分钟口径）、A1-11（新标签 substring 代理对，io_focus_store.dart:77 同款）、A1-13（session insert 非幂等）、A1-17（web settle 不落 journals）、A2-07（430 魔数，departure_config_sheet.dart:250）。

### 「明确不用改」确认清单
- **引擎设计质量高，勿重构**：墙钟差值 × 倍速 + `_fractionalSeconds` 小数余量保留（tick :149-176）；`_advancePomodoro` 有 `guard < 10000` 防死循环（:206）；`pause()` 先 tick 再置位、`resume()` 重置 `_lastWall`，暂停期间零计时误差。
- 恢复语义正确：`suppressAnnouncementsThrough` 不重播已越里程碑（engine:325-334 + controller:233-240）；restore 强制 `isPaused:false` 属 A1-21 已知项。
- `finish()` 的 `_settling/_finished` 双守卫 + catch 后重启 ticker 是对称设计，结算失败可恢复而非崩页；达标通知 `_targetNotified` 恢复时同步，不重发通知。
- `AppLifecycleListener` onHide/onPause 双触发由 `_awayActive` 幂等挡住（controller:477）；`_tick` 的 `(_awayActive && _monitorEnabled)` 早退与 `_onReturn` 结算成对。
- **勿误报**：`DepartureConfigSheet._tags` 在事件回调（`_launch`/`_deleteTag`）里 `ref.watch` —— 已核对 flutter_riverpod consumer.dart:555-566，`watch` 无 build 期断言（仅 `listen` 有），不抛错、行为正确；`ref.listen(select sessionMeters)`（view:243-251）在 build 内条件调用也是 Riverpod 支持的写法。
- 音频：`_enqueue` 串行队列 + catchError + `_lastReportedError` 去重（service:115-128）；Soloud 循环声部 0 音量常驻避免 start/stop 断点（soloud:57-70）；chime 与循环叠加互不干扰。
- ScreenAwake enable/disable 与会话生命周期配对（controller:250-252、:259）。
- 快照每 5s 桶式去重（engine `shouldSaveSnapshot`），`_persistSnapshot` 对 effectiveSeconds<=0 短路。

### 纵向数据流核对结论
controller → `FocusStore.settle` → `SettlementRepository.apply` **单事务**（trek upsert / session insert / journals / photos / encounters / souvenir / streak+lastActiveDate / 清快照，settlement_repository.dart:33-59）→ drift watch 流自动刷新 treksProvider/sessionsProvider/appStateProvider → home 与结算页即时更新。**未发现写库后 provider 不失效的断链**；trek 用 upsert 而非 replaceAll（无 A1-12 问题）。唯一缺口是 A3-focus-07 的 dispose 竞态窗口与 A3-focus-01 的离场计时口径。

---

## 模块三：lib/features/settlement/

### 结构概述
单文件 `_SettlementViewState`（无 controller）：结算结果 `SettlementResult` 由 overlay 参数直入（`SettlementOverlay(result:)`，key=session.id）。首屏按 `moments` 是否为空二选一（今日一页大卡+可折叠统计 / 纯统计卡），下接奇遇明信片、里程碑卡、纪念品翻卡；底部动作：再来一次 / 生成分享海报 / 继续。海报走 `renderSharePosterPng` + 预览 + 保存/分享。

### 发现

**A3-settle-01（P2，口径分裂）** 「有拾光」两套判定不一致：首屏分支用 `result.moments`（settlement_view.dart:95 / :124 else），而 Continue 按钮文案与 goCabin 用 `newlyGeneratedJournals || newlyCapturedPhotos`（:74-76、:313-317）。native store 两者同批产出（narrative_engine.assembleMomentOutputs :246-330 同循环 push 三表）不会分裂；但 Web 内存 store 的 A1-17（settle 不落 journals）场景下会出现「按钮说去拾光袋、页面没有拾光卡」或反之的错位。建议统一以 `moments` 为准。

**A3-settle-02（P2，容错）** `streakDays ?? 5`（:72-73）：A1-16 的 `initial streak=5` 同源问题在结算页复现——appState 流加载瞬间（或异常）会显示 streak=5 的假数据，应回落 0 或等待。

**A3-settle-03（P2，防御缺失）** `_hexColor`（:1450-1454）对 encounter.palette 十六进制串直接 `int.parse(radix:16)`，坏值抛 FormatException 崩整页。当前 palette 来自内置 catalog（可信），一旦内容外置/云端化即踩雷；建议 `tryParse` + 回退色。

### 「明确不用改」确认清单
- **对 SettlementResult 各字段容错到位，勿再加防御**：`moments` 空/null 走 `_StatsCard` 分支（:124-130）；`moment.photo.elevationM?.round() ?? 0`（:1253）、海报 journal 为空回落 null（:234-236）；三处图片均带 `errorBuilder` 兜底（:881-893、:1142-1155、:1339-1350）；`progressPct` clamp(0,100)（:55-59）且 totalMeters<=0 时为 0。
- 入口幂等：结算唯一入口是 controller.finish 成功后 `closeIfContains<FocusSessionOverlay>` + `open(SettlementOverlay)`；`_settling` 守卫防双击；SettlementView key=session.id 防重挂载；`_posterBusy` 防海报生成/保存/分享重入（:219、:264、:287）；`_replay` 先 close 再 open DepartureConfigOverlay 不留栈（:210-216）。
- 海报流程全部 `mounted` 守卫 + finally 复位 busy（:240-249、:281、:305）。
- `_continue` 的 goCabin / openPostcards 分支语义清晰（:313-325）。
- `_DayPageCard`/`_MomentTile` 复用 `TrailMoment` 视图模型（photo+journal 恒配对，trail_moment.dart 双 required），不存在「有照片无手记」的渲染路径。

### 纵向数据流核对结论
`IoFocusStore.settle`（io_focus_store.dart:189-329）纯计算（SettlementEngine）+ 单事务落库后返回同一份 `SettlementResult` 给 UI —— **展示与落库同源，不存在「写库后 provider 未失效」或「UI 数值与 DB 口径不一致」**；`todayMinutes`/`streak` 依赖 drift 流在事务提交后自动刷新。native 路径无断链；口径分裂仅存在于 Web 内存实现（A1-17 / A3-settle-01）。

---

## 附：核对中被否决的疑点（防后人重查）
1. `DepartureConfigSheet` 事件回调内 `ref.watch` 不抛错（riverpod 2.x watch 无 build 断言，consumer.dart:555-566 已核）。
2. `todayMinutesProvider` 每 3.6s 重算无问题（clockProvider 为 `DateTime.now` 非 ticking，仅在 rebuild 时求值）。
3. `engine.sessionMeters()` 含 `baseMetersEarned` 仅旧档快照迁移场景非零，新会话恒 0，无双重叠加。
4. settle 路径 trek 用 upsert（settlement_repository.dart:35），不触发 A1-12。
