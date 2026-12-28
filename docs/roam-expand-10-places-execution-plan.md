# 漫游模式扩展 10 个策展地点 · 执行计划

> **状态：仅执行计划，尚未执行。** 本文档只定义范围、前置管线修复、代码落点、批次验收与回滚；不修改任何正式资产、代码、ARB 或生成物。
> 日期：2026-12-28
> 范围：FocusTrail Flutter 客户端（功能真源）+ 构建期数据管线（`tools/`）；`web/` 按 [ADR-0003](decisions/0003-web-frozen-data-only.md) 保持冻结，不新增功能。
> 关联文档：[../AGENTS.md](../AGENTS.md)、[roam-mode-execution-plan.md](roam-mode-execution-plan.md)（现行漫游方案 v2，本计划对应其中的 v1.1 扩展）、[architecture.md](architecture.md)、[testing.md](testing.md)、[agent-workflow.md](agent-workflow.md)、[decisions/0002-i18n-generated-committed.md](decisions/0002-i18n-generated-committed.md)、[contracts/web-data-sync.md](contracts/web-data-sync.md)。

---

## 0. 结论摘要

在原有烘焙管线下，12 个特色候选中只有 3 个通过我最初设定的严格统计门槛；复核发现**门槛与项目现役基线不自洽**（现有鼓浪屿 25.9 km / 172 POI，按该门槛同样不通过），且**管线把大量合法老城巷道误判为穿楼**。修复「建筑侵入容差 + 建筑轮廓内缩 + POI 吸附半径」并补齐视觉叠加抽检后，15 个候选中 **14 个可加入**，本计划取其中**零额外数据即可上线、全球均衡、特色鲜明的 10 个**：

1. `matera` 马泰拉（意大利）
2. `cesky-krumlov` 克鲁姆洛夫（捷克）
3. `tbilisi` 第比利斯（格鲁吉亚）
4. `hoi-an` 会安（越南）
5. `old-havana` 哈瓦那老城（古巴）
6. `chefchaouen` 舍夫沙万（摩洛哥）
7. `bo-kaap` 波卡普（南非）
8. `kanazawa` 金泽（日本）
9. `luang-prabang` 琅勃拉邦（老挝）
10. `valparaiso` 瓦尔帕莱索（智利）

上线后漫游地点由 3 个增至 **13 个**，新增紧凑图约 **1.72 MB**（合计约 2.53 MB），单图 75–314 KB，远低于 600 KB 预算。

**核心前提**：必须先执行 B0「管线正式化」，否则直接用现行 `roam_bake.mjs` 默认值复烘会得到被误杀的图（如舍夫沙万 5.0 km 而非 22.2 km）。

---

## 1. 实测依据与问题诊断

### 1.1 门槛失真（现有基线反证）

`node tools/check_roam_data.mjs` 实测（2026-12-28）：

| 地点 | 节点/边 | POI | 体积 | 可步行路网 |
|---|---:|---:|---:|---:|
| `paris` | 2282 / 2906 | 588 | 421.0 KB | 48.8 km |
| `kyoto` | 1540 / 1875 | 549 | 299.5 KB | 48.1 km |
| `gulangyu` | 432 / 558 | 172 | 91.7 KB | **25.9 km** |

最初用来筛新候选的「≥30 km 且 ≥200 POI」会否决现役 `gulangyu`。因此本计划统一采用**与现役基线一致的统计门槛**：可步行路网 ≥20 km、POI ≥100 且类别 ≥6、图 ≤600 KB、全图连通、建筑/水面相交 0、10 条抽检路线成功，并辅以视觉叠加抽检。

### 1.2 管线假阴性（已量化）

原有 `tools/roam_bake.mjs` 用「线段与 OSM `building` way 多边形严格相交即丢弃整条边」，在密集老城产生系统性误杀：

