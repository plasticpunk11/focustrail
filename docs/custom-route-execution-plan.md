# 自由起终点路线 · 执行计划

> 状态：**待评审，未执行**
> 日期：2026-12-20
> 范围：FocusTrail Flutter 客户端 + 新增路径规划代理服务
> 决策前提：用户选择「地图任意两点 + 真实路网规划」，且「免费 + 全链路打通（结伴 / 手账 / 成就 / 分享）」

---

## 0. 结论摘要

这件事**可行，但它不是“在地图上画一条线”**，而是三件事同时发生：

1. **路线从“平台内容”变成“用户数据”**：现在 `Route` 是 `assets/data/routes.json` 里的只读目录，`routeId` 是专注、结伴、手账、档案、解锁的共同主键。自由路线必须持久化到本地数据库，并让所有按 `routeId` 查路线的地方都能解析到它。
2. **新增一个路径规划服务**：客户端不能直连第三方 API 携带密钥。需要一个小型代理（BFF）负责密钥、限流、缓存、错误归一化和供应商切换。
3. **把“官方路线”和“自定义路线”分账**：自定义路线免费且全链路可用，但不能无限刷官方“完成路线数 / 收集类成就”，否则会稀释现有付费路线的价值。

推荐路线：

- **MVP 用 OpenRouteService（ORS）托管 API + 自建代理**：全球 OSM 覆盖、`foot-hiking` profile、可返回海拔与坡度/路型信息，免费额度约 2000 次路线请求/天（另有每分钟限制），适合先验证。
- **规模化后备用自建 Valhalla**：同一套代理接口后面可切换供应商，避免被单一服务锁定。
- **GraphHopper 托管 API 不作为主选**：官方覆盖列表未包含中国、日本，而现有目录里恰好有武功山、黄山、雨崩、富士山、熊野古道等路线。
- **先做 1–2 周数据可行性 spike**：在 20 组真实起终点上验证 OSM 是否有可步行路网、海拔是否合理、中国网络延迟是否可接受。**如果这一步不通过，后面的 UI 做得再漂亮也没有意义。**

粗估工作量：**约 30 人日**（1 名熟悉 Flutter + 后端的工程师，不含供应商商务/法务流程），分 7 个阶段，每阶段有独立验收门禁。

---

## 1. 需求定义与验收

### 1.1 用户故事

> 我在专注前不想只从平台给的 36 条路线里选。我想在地图上点一个起点、一个终点，App 按真实可步行路网帮我生成一条路线；我专注时沿着这条路线前进，结束后它能进手账、能和朋友结伴、能分享，和官方路线一样完整。

### 1.2 必须满足（P0）

| 编号 | 验收项 | 判定方式 |
|---|---|---|
| A1 | 探索页有明确入口进入“自定义路线” | 真机点按可达，非隐藏手势 |
| A2 | 可在地图上点选起点、终点，也可搜索地名选择 | 两种方式都能完成选点 |
| A3 | 起点/终点会吸附到最近可步行路网，并显示吸附距离 | 预览页可见“已吸附 12 m”或类似提示 |
| A4 | 生成结果包含：轨迹、总里程、累计爬升、预计专注时长、3–6 个里程碑 | 预览页逐项可见 |
| A5 | 可给路线命名，默认“起点 → 终点” | 名称可编辑并持久化 |
| A6 | 保存后能直接出发，专注地图沿自定义轨迹前进 | 专注页轨迹与预览一致 |
| A7 | 退出/杀进程后可恢复未结算的自定义路线专注 | 快照恢复后路线仍可解析 |
| A8 | 结算页、分享海报显示自定义路线名与进度 | 截图核对 |
| A9 | 自定义路线可发起结伴，队友沿同一里程前进 | 结伴创建/结算可用 |
| A10 | 自定义路线可生成手账，含标题、里程、里程碑、地图 | 手账预览可读 |
| A11 | 自定义路线不影响官方路线的付费解锁与“完成路线数” | 统计口径测试 |
| A12 | 全流程不申请设备定位权限 | Android/iOS 权限清单核对 |

### 1.3 明确不做（本轮非目标）

- 不做 GPS 实时定位、轨迹记录、导航转弯提示。
- 不做用户间公开分享路线、路线社区、UGC 审核。
- 不做账号体系与云端同步；自定义路线只存在本机。
- 不做端上离线路径规划（offline routing engine）。
- 不改造 `web/`（Next.js）；按仓库规则，它只跟随数据并保持可构建。
- 不做付费自定义路线；自定义路线免费。

### 1.4 成功指标

| 指标 | 定义 | 目标（上线 4 周） |
|---|---|---|
| 规划成功率 | 进入规划 → 成功生成路线 | ≥ 75% |
| 规划耗时 | 点“生成”到预览出现 | P50 ≤ 3 s，P95 ≤ 8 s |
| 开始率 | 生成预览 → 开始专注 | ≥ 45% |
| 完成率 | 自定义路线专注 → 走到终点 | ≥ 25%（受路线长度影响） |
| 次周留存 | 使用过自定义路线的用户 | 不低于整体留存 |
| 服务成本 | 路径规划请求数/日 | 免费额度内，超 80% 告警 |

---

## 2. 现状诊断（代码事实）

### 2.1 现有旅程链路

```
探索地图 / 首页推荐
  → RouteDetailOverlay(routeId)
  → DepartureConfigOverlay(routeId)
  → FocusSessionOverlay(routeId, config)
  → Settlement → Trek / FocusSession / Journal
```

关键事实：

- `lib/domain/models/route.dart`：`Route` 是不可变目录模型，`distanceKm` 是官方总里程，`totalMeters = distanceKm * 1000`；`coordinates` 是 `LatLngPoint(lat,lng,ele)`。
- `assets/data/routes.json`：36 条路线，里程 2.2–173.5 km，坐标点 5–744 个，每条 2–5 个里程碑，最后一个是 `isFinish`。
- `lib/domain/services/settlement_engine.dart`：专注里程固定 `effectiveSeconds / 60 * 100`，即 **100 米/分钟**。45 分钟 = 4.5 km。
- `lib/domain/models/catalog.dart`：`TrailCatalog.routeById` 是**同步**查找；启动时按 locale 加载一次，缓存于 `CatalogRepository`。
- `lib/data/providers_io.dart`：`catalogProvider` 是 `FutureProvider`，语言切换时重建。
- `lib/data/database/app_database.dart`：drift schema v11；`treks`、`focus_sessions` 只存 `routeId`，不存路线几何。
- `lib/domain/services/route_access.dart`：按 `priceType` / `isPro` / `unlockedRouteIds` 判定解锁。
- `lib/shared/map/trail_map.dart`：`TrailMapMode { explore, preview, focus, footprint, replay }`，轨迹由 `Route.coordinates` 构建。
- `assets/webview/focus_map.html`：Flutter 通过 `window.__focus.apply({type:'route', coords, totalMeters, milestones, landmarks})` 动态下发路线，**不依赖 routeId 查资源**，所以自定义几何可以直接复用 3D 地图。
- `lib/domain/services/journal_trip_factory.dart`：`TripData = f(Route, 叙事段, 会话历史)` 的纯函数；自定义路线只要构造出合规 `Route`，手账主体就能工作。
- `lib/features/party/ui/party_create_sheet.dart`：创建房间只传 `routeId` 与 `routeDistanceMeters`，队友是本地机器人（`shared/party/local_party_source.dart`），不涉及跨设备同步几何。
- `lib/data/providers_web.dart`：Web 是内存态、不持久化，仅用于视觉预览与对拍。

