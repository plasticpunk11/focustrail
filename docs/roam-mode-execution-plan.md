# 漫游模式 · 领域分析、技术方案与执行计划（v2）

> 状态：**方案已按评审意见修订（v2）**；v1 采用“紧凑步行图 + 5–90 分钟自由选时 + 3–5 个策展地点 + 直接 OSM 建图”；Flutter M1–M4 已实现（M1 已合并 master；M2/M3/M4 分别见 PR），M5 测试补齐（含漫游海报 golden 与离线性能用例）与 M6 文档同步已完成；真机走查除外；demo 暂不更新，后续按 v2 同步。**v1.1 地点扩展已按 [roam-expand-10-places-execution-plan.md](roam-expand-10-places-execution-plan.md) 完成：地点由 3 个增至 13 个，POI 吸附半径由 35 m 调整为 50 m。**
> 日期：2026-12-27
> 范围：FocusTrail Flutter 客户端（功能真源）+ 构建期数据管线（`tools/`）；`web/` 按仓库规则保持冻结，不新增功能。
> 关联文档：[architecture.md](architecture.md)、[contracts/data-schema.md](contracts/data-schema.md)、[contracts/trail-map.md](contracts/trail-map.md)、[contracts/providers.md](contracts/providers.md)、[contracts/overlay.md](contracts/overlay.md)、[地图选点.md](地图选点.md)、[review/route-spike-report.md](review/route-spike-report.md)。

---

## 0. 结论摘要

**漫游模式**：用户从探索页选择一个**策展地点**（热门、适合步行的旅游城市/街区），进入专注后沿着**真实步行路网**随机漫游，**没有目的地**；途中会“路过”咖啡馆、书店、老建筑等 POI，专注结束后这些路过会进入手账，例如“路过一家咖啡店，喝了一杯咖啡”。

关键决策（v2）：

1. **首批 3–5 个策展地点，不是 8–12 个**：先做巴黎、京都、鼓浪屿（中国候选里 OSM 密度最高；若连通性/校验不达标回退大理/杭州），用数据门禁决定是否收录；地点范围允许**多街区/扩大 bbox**，允许核心区内**绕行/重复街段**。
2. **v1 直接采用紧凑步行图，不做路线池**：每个地点烘焙一张可步行小图（节点=路口，边=街段，带几何/长度/道路等级/POI/风景权重）；运行期按种子和时长现场生成路线，支持任意时长、任意点结束、走超继续延伸、换种子换路线。路线池最多保留少量“精选路线”做兜底，不做 15/25/45 全量烘焙。
3. **自由选时复刻徒步专注**：倒计时 5–90 分钟、5 分钟步进；正计时 90 分钟上限（漫游统一 5–90；实现时在 roam 分支把正计时上限设为 90）；番茄 10–60 分钟照旧。目标里程 = 分钟 × 100 m/min × 1.2 余量。
4. **无目的地**：不显示终点、剩余里程、进度百分比；不因“走完路线”自动结算；倒计时/正计时/番茄照旧；手动结束或计时到点结束。
5. **路过体验**：POI 沿轨迹投影，按已走里程触发 encounter（轻提示 + 记录）；结算后手账用“类别模板 + 地点名 + 时段/天气槽位”生成路过句子，不依赖在线 LLM。
6. **沉浸式虚构**：手账允许第一人称体验句（如“喝了一杯咖啡”“坐了一会儿”），**不标注“想象/虚构”**，主打代入感；但只使用真实 POI 名称/类别，不编造价格、具体人物身份、营业状态/交易事实；用户可编辑。
7. **统计口径**：计入专注时长、总里程、连续天数、手账；**不计入**“完成路线数”和路线收集类成就；漫游有独立的“漫游次数/漫游里程”口径。所有统计入口都要过滤 `roam:`，不能只改 `RouteAccess.completedRouteIds`。
8. **入口**：探索页先做 2D 地图高亮 + 搜索面板“漫游地点”分区；3D 地球高亮作为 M2b 可选（不阻塞 v1）。
9. **漫游默认倾斜 3D + 追尾相机**：复用 `TrailMap` focus 的 3D 地形/建筑/打光，默认 `tilt 50`；相机始终在角色正后方（`target = 角色位置`、`bearing = 前进方向`），转弯时平滑旋转，禁用旋转/倾斜手势，暂停冻结；**漫游必须跳过 `TrailMap._buildTrack` 的 Catmull-Rom 加密**，路线只由 OSM way 几何拼接；当前专注页 B4 顶视保持不变。
10. **路线准确性**：建图只取 OSM 可步行 way；排除私路/施工/轮渡/室内/隧道；路线只沿图边走；用 OSM 建筑/水面多边形做相交校验；简化容差 ≤1 m 或不简化；每个地点人工抽检 10 条路线。
11. **构建链简化**：v1 用 Overpass `out body geom`（含节点 ID/几何，3–5 个地点足够）+ Node 脚本直接建紧凑图；**不需要 Java/GraphHopper/BRouter/osmium**；GraphHopper/BRouter 只做可选抽样校验。扩展到 8–12 个地点时再切 Geofabrik + osmium。
12. **成本**：直接现金成本可以做到 0（OSM/Overpass/Geofabrik、Node、OpenFreeMap、AWS terrarium DEM、开源校验工具都免费）；隐性成本是内容策展、四语言文案、人工抽检、ODbL 合规、地图瓦片无 SLA；不使用 LLM 生成描述。
13. **v2 相对 v1 的修正**：固定 15/25/45 → 5–90 自由选时；路线池 v1 → 紧凑图 v1；8–12 地点 → 3–5 地点；GraphHopper/BRouter 必选 → 可选校验；demo 末端折返 → 不折返延伸；手账“不编造消费” → 沉浸式虚构（不编造价格/人物/营业事实）；补上合成路线/结算/手账/统计/快照/`TrailMap`/overlay/数据层的全部代码落点。

---

## 1. 需求定义与验收

### 1.1 用户故事

> 我不想每次都挑一条有终点的路线。我想选一个喜欢的城市或街区，戴上耳机，沿着真实的街道随便走走；路过一家咖啡店、一间旧书店，专注结束后手账里能留下“今天路过了一家咖啡店，喝了一杯咖啡”这样的句子。

### 1.2 必须满足（P0）

| 编号 | 验收项 | 判定方式 |
|---|---|---|
| R1 | 探索页有明确的“漫游地点”高亮入口 | 2D 地图/搜索面板可见，非隐藏手势；3D 地球高亮为 M2b 可选 |
| R2 | 首批地点为 3–5 个策展地点（热门美丽城市/街区），支持多街区/扩大范围 | 数据文件可枚举，内容可审；不达标不收录 |
| R3 | 选定地点后可进入出发配置并开始漫游；倒计时 5–90 分钟、5 分钟步进 | 真机/预览可走通；与徒步专注同一套计时模式 |
| R4 | 漫游轨迹沿真实步行路网，不穿建筑/水面 | 轨迹与 OSM 路网叠加核对；建筑/水面多边形相交校验通过 |
| R5 | 无目的地：不显示终点/进度条/剩余里程，不因走完路线自动完成 | 专注页与结算页核对 |
| R6 | 每次漫游的轨迹由种子随机生成，可“换一条” | 同地点多次进入轨迹不同；同种子可复现 |
| R7 | 途中经过 POI 时触发轻提示并记录 | 专注页可见 encounter toast；同一 POI 只触发一次 |
| R8 | 结算页展示时长、已漫游里程、路过列表 | 截图核对 |
| R9 | 手账生成包含路过句子的漫游记录；四语言可用；沉浸式虚构 | 手账页可读；四语言 + 伪语言；用户可编辑 |
| R10 | 漫游计入专注时长/总里程/连续天数，不计入完成路线数 | 统计口径单测；首页/手账成就/归档全部过滤 `roam:` |
| R11 | 退出/杀进程后可恢复未结算的漫游会话 | 快照恢复后轨迹、里程、已触发 encounter 一致；首页有恢复入口 |
| R12 | 不申请设备定位权限；路线生成/路过/结算离线可完成（地图瓦片/3D 地形沿用现有在线行为） | 权限清单 + 断网核对路线/计时/结算 |
| R13 | 允许任意点结束；不强制回到起点；走超预生成路线可继续延伸；允许核心区绕行/重复 | 专注页任意时刻结束；长走不折返/不自动完成 |
| R14 | 漫游默认倾斜 3D 视角（tilt 50）+ 追尾相机（相机在角色正后方，target=角色、bearing=前进方向）；与 focus 共用 3D 栈；跳过 Catmull-Rom 加密 | 真机截图核对；转弯时相机平滑跟随；轨迹不切建筑 |

### 1.3 明确不做（v1 非目标）

- 不做任意地点/任意半径漫游；不做 GPS 实时定位、轨迹记录、导航转弯提示。
- 不做运行时实时路网请求（不依赖 route_proxy/ORS/BRouter 在线服务）。
- 不做路线池（15/25/45 全量烘焙）；不做 8–12 个地点；不做 3D 地球高亮（M2b 可选）。
- 不做结伴漫游、不做漫游路线社区/UGC、不做云端同步。
- 不做 AI 自由生成手账（v1 用模板 + 槽位；后续可评估本地/云端增强）。
- 不做 LLM 生成 POI 短描述（保持零 API 费用；用类别级 ARB 模板）。
- 不做离线地图瓦片/离线 3D 地形（沿用现有在线行为）。
- 不改造 `web/`（Next.js）；按仓库规则只跟随数据并保持可构建。
- 不做付费漫游地点（v1 全部免费；后续可评估“精选地点包”，但不影响官方路线完成数）。

