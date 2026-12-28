# 新增 20 条全球徒步路线 · 现状诊断与执行计划

> 日期：2026-12-28　基线：`f2831e3`（已合并 `master`）　状态：**B0–B4 已执行并收口（54 条，已合并 master）；B1 旧路线升 A 与 B5 发布前验收待执行**（2026-12-29 更新）
> 范围：**先修现有 4 条示意折线与 9 条含 ≥3km 跳跃段的路线，再新增 20 条全球路线**（用户已确认）。
> 已确认口径：一日 + 多日混合；全球均衡、非欧美优先（含中国）；每条新路线必须有**可交叉验证的真值**，拿不到即用备用池替换（不硬上、不降级标注）；封面接受 CC 授权图（登记署名）；**增加 `provenance/quality` 可选字段**；4 条旧示意路线**能替换就替换，不能替换就删除**（最终 52–56 条）。
> 相关：[地图检查.md](地图检查.md)（核对 SOP）、[contracts/data-schema.md](contracts/data-schema.md)（内容 JSON）、[contracts/web-data-sync.md](contracts/web-data-sync.md)、[contracts/trail-map.md](contracts/trail-map.md)、[decisions/0004-trailmap-native-only.md](decisions/0004-trailmap-native-only.md)、[../tools/README.md](../tools/README.md)。

---

## 0. 结论摘要

1. **渲染链路决定"穿山"的性质**：探索/预览/专注均为 2D MapLibre 矢量地图（WGS84 坐标，Web Mercator 投影）；专注页是"伪 3D"（tilt 50° + hillshade/color-relief 栅格地形阴影，**没有 3D 地形网格**）；3D 地球只做探索总览、**不画路线**（WebView 3D 栈已于 2026-12-21 下线，ADR-0004）。因此本项目不存在 3D 深度裁切意义上的"穿山"，用户看到的穿山/穿墙来自 **2D 折线几何本身**：点太稀、单段太长、两点间直接连线切过山脊/悬崖/建筑，以及潜在的坐标系偏移（GCJ-02 混入）。
2. **现状数据体检**：`routes.json` 共 36 条、6658 点、646 KB。
   - **4 条是示意折线**：`wugongshan-classic`（12 点 / 几何 9.8km vs 声明 24.6km，比 0.40）、`gedisi-canyon`（5 点 / 3.9 vs 10.0，0.39）、`yubeng-trek`（7 点 / 7.1 vs 26.0，0.27）、`kula-kangri`（7 点 / 39.8 vs 110.0，0.36）。
   - **32 条"真值"路线仍普遍过粗**：6595 段中 3547 段（54%）>150m、1497 段（23%）>300m；**9 条存在 ≥3km 的单段直线**（TMB 19.36km、Santa Cruz 15.02km、Inca 12.96km、Tiger Leaping 5.72km、West Highland 5.42km、Overland 5.06km、Camino 4.56km、Fitz Roy 4.37km、Huangshan 3.98km），另有 2 条 2–3km（Larapinta 2.85km、Laugavegur 2.05km）。
3. **根因不是"地图画错了"，而是数据管线缺 4 道关**：
   - `new-route-pipeline.mjs` 的 `stitchRel` 按 relation 成员顺序硬拼 way，无端点连通图、无断点检测、无环线闭合 → 产生 19km 级跳跃；
   - DP 抽稀（tol 15–30m）只控"偏离原线不超过 tol"，**不控简化后单段长度** → 回头弯/街角被拉直；
   - `route-check.mjs` 的 L1 只看"总长 / 声明里程"比值，跳跃段会被总长掩盖；L2 又把轨迹抽稀成 80 个途经点请求 BRouter，**把跳跃段一起合理化**，所以 19km 跳跃仍能 PASS；
   - 专注页 `densifyTrack()` 对所有路线做 Catmull-Rom 加密（10 子段/腿），对稀疏示意线是"凭空造形"，对真实轨迹会"抹圆"回头弯（漫游模式已因同样原因跳过加密）。
4. **改进主线**：数据契约 v2（provenance 可选字段）→ 拓扑拼接 + 官方/授权 GPX 优先 → 统一 DEM 高程 → "容差 + 最大段长"双约束简化 → 渲染按需加密 → L1 几何门禁进 CI → 运行时校验补几何项。
5. **新增 20 条**（亚洲 6 / 欧洲 5 / 美洲 4 / 非洲 3 / 大洋洲 2；一日 9 条、两日/多日 11 条）：其中 **12 条已预检确认有 OSM `route=hiking` relation**；其余 8 条中 5 条已确认无 relation（上高地、京那巴鲁、阿卡特南戈、肯尼亚山、贝塞根），3 条因 Overpass 超时待 B1 重试（西米恩、德拉肯斯堡、三海角），全部需官方/授权 GPX 预检，不通过即从备用池替换（见 §5）。每条都走"双真值交叉 + DEM 复核 + 目视"三关。
6. **分 6 批执行**：B0 修旧数据与门禁 → B1 管线升级 → B2 入库 10 条 → B3 入库 10 条 → B4 内容/多语言/封面/同步 → B5 发布前全量验收。每批独立提交、独立回滚；`assets/data/*.json` 属共享文件，必须串行（见 [agent-workflow.md](agent-workflow.md) §2）。

### 0.1 执行进度与偏差裁定（2026-12-28，B0 收口）

| 批次 | 状态 | 实测结果 / 剩余 |
|---|---|---|
| **B0** | ✅ 完成 | 4 条旧示意线清零：武功山、雨崩由 OSM relation 重建（A/terrarium），格底斯、库拉冈日无可靠真值连同覆盖层、封面、署名、地标、叙事、首页引用一并删除；9 条 ≥3km 跳跃段全部修复；34 条 `route-quality --offline` **0 FAIL / 0 WARN**（maxSeg 58m、比值 0.991–1.014、37222 点、1.65 MB）；`isDenseTrack` + `TrailCatalog.validate()` 几何硬校验已落地；`route-quality.mjs --offline` 已接入 `tools-ci.yml`；Web 数据/索引/版本戳已同步；9 处旧断言与 2 张海拔剖面 Windows golden（武功山/雨崩 DEM 变更属预期视觉变化）已对齐，由 GitHub Actions 云端全量复验。 |
| **B1** | 🟡 预检完成；旧线升 A 待做 | ✅ 工具与 7 项 fixture 单测；✅ 20 条候选真值预检完成（见 §0.2）：10 条原候选有可用 relation，10 条无 relation/relation 不完整已用备用池替换；⬜ 25 条旧 BRouter 单源路线升级为 OSM relation / 官方 GPX + 统一 terrarium DEM。 |
| **B2** | ✅ 完成 | 新增 10 条入库（含 `huayhuash-circuit` 设为 `pro` 恢复三档权益）；封面、三语覆盖层、短地名、署名已同步。 |
| **B3** | ✅ 完成 | 后 10 条新路线入库；全库 54 条、54215 点、2.42 MB，`route-quality --offline` 0 FAIL / 0 WARN。 |
| **B4** | ✅ 完成 | 20 条 en/ja/zh_Hant 覆盖层 + zh_XA 骨架；封面 20 张 1080×1350（132–389 KB）并登记 credit；`route_search_index.json` 54 条；`contentVersion` 已 stamp；Web 数据已同步。首页策划保持既有引用（新增路线可由探索/搜索进入）。 |
| **B5** | 🟡 云端门禁已绿；人工走查待完成 | ✅ SOP/契约/计划已更新；✅ GitHub Actions Flutter CI（analyze/test/golden/i18n/layers/coverage）、Tools CI、Web CI 全绿；⬜ 真机走查、`route-check --full` 联网复核（发布前人工执行）。 |

**B1–B4 执行与原计划的出入及裁定**（2026-12-28）：