### 2.2 真正的改造难点

按难度排序，不是按 UI 显眼程度：

1. **`routeId` 解析链**：当前有 16 处 `catalog.routeById(...)` 与 14 处 `catalog.routes` 假设路线来自静态目录。自定义路线必须让这些调用点要么解析到自定义路线，要么明确排除。
2. **目录校验**：`TrailCatalog.validate()` 要求封面以 `assets/images/` 开头、里程碑首尾合规。自定义路线的封面是本地资源路径或占位图，不能直接塞进 `routes` 走同一套校验。
3. **启动加载与语言切换**：`catalogProvider` 目前只依赖 locale；加入自定义路线后要依赖数据库流/版本号，否则新建路线后目录不刷新。
4. **专注快照恢复**：快照只存 `routeId`，恢复时要保证自定义路线还在；如果用户删了路线，必须给出明确错误而不是崩溃。
5. **统计口径**：`completedRouteIds`、成就里的 `completedRoutes`、`walkedKm`、结伴目标、档案汇总，需要区分官方/自定义。
6. **地图选点**：现有 `TrailMap` 只有 `onMapBackgroundTap`，没有带经纬度的点击回调；需要新增 picker 模式或独立选点地图。
7. **第三方服务**：密钥、配额、缓存、错误码、中国大陆网络可达性、供应商条款，都是产品能否上线的一部分。

### 2.3 不能破坏的现有约束

- 分层：`domain` 零 Flutter 依赖；feature 之间不交叉 import；feature 只通过 `lib/data/providers.dart` 访问数据层。
- i18n：只改 `lib/l10n/arb/app_*.arb`，不手改 `generated/**` 和 `app_zh_XA.arb`；改完跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`。
- 门禁：`node tool/run_gates.mjs --smoke` 日常；`--skip-builds` 提交前；全量发布前。不要并发跑两个 `flutter test` / `flutter build`。
- golden 以 Windows 基准为准；只有确认视觉变更是预期才更新。
- 不提交 `.temp/`、`gates_log/`、`build/`、`.dart_tool/`、截图产物。

---

## 3. 领域拆解：这件事涉及哪些专家

| 领域 | 核心问题 | 专家会怎么做 | 在本计划中的落点 |
|---|---|---|---|
| 产品策略 | 自由路线是“新功能”还是“新品类”？ | 先定义 JTBD 与成功指标，再做最小闭环；用 feature flag 分阶段放量；把官方路线与自定义路线分账 | §1、§5、§11 |
| 户外/徒步 | 一条“好路线”不只是最短路径 | 关注登山口接驳、补给/下撤点、爬升、暴露感、季节/许可、SAC 难度；给出“预计行走时间”和风险提示 | §5.3、§6.4 |
| GIS/路径规划 | 任意两点如何变成真实可走轨迹 | 先吸附到路网，再用 `foot-hiking` costing 计算；检查吸附距离、路型占比、坡度、私有权限；对长距离和海洋点做前置校验 | §4、§6.3–6.4 |
| 后端平台 | 密钥、配额、缓存、供应商锁定 | 客户端永不持密钥；BFF 统一鉴权/限流/缓存/错误归一化；供应商适配器可切换 | §4.2、§6.3 |
| Flutter 客户端 | 路线变成用户数据后，状态如何不散 | 离线优先、不可变模型、drift 迁移、`routeId` 解析统一、快照兼容、删除保护 | §6.1–6.2、§6.6 |
| 数据/内容/i18n | 自动生成的名字、里程碑、手账文案是否可信 | 反向地理编码 + 模板 + 兜底；不硬编码中文；四语言 + 伪语言；缺数据不阻断 | §6.4、§6.8 |
| 法务/隐私 | 坐标算不算位置数据？OSM/ORS 怎么署名？ | 不申请定位权限；最小化上传、不落库原始坐标；隐私政策披露；ODbL/ORS 署名；安全免责声明 | §8 |
| QA/SRE | 全球地形 + 第三方服务，怎么保证不崩 | 数据矩阵、契约测试、错误注入、灰度、配额告警、回滚开关 | §10、§11 |
| 增长/商业化 | 免费自定义路线会不会侵蚀付费路线 | 自定义路线不计入官方完成数；官方目录继续卖“内容+收藏”；自定义路线做留存钩子 | §1.2、§6.7 |

### 3.1 一个关键的产品判断

现有产品的隐含承诺是：**“你走的是一条被编辑过的、有名字、有故事的路线。”**
自由路线会把这个承诺变成：**“你走的是你自己选的一段真实路。”**

这两句话都成立，但不能混在一起统计。否则用户会发现：随便点两个点、走 2 km，就能增加“完成路线数”，官方路线的收藏意义会被稀释。因此：

- 自定义路线：计入专注时长、里程、连续天数、手账、结伴、分享。
- 官方路线：继续独占“完成路线数”、路线纪念/收集类成就、世界足迹的国家/山脉统计。
- 自定义路线可以有独立的“自定义路线数 / 自定义里程”统计，后续再考虑专属成就。

---

## 4. 方案选择

### 4.1 路径规划供应商比较

| 方案 | 覆盖 | 徒步能力 | 成本/配额 | 主要风险 | 结论 |
|---|---|---|---|---|---|
| **ORS 托管（api.heigit.org）** | 全球 OSM | `foot-hiking`，可返回坡度、路型、SAC 难度、海拔 | 免费约 2000 次/天、40 次/分；以账号面板为准 | 第三方依赖、跨境延迟、条款需确认 | **MVP 主选** |
| **自建 Valhalla** | 取决于导入的 OSM extract | `pedestrian` costing，可 build elevation，支持离线/边缘部署 | 服务器 + 运维；无按次费用 | 运维复杂、数据更新、内存/磁盘 | **规模化后备** |
| GraphHopper 托管 | 官方覆盖列表含欧洲、美洲、中东/南非/澳洲，**未列中国、日本** | `hike` profile | 免费额度有限，公开资料称仅非商业 | 现有亚洲路线覆盖不足 | 不作为主选 |
| Mapbox Directions | 全球 | `walking`，非徒步专用 | 约 10 万次/月免费 | 步道质量、许可与地图绑定 | 备选，不优先 |
| 端上 Valhalla/WASM | 取决于预置 tiles | 可行 | 包体/内存/电量 | 移动端复杂度过高 | 远期探索 |

依据：

- ORS 当前入口为 `api.heigit.org`；旧 `api.openrouteservice.org` 已列入 2026 年 11 月关停计划（以官方公告为准）。这本身就说明**供应商会变，必须做适配层**。
- ORS 的 `foot-hiking` 支持 `extra_info` 中的 `steepness`、`traildifficulty`、`suitability`、`waytype`、`surface` 等，正好可用于路线质量评分。
- GraphHopper 官方文档的覆盖列表未包含中国、日本；与本项目目录不匹配。
- Valhalla 自建可用 `build_elevation=True` 为步行/骑行构建海拔，适合作为长期可控方案。

> 注：上述配额/价格来自公开资料与第三方指南，最终以供应商账号面板和合同为准；Phase 0 必须由人核对条款与商业使用限制。

### 4.2 推荐架构

```
┌─────────────────────────────┐
│ Flutter App                 │
│  Explore / Custom Planner   │
│  ── POST /v1/plan ──────────┼──►  Route Proxy (BFF)
│  ◄─ normalized JSON ────────┼──   · API key (secret)
│                             │     · 限流 / 配额 / 缓存
│  CustomRouteRepository      │     · 供应商适配器
│  (drift, local only)        │     · 错误归一化
│  TrailMap / Focus 3D        │     · 不记录原始坐标
└─────────────────────────────┘            │
                                           ▼
                                   ORS / Valhalla