- 舍夫沙万：2523 条原始可步行段中 315 条命中建筑，其中 **100 条（32%）两端都在建筑外、仅擦过轮廓**（平均长 15.7 m），另 215 条端点落在建筑轮廓内 1 m 左右（OSM 老城测绘容差）；累计丢弃 265 段，图被切碎至 5.0 km / 70 POI。
- 克鲁姆洛夫丢弃 259 段、石头城 129 段、会安 128 段、第比利斯 141 段。

三项可离线验证的修复（参数已作为可选诊断开关加入 `roam_bake.mjs`，默认仍为旧行为）：

| 参数 | 含义 | 计划默认值 | 作用 |
|---|---|---:|---|
| `--building-tolerance-m 2` | 沿线段每 1 m 采样，连续落在建筑内部 ≥2 m 才判穿楼 | 2 | 区分「擦边邻接」与「真正穿楼」 |
| `--building-erode-m 1.0` | 建筑多边形内缩 1 m（点到所有边距离需 ≥1 m 才算建筑内部） | 1.0 | 消除老城巷道节点落在建筑轮廓内的测绘误差 |
| `--poi-radius-m 50` | POI 吸附到图边的最大距离（原 35 m） | 50 | 适配山坡/台阶街区门面与步道的平面距离 |

修复前后对比（同一批 OSM 缓存，无新增网络依赖）：

| 地点 | 旧管线 km / POI / 建筑丢弃 | 修复后 km / POI / 建筑丢弃 |
|---|---|---|
| 舍夫沙万 | 5.0 / 70 / 265 | **22.2 / 205 / 107** |
| 桑给巴尔石头城 | 10.8 / 100 / 129 | 26.1 / 163 / 18 |
| 会安 | 20.2 / 458 / 126 | **27.1 / 540 / 35** |
| 克鲁姆洛夫 | 47.5 / 243 / 259 | 49.1 / 248 / 105 |
| 第比利斯 | 39.4 / 467 / 141 | 40.1 / 489 / 65 |
| 莫斯塔尔 | 31.2 / 109 / 50 | 31.9 / 112 / 7 |

### 1.3 视觉叠加抽检

已将 15 个候选的图边、OSM 建筑/水面多边形与随机抽检路线渲染叠加图（总览 + 4 个关键地点放大图）并逐张目视核对：核心老城内蓝色图边沿巷道穿行，红色抽检路线始终落在图边上，无可见大面积穿楼。放大图同时暴露了两点必须记录的边界：

- 甘川文化村（不在本批）大量蓝色路径延伸到未绘制建筑的空白山坡，需收紧 bbox 并补 POI；
- 靠河/靠海地点存在 **relation 水面与 `natural=coastline` 未多边形化** 的管线缺口，因此把石头城、科托尔、莫斯塔尔推迟到 B1（见 §9），不作为本批 10 地。

---

## 2. 领域视角与专业做法

详细领域分析见 [roam-mode-execution-plan.md](roam-mode-execution-plan.md) §2。本批额外强调三条构建期数据工程原则：

1. **真源一致性**：客户端底图建筑拉伸来自 `openmaptiles` 的 `building` 源图层（OpenFreeMap / OSM 同源，见 `lib/shared/map/focus_extras.dart`）。建筑掩膜、步行路网必须保持 OSM/WGS84 同源；不能用 VWorld / Overture 建筑轮廓做「不穿墙」过滤，否则与底图错位反而制造假阳性或视觉穿墙。异源数据只允许用于 POI 富化（本批无需）。
2. **区分统计达标与准确性**：统计是回归护栏，不是验收终点。每个新地点保留「图边 + 建筑/水面 + 抽检路线」叠加抽检记录，纳入人工验收。
3. **分级而非一票否决**：A 级直接收录（本批 10 个）；B 级补一项工程/POI 后收录（§9）；C 级暂缓（OSM 覆盖不足）。

---

## 3. 上架名单与元数据

### 3.1 必须满足（P0）

