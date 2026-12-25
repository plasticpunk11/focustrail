# A7 · Storybook 2D 样式 parity 与执行记录（Phase 0–1）

| 项 | 值 |
|---|---|
| 日期 | 2026-12-24 |
| 对应计划 | `docs/explore-2d-storybook-handoff-plan.md` §4.1 / §5 Phase 0–1 |
| 参考源 | `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe (1)`（`src/globe/mapPalette.ts`） |
| 结论 | 结构 parity ✅；像素/Web 走查与真机 ❌ 未做（见 §4 缺口） |

## 1. 做了什么

| 产物 | 说明 |
|---|---|
| `focustrail_flutter/tools/storybook_style.mjs` | 参考 `buildStorybookMapStyle('ne2')` 的 43 层直移植真源（含 `MAP_PALETTE` 子集） |
| `focustrail_flutter/tools/port_storybook_style.mjs` | 由真源生成 `assets/mapstyles/storybook_light.json` |
| `focustrail_flutter/tools/check_storybook_style.mjs` | 结构 parity 校验（43 层 id/顺序/类型/source-layer、关键色、无 sprite/DEM/terrain；`--reference` 时比对参考源码） |
| `assets/mapstyles/storybook_light.json` | 新底图（43 层，2 sources），`gomap_*` 保留为回退 |
| `lib/shared/map/style_registry.dart` | `storybook_light` 变体、`MAP_STYLE_FAMILY` 回退、`StorybookMapPalette`、`MapSurfaceTokens`、`MapSpaceTokens`、`TrailPalette.storybook`（含 `basemap`/`glow`/`haloAlpha`） |
| `lib/shared/map/trail_map.dart` | 主题切换不再重置地图运行时；探索/预览/足迹禁用旋转与倾斜；非 active 占位色改为底图陆色 |
| `lib/shared/map/focus_extras.dart` | 专注页地形/建筑/打光改暖色 Storybook；标注抑制兼容 `label-*`；无 `building-3d` 时自建 `focus-buildings` 拉伸层 |
| `lib/shared/map/trail_map_offline.dart` | 离线示意图背景改陆色（深色主题不闪深底） |
| `lib/features/explore/ui/widgets/route_bubble.dart`、`trail_map_overlays.dart` | 气泡/聚合/控件改用 `MapSurfaceTokens`（亮面，gomap 回退自动切深面） |
| `lib/dev/map_style_smoke_page.dart` | 冒烟页新增 `storybook_light`，图层检查兼容连字符 id |

## 2. 结构 parity 结果（可复跑）

```bash
cd focustrail_flutter
node tools/port_storybook_style.mjs
node tools/check_storybook_style.mjs --reference "<参考项目>/src/globe/mapPalette.ts"
```

实测输出：

```
[storybook] reference checked: <参考项目>/src/globe/mapPalette.ts
[storybook] OK · 43 layers · 2 sources · 7 label layers
```

比对口径（脚本逐项断言）：

- 图层 id 与顺序：与参考 `buildStorybookMapStyle` 源码中 `id: '...'` 序列完全一致（43 项）；
- 类型与 source-layer：`background` / `ne2-terrain-underlay`（raster）/ 7 landcover / park / 4 landuse / aeroway / waterway / water / building / 12 道路 / 3 边界 / 7 symbol，逐类断言；
- 关键配色：`landBaseNe2 #eee4cd`、`oceanNe2 #69c2e0`、`coastalHaloNe2 #e3f5f7`、`borderCountry #ffffff`、`routePrimary #f28b30`、`routeGlow #ffcf73`、`routeInactive #d99b66` 与参考 `MAP_PALETTE` 一致；
- NE2 浮雕衰减 `5→0.92 / 8.5→0.68 / 11.5→0.36 / 14→0.14`；
- 无 `sprite`、无 `raster-dem`/terrarium、无 `terrain`。

### 与参考的有意差异

| 项 | 参考 | 本仓库 | 原因 |
|---|---|---|---|
| 矢量源 | 运行时取 OpenFreeMap tile template | TileJSON `https://tiles.openfreemap.org/planet` | 与现有 `gomap_light` 一致，数据同源 OpenMapTiles |
| NE2 瓦片 | `klokantech.github.io` | `tiles.openfreemap.org/natural_earth/ne2sr` | 计划 §4.1 已核验同源（z2/3/1 字节一致）；少一个外部域名 |
| 标注字体 | `localIdeographFontFamily`（GL JS 构造参数） | OpenFreeMap glyphs PBF（Noto Sans Regular/Bold/Italic） | Flutter 原生无该参数；沿用现有地图 CJK 方案 |
| metadata | — | 增加 `focustrail:variant` / `focustrail:label-layers` / attribution | 供 3D→2D 标签分组淡入与合规署名 |

## 3. 代码侧验收（已测）

| 项 | 结论 |
|---|---|
| `flutter analyze` | ✅ No issues |
| `test/shared/map_registry_test.dart` | ✅ Storybook 恒亮、43 层资产、无 sprite/DEM、gomap 回退仍随主题、主题切换不改变变体 |
| `test/shared/focus_extras_test.dart` | ✅ 专注页暖橙轨迹 + 暖金光晕；gomap 回退保留浅线 |
| `test/golden/globe_transition_golden_test.dart` | ✅ 已更新基准（离线示意图底色变羊皮纸；人工确认无深色块/报错文字） |
| `node tool/run_gates.mjs --skip-builds` | ✅ 全量通过：analyze / check-layers / fn-scan / 702 用例 / 18 golden（2026-12-24 14:06） |

> 环境注记：本机 C: 盘已满（18 MB 可用），`flutter test` 的临时编译产物
> （`%TEMP%\flutter_tools.*`）会因 `磁盘空间不足` 直接失败。跑门禁时需把
> `TEMP`/`TMP` 指到 D: 盘（本次用 `focustrail_flutter/.temp/tmp`）。

## 4. 缺口（未验证，不得当作已通过）

1. **像素样张**：未跑 `flutter build web` + 三视口（1440×900 / 390×844 / 1000×700）× z=2/5/8/12 截图，未与参考样张算区域均值/ΔE。脚本与浏览器时序留待 Phase 4。
2. **MapLibre 实际加载**：样式是否被 `maplibre_gl` 原生/Web 正确接受（尤其 `text-field` 的 `concat`/`to-string`、`Noto Sans Italic` 字体栈、NE2 raster 叠加）只做了 JSON 结构校验，未在真机/浏览器验证。
3. **attribution**：仍在用原生 attribution 按钮，未改自绘 chip；`Natural Earth II (CC0)` 仅写在样式 metadata 与 `MapStyleSpec.attribution`，原生按钮是否显示该文案未验证。
4. **专注页 3D 建筑**：`focus-buildings` 拉伸层为新增代码路径，未在设备上确认高度表达式与插入层级效果。
5. **Web/真机 CJK**：中文标注在新样式下是否缺字未截图确认。

## 5. 回退

- `--dart-define=MAP_STYLE_FAMILY=gomap`：底图与地图内浮层回到 `gomap_light`/`gomap_dark`（`isDarkSurface` 由变体推导，token 自洽）。
- `EXPLORE_CINEMATIC_V1=false`：探索页仍回退纯平面（行为未改）。
