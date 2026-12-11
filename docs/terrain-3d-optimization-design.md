# 3D 地形清晰度优化方案（手机伪 3D + Web 真 3D）

> 状态：待确认（文档先行，确认后再改代码）
> 日期：2026-12-07
> 关联对比 demo：`design-demo/terrain-compare.html`（同视角多洛米蒂：AWS 旧 DEM / Mapterhorn 新 DEM / Web 真 3D）

## 0. 二次审查修订（2026-12-07，重要；与下文冲突处以本节为准）

> 本节为对原方案的深入复核（含真实路线坐标实测）。凡与下文 §2/§3/§5/§8/§10 冲突，以此为准。

### 0.1 核实结论：Mapterhorn 的 z13+ 是「碎片化区域文件」，全球基础仅 z0–z12
官方 `download_urls.json`（459 个 PMTiles）逐个 bbox 统计：1 个 `planet`（z0–z12，全球）+ 458 个 z13+ 区域文件，最高级别分布 = z13:155、z14:102、z15:53、z16:93、z17:43、z18:12。即 **z13+ 不是全球都有，也不是非欧全无——哪里有高精度源，哪里才有对应 zoom 的区域文件，且各地最高级别不同**。

在用户路线点按「官方覆盖 bbox + 在线瓦片」双验：

| 地点 | 最高可用 zoom | 说明 |
|---|---|---|
| 多洛米蒂 / 瑞士（欧） | z15–z18 | 高精度可用 |
| 富士山（日）/ Rainier（美） | z16 | 高精度可用 |
| 菲茨罗伊 / 圣克鲁斯 / 马丘比丘（南美） | **仅 z12** | 不在任何 z13+ 区域文件内 |
| 乞力马扎罗（非洲）/ EBC（亚洲）/ 武功山（中国） | **仅 z12** | 同上 |

结论（精确版）：
- 全球基础只有 **z0–z12（30m）**；z13+ 为碎片化区域文件，欧洲/日本/美国部分可到 z15–z18。
- **用户当前的南美/非洲/亚洲/中国路线点，z13+ 无覆盖，只有 z0–z12（30m）**；既不是「非欧全无」（日/美有），也不是「全球统一高清」。
- 对这些点，专注页/探索页 3D zoom 12.4–14 只能吃到 z12；用单一 `maxzoom:15` 指向 Mapterhorn，z13+ 会请求 404，实际是否空洞取决于引擎父级瓦片回退行为（不可依赖），稳妥做法见 §0.4。

### 0.2 好消息：Mapterhorn webp 是无损的
实下瓦片检查 RIFF/WEBP 容器，编码块为 **VP8L（无损）**，非有损 VP8。→ 换它不会破坏 terrarium 高程精度；§12 的「webp 兼容性」风险只关「能否加载/解码」，不关「压坏高程」。

### 0.3 DEM 主策略修订：Mapterhorn 从「主源」降级为「欧洲可选增强」
对「全球分布的路线 + 只想看清山脊沟谷」，正确优先级应为：

1. **多方向山体阴影（maplibre_gl 0.28 的 `hillshadeMethod`）—— 头号杠杆。** 单方向阴影只照亮一面山，多方向能衬出沟壑谷线，直接提升「可辨认性」，且**全球生效、不依赖 DEM 源**。原 §5.3 列为「后续可选」属于低估，应优先升级 0.28 试用（先真机回归，不行退回 0.27.1）。
2. **修复 maxzoom 12→15（保持 AWS 源）** —— 让 z13–15 近景仍有阴影（现状 bug）。
3. **强化渲染**：hillshade exaggeration、`resampling: linear`、color-relief、合理 tilt（伪 3D 下 62° 过硬可试 45–52°）。
4. **DEM 源**：全球主用 **AWS terrarium**（实测全球 z0–z15 处处可用）；**Mapterhorn 仅作欧洲/日本等高精度区可选增强**，且需处理「非高精度区 z13+ 404 空洞」（见 0.4）。
5. 若升级全球 30m 底子，评估 **Copernicus GLO-30**（比 AWS 的 Mapzen/SRTM 更均匀、少空洞），但需自建 terrarium 或找现成源，单独立项。

