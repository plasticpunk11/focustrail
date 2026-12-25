# 自由起终点路线 · 执行计划评审

> 评审对象：`docs/custom-route-execution-plan.md`（2026-12-20，待评审版）
> 评审日期：2026-12-20
> 评审范围：产品定义、技术方案、成本与合规、可执行性
> 证据基线：当前工作区的 `focustrail_flutter/`（含未提交改动）+ 供应商官方文档
> 结论：**在“A→B + 多次专注 + 全球开放 + 尽量免费”的前提下，架构大方向正确；但技术路径与产品细节仍有 18 项 P0 级问题会在实现或上线时返工。**
>
> **评审前提（2026-12-20 用户确认）**
> - 形态固定为地图任意两点 A→B；一条路线可以分多次专注走完，长度不是产品问题。
> - 全球开放，不做区域封锁。
> - 尽量低成本/免费，付费不是默认选项。
>
> 上一版评审中“应改为时长环线为主”的建议**撤回**；环线/往返只保留为 P2 可选模式，不作为首版关键路径。本文只评技术实现路径与产品设计细节是否最优。

---

## 0. 评审结论

### 0.1 一句话判断

在“A→B + 多次专注 + 全球开放 + 尽量免费”的前提下，这份计划的**架构方向是对的**：Route 作为用户数据、BFF 隔离密钥、官方/自定义分账，都是低成本且可维护的选择。它不是“方向错了”，而是**几个关键成本与覆盖问题没有算清**，以及**多 session 的产品细节没有设计**，所以现在还不是最优解。

### 0.2 做对了什么

先说不该推翻的部分：

1. **把路线从“平台内容”变成“用户数据”**，并复用 `Route` 模型，而不是另起一套模型。这是正确的，避免专注、结伴、手账、地图全部分叉。
2. **客户端不持密钥，走 BFF**。这是唯一正确的做法；客户端直连第三方 API 不可接受。
3. **官方/自定义分账**。原则正确，尤其是“自定义不计入官方完成路线数/收集类成就”。
4. **Phase 0 先做数据可行性，再写 UI**。顺序正确；比“先做漂亮界面再发现没路网”强。
5. **保留 OSM/ORS 署名、强免责声明、软删除、几何简化、每设备 50 条上限**。这些都是有经验的表现。
6. **复用 3D webview 的 `apply({type:'route'})` 通道**，不按 `routeId` 查资源。这个判断是对的，已核实。

### 0.3 三个最重要的结论

1. **A→B 形态成立，但多 session 的 UX 还没设计**：代码已经有继续走的基础——`_findBaseTrek` 会接上同路线未完成的 `active/paused` trek，`settlement_engine` 在未走完时保持 `active`，详情页有 `RouteDetailProgressCard`。缺的是把“总里程、预计总次数、本次目标、剩余里程、已经过的里程碑”讲清楚，并让“继续走”成为主动作。
2. **“免费 + 全球”的成本模型不成立**：ORS 免费额度约 2000 次/天、40 次/分；任意两点请求的缓存命中率天然很低；Cloudflare KV 免费层只有 1000 次写入/天。计划里的“1 万 MAU 在免费额度内”是按“每人每月创建 1 条、且缓存有效”推出来的，实际会被重试、调点、失败请求和 KV 写入打穿。
3. **有 3 个会直接导致数据/功能事故的实现细节被漏掉**：`_currentSchemaVersion` 未同步会让 v12 迁移前的自动备份失效；软删除后 `routeById` 解析不到路线，历史报告会变成“报告不可用”；`catalogProvider` 用 `StreamProvider.future` 合并自定义路线，新建路线后目录不保证刷新。

### 0.4 建议的决策

- **保留 A→B**，不改成时长环线；环线/往返只作为 P2 可选模式。
- **把“多 session 进度”作为 P0 产品细节**：预览页显示总里程/预计总次数；出发页显示“本次目标 X 分钟 / 可前进 X km / 剩余 Y km”；详情页把“继续走”作为主动作；结算页显示“本次 +X km，累计 Y%，还剩 Z 次”。
- **全球开放，但做区域质量分层与兜底**：不封锁区域；OSM 覆盖差的区域给“附近有步道/换近一点/改用官方路线子段”的明确出口，而不是只报错。
- **免费优先的技术栈**：ORS 主 + Cloudflare Cache API/D1/DO + single-flight/负缓存；额度打满时排队/降级，必要时用 Mapbox Directions 免费额度兜底（需确认 `walking` 质量与条款）。
- **Phase 0 扩为 6 人日**：加地理编码选型、50 组分层样本、法务/DPA、网络实测、端到端 tracer bullet。
- **工作量从 30 人日修正为 45–60 人日**（含 30% 缓冲、设计、埋点、法务、运维）。

---

## 1. 评审方法与证据等级

本文把结论分为四类，避免把“推测”写成“事实”：

| 等级 | 含义 | 本文用法 |
|---|---|---|
| A | 当前仓库代码可直接验证 | 标 `file:line`，可复现 |
| B | 供应商/标准组织官方文档 | 标官方 URL；未读到的部分明确写“未核实” |
| C | 第三方资料/社区经验 | 只作为线索，不作为 Go/No-Go 的唯一依据 |
| D | 评审者的推断 | 明确写“推断”，并给出验证方法 |

我没有修改现有代码，也没有执行 `flutter test`/`run_gates`；本文的代码结论来自静态阅读和精确检索。涉及运行时行为的两处（Riverpod `.future` 的流后续发射、drift 降级后再升级）标为“需实测”，并给了测试方法。

---

## 2. 第一性原理：这个需求到底是什么

### 2.1 用户价值公式

把功能拆到不可再分，用户得到的不是“一条路”，而是三件事：

```
价值 = 行进感（地图在动、里程在涨）
     + 故事感（有名字、有里程碑、有手账）
     + 完成感（结算、成就、分享）
```

“真实可步行路网”是**可信度的手段**，不是价值本身。这个区分很重要，因为它决定了你愿意为“真实性”付多少成本。

### 2.2 三个硬约束

1. **里程 = 专注时间 × 100 m/min**（`lib/domain/models/enums.dart:8`，`settlement_engine.dart:66`）。路线长度等于**总**专注承诺，可以分多次 session 兑现；UI 要把总承诺拆成每次可完成的段落。
2. **路线是视觉/叙事容器**。3D 地图只消费 `coords + totalMeters + milestones + landmarks`（`assets/webview/focus_map.html:45`），不消费“这条路是不是最优”。
3. **用户不会为了生成路线而读一份免责声明**。他们会在 3 秒内判断“这条路线看起来靠不靠谱”。

### 2.3 由此推出的三个反直觉结论

**结论一：多 session 是前提，不是补丁。**

既然一条路线可以分多次专注走完，长度就不是产品问题，而是**进度表达问题**。当前代码已经支持：

- `focus_session_controller.dart:211-213`：非结伴模式会把同路线未完成 trek 的 `walkedMeters` 作为 `_baseWalkedMeters`；
- `_findBaseTrek`（`:250-260`）：优先接 `active`，其次 `paused`，跳过 `finished`；
- `settlement_engine.dart:159,176`：未走完时 trek 保持 `active`，走完才 `finished`；
- `route_detail_scroll_content.dart:75-89`：详情页已有 `RouteDetailProgressCard`，显示已走里程/百分比。

所以缺的不是“支持多 session”，而是把多 session 讲清楚：

- 预览页：总里程、预计总次数（按用户常用专注时长，而不是固定 100 m/min 的 246 分钟）；
- 出发页：本次目标、本次可前进里程、剩余里程、是否会命中下一个里程碑；
- 结算页：本次 +X km、累计 Y%、还剩 Z 次、下一次从哪继续；
- 详情页：把“继续走”放在主 CTA，而不是让用户重新配置一遍。

**结论二：A→B 是已定形态，不需要改成环线为主。**

A→B 是“穿越”，需要起点和终点之间的交通安排。这不是要改形态，而是在预览页加一句“终点不在起点，需自行安排返程/接驳”，并在质量提示里区分“单程穿越”和“城市接驳”。环线/往返可以作为 P2 可选模式，不进入首版关键路径。

**结论三：“真实可走”应该降级为“基于开放路网生成、未经人工勘线”。**

自动生成路线无法保证：私人土地、季节性封闭、涉水、陡崖、无信号、许可。计划里已经写了强免责声明，但 §1.1 用户故事、A3/A4、§5.4 仍在用“真实可走/真实可步行路网”。建议统一改成“按开放地图路网生成，未经过人工勘线；不构成导航或安全建议”。这不是文字游戏，而是避免把“自动路由”卖成“安全导航”。

