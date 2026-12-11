# A3 批次子批 4：cozyroom / store 模块审查

范围：`lib/features/cozyroom/`（20 文件 5651 行）、`lib/features/store/`（2 文件 556 行）。方法：逐文件只读细读，UI → controller/state → provider → store（drift_cozy_room_store / web_memory_cozy_room_store / io_focus_store / web_focus_store）→ DB 全链路对账，交叉比对 IO/Web 双实现与全仓调用点（grep 验证），已知问题只引用编号不重报。

---

## 一、cozyroom 模块

### 1.1 模块结构概述

- **入口**：`ui/cozy_room_base_view.dart`（基地 Tab，623 行）：`CozyRoomBaseView` 按 `controller == null` 分为 `_ProviderCozyRoomBaseView`（Riverpod 装配，initState 自建 `CozyRoomController` 并 `ref.listen` 换绑 store）与 `_BoundCozyRoomBaseView`（测试/预览注入）。场景 `scene/iso_room_canvas.dart`（607 行，Ticker 驱动 CustomPaint + 语义热区 + 手势命中）。覆盖层：衣柜 `wardrobe_view.dart`、收集品 `collectibles_view.dart`、日记 `diary_view.dart`、宝箱奖励 `chest_reward_view.dart`，由 `app/overlay_host.dart:103-110` 分发。
- **控制器**：`controller/cozy_room_controller.dart`（278 行，ChangeNotifier）：watch profile/furniture 双流，构建模式、选中、反馈文案、相机信号。
- **状态/规则**：`domain/services/cozy_room_rules.dart` 纯规则（金币常量、daily/chest/unlock/move/diary），`domain/services/cozy_room_store.dart` 接口，双实现 `data/store/drift_cozy_room_store.dart`（IO，事务）/ `web_memory_cozy_room_store.dart`（Web，`_serial` 串行队列）。Provider：`providers_io.dart:97-117` / `providers_web.dart:44-61`（cozyRoomStoreProvider + 4 个 StreamProvider）。种子：`data/seed/cozy_room_seeder.dart`。

### 1.2 问题发现

#### A3-cozy-01（P1）金币收支闭环断裂：earn 侧（每日奖励 / 开宝箱）无任何生产调用点，宝箱奖励页不可达

- 全仓 grep 证实：`claimDailyBonus` / `openChest` 的调用点只有两处 store 实现、规则定义与 `test/features/cozyroom/` 的 4 个测试文件；生产代码零调用。
- `CozyChestRewardOverlay` 仅在 `core/overlay/overlay_controller.dart:148-149`（定义）与 `app/overlay_host.dart:109-110`（渲染分支）出现，没有任何 `open(...)` 调用 → `ui/chest_reward_view.dart`（108 行）整体不可达。
- `sprite_catalog.dart:81` 的 `chest` 贴图随包加载、常驻内存，但全仓无 `sprites.chest` 绘制调用（渲染器只画 stage/家具/角色）。
- 后果：`cozy_room_rules.dart:7-8` 的收支体系里，coins 唯一的入口是 seed 默认 2400（`cozy_profiles.dart:6`），出口是 unlockCollectible 扣款（收集品总价 300+450+600+400+750=2100，`cozy_collectible_catalog.dart:11-15`）。`unopenedChests` 恒为 3 永不消耗，`+200/日`、`+350/箱` 全部死路径。
- 本质原因：Web 版的「每日奖励 + 宝箱」交互移植时只搬了规则层与存储层，UI 入口（每日签到按钮、点击宝箱的交互）没有接上，`CozyChestRewardOverlay` 成了只有出口没有入口的死分支。
- 改前 → 改后示意（最小接线）：在基地 HUD/菜单增加入口并接入 `overlayAPI`：
  ```dart
  // 改前：无任何调用
  // 改后（cozy_room_base_view.dart）：
  Future<void> _openChest() async {
    final CozyReward? reward = await ref.read(cozyRoomStoreProvider).openChest();
    if (!mounted || reward == null) return;
    widget.overlayAPI?.openPage(CozyChestRewardOverlay(reward: reward));
  }
  ```
  同时把 `claimDailyBonus(today: <localDate>)` 挂到每日首次进入基地的钩子；若产品决定砍掉该玩法，则删除 `chest_reward_view.dart`、`CozyChestRewardOverlay`、`openChest/claimDailyBonus` 接口与 chest 贴图加载，避免死代码长期滞留。