| 编号 | 验收项 | 判定方式 |
|---|---|---|
| P0-1 | B0 管线修复正式化并进入默认行为 | `roam_bake.mjs` 默认参数与 `check_roam_data.mjs` 门槛一致；旧三地重烘不回归 |
| P0-2 | `places.json` 含 13 个地点、10 张新图落盘 | `check_roam_data.mjs` 0 错误；`roam_repository_test.dart` 通过 |
| P0-3 | 10 个新地点四语言（zh/en/ja/zh_Hant）名称/区域/简介/标签/最佳时段完整 | 4 ARB + 伪语言 + 生成物新鲜度 CI 通过 |
| P0-4 | 每个新地点 3 个起点锚点距最终图节点 ≤200 m 且指向真实地标 | 烘焙 manifest 与人工核对；`startNodeIds` 与锚点一致 |
| P0-5 | 新图体积与包体预算 | 单图 ≤600 KB；13 地总计 ≤3 MB |
| P0-6 | 视觉叠加抽检通过 | 10 地叠加图人工核对，无穿楼/明显偏离街道 |
| P0-7 | 不修改运行时漫游算法与 UI | `lib/domain/services/roam_*.dart`、`TrailMap` 无行为变更；golden 不更新 |

### 3.2 10 地实测基线（修复后，2026-12-28）

| id | 中文名 / English | 国家/代码 | 区域 | bbox `[s, w, n, e]` | 节点/边 | 路网 | POI/类 | 图体积 |
|---|---|---|---|---|---:|---:|---:|---:|
| `matera` | 马泰拉 / Matera | 意大利 / IT | 巴西利卡塔 · 萨西石窟老城 | `40.660,16.598,40.672,16.612` | 1094/1283 | 37.9 km | 247 / 11 | 209.0 KB |
| `cesky-krumlov` | 克鲁姆洛夫 / Český Krumlov | 捷克 / CZ | 南波希米亚 · 伏尔塔瓦河谷老城 | `48.805,14.308,48.818,14.325` | 1639/1910 | 49.1 km | 248 / 11 | 269.8 KB |
| `tbilisi` | 第比利斯 / Tbilisi | 格鲁吉亚 / GE | 老城 · 阿巴诺图巴尼与索洛拉基 | `41.688,44.800,41.698,44.812` | 1444/1750 | 40.1 km | 489 / 12 | 313.9 KB |
| `hoi-an` | 会安 / Hội An | 越南 / VN | 广南 · 会安古镇 | `15.872,108.320,15.884,108.336` | 426/520 | 27.1 km | 540 / 12 | 136.0 KB |
| `old-havana` | 哈瓦那老城 / Old Havana | 古巴 / CU | 哈瓦那 · 殖民老城 | `23.130,-82.366,23.144,-82.348` | 824/1210 | 63.8 km | 806 / 12 | 256.9 KB |
| `chefchaouen` | 舍夫沙万 / Chefchaouen | 摩洛哥 / MA | 蓝色麦地那 · 山城老巷 | `35.161,-5.276,35.176,-5.260` | 527/585 | 22.2 km | 205 / 12 | 118.2 KB |
| `bo-kaap` | 波卡普 / Bo-Kaap | 南非 / ZA | 开普敦 · 马来区彩色街屋 | `-33.924,18.408,-33.914,18.422` | 809/993 | 31.3 km | 168 / 10 | 146.7 KB |
| `kanazawa` | 金泽 / Kanazawa | 日本 / JP | 东茶屋街 · 兼六园周边 | `36.566,136.660,36.578,136.676` | 519/661 | 32.8 km | 135 / 9 | 105.3 KB |
| `luang-prabang` | 琅勃拉邦 / Luang Prabang | 老挝 / LA | 湄公河与南康河之间的老城半岛 | `19.880,102.128,19.895,102.146` | 349/384 | 21.9 km | 202 / 9 | 75.2 KB |
| `valparaiso` | 瓦尔帕莱索 / Valparaíso | 智利 / CL | 阿莱格雷山 · 彩色山坡巷道 | `-33.054,-71.624,-33.038,-71.604` | 737/838 | 32.2 km | 145 / 12 | 131.4 KB |

