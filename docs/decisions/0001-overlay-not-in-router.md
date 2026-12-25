# ADR-0001：覆盖层不进路由，统一走栈 + OverlayStage

- 状态：已接受（2026-12-25）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §5–§6、[contracts/overlay.md](../contracts/overlay.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §4.4 / §18.2

## 背景

覆盖层（路线详情、出发配置、专注会话、结算、旅记导出、设置、商店、结伴等）如果各自注册路由，会出现多套导航源：返回键顺序、转场动画、Tab 壳视差、覆盖层互斥/叠加都难以统一。当前实现已经把 10 个覆盖层收敛为 `OverlayController` 的有序栈，由常驻 `OverlayStage` 投影为 entering / active / exiting / covered 四相位；Android 返回键按栈关闭。审计 v1.2 确认这是健康骨架的一部分，不应回退。

## 决策

1. 覆盖层**不注册路由**；路由只承载 5 个主 Tab（`StatefulShellRoute`）。
2. 所有覆盖层继承 `sealed class AppOverlay`，由 `overlayControllerProvider` 单一来源管理；同类型只保留一个实例并置顶。
3. `OverlayHost` 负责把栈投影到常驻 `OverlayStage`；`OverlayStage` 管理四相位与转场帧，逻辑栈为空时舞台仍挂载以播完退场。
4. 新增覆盖层必须同时补：`AppOverlay` 子类、`OverlayHost` 分支、`overlay_motion.dart` 映射（`overlayMotionOf` / `overlayFrameKey`）、语义标题、契约文档与测试。
5. 阶段四 `core ↔ domain` 搬迁只移动文件（`overlay_controller` + `overlay_motion` → `shared/overlay/`），**不改 `AppOverlay` 载荷结构**。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 每个覆盖层注册 go_router 子路由 | 深链天然可用 | 返回键/转场/Tab 视差多套状态；覆盖层叠加需额外协调 | 当前无 deep link 需求，统一栈更简单 |
| 各 feature 自行 `showDialog` / `showModalBottomSheet` | 局部改动小 | 违反分层规则 5；样式/返回键/动画不统一 | 已被 `check_layers` 禁止 |
| 把覆盖层状态并入 `AppShell` 的 State | 少一个 provider | 跨 feature 打开覆盖层需层层传参；测试难 | Riverpod 栈更可测、可观察 |

## 后果

- 正面：单一导航源；返回键顺序确定；转场可打断/可复用；覆盖层与 Tab 壳解耦；测试可只测 `OverlayController` 与 `OverlayStage`。
- 负面/代价：覆盖层不能直接通过 URL 深链；新增覆盖层需要改 4 处（类型、Host、motion、语义/测试）。
- 后续动作：B4.4 搬迁 `overlay_controller` + `overlay_motion` 到 `shared/overlay/`；B8 拆分覆盖层视图时保持契约不变。
- 验证方式：`flutter test test/core/overlay_controller_test.dart test/app/overlay_stage_test.dart`；`flutter test --exclude-tags golden`；`flutter test --tags golden`（转场 golden）；`dart run tool/check_layers.dart`。