#### A3-cozy-02（P1）角色 idle 浮动动画永久冻结 + 场景每帧空转 setState

- `scene/iso_room_canvas.dart:75` 声明 `CozyRoomSpritePack? _sprites;`，全文件只读不写（grep 核实：仅 :75/:115/:169/:180/:222 出现）。
- `_onTick`（:114-119）的守卫 `if (!_reduceMotion && widget.active && _sprites != null)` 因此**永假** → `_idleElapsed` 恒为 `Duration.zero` → `CozyRoomMotion.idlePhase(0)` 恒 0 → `iso_character_renderer.dart:18` 的 `idleBob` 抬升恒 0，角色呼吸浮动动画完全静止。
- 同时 ticker 仍在跑（build :157-159 会 start），每帧 `setState` 重建 LayoutBuilder/语义节点/painter，画面却无任何变化，属纯性能浪费（CustomPaint 靠 shouldRepaint 字段比较避掉了重绘，但语义子树整棵重建）。
- 本质原因：FutureBuilder 改造时漏了 `snapshot` 完成回调里 `setState(() => _sprites = snapshot.data)`，`_idleElapsed` 的生效条件引用了一个永远为 null 的缓存字段。
- 改前 → 改后：
  ```dart
  // 改前（iso_room_canvas.dart:222）
  final CozyRoomSpritePack sprites = _sprites ?? snapshot.data!;
  // 改后：在 FutureBuilder 内完成赋值，保证 _idleElapsed 生效
  if (_sprites == null && snapshot.hasData) {
    _sprites = snapshot.data;            // 触发下一次 _onTick 开始累计
  }
  final CozyRoomSpritePack sprites = _sprites!;
  ```
  （或在 `_onTick` 改用 `snapshot` 已完成状态判断，总之保证有 sprite 后 `_idleElapsed` 开始累计。）

#### A3-cozy-03（P2）反馈气泡/弹跳的清除只挂在手势路径，Semantics/键盘激活路径永不复位

- `_scheduleClearFeedback`（`iso_room_canvas.dart:435-438`，Timer 1200ms）只在 `_handleTap`（:469）与 `onScaleStart`（:308）两处调度。
- 读屏/键盘路径：`_sceneSemantics` 的 `ActivateIntent`（:422-428）→ `_activateFurniture`（:440-446）→ `controller.tapFurniture` 设置 `_feedbackLabel/_animatingTargetId`，**不调度清除 Timer** → 气泡与家具高亮/弹跳进度常驻，直到用户下一次触摸手势。辅助功能用户会看到永久停留的反馈气泡。
- 修法：把清除调度收进 `controller.feedback()`（控制器内 `Timer`），或在 `_activateFurniture` 里同样调用 `_scheduleClearFeedback`。

#### A3-cozy-04（P3）`normalizeDiary` 硬编码 mood:'开心'，是误导性死字段

- `domain/services/cozy_room_rules.dart:99`：draft 固定 `mood: '开心'`；而两个 store 的 `saveDiary` 均使用调用方传入的 `mood` 参数（`drift_cozy_room_store.dart:230/254`、`web_memory_cozy_room_store.dart:220/234`），draft.mood 从未被消费。用户在编辑器选的心情（`diary_view.dart:644` `_editorMood`）实际生效，但若后人"统一"改用 `draft.mood` 会静默吞掉用户选择。建议删除该字段或改名注释清楚。

#### A3-cozy-05（P3）IO/Web profile 默认值漂移：seedVersion

