# i18n 遗留项执行计划：事实核对与冗余清理审计

| 项 | 内容 |
| --- | --- |
| 审计对象 | `docs/i18n-debt-quality-execution-plan.md`（2026-12-14，356 行） |
| 代码基线 | `cbf83f0`（= `origin/master`）；审计前工作区另有 2 个未提交修改、3 个未跟踪项 |
| 审计环境 | Flutter 3.50.2 / Dart 3.14.2；CI 固定 Flutter 3.47.9 |
| 审计日期 | 2026-12-14 |
| 结论 | 基线数字可信；计划有 7 处需修订的判断（4 处影响执行口径、3 处属分类/表述）、3 处漏判、5 类未清理冗余 |

## 0. 摘要

计划可以执行，但建议先改三件事再开工：

1. **把“新增键”改成“复用键”**。355 处裸中文里，至少 182 个 token 与现有 `app_zh.arb` 的值逐字相同；ARB 另有 **226 个键完全无引用**（占 1077 的 21%）。其中 `mapRegion*`（8 个）、`mapTeammateLabel*`（3 个）、`partySettle*Failed`（3 个参数化键）、`homeSeason*/homeMood*/homeQuote*`（28 个）都已存在且四语齐全。按现计划执行，会新造一批键，同时把旧键继续晾着。
2. **首页 28 条策展内容不能直接“迁 JSON”了事**。`homeSeason1-4Kicker/Title/Desc`、`homeMood*`、`homeQuote1-12` 已在 ARB 中翻译好；直接迁内容层会产生双份译文和 28 个悬空键。计划必须二选一：复用 ARB，或迁 JSON 并同步删除 28 个键。
3. **非中文地图大区聚合当前已经是坏的**。`route.country` 会被内容覆盖层翻译，而 `_regionOf` 用中文国家名做键；en / zh_Hant 下匹配全部失败，Z0 退化成“国家胶囊”，marker id 也随 locale 变化。这不是待还的技术债，是现网可见缺陷，W2 应升级为缺陷修复。

另有 3 个较小但值得修的判断：

- `lib/dev/component_gallery_page.dart` 全仓无入口，属死代码（F），不是 E 类“开发页忽略”。
- `focus_session_view.dart` 72 处里有 1 条 WebView 回退日志，分类应补 D。
- W2 对 `MapRegion` 的表述不完整：`MapRegionPreset` 已有稳定 id 的先例，但只有 6 个探索 preset，不能直接当 8 大区表。

冗余方面，最该先处理的是：**226 个未引用 ARB 键**、**`assets/scene/cozyroom/` 1.8 MB 仍被 pubspec 打包**（连同 `cabin`/`source` 共 3.4 MB）、**7 个零引用 Dart 文件**，以及 README 仍在描述已删除的 cozyroom/cabin。

---

## 1. 复核方法

在 `focustrail_flutter/` 下实际执行：

```text
dart run tool/i18n.dart                 -> ok: 无新增裸中文字面量
dart run tool/i18n.dart --list          -> 355 处 / 22 文件
dart run tool/i18n.dart check-content   -> 3738 个可翻译值，空值 0
dart run tool/check_layers.dart         -> ok
dart format --output=none --set-exit-if-changed .  -> 414 files, 84 changed
flutter analyze                         -> 31 issues（12 deprecated）
flutter test                            -> 574 passed（含 golden，未排除 tag）
```

另用脚本做了三类静态核对：

- 把 355 条命中逐条与 `app_zh.arb` 的值比对（单行可解析样本 242 条）。
- 对 1077 个 ARB 键做 `lib/**` + `test/**` 标识符引用扫描（排除 `l10n/generated`）。
- 对 `assets/**` 做文件名引用扫描；动态拼接路径（如 `assets/audio/ambient/${channel.wire}.ogg`）另行人工核对。

---

## 2. 逐项核对：计划说对了什么