```

为什么需要 BFF，而不是客户端直连：

- API key 不能进客户端包体；反编译即可盗用。
- 免费额度需要全局预算和按设备限流，客户端无法可信执行。
- 供应商响应格式/错误码不同，BFF 输出稳定契约，客户端不被供应商绑定。
- 缓存可以显著降低重复请求（同一起点/终点、同一路线预览）。

### 4.3 关键技术决策

| 决策 | 选择 | 理由 |
|---|---|---|
| 路线表示 | 复用 `Route`，新增 `RouteSource.custom` | 手账、结伴、专注、地图都已围绕 `Route` 工作；新模型会引发大面积分叉 |
| 目录合并 | `TrailCatalog` 增加 `customRoutes`，`routeById` 同时查官方与自定义 | 保持同步查找，改动集中在数据层 |
| 官方列表 | `catalog.routes` 仍只含官方 | 探索地图、商店、成就、推荐不被自定义路线污染 |
| 持久化 | 新增 `custom_routes` 表，存精简几何 + 里程碑 + 摘要 | 专注/手账离线可用；不依赖再次请求 |
| 几何精度 | 服务端简化到 ≤ 1500 点，保留海拔 | 控制 DB、webview 消息体和渲染成本 |
| 封面 | 先用统一“自定义路线”占位图，后续再做地图快照 | 避免首版引入图片生成/存储链路 |
| 删除 | 软删除；有进行中 trek 时禁止 | 保护手账快照与历史报告 |
| 供应商 | ORS → Valhalla 可切换 | 避免单点；为配额/覆盖/条款变化留后路 |

---

## 5. 产品设计

### 5.1 入口

- 探索页右下角新增 FAB：**“自定义路线”**（图标：路线/铅笔）。
- 首页“换一条路线”仍进探索；不新增首页入口，避免首屏过载。
- 首次进入显示一次性引导：**“点两个点，生成一条真实可走的路线。不会读取你的定位。”**

### 5.2 选点流程

```
[选择起点] → 地图点选 / 搜索地名
     ↓
[选择终点] → 地图点选 / 搜索地名
     ↓
虚线预览 A—B（直线距离，非最终路线）
     ↓
[生成路线] → loading（可取消）
     ↓
预览页：轨迹 + 里程 + 爬升 + 预计专注时长 + 质量提示 + 里程碑
     ↓
[命名] [开始专注] [保存]
```

交互细节：

- 顶部胶囊显示当前步骤：“点地图选择起点” / “点地图选择终点”。
- 起点为圆点，终点为小旗；与探索页符号语义一致。
- 选完后可“交换起终点”“重新选择”“清除”。
- 搜索使用反向/正向地理编码；结果需显示“国家/省/市 + 地名”，避免同名地点。
- 生成中禁止重复点击；提供取消。
- 生成失败保留已选点，用户可微调后重试。

### 5.3 预览页信息层级

第一屏必须回答四个问题：

1. **这是哪？** 起点名 → 终点名，区域。
2. **有多远？** 总里程、累计爬升、预计专注时长（里程 ÷ 100 m/min）。
3. **好不好走？** 质量标签（山野 / 混合 / 城市接驳）+ 一句风险提示。
4. **中间有什么？** 3–6 个里程碑，至少起点、终点。

次要信息：

- 海拔剖面（复用路线详情的 profile strip）。
- 路型占比（步道 / 土路 / 公路 / 台阶）。
- “已吸附到步道，偏移 12 m”提示。
- 免责声明：“路线由 OpenStreetMap 数据生成，仅供专注场景参考；真实出行请以当地标识、天气和许可为准。”

### 5.4 长度与难度引导

因为 **100 米/分钟** 是固定换算，路线长度直接等于专注承诺：

| 里程 | 预计专注 | 建议 |
|---|---|---|
| < 2 km | < 20 min | 允许，但标记“短途” |
| 2–15 km | 20–150 min | 推荐区间 |
| 15–40 km | 150–400 min | 提示“需要多次专注完成” |
| 40–80 km | 400–800 min | 强提示 + 二次确认，避免误选超长线 |
| > 80 km | > 800 min | **拒绝生成**，提示换近一点的点 |

建议硬上限 80 km、下限 0.5 km；这些值放在 domain 常量，便于调整。

### 5.5 失败与空状态文案

| 场景 | 文案方向 | 动作 |
|---|---|---|
| 点在海上/无路网 | “这个点附近没有可步行路网” | 提示移动选点 / 搜索附近地名 |
| 起终点太近 | “两点太近，换一个终点试试” | 保留起点 |
| 路线过长 | “这段路超过 80 km，先选近一点的两点” | 显示直线距离 |
| 吸附太远 | “起点离步道约 180 m，可能不是登山口” | 允许继续或重选 |
| 服务限流 | “路线服务忙，稍后再试” | 显示重试倒计时 |
| 无网络 | “生成路线需要网络；生成后可离线专注” | 重试 |
| 城市路段过多 | “这条路城市路段较多，山野感会弱一些” | 允许继续 |

---

## 6. 技术设计

### 6.1 领域模型

#### 6.1.1 `Route` 增加来源

```dart
enum RouteSource { official, custom }