1. **真值预检与替换（决策 4 选项 A）**：原 20 条中 10 条有可用 OSM relation（麦理浩径二段、玉山步道、济州偶来 7、林贾尼 Sembalun、胡瓦伊胡阿什、罗特本、马德拉 PR1、萨马利亚、菲姆沃罗豪尔斯、德拉肯斯堡）；其余 10 条（上高地—涸沢、京那巴鲁、阿卡特南戈、乌埃尔穆尔、西米恩、肯尼亚山、三海角、贝塞根、瓦尔博纳—泰斯、半圆顶）因无 relation 或 relation 仅为局部（半圆顶 relation 仅 3.2km 山顶段、Drakensberg 改用 Sentinel–Cathedral 54km 穿越 relation）不满足入库门槛，全部用 §5.3 备用池替换：开普勒步道、岩石墙步道、西海岸步道、贾斯珀天际线、瀑布关、天使降临峰、众神之路、奎拉因、哈德良长城、帝王谷环线。最终 54 条，分布为亚洲 4（中国香港/中国台湾/韩国/印尼）、欧洲 6、美洲 6、非洲 1、大洋洲 3；接受分布变化。
2. **缺口补齐**：济州偶来 7（4 处 29–453m）、菲姆沃罗豪尔斯（1 处 195m）、胡瓦伊胡阿什（3 处 2.4–8.6km 山谷段）、开普勒环线闭合、奎拉因环线闭合、西海岸步道 2 处 ≤48m 缺口使用 BRouter(OSM) 短连接补齐，其余为纯 relation 几何；全部再经 terrarium 30m DEM + 5m 迟滞 + 1.05 坡度限幅。
3. **往返/里程口径**：玉山主峰与天使降临峰按 relation 单程几何做原路往返（19.6km / 6.8km）；其余 `distanceKm` 一律取简化后几何实测（四舍五入 0.1km），与声明比 0.991–1.014。
4. **点预算**：54 条按 maxSeg ≤60m 必然超过原 4 万点上限（实测 54215 点）；`route-quality.mjs` 全库上限调整为 60000 点，`routes.json` 实测 2.42 MB 仍 ≤2.5 MB。
5. **MapRegion**：新增的葡萄牙/希腊并入 `europe`；韩国/印尼暂不新增大区枚举，Z0 按既有国家胶囊兜底（label 走内容层翻译），`trail_layers_test` 已同步断言。
6. **B1 旧线升 A**：25 条旧 BRouter 单源路线本次未逐条升级（需逐条 OSM relation/官方 GPX 采集），仍诚实标 B；待后续专项处理。

**B0 执行与原计划的出入及裁定**（原则：几何真值与诚实标注优先，不硬凑原预算）：

1. **25 条 BRouter 单源几何**：文档 §4.2 要求"BRouter 不得单独作为入库依据"；代码现状用 BRouter 把 25 条旧粗线全部重建到 ≤58m。裁定：**代码现状在 P0 几何止血上更好，文档质量分级更严格** → 保留几何，将这 25 条 `provenance.accuracyClass` 诚实降为 `B`（9 条 OSM relation 为 `A`），并把"B1 升级 A"写成明确待办（§8 决策 7）。
2. **高程口径**：9 条用 terrarium 30m + 5m 迟滞（并对 DEM 噪声尖峰做 1.05 坡度限幅），25 条沿用 BRouter `filtered ascend`（SRTM90m）。裁定：**文档的"统一 DEM"更好** → B1 统一 terrarium；B0 在 `quality.gainMethod` 与 SOP 中写明真实算法，不虚标。
3. **点预算**：文档原写 ≤3000 点/条、全库 ≤3.5 万点；实测 4 条长线 3539–3984 点、全库 37222 点，但 `routes.json` 仅 1.65 MB（远低于 2.5 MB 上限），且压缩点数会破坏 maxSeg ≤60m 与回头弯保留。裁定：**代码现状更好** → §4.3/§4.7 预算调整为 ≤4000 点/条、≤40000 点全库，并由 `route-quality.mjs` 强制。
4. **删除唯一 `pro` 路线 `kula-kangri`**：目录暂为 free32/iap2/pro0。裁定：不改动既有路线 `priceType`（影响用户权益）；`catalog_test` 改为动态总数，Pro 解锁分支用合成路由覆盖，**B2 新增 1 条 `pro` 新路线恢复三档**。
5. **CI 决策 #5**：确认 **Yes**，已接入 `tools-ci.yml`（并新增 `routes.json` 路径触发）。

---

## 1. 任务涉及什么领域？专业人士会怎么做？

| 领域 | 要解决什么 | 专业人士的做法 | 落到本项目 |
|---|---|---|---|
| **大地测量 / GIS 空间数据** | 坐标基准、投影、距离、偏移 | 全链路统一 **EPSG:4326（WGS84）**，渲染交给 Web Mercator（EPSG:3857）；长度用球面/椭球大地线（haversine 或 Vincenty/Karney），不用平面欧氏；数据入库声明 CRS；中国境内 GCJ-02 与 WGS84 有 **300–500m 非线性偏移**，BD-09 再叠加一次，必须转换后入库并用已知地标/OSM 路网复核 | 新增 `coordSystem` 固定 `WGS84`；禁止直接粘贴高德/腾讯/百度坐标；对中国路线做"与 OSM 路网/地标偏移中位数"检测 |
| **步道数据编辑 / 户外制图（OSM、步道机构）** | 哪条轨迹才是"真实路线" | 真值优先级：**官方步道机构 GPX/轨迹 > OSM `route=hiking` relation > 多源用户 GPX（核对起终点、走法、季节）> 路由引擎重算（BRouter/ORS，仅作参考）**；记录来源 URL、作者、许可（ODbL / CC BY）、下载日期；明确单程/环线/往返、是否含接驳/渡船/缆车、许可与封闭期；用 SAC/CAI 或里程+爬升给出难度 | 每条路线落 provenance；环线必须闭合；起终点与里程碑用真实地标坐标投影，不用地名搜索"大概位置" |
| **遥感 / DEM 高程** | 海拔与累计爬升是否可信 | 选 **Copernicus GLO-30**（30m，全球，优于 SRTM 的噪声/空洞）或 Mapzen terrarium（在线瓦片）；沿轨迹 10–30m 双线性采样；平滑 + 5m 迟滞算累计爬升；与 BRouter `filtered ascend` 交叉（±20%）；绝对海拔受 EGM96/EGM2008 基准影响，只展示不参与里程 | 统一 DEM 源与算法；`elevationGainM` 标注"估算"；高程只做音景/剖面，不影响专注里程（`kMetersPerFocusMinute = 100` 不变） |
| **地图渲染 / 可视化** | 折线贴不贴地、像不像真实山路 | LOD：低 zoom 简化、高 zoom 全精度；简化同时约束"垂距容差"和"最大段长"；保留高曲率点（回头弯）；线帽/线接用 round；平滑只用于展示性加密且要防过冲，真实轨迹不加密 | 专注页对真实轨迹**跳过 Catmull-Rom**（复用漫游的 `buildRoamTrack` 思路）；探索/预览直接用原始坐标；若未来上 3D 地形网格，再按 DEM 抬升轨迹并做深度测试 |
| **数据质量工程（QA）** | 如何保证最终 52–56 条都不出错 | 分层门禁：L0 schema/CRS → L1 几何拓扑（离线、确定性）→ L2 多真值对拍（BRouter / OSM relation / GPX）→ L3 人工目视（卫星/等高线/街景）；阈值量化；CI 跑离线层，联网层按发布节奏跑；每次改动 diff 审核 | 扩展 `route-check.mjs` L1 并接 CI；新增 `test/data/route_geometry_test.dart`；`TrailCatalog.validate()` 补几何硬校验 |
| **内容本地化 / 版权** | 最终 52–56 条 × 4 语言的文案与封面 | 单一真源 + 覆盖层；生成物不手改；封面统一 4:5、可商用许可（CC0/CC BY/PD/Pexels）、保留作者与来源；难度/季节/许可提示写进文案 | 新增 20 条走 `i18n.dart scaffold → 翻译 → check-content → pseudo → index → stamp`；封面 1080×1350，登记 `route_cover_credit.dart` |
| **户外安全 / 合规** | 不误导、不侵权 | 路线数据声明"虚拟行进参考、非导航"；标注许可/封闭/高海拔/渡河风险；OSM 衍生数据遵守 ODbL 署名与相同方式共享；GPX 使用前确认授权 | 保留并强化免责声明；路线详情展示数据来源与核对日期；高风险路线（Half Dome 抽签、Rinjani/Kinabalu/Yushan 许可、Huayhuash 高海拔）在 `bestSeason`/`intro` 写明 |

**专业流程一句话**：选线 → 取真值 → 拓扑拼接 → 坐标对齐 → DEM 高程 → 双约束简化 → 多源对拍 → 目视走查 → 记录 provenance → 入库 → 回归门禁。

---

## 2. 现状盘点（代码事实）

### 2.1 数据与契约

