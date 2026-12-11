# A3-G5 审查报告：features/explore + onboarding + settings

范围：`lib/features/explore/`（7 文件）、`lib/features/onboarding/`（2 文件）、`lib/features/settings/`（2 文件），共约 5486 行。
方法：只读源码逐文件审查；每模块做 UI → controller/state → provider → store/repository → DB 全链路对账；每条发现先 Read 核实行号再落笔；已知问题引用 A1/A2 编号不重复报告。

---

## 一、模块结构概述

### 1. explore（路线目录 / 地图探索）

- **controller** `controller/explore_controller.dart`：`ExploreState`（不可变瞬态 UI 状态：搜索词、三个筛选枚举、选中路线、视野内路线、focus 请求）+ `ExploreController extends Notifier`（纯状态迁移，无 IO）；`filterRoutes` / `visibleFilteredRoutes` / `mapInteractionAllowed` 为纯函数。
- **入口** `ui/explore_view.dart`：Map-First 首屏，`TrailMap(explore)` + 搜索胶囊 `_SearchCapsule` + 内联气泡 `RouteBubble`；拖图时 `chromeHidden`（Timer 1200ms 复位）。
- **搜索面板** `ui/widgets/explore_search_panel.dart`、**筛选抽屉** `ui/widgets/explore_filter_sheet.dart`（AppSheet，筛选写入 controller）。
- **详情** `ui/route_detail_sheet.dart`（1409 行，全屏 Overlay `RouteDetailOverlay`）：封面大图、指标行、预览地图卡 `_MapCard`、进度卡 `_ProgressCard`、里程碑时间线 `_MilestoneTimeline`、底部 CTA `_BottomCta`。
- **静态数据** `ui/route_cover_credit.dart`：36+ 条 CC 署名映射。
- **数据流（对账）**：routes.json → `catalogProvider`（providers_io.dart:85-90，随 catalogLocale 重建）→ `filterRoutes`（controller 纯函数）→ TrailMap/搜索面板；解锁判定 `RouteAccess.isUnlocked`（shared/route_access.dart:10-19）→ `TrekProgressEngine.isRouteUnlocked`（trek_progress_engine.dart:67-76，free→isPro→unlockedRouteIds 三分支）→ UI 消费 `unlockedRouteIdsProvider`（StreamProvider，providers_io.dart:138-141）+ `appStateProvider.isPro`；出发衔接：`_handleStart` → `FocusStore.selectOrResumeRoute/restartCompletedRoute`（route_detail_sheet.dart:411-424）→ `DepartureConfigOverlay` → focus_session。**全链路无断链**。

### 2. onboarding（首启引导）

- **controller** `controller/onboarding_controller.dart`（29 行）：`complete()` 读 `onboardingSeedProvider.future`，guard 进 `AsyncValue<void>`。
- **入口** `ui/onboarding_flow.dart`：3 页状态机（`_step` 本地 State）+ 点指示器可跳页 + 第 3 页通知权限请求 + 跳过按钮；完成/跳过都走 `_finish()`。
- **挂载点** `app/app_shell.dart:37-38,72`：`appStateProvider.hasSeenOnboarding == false` 时全屏覆盖（含 PopScope 拦截返回）。
- **数据流（对账）**：`OnboardingController.complete()` → `onboardingSeedProvider`（providers_io.dart:292-297，`DemoSeeder.seed(hasSeenOnboarding: true)`；Web 侧 providers_web.dart:249-254 仅内存标记）→ seed 内写 app_state 的 hasSeenOnboarding=true。**重播路径存在断链（见 A3-onboard-01）**。

### 3. settings（设置）

- **controller** `controller/settings_controller.dart`（42 行）：`SettingsActions` 收口全部持久化动作（update/setTheme/replayOnboarding/restorePurchases/resetDemoData/clearAllData），view 只留 `_exporting/_restoring` 瞬态。
- **入口** `ui/settings_view.dart`（1580 行）：设置 Overlay（`SettingsOverlay`），自建 st-* 体系（`_StSection/_StCard/_StRow/_StSwitch/_StStepper/_StSeg/_StThemeCard`）。
- **数据流（对账）**：`settingsProvider`（StreamProvider，providers_io.dart:197-200）→ view 展示；写路径 `_update` → `FocusStore.updateSettings` → `settingsRepository` → drift，流回推刷新。主题即时生效：`appThemeModeProvider`（app.dart:42-47 watch settingsProvider）→ ShadApp.themeMode（app.dart:70-80）+ `DesignTokensScope`（app.dart:103-106）；语言即时生效：app.dart:56-57 watch locale → `locale:` 参数 + builder 内 `AppFonts.applyLocale`（app.dart:102，唯一调用点；build 期写全局静态为已记录 A2-11）。**主链路完整无断链**；弱点仅在导出读内存缓存（A3-settings-01）。