---

## 3. 代码事实核查

### 3.1 文档说对了的部分

| 文档说法 | 代码事实 | 判定 |
|---|---|---|
| 36 条路线，2.2–173.5 km，5–744 个坐标点，2–5 个里程碑 | `assets/data/routes.json` 实测：36 条；距离 2.2–173.5；坐标 5–744；里程碑 2–5 | 正确 |
| 专注里程固定 100 m/min | `enums.dart:8`；`settlement_engine.dart:66` | 正确 |
| `routeById` 是同步查找 | `catalog.dart:136` | 正确 |
| drift schema v11 | `app_database.dart:56` | 正确（但有下文的版本号问题） |
| `TrailMap` 只有 `onMapBackgroundTap`，没有带经纬度的点击回调 | `trail_map.dart:103,135` | 正确 |
| 3D webview 通过 `apply({type:'route', coords, ...})` 下发，不依赖 routeId | `focus_map.html:45,290-292`；`focus_terrain_webview_io.dart:218` | 正确 |
| 结伴创建只传 `routeId` 与总里程，队友是本地机器人 | `party_create_sheet.dart:30-32,63,84`；`party.dart` | 正确 |
| 探索、商店、成就读取 `catalog.routes`（官方） | `explore_view.dart:115`；`store_controller.dart:25`；`journal_achievements_controller.dart:17` | 正确 |
| 手账 `TripData = f(Route, 叙事段, 会话历史)` | `journal_trip_factory.dart:8` | 正确 |

### 3.2 文档数字不精确、需要补审计的部分

**`routeById` 与 `catalog.routes` 的数量。**

文档说“16 处 `catalog.routeById(...)` 与 14 处 `catalog.routes`”。实测：

- `routeById` 在 `lib/` 出现 19 次，其中 1 次定义、2 次内部自调用，约 16 个外部调用点，和文档接近。
- `catalog.routes` 的直接使用不止 14 处；算上 `TrailMap.routes` 参数、成就单位枚举等，`grep` 到 37 行。真正的“目录假设”调用点需要逐个分类，不能用一个数字概括。

**影响**：计划 §6.7 的全链路清单可能漏掉调用点。建议在 Phase 1 加一个**目录使用审计测试**：列出所有 `catalog.routes` / `routeById` 调用，并给每个调用标注“官方 only / 共用 / 自定义 only”。这比人肉数数可靠。

### 3.3 文档判断错误或与代码冲突的部分

#### 3.3.1 软删除与 `routeById` 自相矛盾（P0）

文档 §6.6 说：

> 软删除后从探索/手账选择器隐藏；历史报告仍可解析。

文档 §6.2 的 Provider 方案是：

```dart
final customRoutesProvider = StreamProvider<List<Route>>((ref) {
  return ref.watch(customRouteRepositoryProvider).watchActive();
});
...
return base.withCustomRoutes(custom);
```

`watchActive()` 只返回未删除路线，`withCustomRoutes` 只合并这些路线，所以 `routeById` 解析不到已软删除的自定义路线。而：

- `trek_report_view.dart:74` 用 `routeById(trek.routeId)`；解析不到时直接返回 `_MissingReport`（`:83-85`），不是“可解析”。
- `focus_session_view.dart:78-80` 解析不到时显示 `_missingView`。
- `journal_composer.dart:139,200` 解析不到时返回 `null`，手账文本回退快照（这个还能工作），但依赖 `Route` 的字段（标题、地图、统计）会缺。

**结论**：软删除只解决了“列表隐藏”，没有解决“历史引用解析”。这两个目标需要分开：

- **列表/选择器**：只显示 `active`；
- **按 ID 解析**：必须能解析 `deleted`（墓碑），否则历史报告、快照、分享回放都会断。

**修正**：`TrailCatalog` 增加 `activeCustomRoutes` 与 `allCustomRoutes` 两个视图；`routeById` 查 `allCustomRoutes`；探索/手账选择器用 `activeCustomRoutes`。或者把手账/报告需要的 `Route` 快照冗余进 `trek`，但那是更大的改动。推荐前者。

#### 3.3.2 成就口径只修了 `completedRoutes`，漏了 `maxRouteRepeat` 和 `threePeaks`（P0）

文档 §6.7 写“成就：`completedRoutes` 官方；自定义只计里程/时长，不计完成路线数”。但代码里：

```dart
// journal_stats_aggregator.dart:250
completedRoutesCount: finishedPerRoute.length,

// :212-214
int maxRouteRepeat = 0;
for (final int count in finishedPerRoute.values) {
  maxRouteRepeat = math.max(maxRouteRepeat, count);
}
```

`finishedPerRoute` 来自**全部** `treks`，不区分官方/自定义。并且：

```dart
// journal_achievement_defs.dart:133-136
JournalAchievementMetric.threePeaksProgress => math.max(
  stats.completedRoutesCount,
  ...
)
```

所以只过滤 `completedRoutesCount`，`threePeaksProgress` 仍会被自定义路线抬高；`maxRouteRepeat` 也会被自定义路线重复完成抬高。

另外 `singleRunRouteDone`（`journal_stats_aggregator.dart:195`）用的是 `routesById`，而 controller 传的是 `catalog.routes`（官方），所以它天然只算官方——这反而说明“分账”不能靠一个字段，必须逐指标定义。

**修正**：在 `JournalStatsAggregator` 的输入里增加 `officialRouteIds`，或让 controller 先过滤 `treks`。做一个 **metric ownership 表**：

| 指标 | 官方 | 自定义 | 说明 |
|---|---|---|---|
| 专注时长/连续天数 | 计入 | 计入 | 产品承诺 |
| 总里程 `walkedKm` | 计入 | 计入 | 文档已定 |
| 完成路线数 `completedRoutesCount` | 计入 | 不计 | 收集完整性 |
| 三峰进度 `threePeaksProgress` | 计入 | 不计 | 依赖完成路线数 |
| 重复路线 `maxRouteRepeat` | 计入 | 不计 | 收集完整性 |
| 单次走完 `singleRunRoute` | 计入 | 不计 | 官方路线语义 |
| 手账/结伴/分享 | 计入 | 计入 | 全链路 |

#### 3.3.3 `catalogProvider` 用 `StreamProvider.future` 合并，反应性需要实测（P0）

文档 §6.2 的代码：

```dart
final catalogProvider = FutureProvider<TrailCatalog>((ref) async {
  final base = await ref.watch(catalogRepositoryProvider).load(locale: locale);
  final custom = await ref.watch(customRoutesProvider.future);
  return base.withCustomRoutes(custom);
});
```

`customRoutesProvider` 是 `StreamProvider`。在 Riverpod 2.6.1 中，`StreamProvider.future` 的语义是“等待流产出第一个值”，后续发射不保证让 `FutureProvider` 重新执行；它更像一次性的 `await first`，而不是“每次流变化都重建”。官方 API 页只说明了它是 `AlwaysAliveRefreshable<Future<T>>`，没有承诺后续发射会刷新依赖。

**影响**：用户新建一条自定义路线后，如果 `catalogProvider` 已经完成过首次加载，目录可能不会包含新路线；删除后也可能不消失。文档 §6.2 的“新建/删除后无需手动刷新”不能直接成立。

**修正**：不要在 `FutureProvider` 里 `await` 流的 `.future`。改成显式组合：

```dart
final catalogProvider = FutureProvider<TrailCatalog>((ref) async {
  final base = await ref.watch(catalogRepositoryProvider).load(locale: locale);
  final customAsync = ref.watch(customRoutesProvider); // 监听 AsyncValue
  final custom = customAsync.valueOrNull ?? const <Route>[];
  return base.withCustomRoutes(custom);
});
```

并加一个 provider 测试：创建 → 目录包含；删除 → 目录移除；语言切换 → 自定义路线的模板文案更新。不要靠“应该会自动重建”这种假设。

#### 3.3.4 v12 迁移的自动备份会失效（P0）

`app_database.dart:298`：

```dart
static const int _currentSchemaVersion = 11;
```

`_backupBeforeUpgrade` 用这个常量写 marker：

```dart
// :315-318
const String current = '$_currentSchemaVersion';
if (previous == current) return;
```

如果只把 `schemaVersion` 改成 12，而忘了改 `_currentSchemaVersion`，那么升级前 marker 仍是 `11`、current 也是 `11`，函数直接 return，**不会创建 `focustrail.v11.bak`**。这正好让 v12 这个“新增表”的迁移失去唯一的回滚备份。