- DB 列默认 `seedVersion` = 0（`data/database/tables/cozy_profiles.dart:13`），领域模型 `CozyProfile` 默认 1（`domain/models/cozy_profile.dart:11`），Web 内存 store 初始即 `seedVersion: cozySeedVersion`（=1，`web_memory_cozy_room_store.dart:26`）。当前靠 `cozy_room_seeder.dart:98-102` 显式写 1 掩盖；同一常量在三处取不同默认值，新增 seed 逻辑时容易踩坑。其余字段（coins 2400、chests 3、outfit id）三处一致，已核对。

#### A3-cozy-06（P2·死代码）`widgets/cozy_room_hud.dart` 整文件未使用

- `CozyRoomHudButton`（:5）/ `CozyCoinBadge`（:65）全仓零引用；基地页头/按钮实际用 `AppIconButton`/`AppButton`。文件 87 行纯死代码，且自带硬编码浅色（`0xF7FFFFFF`、`0xFFFBBF24`），与 A2-01/A2-12 同源——将来若"复用"会同时踩暗色模式坑。建议删除或明确归属。

#### A3-cozy-07（P3·性能）Web store `_emit()` 每次写操作向 4 条流全量广播（IO/Web 行为漂移）

- `web_memory_cozy_room_store.dart:42-47`：任何一次写（如 `toggleFurnitureActive`、`flipFurniture`）都会同时向 profile / furniture / unlocked / diary 四条流各发一条事件；`CozyRoomController` 对两条流各 `_notify()`，无关 provider（cozyProfileProvider 等）也会重建。IO 实现走 drift 表级 watch，只发受影响的表。非正确性问题，但两平台事件粒度不一致，排查"为什么改家具时 profile 也刷"时会困惑。建议 Web 侧按域拆分 emit。

#### A3-cozy-08（P3）衣柜预览 painter 的 shouldRepaint 依赖未实现 `==` 的 CozyProfile

- `wardrobe_view.dart:291-292`：`oldDelegate.profile != profile` 是引用比较，`CozyProfile` 未实现 `==`（`cozy_profile.dart` 无 operator/equals）。任何无关 profile 流 emission（含家具操作引发的重建）都会触发 220px CustomPaint 重绘。低危；要么给 `CozyProfile` 实现 `==`，要么 painter 只收 `hatId/hairId/topColorId/bottomColorId` 四个字段。

#### A3-cozy-09（P3·待核实）家具激活后的 240ms 延迟开面板无去重

- `cozy_room_base_view.dart:518-529` `_handleFurnitureActivated`：`await Future.delayed(240ms)` 后 `openPage`。快速连点同一家具会产生两个延迟 Future、两次 `openPage(同一 overlay)`；若 OverlayAPI 对同类型 overlay 是替换语义则无害，若是叠加 push 则会双开（**待核实** `overlayAPIProvider.openPage` 的幂等语义）。

### 1.3 纵向数据流核对结论

- 链路 `UI → CozyRoomController（watch store 双流）→ CozyRoomStore 接口 → drift/web 双实现 → DB/内存`，逐方法对账：move/flip/toggle、updateOutfit、diary CRUD、unlockCollectible、claim/openChest 全部经由 store 接口，**UI 层无任何直连 drift/repository 的越界**（wardrobe_view.dart:202、collectibles_view.dart:599、diary_view.dart:639/682 都是 `ref.read(cozyRoomStoreProvider)`）。
- 金币写点全集：`claimDailyBonus`（drift :63-74 / web :107-115）、`openChest`（drift :77-101 / web :118-131）、`unlockCollectible`（drift :104-127 / web :134-149）。三处均为单事务（drift `db.transaction`，web `_serial` 队列），读-算-写在同一临界区内，**不存在金币双花路径**（金币校验散置两处属 A1-18，不再展开）。
- 衣柜/收集品展示与库状态同步：wardrobe 与 collectibles 都 watch 同一 `cozyProfileProvider` / `cozyUnlockedCollectibleIdsProvider`，scene 角色经 controller 的同一 profile 流，解锁后房间与面板自动一致，未发现失步。
- IO/Web 双实现漂移点（本批新增）：A3-cozy-05（seedVersion 默认值）、A3-cozy-07（emit 粒度）；其余方法行为（返回值语义、prize 选取顺序=目录顺序首个未解锁、coins/chests 数值）已逐一比对一致。
- 结论：分层与原子性是本模块最强项；最弱的是"有引擎没方向盘"——earn 侧整条链路（A3-cozy-01）和 idle 动画（A3-cozy-02）两处 P1。