### 0.4 若仍用 Mapterhorn 增强，必须做「无数据区不空洞」的双源叠加
- 双 dem source + 双 hillshade 图层：底层 `dem-aws`（全 zoom 全球兜底），上层 `dem-mh`（Mapterhorn）。
- Mapterhorn hillshade 在无数据区不渲染（404 仅该 tile 不画），底层 AWS 阴影仍显示 → 视觉不空；欧洲区叠加更细阴影。代价：区域边界可能有密度接缝；非欧区产生无谓 404 请求（后续可按 bounds 优化）。
- 不要用「单 source + maxzoom15 指向 Mapterhorn」的简单写法。

### 0.5 其它必修项（原文档遗漏）
- **非专注页仍是 AWS 30m + maxzoom12**：`trail_map.dart` 仅专注页调用 `installFocusExtras`；探索/预览/足迹/回放只吃 `gomap_*.json` 内嵌 DEM，原 §5.6/§10 只改 maxzoom、未换源/未增强 → 这些页仍糊，需在样式层同步修。
- **双层 hillshade 去重**：`gomap_*.json` 已内嵌 `hillshade-gomap`（maxzoom12/exag0.3），专注页又加 `focus-hillshade`。当前因专注页 zoom>12 令前者被裁掉而未叠加；一旦按 §5.6 把 maxzoom 提到 20+，两者会在专注页同时出现、发脏。必须二选一。
- **fallback 难落地**：maplibre_gl 无瓦片错误回调，原 §5.2「监听瓦片错误切 AWS」难实现；改为启动探测或双源叠加（0.4）。
- **512px webp 真机兼容仍是首要验证项**：0.28 仅保证 tileSize 合法，不保证 Native 对 raster-dem 512 + webp 解码；先真机验。
- **底图与 3D 解耦**：建议 3D 先在 **OpenFreeMap 单一底图**落地验证（用户已同意可只保留 OFM）；Maptoolkit 若保留需单独验证锚点（其图层 id 与 OFM 不同，`focus_extras._resolveInsertionLayer` 依赖 `building-3d/building/waterway` 可能找不到）。
- **真实路线 A/B**：原 demo 只测欧洲（Mapterhorn 最强区，存在幸存者偏差），需在南美/非洲/亚洲真实点对比后再定 Mapterhorn 是否值得引入。

### 0.6 最终决策：不采用 Mapterhorn、不做双源，单用 AWS + 渲染增强
- **帮助小**：用户路线以南美/非洲/亚洲/中国为主，这些点 Mapterhorn 仅 z0–z12（与 AWS 同为 30m 量级）、z13+ 无数据；仅欧洲/日/美少数高精度区受益、占比小。
- **难度大**：双 dem source + 双 hillshade 叠加需处理混合色/接缝、与 gomap 内嵌 hillshade 三重去重、非覆盖区 404 请求、512 webp Native 兼容未验证、两套底图锚点——维护成本显著。
- **结论**：双源「难度大、帮助小」→ **放弃**；§0.4 仅作原理记录，不实施。
- **最终方案（难度低、帮助大、全球一致）**：① 升 maplibre_gl 0.28 启用多方向 hillshade；② DEM 保持 AWS terrarium，仅 maxzoom 12→15（gomap 与 focus_extras 口径统一）；③ 渲染增强 exaggeration / resampling-linear / color-relief / tilt 试 45–55°；④ 探索/预览/足迹/回放四入口同步加强，并去重 gomap 内嵌 hillshade 与 focus-hillshade；⑤ 未来可选=单源替换 Copernicus GLO-30（仍不做双源）。
- 手机真 3D 仍无解（setTerrain 仅 Web）。

## 1. 背景与问题

用户要同时使用 OpenFreeMap 与 Maptoolkit 两个版本的底图。当前在 3D（倾斜）状态下，山体显示过于模糊、难以辨认，需要定位根因并优化。约束与已确认结论：

