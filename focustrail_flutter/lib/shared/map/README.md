# shared/map（地图共享层）

Phase 4 起所有地图能力集中于此，feature 只允许组合 `TrailMap`。

| 文件 | 职责 |
|---|---|
| `trail_map.dart` | 五模式地图组件；平台视图 / 离线示意图双路径；图层、标签、工具条；专注相机跟随 |
| `focus_extras.dart` | 专注页 3D：tilt/缩放/位姿、terrarium DEM、hillshade、color relief、打光、地平线渐变、专注轨迹常量 |
| `style_registry.dart` | 底图解析（默认亮色 `storybook_light`，`MAP_STYLE_FAMILY=gomap` 回退 GoMap）；轨迹/专注调色板；`MapSurfaceTokens`（2D 亮面）/`MapSpaceTokens`（3D 深空） |
| `map_pin_card.dart` | 探索页 Polaroid 照片 Pin 卡（2D/3D 共用；46/54 照片、amber 选中、叠卡 `N 条`） |
| `map_pin_layout.dart` | Pin 屏幕空间聚类/可见性/短名/里程纯函数（可单测） |
| `tile_source_config.dart` | 栅格瓦片源抽象（默认 A 档关闭，`FOCUSTRAIL_RASTER_TILES` 开启） |
| `map_session.dart` | 预热、相机记忆、实例登记（单实例软约束） |
| `trail_layers.dart` | GeoJSON 构造、里程碑/图钉/标签数据（纯函数，可单测） |
| `viewport_route_filter.dart` | 视野包围盒、可见路线、`fitBounds` 相机数学 |
| `map_runtime_io.dart` / `_web.dart` | 平台视图可用性探测（测试/桌面回退） |

## 约束

- 运行期只新增 `trail-*` / `focus-*` / `hiker-*` 图层；样式层调色在构建期完成。
- 底图默认 `assets/mapstyles/storybook_light.json`（43 层，参考 `buildStorybookMapStyle`
  直移植，`tools/storybook_style.mjs` 生成、`check_storybook_style.mjs` 校验）；
  `gomap_*` / `soft_*` / `nav_*` 保留为回退。2D 永远亮色，深色主题不换底图。
- 主题切换只在解析出的 `variant` 真变化时重建运行时（`trail_map.dart` 的 `_resolvedVariant`），
  否则清空 controller 且 key 不变会导致样式加载超时。
- 探索/预览/足迹模式禁用旋转与倾斜（`pitch 0 / bearing 0`），避免回 3D 丢姿态；
  专注/回放保持既有顶视。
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