| 计划中的说法 | 实测 | 结论 |
| --- | --- | --- |
| i18n 基线 22 文件 / 355 处 | 22 / 355，逐文件计数与 §4 表格完全一致 | ✅ |
| `flutter test` 574/574 | 574 passed | ✅ |
| `dart format` 84 个文件待格式化 | 84 changed / 414 files | ✅ |
| `check-content` 3738 个可翻译值、空值 0 | 同 | ✅ |
| ARB 1077 键 × 5 个 locale | 5 个文件均 1077 | ✅ |
| G1 CI 没跑 i18n / check-content | `.github/workflows/flutter-ci.yml` 仅 check_layers | ✅ |
| G4 工具没有 `verify` 子命令 | `tool/i18n.dart` 的 switch 无 verify，会落回默认检查 | ✅ |
| G5 仓库无 `.gitattributes` | 不存在 | ✅ |
| G3 `flutter analyze` 30 条 info（deprecated 11） | 按生成物差异回推 HEAD 为 30；当前工作区为 31（deprecated 12），原因见 §3.1 | ⚠️ 需注明基线 |
| `AppOverlay.title` 无读取方 | `lib` 内无任何 `.title` 读取，仅 10 个实现 + 1 个抽象 | ✅ |
| `route.resolvedCountryCode` 可用 | `Route.resolvedCountryCode` 存在，36 条路线均有 `countryCode` | ✅ |
| `AppFormatters` 不存在 | 不存在 | ✅ |
| `route_search_index.json` 已存在 | 存在 | ✅ |
| `MapRegion` 当前不存在 | 不存在同名类型；但有 `MapRegionPreset`（6 个 preset id） | ⚠️ 表述不完整 |
| collection / cabin / cozyroom 已删除 | 代码已删；assets、README、pubspec 仍有残留 | ⚠️ 只对了一半 |

> 说明：§4 的 22 行 token 数逐行复算合计 355，没有错行、漏行或算错。这一点计划做得扎实。

---

## 3. 需要修订的判断

### 3.1 G3 的 30 条只对 HEAD 成立，当前工作区是 31 条

`git status` 里有一处计划未列出的修改：

```text
M focustrail_flutter/lib/l10n/generated/app_localizations.dart   (+5 / -2)
```

差异来自 Flutter 3.50 的 `gen-l10n` 模板：`...GlobalMaterialLocalizations.delegates` 被展开成三个显式 delegate，其中新增的 `GlobalCupertinoLocalizations.delegate` 多产生一条 `deprecated_member_use`。所以：

- HEAD（已提交版本）：按差异回推为 30 条、deprecated 11，与 G3 一致。
- 当前工作区：31 条、deprecated 12。

这不是 G3 算错，而是 **G6 漏记了这个已修改的生成文件**。更关键的是：它会让 §6.1 的“`flutter gen-l10n` 后 `git diff --exit-code`”在本地直接失败；如果把它提交，CI（3.47.9）重新生成又会变回旧模板，同样失败。W0 必须先定 SDK，再决定这份生成物是提交还是还原，不能留到 W8。

### 3.2 `trail_map.dart` 不是“D 为主”，7/14 是用户可见

| 行 | 内容 | 实际性质 | 现成键 |
| --- | --- | --- | --- |
| 1538 / 2286 | `'全球全览'` | 地图控件语义标签 | `mapGlobalOverview` |
| 2281 | `'放大地图'` | 缩放按钮语义标签 | `mapZoomIn` |
| 2283 | `'缩小地图'` | 缩放按钮语义标签 | `mapZoomOut` |
| 2118 | `' · 休息'` | 队友状态语义标签 | `mapTeammateLabelResting` |
| 2119 | `' · 离线'` | 队友状态语义标签 | `mapTeammateLabelOffline` |
| 2120 | `' · 刚加入'` | 队友状态语义标签 | `mapTeammateLabelJoined` |

其余 7 处才是 `debugPrint` 日志。也就是说：**7 处 A + 7 处 D**，且 A 类全部可复用现有键，不需要新造。§4 写成“D 为主”会误导 W6 把可见文案也按日志忽略。

### 3.3 多处“新增/进 ARB”其实键已存在

计划有全局句“优先检索并复用现有 1077 个键”，但落到具体行时仍写“新增”。以下都是已存在、四语齐全的键：

| 计划中的写法 | 已存在的键 | zh 值 |
| --- | --- | --- |
| `trail_map.dart` “可见文案进 `map*` 键” | `mapZoomIn` / `mapZoomOut` / `mapGlobalOverview` / `mapTeammateLabel*` | 放大地图 / 缩小地图 / 全球全览 / `{name} · 休息` 等 |
| `party_avatar.dart` “语义标签进 ARB” | `partyAvatarSemantics` | 徒步小人 |
| `party_widgets.dart` “N 人改占位符键” | `partySizeOption` / `partySettlePeopleCount` | `{size} 人` / `{count} 人` |
| `party_settle_view` 三个失败 Toast | `partySettlePosterFailed` / `partySettleSaveFailed` / `partySettleShareFailed` | 均带 `{error}` 占位符 |
| `focus_session_controller` 结算失败 | `focusSessionSettleFailed` | `结算失败：{error}` |
| `home_view` 的“条 / 连续天” | `homeJourneyCountUnit` / `homeRouteCountUnit` / `homeStreakDays` | 条 / 条 / `连续 {days} 天` |
| `home_view` 的 `' km · 难度 '` | `homeRouteMeta` / `homeDifficultyShort` | `{km} km · 难度 {difficulty}` |
| `focus_session_view` Demo 倍速 | `focusSessionSpeedSemantics` | `Demo 倍速 {multiplier}×，点击切换` |
| `focus_session_view` 已走/已行/剩余 | `focusSessionProgressStats` | `已走 +{walked} · 已行 {percent}% · 剩余 {remaining}` |
| 首页 4 组策展 / 4 心境 / 12 诗句 | `homeSeason1-4Kicker/Title/Desc`、`homeMood*`、`homeQuote1-12` | 与当前硬编码逐字相同 |