class Route {
  // ...existing fields
  final RouteSource source; // default official
  bool get isCustom => source == RouteSource.custom;
}
```

兼容策略：

- `Route.fromJson` 缺省 `source` → `official`，36 条资产不需要改动。
- `toJson` 仅在 `custom` 时写 `source`，减少资产 diff。
- `==` / `hashCode` 纳入 `source`；`copyWith` 支持。
- 所有构造 `Route` 的测试 fixture 默认官方，不破坏现有测试。

#### 6.1.2 `TrailCatalog` 增加自定义集合

```dart
class TrailCatalog {
  final List<Route> routes;        // 官方，保持不变
  final List<Route> customRoutes;  // 新增，默认空

  List<Route> get allRoutes => [...routes, ...customRoutes];

  Route? routeById(String id) {
    // 先官方，再自定义
  }

  TrailCatalog withCustomRoutes(List<Route> routes) { ... }
}
```

规则：

- `validate()` 只校验官方 `routes`；自定义路线走独立的 `CustomRouteValidator`，不要求 `assets/images/` 封面。
- `narrativesFor(customId)` 仍返回空；手账层在为空时显式使用 `catalog.genericSegments`，不改变官方路线 D8 语义。
- `shortLabelFor(customId)` 回退到自定义路线名。

#### 6.1.3 新增 `custom_routes` 表（schema v12）

```dart
@DataClassName('CustomRouteRow')
class CustomRoutes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get startLabel => text()();
  TextColumn get endLabel => text()();
  TextColumn get region => text()();
  TextColumn get countryCode => text().nullable()();
  RealColumn get distanceMeters => real()();
  RealColumn get ascentMeters => real()();
  RealColumn get descentMeters => real()();
  TextColumn get bboxJson => text()();
  TextColumn get geometryJson => text()();   // [[lat,lng,ele],...] 已简化
  TextColumn get milestonesJson => text()();
  TextColumn get warningsJson => text().withDefault(const Constant('[]'))();
  IntColumn get qualityScore => integer().withDefault(const Constant(0))();
  TextColumn get source => text().withDefault(const Constant('ors'))();
  TextColumn get providerHash => text().nullable()();
  TextColumn get coverAsset => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
```

设计说明：

- `geometryJson` 用 `[lat,lng,ele]` 数组，保留 5 位小数；1500 点约 50–80 KB，SQLite 足够。
- `bboxJson` 用于地图 fitBounds，避免每次解析全几何。
- `providerHash` 用于同一 A/B 的去重与缓存命中。
- `deletedAt` 软删除；手账页已有 `tripSnapshotJson`，删路线不破坏已生成手账。
- 每设备最多 50 条自定义路线；超出提示删除旧路线（防止 DB 膨胀）。

### 6.2 目录合并与 Provider

```dart
final customRoutesProvider = StreamProvider<List<Route>>((ref) {
  return ref.watch(customRouteRepositoryProvider).watchActive();
});

final catalogProvider = FutureProvider<TrailCatalog>((ref) async {
  final locale = ref.watch(catalogLocaleProvider) ?? const Locale('zh');
  final base = await ref.watch(catalogRepositoryProvider).load(locale: locale);
  final custom = await ref.watch(customRoutesProvider.future);
  return base.withCustomRoutes(custom);
});
```

要点：

- `customRoutesProvider` 变化时，`catalogProvider` 自动重建；新建/删除后无需手动刷新。
- Web 版 `providers_web.dart` 用内存列表实现同一个 Provider 名称，保持 API 一致。
- `TrailCatalog` 仍可同步 `routeById`，不引入异步解析链。
- `IoFocusStore.rebuildTrekAggregates`（以及 Web 对应实现）的路线总里程表改用 `catalog.allRoutes`，否则自定义路线的进度统计会漏。
- `paidRouteIds(catalog.routes)` 保持官方，避免自定义免费路线被误判为付费。

### 6.3 路由代理 API（BFF）

#### 6.3.1 接口

`POST /v1/plan`

```json
{
  "start": [114.2368, 27.4312],
  "end": [114.1476, 27.4648],
  "profile": "foot-hiking",
  "locale": "zh-CN",
  "options": {
    "avoidFeatures": ["ferries"],
    "elevation": true,
    "extraInfo": ["waytype", "traildifficulty", "suitability", "steepness"]
  }
}
```

响应（归一化后）：

```json
{
  "provider": "ors",
  "distanceMeters": 24600,
  "ascentMeters": 1500,
  "descentMeters": 1480,
  "durationSeconds": 28800,
  "bbox": [114.14, 27.42, 114.24, 27.47],
  "geometry": [[27.4312, 114.2368, 480], [27.4320, 114.2350, 492]],
  "steps": [
    {"name": "龙山村", "distanceMeters": 800, "wayPoints": [0, 12], "type": 1}
  ],
  "start": {"label": "龙山村", "snapped": [114.2368, 27.4312], "snapMeters": 12},
  "end": {"label": "金顶", "snapped": [114.1476, 27.4648], "snapMeters": 8},
  "warnings": [{"code": "road_share_high", "value": 0.42}],
  "attribution": "openrouteservice · OpenStreetMap contributors"
}
```

注意：

- 上游调用形态：`POST https://api.heigit.org/openrouteservice/v2/directions/foot-hiking/geojson`（以官方文档为准）；代理负责把客户端契约转换为上游请求。
- ORS 请求坐标是 `[lng, lat]`；客户端内部是 `[lat, lng, ele]`。转换必须集中在一处，避免“路线跑到海里”。
- `elevation=true` 时 ORS 返回三维几何，第三维是海拔；解析器要兼容 2D/3D。
- `extra_info` 用于质量评分，不直接展示原始编码。
- 响应中的 `steps` 可能没有名字；里程碑生成器必须有兜底。

#### 6.3.2 代理职责

- 密钥：`ORS_API_KEY` 只存在服务端 secret。
- 校验：坐标范围、起终点不同、bbox 跨度上限（例如 1.5°）、body 大小。
- 限流：按匿名安装 ID 20 次/天、5 次/分；全局日预算 80% 告警。
- 缓存：`HMAC(profile + rounded coords + options)` → 归一化响应，TTL 24 小时；同一 A/B 不重复计费；缓存不与用户标识关联。
- 超时：12 s；仅对 5xx/网络错误重试一次，429 不重试。
- 错误归一化：见 §6.3.3。
- 日志：只记 requestId、耗时、状态、距离分桶、错误码；**不记原始坐标、不记用户标识**。
- 署名：响应与客户端 UI 保留 ORS/OSM attribution。

#### 6.3.3 错误码映射

