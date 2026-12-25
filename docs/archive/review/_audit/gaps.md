# code-review.md 条目审计（gaps）

审计范围：委托清单 16 组条目。判定只依据 `focustrail_flutter/` 实际源码；行号以当前工作区文件为准。
说明：本轮预算在核实到第 6 组时耗尽，清单第 7–16 组（A2-07/09/13/15、A4-01/04/05、A3-home-01..04、A3-settings-04/05）**未能取证**，统一标「无法核实」，不代表判为不成立。

## 1. A3-cozy-01 —— 成立
- `claimDailyBonus` / `openChest` 全仓仅出现在接口/实现/规则/测试：`lib/domain/services/cozy_room_store.dart:15-16`、`drift_cozy_room_store.dart:63,77`、`web_memory_cozy_room_store.dart:107,118`、`test/features/cozyroom/*`；生产 UI 零调用 ✓。
- `CozyChestRewardOverlay` 只有 `lib/core/overlay/overlay_controller.dart:148` 定义、`lib/app/overlay_host.dart:109` 渲染分支、`chest_reward_view.dart:39,101` 的 `closeIfContains`；**全仓无 `open(` 构造点** ✓ → 整页不可达。
- chest 贴图：`sprite_catalog.dart:67,76,81,160,171` 只加载与持有，`lib/` 内无 `.chest` 读取；唯一读取在 `test/features/cozyroom/cozyroom_scene_test.dart:145`（只断言尺寸）→「从未绘制」✓。
- 修法评价：接入 openChest + 每日钩子，或整链删除，方向正确；建议补一句「若接入，需同时给 chest 贴图画法，否则去留贴图字段」。数字与行号（`:81`、`overlay_host.dart:109-110`）无误。

## 2. A3-cozy-02 —— 成立（路径错）
- 实际文件是 `lib/features/cozyroom/scene/iso_room_canvas.dart`，**不是** `lib/features/cozyroom/ui/scene/...` —— 文档路径错，需改（cabin/coll 等条目同理需核对路径前缀）。
- `:75 CozyRoomSpritePack? _sprites;` 全文件只被读（`:115,169,180,222`），**无任何赋值** ✓；`:115 if (!_reduceMotion && widget.active && _sprites != null)` 恒假 → `:116 _idleElapsed = elapsed;` 永不执行 → `idleBob` 恒为 `idlePhase(0)`（`:282`）✓；`:118` 仍每帧 `setState` ✓。
- 修法评价：结论对，但「在 FutureBuilder 里赋值」是 build 期写字段，易触发「build 副作用」审查意见；更稳的是 `initState` 里 `_loadFuture.then((p) { if (mounted) setState(() => _sprites = p); })`，顺带让 `:222 _sprites ?? snapshot.data!` 的兜底失效可清理。

## 3. A3-cozy-03/05/06/07/08/09 简核
- **cozy-03 成立**：`iso_room_canvas.dart:421-428` 的 `ActivateIntent` 直接 `onActivate()` → `:440-446 _activateFurniture` → `controller.tapFurniture` → `cozy_room_controller.dart:255-259 feedback()` 设了气泡；而清 Timer 只在触摸路径 `:469 _scheduleClearFeedback()`。读屏/键盘路径确实永不清除 ✓。修法「收进 `controller.feedback()`」可行，但需让 controller 持有并 `dispose` Timer（现有 Timer 在 State 里），否则泄漏。
- **cozy-05 部分成立**：`tables/cozy_profiles.dart:13 withDefault(Constant(0))` vs `domain/models/cozy_profile.dart:11 this.seedVersion = 1` —— 的确两处字面量漂移 ✓；但第三条 `web_memory_cozy_room_store.dart:26` 用的是公共常量 `cozySeedVersion`（`cozy_room_rules.dart:5 = 1`），**不是第三份默认值**。应改为「2 处字面量 + 1 处引用常量」。
- **cozy-06 成立**：`cozy_room_hud.dart` 全文 87 行，`CozyRoomHudButton`/`CozyCoinBadge` 除定义外零引用；`color = const Color(0xF7FFFFFF)`（`:11`）确实自带硬编码浅色 ✓。
- **cozy-07 成立**：`web_memory_cozy_room_store.dart:42-47 _emit()` 任何写操作都向 profiles/furniture/unlocked/diaries 4 条流全量 add ✓。
- **cozy-08 成立**：`wardrobe_view.dart:290-292 shouldRepaint => oldDelegate.profile != profile`，`CozyProfile`（`domain/models/cozy_profile.dart`，47 行）无 `operator ==` → 引用比较 ✓。
- **cozy-09 无法核实（部分已确认）**：`cozy_room_base_view.dart:518-529` 的 240ms 延迟确实无去重 ✓；但「会不会双开」取决于 `OverlayController.open` 同型语义，本轮未读该函数 → 结论保持待核实，文档标「待核实」是合适的。