| 项 | 现状 | 位置 |
|---|---|---|
| 路线真源 | 36 条数组，字段：`id/name/englishName/region/country/countryCode/mountainRange/themes/themeCodes/regionParts/terrain/difficulty/distanceKm/elevationGainM/daysSuggested/coverImage/priceType/intro/bestSeason/disclaimer/coordinates[{lat,lng,ele}]/milestones[{name,km,icon,note,isFinish}]` | `focustrail_flutter/assets/data/routes.json` |
| 多语言覆盖层 | `en` / `ja` / `zh_Hant` 三份 `routes.json` 覆盖层（name/intro/bestSeason/disclaimer/country/region/mountainRange/themes/milestones name+note）；`zh_XA` 伪语言 | `assets/data/l10n/<locale>/routes.json` |
| 翻译契约 | `ContentSchema.routes` 声明可翻译字段；结构字段（`countryCode/terrain/themeCodes/regionParts`）不进覆盖层 | `lib/data/content/content_schema.dart` |
| 搜索索引 | `route_search_index.json`，由 `dart run tool/i18n.dart index` 生成 | `assets/data/route_search_index.json` |
| 内容版本 | `content_meta.json` 的 `contentVersion`，由 `dart run tool/i18n.dart stamp` 计算 7 份基线 JSON 的 sha256 前 12 位 | `assets/data/content_meta.json` |
| 封面 | `assets/images/route_cover_<id>.jpg`，实测 **1080×1350（4:5）**，单张约 0.4–0.6 MB；署名映射在 `routeCoverCredits` | `lib/features/explore/ui/route_cover_credit.dart` |
| 短地名 / 地标 | `trail_landmarks.json`：21 地标、6 区域预设、37 条短地名 | `assets/data/trail_landmarks.json` |
| 叙事 | 仅 10 条有专属 4 段叙事，其余走 `narrative_generic.json` 通用模板 | `assets/data/narrative_segments.json` |
| 运行时校验 | `TrailCatalog.validate()`：id 唯一、坐标非空且在范围内、里程碑首项 km=0、严格递增、末项 `isFinish`、封面 `assets/images/` 前缀、IAP 需 `priceYuan`。**不校验**几何长度比、单段长度、海拔连续性、CRS | `lib/domain/models/catalog.dart` |
| 首页策划 | 季节推荐/心情/编辑精选/世界书架按固定 routeId 引用（含 `kula-kangri`、`wugongshan-classic`、`yubeng-trek` 三条示意线） | `lib/features/home/ui/widgets/home_catalog_data.dart` |
| Web 镜像 | `web/lib/data/routes.json` 与 Flutter 逐字段一致；`web/scripts/sync-data.mjs` 复制，CI 跑 `check_web_data.mjs` + `git diff --exit-code` | `web/lib/data/`、`tools/check_web_data.mjs` |

### 2.2 生成与核对工具链

| 脚本 | 作用 | 现状缺口 |
|---|---|---|
| `tools/new-routes-data.mjs` | 30 条路线元数据（文案/主题/难度/里程碑锚点/Overpass 查询） | 新 20 条可复用同一结构 |
| `tools/new-route-pipeline.mjs` | Overpass relation 优先 → `stitchRel` 拼线 → 无则 Photon 锚点 + BRouter → DP 抽稀（tol 15–30m）→ 补高程 → 算里程/爬升 → 里程碑投影 | `stitchRel` 无拓扑/断点/环线闭合；DP 无最大段长；高程源混用 opentopodata SRTM90m；无 provenance；无质量报告 |
| `tools/rebuild_routes.mjs` | 用 BRouter 重建 6 条，DP tol 20m，`distanceKm` 取 BRouter `track-length` | 同上；只处理旧 6 条 |
| `tools/apply-new-routes.mjs` / `apply_routes.mjs` | 把草案写回 `routes.json`（改前备份到 `tools/.cache/backup/`） | 写入前不做几何门禁 |
| `tools/route-check.mjs` | L1 结构（总长比 0.85–1.18、里程碑）；L2 BRouter（≤80 途经点，P90≤40m/max≤120m）；L3 OSM relation / 本地 GPX / Open-Elevation 粗校验 | **未接 CI**；L1 不查单段跳跃/自交/海拔跳变；L2 抽稀途经点会掩盖跳跃；缓存摘要停留在 2026-12-01（`l2Status: skipped`） |
| `tools/verify_routes.mjs` | 生成人读明细报告 `tools/route-verification.md` | 需手动跑 |
| `tools/check_routes.mjs` | 面向旧 React 端，与 Flutter 无关 | 文档已标注不适用 |

### 2.3 渲染与消费链路

- `TrailMap`（`lib/shared/map/trail_map.dart` + 6 个 part）承载探索/预览/专注/足迹/回放；样式来自 `assets/mapstyles/`（`storybook_light` 默认），底图为 OpenFreeMap 矢量瓦片（WGS84）。
- 探索/预览：`buildRoutesGeoJson` 直接用 `route.coordinates` 画 `LineString`，不做加密。
- 专注：`_buildTrack` 先 `densifyTrack(route.coordinates)`（Catmull-Rom，10 子段/腿，12 点 → 约 111 点），再 `buildCumulativeTrack(densified, route.distanceKm)` 按声明里程整体缩放；已走/未走分段、里程碑位置、行者位置都沿这条缩放后的轨迹插值。**漫游模式已跳过加密**（`buildRoamTrack`），注释写明"避免街角被抹圆/切建筑"。
- 专注页 3D：`installFocusExtras` 装 AWS terrarium `raster-dem` + hillshade/color-relief，相机 tilt 50°，但**不建地形网格**（`FocusCamera` 注释："伪 3D 无地形网格"）。
- 地球：`features/explore/globe/` 是自绘 3D 球体（纹理/云/星场/国界），不绘制路线；缩放到 `handoffZoom` 后交接给 2D `TrailMap`。
- 首页：`homeSeasonalPicks` / `homeMoods` / `homeEditorialPickIds` / `homeWorldShelfIds` 固定引用路线 id。
- 视口过滤：`viewport_route_filter.dart` 按相机范围筛选可见路线，最终 52–56 条全球分布需回归其性能与 pin 布局。

### 2.4 校验与测试现状

- `test/data/catalog_test.dart` 两处硬编码 `hasLength(36)`；`test/shared/map_registry_test.dart`、`trail_layers_test.dart` 用 `catalog.routes.length` 动态断言。
- `test/data/content_overlay_test.dart` 校验覆盖层与基线对齐。
- CI：`flutter-ci.yml` 跑 analyze/test/golden；`web-ci.yml` 跑 `check_web_data.mjs` + `sync-data.mjs` + build；**`route-check.mjs` 不在任何 workflow**。
- `docs/地图检查.md` 仍写"10 条静态目录数据"，与 36 条现状不符；§8 的核对日期/结论均为"待补"。

---

## 3. 问题清单（带证据）