**修正**：两处一起改成 12；在 `test/data/database_test.dart` 的 v11→v12 测试里断言备份文件存在；把“新增 schema 版本必须同步 `_currentSchemaVersion`”写进 `docs/dev-iteration-speed-plan.md` 或迁移注释。

#### 3.3.5 降级后再升级可能撞表（P0）

文档 §7.2 说：

> 若用户从新版本降级到旧版本，旧版本不认识 `custom_routes` 表但 drift 允许存在额外表；需在 Phase 1 用旧包做一次打开测试。

前半句基本正确：drift 2.6.0 的 changelog 明确写了“打开比代码 schema 版本更高的数据库时，会把数据库里的版本降下来”。所以旧包能打开 v12 库，额外表不影响。

但“打开测试”不够。实际序列是：

1. v12 创建了 `custom_routes`，`user_version=12`；
2. 用户降级到 v11，drift 把 `user_version` 改回 11，表还在；
3. 用户再升级到 v12，`onUpgrade(from=11, to=12)` 执行 `createTable(customRoutes)`；
4. 若 `createTable` 不是幂等的，表已存在 → `table custom_routes already exists` → 启动失败（需实测；drift 的 `Migrator.createTable` 是否带 `IF NOT EXISTS` 不能靠猜，必须用测试确认）。

**修正**：迁移必须幂等。用 `_tableExists('custom_routes')` 判断后再建，或使用 `CREATE TABLE IF NOT EXISTS` 的自定义语句。测试要覆盖 **v11 → v12 → 降级打开 → 再升级 v12** 的完整序列，而不只是“旧包打开新库”。

#### 3.3.6 吸附阈值前后矛盾（P0）

- §5.5 失败文案：“起点离步道约 180 m，可能不是登山口” → 动作是“允许继续或重选”。
- §6.4.3 硬性拒绝：“起点或终点吸附 > 150 m”。

180 m 的例子会被 150 m 的硬规则直接拒绝，UI 文案和领域规则冲突。对一个真实登山口，150 m 也可能太严：停车场到步道入口 200–300 m 很常见。

**修正**：统一为分级策略，例如：

| 吸附距离 | 行为 |
|---|---|
| ≤ 150 m | 正常 |
| 150–500 m | 黄色警告，允许继续，提示“可能不是登山口” |
| > 500 m | 拒绝，建议换点或搜索附近地名 |

阈值放 domain 常量，UI 文案引用同一个常量，避免两处漂移。

#### 3.3.7 `Route` 工厂缺字段，`englishName` 无处来（P1）

`Route` 的必填字段（`route.dart:52-...`）包括 `englishName`、`country`、`mountainRange`、`themes`、`regionParts`、`terrain`、`difficulty`、`daysSuggested`、`coverImage`、`priceType`、`intro`、`bestSeason`、`disclaimer`、`coordinates`、`milestones`。而 `custom_routes` 表（§6.1.3）只有：

`name / startLabel / endLabel / region / countryCode / distance / ascent / descent / bbox / geometry / milestones / warnings / qualityScore / source / providerHash / coverAsset / createdAt / updatedAt / deletedAt`。

缺 `englishName`、`country`、`regionParts`、`themes`、`themeCodes`、`terrain`、`intro`、`bestSeason`、`disclaimer`、`priceType`、`priceYuan`、`daysSuggested`、`difficulty`。

其中 `englishName` 不是装饰字段：它在路线详情副标题（`route_detail_title.dart:62`）、分享海报（`share_poster_painter.dart:89`）、手账印章（`journal_trip_factory.dart:107`）出现。自定义路线如果只存中文名，英文界面/海报会出现中文或空白。

**修正**：写一个 `CustomRouteRow.toRoute({required AppLocalizations l10n, required Locale locale})` 工厂，显式定义每个字段的来源和默认值；`englishName` 至少回退到 `startLabel → endLabel`，并在英文界面隐藏重复的中文副标题；`themes/themeCodes` 要么映射到现有合法 code，要么留空并在 UI 隐藏。用 `TrailCatalog.validate()` 对工厂输出做契约测试。

#### 3.3.8 i18n：生成的文本被持久化，切语言不会变（P1）

`Milestone.note` 是展示字符串（`milestone.dart:11,19,28`），例如“海拔 1,234 m · 累计 6.2 km”。`Route.intro`、`disclaimer`、`bestSeason`、`mountainRange` 也是展示字符串。计划把它们在生成时写进 `custom_routes`/`Route`，但 `customRoutesProvider` 不依赖 `catalogLocaleProvider`，所以切到英文/日文后：

- `mountainRange` 仍是中文“自定义路线”；
- 里程碑 note 仍是中文；
- intro/disclaimer 仍是生成时的语言；
- 只有 ARB 的 UI 文案会变。

文档 §10.3 还写了“语言切换后自定义路线名称与模板”，这需要实现层支持，而不是测试层许愿。

**修正**：不要把本地化文本当数据存。存**参数**（start/end label、distance、ascent、quality tag、milestone 类型/位置），在读取时用当前 locale 渲染；或者 `customRoutesProvider` 显式依赖 locale，并在 locale 变化时重建 `Route`。前者更干净，也避免 DB 里出现四种语言的重复文本。

#### 3.3.9 首页“已完成旅程”会包含自定义，需明确是否预期（P2）

`home_view.dart:253-256`：

```dart
finishedCount: treks.where((Trek t) => t.status == TrekStatus.finished).length,
routeCount: catalog?.routes.length ?? 0,
```

标签是“已完成旅程 / 可探索路线”（`home_achievements_row.dart:33-39`），不是“完成路线数”。自定义旅程计入“已完成旅程”是合理的；但计划 §3.1 说“官方路线独占完成路线数”，需要明确首页这个数字属于“旅程”还是“路线”。如果是“旅程”，保持现状；如果产品想让它等于“官方完成路线数”，则要过滤。

**修正**：在 metric ownership 表里加一行“首页已完成旅程”，明确口径；不要让它和成就的 `completedRoutesCount` 混用同一个词。

---

## 4. 外部事实核查

> 说明：供应商配额、价格、条款会变。以下只用于判断“计划里的数字是否足以支撑决策”，不替代 Phase 0 的账号面板核对。

| 文档说法 | 核查结果 | 证据等级 | 判定 |
|---|---|---|---|
| ORS 当前入口是 `api.heigit.org` | 官方首页确认；HeiGIT 公共 API | B | 正确 |
| 旧 `api.openrouteservice.org` 计划 2026-11 关停 | 第三方指南一致；官方公告未直接读到 | C | 方向可信，Phase 0 核对 |
| ORS 免费约 2000 次/天、40 次/分 | 多个第三方来源一致；官方 plan 页未能机器读取 | C | 暂按“约”处理，必须账号面板确认 |
| `foot-hiking` 支持 steepness/traildifficulty/suitability/waytype/surface | 官方 extra-info 文档确认 foot-hiking 支持这些项 | B | 正确；注意响应 key 是 `waytypes` 不是 `waytype` |
| ORS 步行速度 | 官方：foot-* 5 km/h；SAC 高于 hiking 降到 2 km/h | B | 与 App 的 6 km/h 不同，必须分开显示 |
| ORS 支持 round trip | 官方 directions 支持 round trip 参数（长度/点数/seed） | B | 可作为“按时长环线”的实现基础 |
| GraphHopper 官方覆盖未列中国、日本 | 官方文档同一页先写“OSM 覆盖全球”，我未能读到明确排除中国/日本的表 | B（未核实） | **不能作为排除 GraphHopper 的决定性理由** |
| Mapbox Directions 约 10 万次/月免费 | 官方 pricing 确认 Directions API 100,000 requests/month 免费 | B | 正确 |
| Cloudflare Worker 免费层 + KV 1GB 足够 | KV 免费层：100,000 reads/day、**1,000 writes/day**、1GB | B | 在 2000 请求/天下，写入会先打穿；限流也不能用 KV 做原子计数 |
| OSM 生成路线按 Produced Work 使用，署名即可 | OSMF 指南：若结果意图用于提取原始数据，则是数据库；路线几何可能构成 Derivative Database | B | 结论过于简化，需法务 memo |
| ORS 结果可自由使用，只需署名 | 第三方指南称结果带 CC BY-SA 4.0 与署名条件；官方条款未直接读到 | C | 必须核对；ShareAlike 可能影响路线数据分发 |
| drift 允许旧版本打开新库 | drift 2.6.0+ 会把更高版本降级；但**再升级**可能撞表 | B | 文档只说“打开测试”，不够 |

### 4.1 需要特别澄清的两个数字

**（1）ORS 免费额度不是“生产额度”。**

2000 次/天、40 次/分是“试用/小规模”的量级。一个消费级 App 的规划请求不是“每人每月 1 次”：