这意味着 W1 的 `--suggest-reuse` 不能只匹配“完整字面量、插值先跳过”——那样会漏掉上面这批参数化键。建议把 `'还差 $left 分钟…'` 先还原成 `'还差 {left} 分钟…'`，再与 ARB 的 `{minutes}` 做占位符归一化匹配。

### 3.4 首页 28 条策展内容：ARB 与 JSON 二选一，不能双写

`home_view.dart:387-448` 的 28 条硬编码，在 ARB 里已有完全对应的 28 个键：

- `homeSeason1Kicker/Title/Desc` … `homeSeason4Kicker/Title/Desc`（12）
- `homeMoodCloudSea` / `homeMoodPilgrimage` / `homeMoodSnowline` / `homeMoodDayHike`（4）
- `homeQuote1` … `homeQuote12`（12）

而 §4 把这一类定为 B（“进 `assets/data/home_editorial.json`”）。按现计划执行会出现：

- ARB 里 28 个键变成悬空（4 个 locale + zh_XA 共 5 份）；
- JSON 覆盖层再翻译一遍，同一句话有两个事实源；
- `contentVersion` / `stamp` / 搜索索引多一条链路，但收益只是“可运营”，与现有 ARB 能力重叠。

建议在计划里明确二选一：

- **方案 A（推荐，成本最低）**：复用这 28 个 ARB 键，W3 只做“把 const 列表换成 `l10n.homeSeason*`”，不改内容层。
- **方案 B（若确实要运营后台）**：迁 JSON 的同时，从 5 个 ARB 文件删除这 28 个键，并在 W3 写明删除与 `gen-l10n` 步骤。

### 3.5 `component_gallery_page.dart` 是死代码，不是 E 类

`lib/dev/component_gallery_page.dart:22` 在全仓（lib/test/integration_test）没有任何 import 或引用；`theme_preview_page` 也只链到 `MapStyleSmokePage`。它既不是可达开发页，也不是测试夹具。按计划自己的分类规则应归 **F（直接删除）**，而不是 E（加 `i18n-ignore` 保留 13 处文案）。

### 3.6 `focus_session_view.dart` 的分类不含 D

72 处里有 1 条调试日志：

```dart
// lib/features/focus_session/ui/focus_session_view.dart:251
'[focus] WebView 真 3D 不可用，回退原生伪 3D: '
```

计划标为 A+C，W4 会把它当 UI 串送进 ARB。应标 **A+C+D**，这一条加 `i18n-ignore`。另 `Demo 倍速 {multiplier}×，点击切换` 只在 demo 倍速胶囊上出现，可归 A（已有键），不必单列。

### 3.7 W2 对 `MapRegion` 的表述不完整

计划说“旧计划提到的 `MapRegion` 在当前代码中已不存在，需重新落地一个稳定枚举（或等价 id 表）”。事实是：

- 同名 `MapRegion` 确实不存在；
- 但 `MapRegionPreset`（`lib/domain/models/landmark.dart:139`）已经有稳定 `id` + `label` + bounds，`trail_landmarks.json` 的 `regionPresets` 也在用；只是它只有 6 个探索 preset，不等于 `_regionOf` 的 8 个大区。

所以“重新落地”仍然需要，但应写成“沿用 `MapRegionPreset` 的 id 模式，补一个 8 大区的稳定 id 表”，而不是从零发明。另 `mapRegion*` 的 8 个展示名键已存在，不需要新增。

---

## 4. 漏判：现有 `i18n-ignore` 下仍有用户可见中文

`tool/i18n.dart` 只统计未被忽略的字面量，所以基线 355 天然不含以下内容。计划把它们当成“已豁免”，但其中至少两处会直接出现在 en/ja 界面上。