| 编号 | 级别 | 问题 | 证据 | 影响 | 处理批次 |
|---|---|---|---|---|---|
| Q1 | P0 | 4 条路线是示意折线 | 见 §0 与附录 A：点 5–12 个，几何/声明比 0.27–0.40；`route-check` 缓存判 WARN | 直线穿山；`buildCumulativeTrack` 按 2.5–3.7 倍缩放，里程碑落点错位；首页三个推荐位展示的正是示意线 | B0 |
| Q2 | P0 | 9 条路线含 ≥3km 单段跳跃 | TMB 末段 19.36km（Trient→Les Houches 缺段/接驳被画成直线）；Santa Cruz 15.02km（第 3 段）；Inca 12.96km（末段）；Tiger 5.72/3.37km；Overland 5.06/5.02km（重复段）；Camino 4.56km 等 | 肉眼可见的穿山直线；里程被跳跃段"凑够" | B0 |
| Q3 | P0 | 点距系统性过粗 | 32 条真值路线 6595 段：3547 段 >150m、1497 段 >300m；平均点距 200–350m（TMB 233m、WHW 335m、Camino 723m） | zoom 13–15 时之字形被拉直、街角切建筑；"穿墙"观感 | B0/B1 |
| Q4 | P0 | 专注页对所有路线做 Catmull-Rom 加密 | `trail_map.dart:_buildTrack` 无稀疏判断；`densifyTrack` 每腿插 10 点 | 真实轨迹回头弯被抹圆、可能过冲；与漫游 `buildRoamTrack` 的既有结论矛盾 | B0 |
| Q5 | P0 | L1/L2 抓不到跳跃段 | L1 只比总长；L2 `thin(route.coordinates, 80)` 把跳跃端点当途经点，BRouter 也绕 19km，双方"一致"→ PASS | 门禁失效，坏数据持续入库 | B0 |
| Q6 | P1 | 无坐标系守卫 | 全链路 WGS84；中国境内高德/腾讯为 GCJ-02（偏移 300–500m）、百度 BD-09 | 若从国内平台取点会整体偏移约 500m，且非线性、无法靠平移修正 | B1 |
| Q7 | P1 | 高程来源与算法不统一 | BRouter `filtered ascend`、opentopodata SRTM90m、Open-Elevation SRTM 250m 混用；`new-route-pipeline` 抽稀后才补高程；未记录 DEM 源 | 累计爬升口径不一致、系统性低估；无法复核 | B1 |
| Q8 | P1 | 里程碑投影依赖地名搜索 | `new-route-pipeline` 用 Photon 搜索里程碑地名再 `kmAlong`；搜错同名地会落错位置 | 里程碑偏到错误位置；末项对齐掩盖中间偏差 | B1 |
| Q9 | P1 | 门禁不在 CI、SOP 过期 | workflow 无 `route-check`；`地图检查.md` 仍写 10 条；summary 为 2026-12-01 且 `l2Status: skipped` | 数据质量不可持续，回归靠人记 | B0/B5 |
| Q10 | P1 | 数据体积与内容工作量被低估 | 646 KB / 6658 点；若 20 条按 60m 段长上限，约新增 1.2–2.0 万点；封面 1080×1350 约 0.5 MB/张 → +10 MB | 启动解析与包体增长；封面需压缩与 4 语言翻译 | B1/B4 |
| Q11 | P2 | 测试硬编码 36 | `catalog_test.dart` 两处 `hasLength(36)` | 加路线必改测试，易漏 | B2 |
| Q12 | P2 | 运行时校验无几何项 | `validate()` 只查结构 | 坏数据可随包发布 | B0（数据修完后启用） |

---

## 4. 改进方案（技术设计）

### 4.1 数据契约 v2（可选 provenance 字段）

**已确认采用**：在 `routes.json` 每条上新增**可选**字段（Dart `Route.fromJson` 忽略未知键，向后兼容；覆盖层不翻译这些字段）：

```json
{
  "provenance": {
    "coordSystem": "WGS84",
    "geometrySource": "osm_relation | official_gpx | authorized_gpx | brouter",
    "sourceUrl": "https://www.openstreetmap.org/relation/12345",
    "sourceLicense": "ODbL | CC-BY-4.0 | park-gpx | ...",
    "sourceDate": "2026-12-20",
    "verifiedAt": "2026-12-27",
    "accuracyClass": "A | B | C",
    "demSource": "copernicus-glo30 | srtm90m | terrarium"
  },
  "quality": {
    "points": 1840,
    "maxSegmentM": 42,
    "geometryKm": 32.4,
    "gainMethod": "dem-hysteresis-5m"
  }
}
```

- 写入：`apply-new-routes.mjs` 合并；`route-check.mjs` 输出同口径指标。
- 消费：先不要求 App 读取；后续可在路线详情页展示"数据来源 / 最后核对日期 / 精度等级"。
- 契约同步：`docs/contracts/data-schema.md`、`web-data-sync.md`（web 镜像逐字段复制，天然带上）。

### 4.2 真值采集与拓扑拼接

1. **来源优先级**：官方/公园 GPX → OSM `route=hiking` relation（`out geom`）→ 两条独立用户 GPX 交叉一致 → BRouter 仅作补全与第二真值，**不得单独作为入库依据**。
2. **relation 拼接改为拓扑法**：
   - 取 relation 全部 way 几何，按端点距离 ≤ 5m 建图；优先从 relation 的 `from`/`to` 或起终点地标附近节点出发，贪心/最短路走完主链；
   - 检测断点：相邻 way 端点距离 > 50m 记为 gap；gap 必须用另一真值补齐，否则拒绝入库；
   - 环线：首尾距离 ≤ 100m 时显式闭合，禁止"末点跳回起点"；
   - 去重：连续重复 way/点、往返重叠段只保留一次（Overland 的 5km 往返跳跃即此类）；
   - 支线：relation 含多条支线时只取主线（按 `role=main`/名称/里程最长且连通），其余忽略。
3. **官方 GPX 导入**：新增 `tools/import-gpx.mjs`，解析 GPX（含 `trkseg` 多段），统一成 `[{lat,lng,ele}]`，记录来源与许可；多段 GPX 同样走断点检测。
4. **里程碑**：优先用官方地标/OSM 命名节点坐标（人工确认），`kmAlong` 投影后校验"地标到轨迹距离 ≤ 50m"；不依赖 Photon 模糊搜索。
5. **新增管线脚本**：`tools/route-ingest.mjs`（采集+拼接+简化+DEM+质量报告，输出到 `tools/.cache/new-routes/<id>.json`），`tools/route-quality.mjs`（离线门禁，见 4.7），`tools/apply-new-routes.mjs` 扩展为读取 provenance/quality。

### 4.3 简化、重采样与点距预算

- **双约束简化**：先 DP（容差 ≤ 8m，城区 ≤ 5m），再对每条简化后线段检查长度；> 60m 时从原轨迹补点（按原轨迹里程等分插回），保证 **maxSegment ≤ 60m**；回头弯处（转角 > 90°）强制保留顶点。
- **点上限（B0 修订）**：每条 ≤ 4000 点、全库 ≤ 4 万点、JSON ≤ 2.5 MB。原 ≤3000 点/≤3.5 万点预算在 178km Camino 等长线上与"maxSeg ≤60m + 回头弯保留"冲突（178000/60 ≈ 2967 点，无余量容纳高曲率顶点）；B0 实测 4 条长线 3539–3984 点、全库 37222 点、1.65 MB，几何质量更好且体积仍远低于上限。
- **坐标精度**：lat/lng 保留 5 位小数（约 1.1m），ele 取整米；较现状 7 位小数可省约 25–30% 体积。
- **禁止**：用 `thin()` 抽稀后的点做最终数据；用直线连接 gap；用 Catmull-Rom 生成新几何。

### 4.4 高程

- 统一 **Copernicus GLO-30**（离线瓦片/COG）或 Mapzen terrarium（在线）沿最终几何每 20–30m 双线性采样；`ele` 取整米。
- 累计爬升：5m 迟滞（或 3 点平滑 + 1m 阈值），只累加正向增量；与 BRouter `filtered ascend` 对比，偏差 > 20% 时人工复核。B0 的 9 条 terrarium 重建另施加 1.05 坡度限幅抑制 30m DEM 悬崖噪声尖峰；B1 统一 DEM 时优先用更稳的平滑+迟滞替代硬限幅。
- 记录 `demSource` 与 `gainMethod`；`elevationGainM` 在 UI 标注"估算"；不参与任何里程/速度计算。

### 4.5 坐标系与偏移守卫

- 数据入库强制 `coordSystem: WGS84`；工具链不接受未声明 CRS 的输入。
- 中国路线（含港澳台）：与 OSM 路网/已知地标做残差检测——若轨迹整体相对 OSM 步道/地标偏移中位数 > 50m 且呈系统性方向，判为 GCJ-02/BD-09 嫌疑，拒绝入库并提示转换（GCJ-02 → WGS84 用公开逆算法，转换后再复核）。
- 边界情况：跨 180° 经线（本批无）、高纬（冰岛/挪威）长度用球面公式；Web Mercator 仅用于渲染，不参与长度计算。

### 4.6 渲染：按需加密与 LOD

- `_buildTrack`：当 `route.coordinates` 已足够密（`maxSegment ≤ 60m` 或点数 ≥ 里程×15）时**跳过 `densifyTrack`**，直接用原始坐标；仅对遗留稀疏线保留加密（B0 修完 4 条后，官方路线可全部跳过）。与漫游 `buildRoamTrack` 口径统一。
- 探索/预览：保持原始坐标；地图样式确保 `line-cap/line-join: round`。
- 若未来上 3D 地形网格：按 DEM 抬升轨迹顶点 + 深度测试 + 沿线贴地采样（本计划不做）。

### 4.7 质量门禁（L1 扩展，离线、确定性）

在 `route-check.mjs` L1 增加（并新增 `tools/route-quality.mjs` 供 CI 调用）：