| 上游 | 归一化 code | 客户端文案 |
|---|---|---|
| 2010 point not near road | `no_walkable_network` | 这个点附近没有可步行路网 |
| 2004 too long / too many points | `route_too_long` | 这段路太长，换近一点的两点 |
| 403 quota | `quota_exhausted` | 路线服务今日额度已用完 |
| 429 rate | `rate_limited` | 请求太频繁，稍后再试 |
| timeout | `timeout` | 生成超时，请重试 |
| 5xx | `provider_unavailable` | 路线服务暂不可用 |
| no path | `no_path` | 两点之间没有可步行路线 |
| same point | `same_point` | 起点和终点太近 |

#### 6.3.4 部署

- 首选 Cloudflare Worker + KV（最省运维）；但中国大陆访问稳定性需实测。
- 若大陆延迟不可接受，改用香港/新加坡的小型 Node 服务（腾讯云轻量/函数计算），同一套接口。
- Phase 0 必须从目标用户网络实测 P50/P95；不要只看办公室网络。
- 代理仓库独立于 Flutter：`server/route_proxy/`，含 `README.md`、`wrangler.toml`、`src/index.ts`、`test/`。

### 6.4 路线构建算法

输入：代理归一化响应。输出：合规 `Route` + 质量元数据。

#### 6.4.1 坐标与里程

1. 解析 `geometry`，统一为 `LatLngPoint(lat,lng,ele)`。
2. 用 haversine 计算原始长度，用于和 `distanceMeters` 对拍；偏差 > 5% 记 warning。
3. 按官方返回的 `distanceMeters` 归一化，保证里程碑与进度 1:1（复用 `buildCumulativeTrack` 的思路）。
4. 简化：Douglas–Peucker，容差 5–10 m，保留首尾与里程碑附近点；上限 1500 点。
5. 若简化后 < 2 点，拒绝。

#### 6.4.2 里程碑

目标 3–6 个（含起终点），规则：

1. 起点 `km=0`，名称 = 起点反向地理编码名；终点 `km=总里程`，`isFinish=true`。
2. 候选锚点：
   - ORS `steps` 中 `name` 发生变化且累计距离 ≥ 总里程 15% 的位置；
   - 或按 25% / 50% / 75% 等分；
   - 优先选择有名字的 step。
3. 中间点数量 1–4；相邻间距 ≥ `max(1 km, 总里程 × 15%)`。
4. 名称优先级：step 名 → 反向地理编码地名 → “路段 N”。
5. 名称去重；重复时加方位/里程后缀。
6. `note` 模板：`海拔 1,234 m · 累计 6.2 km` / `山脊 · 林间`。
7. `icon` 映射：起点 `trailhead`，垭口/山峰 `mountain`，终点 `flag`；无匹配用 `marker`。
8. 总里程 < 3 km 时只保留起点 + 终点。

#### 6.4.3 质量评分

用 ORS `extra_info` 与吸附距离计算 0–100 分（Phase 0 用真实样本校准）：

```
trailShare  = path/track/footway/steps 里程 / 总里程
roadShare   = primary/secondary/tertiary/residential 里程 / 总里程
snapScore   = 100 - min(100, max(startSnap, endSnap) / 2)
ascentScore = min(100, ascentPerKm / 30 * 100)
sacScore    = 根据 traildifficulty 映射
quality     = 0.35*trailShare*100 + 0.25*snapScore + 0.20*ascentScore + 0.20*sacScore
```

标签：

- ≥ 70：**山野路线**
- 40–69：**混合路线**
- < 40：**城市/接驳路线**（强提示，不阻断）

硬性拒绝：

- 起点或终点吸附 > 150 m；
- 总里程 < 0.5 km 或 > 80 km；
- 无有效几何；
- 路线包含轮渡（若 `avoidFeatures` 生效后仍有）。

#### 6.4.4 难度与元数据

- `difficulty`：由 `distanceKm/10 + ascent/500 + sac/2` 映射到 1–5，夹紧。
- `daysSuggested = max(1, ceil(distanceKm / 15))`。
- `terrain`：由 `waytype` / `surface` / `traildifficulty` 映射到现有 `TerrainTag`；未知则不填。
- `themes` / `themeCodes`：由地形与质量标签派生，必须使用现有合法 code。
- `region` / `countryCode`：反向地理编码；失败时用坐标格式化 + 空国家码。
- `mountainRange`：首版固定为本地化“自定义路线”；后续可用最近地标。
- `bestSeason`：首版“四季皆宜，出行前查天气”；不编造。
- `intro`：模板化，例如“从龙山村出发，沿山脊行进 24.6 km，累计爬升 1,500 m，抵达金顶。”
- `disclaimer`：使用专门的自定义路线免责声明，语气比官方路线更强。
- `coverImage`：`assets/images/route_cover_custom.jpg`（新增占位图）；后续可替换为地图快照。
- `priceType = free`；`priceYuan = null`。

### 6.5 地图与 3D

- 选点地图：给 `TrailMap` 增加 `TrailMapMode.pick` 或独立 `RoutePickMap`；新增 `onMapTap(LatLng)` 回调，保留现有 `onMapBackgroundTap` 语义。
- 预览地图：复用 `TrailMapMode.preview`，传入 `route`，自动 fitBounds；起终点用现有符号。
- 专注地图：
  - 2D/回退模式：`TrailMapMode.focus` 已支持任意 `Route`。
  - 3D webview：`FocusTerrainWebView` 已通过 `apply({type:'route', coords, milestones})` 下发，不需要按 ID 查资源；只需确认消息体大小与简化后的点数。
  - 海拔：webview 使用自身 DEM；自定义 `ele` 用于进度/海拔条，二者可能有小幅差异，属预期。
- 地图署名：保留 OpenFreeMap / OpenMapTiles / OSM；路径规划结果额外标注 “Routing · openrouteservice / OSM”。

### 6.6 持久化、离线与删除

- 生成预览阶段**不写库**；用户点“开始专注”或“保存”时才写入，避免垃圾数据。
- 写入前检查同一起终点（30 m 内）是否已有未删除路线；有则提示“打开已有路线”。
- 专注快照只存 `routeId`；恢复时通过 `routeById` 解析自定义路线。若路线被删，进入“路线不可用”状态，保留已结算历史，不崩溃。
- 删除：
  - 有 `active` trek → 禁止，提示先结束/放弃；
  - 有 `paused`/`finished` trek 或手账 → 允许软删除，历史报告仍可解析；
  - 软删除后从探索/手账选择器隐藏。
- 离线：
  - 生成路线需要网络；
  - 生成后几何、海拔、里程碑、结算、手账均本地可用；
  - 底图仍依赖在线瓦片，已有离线示意图回退；不要宣传“完全离线地图”。

### 6.7 全链路适配清单