### 4.1 相册权限异常会拼进本地化 Toast

```dart
// lib/shared/painting/export.dart:38
'未获得相册保存权限';   // i18n-ignore: ...（展示层用 collectionGalleryPermissionDenied）
```

`collectionGalleryPermissionDenied` 这个键 **在当前 ARB 中不存在**（全仓只有这一行注释提到）。而两处调用方直接把 `error.toString()` 拼进本地化消息：

```dart
// lib/features/settlement/ui/settlement_view.dart:200
l10n.settlementSaveFailed(error.toString())
// en: "Save failed: {error}" -> "Save failed: 未获得相册保存权限"

// lib/features/party/ui/party_settle_view.dart:116
showAppToast(context, message: '保存失败：$error');
```

即使 W5 把 `'保存失败：$error'` 换成 `partySettleSaveFailed`，`{error}` 仍是中文。**DoD 第 6 条“英文/日文下结伴模块无中文残留”按现计划完成不了。** 需要新增一个 `galleryPermissionDenied` 类键，或在 catch 里把 `GalleryPermissionDenied` 映射成本地化文案，再格式化。

### 4.2 demo 队友昵称仍是硬编码中文

```dart
// lib/shared/party/local_party_source.dart:36/43/50/83
'阿岚' / '小野' / '阿澈' / '山行者'
```

`partySourceProvider` 默认注入这些机器人，`party_create_sheet` 在 4 人房里会放 2 个机器人，等待厅和结算页都能看到。`'山行者'` 本身已有 `settingsDefaultNickname`（en = `Wayfarer`，ja = `山の旅人`），却被 `i18n-ignore` 挡住。建议：昵称走 `settingsDefaultNickname` 或内容层；若产品认定机器人名是专名，要在 DoD 里明确豁免，而不是留在“P3 内容层”注释里。

### 4.3 地图大区聚合在 en / ja / zh_Hant 下已经失效

```dart
// lib/shared/map/trail_layers.dart:445
const Map<String, String> _regionOf = {'中国': '中国', '美国': '北美', ...};
// :482
final String region = _regionOf[route.country] ?? route.country;
// :497
id: 'region-${g.name}',
```

`route.country` 是内容层的可翻译字段（`content_schema.dart` 的 routes fields 含 `country`）。实测覆盖层：

- `assets/data/l10n/en/routes.json` → `"country": "China"`
- `assets/data/l10n/zh_Hant/routes.json` → `"country": "中國"`

所以 en / zh_Hant 下 `_regionOf` 全部匹配失败，`region` 退化为国家名；Z0 从“8 个大区胶囊”变成“17 个国家胶囊”，且 `region-China` 这类 id 随 locale 变化，选中态/缓存键不稳定。ja 下也只有“中国/日本”等同形词能碰巧命中。

计划 W2 把它描述成“改 stable id 的清理”，但没写这是**现网可见缺陷**。建议在 W2 开头单独列一条“现状缺陷”，并把“四语言下大区数量与 id 不变”写成回归测试，而不是出口条件里的一句描述。

---

## 5. 冗余文件与代码清单