| 检查 | 阈值 | 判定 |
|---|---|---|
| 单段长度 | > 150m WARN；> 300m FAIL；> max(120m, 5×相邻 10 段中位数) 判为跳跃 FAIL | FAIL 阻断 |
| 几何/声明里程比 | 0.98–1.02（原 0.85–1.18） | 超出 FAIL |
| 环线闭合 | 首尾 ≤ 300m 且末段 > 300m | FAIL |
| 连续重复点 | 连续 0m 段 | WARN |
| 海拔坡度 | 单段 |Δele|/长度 > 1.2（约 50°）或 Δele > 250m | FAIL |
| 里程碑 | 首 0、严格递增、末项 = distanceKm ±0.1、相邻 ≥ 0.5km、末项 isFinish | FAIL |
| 自交 | 非相邻段相交次数（环线/8 字允许，仅报告） | 报告 |
| 覆盖 | 与现有路线重合 > 30% 里程 | WARN（防重复入库） |

- CI：✅ **已接入** `tools-ci.yml` 的 `node tools/route-quality.mjs --offline`（纯离线，秒级），并新增 `focustrail_flutter/assets/data/routes.json` 路径触发；`route-check.mjs --full` 保留为发布前/季度人工复核。
- 运行时：✅ **已实现** `TrailCatalog.validate()` 追加 `coordinates.length ≥ 2`、`maxSegment ≤ 300m`、几何/声明比 0.97–1.03（轻量 O(n)）。

### 4.8 内容、多语言与封面流水线

每条新路线需完成：
1. `routes.json` 基线（中文）+ `themes`/`themeCodes`/`terrain`（TerrainTag 枚举：forest/meadow/creek/scree/snow/alpine/montane/lowland/camp/village/pass/peak）/`regionParts`/`difficulty`/`daysSuggested`/`bestSeason`/`disclaimer`/`intro`；
2. `milestones` 3–6 个（首 start、末 peak + isFinish），名称/note 写实；
3. 封面 `assets/images/route_cover_<id>.jpg`（1080×1350，压缩到 200–400 KB，CC0/CC BY/PD/Pexels，登记 `route_cover_credit.dart`）；
4. 覆盖层 `en`/`ja`/`zh_Hant` 三份 + `zh_XA` 伪语言；
5. `dart run tool/i18n.dart check-content` → `pseudo` → `index` → `stamp`；
6. 短地名 `routeShortPlaceLabels`（`trail_landmarks.json`）与可选地标；
7. `web/scripts/sync-data.mjs` 同步 `web/lib/data`；
8. `catalog_test.dart` 数量断言改为最终路线数（52–56，或改为读数据长度）。

### 4.9 兼容与回滚

- 不改现有 36 条 id（用户进度、成就、首页策划、快照都按 id 解析）；新增路线只追加。
- `routes.json` 改动前备份到 `tools/.cache/backup/`；每批一个提交，回滚用 `git revert`；数据回滚同时回滚 `web/lib/data` 与 l10n 覆盖层。
- 若新路线入库后发现质量问题：先改数据，不删 id。
- **4 条旧示意路线（武功山、格底斯、雨崩、库拉冈日）**：优先替换为同区域可信路线；无合适替换则直接删除。删除清单：`routes.json` 条目、`assets/data/l10n/*/routes.json` 覆盖层、封面 `route_cover_<id>.jpg` 与 `route_cover_credit.dart` 署名、`trail_landmarks.json` 中该路线地标与 `routeShortPlaceLabels`、`narrative_segments.json`（如有）、`route_search_index.json`、`web/lib/data` 同步、`home_catalog_data.dart` 的策划引用（季节/心情/编辑精选/世界书架，缺失 id 会跳过但需清理）、`catalog_test` 等断言。
- 删除 id 的历史影响：本地 `treks` / `focus_sessions` 中引用该 id 的记录仍保留，但归档报告 `trek_report_view.dart` 会走 `_MissingReport` 兜底（显示"路线缺失"）；发布说明需注明。替换路线沿用新 id，不复用旧 id。

---

## 5. 新增 20 条路线选型

### 5.1 选型标准

- **景色辨识度**：有单一强视觉符号（雪峰/火山口/海崖/红叶/冰川/云海），适合封面与专注场景；
- **地理多样性**：亚洲 6（含中国 2）、欧洲 5、美洲 4（拉美 3）、非洲 3、大洋洲 2；避免与现有 36 条同国同质（如日本已有富士/熊野/中山道，新选上高地；意大利已有三峰/五渔村/AV1，新选众神之路作备选）；
- **强度梯度**：一日 9 条（6–22km）+ 两日/多日 11 条（2–10 天），覆盖 30 分钟到数小时专注；
- **真值可得**：已确认 OSM relation 的优先；无 relation 的必须有官方/授权 GPX（B1 预检，不通过即换备用）；
- **许可与安全**：可合法获取轨迹与封面；抽签/许可/高海拔/渡河风险写进文案。

### 5.2 入选 20 条（草案 id）

| # | id | 路线 | 国家/地区 | 里程 / 天数 | 强度 | 景色亮点 | 真值路径（预检） | 风险/备注 |
|---|---|---|---|---|---:|---|---|---|
| 1 | `maclehose-sec2` | 麦理浩径第二段 | 中国香港 | 13.5 km / 1 天 | 一日 | 西贡海湾、六角岩柱、沙滩 | OSM relation ✓（第 2 段） | 假日人多；起点北潭涌、终点北潭凹 |
| 2 | `yushan-main-peak` | 玉山主峰步道 | 中国台湾 | 21.8 km 往返 / 2 天 | 两日 | 3952m 东亚最高峰、云海日出 | OSM relation ✓（玉山步道） | 需入园/入山许可与排云山庄抽签 |
| 3 | `jeju-olle-7` | 济州偶来小路第 7 段 | 韩国济州 | ~15 km / 1 天 | 一日 | 火山海岸、独立岩、松林 | OSM relation ✓（19 条偶来 relation） | 海边风大；以 relation 实测里程为准 |
| 4 | `rinjani-sembalun` | 林贾尼火山（Sembalun 线） | 印尼龙目 | ~25 km / 3 天 | 多日 | 火山口湖、火山口脊 | OSM relation ✓（Sembalun/Senaru/Timbanuh 3 条） | 需向导/许可；旱季出行 |
| 5 | `kamikochi-karasawa` | 上高地—涸沢 | 日本长野 | ~20 km / 2 天 | 多日 | 北阿尔卑斯冰斗、红叶、山屋 | OSM 无 relation（0 条）→ 官方/授权 GPX + BRouter 二级 | 山屋预约；冬季封山 |
| 6 | `kinabalu-summit` | 京那巴鲁山 | 马来西亚沙巴 | ~17 km / 2 天 | 多日 | 4095m 花岗岩峰、云海 | OSM 无徒步 relation（仅 2 条赛事）→ 官方/授权 GPX + BRouter | 需许可/向导；床位紧张 |
| 7 | `huayhuash-circuit` | 环胡瓦伊胡阿什 | 秘鲁 | ~130 km / 8–10 天 | 多日 | 雪峰群、冰川湖 | OSM relation ✓（3 条，含 Circuito de Huayhuash） | 高海拔 4000m+；需适应 |
| 8 | `huemul-circuit` | 乌埃尔穆尔环线 | 阿根廷 | ~60 km / 4 天 | 多日 | 巴塔哥尼亚冰原、别德马湖 | OSM relation ✓（Vuelta al Huemul） | 过河与天气窗口；需登记 |
| 9 | `acatenango-volcano` | 阿卡特南戈火山 | 危地马拉 | ~13 km / 2 天 | 两日 | 富埃戈火山喷发夜景 | OSM 无 relation（0 条）→ 官方/授权 GPX + BRouter 二级 | 需向导；夜间低温 |
| 10 | `half-dome` | 半圆顶 | 美国优胜美地 | ~22 km / 1 天 | 一日 | 花岗岩穹顶、峡谷 | OSM relation ✓（Half Dome Trail） | 抽签许可；缆绳季 |
| 11 | `simien-geech-chenek` | 西米恩山（Geech–Chenek） | 埃塞俄比亚 | ~35 km / 3–4 天 | 多日 | 高原崖壁、狮尾狒 | 待预检（Overpass 超时，B1 重试；授权 GPX 优先） | 需向导/许可；高海拔 |
| 12 | `drakensberg-tugela` | 德拉肯斯堡 Amphitheatre / Tugela Falls | 南非 | ~12 km / 1–2 天 | 一日 | 世界级瀑布、千尺崖壁 | 待预检（Overpass 超时，B1 重试） | 天气多变；许可/停车 |
| 13 | `mount-kenya-lenana` | 肯尼亚山 Point Lenana | 肯尼亚 | ~40 km / 4 天 | 多日 | 赤道雪峰、冰斗 | OSM 无 relation（0 条）→ 官方/授权 GPX + BRouter 二级 | 需向导/许可；高海拔 |
| 14 | `routeburn-track` | 罗特本步道 | 新西兰 | ~32 km / 2–3 天 | 多日 | 峡湾雨林、高山湖 | OSM relation ✓（GW-06，32km） | Great Walk 需预订 |
| 15 | `three-capes` | 三海角步道 | 澳大利亚塔斯马尼亚 | 48 km / 4 天 | 多日 | 海崖、柱状玄武岩 | 待预检（Overpass 超时；官方 GPX 优先） | 需预订、限流 |
| 16 | `besseggen-ridge` | 贝塞根山脊 | 挪威 | ~14 km / 1 天 | 一日 | 峡湾与双湖 | OSM 无 relation（0 条）→ DNT/授权 GPX + BRouter | 夏季人多；部分路段陡 |
| 17 | `madeira-pr1` | 马德拉 PR1 峰顶步道 | 葡萄牙 | ~11 km / 1 天 | 一日 | 云海山脊、火山岛 | OSM relation ✓（PR1.2；需拼接 PR1.1/1.3） | 查路段封闭；接驳 |
| 18 | `samaria-gorge` | 萨马利亚峡谷 | 希腊克里特 | ~16 km / 1 天 | 一日 | 欧洲最长峡谷、铁门 | OSM relation ✓（Samaria Gorge Trail，16km） | 需预约；末班船 |
| 19 | `fimmvorduhals` | 菲姆沃罗豪尔斯 | 冰岛 | ~25 km / 1 天 | 一日 | 火山岩、冰川、瀑布 | OSM relation ✓（Fimmvörðuháls） | 天气/积雪；需接驳 |
| 20 | `valbona-theth` | 瓦尔博纳—泰斯 | 阿尔巴尼亚 | ~16 km / 1 天 | 一日 | 诅咒山脉、山谷 | OSM relation ✓（5 条，Theth/Valbona 段） | 路况/住宿；旺季人多 |