---

## 二、问题发现

### explore

#### A3-explore-01（P2·正确性）出发动作无异常兜底，失败后 CTA 永久 Busy
- 位置：`route_detail_sheet.dart:396-436`（`_handleStart`）。
- 本质原因：`_starting` 是异步重入守卫标志，但 `restartCompletedRoute`（:413）与 `selectOrResumeRoute`（:421）两个 await 无 try/finally；任一抛出（DB 异常、目录重建竞态）时 `setState(_starting=false)` 不会执行，按钮永远 `isBusy: true`（:1368-1370），详情页不可再出发，只能关页重开。
- 同文件对照：settings 的 `_exportJson`（settings_view.dart:535-548）就有 try/finally/finally 复位，写法不一致。
- 改前→改后示意：

```dart
// 改前
setState(() { _starting = true; _limitNotice = null; });
if (isCompleted) {
  await store.restartCompletedRoute(route.id);   // 抛异常 → _starting 卡 true
  ...
}
final result = await store.selectOrResumeRoute(route.id, isPro: isPro);

// 改后
setState(() { _starting = true; _limitNotice = null; });
try {
  if (isCompleted) {
    await store.restartCompletedRoute(route.id);
    if (!mounted) return;
    ref.read(overlayControllerProvider.notifier)
        .open(DepartureConfigOverlay(routeId: route.id));
    return;
  }
  final result = await store.selectOrResumeRoute(route.id, isPro: isPro);
  if (!mounted) return;
  setState(() { _starting = false; _limitNotice = ...; });
  if (!result.ok) return;
  ref.read(overlayControllerProvider.notifier)
      .open(DepartureConfigOverlay(routeId: route.id));
} catch (_) {
  if (mounted) setState(() => _starting = false);
  // 可选：toast 失败提示
} 
```

#### A3-explore-02（P3·防御）进度百分比对 totalMeters==0 无防护，产出 "NaN%"
- 位置：`route_detail_sheet.dart:162-165`：`(walkedMeters / route.totalMeters * 100).clamp(0.0, 100.0)`。Dart 中 `double.nan.clamp` 返回 NaN 本身，`progressPct.toStringAsFixed(1)`（:967）渲染为 "NaN%"。当前 36 条路线 totalMeters 均大于 0（数据约束，待核实 routes.json 是否有 schema 校验），属防御缺口而非现行 bug。

#### A3-explore-03（P3·交互）气泡锚点不随选中切换重置，新气泡先落在旧标记位置
- 位置：`explore_view.dart:44`（`_bubbleAnchor`）、`:186-197`（气泡用 `_bubbleAnchor ?? 默认位` 渲染）。
- 本质原因：`_bubbleAnchor` 只在地图投影回调 `_handleAnchor`（:231-234，trail_map.dart:1223 触发）里更新；`controller.selectRoute` 选中另一条路线时不清空旧锚点，切换后的第一帧起，新路线气泡渲染在上一个路线标记的屏幕位置，直到地图下一次投影回报。`clearSelection` 同样不清（:192-194）。

#### A3-explore-04（P3·a11y/一致性）搜索胶囊两处 GestureDetector 无 Semantics，违背本仓库自身规范
- 位置：`explore_view.dart:324`（搜索区）、`:355`（筛选区）；同模块 `route_bubble.dart:30-33` 的 onTap 也无 Semantics 包裹。
- 对照：本仓库其它交互（`_OptionChip`、`_RoundBackButton`、`_MilestoneRow`、settings 全部自建控件）都显式加了 `Semantics(button: true, label:)` + 键盘 Focus 回车；探索页这几个入口键盘/读屏不可达，且无 `AppPressable`（A2-02 已记录通用缺失，此处是 explore 内的具体落点）。

#### A3-explore-05（P3·降级静默）settings/treks 加载瞬间以 defaults 空集渲染
- 位置：`explore_view.dart:63-66`：`ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults()`、`treksProvider ... ?? const <Trek>[]`。首帧/流未就绪时地图用默认主题渲染、已完成虚线集为空，流到达后闪变一次。与 route_detail_sheet.dart:95-98 同款写法。规模小、一次重建，列为观察不强制改。