- 用户会调点、重试、比较不同终点；
- 失败请求也计数；
- 任意两点组合几乎不重复，缓存命中率天然低；
- 40 次/分是全局并发上限，晚高峰会排队。

计划 §9 的“1 万 MAU ≈ 333 次/天”只计算了“成功保存的路线”，没有计算“尝试次数”。如果每个保存路线平均 3 次尝试，1 万 MAU 就是约 1000 次/天；加上失败/调点，接近甚至超过 2000。**5 万 MAU 不是“接近上限”，而是早就超了。**

**（2）Cloudflare KV 免费层不适合做这个缓存。**

官方限制：100,000 reads/day、1,000 writes/day、1GB；写入不同 key 每天 1000 次。如果每个规划请求都写一个缓存条目，2000 请求/天就超了 2 倍；如果只写 cache miss，命中率低时也接近请求数。并且 KV 是最终一致，不能做原子限流计数。

**修正**：

- 响应缓存用 Cloudflare **Cache API**（不占 KV 写入配额，按 URL 缓存），或 R2/D1；
- 限流/配额用 **Durable Objects** 或外部 Redis（Upstash）；
- 如果坚持全免费，必须把请求量控制在 <1000 写/天，并接受“缓存命中率低、超额即失败”；
- 成本表把“免费”改成“$0–5/月（Workers Paid + KV/DO）”，不要写“免费层足够”。

### 4.2 ORS 时长与 App 专注时长的语义冲突

ORS 官方：foot-* 5 km/h，SAC 高于 hiking 降到 2 km/h。App 固定 6 km/h（100 m/min）。计划响应示例里 24.6 km / 28800 s ≈ 3.07 km/h，又是第三个值。

这意味着同一路线可能有三个“时长”：

| 时长 | 来源 | 用途 |
|---|---|---|
| 专注时长 | `distance / 100 m/min` | App 的结算/进度 |
| ORS 行走时长 | ORS `durationSeconds` | 参考徒步时间 |
| 用户实际 | 现场 | 不可知 |

计划只展示了“预计专注时长 = 里程 ÷ 100”，但响应里又返回 `durationSeconds`，没有说明两者关系。用户看到 24.6 km 的路线，可能以为是 4 小时徒步，实际是 8 小时山路；反过来，App 的 246 分钟专注也不是徒步时间。

**修正**：预览页明确区分：

- **专注时长**（App 结算口径，6 km/h）：246 分钟；
- **参考行走时间**（ORS，含爬升/SAC）：约 8 小时；
- 文案写“专注时长不是徒步时间，真实出行请按 ORS/当地路况预估”。

如果不想让用户困惑，首版可以只显示专注时长，但在“质量/风险”区注明“未按爬升修正”。

---

## 5. 漏判与误判清单

> 级别定义：
> **P0** = 不修会在实现/上线时返工，或造成数据/合规事故；
> **P1** = beta 前应修，影响质量/口碑；
> **P2** = 可排期，影响体验/成本优化。

### 5.1 P0（18 项）

| ID | 问题 | 证据 | 修正 |
|---|---|---|---|
| P0-1 | v12 迁移前自动备份失效 | `app_database.dart:56,298,315-318` | 同步 `schemaVersion` 与 `_currentSchemaVersion`；测试断言 `.bak` 存在 |
| P0-2 | 软删除后历史报告/快照解析不到路线 | `trek_report_view.dart:74,83-85`；`focus_session_view.dart:78-80`；§6.2 `watchActive()` | `routeById` 查含墓碑的全集；列表用 active 视图 |
| P0-3 | `catalogProvider` 依赖 `StreamProvider.future`，新建路线不保证刷新 | `providers_io.dart:76-81`；Riverpod 2.6.1 | 改为监听 `AsyncValue`；加 provider 测试 |
| P0-4 | 地理编码器未选型，A2“搜索地名”无实现基础 | §5.2 只说“正向/反向地理编码” | 选 Pelias/Nominatim/自建；定义配额、缓存、语言、中国覆盖、署名 |
| P0-5 | 免费额度/缓存/KV 写入的成本模型不成立 | ORS 约 2000/day；KV 1000 writes/day | 重算尝试次数；Cache API/DO；成本表改为 $0–5/月 |
| P0-6 | 超时预算与 P95 目标矛盾 | §1.4 P95≤8s；§6.3.2 超时 12s + 重试 1 次 | 上游 6–7s；只对连接/5xx 重试；总预算 10s |
| P0-7 | 吸附阈值 150m 与 180m 文案冲突 | §5.5 vs §6.4.3 | 分级：≤150 正常，150–500 警告，>500 拒绝 |
| P0-8 | 法务/隐私只有“披露”，没有 DPIA/同意/DPA/审图 | §8 | PIPL 跨境/敏感信息评估；首次规划前单独同意；与 HeiGIT 签 DPA；中国地图合规确认 |
| P0-9 | 成就只修 `completedRoutes`，漏 `maxRouteRepeat`/`threePeaks` | `journal_stats_aggregator.dart:212-214,250`；`journal_achievement_defs.dart:133-136` | 加 `officialRouteIds` 过滤；metric ownership 表 + 测试 |
| P0-10 | 质量评分/难度公式不可用 | §6.4.3：`ascentScore = ascentPerKm/30`；`difficulty` 线性相加 | 质量与难度分离；SAC 缺失兜底；用标注样本校准 |
| P0-11 | 累计爬升直接用 DEM 原始差值，噪声会高估 | §6.4.1 只做 haversine/简化 | 3–5m 迟滞/平滑；标注“估算”；与官方路线爬升分布对拍 |
| P0-12 | 30 人日低估且缺 tracer bullet | §11：3+4+5+5+3+6+4=30 | 加 30% 缓冲、设计/埋点/法务/运维；Phase 0 做端到端薄切片；重估 45–60 |
| P0-13 | §1.4 指标没有埋点方案 | §1.4 只有目标值 | 定义事件表（打开/选点/请求/成功/失败码/预览/保存/开始/完成/删除） |
| P0-14 | 没有 kill switch / SLO / 告警细节 | §11 C6-7 只说 feature flag | 服务端开关默认关；503 + code；按区域灰度；SLI/SLO/燃烧率告警 |
| P0-15 | 降级后再升级可能撞表 | drift 2.6+ 降级；`createTable` 幂等性待实测 | `_tableExists` 守卫；测试 v11→v12→降级→再升级 |
| P0-16 | 多 session 的“总次数/本次目标/剩余”未定义 | `focus_session_controller.dart:211-213,250-260`；`route_detail_scroll_content.dart:75-89` | 预览/出发/结算三处补齐进度表达；详情页“继续走”主 CTA |
| P0-17 | 全球开放没有区域质量分层与兜底 | §10.2 仅 20 组样本；§5.5 只有失败文案 | 不封锁区域；按 OSM 质量分层，提供官方子段/最近登山口/换点出口 |
| P0-18 | 免费额度没有 single-flight/负缓存/供应商兜底 | §6.3.2 只有 24h 缓存；ORS 约 2000/day | 同 A/B 合并请求；负缓存 1h；429/403 时排队或 Mapbox fallback |

### 5.2 P1（15 项）