> 粒度说明：以上为实测通过的真实街区 bbox，约 1.2–3.1 km²（大于最初 1–2 km² 的粗估，原因是密集老城需要连续路网与完整 POI；图体积仍全部 ≤314 KB）。`center` 沿用 `tools/.cache/roam-gate-places*.mjs` 中对应值，落地时以 `tools/roam_places.mjs` 显式登记。

### 3.3 起点锚点定法（避免重复踩坑）

此前为沙箱门禁使用「bbox 中心 ±偏移」的通用锚点，曾导致 2 个地点因锚点距图 >200 m 而失败。正式落地流程：

1. 用修复后的 `roam_bake.mjs --auto-anchors` 对每地跑一次试烘，取输出 `startAnchors` 的 3 个图内节点坐标；
2. 由内容策展把这 3 个节点映射到**真实地标名**（如马泰拉 Sasso Barisano、会安日本廊桥、哈瓦那武器广场等），保证坐标与地标一致且距图节点 ≤200 m；
3. 将人工确认后的 `startAnchors` 写入 `tools/roam_places.mjs`，正式烘焙不再使用 `--auto-anchors`；
4. 3 个锚点应尽量分散（覆盖主入口/核心广场/次街区），由 `--auto-anchors` 的最远点选择算法给出初始候选。

---

## 4. 前置管线正式化（B0）

以下改动只涉及构建期脚本，**不改变运行期 Dart 逻辑**：

1. `tools/roam_bake.mjs`
   - 默认参数改为 `buildingToleranceM = 2`、`buildingErodeM = 1.0`、`poiRadiusM = 50`；保留 `0 / 0 / 35` 可回退开关，供对比与旧数据复现；
   - `MIRRORS` 保留已验证的 5 个 Overpass 镜像，保留单地点失败不中断整批与汇总报错；
   - 保留 `--config / --out / --auto-anchors` 作为候选沙箱门禁能力；
   - `stats.dropped` 追加 `buildingToleranceM / buildingErodeM / poiRadiusM`，使 `build_manifest.json` 可追溯本次烘焙参数。
2. `tools/check_roam_data.mjs`
   - `CHECK_MAX_POI_DISTANCE_M` 默认同步为 50；
   - 在 CI 校验中新增统计下限：可步行总长 ≥20 km、POI ≥100、POI 类别 ≥6、图 ≤600 KB；
   - `limitations` 文案/校验输出显式写明「水面掩膜仅覆盖 `natural=water` 与 `waterway=riverbank` way 多边形；relation 与 coastline 未处理」，防止把「相交 0」误读为「全水面已覆盖」。
3. 视觉抽检固化
   - 将沙箱中的导出与绘图脚本整理为可复现的 `tools/roam_visual_check.mjs`（或保留在 `.cache/` 作为一次性工具，按提交卫生不入库）；产物写入 `.temp/` 或 `gates_log/`，**不入库**，但每批验收需人工看图并留结论。
4. 旧三地回归
   - 用新默认参数重烘巴黎、京都、鼓浪屿（缓存可用），确认 `check_roam_data.mjs` 0 错误、路网/POI 不下降、锚点不漂移；如有回退则按地点单独保留旧图或微调容差。

---

## 5. 代码与资产落点