- 路线分布：**世界各地**。
- 可更换 DEM；希望除了换 DEM 之外找更优解。
- 主要使用端：**手机 App**；同时要支持 **Web**，两者可用不同技术栈、做两套。
- 手机端"真 3D"若要换引擎，效果"好一点就行"，但**不能收费太高**。
- 高程设色（color-relief）**可以加或增强**；等高线暂不加（用户此前明确"不加"）。
- 离线暂不需要。

## 2. 根因分析（三层，从底向上）

3D 山体"糊成一团"不是单一原因，分三层：

### 2.1 数据层：DEM 分辨率不足（主因）
- 当前用 **AWS terrarium**（`s3.amazonaws.com/elevation-tiles-prod`），本质是 SRTM 级 **~30–90m** 精度。
- 渲染到 zoom 13–15 只是把 30–90m 的格子双线性放大，山脊、沟谷、岩壁被抹平。
- 表现：hillshade 大面积发白/发灰，看不出结构（见 demo 左上）。

### 2.2 配置层：maxzoom 不一致 + 近景阴影丢失（加重因素）
- `gomap_light.json` / `gomap_dark.json` 的 DEM source 与 `hillshade-gomap` 图层都写 **`maxzoom: 12`**。
- 意味着 **zoom > 12 的近景，山体阴影直接不渲染**——这正是"越放大越平、越糊"的直接原因之一。
- 而 `focus_extras.dart` 里另建的 `focus-dem` 又是 `maxzoom: 15`，两处口径不一致。

### 2.3 平台层：手机端没有真地形网格（认知盲区）
- `maplibre_gl`（Flutter）**没有暴露 `setTerrain`**（0.27.1 源码 `terrain` 关键字 0 次）。
- 据上游 changelog：`setTerrain` 仅 **Web** 可用，**Android/iOS 会抛 `UnsupportedError`**（MapLibre Native 尚未实现）。
- 因此手机端当前所有"3D"本质是 **相机 tilt + hillshade + 高程设色** 的**伪 3D**：山不会真正隆起，只是斜着看一张带阴影的平面图。
- 结论：手机端"山立不起来"是上游限制、短期无解；但"认不出山"主要是 2.1/2.2 + 缺少纹理线索，**可通过换 DEM + 强化阴影/设色大幅改善**（见 demo 右上）。

## 3. 实测证据

`design-demo/terrain-compare.html` 同视角（多洛米蒂，zoom 12.6，tilt 62°，bearing -18°）：

| 图 | 配置 | 结果 |
|---|---|---|
| 左上 | AWS terrarium + hillshade（无 terrain） | 山脊/沟谷糊成白雾，认不出 |
| 右上 | Mapterhorn + hillshade（无 terrain） | 山脊、沟谷、岩壁清晰可辨（手机端目标） |
| 下方 | Mapterhorn + setTerrain（Web） | 真 3D，立体感最强（Web 目标） |

结论：**换 Mapterhorn 对手机伪 3D 也有明显提升**，因为 hillshade 是"用 DEM 算出来的阴影"，DEM 越精细、阴影越清楚。

## 4. 方案总览（两套技术栈，共用同一 DEM/阴影/设色参数）

| 平台 | 渲染 | 3D 能力 | 目标 |
|---|---|---|---|
| 手机 App | `maplibre_gl`（不换） | 伪 3D（tilt + hillshade + color-relief） | 山体清晰可辨，零订阅 |
| Web | MapLibre GL JS（`setTerrain`） | 真 3D 地形网格 | 抢先体验真立体 |

> DEM、hillshade、color-relief、相机角度参数两套共用，便于维护与对齐观感。底层底图仍是 OpenFreeMap / Maptoolkit 样式，DEM 与底图解耦。

## 5. 手机端方案（maplibre_gl）

### 5.1 DEM 换成 Mapterhorn
> ⚠️ 二次审查修订：Mapterhorn 的 z13+ 为碎片化区域文件（仅欧洲/日本/美国部分等有），用户南美/非洲/亚洲/中国路线点在 z13+ 无覆盖、仅 z0–z12，不可作全球主 DEM 源；仅建议作高精度区可选增强，且需 AWS 兜底。详见 §0.1 / §0.3 / §0.4。
- 端点：`https://tiles.mapterhorn.com/{z}/{x}/{y}.webp`
- 参数：`type: raster-dem`、`encoding: 'terrarium'`、**`tileSize: 512`**、**`maxzoom: 15`**
- 覆盖：全球 30m；阿尔卑斯（奥地利 1m、意大利 Trentino/Bozen 2.5–5m、瑞士 2m、法国 0.5–5m）、日本、美国、英国等高精度。
- 改动位置：`focus_extras.dart` 的 `terrariumTileTemplate` / `RasterDemSourceProperties`。

