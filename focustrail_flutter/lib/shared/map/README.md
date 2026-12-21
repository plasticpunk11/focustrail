# shared/map（地图共享层）

Phase 4 起所有地图能力集中于此，feature 只允许组合 `TrailMap`。

| 文件 | 职责 |
|---|---|
| `trail_map.dart` | 五模式地图组件；平台视图 / 离线示意图双路径；图层、标签、工具条；专注相机跟随 |
| `focus_extras.dart` | 专注页 3D：tilt/缩放/位姿、terrarium DEM、hillshade、color relief、打光、地平线渐变、专注轨迹常量 |
| `style_registry.dart` | GoMap 家族底图（深浅两版随主题）；轨迹/专注调色板 |
| `tile_source_config.dart` | 栅格瓦片源抽象（默认 A 档关闭，`FOCUSTRAIL_RASTER_TILES` 开启） |
| `map_session.dart` | 预热、相机记忆、实例登记（单实例软约束） |
| `trail_layers.dart` | GeoJSON 构造、里程碑/图钉/标签数据（纯函数，可单测） |
| `viewport_route_filter.dart` | 视野包围盒、可见路线、`fitBounds` 相机数学 |
| `map_runtime_io.dart` / `_web.dart` | 平台视图可用性探测（测试/桌面回退） |

## 约束

- 运行期只新增 `trail-*` / `focus-*` / `hiker-*` 图层；样式层调色在构建期完成
  （底图为 GoMap 家族 `gomap_light` / `gomap_dark`，由 `tools/bake_gomap_styles.js`
  基于 `soft_light.json` 烘焙）。
- 同一时刻最多一个 `active` 的 `TrailMap`；`active=false` 时不挂载平台视图。
- 单测环境（`FLUTTER_TEST=true`）一律走离线示意图层。
- 专注页相机（B4 顶视）：`tilt 0`、`bearing 0`、center 锁当前位置；方向由化身箭头表达；`easeCamera(linear)` 平滑跟随，暂停时冻结。总览与探索页同为 2D 顶视。
- `AnimationQuality.low` → `soft_*` + hillshade；不画 extrusion/光晕/脉冲（附录 A）。
- 方案 A 视觉见 `docs/focus-session-map-visual-redesign.md`：墨线 + halo + 朝向化身 + 尾迹，地形退成中性灰纸。

## Phase 5 交付

- `FocusCamera`：按官方里程分档缩放（12.4–14.0）与位姿。
- `installFocusExtras`：`focus-dem`（terrarium）+ `focus-color-relief` + `focus-hillshade` + `setLight`；`building-3d` 可见性随画质切换；任一步失败仅降级该步。
- `FocusHorizonBand`：`setSky` 不可用时的地平线渐变模拟。
- `trail_map.dart` 专注分支：`nav_*` 样式、蓝色信标、轨迹光晕/描边、相机跟随与暂停冻结。