### 1.4 明确不用改清单（勿误重构）

1. `CozyRoomController._watchStore`（cozy_room_controller.dart:65-86）：流订阅 onError 降级为 feedback 文案、`attachStore` 换绑前先 cancel、`dispose` 置 `_disposed` 防 dispose 后 notify（:268-270）——竞态处理正确。
2. `moveSelected/flipSelected/_toggleLamp`（:155-238）：store 模式只在持久化成功后给正反馈、失败路径 `cozyFeedbackActionFailed`；store==null 时才本地改内存，双模式分支清晰。
3. `drift_cozy_room_store.dart` 的 `openChest`/`unlockCollectible`（:77-127）：事务内先读 profile+unlocked 再写，`insertOrIgnore`（:96）防重复插入，`_writeProfile` 全字段回写与 `_profile()` 映射字段一一对应（:284-327），勿改成局部 update。
4. `web_memory_cozy_room_store.dart` 的 `_serial`（:36-40）：错误被吞进队列续跑（onError 空处理）是刻意设计，保证后续操作不被前一个失败卡死，勿"修复"为透传。
5. `iso_room_canvas.dart` 的命中检测顺序（:463-526）：elevated 前后景夹角色 → 建模式空地移动 → 地面层，与绘制层序（`iso_furniture_renderer.dart:42-120` 的 depth 排序 + 角色插入点）一致，热区与视觉层序对齐，勿单独调整某一侧。
6. `CozyRoomSpriteLoader`（sprite_catalog.dart:105-187）：成功包缓存/失败 Future 不缓存支持重试、图片尺寸校验后 dispose、`dispose()` 异步安全释放——资源管理无泄漏。
7. `_sceneL10n/_baseL10n/_panelL10n` 的 zh 回落模式（三处一致）：为 golden/测试无 Localizations 宿主设计，是既定约定。
8. `base_collection_panel.dart` 的 `_recentCardHeight` 公式（:402-405，注释 P5-5）：列表高度与卡片高度必须同公式，勿只改一处。
9. `collectibles_view.dart:63-71` 的 loading/failed 聚合判定（needsTrail 条件参与）：谨慎且正确；`_CollectibleDetailSheetState._unlock`（:593-638）有 busy 防重入 + 全结果枚举 + try/catch，是本模块异步动作的范本（对比 A3-store-01）。
10. `diary_view.dart` 的 `_allMoods='all'` 哨兵 + `cozyMoodLabel` 映射（:45-64）、`buildCozyDiaryFeed` 无效日期稳定排尾（cozy_diary_feed.dart:79-86）——设计注释明确，勿改成展示串过滤。

---

## 二、store 模块

### 2.1 模块结构概述

- `ui/store_view.dart`（526 行）：`StoreView`（ConsumerStatefulWidget）订阅 catalog/appState/unlockedRouteIds 三 provider，渲染 Pro 卡（`_ProCard` + 年/月计费切换）、付费路线行（`_PaidRouteRow`）、免费路线列表；右上「恢复购买」入口。
- `controller/store_controller.dart`（30 行）：`StoreActions` 薄转发层——unlockRoute / activateProDemo / restorePurchases 三个方法直接透传 `focusStoreProvider`。底层：`io_focus_store.dart:416-427` / `web_focus_store.dart:472-485`。