### 5.2 兜底策略（关键，避免单点失败）
- 保留旧 AWS terrarium 模板作为 **fallback**：真机若无法加载 webp/512，自动回退 AWS（并在日志标注）。
- 实现建议：`installFocusExtras` 先尝试 Mapterhorn source；监听瓦片/样式错误或超时后切换到 AWS source。

### 5.3 hillshade 强化
- `hillshade-exaggeration`：由 0.36(light)/0.45(dark) 提升到 **0.5–0.6**。
- 保留 `illumination-anchor: viewport`。
- 后续可选：升级 `maplibre_gl` 到 0.28+ 后启用多方向 hillshade（`hillshadeMethod`）。

### 5.4 高程设色 color-relief 增强
- 现有 `colorReliefOpacity`：0.32(light)/0.40(dark)，提升到 **0.42–0.5**。
- 颜色带（`_reliefColorExpression`）微调为更自然的低-高渐变，帮助"分层看山"。
- 用户已确认可加/增强。

### 5.5 相机
- 专注页 `tilt: 62` 保留（建议 60–65）。
- 远景压缩明显的场景，避免一次性 pitch 过大 + zoom 过小。

### 5.6 样式 JSON 修正（非专注页/其它入口）
- `gomap_light.json` / `gomap_dark.json`：
  - DEM source `maxzoom: 12` → **15**
  - `hillshade-gomap` 图层 `maxzoom: 12` → 移除或 **20+**（否则近景无阴影）
  - 若样式中缺 color-relief，可在样式层补一层淡设色，与专注页观感对齐。

## 6. Web 端方案（真 3D，抢先体验）

- 用 MapLibre GL JS（或升级 `maplibre_gl` 到 0.28+ 后用其 `setTerrain`）：
  ```js
  map.addSource('dem', { type:'raster-dem', tiles:['https://tiles.mapterhorn.com/{z}/{x}/{y}.webp'],
    encoding:'terrarium', tileSize:512, maxzoom:15 });
  map.setTerrain({ source:'dem', exaggeration: 1.1 });
  ```
- 同款 hillshade + color-relief；相机 tilt 60–65。
- 作用：给用户/团队"抢先体验真立体"，也作为手机端观感的上限参照。

## 7. 为什么不换 Mapbox / 不换引擎（手机端）

- 用户诉求是"好一点、别太贵"。
- Mapterhorn + 伪 3D 优化已能显著改善（demo 已证）。
- Mapbox 官方 Flutter SDK 虽支持真 terrain，但需 token、按 MAU/loads 计费、且要重写地图适配层，投入产出不划算。
- 结论：**手机端短期不换引擎**；若未来必须真立体，再单独立项评估 Mapbox / 等 MapLibre Native 支持 terrain。

## 8. 数据策略（全球覆盖的现实）

- 公开免费 DEM 的**全球天花板 ~30m**（Copernicus GLO-30 / NASADEM / ALOS 皆 30m）。
- 1–5m 高精度仅少数国家/地区（欧洲多国、日本、美国、英国等）。
- 因此采用 **Mapterhorn 分级**：有高精度用高精度、其余用其全球 30m 兜底；不追求"全球统一高清"（做不到）。
- 多源拼接注意接缝/垂直基准（尽量统一到同一 geoid/编码，避免台阶）。

## 9. 授权合规

- Mapterhorn 聚合多种开放数据，多为 CC-BY 类：需按**实际用到的源**做 attribution（可用 `https://download.mapterhorn.com/attribution.json` 动态生成）。
- 底图仍保留 OpenFreeMap / OpenMapTiles / OSM 署名。
- 建议在设置页"数据来源"里滚动展示。

## 10. 改动清单（文件级）