| 模块 | 现状 | 需要的改动 | 官方/自定义边界 |
|---|---|---|---|
| 探索地图 | `catalog.routes` | 不合并自定义到主图层；新增入口 | 官方 only |
| 路线详情 | `routeById` | 自定义路线走独立预览页，不复用详情页的解锁/收藏 | 自定义独立 |
| 出发配置 | `routeId` | 自定义预览 → `DepartureConfigOverlay(routeId)` | 共用 |
| 专注会话 | `routeById` | 解析自定义；快照恢复保护 | 共用 |
| 结算 | `Route` | 名称/进度/海报 | 共用 |
| 结伴 | `routeId` + 总里程 | 创建/等待/结算解析自定义 | 共用 |
| 手账 | `catalog.routes` 选择器 | 增加“自定义路线”分组；`TripData` 用 generic 叙事 | 共用 + 分组 |
| 成就 | `completedRoutes` 官方 | 自定义只计里程/时长，不计完成路线数 | 分账 |
| 档案 | 逐条 trek 解析路线 | 自定义报告可用；世界足迹主图仍官方 | 分账 |
| 首页 | 活跃 trek 卡 | `routeById` 可解析即可 | 共用 |
| 商店 | `catalog.routes` | 不变 | 官方 only |
| 分享 | 结算海报/手账导出 | 显示“自定义路线”标签 | 共用 |

### 6.8 i18n 与内容

- 新增约 40 个 ARB key：入口、选点、搜索、生成中、错误、质量标签、里程/爬升/预计专注、命名、删除确认、自定义路线徽标、手账分组、结伴文案、免责声明。
- 四种真实语言：`app_zh.arb`、`app_en.arb`、`app_ja.arb`、`app_zh_Hant.arb`；伪语言由工具生成，不手改。
- 改完执行：

```bash
dart run tool/i18n.dart pseudo
flutter gen-l10n
```

- 内容：
  - 不把自定义路线写进 `routes.json`；
  - 手账使用 `narrative_generic.json` 的 4 段通用叙事；
  - 自定义路线的文案走模板 + 参数，不硬编码中文；
  - `JournalGenerationCopy` 增加“自定义路线 / 起点 → 终点”变体。

---

## 7. 数据与迁移

### 7.1 Schema v12

- 新增 `custom_routes` 表；`schemaVersion => 12`。
- `onUpgrade` 加 `if (from < 12) await m.createTable(customRoutes);`。
- 不修改 `treks` / `focus_sessions` / `journal_pages`；它们已通过 `routeId` / `tripSnapshotJson` 兼容。
- 不加索引也可（按主键查），但建议加 `deletedAt`、`updatedAt` 索引，便于列表排序。

### 7.2 兼容性

- 旧版本 `Route` JSON 无 `source` → 官方。
- 旧快照无自定义路线 → 不触发自定义分支。
- 旧手账 `tripSnapshotJson` 完整保存 `TripData`，删路线不影响已生成页面。
- 若用户从新版本降级到旧版本，旧版本不认识 `custom_routes` 表但 drift 允许存在额外表；需在 Phase 1 用旧包做一次打开测试。

### 7.3 数据体量

- 单条路线：≤ 1500 点 × ~40 B ≈ 60 KB；50 条约 3 MB。
- 启动加载：50 条 × 解析 ≈ 50–80 ms；可接受。
- 若未来超过 50 条，改为列表只加载摘要、进入详情再懒加载几何。

---

## 8. 安全、隐私与合规

### 8.1 隐私

- **不申请定位权限**：不引入 `geolocator` / `permission_handler` 的位置权限；选点只来自地图点击与地名搜索。
- 坐标仍属于位置数据：代理只做即时计算，不落库原始请求体/用户标识、不写原始坐标日志；缓存 key 用 HMAC，响应 TTL 24 小时，缓存只存归一化结果且不与用户标识关联。
- 隐私政策新增段落：
  - 你选择的起终点坐标会发送给路径规划服务以生成路线；
  - 不读取设备定位；
  - 不在服务器长期保存坐标；
  - 生成结果保存在本机。
- 若面向中国大陆用户，坐标出境到境外服务涉及跨境传输告知/同意；需法务确认，必要时改用香港/新加坡自建服务并做同等披露。

### 8.2 许可与署名

- 地图：继续保留 OpenFreeMap / OpenMapTiles / © OpenStreetMap contributors。
- 路径规划：在预览页/关于页加 “Routing · openrouteservice · © OpenStreetMap contributors”。
- OSM 数据按 ODbL；生成路线作为 Produced Work 使用，需署名。不要移除地图上的 attribution 按钮。
- ORS 条款：Phase 0 核对免费额度的商业使用、缓存、署名、二次分发限制；不要把 ORS 当作“无限免费”。

### 8.3 安全免责声明

自定义路线必须比官方路线更明确：

> 路线由开放地图数据自动生成，未经过人工勘线。可能经过私人土地、季节性封闭路段、涉水/陡崖/无信号区域。仅供专注场景的虚拟行进参考，不构成导航或安全建议。真实出行请携带纸质/离线地图，查询当地许可、天气与路况。

### 8.4 滥用防护

- 按匿名安装 ID 限流；不收集手机号/邮箱。
- 全局日预算；80% 告警，100% 熔断并返回友好错误。
- 请求体大小限制、bbox 跨度限制、坐标合法性校验。
- 不接受客户端传入的 `profile` 白名单之外的值，防止被当成通用代理。

---

## 9. 成本与容量

| 项目 | 估算 | 说明 |
|---|---|---|
| ORS 免费额度 | 约 2000 次路线请求/天、40 次/分 | 以账号面板为准；缓存后实际消耗更低 |
| 代理 | Cloudflare Worker 免费层 / 香港轻量服务器 | 视大陆延迟测试决定 |
| 缓存 | KV 1 GB 级 | 只存归一化响应，TTL 24 小时 |
| 端上存储 | 50 条 ≈ 3 MB | SQLite |
| 工程 | 约 30 人日 | 见 §11 |

容量推演：

- 1 万 MAU，每人每月创建 1 条 → 约 333 次/天，免费额度内。
- 5 万 MAU → 约 1666 次/天，接近上限；需要缓存命中 + 付费/自建。
- 10 万 MAU → 必须自建 Valhalla 或购买配额。

---

## 10. 测试与验收

### 10.1 测试分层

| 层级 | 内容 | 工具 |
|---|---|---|
| Domain 单测 | `RouteSource`、目录合并、里程碑生成、质量评分、难度映射、统计口径 | `flutter test` |
| 数据层 | drift v12 迁移、软删除、恢复、Web 内存实现 | `flutter test` + 内存库 |
| 代理契约 | 请求校验、错误映射、缓存、限流、超时 | Node 测试 / Worker 测试 |
| Widget | 选点、搜索、生成中、错误、预览、命名、删除确认 | `flutter test` + golden |
| 集成 | 模拟代理 → 生成 → 出发 → 专注 → 结算 → 手账 → 结伴 | `integration_test` |
| 真机 | 低端 Android / iPhone / Flutter Web | 手工 + 截图 |
| 数据 | 20 组真实起终点覆盖矩阵 | Phase 0 脚本 |