| ID | 问题 | 证据 | 修正 |
|---|---|---|---|
| P1-1 | 生成的 intro/disclaimer/milestone note 被持久化，切语言不更新 | `milestone.dart:11,19,28`；§6.1.3 | 存参数，读取时按 locale 渲染；或 provider 依赖 locale |
| P1-2 | `Route` 工厂缺字段，`englishName` 无来源 | `route.dart:52,135`；§6.1.3 | `CustomRouteRow.toRoute(l10n)`；显式默认值；契约测试 |
| P1-3 | 自定义路线 ID/名称规则未定义 | `id` 是主键，treks/snapshot 引用 | `custom_<uuid>`；长度 1–40；trim；冲突检查；不用 providerHash 当 ID |
| P1-4 | 缓存 key 缺 locale/provider/options 规范化 | §6.3.2 `HMAC(profile + coords + options)` | 加 locale、provider 版本、profile、options 排序；几何与标签分开缓存 |
| P1-5 | 没有 detour/repeat 检查 | §6.4.3 只查距离/轮渡 | 加 `detourRatio`、`repeatedShare`、`maxSingleClimb`；异常拒绝 |
| P1-6 | 里程碑只靠 ORS step 名，山地地名稀疏 | §6.4.2 | 用 OSM POI（peak/saddle/spring/hut）做地标 enrichment；缓存 |
| P1-7 | 无无障碍方案 | 地图点选是唯一路径 | 搜索优先路径；语义标签；48dp；TalkBack/VoiceOver 测试 |
| P1-8 | 路线名无长度/内容限制，海报会外显 | 用户输入 | 1–40 字；trim；禁 URL/换行；简单敏感词过滤；兜底名 |
| P1-9 | `daysSuggested`/`difficulty` 语义与专注会话冲突 | §6.4.4；`route.dart` 字段 | 自定义路线隐藏“建议天数”，或改叫“参考徒步天数” |
| P1-10 | Phase 0 20 组样本统计功效不足 | §10.2：16/20、3/4 | 50–100 组分层；报告 Wilson CI；按区域设门槛 |
| P1-11 | GraphHopper 排除依据不硬 | 官方文档称 OSM 全球覆盖 | 补一手覆盖页，或改为按价格/条款比较 |
| P1-12 | 3D DEM 与 ORS `ele` 可能大幅不一致 | `focus_map.html` 用自身 DEM；§6.5 说“小幅差异” | 校验 `ele` 有效率；缺失/异常时回退；不要假设小幅 |
| P1-13 | 结伴模式从 0 开始，长路线多 session 进度不适用 | `focus_session_controller.dart:211-212` | 文案说明；或结伴也支持 base progress |
| P1-14 | 50 条 × 1500 点启动解析 50–80ms 偏乐观 | §7.3 | 在低端 Android 基准测试；必要时懒加载几何 |
| P1-15 | “真实可走”措辞超出能力 | §1.1/A3/A4/§5.4 | 改为“按开放路网生成，未经人工勘线；不构成导航/安全建议” |

### 5.3 P2（可排期）

| ID | 问题 | 建议 |
|---|---|---|
| P2-1 | 没有 GPX 导出 | 徒步用户强需求；可作为 P2，但要在“关于”里说明 |
| P2-2 | 没有路线刷新/OSM 数据更新 | 保存的路线是快照；可加“重新生成”但非首版 |
| P2-3 | 没有用户反馈“此路不通” | 可加 OSM Note 链接/反馈事件；不阻塞 |
| P2-4 | 没有自定义路线专属成就 | 文档已决定先只统计；可接受 |
| P2-5 | 没有路线社区/UGC | 文档已排除；正确，首版不要做 |

---

## 6. 各领域专家会怎么做

这一节回答“都涉及什么领域，这些领域的专家会怎么做”。重点不是列头衔，而是指出**文档 §3 的专家表里，哪些建议没有落到 §5/§6 的验收项**。

### 6.1 产品策略专家

**会挑战**：在“A→B + 多 session + 全球 + 免费”的前提下，产品的核心风险不是“用户选了两个点”，而是**用户不知道一条 24.6 km 的路线要分几次走、每次走到哪、值不值得开始**。

**会做**：

- 把“多 session”作为首屏承诺的一部分：预览页直接写“约 5 次 45 分钟”而不是“246 分钟”；
- 出发页给“本次目标”：默认上次的专注时长，显示“本次预计前进 4.5 km，累计到 37%”；
- 详情页把“继续走”作为主 CTA，显示“已走 12.3/24.6 km，还剩 2 次”；
- 用 cohort 看完成率（按路线长度 × 用户常用时长），而不是一个总完成率；
- 全球开放但按区域质量分层：覆盖差的区域不藏入口，而是给“换近一点/官方子段”的出口。

**文档缺口**：§1.4 有指标，但没有 cohort 定义、没有埋点、没有“多 session 完成率”的口径；§5 的预览/出发/结算都没有“第几次/还剩多少”的位置。

### 6.2 户外/徒步专家

**会挑战**：

- A→B 是“穿越”，不是环线；用户需要知道“终点不在起点，返程怎么安排”。这不是要改形态，而是必须在预览页说清楚。
- “预计专注时长”不是徒步时间；24.6 km / 1500 m 爬升不是 4 小时。多 session 是 App 的专注口径，不是一次走完的徒步口径。
- 自动路线可能经过私人土地、季节性封闭、涉水、陡崖；免责声明不能替代风险提示。
- 没有下撤点、补给点、水源、暴露感；§3 的表里写了，但 §5/§6 没有落点。

**会做**：

- 单程明确提示“需要接驳/返程”，但不强推环线；
- 显示“参考行走时间”（ORS）与“专注时长”（App）两个值，并注明多 session；
- 用 SAC/T1–T6、爬升/公里、最高点、暴露路段做难度标签；
- 在预览页给“最近下撤点/补给点”（OSM POI），没有数据就写“未评估”；
- 把免责声明放在“开始专注”按钮上方，而不是埋在关于页。

**文档缺口**：§3 写了户外专家会关注“登山口接驳、补给/下撤点、暴露感、季节/许可”，但 §5.3 预览页只做了“质量标签 + 一句风险提示”，没有落地下撤/补给/暴露，也没有区分“一次徒步”和“多次专注”。

### 6.3 GIS/路径规划专家

**会挑战**：

- 任意两点不一定有路；吸附 150 m 就可能已经不是登山口。
- ORS 的 `extra_info` 是“路段属性”，不是“路线质量”；`waytype` 的 `footway` 可能是水泥人行道，`track` 可能是机耕道，不能都算“山野”。
- DEM 爬升是噪声放大器；不平滑会高估 20–40%。
- 没有 detour ratio，ORS 可能给出一条绕 3 倍的“合法”路线。
- 坐标系：ORS 是 `[lng,lat]`，客户端是 `[lat,lng,ele]`，webview 又是 `[lng,lat]`；三处转换必须只有一个入口。

**会做**：

- 用 `waytype + surface + traildifficulty + steepness` 组合，而不是单一 `trailShare`；
- 爬升做 3–5 m 迟滞，报告“估算爬升”；
- 加 `detourRatio = routeDistance / straightLine`，超过阈值拒绝/警告；
- 加 `repeatedShare`，防止一条路走两遍；
- 对长距离路线做“分段可达性”检查，而不是只看总距离；
- 用 `roadaccessrestrictions` 标注私人/限制路段，而不是只做质量分。

**文档缺口**：§6.4.3 的公式把“爬升”当“质量”（越陡分越高），这是方向性错误；`snapScore` 在 150 m 硬拒绝下实际范围只有 25–100，区分度很低；`sacScore` 在 OSM 里覆盖稀疏，缺失时会系统性扣 20 分。

### 6.4 后端平台/SRE 专家

**会挑战**：

- 2000 次/天不是生产配额；40 次/分是全局，不是每用户。
- 缓存 key 不含 locale，英文用户会拿到中文 step 名。
- KV 不能做原子限流；免费层 1000 写/天。
- 公开 BFF 会被当成免费路由 API，配额耗尽就是拒绝服务。
- 12s 超时 + 重试会直接打穿 8s P95。

**会做**：

- 超时预算：客户端 10s，上游 6–7s，只对连接错误/5xx 重试一次；429 不重试。
- 限流三层：IP、安装 ID、全局预算；安装 ID 用签名/Attestation，不能只信客户端。
- 缓存：Cache API + 规范化 key（provider/profile/coords/options/locale）；几何与标签分开。
- 可观测：成功率、P50/P95/P99、错误码分布、缓存命中、配额燃烧率、按区域。
-  kill switch：服务端 flag 默认关；关闭时返回 `feature_disabled`，App 隐藏入口。
- 法务：与 HeiGIT 的 DPA、数据保留、跨境传输。

**文档缺口**：§6.3.2 有职责清单，但没有超时预算、没有原子限流、没有 per-IP、没有 SLO、没有公开 BFF 的滥用模型。

### 6.5 Flutter 客户端专家

**会挑战**：

- `Route` 是不可变目录模型，`routeById` 同步；合并自定义路线后，任何“目录已加载”的假设都可能变。
- `catalogProvider` 是 `FutureProvider`，用流合并要小心反应性。
- 软删除必须区分“列表隐藏”和“按 ID 解析”。
- schema v12 的备份/降级/再升级是数据安全问题，不是“打开测试”一下就够。
- 3D webview 的 `coords` 是 `[lng,lat]`，且不带 `ele`；不要按 `[lat,lng]` 发。
- `Route` 必填字段很多，工厂不完整会在运行时 assert/空白。

**会做**：

- 先写 `CustomRouteRow.toRoute()` 契约测试，跑 `TrailCatalog.validate()`；
- 用 `Provider` 测试覆盖“新增/删除/切换语言”三条路径；
- 迁移测试覆盖 v11→v12、v12→v11 打开、再 v12；
- 把“目录使用审计”做成测试/脚本；
- 选点地图单独 `RoutePickMap`，不要污染 `TrailMapMode` 的现有语义；
- 3D 消息体加断言（点数、字节数、首尾坐标）。