> 说明：里程为常见口径，**入库时一律以最终几何实测为准**（`distanceKm` = 几何长度，四舍五入 0.1km）；表内无 relation / 待预检的 8 条路线，必须在 B1 通过"官方/授权 GPX（或两条独立 GPX 交叉）+ BRouter 第二真值"后才入库；拿不到真值即按已确认口径（§8 第 4 项，选 A）用 §5.3 备用池替换，不硬上、不降级标注。

**分布校验**：亚洲 6（中国 2、日本 1、韩国 1、印尼 1、马来西亚 1）／欧洲 5／美洲 4（拉美 3 + 美国 1）／非洲 3／大洋洲 2。一日 9 条、两日 2 条、多日 9 条（两日归入多日则 11 条）。

### 5.3 备用池（已确认 relation 或高置信候选）

| 路线 | 国家/地区 | 里程 | 真值预检 | 备注 |
|---|---|---|---|---|
| 开普勒步道 Kepler Track | 新西兰 | 60 km / 3–4 天 | OSM relation ✓（GW-08） | 多日替代 |
| 岩石墙 Rockwall Trail | 加拿大 | 54 km / 3–4 天 | OSM relation ✓ | 多日替代 |
| 西海岸步道 West Coast Trail | 加拿大 | 75 km / 5–7 天 | OSM relation ✓ | 需许可 |
| 天际线步道 Skyline Trail（Jasper） | 加拿大 | 44 km / 2–3 天 | OSM relation ✓（44.1km 全程） | 注意区分 7km 日线 |
| 瀑布关 Cascade Pass | 美国 | 19 km / 1 天 | OSM relation ✓ | 一日替代 |
| 天使降临 Angels Landing | 美国 | 8 km / 1 天 | OSM relation ✓ | 需抽签 |
| 众神之路 Sentiero degli Dei | 意大利 | 8 km / 1 天 | OSM relation ✓（2 条） | 欧洲一日替代 |
| 奎拉因 Quiraing | 英国苏格兰 | 6.3 km / 1 天 | OSM relation ✓ | 欧洲一日替代 |
| 哈德良长城步道 | 英国 | 135 km / 6–7 天 | OSM relation ✓（134.5km） | 多日替代 |
| 帝王谷环线 Kings Canyon Rim Walk | 澳大利亚 | 6 km / 1 天 | OSM relation ✓ | 大洋洲一日替代 |
| 麦理浩径其他段 / 偶来其他段 / 玉山其他步道 | 中国香港/韩国/中国台湾 | — | OSM relation ✓ | 同区域替换 |
| 三峰山/五渔村等已有路线 | — | — | 已有 | 不重复 |

待预检备用：GR20（法国科西嘉，180km）、特里格拉夫七湖谷（斯洛文尼亚）、卡雷斯峡谷（西班牙）、Ala-Kul（吉尔吉斯斯坦）、梅斯蒂亚—乌树故里（格鲁吉亚）。

---

## 6. 执行批次

> 约定：Flutter 命令在 `focustrail_flutter/` 下执行；`assets/data/*.json`、`web/lib/data/*` 属共享文件，批次必须串行。每批独立提交/回滚。

### B0 修旧数据 + 几何门禁（P0，先做）✅ 已执行（详见 §0.1）

- 范围：
  1. 用官方/授权 GPX + 卫星目视重建 4 条示意折线（武功山、格底斯、雨崩、库拉冈日）；**已确认口径**：拿不到可靠真值 → 优先用同区域可信路线替换（沿用新 id），无合适替换则**直接删除该路线**并清理全部引用（见 §4.9 删除清单）；**不得保留示意折线，也不得降级标注"示意"继续展示**。
  2. 修 9 条 ≥3km 跳跃段（TMB 末段 Trient→Les Houches 缺段/接驳、Santa Cruz/Inca 跳跃段、Tiger 两段、Overland 往返重复、Camino 长段、Fitz Roy、Huangshan）；补点至 maxSegment ≤ 60m。
  3. 扩展 `tools/route-check.mjs` L1（§4.7 表）+ 新增 `tools/route-quality.mjs`（离线）；`tools CI` 接入。
  4. `trail_map.dart:_buildTrack` 按需跳过 Catmull-Rom；补单测。
  5. 数据修完后，`TrailCatalog.validate()` 追加几何硬校验；`catalog_test.dart` 增加"全部路线无 >300m 段、比值 0.97–1.03"。
- 改动文件：`tools/route-check.mjs`、`tools/route-quality.mjs`（新）、`tools/README.md`、`.github/workflows/*`、`focustrail_flutter/assets/data/routes.json`、`lib/shared/map/trail_map.dart`、`lib/domain/models/catalog.dart`、`test/data/catalog_test.dart`、`test/shared/map/*`、`docs/地图检查.md`、`docs/contracts/data-schema.md`、`web/lib/data/routes.json`（同步）。
- 验收：
  - `node tools/route-quality.mjs --offline` 全库 0 FAIL（允许 WARN 仅自交/覆盖类）；
  - `node tools/route-check.mjs --offline` 无 WARN；
  - `cd focustrail_flutter && flutter test test/data test/shared/map test/domain` 通过；`dart run tool/check_layers.dart` 通过；
  - `node tools/check_web_data.mjs` 通过；`node web/scripts/sync-data.mjs` 后无 diff。
- 回滚：`git revert`；`routes.json` 从 `tools/.cache/backup/` 恢复。

### B1 管线升级（P1）🟡 工具已落地，真值升级待执行

- 范围：`tools/route-ingest.mjs`（拓扑拼接 + GPX 导入 + DEM 采样 + 双约束简化 + provenance/quality 输出）、`tools/route-quality.mjs` 完善、`tools/import-gpx.mjs`；合成 fixture 单测（断点/反向 way/重复 way/环线/GCJ-02 偏移）；`new-route-pipeline.mjs` 标注为历史脚本或收敛到 ingest。
- 验收：fixture 全通过；对 B0 的 36 条重跑 `route-ingest --check` 输出与现状一致（比值 1.00、maxSeg ≤ 60m）；对 8 条无 relation / 待预检路线完成真值预检（5 条已确认无 OSM relation，需拿官方/授权 GPX；3 条重试 Overpass）并给出结论。
- 回滚：脚本新增不影响运行期；单独 revert。