### 10.2 数据覆盖矩阵（Phase 0 必跑）

| 区域 | 样本 | 关注点 |
|---|---|---|
| 中国 | 武功山龙山村→金顶、黄山、雨崩、香八拉 | OSM 步道是否存在、吸附距离、中文地名 |
| 日本 | 富士吉田→山顶、熊野古道 | 步道/神社路径、日文地名 |
| 尼泊尔 | EBC 起点→南池 | 高海拔、长距离 |
| 欧洲 | TMB、Laugavegur | 成熟步道、跨境/渡口 |
| 美国 | Grand Canyon South Kaibab | 峡谷、陡降 |
| 新西兰 | Milford Track | 峡湾、渡船 |
| 城市 | 北京香山、东京市区 | 城市接驳质量、是否应提示“非山野” |

每组记录：是否成功、距离、爬升、吸附距离、路型占比、P50/P95 延迟、错误码。

**Go/No-Go 门槛**：

- 成功率 ≥ 80%（20 组中 ≥ 16 组）；
- 中国样本至少 3/4 成功，且中文字段可读；
- P95 延迟 ≤ 8 s（目标用户网络）；
- 法务确认免费额度可用于商业 App；
- 否则缩小首发区域或改自建方案，不带病上线。

### 10.3 必测边界

- 同一点、10 m、100 m、1 km 的起终点。
- 海上、湖心、无路网荒野、私人领地。
- 起点/终点在路线中点、在道路尽头、在渡口。
- 80 km 上限、0.5 km 下限。
- 生成中取消、重复点击、切后台、杀进程。
- 生成后断网，进入专注、结算、手账。
- 删除有 active trek 的路线、删除有手账的路线。
- 语言切换（zh/en/ja/zh_Hant/zh_XA）后自定义路线名称与模板。
- Web 预览（内存态）不崩溃；刷新丢失属预期。

### 10.4 验收命令

```bash
# 日常
node tool/run_gates.mjs --smoke

# 提交前
node tool/run_gates.mjs --skip-builds

# 发布前
node tool/run_gates.mjs

# 分层
dart run tool/check_layers.dart

# i18n
dart run tool/i18n.dart pseudo
flutter gen-l10n
```

---

## 11. 执行阶段与任务拆解

> 估时为 1 名熟悉本仓库的工程师；不含供应商开通、法务审批、应用商店审核。
> 每个阶段结束必须过对应门禁，不把问题带到下一阶段。

### Phase 0：可行性 spike（3 人日）— **Go/No-Go**

| ID | 任务 | 产出 |
|---|---|---|
| C0-1 | 开通 ORS/HeiGIT 账号，核对免费额度、商业使用、署名条款 | 条款摘要 |
| C0-2 | 写最小代理（Worker/Node），`POST /v1/plan` 转发 ORS | 可调用原型 |
| C0-3 | 20 组样本覆盖脚本，输出 CSV + Markdown 报告 | 覆盖矩阵 |
| C0-4 | 验证海拔、坡度、路型、里程碑可用性 | 质量结论 |
| C0-5 | 从目标网络测 P50/P95；决定部署区域 | 延迟报告 |
| C0-6 | 隐私/法务备忘：坐标出境、OSM/ORS 署名 | 一页备忘 |

**门禁**：满足 §10.2 的 Go 条件；否则暂停开发，先解决数据/合规。

### Phase 1：领域模型与存储（4 人日）

| ID | 任务 | 主要文件 |
|---|---|---|
| C1-1 | `RouteSource` + `Route.source` | `lib/domain/models/route.dart` |
| C1-2 | `TrailCatalog.customRoutes` / `allRoutes` / `routeById` | `lib/domain/models/catalog.dart` |
| C1-3 | `custom_routes` 表 + schema v12 + 迁移 | `lib/data/database/...` |
| C1-4 | `CustomRouteRepository`（IO/Web） | `lib/data/repositories/`、`lib/data/store/` |
| C1-5 | `catalogProvider` 合并自定义路线 | `lib/data/providers_io.dart`、`providers_web.dart` |
| C1-6 | 自定义路线校验器 + 软删除 + active trek 保护 | `lib/domain/services/` |
| C1-7 | `rebuildTrekAggregates` 的总里程表改用 `allRoutes` | `lib/data/store/io_focus_store.dart`、`web_focus_store.dart` |

**门禁**：单测覆盖目录合并、迁移、删除；旧包打开新库不崩。

### Phase 2：选点与规划 UI（5 人日）

| ID | 任务 | 主要文件 |
|---|---|---|
| C2-1 | 探索页入口 FAB + 引导 | `lib/features/explore/ui/` |
| C2-2 | `CustomRoutePlannerController` 状态机 | `lib/features/explore/controller/` |
| C2-3 | 地图选点模式 + 起终点标记 + 虚线预览 | `lib/shared/map/`、`lib/features/explore/ui/` |
| C2-4 | 地名搜索（正向/反向地理编码） | 同上 + 代理 |
| C2-5 | 生成中/取消/错误态 | 同上 |
| C2-6 | 预览页：指标、质量、里程碑、海拔条 | `lib/features/explore/ui/widgets/` |
| C2-7 | 命名、保存、重复检测 | 同上 |

**门禁**：Widget 测试 + golden；无网络/错误态不卡死。

### Phase 3：路线构建与代理客户端（5 人日）

| ID | 任务 | 主要文件 |
|---|---|---|
| C3-1 | `RoutePlanRequest/Result` + `RoutePlanner` 抽象 | `lib/domain/services/` |
| C3-2 | HTTP 客户端（超时/取消/错误映射） | `lib/data/services/` |
| C3-3 | ORS GeoJSON 解析（2D/3D、steps、extras） | `lib/domain/services/` |
| C3-4 | 里程碑生成 + 反向地理编码命名 | 同上 |
| C3-5 | 质量评分、难度、terrain/theme 派生 | 同上 |
| C3-6 | 几何简化 + 上限 + 校验 | 同上 |
| C3-7 | `Route` 工厂 + 占位封面 + 文案模板 | 同上 + assets |
| C3-8 | Fixture 单测（不依赖真实 API） | `test/` |

**门禁**：用固定 fixture 对拍距离、爬升、里程碑、错误映射；不跑真实 API 也能全绿。

### Phase 4：专注闭环（3 人日）