### 1.4 成功指标（上线 4 周）

| 指标 | 定义 | 目标 |
|---|---|---|
| 漫游入口点击率 | 探索页 → 漫游地点卡/开始漫游 | ≥ 8% |
| 开始率 | 进入地点卡 → 开始漫游 | ≥ 45% |
| 完成率 | 开始漫游 → 正常结算（非放弃） | ≥ 55% |
| 手账生成率 | 漫游结算 → 生成/查看手账 | ≥ 35% |
| 次周复用 | 使用过漫游的用户次周再次漫游 | 不低于整体留存 |
| 路过感知 | 结算页/手账中出现 ≥ 1 条路过记录 | ≥ 80% |

---

## 2. 涉及领域与专家视角

漫游模式不是“再加一个地图页面”，它同时牵动内容策展、真实路网、POI 数据、专注体验、叙事生成、客户端架构与合规。下面按领域列出核心问题、专家会怎么设计、以及在本项目中的落点。

| 领域 | 核心问题 | 专家会怎么设计 | 本项目落点 |
|---|---|---|---|
| 产品 / 体验设计 | 漫游和“路线挑战”有什么本质不同？ | 把“完成”换成“陪伴”：没有终点、没有进度条、没有失败；入口放在探索页的“值得去的地方”，用高亮而不是新 Tab；专注页只保留计时、已走里程和路过的瞬间；结算页把重点从“完成了什么”转向“遇到了什么” | 探索页高亮 + 地点卡 + 出发配置 + 漫游专注页 + 结算/手账 |
| 城市漫游 / 旅游内容 | 哪些地点值得收录？怎么保证“好走、好看、有东西可路过”？ | 选可步行核心区/多街区（允许扩大 bbox、核心区绕行/重复），要求步行边密度、POI 密度、连通性达标；首批 3–5 个，宁缺毋滥；每个地点写一句编辑手记和最佳时段；避开需要门票/预约/危险路段的区域 | `roam_places.json` 策展字段；首批候选：巴黎玛黑/塞纳河、京都祇园东山、厦门鼓浪屿、杭州西湖、大理古城（按 OSM 覆盖门禁筛选） |
| GIS / 路网与路径规划 | 怎么保证轨迹沿真实街道、不穿建筑？怎么“随机”又不乱走？ | 用 OSM 步行路网（`footway`/`pedestrian`/`living_street`/`residential`/`path`/`steps` 等）建紧凑图；运行期按种子做带权随机游走 + 已走边降权 + 禁止立即回头 + POI 锚点引导；不强制闭环、允许任意点结束、允许核心区绕行/重复；轨迹只沿边几何拼接，不做直线插值 | 构建期 `tools/roam_bake.mjs`；端上 `RoamWalkGenerator`（纯 Dart，可单测） |
| POI / 地理数据 | 路过什么？怎么保证名字、类别、位置可信？ | 用 OSM `amenity`/`tourism`/`shop`/`historic`/`leisure` 标签映射到 12 个漫游类别（咖啡、面包、书店、风景、老建筑、博物馆、公园、小馆子、小酒馆、甜品、小店、剧场）；按名称去重；投影到轨迹 50 m 内才算“路过”；保留 OSM 署名；构建期缓存，运行期离线 | `roam_places.json` 内嵌 POI/encounter；`RoamEncounterEngine` |
| 专注 / 行为心理 | 路过提示会不会打断专注？无目的会不会让人不知道什么时候结束？ | 计时仍然给确定性边界（倒计时 5–90 分钟/正计时/番茄）；不显示进度条，减少“还差多少”的压力；路过提示要轻（底部小卡/轻震动，3–4 秒自动消失），频率约每 80–150 m 一次（冷却 45 s/80 m）；允许暂停/恢复；结算时再集中回放“遇到了什么” | 复用 `FocusTimerEngine`；复用 `FocusSessionEncounterToast`；频率/冷却在 domain 层可调 |
| 叙事 / 手账设计 | 怎么把“路过一家咖啡店”写成不假、不腻的句子？ | 不做自由生成，用“类别模板 + 地点名 + 时段/天气槽位”的确定性组合；每个类别准备 3–5 个句式，按种子选一个；**沉浸式虚构**：允许第一人称体验句，不标注想象；只使用真实 POI 名称/类别，不编造价格、具体人物身份、营业状态/交易事实；四语言各自维护模板；用户可编辑 | `RoamJournalComposer` + 领域文案接口 + ARB 模板；`TripData` 增加漫游字段或 `RoamTripData` |
| Flutter 客户端架构 | 怎么不破坏现有分层与专注/结算/手账链路？ | 领域模型与算法放 `domain/`（零 Flutter 依赖）；地点选择/高亮放 `features/explore/`；漫游会话复用 `features/focus_session/`（加 roam 模式）；结算/手账复用现有页面并加漫游分支；数据只经 `data/providers.dart`；地图统一 `TrailMap`；合成路线统一走 `RoamRouteResolver` | 见 §6 文件清单 |
| 数据工程 / 构建管线 | 数据从哪来、怎么更新、怎么控制包体？ | v1 用 Overpass `out body geom`（含节点 ID/几何）拉 3–5 个地点步行路网/POI，Node 直接建紧凑图；GraphHopper/BRouter 只做可选抽样校验；做简化、去重、评分、校验；产物入库 `assets/data/roam/`；CI 校验 schema、坐标范围、轨迹连续性、POI 距离、建筑/水面相交、路线质量；单地点预算 ≤ 600 KB（紧凑图） | `tools/roam_bake.mjs`、`tools/check_roam_data.mjs` |
| 后端 / 平台 | 要不要在线路由？route_proxy 用不用？ | 不依赖在线路由：构建期直接处理 OSM，运行期完全离线、无按次费用。route_proxy 当前 `FEATURE_ENABLED=false`，`workers.dev` 大陆不可直连，ORS 有配额；保留给未来“动态生成新地点/自定义漫游” | 不接线；在计划中保留演进路径 |
| 法务 / 隐私 / 合规 | 地图和 POI 数据怎么署名？会不会拿定位？ | 不申请定位权限，不采集用户位置；OSM 数据按 ODbL 署名“© OpenStreetMap contributors”并遵守衍生数据库 share-alike；OpenFreeMap/OpenMapTiles/Natural Earth/AWS terrarium 按各自要求署名；POI 名称来自 OSM，不抓取商业点评；隐私政策说明漫游不读取定位 | 地图 attribution、设置页数据来源说明、隐私清单、ODbL 数据开放说明 |
| QA / 测试 / 性能 | 怎么保证随机轨迹不穿墙、不卡顿、可恢复？ | 紧凑图随机游走 + 固定种子单测；轨迹连续性/边界/不重复边不变量；建筑/水面相交校验；encounter 触发边界测试；四语言 + 伪语言；离线/恢复/放弃流程测试；地图只渲染已走轨迹，控制 GeoJSON 体积 | `test/domain/roam_*`、`test/features/explore/roam_*`、`test/features/focus_session/roam_*`、golden |
| 增长 / 商业化 | 漫游会不会稀释付费路线？ | 漫游免费、独立统计，不计入官方路线完成数/收集成就；手账与分享海报可带地点名，形成自然传播；后续可做“精选地点包/季节地点”，但不影响官方路线权益 | 统计口径隔离；分享海报复用 |

---

## 3. 技术栈选型

### 3.1 Flutter 客户端（功能真源）