### onboarding

#### A3-onboard-01（P0·正确性）重播引导必然死锁在引导页：hasSeenOnboarding 永远写不回 true
- 位置：`onboarding_controller.dart:20-28`（`complete()`）+ `data/providers_io.dart:292-297` + `app_shell.dart:37-38,72`。
- 本质原因：完成引导的副作用被建模成**缓存型 `FutureProvider`**，而「完成引导」是可重复发生的事件。首次启动 complete() 触发 seed 并缓存结果；此后用户在设置页重播（settings_view.dart:551-554 → `setHasSeenOnboarding(false)`）再走完引导时，`ref.read(onboardingSeedProvider.future)`（onboarding_controller.dart:26）只返回**已缓存的旧 future，不重新执行**。而 IO 平台上 `hasSeenOnboarding=true` 的唯一写入者是 seed 本身（providers_io.dart:296 传参，demo_seeder.dart:470 落库）——重播完成后无人写回 → `hasSeenOnboarding` 恒为 false → `AppShell` 永久渲染 `OnboardingFlow` 全屏覆盖（app_shell.dart:72），且 PopScope `canPop:false`（:41）连返回都拦死，应用不可用。Web 侧同理（providers_web.dart:249-254 的 `markOnboardingComplete` 也不会再次执行）。另：若首次完成时 seed 抛错，FutureProvider 缓存的是错误，重试每次读到同一失败 future，错误态同样不可恢复（onboarding_flow.dart:205-214 只展示错误）。
- 改前→改后示意：

```dart
// 改前（onboarding_controller.dart:25-27）
state = await AsyncValue.guard(
  () => ref.read(onboardingSeedProvider.future),   // 二次调用只拿缓存
);

// 改后（完成动作改为显式幂等写库；seed 与「看过引导」解耦）
state = await AsyncValue.guard(() async {
  final FocusStore store = ref.read(focusStoreProvider);
  await store.setHasSeenOnboarding(true);          // 可重复调用，幂等
  // 首启 seed 需另立「仅首启」判定（如 appState 尚无数据时）执行，
  // 不能靠「引导完成」事件驱动，否则重播会触发 A1-01 的清库
});
```
- 关联：修复时**不要**简单改成 `ref.refresh(onboardingSeedProvider.future)`——那会让每次重播都触发 A1-01 的全表清库。

#### A3-onboard-02（P2·正确性）通知权限请求结果被丢弃，拒绝也显示「已开启 ✓」
- 位置：`onboarding_flow.dart:63-72`（`_requestNotificationPermission`）：`await ref.read(...).request();` 返回的 `NotificationPermissionStatus`（granted/denied/unsupported，notification_permission.dart:6-10）被丢弃，随后无条件 `_notifyRequested = true`；`_ReadyCard` 据此把按钮置灰并显示 `onboardingNotifyEnabled` + 「✓」（:538、:560-575）。用户拒绝系统弹窗后，引导页仍宣称通知已开启。正确参照是 settings_view.dart:211-224（按 status 分支落 `scheduleEnabled`）。
- 改法：接收 status，仅 granted 时置 `_notifyRequested`，denied/unsupported 显示「未开启，可稍后在设置中开启」文案。

#### A3-onboard-03（P2·安全/危险操作）设置页「重播引导」无确认，且与 seed 清库风险叠加
- 位置：`settings_view.dart:551-554`（`_replayOnboarding`：直接 `_close()` + `replayOnboarding()`）、入口 `:348-355`（`_StAction` 无确认）。
- 本质原因：重播会把 `hasSeenOnboarding` 置 false 并立即把用户扔回不可跳过的引导层；同一列表里 `_resetDemo`/`_clearAll` 都有 `showAppConfirm`（:569-594），唯独这个同样具有「打断使用 + 潜在清库」后果的入口没有确认。当前因 A3-onboard-01 反而没触发清库；一旦 01 按「refresh 重播 seed」的方式修复，这里就会变成无提示清空全部数据的一键入口。UI 层应先补确认对话框，并把「完成后将重置演示数据」写进确认文案（与 A1-01 根因修复联动）。

#### A3-onboard-04（P3·i18n）失败文案直拼原始异常对象
- 位置：`onboarding_flow.dart:208`：`l10n.onboardingInitFailed('${completion.error}')` 把底层异常的 `toString()` 直接暴露给用户（可能含 DB 路径、SQL 细节）。建议改用错误码/简短描述，原文仅进日志。

### settings