| # | 对象 | 证据 | 体量 | 建议 | 计划是否提到 |
| --- | --- | --- | --- | --- | --- |
| 1 | 226 个未引用 ARB 键 | `lib/**` + `test/**` 均无标识符引用；占 1077 的 21% | 5 个 ARB 各 226 条 | 按“复用 / 删除 / 保留”分类处置 | ❌ |
| 2 | `assets/scene/cozyroom/` | `pubspec.yaml:67` 仍声明；全仓无代码引用 | 1.8 MB，会打进包 | 删目录 + 删 pubspec 行 | ❌ |
| 3 | `assets/scene/cabin/`、`assets/scene/source/` | 无引用；cabin 代码已删 | 0.25 MB + 1.4 MB | 删除或移出仓库 | ❌ |
| 4 | 7 个零引用 Dart 文件 | 全仓无 import：`app_select.dart`、`home_actions.dart`、`schedule_small_action.dart`、`overlay_api.dart`、`achievement.dart`、`curated_routes.dart`、`component_gallery_page.dart` | 共 469 行 | 删除；`curated_routes` 若要保留先补回缺失的 `curated_routes_test.dart` | ❌ |
| 5 | `ElevationProfile` widget | `elevation_profile_painter.dart:133` 无生产引用；同文件 painter/geometry 仅被 2 个测试使用 | 1 个 widget | 若产品已无海拔剖面 UI，删 widget；测试保留 painter | ❌ |
| 6 | `AmbientSoundTypeWire.isNone` | `enums.dart:350`，无任何 `.isNone` 调用 | 1 个 getter | 删除 | ❌ |
| 7 | `assets/images/hiker_map_marker.svg` | 文件名无引用；`focus_map.html` 用的是 CSS 画点 | 5 KB | 删除或归档 | ❌ |
| 8 | `assets/icons/kubai/` 4 个 SVG | 底栏实际用 `assets/icons/tabbar/` | 约 5 KB | 删除或移到设计源 | ❌ |
| 9 | `assets/mapstyles/clear_light.json`、`clear_dark.json`、`osm.json`、`topo.json` | 运行时只用 `gomap_*`；dev 冒烟用 `soft_*/nav_*` | 约 169 KB | 删除，或注明为 stylegen 参考输入 | ❌ |
| 10 | `System.Drawing.Drawing2D.GraphicsPath` | 已入库的 960×960 PNG，无任何引用；文件名异常 | 14.6 KB | 删除，或改名移入设计源 | ❌ |
| 11 | `focustrail_flutter/analyze_out.txt` | 已入库的旧 analyze 输出，61 行 | 2.6 KB | 删除 | ❌ |
| 12 | 根目录 `flutter_lock_probe.dart`、`flutter_write_probe.dart`、`flutter_ver.txt` | 已入库的环境探针；`flutter_ver.txt` 为 0 字节 | 约 0.8 KB | 删除 | ❌ |
| 13 | `_arb_delete.txt` | 390 个键已全部从 ARB 删除，清单已完成使命 | 9 KB | 删除（G6 已知） | ✅ |
| 14 | `.trae-html-share-packages/` | 未跟踪 | 16 MB | 删除或移出仓库（G6 已知） | ✅ |
| 15 | `focustrail_flutter/README.md` 的 cozyroom/cabin 段 | 第 58、67-72 行仍在描述 `/cabin`、`cozyroom_preview_main.dart`、已删的集成测试 | — | 按五 Tab 结构重写 | ❌ |
| 16 | 未提交的 `lib/l10n/generated/app_localizations.dart` | +5/-2，3.50 模板差异；导致 analyze 多 1 条 | 7 行 | 先定 SDK，再提交或还原 | ❌（G6 未列） |
| 17 | `pubspec.lock` 的 `M` 状态 | `git diff` 为空，内容哈希与索引一致 | 0 | `git update-index --refresh` 即可 | ✅（描述可修正） |

> 已核对为干净的项：`test/golden/goldens/` 16 张基线全部有测试引用；`assets/audio/` 的 9 个 ambient + 2 个 chimes 全部被枚举/字面量路径使用（`CREDITS.md` 为说明文件）；`assets/journal/stickers/` 24 张全部被元数据引用；`assets/images/` 47 个文件仅 1 个未引用。不要把这些一起清掉。

### 5.1 226 个未引用键的分布

| 前缀 | 数量 | 说明 |
| --- | ---: | --- |
| `home*` | 72 | 含 28 条策展/心境/诗句；其余是旧首页 UI 串，多数与当前硬编码逐字相同 |
| `party*` | 62 | 等待厅、结算、海报、状态文案，基本都能直接复用 |
| `focus*` | 60 | 音频名、阶段名、进度统计、组队状态，基本都能直接复用 |
| `map*` | 14 | 缩放/全览/队友状态/8 个大区名 |
| `poster*` | 6 | 海报标题、进度、页脚、失败文案 |
| `notification*` | 5 | 旧提醒标题/正文；当前提醒走 `planReminderBody`，需确认后删除 |
| `common*` | 5 | `commonDone`、`commonGotIt` 等，当前被硬编码重复 |
| `appName` | 1 | 可能供原生/商店使用，保留并注明 |
| `storyComingSoonHint` | 1 | 旧 story 入口提示，删除 |

完整清单见附录 A。

---

## 6. 对计划的建议修订

### W0 · 工作区与 CI 可验证

新增：

- [ ] 先决定 SDK 口径（3.47.9 还是 3.50.2），然后处理 `app_localizations.dart` 的 +5/-2 差异；在决定前不要提交这份生成物。
- [ ] `git rm` 已入库垃圾：`System.Drawing.Drawing2D.GraphicsPath`、`analyze_out.txt`、根目录 3 个 probe 文件；并把同类模式加进 `.gitignore`，避免再次误入库。
- [ ] 删除 `assets/scene/cozyroom/`、`cabin/`、`source/`，同步删 `pubspec.yaml:67`；重写 README 的 cozyroom/cabin 段。
- [ ] `git update-index --refresh` 清掉 `pubspec.lock` 的假 `M`；确认 `git diff` 为空。