| 文件 | 改动 |
|---|---|
| `focustrail_flutter/lib/shared/map/focus_extras.dart` | DEM 换 Mapterhorn（512/terrarium/15）+ AWS fallback；hillshade 强度提升；color-relief 透明度/色带增强 |
| `focustrail_flutter/assets/mapstyles/gomap_light.json` | DEM source & hillshade `maxzoom` 12→15/20+；补/调 color-relief |
| `focustrail_flutter/assets/mapstyles/gomap_dark.json` | 同上 |
| Web 3D 预览（新增/独立页） | MapLibre GL JS `setTerrain` + Mapterhorn |
| 设置/关于页 | 增补 Mapterhorn 与源数据 attribution |

> `trail_map.dart` 的相机逻辑无需大改（tilt 已在 `FocusCamera`）。

## 11. 验收标准

1. 手机真机（Android + iOS）在阿尔卑斯（如多洛米蒂、勃朗峰）3D 视角下：山脊/沟谷可辨认，不再成片白雾。
2. Mapterhorn 在真机能稳定加载（webp/512）；失败时自动回退 AWS，不崩不空。
3. zoom 13–15 近景仍有山体阴影（修复 maxzoom 12 问题）。
4. Web 预览 `setTerrain` 生效，立体感明显强于手机伪 3D。
5. 全球非高精度区仍正常显示（30m 兜底），无接缝异常。
6. attribution 合规展示。
7. `flutter analyze` 0 issue，相关测试通过。

## 12. 暂不做 / 风险登记

- **暂不做**：换 Mapbox/Cesium、等高线叠加、globe 投影、离线（用户明确不需要）。
- **风险**：
  - R1 Mapterhorn webp/512 在 MapLibre Native 的兼容性（必须真机验证，方案含 fallback）。
  - R2 高精度 DEM 瓦片流量/内存（需监控首屏与弱网）。
  - R3 全球覆盖不均（高精度仅部分地区，需向用户说明）。
  - R4 多源 DEM 接缝/垂直基准差异。

## 13. 后续步骤

1. 用户确认本方案。
2. 按 demo 方向，先改 `focus_extras.dart` + `gomap_*.json`（DEM/阴影/设色）。
3. 真机验证 Mapterhorn 加载 + 观感；不达标则调 hillshade/exaggeration 或回退。
4. 单独出 Web 真 3D 预览页。
5. 更新 attribution 与设置页说明。
## 14. 实施步骤与文件级改动清单（最终方案：单用 AWS + 渲染增强，不含 Mapterhorn）

> 依据 §0.6 最终决策。按 ①→⑤ 顺序执行，每步单独可验证。

### 步骤①（第一步）：升级 maplibre_gl 0.28.x + 启用多方向 hillshade
- `focustrail_flutter/pubspec.yaml`：`maplibre_gl: 0.27.1` → `0.28.1`（要求 Flutter ≥3.44 / Dart ≥3.12；本机用 `D:\flutter-3.47.9` = 3.47.9/3.13.7 满足）
- 0.28 兼容需检查/修复点：`setFilter`/`getFilter` 弃用 → `setLayerFilter`/`getLayerFilter`；Android 屏幕坐标改逻辑像素（若有 devicePixelRatio 缩放需移除）；数值型 GeoJSON feature id 读 `feature['id'] as num`；错误码重命名/部分调用改为抛异常（检查 catch）；测试若 mock method channel 需改用 fake MapLibrePlatform
- `focustrail_flutter/lib/shared/map/focus_extras.dart`：`HillshadeLayerProperties` 增加 `hillshadeMethod: 'multidirectional'`（多光源叠加，提升山脊/沟谷可辨认性）
- 验证：`flutter pub get` → `flutter analyze`（0 issue）→ 现有测试 → 真机确认多方向阴影生效（Web 可用 maplibre-gl ≥5 预验）
- ✅ **已完成（2026-12-07）**：pubspec 升 0.28.1、`pub get` 成功；`focus_extras.dart` 已加 `hillshadeMethod: 'multidirectional'`（SDK 支持表确认 js/android/ios 三端可用）；`flutter analyze` 0 issue；`focus_extras_test` 9 项全绿。待真机确认多方向阴影观感（本机无设备）。

