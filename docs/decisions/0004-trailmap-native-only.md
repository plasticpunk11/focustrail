# ADR-0004：地图统一原生 TrailMap，WebView 3D 栈已下线

- 状态：已接受（2026-12-25）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §3.2 / §6、[contracts/trail-map.md](../contracts/trail-map.md)、[focus-session-map-visual-redesign.md](../focus-session-map-visual-redesign.md)

## 背景

历史上专注页曾走 WebView 真 3D 栈（`focus_terrain_webview*.dart`、`assets/webview/focus_map.html`、桥接协议），探索页走原生 `TrailMap`，形成两套地图引擎与回退状态机。2026-12-21 已整体下线 WebView 3D 栈；当前探索页与专注页共用 `lib/shared/map/trail_map.dart`（5 种 mode + 6 个 part），探索页另有原生写实地球 `features/explore/globe/` 负责 3D 地球与 2D 交接。审计 v1.2 确认统一原生 `TrailMap` 是健康骨架，不应回退。

## 决策

1. 地图统一走原生 `TrailMap`（`lib/shared/map/trail_map.dart`）；探索页与专注页共用同一引擎，不直接使用 `maplibre_gl`。
2. WebView 3D 栈（`focus_terrain_webview*`、`assets/webview/`、桥接协议）保持下线；不在 Next.js 另写第三套地图实现。
3. 探索页 3D 地球是 `features/explore/globe/` 的 Flutter 原生分层实现，只服务探索页；专注页使用 `TrailMap` 的 `focus` 模式。
4. 样式来自 `assets/mapstyles/`（默认 `storybook_light`，`MAP_STYLE_FAMILY=gomap` 回退）；运行期只新增 `trail-*` / `focus-*` / `hiker-*` 图层。
5. 保持 `TrailMap` 的 `part` 结构（6 个 part 按图层职责拆分）；拆分时只按变更原因拆 section/extension，不改变外部构造契约。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 保留 WebView 3D 栈 | 已有 3D 地形效果 | 两套引擎/回退状态机；WebView 性能与一致性差；维护成本高 | 已下线且视觉方案改为原生墨线 + 地形 |
| 专注页也做独立 3D 地球 | 视觉更炫 | 与探索页重复；性能/内存风险；测试面翻倍 | 专注页顶视 2D 已满足需求 |
| Next.js 另写一套地图 | 网页版独立 | 第三套实现，数据/交互漂移 | 违反单一真源 |

## 后果

- 正面：地图能力集中、测试面收敛；探索/专注共享相机/图层/样式；无 WebView 桥接故障面。
- 负面/代价：原生 3D 地球的 shader/纹理/投影复杂度集中在 `explore/globe/`；需要纹理分档与 A7 探针门控。
- 后续动作：B8a 拆 map 簇热点（保持 part 结构）；B11 评估 globe shell/scene 拆分；`shared/map/README.md` 已补 6 个 part 清单。
- 验证方式：`flutter test test/shared/map test/features/explore test/features/focus_session`；`flutter test --tags golden`；`dart run tool/check_layers.dart`；`grep -rn "maplibre_gl" lib/features` 应为空。