### W1 · 分类、复用与死代码

把“新增 `--suggest-reuse`”扩展为三步：

- [ ] 字面量精确匹配：当前至少 182/355 个 token、153/212 条独立文案可直接命中。
- [ ] 插值归一化匹配：把 `$left` / `${...}` 还原成 `{name}`，再匹配 `homeGoalLeft*`、`partySettle*Failed`、`focusSessionProgressStats` 这类参数化键。
- [ ] 输出“复用映射表”，按文件列出：可复用键 / 需新键 / 应忽略 / 应删除。W2-W6 直接按这张表执行，不再逐行判断。

同时新增：

- [ ] `--list-unused`（或脚本）列出 226 个未引用键，逐个人工标注“复用 / 删除 / 保留（原因）”；W8 的 DoD 增加“未引用键为 0 或在白名单内”。
- [ ] 审计 67 处 `i18n-ignore`，至少修掉 §4.1、§4.2 两类用户可见项；其余按“日志 / 异常 / 输入词表 / 专名”分类留痕。

### W2 · 数据键解耦

- [ ] 把“新增 `mapRegion*` 键”改为“复用已有 8 个键”：`mapRegionChina/Japan/NorthAmerica/Europe/Oceania/SouthAmerica/Africa/Himalaya`。
- [ ] 在 W2 开头补“现状缺陷”：en / zh_Hant 下大区聚合已失效，Z0 退化为国家胶囊、id 随 locale 变化；这不是可选清理。
- [ ] 稳定 id 沿用 `MapRegionPreset` 的 id 模式，补一个 8 大区映射；`MapRegion` 不是“从零发明”。
- [ ] 回归测试直接断言：四个 locale 下 `buildRegionCapsuleMarkers` 都返回 8 组，id 集合完全相同。

### W3 · 首页

- [ ] 先二选一解决 28 条策展内容的归属：复用 ARB（推荐）或迁 JSON 并删除 28 个 ARB 键。
- [ ] 把“其余约 50 个 UI token 进 ARB”改成“先用 72 个未引用 `home*` 键做映射，只补真正缺失的键”。
- [ ] `'条'`、`'连续 N 天'`、`'km · 难度'` 分别复用 `homeJourneyCountUnit` / `homeRouteCountUnit`、`homeStreakDays`、`homeRouteMeta`。

### W4 · 专注页

- [ ] 复用 `focusSessionSound*`（9 个）、`focusSessionPhase*`、`focusSessionProgressStats`、`focusSessionSpeedSemantics` 等现成键。
- [ ] 第 251 行的 WebView 回退日志归 D，加 `i18n-ignore`，不要进 ARB。

### W5 · 结伴

- [ ] 三个失败 Toast 复用 `partySettlePosterFailed` / `partySettleSaveFailed` / `partySettleShareFailed`，不要新建。
- [ ] 单独处理 `GalleryPermissionDenied`：新增 `galleryPermissionDenied` 键或在 catch 中映射，否则 en/ja 的 `{error}` 仍是中文。
- [ ] demo 昵称改为读取 `settingsDefaultNickname` / 内容层，或在 DoD 里明确豁免。

### W6 · 地图与开发页

- [ ] `trail_map.dart` 改成“7 处 A（复用 `map*`）+ 7 处 D（忽略）”。
- [ ] `component_gallery_page.dart` 按 F 删除，不按 E 忽略。
- [ ] 复核 `notification*` 5 个未引用键：如果提醒正文已统一走 `planReminderBody`，删除旧键。

### W8 / DoD

在现有 7 条 DoD 后补：

- [ ] ARB 未引用键为 0（或全部在白名单并注明原因）。
- [ ] 7 个零引用 Dart 文件（含 `component_gallery_page.dart`）已删除或归档。
- [ ] `assets/scene/cozyroom|cabin|source` 已删除，pubspec 不再声明。
- [ ] en / ja 下保存/分享失败 Toast 不含中文（含 `{error}` 内容）。
- [ ] README 与仓库实际结构一致。

### G 表补充

| # | 实测事实 | 影响 |
| --- | --- | --- |
| G7 | 226 个 ARB 键无引用（21%） | 翻译与维护成本悬空；与 W3 的 JSON 方案冲突 |
| G8 | `assets/scene` 3.4 MB 死资源，cozyroom 仍被打包 | 包体与仓库双膨胀；README 误导 |
| G9 | `i18n-ignore` 下仍有用户可见中文（权限异常、demo 昵称） | DoD 6 无法达成 |
| G10 | 生成物 `app_localizations.dart` 已有未提交差异 | 本地 gen-l10n 幂等门禁直接红；analyze 计数漂移 |