### B2 入库前 10 条（亚洲 6 + 大洋洲 2 + 非洲 2）

- 范围：§5.2 的 #1–#6、#14–#15、#11–#12（共 10 条，按预检结果可替换）；写入 `routes.json` + 3 语言覆盖层 + 封面 + 短地名；`catalog_test` 数量改为最终路线数（52–56）。
- 验收：每条过 §7 单条门槛；`route-quality --offline` 0 FAIL；`i18n.dart check-content` 0 错；`catalog_test` 通过；`sync-data.mjs` 后 `check_web_data` 通过。
- 回滚：按提交 revert；`web/lib/data` 与覆盖层同提交回滚。

### B3 入库后 10 条（欧洲 5 + 美洲 4 + 非洲 1）

- 范围：§5.2 的 #7–#10、#13、#16–#20（共 10 条）。
- 验收/回滚同 B2。

### B4 内容、多语言、封面与体验

- 范围：补齐 20 条 `en`/`ja`/`zh_Hant` 翻译与 `zh_XA` 伪语言；`i18n.dart index` 重建搜索索引；`stamp` 更新 `contentVersion`；封面压缩到 200–400 KB 并登记 credit；首页策划/世界书架是否纳入新路线（产品确认）；路线详情展示 provenance（可选）。
- 验收：四语言 + 伪语言 `check-content` 0 错；搜索索引含最终路线数（52–56）多语言名；`content_meta.json` 更新；封面全部 1080×1350 且 credit 完整；golden 有预期说明。

### B5 发布前验收与文档收口

- 范围：`node tool/run_gates.mjs --skip-builds`（或 CI 全量）；`node tools/route-check.mjs --full` 复核（含联网缓存）；真机走查探索/专注/首页/搜索/商店；更新 `docs/地图检查.md`（最终路线数 52–56、新阈值、核对日期）、`docs/contracts/data-schema.md`、`docs/contracts/web-data-sync.md`、`tools/README.md`、本计划状态。
- 验收：见 §7；`node tools/check_docs_links.mjs` 0 断链；CI 绿。

---

## 7. 验收标准（量化）

**单条路线（入库门槛）**

| 项 | 门槛 |
|---|---|
| L1 结构 | 0 FAIL；id 唯一；坐标合法；里程碑首 0、严格递增、末项 = distanceKm ±0.1 且 `isFinish` |
| 几何/声明里程比 | 0.98–1.02（`distanceKm` 由几何长度得出） |
| 最大段长 | ≤ 60m（任何段 > 150m 视为未通过） |
| 海拔坡度 | 无单段 |Δele|/长度 > 1.2 或 Δele > 250m |
| 真值对拍 | 有 OSM relation：覆盖 ≥ 90% 且 P90 ≤ 30m；有 GPX：P90 ≤ 15m、max ≤ 60m；BRouter 仅作第二真值 |
| 高程 | DEM 重算爬升与声明比 0.8–1.2；与 BRouter 比 ±20% |
| 偏移 | 与 OSM 路网/地标偏移中位数 ≤ 50m（中国路线必检） |
| 目视 | zoom 12–16 叠加卫星/等高线无穿山、穿墙、断线、错位；起终点与里程碑落点距真值 ≤ 100m |
| 数据量 | ≤ 4000 点/条；lat/lng 5 位小数；封面 1080×1350、200–400 KB |

**全库（交付门槛）**

- 最终 52–56 条路线（4 条旧路线全部替换则 56，全部删除则 52，混合按实计）；`route-quality --offline` 0 FAIL；`route-check --full` 无 `高置信·有问题`；
- `TrailCatalog.validate()` 0 错误；`flutter test test/data` 通过；
- 4 语言 + 伪语言 `i18n.dart check-content` 0 错；`route_search_index.json` 含最终路线数（52–56）；`content_meta.json` 已 stamp；
- `node tools/check_web_data.mjs` 通过；`web/scripts/sync-data.mjs` 后 `git diff --exit-code -- web/lib/data` 无 diff；
- `routes.json` ≤ 2.5 MB；启动加载耗时无明显回退（对比 646 KB 基线）；
- `node tool/run_gates.mjs --skip-builds` 通过（golden 变更需在提交说明里写明预期）。

---

## 8. 风险与待确认项

| 项 | 风险 | 应对 |
|---|---|---|
| 4 条旧路线拿不到可靠 GPX | 武功山/格底斯/雨崩/库拉冈日 OSM 无步道，BRouter 不可用 | B0 先找官方/授权 GPX + 卫星目视；**已确认：能替换就直接替换，不能替换就直接删除**（清理引用见 §4.9；不保留示意折线） |
| 8 条无 relation / 待预检路线拿不到官方 GPX | 上高地、京那巴鲁、阿卡特南戈、肯尼亚山、贝塞根（已确认无 relation）；西米恩、德拉肯斯堡、三海角（待重试） | B1 逐条预检；不通过即从 §5.3 备用池替换；不硬上 |
| 中国境内坐标偏移 | 国内平台 GCJ-02 偏移 300–500m | 只用 OSM/GPX（WGS84）；入库偏移检测；禁止粘贴国内地图坐标 |
| 高海拔/许可路线 | Half Dome 抽签、Rinjani/Kinabalu/Yushan 许可、Huayhuash 高海拔 | 文案写明；`bestSeason` 标注窗口；不承诺实时开放状态 |
| 封面版权 | 20 张新图 | 只用 CC0/CC BY/PD/Pexels；登记作者/许可/来源 URL；CC BY 需署名 |
| 数据体积 | +1.2–2 万点、+20 张封面 | 5 位小数、≤3000 点/条、封面压缩；启动耗时回归测量 |
| 共享文件冲突 | `routes.json`、`web/lib/data` 被并行修改 | 串行批次；每批一个 PR；提交前 rebase |
| 文档漂移 | `地图检查.md` 仍写 10 条 | B0/B5 同步更新；`check_docs_links` 校验 |

**已确认决策（原待确认项，2026-12-28）**

1. 4 条旧路线（武功山、格底斯、雨崩、库拉冈日）拿不到可靠真值时：**能替换就直接替换，不能替换就直接删除**（不保留示意折线；最终路线数 52–56）。
2. 封面来源：**接受** Wikimedia Commons / Pexels 的 CC 授权图（登记作者/许可/来源，需署名）。
3. `routes.json` 增加 `provenance/quality` 可选字段：**可以加**（Dart 模型暂不读取，不影响现有 UI；数据契约与工具链同步）。
4. 无 relation / 待预检的 8 条若拿不到官方/授权 GPX：**选 A——用 §5.3 备用池替换**，接受替换后国家/地区分布变化（不再硬保 6/5/4/3/2）。
5. ✅ 是否把 `route-quality.mjs --offline` 加入 `tools CI`（秒级、无网络）？**已确认 Yes，并已落地**（§4.7）。
6. ✅ 点预算放宽为 ≤4000 点/条、≤4 万点全库（原 3000/3.5 万与 maxSeg ≤60m 在超长线上冲突；实测 1.65 MB）。
7. ✅ B0 的 25 条 BRouter 单源重建路线标 `accuracyClass: B`（诚实反映未做第二真值对拍）；B1 升级 OSM relation / 授权 GPX + 统一 terrarium DEM 后方可标 `A`。
8. ✅ 删除唯一 `pro` 路线后目录暂为 free32/iap2/pro0；不改动既有路线 `priceType`，B2 新增 1 条 `pro` 新路线恢复三档权益。

---

## 9. 附录

### A. 现有 36 条路线体检表（2026-12-28 实测）