### 2.2 问题发现

#### A3-store-01（P1）三个购买动作全部缺失错误边界与防重入：异常无提示、连点重复写库

- `store_view.dart:184-205`：`_unlockRoute` / `_activatePro` / `_restore` 三个 async 回调都直接 `await` 后弹成功 toast，**无 try/catch、无 busy 状态、无按钮禁用**。任何 store 异常（IO DB 错误、web 逻辑错误）会变成未处理异步异常，用户无感知且无失败路径。
- 对照组：`settings_view.dart:556-566` 的 `_restorePurchases` 有完整 `try/catch + _restoring busy + failed toast`——同一动作在两处入口质量不一致，store 这份是缺失方。
- 连点风险：`_PaidRouteRow` 的「¥x」按钮（store_view.dart:495-520）与「PRO 专享」按钮（:473-493）都是裸 GestureDetector，无 disabled/busy；快速双击 → 并发两次 `unlockRoute`（web `add` 幂等无碍，IO `addRouteIds` 依赖主键去重，`unlock_repository.dart` 的 insert 语义需复核）；更糟的是并发触发 `_activatePro` 会执行 `replaceRouteIds(allRouteIds)`（`io_focus_store.dart:422`，破坏性**整表替换**），若此时另一端刚做过单路线解锁会被静默覆盖回全量。
- 本质原因：`StoreActions`（store_controller.dart:19-29）只是零逻辑透传，事务性/幂等/错误边界没有任何一层负责，view 又假设 store 调用「不抛、不重」。
- 改前 → 改后示意：
  ```dart
  // 改前（store_view.dart:184-191）
  Future<void> _unlockRoute(Route route) async {
    await _actions.unlockRoute(route.id);
    if (mounted) { _showToast(...成功...); }
  }
  // 改后：busy + try/catch（对齐 settings_view.dart:556-566）
  final Set<String> _busy = {};
  Future<void> _unlockRoute(Route route) async {
    if (_busy.contains(route.id)) return;
    setState(() => _busy.add(route.id));
    try {
      await _actions.unlockRoute(route.id);
      if (mounted) _showToast(...成功...);
    } catch (_) {
      if (mounted) _showToast(AppLocalizations.of(context).storeUnlockFailed, destructive: true);
    } finally {
      if (mounted) setState(() => _busy.remove(route.id));
    }
  }
  ```

#### A3-store-02（P2）restorePurchases 用「当前已解锁路线总数」冒充「恢复的购买数」，UI 数字误导

- 数据源：`io_focus_store.dart:426-427` 返回 `unlocked_routes` 行数；`web_focus_store.dart:485` 返回内存 set 大小。该集合里混着：activateProDemo 写入的全部免费路线（A1-05）、单路线解锁、Pro 全解锁——没有"真实购买账本"。
- UI：`store_view.dart:200-205` → `app_zh.arb:710`「已恢复本地与商店权益（共 {count} 条已解锁路线）」。免费路线 3 条 + 付费若干，普通用户点「恢复购买」会看到把免费内容也算进来的虚高数字；A1-05 场景下 count 可达 33，用户无从判断是"恢复成功 33 项"还是异常状态。
- 本质原因：`FocusStore.restorePurchases` 的接口契约（`focus_store.dart:137-138` 注释自己承认是 Demo）与 UI 文案语义（"恢复…权益"）不匹配；UI 层没有对 count=0 / 全免费 / isPro 三种情况做区分呈现。修复方向：文案改为「当前已解锁 N 条路线」或接口返回结构化结果（pro: bool, purchasedIds: [...]）。

#### A3-store-03（P2）价格展示硬编码：`¥0` 兜底可点击解锁，年/月价格锁死在 ARB 文案

