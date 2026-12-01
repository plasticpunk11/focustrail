# CozyRoom 迁移阶段 2/3 验收报告

> 执行日期：2026-11-27  
> 范围：场景交互与 HUD、CozyRoom 数据层与规则  
> 正式基地路由：未切换，仍从开发预览进入

## 1. 阶段 2：场景交互与 HUD

已实现：

- 家具实际 sprite rect 热区、角色 `boxBounds` 热区和地毯热区。
- 单指平移、双指缩放（0.68～2.25）、平移边界和重置视角。
- 家具点击弹跳、反馈气泡、角色点击与 1400ms idle 呼吸。
- 台灯开关、关闭低饱和、灯罩光晕和地面暖光。
- 装修模式、家具选择、绿色网格、移动结果反馈和水平镜像切换。
- 顶部菜单/金币 HUD，底部宝箱/装修/重置视角操作栏。
- `BottomNav.reservedHeight(context)` 统一底部占位，操作栏避开 BottomNav。
- 家具与角色 Semantics、键盘 Activate、家具列表快捷入口。
- `showAppSheet()` 快捷菜单骨架；衣柜、收集品、日记入口预留到阶段 4。
- 减少动画、页面不活跃、应用后台时停止持续 idle ticker。

验证：

- `cozyroom_interaction_test.dart` 覆盖 HUD、装修、家具列表、镜像、相机和减少动画。
- `cozyroom_scene_test.dart` 与 `cozyroom_reference_test.dart` 继续通过。
- 320 / 390 / 430dp 场景对拍差异分别为 0.831% / 0.806% / 0.753%，均低于 1%。

## 2. 阶段 3：数据层与规则

已实现：

- domain models、家具/收集品/服饰静态 catalog 和纯规则。
- Drift schema v3：`cozy_profiles`、`cozy_furniture`、`cozy_unlocked_collectibles`、`cozy_diary_entries`。
- v2 → v3 additive migration，不修改或删除 FocusTrail 既有表。
- `DriftCozyRoomStore` 事务：金币、宝箱、每日补给、收集品、家具和日记。
- `WebMemoryCozyRoomStore`：串行化写操作、同一套纯规则、刷新重置。
- 首次 seed 和 seedVersion 补齐；示例日记仅在首次初始化写入。
- IO/Web Provider 接入；清空全部数据后 invalidate CozyRoom Provider。
- 重新生成 `app_database.g.dart`。

为兼容 Dart 3.13 的 dot-shorthand 语法，代码生成依赖升级到 `analyzer 8.4.1`、`source_gen 4.2.4`、`dart_style 3.1.3`；运行门禁仍使用 Flutter 3.47.9 / Dart 3.13.7。

验证：

- 零宝箱不发金币。
- 每日补给 10 连点只生效一次，并拒绝系统时间回拨。
- 收集品扣款与解锁原子完成，重复购买和余额不足被拒绝。
- 日记编辑保留 `createdAt`，更新 `updatedAt`；删空后不重新 seed。
- v2 → v3 测试确认 FocusTrail 昵称和引导状态保留。
- `clearAllData()` 删除新表，下次访问重新初始化。

## 3. 门禁结果

`node tool/run_gates.mjs --skip-builds`：全部通过。

| 门禁 | 结果 | 日志 |
|---|---|---|
| pub-get | PASS | `gates_log/2026-11-27T15-57-52-271Z-pub-get.log` |
| format-check | PASS | `gates_log/2026-11-27T15-57-58-165Z-format-check.log` |
| analyze | PASS | `gates_log/2026-11-27T15-58-03-980Z-analyze.log` |
| check-layers | PASS | `gates_log/2026-11-27T15-58-19-758Z-check-layers.log` |
| tests | PASS（225 项） | `gates_log/2026-11-27T15-58-24-411Z-tests.log` |
| golden | PASS（4 项） | `gates_log/2026-11-27T16-00-47-820Z-golden.log` |

构建验证：

- Flutter Web release build：通过，产物 `build/web`。
- Android release APK：未通过。`:app:compileReleaseJavaWithJavac` 报 `net.jonhanson.flutter_native_splash` 包不存在，来自现有 `GeneratedPluginRegistrant.java` 与插件依赖不一致；本次未修改该插件配置。

## 4. 边界与后续

- 未修改 CozyRoom 源项目。
- 未切换正式 `AppTab.cabin` 路由。
- 阶段 2 的场景控制器仍使用内存状态；阶段 3 store 尚未接入场景 UI，留待阶段 4。
- 衣柜、收集品、生活日记和奖励 Overlay 属于阶段 4。
- Android 真机、iOS 真机/模拟器及 60fps 性能验收留待阶段 7。