---

## 7. 审计限制

- 本地只有 Flutter 3.50.2；CI 的 3.47.9 未实际运行，`dart format` / `flutter analyze` 的计数可能与 CI 不同。G3 的 30 条按 HEAD 版本逻辑核对，31 条为当前工作区实测。
- 全量 `flutter test` 574 通过（含 golden），但未逐张目视检查 golden 像素。
- 未执行 `flutter build apk/web`，未做真机/桌面验证。
- 未引用键扫描基于静态标识符匹配；代码中未发现反射/动态键查找，但若后续引入 `AppLocalizations` 的动态代理，需要重新评估。
- 素材引用扫描按文件名匹配；`assets/audio/ambient/${channel.wire}.ogg` 这类动态路径已人工核对为全部在用。

---

## 附录 A：226 个未引用 ARB 键

> 判定口径：`lib/**` 与 `test/**` 去掉注释后，均未出现该标识符；不含 `l10n/generated`。`appName` 保留待确认。

**home（72）**

homeOpenSettings, homeSeasonal, homeSwipeMore, homeEditorsPicks, homeAllMore, homeByMood, homeWorldRoutes, homeTotalMileage, homeFinishedJourneys, homeExplorableRoutes, homeJourneyCountUnit, homeRouteCountUnit, homeDifficultyShort, homeGoalDone, homeGoalLeftLate, homeGoalLeftMorning, homeGoalLeftAfternoon, homeGoalLeftEvening, homeTodayFocus, homeStreakDays, homeGoalMinutes, homeScheduleSummary, homeNextSchedule, homeDepart, homeViewSchedule, homeCurrentTrek, homeStartJourney, homeStartJourneySubtitle, homePartySemantics, homePartyTitle, homePartySubtitle, homePartyCreate, homeRouteMeta, homeEditorsNote, homeOrphanSnapshotTitle, homeOrphanSnapshotBody, homeOrphanSnapshotDiscard, homePendingFocusDetected, homePendingFocusMinutes, homeDiscard, homeDiscardPendingSemantics, homeResumeTimer, homeDiscardPendingTitle, homeDiscardPendingMessage, homeSeason1Kicker, homeSeason1Title, homeSeason1Desc, homeSeason2Kicker, homeSeason2Title, homeSeason2Desc, homeSeason3Kicker, homeSeason3Title, homeSeason3Desc, homeSeason4Kicker, homeSeason4Title, homeSeason4Desc, homeMoodCloudSea, homeMoodPilgrimage, homeMoodSnowline, homeMoodDayHike, homeQuote1, homeQuote2, homeQuote3, homeQuote4, homeQuote5, homeQuote6, homeQuote7, homeQuote8, homeQuote9, homeQuote10, homeQuote11, homeQuote12

**party（62）**

partyMemberSelfName, partySizeOption, partyWaitingExpired, partyWaitingCodeCopied, partyWaitingShareGenerated, partyWaitingInvalid, partyWaitingMembersSection, partyWaitingReadyCount, partyWaitingBackToCreate, partyWaitingShareInvite, partyWaitingInviteCodeLabel, partyWaitingCodeHint, partyWaitingCopyCode, partyWaitingShareLink, partyWaitingQrSemantics, partyWaitingScanToJoin, partyWaitingGroupHint, partyWaitingReady, partyWaitingNotReady, partyWaitingHostStatus, partyWaitingInviteSemantics, partyWaitingWaitingFriend, partyWaitingTapToInvite, partyWaitingGoalNone, partyWaitingGoalMinutes, partyWaitingGoalKm, partyWaitingPlanMeta, partyWaitingStart, partyWaitingInviteMore, partyWaitingCountdownTitle, partySettlePosterFailed, partySettleSaved, partySettleSaveFailed, partySettleShareText, partySettleShareFailed, partySettleSelfSubtitle, partySettleTeammateFallback, partySettleStatusFocusing, partySettleStatusResting, partySettleStatusArrived, partySettleStatusOffline, partySettleStatusJoined, partySettleEnded, partySettleGoHome, partySettleStart, partySettleFinish, partySettleTeamWalked, partySettleHeroLabel, partySettleHeroTitle, partySettleHeroMeta, partySettleTotalDistance, partySettleAvgFocus, partySettlePartners, partySettleProgress, partySettleAvgMinutes, partySettlePeopleCount, partySettleStartLabel, partySettleProgressLabel, partySettleGeneratePoster, partySettleAgain, partySettleSaveToGallery, partyAvatarSemantics