| 能力 | 选型 | 说明 |
|---|---|---|
| 语言 / SDK | Dart 3.13.7 / Flutter 3.47.9 | 仓库固定版本，不混用 PATH 其他 Flutter |
| 状态管理 | Riverpod 2.6.1 | 与现有 feature 一致；漫游会话用 `AutoDisposeFamilyNotifier` |
| 持久化 | drift（当前 schema v11） | 新增 `roam_sessions` 表（v12）；IO/Web 双实现 |
| 地图 | 原生 `TrailMap`（maplibre_gl 0.28.1） | 专注页复用 `TrailMapMode.focus` 的 3D 地图栈（DEM 地形/山体阴影、3D 建筑拉伸、暖色打光），新增 roam 显示开关；漫游默认倾斜跟随（tilt 50）；feature 不直接使用 maplibre_gl |
| 文案 | ARB 四语言 + 伪语言 | `app_zh/en/ja/zh_Hant.arb`；改完跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` |
| 数据资产 | `assets/data/roam/*.json` | 构建期烘焙，运行期只读；v1 紧凑图 `graphs/<placeId>.json`；可选精选路线 `routes/<placeId>.json`；`CatalogRepository` 同风格校验 |
| 音频 / 触觉 | 现有 `AmbientAudioService` + `HapticFeedback` | 路过提示可配轻震动；不新增音频依赖 |

### 3.2 构建期数据管线（`tools/`）

| 能力 | 选型 | 说明 |
|---|---|---|
| 路网 / POI 源 | OpenStreetMap（Overpass API；扩展时 Geofabrik 提取 + osmium） | v1 3–5 个地点用 Overpass `out body geom`（含节点 ID/几何）即可；镜像可配置，带 User-Agent 与重试；产物署名 ODbL |
| 紧凑图构建 | 自实现 Node 脚本（`tools/roam_bake.mjs`） | 从 OSM way 节点序列建图：节点=路口/端点/POI 吸附点，边=可步行街段；合并度 2 链；只保留最大连通分量；边带几何/长度/道路等级/街道名/POI/风景权重 |
| 可选校验 | GraphHopper `round_trip`/custom model、BRouter `hiking-beta` | **v1 非必需**；只用于抽样校验/质量对照；不进入运行期，不要求本地安装 Java/osmium |
| 质量评分 | 自实现（Node） | POI 密度、道路等级、长度误差、自重叠、转弯数、与已有路线重叠度；构建期筛选/校验 |
| 脚本运行时 | Node.js 24（仓库现有 tools 风格） | `tools/roam_bake.mjs`（建图/校验）、`tools/roam_scoring.mjs`（权重与评分函数）、`tools/check_roam_data.mjs`（CI 校验）；产物与 `build_manifest.json` 入库 |
| 几何处理 | 自实现 Douglas–Peucker 简化 + Haversine 累计 | 简化容差 ≤1 m 或保留原始 way 几何；不做 Catmull-Rom 加密；保留街道转折 |
| 成本 | 软件/数据免费（OSM ODbL、Node、OpenFreeMap、AWS terrarium DEM） | 成本=构建机 CPU/时间+工程；无运行期/按次费用；不调用在线 ORS/route_proxy；不使用 LLM |

> 构建期不需要在线路由 API：v1 用 Overpass 拉 3–5 个地点的步行路网/POI，Node 直接建紧凑图；GraphHopper/BRouter 只在需要抽样复核时本地运行。扩展到 8–12 个地点时再考虑 Geofabrik extract + osmium 裁剪。

### 3.3 HTML demo（评审用）

| 能力 | 选型 | 说明 |
|---|---|---|
| 页面 | 单文件 HTML + CSS + 原生 JS | 无构建步骤，直接打开；手机框 + 桌面说明布局 |
| 地图 | MapLibre GL JS 4.7.1（`design-demo/assets/maplibre-gl.js`） | 与仓库现有原型一致；底图用 `storybook_light` 风格 + OpenFreeMap 矢量瓦片；无 WebGL / 瓦片加载超时自动回退到内嵌静态地图（仍可完成地点卡、漫游、路过、结算与手账流程） |
| 数据 | 内嵌 GeoJSON / POI JSON | demo 内嵌 5 个地点、16 条轨迹，仅用于评审；正式版 v1 用紧凑图按任意时长生成路线（见 §5）；不依赖 demo 运行时网络（瓦片除外） |
| 交互 | 探索高亮 → 地点卡 → 出发配置 → 漫游动画 → 路过提示 → 结算/手账 | 支持 1×/10×/30×/60× 演示速度、暂停、跳到结束、换一条路线；**v2 需把 15/25/45 固定档改为 5–90 分钟 scrubber，并去掉路线末端 ping-pong** |

### 3.4 为什么不在运行期实时路由

- **离线优先**：专注场景不应依赖网络；用户可能在地铁/飞机/弱网环境。
- **成本与配额**：在线路由有免费额度/付费计划/服务器运维/按次计费；route_proxy 当前关闭且 `workers.dev` 大陆不可直连。构建期直接处理 OSM 无按次成本，运行期完全离线。
- **可复现**：同种子恢复会话必须得到同一条轨迹；端上紧凑图 + 确定性随机游走天然满足。
- **合规**：不把用户位置/轨迹上传到第三方；构建期只处理公开 OSM 数据。

### 3.5 为什么 v1 用紧凑图而不是路线池

- **任意时长**：用户选 5–90 分钟任意 5 分钟档，路线池需要 18 个时长档 × 20–50 条 × 3–5 地点，数据量和重复感都不可接受；紧凑图按目标里程现场生成。
- **任意点结束/续走**：紧凑图从当前节点继续延伸；路线池只能预烘焙有限延伸段，长走会折返或卡住。
- **包体**：紧凑图每地点约 200–600 KB，3–5 个地点约 1–3 MB；路线池每地点 60–150 条路线，按 demo 平均 75 点/2.5 km 估算约 0.4–1.2 MB/地点，且随档位增加。
- **实现难度**：紧凑图需要写端上生成算法，但省掉路线池的 GraphHopper/BRouter 构建链、候选评分/多样性筛选和大量数据校验；总体更简单、更可控。

---

## 4. 产品与交互设计

### 4.1 探索页入口（2D 高亮先行）

- 探索页地图上新增**漫游地点高亮**：在现有路线 Pin 之外，用琥珀色/暖色光晕标记策展地点；缩放较远时聚合为“漫游地点”胶囊，放大后显示地点名。
- 搜索面板新增“漫游地点”分区（或筛选 chip），列出首批地点卡片：地点名、国家/区域、一句编辑手记、最佳时段、预计漫游时长。
- 点击地点 → 底部地点卡：简介、标签、时长选择（5–90 分钟，5 分钟步进）、计时模式（倒计时/正计时/番茄）、标签、开始漫游。
- **3D 地球高亮**：M2b 可选；v1 先保证 2D `TrailMap` + 搜索面板可用，不阻塞主链路。
- 路线详情页 v1 不加“在此地漫游”，避免和徒步路线语义混淆；后续可评估。

### 4.2 出发配置

- 复用现有出发配置的计时模式、时长选择、事务标签、防分心、音景混音；去掉“路线进度/终点”语义。
- 时长选择复刻徒步专注：倒计时 5–90 分钟、5 分钟步进；正计时 90 分钟上限（漫游统一 5–90；实现时在 roam 分支把正计时上限设为 90）；番茄 10–60 分钟照旧。
- 地点摘要卡：地点名 + 区域 + “无目的地 · 沿真实街道漫游”。
- 时长与里程：按 100 米/分钟换算，目标里程 = 分钟 × 100 m/min × 1.2 余量；例如 15 分钟约 1.8 km、45 分钟约 5.4 km、90 分钟约 10.8 km。轨迹生成时按目标里程生成，走超时从当前节点继续延伸。
- 任意点结束：不强制闭环回起点；用户可随时手动结束，结算按当前位置；走超时继续延伸，不折返、不自动结算；允许核心区绕行/重复街段。
- 不检查路线解锁/付费；漫游免费。

### 4.3 漫游专注页

- 地图：复用 `TrailMap` 专注模式的 3D 地图栈（DEM 地形/山体阴影、3D 建筑拉伸、暖色打光），但**只显示已走轨迹**（渐显/实线），不显示剩余虚线、终点旗、里程碑。**追尾相机**：相机始终在角色正后方，`target = 角色位置`、`bearing = 前进方向`、`tilt 50`；转弯时平滑旋转（`easeCamera` 约 260ms，最短角插值），禁用旋转/倾斜手势，暂停冻结；缩放按地点范围取 14–15。角色在屏幕中心，前方路线可见；与徒步共用 3D 地形/建筑/打光；当前专注页 B4 顶视保持不变（是否统一另议）。3D 建筑可能遮挡轨迹/标签，M3 真机走查调 tilt/zoom；路线/头像层级压在建筑之上。
- **轨迹几何**：漫游必须跳过 `TrailMap._buildTrack` 的 Catmull-Rom 加密；只使用 OSM way 原始几何（或 ≤1 m 简化），避免街角被抹圆/切建筑。
- 顶部：地点名 + “漫游中”；不显示“下一站/终点/冲刺终点”。
- 底部 HUD：计时（倒计时/正计时/番茄）、已漫游里程（如“已漫游 1.2 km”）、暂停/结束；**不显示进度百分比/剩余里程**。
- 路过提示：当已走里程越过 POI 的 `atM` 时，底部弹出一张轻量卡片 3–4 秒：类别图标 + “路过 · {POI 名}” + 一句短描述（类别级 ARB 模板，如“咖啡香飘了出来”）；同时写入本次 encounter 列表；可选轻震动。复用现有 `FocusSessionEncounterToast` / `encounterToastTitle` / `encounterToastSubtitle` 机制。
- 频率：同一 POI 只触发一次；两次提示至少间隔 45 秒（或 80 m）；避免连续刷屏。
- 暂停/恢复：暂停时冻结计时与头像；恢复后继续；快照保存 `routeId`（含 placeId + seed）、`graphVersion`/`algorithmVersion`、`walkedMeters`、`currentNodeId`/`visitedEdgeIds`、encounters 与计时状态，恢复时重建轨迹；版本变化用存下的路线坐标兜底。
- 结束：任意点可结束，不强制回起点；倒计时到点提示（可继续/结算）、正计时 90 分钟上限、番茄照旧；手动结束进入结算；放弃走现有滑动确认。

### 4.4 结算页

- 标题：地点名 + “漫游结算”；不显示“完成路线/抵达终点”。
- 统计：专注时长、已漫游里程、路过数量、今日累计/连续天数；不显示路线进度条/总路线里程。
- 路过列表：按时间顺序展示 encounter（图标 + 名称 + 类别 + 一句短句），可展开。
- 手账预览：展示生成的漫游手账段落与路线缩略图；按钮“查看手账”“再漫游一次”（换一个种子/路线）。
- 海报/分享：复用现有海报能力，标题改为“在 {地点} 漫游”，附路线缩略图与 1–2 条路过；不显示完成进度。
- 结算语义：`justFinished` 对 roam 恒为 false，但结算页需要独立的 `isRoam` 分支决定标题/按钮/跳转；不能只靠 `justFinished` 判断“查看手账”。

### 4.5 手账

- 漫游手账是一页独立的“漫游手记”，不混入官方路线手账的“完成路线”叙事。
- 内容结构：
  1. 标题：`{地点} · 漫无目的地走了一会儿`（四语言模板）。
  2. 日期 / 天气 / 时段 / 时长 / 里程。
  3. 开篇：1 句“没有目的地”的引导。
  4. 路过段落：从 encounter 列表选 2–4 条（优先咖啡/面包/书店/风景/老建筑），每条用类别模板生成一句；保留真实 POI 名。
  5. 收尾：1 句轻反思（模板池）。
  6. 路线缩略图：已走轨迹的 SVG/画布折线 + 起点圆点（无终点旗）。
- **沉浸式虚构**：允许第一人称体验句（如“忍不住停下喝了一杯”“在门口翻了几页书”），**不标注“想象/虚构”**；只使用真实 POI 名称/类别，不编造价格、具体人物身份、营业状态/交易事实；用户可在手账工作室里继续编辑。
- 示例（中文）：
  > 没有目的地，也没有要赶的路。从塞纳河边出发，沿着小巷慢慢走。
  > 路过「Café de Flore」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。
  > 路过「Shakespeare and Company」，在门口翻了几页书，记下了下次要来的书名。
  > 路过「Pont Neuf」，桥上的风把河面吹皱，站了一会儿。
  > 原来不赶路的时候，城市会把细节还给你。
- 四语言模板各自维护；伪语言自动生成；用户可编辑。
- 领域层不依赖 Flutter/ARB：`RoamJournalComposer` 接收领域文案接口（类似 `JournalGenerationCopy`），由 UI 边界注入当前语言模板；`JournalRenderRef` 增加 `kind = 'roam'` 并携带漫游快照（placeId/seed/encounters/routeSnapshot），切语言时用 `RoamJournalComposer` 重建。

### 4.6 统计口径

| 数据 | 漫游是否计入 | 说明 |
|---|---|---|
| 专注时长 / 今日分钟 / 连续天数 | ✅ | 走现有 `FocusSession` / `Trek` 结算 |
| 总里程 | ✅ | `Trek.walkedMeters` 累加 |
| 手账 / 分享 | ✅ | 独立漫游手账页 |
| 完成路线数 / 路线收集成就 | ❌ | `RouteAccess.completedRouteIds`、`HomeView.finishedCount`、`JournalStatsAggregator.finishedPerRoute/completedRoutesCount/maxRouteRepeat`、`TrekProgressEngine.completedTreks`/`completedTreksProvider` 全部过滤 `roam:` |
| 官方路线解锁 / 付费 | 不影响 | 漫游免费，不写 `unlocked_routes` |
| 漫游次数 / 漫游里程 | ✅（独立口径） | 来自 `roam_sessions`，后续可做漫游专属成就 |

---

## 5. 数据与算法设计

### 5.1 领域模型（纯 Dart）

```dart
// lib/domain/models/roam_place.dart
class RoamPlace {
  final String id;
  final String name;
  final String englishName;
  final String country;
  final String? countryCode;
  final String region;
  final double centerLat;
  final double centerLng;
  final double radiusM;
  final double south;
  final double west;
  final double north;
  final double east;
  final String blurb;
  final List<String> tags;
  final String bestTime;
  final String coverAsset;
  final bool featured;
  final List<RoamStartAnchor> startAnchors; // 2–4 个策展起点（地标/地铁口）
  final String graphAsset; // v1 紧凑图
  final List<RoamRouteSeed> curatedRoutes; // 可选精选路线；v1 可为空
}

class RoamStartAnchor {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final String? nodeId; // 图上节点
}

class RoamGraph {
  final String placeId;
  final String graphVersion;
  final List<RoamNode> nodes;
  final List<RoamEdge> edges;
  final List<RoamPoi> pois;
}

class RoamNode {
  final String id;
  final double lat;
  final double lng;
}

class RoamEdge {
  final String id;
  final String fromNodeId;
  final String toNodeId;
  final List<LatLngPoint> geometry; // OSM way 原始几何（或 ≤1m 简化）
  final double lengthM;
  final String roadClass; // footway/pedestrian/living_street/residential/service/path/steps...
  final String? streetName;
  final List<String> poiIds;
  final double scenicWeight;
  final bool isDeadEnd;
}

class RoamPoi {
  final String id;
  final String name;
  final String? nameEn;
  final RoamPoiCategory category;
  final double lat;
  final double lng;
  final String shortLineKey; // 类别级 ARB 模板 key
}

class RoamRouteSeed {
  final String id;
  final String name;
  final String seed;
  final int? durationMinutes; // 精选路线可固定；运行时生成可为 null
  final double targetM;
  final List<LatLngPoint> coordinates;
  final double distanceM;
  final List<RoamEncounterSeed> encounters;
}

class RoamEncounterSeed {
  final String poiId;
  final String name;
  final String? nameEn;
  final RoamPoiCategory category;
  final double atM; // 沿轨迹累计里程
  final double lat;
  final double lng;
  final double offsetM; // 距轨迹的垂直距离（≤ 50m）
  final String shortLineKey;
}
```

```dart
// lib/domain/models/roam_session.dart
class RoamSession {
  final String id;
  final String routeId; // roam:<placeId>:<seed>
  final String placeId;
  final String seed;
  final String? graphVersion;
  final String? algorithmVersion;
  final String startedAt;
  final String endedAt;
  final double distanceM;
  final double effectiveSeconds;
  final int durationMinutes;
  final String timerMode;
  final List<RoamEncounter> encounters;
  final String? journalPageId;
  final String? trekId;
  final String? sessionId;
  final String? routeSnapshotJson; // 版本变化兜底
}

class RoamEncounter {
  final String poiId;
  final String name;
  final RoamPoiCategory category;
  final double atM;
  final double atSeconds;
  final DateTime triggeredAt;
}
```

`RoamPoiCategory` 枚举：`cafe / bakery / bookshop / sight / heritage / museum / park / food / bar / sweets / shop / culture`。展示名走 ARB（`roamPoiCategory*`），不在 domain 写中文。

**合成 Route 约定**：不新增 `RouteSource` 字段；`Route` 仍用现有模型（[route.dart](../focustrail_flutter/lib/domain/models/route.dart)）。`RoamRouteResolver` 负责把 `roam:<placeId>:<seed>` 解析成合成 `Route`：`id = routeId`、`name = <place> · 漫游`、`englishName = <placeEn> · Roam`、`region = place.region`、`country = place.country`、`countryCode = place.countryCode`、`mountainRange = ''`、`themes = place.tags`、`difficulty = 1`、`distanceKm = 轨迹长度/1000`、`elevationGainM = 0`、`daysSuggested = 1`、`coverImage = place.coverAsset`、`priceType = free`、`intro = place.blurb`、`bestSeason = place.bestTime`、`disclaimer = ''`、`coordinates` 带 `ele = 0`（或 DEM 值）、`milestones = []`。所有 `routeById` 消费者通过 `RoamRouteResolver` 或 `roam_sessions` 解析，不直接查 `catalog.routeById`。

### 5.2 紧凑步行图构建（v1）

目标：每个地点烘焙一张可步行小图，运行期按任意时长生成路线；构建期本地/离线完成，运行期只读产物。

1. **地点与起点锚点**：`tools/roam_places.mjs` 维护 3–5 个地点中心/半径/bbox、2–4 个起点锚点（地标/地铁口/广场）、编辑手记、标签、最佳时段；起点锚点需落在可步行路网上（构建期吸附到最近边/节点，记录 `nodeId`）。
2. **OSM 数据准备**：v1 用 Overpass `out body geom`（含节点 ID/几何）拉地点 bbox 内步行 way 和 POI；带 User-Agent、缓存、重试；记录 OSM snapshot 日期到 `build_manifest.json`。扩展到 8–12 个地点时改用 Geofabrik extract + `osmium extract`。
3. **建图**：从 OSM way 节点序列建图；节点=交叉点/端点/POI 吸附点；边=可步行街段，带折线几何、长度、道路等级、街道名、POI 列表、风景权重；合并度 2 链；只保留最大连通分量；死路保留但降权。
4. **道路过滤**：保留 `highway` ∈ `footway/pedestrian/living_street/residential/service/path/steps/unclassified` 等；排除 `foot=no/private`、`access=no/private`、`construction`、`ferry`、`motorway/trunk`；v1 排除 `indoor=yes`、`tunnel=yes`（避免 3D 建筑内“穿楼”视觉）；桥保留。
5. **边权**：`pedestrian/footway/living_street` > `residential` > `service`；`steps` 降权；POI 密度/风景标签加分；已走边降权；主干道/私路/施工排除或重罚；不走出地点 bbox/半径。
6. **POI 吸附**：POI 吸附到边（≤ 50 m）；同名去重；类别白名单；按间距 ≥85 m 生成，5 分钟约 4–6 个、90 分钟约 20–30 个（不固定 8–22）；优先咖啡/面包/书店/风景/老建筑；类别级短描述走 ARB，不逐 POI 生成。
7. **几何**：只拼接边几何，不做跨建筑直线插值；输出前 Douglas–Peucker 简化（≤1 m 容差）或保留原始 way 几何；**不做 Catmull-Rom 加密**。
8. **确定性/版本**：`graphVersion` 写入 `build_manifest.json`；`routeId = roam:<placeId>:<seed>`；同输入可复现；产物入库，CI 只校验不调用外部 API。

### 5.3 运行期路线生成（`RoamWalkGenerator`）

1. **输入**：`RoamPlace`、`RoamGraph`、`seed`、`targetM`（= 分钟 × 100 × 1.2）、可选 `startNodeId`/`currentNodeId`、`visitedEdgeIds`。
2. **起点**：按 seed 选起点锚点（或恢复时用 `currentNodeId`）。
3. **生成**：在紧凑图上做**带权随机游走**：按边权 + Gumbel/随机扰动选下一条边；禁止立即回头；已走边降权；死路降权；POI 密度/风景加分；可选先用 Dijkstra 走到高 POI 锚点再随机游走；允许核心区绕行/重复街段；不强制闭环；不走出 bbox/半径。
4. **长度控制**：累计里程达到 `targetM` 后停止；若用户继续走，从当前节点继续生成/延伸，不折返、不自动结算。
5. **候选与评分**：默认每个 seed 生成 1 条；需要“换一条”时换 seed；可选生成 2–3 条候选，按 POI 密度、风景分、道路类型、长度误差、自重叠、转弯数评分取最优。
6. **确定性**：`Mulberry32(seed)`；`seed` 写入 `routeId`；快照存 `graphVersion`/`algorithmVersion`/`walkedMeters`/`currentNodeId`/`visitedEdgeIds`/`encounters`；版本变化用存下的路线坐标兜底。
7. **性能**：图规模约数千节点/边；随机游走毫秒级；生成 5–90 分钟路线不卡 UI；生成结果缓存当前会话。

### 5.4 路过（Encounter）引擎

- 构建期：POI 吸附到边（≤ 50 m）；同名去重；按类别多样性 + 间距（≥ 85 m）挑选；5 分钟约 4–6 个、90 分钟约 20–30 个（不固定 8–22）；类别级短描述走 ARB，运行期不调 LLM。
- 运行期：`RoamEncounterEngine` 根据 `walkedMeters` 与 `encounters` 计算新触发项：
  - `walkedMeters >= atM` 且未触发过；
  - 与上一次触发至少间隔 `minGapMeters`（默认 80 m）或 `minGapSeconds`（默认 45 s）；
  - 触发后写入 `encounters` 列表并回调 UI toast。
- 恢复会话：根据当前 `walkedMeters` 重算已触发集合（不重播 toast）。
- 频率调参放 domain 常量，便于按真机体验调整。

### 5.5 手账生成

- `RoamJournalComposer`（纯 Dart）输入：`RoamPlace`、`RoamSession`、`RoamEncounter` 列表、领域文案接口（不是 `AppLocalizations`）、种子。
- 输出：标题、开篇、2–4 条路过句、收尾、路线缩略图数据。
- 模板按类别维护 3–5 个句式；槽位：`{name}`、`{place}`、`{timeOfDay}`、`{weather}`；按种子选句，避免每次一样。
- 沉浸式虚构：允许第一人称体验句，不标注想象；只使用真实 encounter 的 POI 名与类别；不编造价格、具体人物身份、营业状态/交易事实；用户可在手账工作室编辑。
- 与现有手账的关系：`TripData` 增加可选 `roam` 字段（或新增 `RoamTripData` 适配器）；`JournalStudioController` 支持 `startWithRoam(RoamSession)`；`JournalPage` 的 `tripSnapshotJson` 保存漫游快照；`JournalRenderRef` 增加 `kind = 'roam'` 并携带漫游快照；`JournalComposer.rebuildText`/`localizeEntry` 增加 roam 分支，切语言时用 `RoamJournalComposer` 重建。

### 5.6 持久化与结算

- **`roam_sessions` 表（schema v12）**：`id`、`routeId`、`placeId`、`seed`、`graphVersion`、`algorithmVersion`、`startedAt`、`endedAt`、`distanceM`、`effectiveSeconds`、`durationMinutes`、`timerMode`、`encountersJson`、`journalPageId`、`trekId`、`sessionId`、`routeSnapshotJson`、`createdAt`。用于结算页/手账/归档/足迹读取，以及 `roam:` 路线解析。
- **结算**：复用 `FocusSettlementComputation`，增加 `roam` 分支：
  - `SettlementRequest` 增加可选 `roam` 字段（placeId/seed/encounters/routeSnapshot/durationMinutes/timerMode）；
  - `SettlementResult` 增加可选 `roam` 字段（`RoamSession`/encounters/placeId/seed/routeSnapshot）；
  - `Route` 为 `RoamRouteResolver` 构造的合成路线（见 §5.1）；
  - `SettlementEngine.compute` 对 roam 不做 `justFinished` 判定、不截断 `newWalkedMeters`（无终点）；
  - `buildTrekAfterSettlement` 对 roam 直接 `status = finished`（不进入首页“进行中旅程”），`finishedAt = now`；
  - 写入 `FocusSession` + `Trek`（routeId 为合成 id）+ `roam_sessions`；`SettlementRepository`/`IoFocusStore.settle`/`WebFocusStore.settle` 同步写 `roam_sessions`；
  - `RouteAccess.completedRouteIds` 过滤 `roam:` 前缀；`HomeView.finishedCount`、`JournalStatsAggregator`、`TrekProgressEngine.completedTreks`/`completedTreksProvider` 同样过滤；成就/路线统计只认官方目录。
- **快照恢复**：`ActiveFocusSnapshot` 增加 `placeId`/`seed`/`graphVersion`/`algorithmVersion`/`currentNodeId`/`visitedEdgeIds`/`encountersJson`/`routeSnapshotJson`（含路线坐标）；`FocusTimerEngine.restore` 保留 roam 字段；`FocusSessionView` 通过 `RoamRouteResolver` 拿到合成 Route，不查 `catalog.routeById`；`HomeView` 快照恢复入口同样通过 `RoamRouteResolver` 解析；版本变化用 `routeSnapshotJson` 兜底。
- **Web 预览**：`providers_web` 用内存 store 实现同一接口（不持久化），保证预览可走通；`WebFocusStore` 增加内存 `roam_sessions`。
- **数据清理/迁移**：`contentTableNames` 加入 `roam_sessions`（与 `focus_sessions`/`treks` 同属用户内容数据）；`clearAllData`/`resetDemoData` 清理 `roam_sessions`；补 v11→v12 迁移测试与备份说明。

### 5.7 路线准确性与覆盖性

**结构保证**：

- 路线几何 = OSM way 原始节点序列拼接；图边只来自 OSM way；路线只能沿图边走，不会在 waypoint 之间拉直线。
- 漫游跳过 `TrailMap._buildTrack` 的 Catmull-Rom 加密；简化容差 ≤1 m 或直接不简化；`buildCumulativeTrack` 的 `distanceKm` 由几何长度计算，避免缩放拉伸。
- 建图排除私路/施工/轮渡/主干道/室内/隧道；桥保留。

**校验门禁（`tools/check_roam_data.mjs` + 构建期）**：

1. 每段路线到所属 OSM way 的距离 ≤0.5 m；相邻点间距 ≤30–80 m，禁止跳点。
2. 路线与 OSM `building=*` 多边形相交 → 丢弃；与水面多边形相交且无 `bridge=yes` → 丢弃。
3. 只保留最大连通分量，起点锚点必须在分量内；路线不越出地点 bbox/半径；禁止立即回头，已走边降权，限制重复率。
4. 每个地点人工抽检 10 条路线；上线后保留用户反馈入口。

**残余风险**：OSM 本身可能有错（footway 穿过建筑、缺桥、施工、私路、室内通道）；OpenMapTiles 的 3D 建筑是概化数据，和 OSM 可能有细微偏差；tilt 50 的透视会让路线看起来“钻到建筑后面”。视觉上把路线/头像层级压在建筑之上，或适当降低 tilt，真机走查确认。

**覆盖性（粗略 OSM 统计，bbox 内 way/POI 数，未做连通性/可走性过滤）**：

| 地点 | bbox 面积 | walking ways | POI | ways/km² | POI/km² |
|---|---:|---:|---:|---:|---:|
| 巴黎 | 3.67 km² | 8,311 | 6,269 | 2,265 | 1,709 |
| 京都 | 5.08 km² | 3,850 | 3,330 | 759 | 656 |
| 鼓浪屿 | 2.54 km² | 397 | 323 | 156 | 127 |
| 杭州西湖 | 5.35 km² | 560 | 310 | 105 | 58 |
| 大理古城 | 5.58 km² | 715 | 457 | 128 | 82 |

结论：巴黎、京都覆盖明显好；鼓浪屿、杭州、大理稀疏，需要扩大范围/多街区或换覆盖更好的地点。首批：巴黎、京都、鼓浪屿（中国候选里 OSM 密度最高；若鼓浪屿校验不达标回退大理/杭州），用“最大连通分量 + 步行边密度 + POI 密度 + 建筑/水面校验通过率”做门禁，不达标不收录。

---

## 6. Flutter 落地方案

### 6.1 分层与文件清单（预计）

| 层 | 文件 | 职责 |
|---|---|---|
| domain/models | `roam_place.dart`、`roam_session.dart`、`roam_encounter.dart`、`roam_graph.dart` | 纯模型 + JSON 解析/校验 |
| domain/services | `roam_walk_generator.dart` | 紧凑图随机游走/延伸（纯函数，种子注入） |
| domain/services | `roam_encounter_engine.dart` | 按里程触发 encounter、冷却、恢复重算 |
| domain/services | `roam_journal_composer.dart`、`roam_journal_copy.dart` | 漫游手账模板拼装（领域文案接口，不 import l10n） |
| domain/services | `roam_route_resolver.dart` | `roam:<placeId>:<seed>` → 合成 `Route`；统一解析入口 |
| domain/services | `settlement_engine.dart`、`focus_settlement.dart`、`route_access.dart`、`journal_stats_aggregator.dart`、`trek_progress_engine.dart` | roam 分支：不自动完成、不计完成路线数、过滤 `roam:` |
| data | `assets/data/roam/places.json`、`assets/data/roam/graphs/<placeId>.json`、可选 `routes/<placeId>.json` | 烘焙数据（v1 紧凑图；可选精选路线） |
| data | `repositories/roam_repository.dart`、`providers_io.dart` / `providers_web.dart` / `providers_platform.dart` / `derived_providers.dart` | 加载/校验/查询；`roamPlacesProvider`、`roamSessionsProvider`、`roamPlaceByIdProvider` |
| data | `database/tables/roam_sessions.dart`、`app_database.dart`、`repositories/settlement_repository.dart`、`store/io_focus_store.dart`、`store/web_focus_store.dart` | schema v12 迁移 + 备份 + 结算写入 |
| features/explore | `ui/widgets/roam_place_highlight.dart`、`ui/widgets/roam_place_sheet.dart`、`controller/explore_controller.dart`、`ui/widgets/explore_search_panel.dart` | 2D 高亮、地点卡、选中态、搜索分区；3D 地球高亮 M2b |
| features/focus_session | `controller/focus_session_controller.dart`、`ui/widgets/roam_hud.dart`、`ui/widgets/roam_encounter_toast.dart`（复用现有 toast）、`ui/widgets/focus_session_presentation.dart`、`ui/widgets/focus_session_sheet.dart`、`ui/widgets/focus_session_scene.dart`、`ui/focus_session_view.dart` | 漫游会话状态、地图、HUD、路过提示、快照、延伸 |
| features/settlement | `ui/settlement_view.dart`、`ui/widgets/settlement_*` | 漫游结算分支、路过列表、手账预览、海报、再漫游 |
| features/journal | `controller/journal_studio_controller.dart`、`domain/services/journal_composer.dart`、`domain/models/journal_render_ref.dart`、`domain/models/journal_models.dart`、`domain/services/journal_trip_factory.dart`、`domain/services/journal_layout_engine.dart`、`ui/journal_page.dart` | 漫游手账生成/编辑/重建 |
| features/home / archive | `features/home/ui/home_view.dart`、`features/archive/ui/trek_report_view.dart` | 快照恢复入口、归档报告解析 roam 路线 |
| shared/map | `trail_map.dart`、`trail_map_camera.dart`、`trail_map_layers.dart`、`trail_layers.dart`、`focus_extras.dart` | `roamMode`：跳过 densify、只画已走轨迹、隐藏剩余/里程碑、tilt/bearing、缩放 |
| shared/overlay | `overlay_controller.dart`、`overlay_motion.dart`、`app/overlay_host.dart` | 扩展 `FocusSessionOverlay` 或新增漫游覆盖层；同步 `docs/contracts/overlay.md` |
| l10n | `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | 地点/类别/手账模板/提示/结算/设置文案 |

> 约束：feature 之间禁止交叉 import；`domain` 零 Flutter 依赖；`domain/data` 禁止 import `l10n`；feature 只经 `data/providers.dart` 访问数据层；地图只走 `TrailMap`。

### 6.2 地图改动（`TrailMap`）

- 新增构造参数 `bool roamMode = false`（或 `TrailMapMode.roam`，二选一；建议参数，避免动 5 模式枚举与现有 golden；但需同步所有 `_isFocus`/`TrailMapMode.focus` 分支）。
- `roamMode == true` 时：
  - 复用 `TrailMapMode.focus` 的 3D 地形（DEM hillshade/color relief）、3D 建筑拉伸与暖色打光，不另起一套地图实现；
  - **跳过 `densifyTrack`**：`_buildTrack` 直接使用 `route.coordinates`（或 ≤1m 简化），避免 Catmull-Rom 切建筑；
  - 不渲染 `routeBase` / `remaining` / `milestones`，只渲染 `walked` 轨迹 + 头像；
  - **追尾相机**：`target = 角色位置`、`bearing = 前进方向`、`tilt 50`；转弯时平滑旋转（`easeCamera` 约 260ms，最短角插值）；禁用旋转/倾斜手势；暂停冻结；缩放按地点 `radiusM` 取 14–15；与徒步共用 3D 地形/建筑/打光；当前专注页 B4 顶视保持不变；
  - 不显示终点/里程碑标记；任意点结束，走超路线继续延伸；路线/头像层级压在建筑之上；
  - 低画质 `AnimationQuality.low` 沿用 `focusUsesFlatBasemap` 降级（关闭 color relief/3D 建筑，保留 tilt + hillshade）。
- 契约更新：`docs/contracts/trail-map.md` 增加 `roamMode` 参数说明与默认值；`docs/contracts/overlay.md` 同步覆盖层载荷变化。

### 6.3 探索页改动

- `ExploreController` 增加 `selectedRoamPlaceId`、`roamHighlightVisible`；与现有路线选中互斥。
- 地图层：在 `TrailMap` 上叠加漫游地点高亮（`TrailMarkerKind` 或独立 overlay），2D 先行；3D 地球 `_GlobePinLayer` 高亮 M2b 可选。
- 搜索面板：新增“漫游地点”分区/筛选；地点卡点击打开 `RoamPlaceSheet`（底部抽屉）。
- 出发：`RoamPlaceSheet` 选择时长（5–90 分钟，5 分钟步进）/计时模式后打开漫游会话覆盖层。

### 6.4 专注会话改动

- `FocusSessionView` 支持 `roam` 入参（`RoamSessionSpec`：place、route、seed、encounters、graphVersion、algorithmVersion、routeSnapshot）；或新增 `RoamSessionView` 复用 `FocusSessionScene` 的组件。建议扩展现有 `FocusSessionView`，避免复制计时/音频/生命周期逻辑。
- `FocusSessionOverlay`/`OverlayHost`/`overlay_motion` 同步扩展；`FocusSessionView` 不查 `catalog.routeById`，改用 `RoamRouteResolver`。
- `FocusSessionController` 增加 roam 分支：
  - 不查 `catalog.routeById`，使用传入的合成 `Route`；
  - `_currentWalkedMeters` 对 roam 不 clamp 到 `route.totalMeters`；
  - `_maybeHandleTarget` 对 roam 不做 `currentWalked >= route.totalMeters` 自动结算；
  - 里程碑播报跳过（无 milestones）；
  - 每次 tick 调 `RoamEncounterEngine`，触发 toast 并记录；
  - 快照保存 `routeId`（含 placeId/seed）+ `graphVersion`/`algorithmVersion` + `walkedMeters` + `currentNodeId`/`visitedEdgeIds` + encounters + `routeSnapshotJson`，恢复时重建；版本变化用存下的路线坐标兜底；
  - 走超预生成路线时继续延伸，不折返、不自动结算；任意点结束；允许核心区绕行/重复；
  - `_findBaseTrek` 对 roam 明确“新会话从 0 起”或“恢复同一 active 会话”的语义，避免同 seed 误叠加旧里程。
- `FocusSessionPresentation` 增加 roam 分支：`currentWalkedMeters` 不 clamp；不计算/不展示 `progressPct`/`remainingMeters`/`nextMilestone`；`taskLine` 用地点名 + 漫游中；`weather` 用地点/时段兜底。
- `FocusSessionScene` 顶部状态条：显示地点名 + “漫游中”，不显示“下一站/终点/冲刺终点”。
- `FocusSessionSheet`：支持隐藏进度条与剩余里程，显示“已漫游 X km”。
- 路过提示：复用 `FocusSessionEncounterToast` / `encounterToastTitle` / `encounterToastSubtitle`；toast 3–4 秒；冷却 45 s/80 m。

### 6.5 结算与手账改动

- `SettlementRequest`/`SettlementResult` 增加 roam 字段；`SettlementView` 增加 roam 分支：标题、统计卡、路过列表、手账预览；`justFinished` 对 roam 恒为 false，但用 `isRoam` 决定“查看手账/再漫游一次/返回首页”的按钮与跳转。
- `SettlementCampHeader`/`SettlementStatsCard`/`SettlementBottomActions` 增加 roam 分支：不显示“抵达/完成路线/累计进度条/总路线里程”；显示地点名、专注时长、已漫游里程、路过数量。
- `SettlementView._replay` 对 roam 打开漫游出发配置/直接换 seed 开始，不打开 `DepartureConfigOverlay(routeId: roam:...)`（否则 `_MissingRoute`）。
- 海报：`renderSharePosterPng` 增加 roam 分支，标题“在 {地点} 漫游”，附路线缩略图与 1–2 条路过；不显示完成进度。
- `JournalStudioController` 增加 `startWithRoam(RoamSession)`；`TripData` 增加可选 `roam` 字段（或新增 `RoamTripData` 适配器）；`generateJournalLayoutElements` 支持漫游模板/映射（encounters → routeStops/highlights 等）。
- `JournalComposer`/`JournalRenderRef` 增加 `kind = 'roam'`；`rebuildText`/`localizeEntry` 增加 roam 分支，切语言时用 `RoamJournalComposer` 重建；`JournalPage` 的 `tripSnapshotJson` 保存漫游快照；`JournalStore` 无需新表（复用 `journal_pages`）。

### 6.6 数据层改动

- `RoamRepository.loadPlaces()`：读取 `assets/data/roam/places.json` 和 `graphs/<placeId>.json`，校验 id 唯一、坐标范围、图节点/边/连通性/边几何、POI 吸附距离 ≤50 m、encounter `atM` 单调、路线与建筑/水面不相交；失败 fail-fast（与 `CatalogRepository` 一致）。
- Provider：`roamPlacesProvider`（FutureProvider）、`roamSessionsProvider`（StreamProvider）、`roamPlaceByIdProvider`；`providers_io`/`providers_web`/`providers_platform`/`derived_providers` 同步。
- drift v12：新增 `roam_sessions` 表；迁移前自动备份；`contentTableNames` 加入 `roam_sessions`；IO/Web 双实现；补迁移测试。
- `RoamRouteResolver`：统一解析 `roam:` 路线；`HomeView` 快照恢复、`TrekReportView` 归档报告、`JournalComposer` 重建、`SettlementView` 再漫游都走它。
- `providers_web`：内存实现，保证 Web 预览可走通（不持久化，符合现有预览盲区）。

### 6.7 i18n 文案清单（新增 key 方向）

- 探索页：`roamEntryTitle`、`roamPlacesSection`、`roamPlaceCount`、`roamStart`、`roamDurationMinutes`、`roamNoDestinationHint`。
- 专注页：`roamFocusTitle`、`roamWalkedKm`、`roamEncounterToast`、`roamPaused`、`roamEndConfirm`。
- 类别：`roamPoiCategoryCafe/Bakery/Bookshop/Sight/Heritage/Museum/Park/Food/Bar/Sweets/Shop/Culture`。
- 地点：地点名/英文名/简介/标签/最佳时段（ARB 或内容覆盖层，四语言）。
- 手账：`roamJournalTitle`、`roamJournalOpening`、`roamJournalClosing`、`roamJournalEncounterCafe`（多句式，按类别拆 key 或分隔符）、`roamJournalNoEncounters`。
- 结算：`roamSettlementTitle`、`roamSettlementEncounters`、`roamSettlementAgain`、`roamSettlementViewJournal`。
- 设置/合规：`roamDataAttribution`（OpenStreetMap/ODbL）、`roamDataSources`（OpenFreeMap/OpenMapTiles/Natural Earth/AWS terrarium）。
- 错误/空态：`roamRouteMissing`、`roamGraphLoadFailed`、`roamNoEncounters`。

### 6.8 统计/归档/首页集成

- `RouteAccess.completedRouteIds` 过滤 `roam:`。
- `HomeView.finishedCount` 过滤 `roam:`；`HomeView` 快照恢复通过 `RoamRouteResolver` 解析 roam 路线。
- `JournalStatsAggregator` 的 `finishedPerRoute`/`completedRoutesCount`/`maxRouteRepeat` 过滤 `roam:`；`walkedKm`/`focusSessions` 保留漫游（按口径计入）。
- `TrekProgressEngine.completedTreks`/`completedTreksProvider` 过滤或解析 roam；`TrekReportView` 通过 `RoamRouteResolver` 打开 roam 报告（或归档列表过滤 roam，按产品决定）。
- `ArchiveView` 的 activeTrek 入口对 roam 走漫游出发配置，不走 `DepartureConfigOverlay(routeId: roam:...)`。

---

## 7. 构建期数据管线

### 7.1 输入

- 地点清单：`tools/roam_places.mjs`（或 JSON）维护 3–5 个地点的 id、名称、中心、半径、bbox、编辑手记、标签、最佳时段、2–4 个起点锚点。
- OSM POI：Overpass 查询 `amenity/tourism/shop/historic/leisure` 等标签，bbox 内 `out center`。
- OSM 步行路网：Overpass 查询 `highway` ∈ 可步行集合，bbox 内 `out body geom`（含节点 ID/几何）；缓存原始响应。
- 可选校验：GraphHopper/BRouter 只做抽样复核，不进入生产构建链。

### 7.2 输出

```
focustrail_flutter/assets/data/roam/
├── build_manifest.json      # OSM snapshot / 脚本版本 / 生成时间
├── places.json              # 地点元数据 + 起点锚点 + 图索引
├── graphs/
│   ├── paris.json           # 紧凑图：nodes/edges/pois/startAnchors
│   ├── kyoto.json
│   └── ...
└── routes/                  # 可选精选路线；v1 可为空
    ├── paris.json
    └── ...
```

单地点预算：紧凑图 ≤ 600 KB（简化后；按 200–600 KB 估算）；3–5 个地点总包体约 1–3 MB。路线池不再作为 v1 产物。

### 7.3 校验（`tools/check_roam_data.mjs`，CI）

- 地点 id 唯一、坐标在合法范围、半径/bbox 合理；
- 图：节点/边坐标合法、边几何连续、最大连通分量覆盖起点锚点、POI 吸附距离 ≤ 50 m；
- 轨迹：每条路线 ≥ 2 点、相邻点距离 ≤ 30–80 m（防止跳点穿建筑）、总长与 `distanceM` 误差 ≤ 2%；
- 路线质量：长度误差、自重叠、回头路比例、主干道/私路/施工/室内/隧道占比、POI 覆盖；
- 建筑/水面：路线与 OSM `building=*` 多边形不相交；与水面多边形相交且无 `bridge=yes` 则拒绝；
- encounter `atM` 严格递增且在 `[0, distanceM]`；POI 距轨迹 ≤ 50 m；
- 类别枚举合法；名称非空；四语言 key 存在；
- 产物与脚本版本/生成时间戳一致（可选）。

### 7.4 更新节奏

- 地点/POI 数据按季度或内容需求更新；脚本可重复运行、产物可 diff；
- 构建期本地/离线运行，不调用在线 ORS/route_proxy；不在 CI 中实时调用 Overpass/BRouter（避免外部依赖抖动）；只在人工更新数据时运行并提交产物；
- OSM 衍生数据按 ODbL 署名并遵守 share-alike；设置页/数据来源页提供说明。

---

## 8. 里程碑与批次

| 批次 | 内容 | 验收 | 可回滚 |
|---|---|---|---|
| **M0（暂缓）** | 本计划 v2 已更新；HTML demo 暂不更新（用户确认先不改，后续按 v2 同步） | 计划评审通过 | 仅新增文档 |
| **M1（已完成，已合并 master）** | 紧凑图构建（Overpass + Node）+ domain 模型/`RoamWalkGenerator`/`RoamEncounterEngine`/`RoamRouteResolver` + 校验脚本 + 单测；巴黎、京都、鼓浪屿 | `roam_*` 单测通过；数据校验通过；建筑/水面校验通过；`check_layers` 通过 | 独立提交，可 revert |
| **M2（已完成，PR #9）** | 探索页 2D 高亮 + 地点卡 + 出发配置（5–90 分钟）；3D 地球高亮 M2b 可选 | 探索页可选地点并进入漫游配置；现有探索测试/golden 不回归 | 入口可开关（feature flag） |
| **M3（已完成，PR 待合并）** | 漫游专注会话（默认倾斜 3D 地图/跳过 densify/HUD/encounter/快照恢复/任意点结束与续走） | 真机/预览可完成一次漫游；恢复一致；无终点/进度条；倾斜 3D 走查通过 | 独立提交 |
| **M4（已完成，PR 待合并）** | 结算 + 手账 + 统计口径 + 归档/首页解析 + 四语言 | 结算/手账可读；完成路线数不变；四语言 + 伪语言 | 独立提交 |
| **M5（已完成，真机走查除外）** | 测试补齐（domain/feature/golden）+ 性能/离线走查 | `--skip-builds` 全量通过；golden 更新经确认 | 测试提交 |
| **M6（已完成，真机走查除外）** | 发布前走查 + 文档同步（architecture/contracts/README） | 全量门禁；文档链接检查 | 发布批次 |
| **v1.1（地点扩展已完成）** | 扩展地点（10 个新地点，共 13 个；POI 吸附半径 50 m）；3D 地球高亮、精选路线池、离线地图/地形、漫游专属成就仍后续 | 13 地 `check_roam_data.mjs` 0 错误；四语言文案与测试通过 | 独立批次 |

> 每批独立验收、独立回滚；不把多个批次混在一个提交里（遵循 `AGENTS.md` 阶段四规则）。共享文件（`TrailMap`、`providers`、`overlay`、ARB、domain models）按 M1→M2→M3→M4 顺序改，避免并行冲突。

---

## 9. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| OSM 在部分城市/景区路网稀疏 | 轨迹绕路或无法生成 | 首批 3–5 个地点用连通性/密度门禁筛选；巴黎/京都优先；不达标不收录 |
| OSM 数据错误（footway 穿建筑、缺桥、施工、私路、室内） | 路线穿建筑/水面 | 建图排除私路/施工/室内/隧道；路线只沿 way 几何；建筑/水面多边形相交校验；人工抽检 10 条/地点 |
| `TrailMap` Catmull-Rom 加密切建筑 | 视觉穿楼 | 漫游跳过 `densifyTrack`；简化 ≤1m；`distanceKm` 由几何长度计算 |
| 3D 建筑遮挡轨迹/标签 | 可读性下降 | 默认 tilt 50 但 M3 真机走查调 tilt/zoom；路线/头像层级压在建筑之上；可提供顶视切换 |
| 路线重复感 / 随机游走走入死路 | 体验差 | 已走边降权、禁止立即回头、死路降权；允许核心区绕行/重复；换 seed；可选精选路线兜底 |
| POI 名称/类别噪声（连锁店、已关闭、同名） | 手账文案不可信 | 构建期去重、类别白名单、优先本地小店/景点；保留 OSM 原始名；用户可编辑 |
| 路过提示过于频繁/打扰 | 打断专注 | 冷却 45 s / 80 m；轻提示 3–4 s；可在设置里关闭提示（后续） |
| 手账文案重复/机械 | 新鲜感下降 | 每类 3–5 句式 + 种子选择；按地点/时段槽位；用户可编辑；后续可评估本地增强 |
| 沉浸式虚构与真实感冲突 | 用户误解/信任风险 | 只使用真实 POI 名称/类别；不编造价格、具体人物身份、营业状态/交易事实；用户可编辑；隐私/数据来源说明 |
| 走超预生成路线 | 折返/卡住 | 紧凑图从当前节点继续延伸；不折返、不自动结算；允许核心区绕行/重复 |
| 数据包体膨胀 | 安装包变大 | 紧凑图 200–600 KB/地点；3–5 地点 1–3 MB；简化几何；按需下载留到 v2 |
| 统计口径污染官方路线 | 付费路线价值被稀释 | `roam:` 前缀隔离；`RouteAccess`/`HomeView`/`JournalStatsAggregator`/`TrekProgressEngine` 全部过滤；单测锁定 |
| 快照恢复找不到合成路线 | 恢复失败 | `RoamRouteResolver` 统一解析；快照存 `routeSnapshotJson`（含路线坐标）；首页恢复入口走 resolver；解析失败给出明确错误 |
| 合成路线破坏 `routeById` 消费者 | 归档/手账/首页崩溃或缺失 | 统一 `RoamRouteResolver`；`TrekReportView`/`HomeView`/`JournalComposer`/`SettlementView` 全部接入；`roam_sessions` 存 `trekId`/`sessionId` |
| 大陆网络无法访问在线路由 | 功能不可用 | 路线生成完全离线；构建期直接处理 OSM；运行期不依赖 route_proxy/ORS/BRouter |
| OSM ODbL share-alike | 上架/合规风险 | 地图 attribution + 设置页数据来源；衍生数据库按 ODbL 提供说明/开放方式；隐私政策说明不读取定位 |
| OpenFreeMap/AWS terrarium 无 SLA | 地图/地形不可用 | 沿用现有在线行为；离线回退/静态图；后续评估自托管/离线包 |
| 内容/四语言/人工抽检工作量大 | 延期 | 首批 3–5 地点；类别级模板；先中文/英文，再补日文/繁中；人工抽检 10 条/地点 |
| 构建环境缺 Java/osmium | 构建阻塞 | v1 不需要 Java/osmium；Overpass + Node 即可；扩展时再安装 |
| demo 与 v2 不一致 | 评审误导 | M0 更新 demo：5–90 scrubber、不折返、轨迹补密/校验、手账沉浸式文案 |
| 共享文件并行冲突 | 合并冲突/回归 | 按 M1→M2→M3→M4 顺序改 `TrailMap`/`providers`/`overlay`/ARB/domain models；每批独立验收 |

---

## 10. 验收清单（Flutter 实施完成后）

- [ ] 探索页可见漫游地点高亮（2D 先行）；点击可打开地点卡并开始漫游。
- [ ] 首批 3–5 个策展地点；每个地点有紧凑图；路线按 5–90 分钟任意档生成；不强制闭环，可任意点结束。
- [ ] 漫游轨迹沿真实街道，不穿建筑/水面；建筑/水面校验通过；同种子可复现，换种子轨迹不同。
- [ ] 专注页无终点/进度条/剩余里程；默认倾斜 3D（tilt 50）；跳过 Catmull-Rom；计时、暂停、恢复、结束正常；走超路线可继续延伸。
- [ ] 路过 POI 触发轻提示并记录；结算页可见路过列表。
- [ ] 手账生成包含路过句子；四语言 + 伪语言可用；沉浸式虚构；可编辑。
- [ ] 漫游计入专注时长/总里程/连续天数；不计入完成路线数；首页/手账成就/归档全部过滤 `roam:`。
- [ ] 快照恢复后轨迹、里程、已触发 encounter 一致；首页有恢复入口。
- [ ] 不申请定位权限；断网可完成路线生成/计时/路过/结算（地图瓦片/3D 地形沿用现有在线行为）。
- [ ] `node tool/run_gates.mjs --skip-builds` 通过；`dart run tool/check_layers.dart` 通过；文档链接检查通过。

---

## 11. 附录：HTML demo 数据、覆盖性与署名

- Demo 文件：`design-demo/roam-mode-prototype.html`。
- 地点：巴黎（玛黑/塞纳河）、京都（祇园东山）、厦门鼓浪屿、杭州西湖、大理古城。
- 轨迹：demo 当前内嵌 16 条轨迹，长度 1.56–3.96 km；**16/16 条存在 >80 m 的相邻点跳变（最大 552 m）**，不满足 v2 的 80 m 连续性门禁；demo 当前仍是 15/25/45 固定档，且路线走完会 ping-pong。M0 需按 v2 更新：5–90 分钟 scrubber、不折返延伸、轨迹补密/校验；demo 数据不代表正式版规模。
- POI：构建期从 OpenStreetMap Overpass 拉取，按类别映射、去重、投影到轨迹 50 m 内；demo 内嵌真实名称与坐标。
- 底图：OpenFreeMap 矢量瓦片 + FocusTrail `storybook_light` 风格；MapLibre GL JS 4.7.1。
- 署名：© OpenStreetMap contributors（ODbL，含衍生数据库 share-alike 说明）；OpenFreeMap © OpenMapTiles；Natural Earth II（CC0）；AWS terrarium DEM（Mapzen/OSM）；BRouter（可选构建期校验，MIT）；GraphHopper（可选构建期校验，Apache 2.0）。
- 覆盖性粗略统计（bbox 内 way/POI 数，未做连通性/可走性过滤）：巴黎 8,311 ways / 6,269 POI；京都 3,850 / 3,330；鼓浪屿 397 / 323；杭州 560 / 310；大理 715 / 457。首批：巴黎、京都、鼓浪屿；若鼓浪屿校验不达标回退大理/杭州。
- 说明：demo 仅用于评审交互、视觉和手账文案；正式版 v1 用紧凑图按任意时长生成路线，v1.1 再扩展地点/3D 地球高亮/精选路线/离线能力。

---

## 12. 难度与成本对比（v1 → v2）

| 维度 | v1（原稿） | v2（本稿） | 变化 |
|---|---|---|---|
| 首批地点 | 8–12 个 | 3–5 个 | 内容/校验/包体约降 60–70% |
| 路线架构 | v1 路线池（15/25/45 × 20–50 条）+ v1.1 紧凑图 | v1 直接紧凑图，按 5–90 分钟任意档生成 | 去掉路线池构建/筛选/延伸段；省掉一轮返工 |
| 构建链 | GraphHopper/BRouter/Java/osmium 必选 | Overpass + Node 直接建图；GraphHopper/BRouter 可选校验 | 不用装 Java/osmium，不用下大 extract/segments |
| 运行期算法 | 随机最短路 + 3–5 候选评分 | 带权随机游走 + 防回头 + POI 锚点；默认 1 条/seed | 算法/测试面明显缩小 |
| 自由选时 | 固定 15/25/45 | 倒计时 5–90 分钟、5 分钟步进；正计时 90、番茄 10–60 照旧 | 满足“复刻徒步专注” |
| 探索入口 | 2D + 3D 地球高亮 | 2D 高亮 + 搜索面板先行；3D 地球 M2b 可选 | 少一块 3D 地球自绘 marker |
| 手账 | 复用现有模板 + 漫游元素 | 领域文案接口 + 漫游模板/映射 + `renderRef.kind='roam'` | 落点更明确，避免 domain import l10n |
| 结算/统计/快照 | 只提 `RouteAccess` 过滤 | 补 `SettlementRequest/Result`、`SettlementView`、`HomeView`、`JournalStatsAggregator`、`TrekReportView`、`JournalComposer`、`ActiveFocusSnapshot`、`RoamRouteResolver` | 漏判补齐，减少返工 |
| 路线准确性 | 只写“沿真实路网” | 明确跳过 Catmull-Rom、只沿 way 几何、建筑/水面相交校验、人工抽检 | 可验收、可门禁 |
| 估算工作量（一人） | 8–14 人周 | MVP 4–6 人周；完整打磨 6–9 人周 | 约降 40–50% |
| 估算工作量（两人并行） | 5–8 周 | 3–5 周 | 约降 35–45% |
| 直接现金成本 | 可做到 0（但需 Java/osmium/GraphHopper/BRouter 环境） | 可做到 0（Overpass + Node + 现有地图栈） | 现金仍为 0，环境/时间成本更低 |
| 隐性成本 | 内容/翻译/人工抽检/合规/构建机 | 同样存在，但地点从 8–12 降到 3–5，内容量约降 60% | 仍需内容/翻译/QA/ODbL 合规 |

**难度结论**：从“高”降到“中高”。剩余难点集中在三处：① 紧凑图建图与建筑/水面校验；② 与现有 Flutter 结算/手账/统计/快照/`TrailMap` 的集成；③ 3D 倾斜视角的真机视觉调参。计时、音频、地图引擎、手账编辑器等都可复用现有实现，不需要重写。