## 4. A3-cabin-01 —— 部分成立
- 三条写路径确实无 try/catch/finally ✓：`base_stats_modal.dart:344-354`（`_saveName`）、`journal_modal.dart:288-317`（`_save`，文档 297-316 大致对）、`photo_album_modal.dart:528-548`（`_save`）。
- `_saving` 失败残留 → 永久 `isBusy` ✓：`journal_modal.dart:193`、`photo_album_modal.dart:306` 直接以 `_saving` 作 `isBusy`，且无 finally 复位。
- `_editingName` 说法**偏重**：编辑态确实只有确认按钮（`base_stats_modal.dart:171-201`，无取消），失败后停在编辑态、昵称不更新、无任何反馈 ✓；但用户仍可再点确认重试或关页面，不是严格「永久卡死」。建议措辞改为「停在编辑态且无取消出口、失败静默」。
- 模板对照 **成立**：`collection/ui/encounter_book_view.dart:348-374` 是 `try` → `on GalleryPermissionDenied` → `catch` → `finally { if (mounted) setState(...) }` + toast ✓，确是正确模板。补充：同 feature 的 `features/cozyroom/ui/diary_view.dart:634-660` 是更贴近 cabin（表单保存 + toast）的模板，可优先引用。

## 5. A3-cabin-03 —— 成立
- 同一 build 内两套口径 ✓：`base_stats_modal.dart:53 totalFocus = ref.watch(totalFocusSecondsProvider)`（`app/derived_providers.dart:28-32`，按 `treks` 求和）与 `:121 l10n.cabinFireplaceLevel(stats.fireLevel)`（`cabin_controller.dart:66,79` ← `CabinStats.totalFocusHours` ← `:143-146 sessions.fold(effectiveSeconds)`，sessions 直加）。两数可矛盾，A1-02 同源 ✓。修法「统一到单一 provider」最优，未发现更优解；行号无误。

## 6. A3-cabin-02/04/05 简核
- **cabin-02 成立**：`base_stats_modal.dart:347-351`、`journal_modal.dart:301-309`、`photo_album_modal.dart:532-540` 均 `ref.read(focusStoreProvider).<write>` 直连，无 controller ✓。
- **cabin-04 部分成立**：删除路径 `journal_modal.dart:319-320`、`photo_album_modal.dart:551-555` 确实无确认/撤销/toast ✓（文档给的 384-399 / 333-358 是卡片回调行，行号未逐行核对）。
- **cabin-05 无法核实**：`catalog.routes.first` 在 `journal_modal.dart:77` / `photo_album_modal.dart:114` 的空列表行为本轮未取证。

## 7–16. 无法核实（预算耗尽，未取证）
- A2-07（430 是否 13 处、`showAppSheetFrame` 0.92 是否被 0.8 覆盖）、A2-09（`supported` 是否零使用）、A2-13（`TabKey` 是否零生产引用/4 值）、A2-15（`OverlayController` 是否 297 行且零直测）、A4-01（`lastIndexOf('@')` 三处 + `schedule:` 两份）、A4-04（`check_layers.dart` 规则数、`shared/map` 是否 import l10n、`route_access.dart` 是否只 import domain）、A4-05（coordinator state 恒 0 且无消费）、A3-home-01..04（`_quoteTimer` 3.6s 整页 setState / HomeView 常驻 / 恢复卡条件 / `clearSnapshot` 直连）、A3-settings-04（`route_detail_sheet` 直调 FocusStore）、A3-settings-05（9 个迁移分支、升级前无备份、全仓无 `importJson`/`restoreFrom`）。
- 已顺带获得的旁证：`A3-settings-01` 所述「无导入功能、单向」与全仓 grep 到的 `claimDailyBonus` 结果无关，本轮**未**对 `importJson|restoreFrom|导入` 做检索，不能据此确认。

## 需回写 code-review.md 的硬错误
1. `iso_room_canvas.dart` 路径：`lib/features/cozyroom/ui/scene/` → 实际 `lib/features/cozyroom/scene/`（A3-cozy-02/03 均引错）。
2. A3-cozy-05「三处漂移 0/1/1」→ 实为 2 处字面量（表默认 0 / 模型默认 1），第三处是常量引用。
3. A3-cabin-01「`_editingName` 永久卡死」→ 更像「停在编辑态、无取消、失败静默」，可重试。