- `store_view.dart:511`：`'¥${route.priceYuan ?? 0}'`——`priceYuan` 为 null 的非 free 路线会展示「¥0」购买按钮且可点击解锁（解锁本身也不校验价格，`web_focus_store.dart:472-475` 来者不拒）。null 应显示占位/禁用，而不是 0 元。
- 年/月订阅价完全硬编码于 ARB：`app_zh.arb:716`「年付 · 首年 ¥45」、:718「月付 · ¥18/月」。货币符号、金额与 `Route.priceYuan` 数据模型完全脱钩：调价要改文案、无法按市场/语言切币种，且与单路线价格（来自数据）出现两套定价来源。
- 建议统一：订阅价进常量/catalog 数据层，UI 只做格式化；`priceYuan == null` 的付费路线渲染为「敬请期待」态。

#### A3-store-04（P3）`_annual` 计费周期切换纯装饰，激活逻辑完全忽略

- `store_view.dart:32`（状态）、:83（切换回调）、:297-315（年/月双卡选中态）——唯一消费者是 UI 选中样式；`_activatePro`（:193-198）与 `activateProDemo` 全链路都不接收周期参数。年付/月付激活后权益完全相同。仅 `storeStartTrial`（arb:721）含「Demo 演示」字样，月付卡上无任何标注，对真实上架是隐患，对 Demo 是可接受但要留痕的简化。

### 2.3 纵向数据流核对结论

- 链路 `StoreView → StoreActions → FocusStore（接口）→ io/web_focus_store → unlocked_routes / 内存 set`，逐方法对账无断链：unlockRoute 的展示态统一走 `RouteAccess.isUnlocked`（store_view.dart:101-105 → shared/route_access.dart:10 → TrekProgressEngine），view 不直连 repository。
- Pro 展示逻辑：`isPro` 来自 `appStateProvider`（:42）——A1-05 的三分裂在此处的表现是「激活即 isPro=true + 免费路线也进 unlocked_routes」，导致 A3-store-02 的计数虚高；`isPro` 状态本身在 Pro 卡（:321-324）的禁用/文案切换是自洽的。
- 与 A1-05 关系确认：本模块的 `_activatePro(catalog)`（store_controller.dart:22-26）把**包括免费路线在内**的全量 routeIds 传入，双实现都照单全收——A1-05 已记录，此处仅确认 UI 端是始作俑者之一，不另立编号。

### 2.4 明确不用改清单（勿误重构）

1. `StoreActions` 的存在本身（store_controller.dart:10-12）：view 只依赖动作集合而非直连 focusStoreProvider，分层正确——需要增强的是它的职责（错误/幂等），不是删掉它。
2. `RouteAccess.isUnlocked` 统一判定（store_view.dart:101）：三处付费解锁语义收敛到一个引擎，勿在 view 里内联 `isPro || unlockedIds.contains` 重写。
3. `_ProCard` 的 isPro 禁用态（store_view.dart:321-324：onTap null + Opacity 0.6 + 「已激活」文案切换）——自洽、无障碍可达。
4. `FullscreenPage` 的 `trailing` 恢复购买入口（:62-75）：入口收敛在页头一处，与设置页入口（settings_view.dart:340-347）并存是刻意设计，勿合并成单入口。
5. 免费/付费路线分组渲染（:51-56 的 priceType 过滤 + :138-175 的分格容器）：数据分组先行再渲染，勿改成单列表内联条件分支。
6. catalog==null 时全局 spinner（:44-49）：与 collectibles/diary 的 loading 聚合风格一致。

---

## 三、批内汇总

- P0：无（金币写点三处全部单事务，无双花；本批未发现正确性级数据损坏）。
- P1：A3-cozy-01（金币 earn 侧全链路无入口，宝箱奖励页不可达）、A3-cozy-02（idle 动画因 `_sprites` 永不赋值而冻结）、A3-store-01（购买三动作无错误边界/防重入）。
- 已引用不重报：A1-05、A1-18、A2-01、A2-04、A2-05、A2-12（cozy_room_hud.dart:11 的硬编码浅色属其延伸，见 A3-cozy-06）。