**文档缺口**：§6.1-§6.2 给了模型和 Provider 草图，但没有契约测试、没有迁移回滚测试、没有目录审计。

### 6.6 数据/i18n 专家

**会挑战**：

- 用户输入的路线名不能翻译，但自动生成的 intro/note/disclaimer 必须能翻译。
- 把本地化字符串存进 DB，是最常见的 i18n 债。
- `mountainRange` 是数据字段，不是 UI 文案；存“自定义路线”这种本地化值会污染数据。
- 四语言 + 伪语言下，模板参数（数字、单位、分隔符）要能被伪语言拉长，布局不能崩。

**会做**：

- 存 stable token + 参数，读取时渲染；
- `Route.englishName` 对自定义路线用“起点 → 终点”的英文/拼音，或在英文 UI 隐藏；
- 所有模板走 ARB，数字用 `NumberFormat`；
- 伪语言 golden 覆盖选点、预览、手账、海报。

**文档缺口**：§6.8 说“文案走模板 + 参数”，但 §6.1.3 的表没有区分“参数”和“本地化文本”；`Milestone.note` 直接存字符串。

### 6.7 法务/隐私专家

**会挑战**：

- 用户选的点是位置数据；在中国《个人信息保护法》下，行踪轨迹属于敏感个人信息，跨境传输需要单独同意、告知境外接收方、做保护影响评估；达到阈值还可能要做标准合同/安全评估。
- “不落库原始坐标”不等于合规；ORS/HeiGIT 的日志、CDN、WAF 也可能记录。
- OSM ODbL 的 Produced Work 不是“署名就自由”；如果路线几何包含 OSM way 信息，可能是 Derivative Database，ShareAlike 可能适用。
- ORS 结果的 CC BY-SA 4.0（若属实）会带来额外的 ShareAlike 义务。
- 中国地图展示涉及审图号/边界合规；OSM 底图本身就有这个风险，自定义路线把范围扩大到任意点。
- 用户海报/手账导出是公开传播，路线名是 UGC，需要最基本的内容约束。

**会做**：

- 做 DPIA/PIA，明确数据流：App → BFF → ORS → 返回 → 本地；
- 首次规划前单独弹窗同意（不是只更新隐私政策）；
- 与 HeiGIT 签 DPA，确认日志保留、跨境路径；
- 首选香港/新加坡自建或区域化部署，减少跨境；
- 法务 memo 明确 ODbL/CC BY-SA 的结论；
- 中国区首发前确认地图合规，或先不开放中国区。

**文档缺口**：§8 有意识，但只有“披露”和“Phase 0 法务确认”，没有同意流程、DPA、DPIA、审图。

### 6.8 QA/SRE 专家

**会挑战**：

- 20 组样本、16/20 门槛，统计上无法区分 70% 和 90%。16/20 的 95% Wilson CI 约 58%–92%；3/4 约 30%–95%。
- 没有错误注入（超时、429、5xx、malformed JSON、空 geometry）。
- 没有降级后再升级测试。
- 没有低端机/弱网/断网矩阵。
- 没有“同一 A/B 在四种语言下”的 golden。

**会做**：

- 50–100 组分层样本，按区域/地形/距离分层，报告 CI；
- 契约测试用固定 fixture，不依赖真实 API；
- 代理错误注入：超时、429、403、5xx、HTML 错误页、空 geometry、2D/3D 混合；
- 迁移测试：v11→v12、v12→v11、再 v12；
- 设备矩阵：低端 Android、iPhone SE、Flutter Web；
- 弱网：3G/高延迟/丢包；断网后专注/结算/手账。

**文档缺口**：§10 有分层，但样本量和错误注入不足；没有迁移回滚测试。

### 6.9 增长/商业化专家

**会挑战**：

- 自定义路线免费且全链路可用，官方路线的“内容+收藏”价值会被稀释吗？
- 如果自定义不计完成路线数，用户会不会觉得“我走了却不被承认”？
- 自定义路线能不能成为留存钩子，而不是付费替代品？

**会做**：

- 分账，但给自定义路线独立的“自定义里程/自定义路线数”统计，让用户有获得感；
- 官方路线继续卖“编辑过的内容、叙事、收藏、成就”；
- 用自定义路线做“每日一条附近路线”的留存钩子；
- 观察“用过自定义的用户”次周留存是否高于整体。

**文档缺口**：§3.1 的分账原则正确，但没有“自定义侧的正向激励”；只说了“不计入”，没说“计什么”。

---

## 7. 是否最优解：在 A→B + 全球 + 免费约束下比较

### 7.1 方案矩阵

| 方案 | 用户价值 | 实现成本 | 风险 | 免费可行性 | 适用场景 |
|---|---|---|---|---|---|
| A. A→B + ORS + Cloudflare BFF（当前） | 高 | 45–60 人日 | 中高（配额/覆盖/合规） | 低量可行，量大会打穿 | 全球首发 |
| A+. A + single-flight/负缓存/Mapbox 兜底 | 高 | +3–5 人日 | 中 | 明显更高 | 全球首发，推荐 |
| B. 官方路线子段/拼接 | 中高 | 5–8 人日 | 低 | 完全免费 | 覆盖差/配额打满时兜底 |
| C. 单点 + 时长环线（P2） | 高 | 15–25 人日 | 中 | 与 A 相同 | 后续可选模式 |
| D. 预计算走廊/离线包 | 中 | 10–15 人日 + 数据 | 低 | 免费但数据维护贵 | 热门区域/弱网 |
| E. 自建 Valhalla | 高 | 25–40 人日 + 服务器 | 中高 | 全球 planet 不便宜；区域 extract 可控 | 量上来后 |

### 7.2 推荐组合

**A+ 为主，B 兜底，E 在阈值后切换；C 只作为 P2。**

- **A+（A→B + ORS + Cloudflare BFF）**：符合“全球 + 免费”的最低成本起点。关键是加 single-flight（同一 A/B 并发只打一次上游）、负缓存（no route 缓存 1h）、以及 Mapbox Directions 免费额度兜底，避免 2000/day 被打穿。
- **B（官方路线子段）**：在 OSM 覆盖差或 ORS 额度打满时，让用户从 36 条官方路线里选一段；零 API、零隐私、质量可控，是“全球开放但不保证处处有路”的兜底。
- **E（自建 Valhalla）**：不要首版做全球 planet；等 ORS/Mapbox 额度或条款成为瓶颈，再按区域 extract 自建。全球 planet 的内存/磁盘不适合“免费”约束。
- **C（时长环线）**：产品上是好补充，但不是你当前的前提；放 P2，不占首版关键路径。

### 7.3 为什么当前方案不是最优（在既定前提下）

1. **免费额度算错了**：只算“保存路线数”，没算调点/重试/失败；没有 single-flight 和负缓存，2000/day 会被重复请求吃掉。Cloudflare KV 免费层 1000 写/天，也不适合做响应缓存。
2. **全球开放没有区域质量分层**：同一套阈值套全球，会在 OSM 覆盖差的区域产生大量失败；用户看到的是“生成失败”，而不是“这里没有可用步道，换近一点/用官方子段”。
3. **多 session 只做了“能继续”，没做“怎么讲”**：代码支持继续走，但预览/出发/结算没有“总次数/本次目标/剩余”的表达，用户看到 246 分钟可能直接放弃。
4. **质量/爬升/难度公式不可用**：会给出“越陡越好”的质量分、被 DEM 噪声抬高的爬升、以及大部分山路线都夹到 5 的难度。
5. **数据库/Provider 的三个实现细节会返工**：备份版本号、软删除解析、Provider 反应性。

不是“架构方向错”，而是**在免费/全球/多 session 三个约束下，成本、覆盖、进度表达这三件事没有做到最优**。

### 7.4 技术实现路径逐项判断