#### A3-settings-01（P1·数据完整性）JSON 导出不含日程（planItems），且全部读内存缓存、未就绪时静默导出空集
- 位置：`settings_view.dart:486-532`（`_exportJson` 的 payload 组装）。
- 本质原因（两点）：
  1. payload 覆盖 settings/appState/focusTags/treks/sessions/journals/photos/encounters/souvenirs/unlockedRoutes，但**没有 `planItemsProvider`**（providers_io.dart:259-261，`FocusStore.watchPlanItems` 是完整的数据面，含单次覆盖 override）。用户做了课表提醒（SCHEDULE 区，settings_view.dart:187-230 就是入口）后导出备份，日程数据全部丢失——导出的定位是「数据带走的唯一出口」（无导入功能，shareText 单向）。
  2. 所有集合用 `ref.read(xxxProvider).valueOrNull ?? const []` 读**内存缓存**：任一流尚未加载（冷启动直达设置页、或清库后立即导出）时导出的是空数组且无任何提示，用户拿到的是看似成功的坏备份。
- 改法：导出改为 await 各 provider 的 `.future`（StreamProvider 用 `ref.read(provider.future)` 首帧值）或直接走 store 权威读取；payload 增加 `'planItems': ...`。

#### A3-settings-02（P2·通知设置）开启「日程提醒」被拒后开关静默落回 false，无任何解释
- 位置：`settings_view.dart:203-225`：权限请求返回 denied 时 `_update(scheduleEnabled: false)`（:218-224），开关视觉上从开→关、无 toast、无「去系统设置」引导。用户视角是「开关坏了」。对比探索页 CTA 至少有 `_limitNotice` 行内提示的做法。建议：denied 时 toast + 提示去系统设置；unsupported（桌面/测试）时同样需要提示而非静默。

#### A3-settings-03（P3·时间显示）同步时间标签无日期，跨天显示误导
- 位置：`settings_view.dart:407-412`（`_timeLabel` 仅输出 `HH:mm`）+ `:61-66`（消费处）。`lastSyncedAt` 是昨天的时间也会显示成「14:30」，配合 `settingsAccountJustNow`/相对语义，用户无法区分「刚刚」与「昨天」。应加日期或相对时间（x 分钟前/昨天）。

#### A3-settings-04（P3·分层观察）RouteDetailSheet 直调 FocusStore，绕过本 feature 的 controller
- 位置：`route_detail_sheet.dart:411`、`:421`（`ref.read(focusStoreProvider)` 后直接 `selectOrResumeRoute/restartCompletedRoute`），explore 模块明明已有 `ExploreController` 承载状态迁移。
- 性质：FocusStore 是 domain service 门面（focus_store.dart:49-52 注释明确「控制器只依赖本接口」），不是 DB/repository，**不构成「UI 直连 DB」级越界**；但与 settings 已收敛到 `SettingsActions`（settings_controller.dart:7-10 注释「把 FocusStore 调用从 view 中收口」）的模式不一致，出发动作（含 A3-explore-01 的 busy 守卫）应下沉到 controller/actions 才可单测。

---

## 三、纵向数据流核对结论（全链路对账）

| 链路 | UI | controller/state | provider | store/repository | DB | 结论 |
|---|---|---|---|---|---|---|
| 路线目录 | explore_view / search_panel / filter_sheet | `ExploreState`（纯瞬态） | `catalogProvider`（asset，随 locale 重建） | `catalogRepository.load` | 只读 routes.json | ✅ 无断链；筛选/搜索全走纯函数，可单测 |
| 解锁判定 | detail `_BottomCta`/`_MapCard` | 无（build 期求值） | `unlockedRouteIdsProvider`(Stream) + `appStateProvider.isPro` | `UnlockRepository.watchUnlockedRouteIds` | unlocked_routes 表 | ✅ free→isPro→id 三分支与引擎一致；语义三分裂即 A1-05，不重报 |
| 出发衔接 | detail `_handleStart` | ❌ 未过 controller | — | `FocusStore.selectOrResumeRoute/restartCompletedRoute` | treks 表 | ⚠️ 链路通但直连 store（A3-explore-04）+ 无异常兜底（A3-explore-01） |
| 引导完成 | onboarding_flow | `OnboardingController` | `onboardingSeedProvider`（缓存 FutureProvider） | `DemoSeeder.seed` | app_state 等全表 | ❌ 重播路径断链，P0（A3-onboard-01） |
| 主题/语言 | settings_view | `SettingsActions` | `settingsProvider`(Stream) | `settingsRepository` | settings 表 | ✅ 单一来源 app.dart 即时生效；applyLocale 调用点唯一（A2-11 引用） |
| 危险操作 | settings_view | `SettingsActions` | — | `FocusStore.resetDemoData/clearAllData` | 全表 | ✅ 均有确认；cozy 五个非流 provider 手动 invalidate（settings_controller.dart:34-41），其余靠流回推，闭合 |