| ID | 任务 | 主要文件 |
|---|---|---|
| C4-1 | 预览 → 出发配置 | `departure_config_sheet.dart` |
| C4-2 | 专注 2D/3D 地图接收自定义几何 | `trail_map.dart`、`focus_terrain_webview_*` |
| C4-3 | 快照恢复 + 路线缺失保护 | `focus_session_controller.dart` |
| C4-4 | 结算/海报显示自定义路线 | `settlement/` |
| C4-5 | 里程碑 toast / 下一站 | `focus_session_view.dart` |

**门禁**：杀进程恢复、断网专注、3D 地图不崩、消息体 < 300 KB。

### Phase 5：全链路（6 人日）

| ID | 任务 | 主要文件 |
|---|---|---|
| C5-1 | 手账：自定义分组、generic 叙事、TripData | `journal/`、`journal_trip_factory.dart` |
| C5-2 | 成就口径：官方/自定义分账 | `journal_achievement_defs.dart`、controller |
| C5-3 | 结伴：创建/等待/结算解析自定义 | `party/`、`shared/party/` |
| C5-4 | 档案：报告、列表、世界足迹 | `archive/` |
| C5-5 | 首页活跃卡 + 推荐排除 | `home/` |
| C5-6 | 商店/探索排除自定义 | `store/`、`explore/` |
| C5-7 | 分享海报/手账导出 | `settlement/`、`journal/export/` |
| C5-8 | 删除 UX + 数据保留说明 | `archive/`、`explore/` |

**门禁**：端到端集成测试；自定义路线完成不增加官方完成路线数；手账可读。

### Phase 6：质量与发布（4 人日）

| ID | 任务 | 产出 |
|---|---|---|
| C6-1 | 四语言 + 伪语言补齐 | ARB + generated |
| C6-2 | Golden：选点、预览、手账、结伴 | Windows 基准 |
| C6-3 | 真机矩阵 + 弱网/断网 | 测试记录 |
| C6-4 | 性能：启动、DB、地图帧率 | 报告 |
| C6-5 | 隐私政策、署名、免责声明 | 文档 |
| C6-6 | 代理监控/配额告警/熔断 | Dashboard |
| C6-7 | Feature flag + 灰度 + 回滚演练 | 发布清单 |
| C6-8 | 更新 `README` / `docs/dev-iteration-speed-plan.md` | 文档 |

**门禁**：`node tool/run_gates.mjs` 全绿；灰度 10% 无 P0/P1；回滚开关可用。

---

## 12. 风险与缓解

| 风险 | 概率 | 影响 | 缓解 |
|---|---|---|---|
| OSM 在中国景区步道缺失 | 高 | 高 | Phase 0 覆盖矩阵；区域灰度；缺路时给出“附近有步道”引导；必要时自建补充轨迹 |
| ORS 免费额度/条款变化 | 中 | 高 | 代理缓存；供应商适配器；Valhalla 后备；预算告警 |
| 中国大陆访问境外服务不稳定 | 中 | 高 | 香港/新加坡代理；本地缓存；失败重试与友好降级 |
| 自动生成路线经过私人领地/封闭路段 | 中 | 高 | 质量提示 + 强免责声明；`roadaccessrestrictions` 警告；不承诺导航安全 |
| 路线质量差（城市道路多） | 高 | 中 | 质量评分 + 标签；`foot-hiking`；避免轮渡；用户可重选 |
| 成就/统计被刷 | 中 | 中 | 官方/自定义分账；最小里程；每设备上限；官方收集不纳入 |
| 路线太长导致永不完成 | 中 | 中 | 80 km 上限；预计专注时长；40 km 以上二次确认 |
| 删除路线导致快照/手账崩溃 | 低 | 高 | 软删除；手账快照；active trek 禁删；缺失保护 |
| Web 预览不持久化被误认为 bug | 中 | 低 | 明确标注“Web 预览不保存”；不作为发布范围 |
| 密钥泄漏/被盗刷 | 低 | 高 | 密钥只在服务端；按设备限流；全局预算；异常告警 |
| 坐标隐私争议 | 低 | 高 | 不申请定位；不落库；隐私披露；必要时自建 |

---

## 13. 待确认决策

这些不影响先写代码，但会影响上线策略，建议在 Phase 0 结束前拍板：

1. **首发区域**：全球开放，还是先开放 OSM 步道覆盖较好的地区（中国部分景区、日本、欧洲、美国、新西兰）？
2. **城市步行是否允许**：允许但标“城市接驳”，还是直接拒绝 `quality < 40` 的路线？
3. **长度上限**：80 km 是否合适？现有最长官方路线 173.5 km，自定义是否要支持超长线？
4. **自定义路线是否计入“完成路线数”**：建议不计；是否接受？
5. **探索地图是否显示自定义路线**：建议独立“我的路线”图层，默认关闭。
6. **代理部署区域**：Cloudflare 全球 vs 香港/新加坡；取决于 Phase 0 延迟测试。
7. **是否提供 GPX 导出**：本轮不做；如果用户强烈需要，可作为 P2。
8. **自定义路线专属成就**：本轮不做新贴纸；是否接受先只统计、不加成就？

---

## 14. 参考与依据

- OpenRouteService 当前 API 入口与账号：<https://api.heigit.org/>
- ORS Directions 返回类型（JSON/GeoJSON/GPX）：<https://giscience.github.io/openrouteservice/api-reference/endpoints/directions/requests-and-return-types>
- ORS `extra_info`（steepness / traildifficulty / waytype / suitability）：<https://giscience.github.io/openrouteservice/v8.2.0/api-reference/endpoints/directions/extra-info/>
- ORS 步行速度与 `foot-*` profile：<https://giscience.github.io/openrouteservice/v8.2.0/technical-details/travel-speeds/>
- ORS `elevation=true` 三维几何示例：<https://rdrr.io/cran/openrouteservice/src/inst/doc/openrouteservice.R>
- GraphHopper 覆盖与 `hike` profile：<https://graphhopper.stoplight.io/docs/graphhopper-directions-api/YXBpOjY4Njcz-graph-hopper-directions-api>
- Valhalla 自建与 pedestrian costing：<https://hivebook.wiki/wiki/valhalla-tiled-dynamically-costed-osm-routing-engine>
- Valhalla Docker `build_elevation=True`：<https://cran.r-project.org/web/packages/valh/vignettes/install-valhalla.html>
- Mapbox Directions 免费额度参考：<https://www.mapbox.com/pricing>
- 仓库内相关文档：`docs/PRD-Flutter.md`、`docs/dev-iteration-speed-plan.md`、`docs/party-trek-focus-design.md`、`docs/travel-journal-design.md`、`docs/explore-map-ia-redesign.md`

> 外部配额、价格、覆盖范围均可能变化；Phase 0 必须以供应商账号面板与合同为准，不把本文数字当作承诺。