| 决策 | 文档现状 | 是否最优 | 更优做法 |
|---|---|---|---|
| 客户端直连 ORS | 明确不走 | 是 | 保持 BFF；密钥不进包体 |
| BFF 放 Cloudflare Worker | 主选 | 是（低量最省） | 响应缓存用 Cache API，限流/计数用 D1 或 DO；不要用 KV 做缓存和原子计数 |
| ORS 作为主供应商 | 主选 | 是（徒步质量最好） | 保留；加 Mapbox Directions 免费额度兜底，量上来再按区域自建 Valhalla |
| `Route` 复用 + 目录合并 | 主选 | 是 | 但拆 `activeCustomRoutes` / `allCustomRoutes`；`routeById` 查全集 |
| 几何存 SQLite | 主选 | 是 | 50 条 × 60 KB 可接受；补备份版本号、幂等迁移、软删除解析 |
| 客户端做简化/质量分 | 主选 | 可接受 | 质量公式必须重写；若多端复用，考虑 BFF 归一化后统一算 |
| 3D webview 复用 | 主选 | 是 | 注意 `coords` 是 `[lng,lat]`，不带 `ele`；消息体加断言 |
| 多 session | 已有能力 | 是 | 补“总次数/本次目标/剩余/继续走”的 UX；结伴是否继承进度要定 |
| 地理编码 | 未选型 | 否 | ORS Pelias（同 key）或 Nominatim；定义配额/缓存/语言/全球覆盖 |
| 全球覆盖策略 | 未设计 | 否 | 不封锁区域；按 OSM 质量分层 + 官方子段/最近登山口兜底 |
| 错误模型 | 有映射 | 基本是 | 补超时预算、负缓存、429/403 降级、客户端可重试语义 |
| 测试 | 有分层 | 否 | 固定 fixture、契约测试、迁移回滚测试、目录审计、错误注入 |

### 7.5 产品设计细节逐项判断

| 细节 | 文档现状 | 是否最优 | 建议 |
|---|---|---|---|
| 探索页 FAB 入口 | 有 | 是 | 保持；首次引导说明“不读定位” |
| 地图点选 + 地名搜索 | 有 | 基本是 | 加点选十字准星；搜索优先路径兼顾无障碍 |
| 吸附提示 | 150/180 m 冲突 | 否 | ≤150 正常，150–500 警告，>500 拒绝；文案引用同一常量 |
| 预览指标 | 里程/爬升/专注时长 | 否 | 加“参考行走时间”“约 N 次”“剩余里程”“单程需返程” |
| 命名 | 默认“起点 → 终点” | 是 | 加 1–40 字限制、trim、兜底名 |
| 保存/去重 | 30 m 内提示已有 | 是 | 加 `custom_<uuid>`、名称冲突提示、软删除墓碑 |
| 开始专注 | 直接进 DepartureConfig | 否 | 加“本次目标”：上次时长/本次可前进/剩余；已有进度时主 CTA 是“继续走” |
| 结算 | 显示本次进度 | 否 | 加“本次 +X km / 累计 Y% / 还剩 Z 次 / 下次从哪继续” |
| 路线详情 | 已有 `RouteDetailProgressCard` | 基本是 | 把“继续走”放主 CTA；显示总次数与剩余 |
| 结伴 | 从 0 开始 | 待定 | 明确“不继承单人进度”，或补 base progress |
| 手账 | generic 叙事 | 是 | 自定义标签 + 起点/终点标题；注意 i18n |
| 分享 | 显示自定义标签 | 是 | 加“未勘线”声明；名称过滤 |
| 失败/空状态 | 有 7 种文案 | 基本是 | 加全球覆盖差的“换近一点/官方子段”出口；加额度耗尽排队 |
| 免费额度 UX | 未设计 | 否 | 429/403 时显示“稍后再试/已排队”，不要只报错 |
| 无障碍 | 未提 | 否 | 搜索优先、语义标签、48dp、TalkBack/VoiceOver |

---

## 8. 对文档的具体修订建议

### 8.1 §0 结论摘要

- 把“约 30 人日”改为“45–60 人日（含 30% 缓冲）”。
- 加一句：“保留 A→B；多 session 是既有能力，但预览/出发/结算必须补齐进度表达；免费额度按 beta/上线分档，不把 2000/day 当长期额度。”
- 把“免费额度内”改为“beta 阶段在免费额度内；上线前完成 ORS+Mapbox 兜底或自建切换”。

### 8.2 §1 需求与验收

- A2 增加“搜索地名”的 provider/配额/语言验收。
- A3 的吸附阈值改成与 §6.4.3 一致的分级。
- A4 增加“参考行走时间”与“专注时长”的区分。
- A8/A10 增加“语言切换后模板文案”验收。
- A11 的统计口径扩展到 `maxRouteRepeat`、`threePeaks`、`singleRunRoute`。
- 新增 A13：“自定义路线删除后，历史报告/快照/分享仍可解析或明确显示不可用，不崩溃”。
- 新增 A14：“新建/删除自定义路线后，目录无需重启即可刷新”。

### 8.3 §2 现状诊断

- 把“16 处 routeById / 14 处 catalog.routes”改成“约 16 个 routeById 调用点；catalog.routes 使用点需审计”，并加一个审计任务。
- 增加 3 个事实：`_currentSchemaVersion`、`trek_report_view` 的 `_MissingReport`、`journal_stats_aggregator` 的全量 treks。
- 把“软删除后历史报告仍可解析”标为“需设计，不是现状”。

### 8.4 §4 方案选择

- GraphHopper 的排除理由改成“待核实”；不要用未核实的覆盖列表做决定性结论。
- 增加“地理编码器”选型表（Pelias/Nominatim/自建），与路径规划分开。
- 增加“部署成本”表：Cloudflare Cache API vs KV vs DO vs HK VPS，列出免费层写入限制。
- 增加“ORS 结果许可”一行：CC BY-SA/ODbL 待法务确认。

### 8.5 §5 产品设计

- 保留 A→B 两段式选点，不加入“时长环线”作为默认路径。
- 预览页增加“参考行走时间”“下撤/补给（有数据才显示）”“数据来源/未勘线”“单程需自行返程”。
- 预览页增加“多 session 预估”：按用户常用专注时长显示“约 N 次”，不要只显示总分钟数。
- 出发页增加“本次目标”：上次专注时长 / 本次可前进里程 / 剩余里程 / 下一个里程碑。
- 结算页增加“本次 +X km / 累计 Y% / 还剩 Z 次 / 下次从哪继续”。
- 详情页把“继续走”作为主 CTA；已有进度时不要重复配置。
- 结伴模式明确“从 0 开始，不支持继承单人进度”，或补上 base progress。
- 失败文案与 §6.4.3 的阈值统一；全球覆盖差的区域给“换近一点/官方子段”出口。

### 8.6 §6 技术设计

- §6.1.3 表增加 `englishName`、`country`、`regionParts`、`themes`、`themeCodes`、`terrain`、`intro`、`bestSeason`、`disclaimer`、`priceType`、`daysSuggested`、`difficulty` 的来源/默认值；或者明确“这些字段由工厂派生，不落库”，并给出派生规则。
- §6.2 的 Provider 代码改成监听 `AsyncValue`；加“新建/删除/语言切换”测试。
- §6.3.1 的响应增加 `referenceDurationSeconds` 与 `focusDurationSeconds` 两个字段，避免语义混淆。
- §6.3.2 的缓存 key 加 locale/provider/version；超时预算写清楚；限流用 DO/Redis。
- §6.4.1 增加爬升平滑/迟滞；§6.4.3 重写质量/难度公式；增加 detour/repeat。
- §6.4.2 增加 OSM POI 地标 enrichment。
- §6.6 删除语义写成“列表隐藏 + 按 ID 可解析”两件事；加删除后再升级测试。
- §6.7 加“首页已完成旅程”口径；加 metric ownership 表。
- §6.8 明确“存参数、渲染时本地化”，不要把本地化文本写进 DB。

### 8.7 §7 数据与迁移

- 加 `_currentSchemaVersion` 同步。
- 加幂等 `createTable`。
- 加“v11→v12→降级→再升级”测试。
- 加“50 条 × 1500 点”低端机启动基准。

### 8.8 §8 安全/隐私/合规

- 加 DPIA/PIA、单独同意、DPA、跨境路径、数据保留。
- 加中国地图合规/审图号确认。
- 加“公开 BFF 的配额耗尽”风险与 per-IP/Attestation。
- 把“Produced Work”改成“待法务确认；可能构成 Derivative Database”。

### 8.9 §9 成本与容量

- 按“尝试次数”而不是“保存路线数”重算。
- 加 KV 写入限制、Cache API、DO 成本。
- 给出三档：beta（<1k MAU）、增长（1–5 万）、规模（>5 万）的供应商选择。
- 明确“免费额度不是上线额度”。

### 8.10 §10 测试与验收

- Phase 0 样本从 20 扩到 50–100，报告 CI。
- 加错误注入、降级/再升级、低端机、弱网、a11y。
- 加“同一 A/B 四语言 + 伪语言”的 golden。
- 加“目录使用审计”测试。

### 8.11 §11 执行阶段