**focus（60）**

focusSessionsToday, focusSessionSoundWind, focusSessionSoundStream, focusSessionSoundCampfire, focusSessionSoundRain, focusSessionSoundBirds, focusSessionSoundFootsteps, focusSessionSoundLeaves, focusSessionSoundSnowWind, focusSessionSoundCrickets, focusSessionMomentSummary, focusSessionOvertime, focusSessionTargetMode, focusSessionCountupMode, focusSessionPomodoroRound, focusSessionPhaseFocus, focusSessionPhaseShortBreak, focusSessionPhaseLongBreak, focusSessionSprintFinish, focusSessionNextStop, focusSessionPartyTag, focusSessionSelf, focusSessionTeammateFallback, focusSessionMixer, focusSessionMoreOptions, focusSessionSpeedSemantics, focusSessionPausedTitle, focusSessionPausedHint, focusSessionResume, focusSessionPause, focusSessionEnd, focusSessionProgressStats, focusSessionMixerTitle, focusSessionUnmute, focusSessionMuteAll, focusSessionVolumeSemantics, focusSessionTargetReached, focusSessionTargetPrompt, focusSessionContinueOvertime, focusSessionCampAndSettle, focusSessionEndTitle, focusSessionEndMessage, focusSessionContinueFocus, focusSessionConfirmCamp, focusSessionAbandonTitle, focusSessionAbandonMessage, focusSessionSlideToCamp, focusSessionCampProgressSemantics, focusSessionBackToFocus, focusSessionPartyOnline, focusSessionPartyWalked, focusSessionPartyGoalRemainingMinutes, focusSessionPartyGoalRemainingKm, focusSessionPartyGoalMinutes, focusSessionPartyGoalDoneMinutes, focusSessionPartyGoalKm, focusSessionPartyGoalDoneKm, focusSessionMilestoneReached, focusSessionSettleFailed, focusMomentWhisper

**map（14）**

mapGlobalOverview, mapZoomIn, mapZoomOut, mapTeammateLabelResting, mapTeammateLabelOffline, mapTeammateLabelJoined, mapRegionChina, mapRegionJapan, mapRegionNorthAmerica, mapRegionEurope, mapRegionOceania, mapRegionSouthAmerica, mapRegionAfrica, mapRegionHimalaya

**poster（6）**

posterPartyLabel, posterPartyMeta, posterPartyProgress, posterPartyFooter, posterPartyFailed, posterPostcardCollector

**notification（5）**

notificationFocusTargetTitle, notificationPlanReminderTitle, notificationPlanReminderTitleUntitled, notificationPlanReminderBody, notificationPlanReminderBodyUntitled

**common（5）**

commonDone, commonGotIt, commonExpand, commonElevationMeters, commonDeleteFailed

**其他（2）**

appName, storyComingSoonHint

---

## 附录 B：复用样例（逐字命中）

| 当前硬编码 | 现成键 |
| --- | --- |
| `'设置'`（overlay title） | `settingsTitle` |
| `'知道了'` | `commonGotIt` |
| `'完成'` | `commonDone` |
| `'山风'` / `'溪流'` / `'营火'` … | `focusSessionSoundWind` / `Stream` / `Campfire` … |
| `'心流加班中'` | `focusSessionOvertime` |
| `'继续行进'` / `'暂停'` | `focusSessionResume` / `focusSessionPause` |
| `'已暂停行进'` | `focusSessionPausedTitle` |
| `'旅者正在原地休整，点击继续按钮恢复'` | `focusSessionPausedHint` |
| `'一路专注'` / `'已抵达终点'` / `'离线'` | `partySettleStatusFocusing` / `Arrived` / `Offline` |
| `'邀请码已复制'` | `partyWaitingCodeCopied` |
| `'全球全览'` / `'放大地图'` / `'缩小地图'` | `mapGlobalOverview` / `mapZoomIn` / `mapZoomOut` |
| `'徒步小人'` | `partyAvatarSemantics` |
| `'结伴合影 · PARTY TREK'` | `partySettleHeroLabel` / `posterPartyLabel` |

---

**审计结论**：计划的基线盘点和拆分方式可用，但“新增键”的工作量口径需要按复用映射表重算；首页 28 条内容、地图大区缺陷、226 个悬空键和 3.4 MB 死资源是四个必须先决策/清理的点。