---

## 四、「明确不用改」确认清单

1. **`filterRoutes` / `visibleFilteredRoutes` / `mapInteractionAllowed` 纯函数设计**（explore_controller.dart:233-296）：筛选逻辑零副作用、可单测、与 Web `filteredRoutes` 对齐，不要把它们搬回 Widget。
2. **`RouteAccess` 抽象**（shared/route_access.dart）：解锁判定与既有 trek 选择（先 active/paused 后 finished 的优先级，:22-34）在 UI 间共享单点，语义正确，勿在 UI 里重写。
3. **地图交互互斥**：`mapInteractionAllowed(tabActive, overlayEmpty)` + `TrailMap(active:)` 保证同屏单实例可交互，overlay 打开时地图自动冻结，机制干净。
4. **探索页 36 条路线的规模下的 O(n·m) `visibleRouteIds.contains`**（explore_controller.dart:287）：n=36，不需要建 Set 索引，改了反而添复杂度。
5. **详情页头部 `InvertedImage(cacheWidth: 1080)` / 列表缩略图 `cacheWidth: 160`**（route_detail_sheet.dart:521、explore_search_panel.dart:278）：解码尺寸有界，大图加载无内存隐患。
6. **里程碑「已到达/下一个」判定**（route_detail_sheet.dart:1033-1039、:1060）：`km*1000-1` 的浮点容差处理是有意为之，勿“修”成严格比较。
7. **`_difficultyLabel` 的 `(difficulty-1).clamp(0,4)`**（route_detail_sheet.dart:1383-1393）：越界防御已内建。
8. **onboarding 恒定深色配色**（onboarding_flow.dart:25-26 硬编码 `_bg/_fg`）：引导页不随主题变化是设计意图，勿接 DesignTokens。
9. **引导 `hasSeenOnboarding` 仅在完成时写入、中断/杀进程自然回到引导**（app_shell.dart:37-38）：`_step/_notifyRequested` 是 State 内存态，重播时组件整体重建、无状态残留——中断语义目前是正确的（问题只在 A3-onboard-01 的完成路径）。
10. **settings 的 `_StSeg` 用 Map 字面量保序**（settings_view.dart:146-151，10/20/60/关闭顺序即展示顺序）：LinkedHashMap 字面量保插入序，勿改成按 key 排序。
11. **`clearAllData` 后手动 invalidate 的正是五个非流式 cozy provider**（settings_controller.dart:36-40），其余全走 drift 流回推，invalidate 集合是精确的，不要“补齐”成全量 invalidate。
12. **云同步连接侧无确认 + 假账号 `walker@focustrail.app`**（settings_view.dart:473-479）：DEMO ONLY 明示（danger 区 meta 标注），断开侧反而有确认（:456-463），方向正确。
13. **`displayNickname` 空串回落默认名**（core/l10n/app_locale.dart:76-79）保证 `_StProfile` 的 `nickname.characters.first`（settings_view.dart:714）不会对空串抛错。
14. **危险操作确认框 destructive 语义**：`_clearAll` 传 `destructive: true`、`_resetDemo` 用普通确认（settings_view.dart:571-576、:584-590），与文案严重度匹配。
15. **`routeCoverCredits` 缺某路线时署名区整段不渲染**（route_detail_sheet.dart:314-326 的 `if (credit != null)`）：新增路线忘补署名不会崩，是安全的缺省。

---

## 五、已知问题引用（本批遇到、不重复报告）

- A1-01（seed 全表清空）：A3-onboard-01/03 的根因上下文。
- A1-05（unlocked_routes 语义三分裂）：settings 恢复购买 toast 引用。
- A1-09（分钟口径）：`kMetersPerFocusMinute`（route_detail_sheet.dart:221、:649）引用。
- A1-11（substring）：`_formatKm`（route_detail_sheet.dart:1380）引用。
- A2-02（缺 AppPressable）：explore 手势控件缺按压契约（A3-explore-04 是其 explore 落点 + Semantics 缺失）。
- A2-11（AppFonts.applyLocale build 期写全局静态）：唯一调用点确认为 app.dart:102。