- Phase 0 从 3 人日扩到 6 人日：地理编码、50 组样本、法务/DPA、网络实测、端到端 tracer bullet。
- Phase 1 从 4 到 6：迁移/备份/软删除/Provider 测试。
- Phase 3 从 5 到 8：质量校准、爬升平滑、地标、i18n。
- Phase 5 从 6 到 10：成就矩阵、手账、结伴、档案、分享。
- Phase 6 从 4 到 7：埋点、SLO、golden、设备矩阵、隐私文档。
- 加 30% 缓冲，总计 45–60 人日。

### 8.12 §12 风险

- 把“密钥泄漏/被盗刷”从“低”改为“中”，并加“配额耗尽/公开 BFF 被白嫖”风险。
- 把“OSM 在中国景区步道缺失”从“高”保留，但加“区域灰度 + 官方子段兜底”。
- 加“降级后再升级可能撞表”“备份失效”“语言切换文案不更新”三条工程风险。

---

## 9. 工作量重估

| 阶段 | 原估 | 建议 | 主要增量 |
|---|---:|---:|---|
| Phase 0 可行性 | 3 | 6 | 地理编码、50 组样本、法务/DPA、网络实测、tracer bullet |
| Phase 1 模型/存储 | 4 | 6 | 备份版本号、幂等迁移、软删除解析、Provider 测试 |
| Phase 2 选点/规划 UI | 5 | 7 | 多 session 进度/继续走、a11y、搜索、错误态 |
| Phase 3 路线构建/代理 | 5 | 8 | 质量校准、爬升平滑、地标、i18n、缓存 key |
| Phase 4 专注闭环 | 3 | 4 | 3D 断言、快照保护、结算文案 |
| Phase 5 全链路 | 6 | 10 | 成就矩阵、手账、结伴、档案、分享、删除 UX |
| Phase 6 质量/发布 | 4 | 7 | 埋点、SLO、golden、设备矩阵、隐私文档 |
| 缓冲 30% | 0 | 8–10 | 评审/返工/联调 |
| **合计** | **30** | **45–60** | |

> 这不是说原估算“不专业”，而是原估算只覆盖了“写代码”，没有覆盖“验证、合规、运维、设计、埋点、返工”。对一个会碰第三方服务、跨境数据、数据库迁移的功能，30 人日明显偏乐观。

---

## 10. 待你拍板的 5 个问题（前提已确认，只问实现口径）

1. **“完成”的口径是什么？**
   - 是按走完全程（可能跨很多天），还是“30 天内走完”才算完成？这直接影响完成率、成就和结伴结算。

2. **免费额度打满时，优先哪种降级？**
   - A. 排队/稍后再试（最省成本，体验差）；B. Mapbox Directions 免费额度兜底（额度更大，但 `walking` 不是徒步专用）；C. 只让老用户继续、新请求限流。建议 B + 队列。

3. **全球开放下，OSM 覆盖差的区域怎么兜底？**
   - A. 只报“这里没有可用步道”；B. 引导换近一点；C. 引导改用官方路线子段。建议 B + C，不封锁区域。

4. **结伴是否要继承单人进度？**
   - 现在 `isParty` 会把 `_baseWalkedMeters` 置 0，结伴从 0 开始。如果一条 24.6 km 的路线已经单人走了 12 km，结伴是否从 12 km 继续？这会影响“多 session + 结伴”的体验。

5. **45–60 人日是否可接受？30 人日是不是硬期限？**
   - 如果是硬期限，建议砍掉“全球开放下的全链路”或“结伴/档案”中的一项；否则按 45–60 人日排。

---

## 11. 参考

### 仓库内

- `docs/custom-route-execution-plan.md`（评审对象）
- `docs/dev-iteration-speed-plan.md`、`focustrail_flutter/README.md`（门禁与分层）
- `lib/domain/models/route.dart`、`catalog.dart`、`milestone.dart`
- `lib/data/database/app_database.dart`、`lib/data/repositories/catalog_repository.dart`
- `lib/data/providers_io.dart`、`lib/data/providers_web.dart`
- `lib/domain/services/journal_stats_aggregator.dart`、`journal_achievement_defs.dart`
- `lib/features/archive/ui/trek_report_view.dart`
- `lib/features/focus_session/ui/focus_session_view.dart`
- `lib/shared/map/trail_map.dart`、`focus_terrain_webview_io.dart`
- `assets/webview/focus_map.html`

### 外部（官方优先）

- HeiGIT API 入口：<https://api.heigit.org/>
- ORS Directions 返回类型：<https://giscience.github.io/openrouteservice/api-reference/endpoints/directions/requests-and-return-types>
- ORS extra info（含 foot-hiking 支持项）：<https://giscience.github.io/openrouteservice/api-reference/endpoints/directions/extra-info/>
- ORS 步行速度（5 km/h；SAC 高于 hiking 降到 2 km/h）：<https://giscience.github.io/openrouteservice/v8.2.0/technical-details/travel-speeds/>
- GraphHopper Directions API 文档：<https://graphhopper.stoplight.io/docs/graphhopper-directions-api/YXBpOjY4Njcz-graph-hopper-directions-api>
- Mapbox Pricing（Directions API 100,000/月免费）：<https://www.mapbox.com/pricing>
- Cloudflare Workers KV 限制（1,000 writes/day）：<https://developers.cloudflare.com/kv/platform/limits>
- drift changelog（2.6.0 降级行为）：<https://pub.dev/packages/drift/versions/2.15.0/changelog>
- OSMF Produced Work 指南：<https://osmfoundation.org/wiki/Licence/Community_Guidelines/Produced_Work_-_Guideline>
- Riverpod 2.6.1 `StreamProvider.future` API：<https://pub.dev/documentation/riverpod/2.6.1/riverpod/StreamProvider/future.html>

### 第三方（仅作线索，需一手核实）

- ORS 免费额度 2000/day、40/min 的社区文档：<https://www.npmjs.com/package/osm-mcp>
- ORS 旧域名 2026-11 关停的第三方指南：<https://anythingmcp.com/guides/openrouteservice-to-mcp>
- ORS 结果 CC BY-SA 4.0 的第三方综述：<https://dev.to/billiem/24-free-apis-for-your-next-side-project-2b41>
- drift 降级/再升级踩坑记录：<https://dev.to/gikwegbu/backup-for-shipping-a-safe-rollback-downgrading-a-drift-sqlite-database-in-flutter-3chk>

---

## 12. 一页纸行动清单

**今天就能做（不改代码）**

- [ ] 拍板第 10 节的 5 个问题。
- [ ] 把 §1.1/A3/A4 的“真实可走”改成“按开放路网生成，未经人工勘线”。
- [ ] 把 §5.5 与 §6.4.3 的吸附阈值统一。
- [ ] 把 §0/§9 的“30 人日/免费额度内”改成“45–60 人日 / beta 免费、上线前切换”。
- [ ] 定义“多 session 完成”的口径（走完全程 / 30 天内走完）。

**Phase 0 必须做**

- [ ] 选地理编码器，写清配额/缓存/语言/全球覆盖。
- [ ] 50–100 组分层样本，报告 Wilson CI。
- [ ] 端到端 tracer bullet：一个硬编码 A/B → 代理 → 预览 → 专注 → 结算。
- [ ] 法务：DPIA、单独同意、DPA、ODbL/CC BY-SA、中国地图合规。
- [ ] 免费额度：single-flight、负缓存 1h、Mapbox fallback 压测。
- [ ] 网络：三网 P50/P95/P99，冷/热缓存分开。
- [ ] 成本：按尝试次数重算；KV/Cache API/DO/HK VPS 对比。

**Phase 1 必须做**

- [ ] `_currentSchemaVersion` 同步 + 备份断言。
- [ ] 幂等 `createTable` + v11→v12→降级→再升级测试。
- [ ] `routeById` 含墓碑 + 列表 active 视图。
- [ ] Provider 监听 `AsyncValue` + 新建/删除/语言切换测试。
- [ ] `CustomRouteRow.toRoute()` 契约测试 + `TrailCatalog.validate()`。
- [ ] metric ownership 表 + 成就过滤测试。

**Phase 2 必须做**

- [ ] 预览/出发/结算的“总次数/本次目标/剩余”三处进度表达。
- [ ] 详情页“继续走”主 CTA + 已走百分比。
- [ ] 结伴“是否继承单人进度”的产品决定与实现。

**上线前必须做**

- [ ] 埋点/漏斗/SLO/告警。
- [ ] kill switch + 区域灰度 + 回滚演练。
- [ ] 低端机/弱网/断网/四语言 golden。
- [ ] 公开 BFF 的 per-IP/Attestation/配额耗尽演练。
- [ ] 隐私政策 + 首次规划同意 + 删除/导出说明。