| 路线 id | 点数 | 几何 km | 声明 km | 比值 | 平均点距 | 最大段 | >150m 段 | 最大海拔跳变 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `wugongshan-classic` | 12 | 9.8 | 24.6 | 0.40 | 887 m | 1132 m | 11 | 360 m |
| `xiangshan-loop` | 200 | 14.0 | 14.2 | 0.98 | 70 m | 294 m | 8 | 36 m |
| `gedisi-canyon` | 5 | 3.9 | 10.0 | 0.39 | 971 m | 1036 m | 4 | 120 m |
| `yubeng-trek` | 7 | 7.1 | 26.0 | 0.27 | 1181 m | 1401 m | 6 | 570 m |
| `kailash-kora` | 420 | 51.1 | 51.3 | 1.00 | 122 m | 836 m | 103 | 62 m |
| `kula-kangri` | 7 | 39.8 | 110.0 | 0.36 | 6631 m | 10737 m | 6 | 470 m |
| `kumano-nakahechi` | 198 | 34.2 | 34.2 | 1.00 | 174 m | 641 m | 92 | 171 m |
| `nakasendo` | 78 | 8.2 | 8.2 | 1.00 | 107 m | 282 m | 15 | 40 m |
| `fuji-yoshida` | 86 | 6.6 | 6.6 | 1.00 | 78 m | 395 m | 9 | 69 m |
| `tiger-leaping-gorge` | 135 | 26.1 | 26.1 | 1.00 | 195 m | 5720 m | 44 | 546 m |
| `everest-ebc` | 207 | 49.4 | 49.4 | 1.00 | 240 m | 1751 m | 137 | 166 m |
| `huangshan` | 171 | 27.2 | 27.2 | 1.00 | 160 m | 3977 m | 42 | 767 m |
| `laugavegur` | 226 | 56.8 | 56.8 | 1.00 | 253 m | 2054 m | 141 | 93 m |
| `tour-du-mont-blanc` | 744 | 173.3 | 173.3 | 1.00 | 233 m | 19362 m | 401 | 482 m |
| `alta-via-1` | 451 | 114.6 | 114.6 | 1.00 | 255 m | 1574 m | 307 | 181 m |
| `west-highland-way` | 488 | 163.2 | 163.2 | 1.00 | 335 m | 5418 m | 361 | 118 m |
| `camino-frances` | 241 | 173.5 | 173.5 | 1.00 | 723 m | 4559 m | 228 | 100 m |
| `tre-cime` | 63 | 7.8 | 7.8 | 1.00 | 126 m | 446 m | 20 | 33 m |
| `cinque-terre` | 110 | 10.6 | 10.6 | 1.00 | 97 m | 421 m | 19 | 68 m |
| `mist-trail` | 35 | 2.8 | 2.8 | 1.01 | 83 m | 330 m | 3 | 54 m |
| `south-kaibab` | 43 | 2.2 | 2.2 | 1.01 | 53 m | 165 m | 1 | 61 m |
| `zion-narrows` | 87 | 14.9 | 14.9 | 1.00 | 173 m | 811 m | 37 | 73 m |
| `kalalau-trail` | 158 | 17.2 | 17.2 | 1.00 | 110 m | 395 m | 33 | 125 m |
| `bryce-queens-garden` | 65 | 4.1 | 4.1 | 1.00 | 64 m | 198 m | 2 | 17 m |
| `inca-trail` | 196 | 49.0 | 49.0 | 1.00 | 251 m | 12959 m | 102 | 470 m |
| `w-trek` | 244 | 68.8 | 68.8 | 1.00 | 283 m | 1903 m | 178 | 98 m |
| `fitz-roy` | 90 | 16.5 | 16.5 | 1.00 | 185 m | 4366 m | 30 | 432 m |
| `santa-cruz-trek` | 207 | 58.4 | 58.4 | 1.00 | 283 m | 15015 m | 123 | 577 m |
| `kilimanjaro-machame` | 114 | 35.1 | 35.1 | 1.00 | 311 m | 1788 m | 89 | 279 m |
| `table-mountain` | 48 | 4.8 | 4.8 | 0.99 | 102 m | 294 m | 7 | 52 m |
| `mount-toubkal` | 77 | 11.2 | 11.2 | 1.00 | 147 m | 592 m | 24 | 129 m |
| `milford-track` | 264 | 51.3 | 51.3 | 1.00 | 195 m | 1309 m | 138 | 121 m |
| `overland-track` | 254 | 88.2 | 88.2 | 1.00 | 349 m | 5063 m | 195 | 130 m |
| `tongariro-crossing` | 116 | 18.7 | 18.7 | 1.00 | 163 m | 704 m | 46 | 142 m |
| `larapinta-trail` | 420 | 133.6 | 133.6 | 1.00 | 319 m | 2847 m | 345 | 141 m |
| `great-ocean-walk` | 391 | 91.8 | 91.8 | 1.00 | 235 m | 1323 m | 267 | 103 m |

### B. 候选路线 OSM 预检记录（Overpass，2026-12-27/28）

| 候选 | relation 数 | 命中（示例） | 结论 |
|---|---:|---|---|
| 麦理浩径 | 3 | 第 1/2/3 段 | ✓ 可用 |
| 玉山 | 7 | 玉山步道、玉山東峰/前峰/西峰步道 | ✓ 可用 |
| 济州偶来 | 19 | Olle trail 4/5/6/7 等 | ✓ 可用 |
| 林贾尼 | 3 | Sembalun / Senaru / Timbanuh | ✓ 可用 |
| 胡瓦伊胡阿什 | 3 | Circuito de Huayhuash 等 | ✓ 可用 |
| 乌埃尔穆尔 | 1 | Vuelta al Huemul | ✓ 可用 |
| 半圆顶 | 1 | Half Dome Trail | ✓ 可用 |
| 罗特本 | 1 | GW-06 Routeburn Track（32km） | ✓ 可用 |
| 开普勒 | 1 | GW-08 Kepler Track | ✓ 可用 |
| 马德拉 PR1 | 1 | PR 1.2 Vereda do Pico Ruivo（2.8km 段） | ✓ 需拼接 PR1.1/1.3 |
| 萨马利亚 | 1 | Samaria Gorge Trail（16km） | ✓ 可用 |
| 菲姆沃罗豪尔斯 | 1 | Fimmvörðuháls | ✓ 可用 |
| 瓦尔博纳—泰斯 | 5 | Theth–Valbona 等 | ✓ 需选主线 |
| 岩石墙 / 西海岸 / 天际线 / 瀑布关 / 天使降临 / 众神之路 / 奎拉因 / 哈德良长城 / 帝王谷 | 各 1–3 | 见 §5.3 | ✓ 备用池（帝王谷 1 条） |
| 上高地—涸沢 / 屋久岛 / 京那巴鲁 / 塞拉克斯山 / 贝塞根 / 利西亚之路 / 四姑娘山 / 稻城亚丁 / 阿卡特南戈 / 肯尼亚山 | 0（京那巴鲁仅 2 条赛事 relation） | — | 无 OSM relation，走官方/授权 GPX + BRouter |
| GR20 / GR221 / 三海角 / 西米恩 / 德拉肯斯堡 / Ala-Kul / 梅斯蒂亚 | 预检超时/未完成 | — | B1 重试并定论 |

### C. 术语

- **WGS84 / EPSG:4326**：GPS 与 OSM 使用的经纬度基准；**GCJ-02**：中国境内公开地图的加密坐标（偏移 300–500m）；**BD-09**：百度再加密坐标。
- **OSM `route=hiking` relation**：OSM 中人工整理的徒步路线关系，成员为 way，可能分段/含支线；需拓扑拼接。
- **BRouter**：基于 OSM 的路由引擎，`profile=trekking`，可重算轨迹并给出 `track-length`/`filtered ascend`。
- **DP（Douglas–Peucker）**：折线简化算法，只约束垂距容差，不约束简化后段长。
- **DEM**：数字高程模型；Copernicus GLO-30 为 30m 全球 DEM，优于 SRTM 的噪声与空洞。
- **provenance**：数据来源与核验记录（来源 URL/许可/日期/精度等级）。

### D. 参考

- 仓库：[地图检查.md](地图检查.md)、[contracts/data-schema.md](contracts/data-schema.md)、[contracts/web-data-sync.md](contracts/web-data-sync.md)、[contracts/trail-map.md](contracts/trail-map.md)、[decisions/0004-trailmap-native-only.md](decisions/0004-trailmap-native-only.md)、[../tools/README.md](../tools/README.md)
- 代码：`focustrail_flutter/lib/domain/services/track_geometry.dart`、`lib/shared/map/trail_map.dart`、`lib/shared/map/focus_extras.dart`、`lib/domain/models/catalog.dart`、`lib/features/explore/ui/route_cover_credit.dart`
- 外部：OpenStreetMap `route=hiking` 与 ODbL、BRouter（brouter.de）、Copernicus DEM GLO-30、OpenTopoMap、HeiGIT ORS（自定义路线参考）、[地图选点.md](地图选点.md)