| 类别 | 文件 | 改动 |
|---|---|---|
| 地点输入 | `tools/roam_places.mjs` | 追加 10 个 `ROAM_PLACES` 条目：id/中文名/英文名/国家/国家码/区域/center/bbox/radiusM/blurb/tags/bestTime/coverAsset/featured/3 个真实地标 `startAnchors` |
| 图产物 | `focustrail_flutter/assets/data/roam/graphs/*.json` | 新增 10 张紧凑图（B0 默认参数烘焙） |
| 元数据 | `focustrail_flutter/assets/data/roam/places.json` | 由 `roam_bake.mjs` 重新生成，3 → 13 个地点 |
| 清单 | `focustrail_flutter/assets/data/roam/build_manifest.json` | 新增 10 项统计、参数与 `osmSnapshot` |
| 本地化分发 | `focustrail_flutter/lib/shared/l10n/roam_place_copy.dart` | `switch (place.id)` 新增 10 个 case，沿用 `roamPlace<Id>Name/EnglishName/Region/Blurb/Tags/BestTime` 六键模式 |
| ARB 真源 | `focustrail_flutter/lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | 每语言新增 10 × 6 = 60 个 key；注释与占位符规范对齐现有 `roamPlaceParis*` |
| ARB 生成物 | `lib/l10n/generated/**`、`app_zh_XA.arb` | **只由命令生成，不手改**：`dart run tool/i18n.dart pseudo && flutter gen-l10n` |
| 测试 | `focustrail_flutter/test/data/roam_repository_test.dart` | `expect(catalog.places, hasLength(3))`、`expect(catalog.graphs, hasLength(3))` 改为 13；补一项「全部地点 startAnchors 距图节点 ≤200 m」断言（可选） |
| 文档 | `docs/roam-mode-execution-plan.md` §0/§8、[docs/README.md](README.md) §3、`tools/README.md` | 更新 v1.1 扩展状态、登记本计划与 `roam_bake.mjs` 新参数 |

**不改**：`lib/domain/services/roam_*.dart`、`lib/shared/map/trail_map.dart`、`lib/features/explore/**`、`lib/features/focus_session/**`、golden 基准、`web/`、`docs/contracts/**`（数据结构无破坏性变更）。

---

## 6. 验证矩阵与门禁命令

遵循 [AGENTS.md](../AGENTS.md) 验证节奏与低内存降级路径；**不并发跑两个 `flutter test` / `flutter build`**。

| 场景 | 命令（在 `focustrail_flutter/` 下，仓库根执行 `node tools/...`） |
|---|---|
| 构建期数据门禁（B0/B1） | `node tools/check_roam_data.mjs` |
| 语法门禁 | `node --check tools/roam_bake.mjs tools/check_roam_data.mjs` |
| 秒级内环 | `node tool/run_gates.mjs --fast` |
| 日常纯 Dart 检查+冒烟 | `node tool/run_gates.mjs --smoke` |
| 低内存本机降级 | `node tools/gate_loop.mjs`（或 `--plan` 纯 Node 查看选测）；全量交 GitHub Actions |
| 提交前全量（不含构建） | `node tool/run_gates.mjs --skip-builds` |
| 分层边界 | `dart run tool/check_layers.dart` |
| i18n 新鲜度 | 生成物与 `app_zh_XA.arb` 随提交入库，CI 校验 |
| 文档链接 | `node tools/check_docs_links.mjs`（本计划 0 断链） |
| CI 全量 | 推送 `focustrail_flutter/**` 触发 `flutter-ci.yml`；`tools-ci.yml` 已监听 `focustrail_flutter/assets/data/roam/**` 与 `tools/**`，运行 `check_roam_data.mjs` |

> 本批无 UI 与交互变更，**不更新 golden 基准**。若真机走查发现需要调整地点卡布局，再单独提 golden 批次。

---

## 7. 批次、独立验收与回滚

| 批次 | 内容 | 验收 | 独立回滚 |
|---|---|---|---|
| **B0 管线正式化** | §4 参数默认化、CI 门槛补强、旧三地回归 | `check_roam_data.mjs` 0 错误；旧三地路网/POI 不降；`node --check` 通过 | 单独提交 `tools/`；revert 即恢复旧默认值 |
| **B1 数据烘焙** | 10 地锚点人工确认 + `tools/roam_places.mjs` + 10 张图 + `places.json` + `build_manifest.json` | 13 地 `check_roam_data.mjs` 0 错误；10 地视觉叠加抽检通过；总包体 ≤3 MB | 单独提交资产与 `roam_places.mjs`；revert 即回退到 3 地 |
| **B2 四语言文案** | `roam_place_copy.dart` + 4 语言 ARB + 生成命令 + 测试数量断言 3→13 | `dart run tool/i18n.dart pseudo && flutter gen-l10n`；`--fast` + `roam_repository_test.dart` + `--smoke` 通过 | 单独提交；revert 即恢复 3 地文案与断言 |
| **B3 文档与发布前走查** | `roam-mode-execution-plan.md` §0/§8、`docs/README.md`、`tools/README.md`；真机/Chrome 预览走查 2–3 个代表地点（巴黎 + 舍夫沙万 + 哈瓦那老城） | 全量 `--skip-builds`；`check_docs_links.mjs`；`check_layers.dart`；真机随机漫游 10 分钟无穿楼/卡顿 | 文档提交独立 revert |

> 推荐分 4 个提交，不混批；共享文件（`tools/roam_bake.mjs`、`places.json`、4 语言 ARB、`roam_repository_test.dart`）按 B0→B1→B2 顺序单线修改，避免并行冲突（见 [agent-workflow.md](agent-workflow.md) §2）。

---

## 8. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| Overpass 429/504/超时 | 烘焙中断 | 缓存原始响应；多镜像轮询；必要时把 `ways/buildings/pois/water` 查询拆小重试；本批 10 地响应已全部缓存于沙箱，可先离线复现 |
| 起点锚点距图 >200 m | 烘焙抛错 | 按 §3.3 用 `--auto-anchors` 取图内节点后人工映射地标，禁止直接沿用沙箱通用锚点 |
| 建筑内缩/侵入容差放松后个别边穿楼 | 视觉穿墙 | 参数保守（2 m 连续侵入 + 1 m 内缩），并以 10 地视觉叠加抽检 + 真机走查兜底；如发现个案，收紧该地参数或手工调整建筑掩膜 |
| relation 水面 / coastline 缺口 | 沿河/沿海误入水面 | 本批 10 地已核对水面多边形与视觉叠加图，未发现依赖缺失掩膜的过水边；石头城/科托尔/莫斯塔尔推迟到 B1 缺口修复后 |
| 山坡台阶街区 `steps` 体验 | 连续陡梯、体力不合理 | 本批含舍夫沙万、瓦尔帕莱索、波卡普；先靠随机游走权重（`steps` 0.6）降权，后续单独批次做坡度/台阶语义 |
| 包体增加约 1.72 MB | 首包/流量 | 单图 ≤314 KB、合计 ≤2.53 MB，仍在预算内；必要时提高 polyline 编码量化或 gzip 打包 |
| i18n 生成物过期 | CI 失败 | 严格按 [AGENTS.md](../AGENTS.md) 执行 `dart run tool/i18n.dart pseudo && flutter gen-l10n`，不手改 `generated/**` 与 `app_zh_XA.arb` |
| ODbL 合规 | 分发义务 | OSM 衍生数据遵守 ODbL 署名与 share-alike；设置/数据来源说明沿用现有 `roamDataAttribution` |

---

## 9. 明确不在本批范围

| 分组 | 地点 | 原因与后续批次 |
|---|---|---|
| B1 补水面掩膜后加入（4 个） | 科托尔（黑山）、桑给巴尔石头城（坦桑尼亚）、莫斯塔尔（波黑）、阿尔贝罗贝洛（意） | 前 3 个需补 relation 水面 / coastline 多边形化；阿尔贝罗贝洛需扩 POI 标签或微调 bbox 使 POI ≥100。图本身已通过校验与视觉抽检 |
| 异源 POI 富化后加入（1 个） | 甘川文化村（韩） | OSM 几何成立（20.0 km / 538 边），但 POI 仅 16 个且蓝线延伸到未绘制建筑的山坡；需收紧 bbox + 接 Foursquare OS Places（Apache-2.0）或韩国 KOGL 1 型 POI |
| 明确排除 | 平遥（建筑 11）、宏村（路网 31 / 建筑 4 / POI 4），及喀什、重庆、上海武康路 | OSM 建筑/路网/POI 覆盖不足以支撑离线漫游；除非先做大规模数据补录 |
| 备用池（未烘焙） | 伊斯坦布尔苏丹艾哈迈德、里斯本阿尔法玛、槟城乔治市、布拉格老城、巴塞罗那哥特区、首尔北村、台北大稻埕 | 仅完成粗筛，未烘焙；计入后续批次候选，不计入本批名单 |
| 功能范围 | 3D 地球高亮、精选路线池、离线瓦片/DEM、漫游专属成就、web/ 修改 | 见 [roam-mode-execution-plan.md](roam-mode-execution-plan.md) §1.3 / §8 v1.1 |

---

## 10. 验收清单（实施完成后逐项勾选）

- [ ] `tools/roam_bake.mjs` 默认参数已正式化为 2 / 1.0 / 50，`build_manifest.json` 记录参数；旧三地重烘 0 回归
- [ ] `tools/check_roam_data.mjs` 新增统计下限与水面覆盖限制说明，0 错误
- [ ] `tools/roam_places.mjs` 13 地；10 张新图与 `places.json`、`build_manifest.json` 同步落盘
- [ ] 10 地各 3 个真实地标起点锚点，距图节点 ≤200 m
- [ ] 10 地视觉叠加抽检完成并留结论；抽检路线全部 ≥1 km 连续可达
- [ ] `roam_place_copy.dart` 10 个新 case；4 语言 ARB 各 60 个新 key；`pseudo` + `gen-l10n` 已执行
- [ ] `roam_repository_test.dart` 数量断言 13；`--fast`、`--smoke`、`--skip-builds`、`check_layers.dart`、`check_docs_links.mjs` 通过
- [ ] 真机/Chrome 预览走查代表地点 10 分钟，无穿楼/卡死/文案缺漏
- [ ] 4 个批次独立提交、独立可回滚，未混入无关改动与临时文件

---

## 附录 A：与原方案 v2 的关系

[roam-mode-execution-plan.md](roam-mode-execution-plan.md) §8 将「扩展地点（8–12）」列为 v1.1 后续项，本计划即其落地方案：条目数为 10 个（落在 8–12 区间），并补充了 v2 当时未预见的「管线误杀修复 + 视觉叠加抽检 + 以现役基线校准统计门槛」三项前置条件。运行期算法、计时模式、路过引擎、手账模板、统计口径、入口与相机逻辑**全部沿用 v2，不改**。

## 附录 B：ARB key 命名对照（以 `matera` 为例）

每地点 6 个 key，扩展 `app_zh.arb` / `app_en.arb` / `app_ja.arb` / `app_zh_Hant.arb`：

| key | 示例（zh） |
|---|---|
| `roamPlaceMateraName` | 马泰拉 |
| `roamPlaceMateraEnglishName` | Matera |
| `roamPlaceMateraRegion` | 巴西利卡塔 · 萨西石窟老城 |
| `roamPlaceMateraBlurb` | 沿着石窟老城的石巷慢慢走，窑洞屋檐、石阶和晾晒的亚麻布会自己出现。 |
| `roamPlaceMateraTags` | 石窟老城 · 石巷 · 世界遗产 |
| `roamPlaceMateraBestTime` | 清晨或黄昏 |

其余 9 个地点按 `roamPlace<PascalCaseId><Suffix>` 同构命名（如 `roamPlaceCeskyKrumlov*`、`roamPlaceOldHavana*`、`roamPlaceBoKaap*`）。`roam_place_copy.dart` 的 `_splitTags` 以 `·` 分隔标签，ARB 文案须保持该分隔符。