### 步骤②：maxzoom 12→15（保持 AWS 源）
- `assets/mapstyles/gomap_light.json` / `gomap_dark.json`：`dem` source `maxzoom: 12` → `15`
- `focus_extras.dart`：已 `maxzoom: 15`，保持，与样式口径统一
- `hillshade-gomap` 图层 maxzoom 的改动与步骤④的双层去重一起做，勿单独提到 20+ 造成专注页双阴影
- ✅ **已完成（2026-12-07）**：改样式源头 `tools/bake_gomap_styles.js`（`dem` source `maxzoom: 12→15`）并重跑 `node tools/bake_gomap_styles.js`，`gomap_light.json`/`gomap_dark.json` 已同步（`focus_extras.dart` 本就 `maxzoom:15`）。

### 步骤③：渲染增强（focus_extras.dart）
- `hillshadeExaggeration`：light 0.36 / dark 0.45 → 0.5–0.6
- `colorReliefOpacity`：light 0.32 / dark 0.40 → 0.42–0.5；`_reliefColorExpression` 色带微调
- （可选，仅 Web）hillshade/raster `resampling: 'linear'` —— 注意 0.28 SDK 支持表：`resampling` **仅 js 支持、Android/iOS 忽略**，手机端无效
- `FocusCamera.tilt` 62 → 试 48–52（伪 3D 无地形网格时大 tilt 压缩远景）
- ✅ **已完成（2026-12-07）**：`focus_extras.dart` `hillshadeExaggeration` light 0.36→**0.55** / dark 0.45→**0.60**；`colorReliefOpacity` light 0.32→**0.45** / dark 0.40→**0.50**；`FocusCamera.tilt` 62→**50**。`_reliefColorExpression` 现有明暗两组色带已是「低海拔→高海拔」连续自然渐变，保持不改（避免主观过调）。`resampling:'linear'` 仅 Web 生效、手机端 SDK 忽略，未加。

### 步骤④：四入口同步 + 双 hillshade 去重
- 探索/预览/足迹/回放：仅吃 `gomap_*.json` 内嵌 `hillshade-gomap`，按步骤②改其 maxzoom/exaggeration 即生效
- 专注页去重（二选一）：专注页隐藏 `hillshade-gomap`，或专注页不再加 `focus-hillshade`
- ✅ **已完成（2026-12-07）**：
  - 非专注页四入口：样式源头 `tools/bake_gomap_styles.js` 把 `hillshade-gomap` 的 `maxzoom: 12→20`、`hillshade-exaggeration: 0.3→0.4`，重烘焙后 `gomap_light/dark.json` 同步 → 探索/预览/足迹/回放近景（z13–15）仍有阴影且更立体。
  - 专注页去重：采用「专注页隐藏 `hillshade-gomap`、保留独立 `focus-hillshade`」方案，在 `installFocusExtras` 开头 `setLayerVisibility('hillshade-gomap', false)`。因 `hillshade-gomap` maxzoom 提到 20 后，若不隐藏，专注页会与 `focus-hillshade` 双层叠加发脏。
  - `flutter analyze` 0 issue；`focus_extras_test`/`map_registry_test`/`map_styles_test` 共 26 项全绿。
  - 非专注页未加整幅 color-relief（会让探索/足迹全球底图被高程色罩住、影响可读性），仅强化 hillshade/maxzoom，观感以「阴影更清晰」为主。

### 步骤⑤（未来可选）：单源换 Copernicus GLO-30
- 全球 30m 底子想更干净时，单源替换 AWS，仍不做双源

### 涉及文件汇总
| 文件 | 步骤 |
|---|---|
| pubspec.yaml | ① 升 maplibre_gl 0.28.1 |
| focus_extras.dart | ① hillshadeMethod ② maxzoom ③ exaggeration/resampling/tilt |
| gomap_light.json / gomap_dark.json | ② dem maxzoom 15 ④ hillshade 去重 |
| trail_map.dart | ① 0.28 兼容检查（坐标/id） |
| map 相关测试 | ① 若 mock method channel 需改 fake platform |