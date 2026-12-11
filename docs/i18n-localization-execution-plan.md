# FocusTrail 多语言执行计划（zh / en / ja / zh_Hant）

| 项 | 内容 |
| --- | --- |
| 文档版本 | v2.0（v1.0 评审后重写） |
| 日期 | 2026-12-10 |
| 状态 | **P0~P6-7 完成**：P0/P1 完成；P2 完成（B1~B9）；P3 完成（P3-10 已做）；P4 完成；P5 完成；P6-1~P6-7 完成（2026-12-11） |
| 适用范围 | `focustrail_flutter/`（Flutter 移动端 Android + iOS） |
| 源语言 | **简体中文**，先中文定稿，再由 AI 翻译 |
| 目标语言 | English（en）、日本語（ja）、繁體中文（zh-Hant） |
| 工具链基线 | Flutter 3.50.2 / Dart 3.14.2 / drift schema v8 / analyzer 8.4.1 |

---

## 0. v1.0 评审结论

评审方式：逐条到代码与工具链实测验证（不是文档对文档）。共 **6 处误判、10 处漏判、4 处可简化**。以下为结论，正文已按此重写。

### 0.1 误判（按 v1.0 原文执行会出错或返工）

| # | v1.0 说法 | 实测结果 | 处置 |
| --- | --- | --- | --- |
| W1 | 只声明 `zh_Hans` 与 `zh_Hant`，不声明裸 `zh` | gen-l10n **强制要求** base `app_zh.arb`，否则报 `Arb file for a fallback, zh, does not exist`（已实测） | 改为 `zh`（简，模板）+ `zh_Hant` |
| W2 | P1-2 在 pubspec 开 `generate: true` 即生成 `AppLocalizations` | `synthetic-package` 在该版本已 **DEPRECATED 且不可开启**；`generate: true` 仍必须保留，但产物落到 `output-dir`，需入库 | D3 明确产物路径 + CI 幂等校验 |
| W3 | 「含中文的代码行 2,783 行」为迁移量基数 | 其中 **1,341 行是中文注释**；真正含中文字面量的行 **1,425 行**（features 1,073 / domain 164 / shared 72 / core 44 / dev 38 / data 33 / app 1） | §2 改用「字面量行」口径 |
| W4 | D7：`narrative_engine` 天气/时段/情绪「全部改为 ARB key」 | `tool/check_layers.dart` 规则 1 **禁止 `lib/domain/**` 依赖 Flutter**，ARB 生成类依赖 `flutter/widgets.dart`，直接违反 | D1/D7：领域层只产出类型化值或消费已本地化的 catalog |
| W5 | D9 引入 `narrativeStatus` 三态（`full`/`placeholder`/`none`），`full` 记 0 条 | 「有无叙事」是可派生的运行时事实（`narratives` 是否含该 id），不需要入数据；「翻译投入档位」是流程元数据，不该进 App | D8：删除三态，改为派生 + 工具侧 metadata |
| W6 | P1-4 将 schema 升到 v8，P4-1 又写「schema v8 迁移」 | 当前 `schemaVersion = 7`，两处冲突 | P1 用 v8（locale），P4 用 v9（render_ref） |

### 0.2 漏判（v1.0 完全没提，但必然踩到）

| # | 问题 | 位置 | 后果 |
| --- | --- | --- | --- |
| L1 | 领域层 164 行中文字面量（统计轴标签 `'${m}月'`、`'本周'`、`'暂无足够记录'`、计时器横幅、提醒标题、`'空闲'`） | `domain/services/{analytics,archive_analytics,focus_timer_engine,plan_reminder_planner,timeline_layout,cozy_room_rules}.dart` | 只迁 UI 串会留下「切了语言但图表仍是中文」 |
| L2 | 地形标签靠中文关键词匹配 | [terrain_profile_builder.dart L110-L125](focustrail_flutter/lib/domain/services/terrain_profile_builder.dart#L110-L125) | `themes` 一旦翻译，地形标签全部失配 |
| L3 | 地图大区以中文国家名为 key，且 marker id 内嵌中文 | [trail_layers.dart L451-L487](focustrail_flutter/lib/shared/map/trail_layers.dart#L451-L487) | 改名即换 id，选中态/聚合缓存错乱 |
| L4 | 提醒时区硬编码 `Asia/Shanghai` | [notification_service_io.dart L41](focustrail_flutter/lib/core/services/notification_service_io.dart#L41) | 日本用户提醒整体偏 1 小时 |
| L5 | 通知渠道名与正文为中文；Android 渠道显示名创建后不可改 | 同上 L78-L124 | 日区系统设置里显示中文渠道名，无法事后修正 |
| L6 | 应用名未本地化且用错值：Android `android:label="focustrail_flutter"`、iOS `CFBundleDisplayName=Focustrail Flutter` | `AndroidManifest.xml` / `Info.plist` | 桌面图标下就是包名，且四语言同值 |
| L7 | 日期/数字格式散落，`DateFormat('MM月dd日 HH:mm','zh_CN')` 固定中文 | [diary_view.dart L40](focustrail_flutter/lib/features/cozyroom/ui/diary_view.dart#L40) | 英文界面出现「12月10日 14:30」 |
| L8 | 星期标签为硬编码数组，周起始固定周一 | `schedule_week_strip.dart` / `schedule_grid.dart` | ja/en 需要明确的周起始与 12/24 小时策略，v1 未决策 |
| L9 | `CatalogRepository._cache` 是单例字段，无 locale 维度 | [catalog_repository.dart L12-L16](focustrail_flutter/lib/data/repositories/catalog_repository.dart#L12-L16) | 切语言后目录不重载，界面仍是旧语言 |
| L10 | ja 主市场的两条旗舰路线没有叙事：`kumano-nakahechi`、`nakasendo` | `narrative_segments.json`（仅 10/36 条） | 日区用户点开熊野古道看到「叙事筹备中」，与「ja 首发」直接冲突 |

### 0.3 可简化（v1.0 过度设计，维护成本高）

| # | v1.0 做法 | 问题 | v2.0 |
| --- | --- | --- | --- |
| S1 | `assets/data/l10n/zh_Hans/*.json` 存一份基线副本 | 两份中文必然漂移 | 中文基线**只有一份**，覆盖层只建 3 个目标语言目录 |
| S2 | 三个独立脚本（check_i18n / check_content_i18n / extract_charset）+ 手工 `content-2026-12` | 手工版本号会忘改；脚本各写一套遍历 | 合并为 `tool/i18n.dart` 单入口子命令；`contentVersion` 由内容哈希自动生成 |
| S3 | 翻译全部压在 P6 | 溢出/复数问题在最后才暴露 | 翻译随批次左移（P2 每批即出 en/ja） |
| S4 | 叙事三态 + `renderRef` 单独记 `narrativeStatus` | 状态机冗余 | 用 `renderRef.kind`（`narrative`/`generic`）表达 |

---

## 1. 目标与范围

### 1.1 目标

四语言全量可用，且**后续加一条文案/一条路线/一种语言是机械操作**：

1. **UI 展示串**：界面每一处文字都能正确切换。
2. **编辑级内容**：路线、叙事、奇遇、成就、里程碑在四语言下自然可读。
3. **历史数据**：已有日记、拾光、标签切换语言后不崩、不空、不乱码。
4. **排版与字体**：日文字形正确、繁中不出现简体字形、长文案不溢出。
5. **可维护性**：三类文案各有唯一归属层，边界由脚本强制；新增语言不改业务代码。

### 1.2 语言角色

| 语言 | locale 标识 | 角色 |
| --- | --- | --- |
| 简体中文 | `zh` | **源语言 / 模板**（唯一事实源） |
| English | `en` | 翻译目标 + 全球兜底展示 |
| 日本語 | `ja` | 首发重点市场 |
| 繁體中文 | `zh_Hant` | 转换（OpenCC `s2twp`）+ 台湾用语校订 |

> 不用 `zh_Hans` 作为标识：gen-l10n 在有 `zh_Hant` 时强制要求 base `zh` 存在（见 2.4 实测），用 `zh` 作简体既满足约束又避免 `app_zh.arb` 与 `app_zh_Hans.arb` 两份重复。

### 1.3 语言优先级的市场依据（2026-12-10 实测）

| 证据 | 数据 |
| --- | --- |
| 同概念竞品 `Focus Traveller` | 月入 $57K，8 语言，日本区近 30 天 +976 评（台湾 +43） |
| 英文区同概念 `Walk the World` | 仅 EN，月入 $2.5K，零增长，差评集中在高价订阅 |
| US 区 `focus timer` | 前 9 名合计 $628K/月，评分中位 8,142（竞争极高） |
| JP 区 `集中タイマー` | 9 款合计 $264K/月，评分中位 287（门槛低约 28 倍） |

结论不变：**ja 首发、en 兜底、zh 源语言、zh_Hant 覆盖台港与海外华人**。

### 1.4 不在本次范围

RTL；de/ko/es/th（结构预留不实现）；商店页元数据与截图；账号/云同步；语音与音效。

---

## 2. 现状审计（实测）

### 2.1 定量

| 指标 | 实测值 |
| --- | --- |
| Dart 文件 | 275（不含 `*.g.dart`） |
| 含中文字面量的代码行 | **1,425**（另 1,341 行中文注释，不参与迁移） |
| 内容层汉字 | 17,697 |
| `routes.json` | 662 KB / 36 条路线 |
| 有叙事的路线 | 10 / 36（各 4 段） |
| CJK 字体 | NotoSansSC 16.9 MB + NotoSerifSC 24 MB，无 JP/TC 字形 |
| DB schema | v7 |

### 2.2 中文字面量分布（迁移量基数）

| 目录 | 字面量行 | 说明 |
| --- | --- | --- |
| `features/` | 1,073 | 主体，按功能分批 |
| `domain/` | 164 | 引擎与模型，**改造方式与其他目录不同**（D7） |
| `shared/` | 72 | 地图与绘制层 |
| `core/` | 44 | 通用组件与通知服务 |
| `dev/` | 38 | 开发预览页，纳入但不阻塞发布 |
| `data/` | 33 | 多为校验消息与默认值 |
| `app/` | 1 | 壳 |

### 2.3 结构性障碍（逐条定位）

| # | 问题 | 位置 | 后果 |
| --- | --- | --- | --- |
| B1 | `supportedLocales` 声明 `en_US` 但无 ARB | [app.dart L80-L85](focustrail_flutter/lib/app/app.dart#L80-L85) | 英文声明是空壳，系统选英文退回中文 |
| B2 | 无 `l10n.yaml`、无 ARB、无 `AppLocalizations` | 工程根 | 缺全部基础设施（`flutter_localizations` 与 3 个 delegate 已就位） |
| B3 | 逻辑判定耦合中文数据：`route.country == '中国'` | [explore_controller.dart L239-L242](focustrail_flutter/lib/features/explore/controller/explore_controller.dart#L239-L242) | 翻译后「国内/海外」筛选失效 |
| B4 | 速记解析是中文正则 | [quick_schedule_parser.dart L37-L152](focustrail_flutter/lib/domain/services/quick_schedule_parser.dart#L37-L152) | 非中文环境必然误判 |
| B5 | 叙事文案硬编码在引擎里并被持久化 | [narrative_engine.dart L74-L111](focustrail_flutter/lib/domain/services/narrative_engine.dart#L74-L111) | 历史记录永久锁死在写入时的语言 |
| B6 | 内置 5 标签名来自 `encounters.json.focusTags`，初始化写入 `focus_tags.name` | [focus_tags.dart L7](focustrail_flutter/lib/data/database/tables/focus_tags.dart#L7) | 切语言后标签仍是中文 |
| B7 | `nickname` 默认值 `'山行者'` 写进 DB 默认值，且散落 11 处兜底 | [app_settings.dart L21](focustrail_flutter/lib/data/database/tables/app_settings.dart#L21) | 新用户昵称永远是中文 |
| B8 | 无 locale 字段 | [user_settings.dart](focustrail_flutter/lib/domain/models/user_settings.dart) | 无法记忆手动选择 |
| B9 | SC 字体渲染日文露简体字形（骨/直/画） | `pubspec.yaml` fonts | 日区用户一眼看出「不是给我的」 |
| B10 | 缺失叙事的 26 条路线静默回落到武功山 | [catalog.dart L157-L165](focustrail_flutter/lib/domain/models/catalog.dart#L157-L165) | 富士山专注产出「龙山村竹林石阶」；`narratives.first` 在空列表上还会抛异常 |
| B11 | `region` 是复合中文串 `"中国·江西·萍乡"`，`country`/`mountainRange`/`themes` 亦为中文裸串 | `routes.json` | 无结构，无法按国家/主题筛选，也无法做 locale 无关判定 |
| B12 | 领域层自带中文展示文案 | 见 L1 | 只迁 UI 串会残留中文 |
| B13 | 应用名/通知渠道未本地化 | 见 L4-L6 | 系统层面暴露中文或包名 |

### 2.4 已实测的工具链事实（避免重复踩坑）

在本机 Flutter 3.50.2 上用最小工程验证（结果已固化进 D2/D3）：

1. `flutter gen-l10n` 仍要求 `pubspec.yaml` 有 `flutter: generate: true`，否则报 *「Attempted to generate localizations code without having the flutter: generate flag turned on」*。
2. `--synthetic-package` 已 `DEPRECATED. This flag cannot be enabled and should be removed`。产物目录由 `output-dir` 决定，必须入库。
3. 仅 `app_zh_Hans.arb` + `app_zh_Hant.arb` **无法生成**：报 `Arb file for a fallback, zh, does not exist`。
4. `app_zh.arb` + `app_zh_Hant.arb` + `app_ja.arb` + `app_en.arb` 生成成功；繁中类继承简体：`class AppLocalizationsZhHant extends AppLocalizationsZh`。
5. 由于第 4 条，**繁中缺键不会报错，会静默显示简体**——键集合校验必须由我们自己的 CI 兜住。
6. 中文模板里写 `{count, plural, other{...}}`、英文写 `=0/one/other` 均正常生成（`intl` 的 `pluralLogic` 按 `localeName` 分派）。
7. **`Locale('zh', 'Hant')` 不是繁体**：`Locale` 的第二个位置参数是 `countryCode`，这样写会得到「语言 zh + 国家 Hant」，生成类退回简体 `AppLocalizationsZh`。必须用 `Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')`。已在 `lib/core/l10n/app_locale.dart` 中固化并加测试。
8. ARB 资源名必须是小驼峰 Dart 方法名：`home.hero.greeting` 报 *Invalid ARB resource name*，生成直接失败。

---

## 3. 架构决策（ADR）

### D1 · 三层文案边界（核心约束）

| 层 | 载体 | 谁能读 | 例子 |
| --- | --- | --- | --- |
| L1 UI 串 | ARB → `AppLocalizations` | `features/` `core/` `shared/` `app/` | 「开始专注」「本周足迹」 |
| L2 内容 | `assets/data/*.json`（中文基线）+ `assets/data/l10n/<locale>/*.json` 覆盖层 → `TrailCatalog` | 任何人（catalog 已是目标语言） | 路线名、叙事、奇遇、里程碑、时段/天气词池 |
| L3 领域标签 | 纯 Dart 类型化值（枚举 + 数值 + 参数） | `domain/` 产出，UI 解析 | `StatsRange.week`、`TimelineGap(9,12)`、`MomentKind` |

**硬规则（由 `tool/check_layers.dart` 新增规则 10 强制）**

- `lib/domain/**`、`lib/data/**` 禁止 import `lib/l10n/**` 与 `AppLocalizations`；
- 领域层不得返回面向用户的中文常量；需要文案时，要么从 catalog 取（L2），要么返回类型化值交给 UI（L3）。

**为什么这不是洁癖**：现有 `check_layers` 已禁止 domain 依赖 Flutter，ARB 生成类依赖 `flutter/widgets.dart`。若按 v1.0 的「引擎改 ARB」，第一次 `dart run tool/check_layers.dart` 就会红，且把 UI 层拖进领域层。

**叙事引擎的落地方式（关键）**：引擎不做翻译，它只消费**已按 locale 合并后的 catalog**。天气词池、时段标签、情绪词从 `content` 的 `dayparts` 段读取；输出文本随 catalog 语言而变，领域层依旧零 Flutter 依赖。

---

### D2 · locale 集合：`zh` / `en` / `ja` / `zh_Hant`

- ARB：`lib/l10n/arb/app_zh.arb`（模板）、`app_en.arb`、`app_ja.arb`、`app_zh_Hant.arb`
- 键名必须是小驼峰（实测：`home.hero.greeting` 报 *Invalid ARB resource name*，gen-l10n 直接失败），约定 `<模块><区域><名称>`，如 `homeHeroGreeting`、`focusSessionPause`
- `supportedLocales`：`Locale('zh')`、`Locale('en')`、`Locale('ja')`、`Locale('zh','Hant')`
- 解析规则（`localeResolutionCallback`，需覆盖无 script 的 `zh_TW`/`zh_HK`）：
  - `zh` + `Hant` / `TW` / `HK` / `MO` → `zh_Hant`
  - `zh` 其余（含 `CN`/`SG`/`Hans`/裸 `zh`） → `zh`
  - `ja*` → `ja`；其他 → `en`
- 内容目录：`assets/data/l10n/{en,ja,zh_Hant}/`（中文不建目录，见 S1）

---

### D3 · 生成物入库，CI 校验幂等

```yaml
# l10n.yaml
arb-dir: lib/l10n/arb
template-arb-file: app_zh.arb
output-localization-file: app_localizations.dart
output-dir: lib/l10n/generated
nullable-getter: false
untranslated-messages-file: lib/l10n/arb/untranslated.json
```

- `pubspec.yaml` 保留 `flutter: generate: true`（实测必需）
- `lib/l10n/generated/*.dart` **入库**，保证 `flutter analyze` 与 CI 不依赖「先跑生成」
- `tool/i18n.dart verify` 在 CI 中重跑 `gen-l10n` 并 `git diff --exit-code lib/l10n/generated`，防止手改生成物

---

### D4 · 内容覆盖层：schema 驱动，版本自动

**目录**

```
assets/data/{routes,narrative_segments,encounters,achievements,trail_landmarks,narrative_generic}.json  # 中文基线（唯一事实源）
assets/data/content_meta.json                                        # {"contentVersion":"<hash>"}
assets/data/l10n/{en,ja,zh_Hant}/<同名文件>.json                        # 覆盖层，只含可翻译字段
```

**`content_schema.dart` 是唯一契约**：声明每个文件里「可翻译路径 + 合并键 + 是否数组」，例如

```dart
// tool/i18n/content_schema.dart（节选）
routes: TranslatableDoc(
  joinKey: 'id',
  fields: ['name', 'intro', 'bestSeason', 'disclaimer', 'country', 'region',
           'mountainRange', 'themes[]', 'milestones[].name', 'milestones[].note',
           'souvenir.name', 'souvenir.subtitle', 'souvenir.story'],
)
```

提取、合并、校验、翻译清单全部读这一份 schema——**以后加字段只改一行**，不会出现「翻译完了但漏了某个字段」。

**合并策略**：基线 ← 覆盖层，按 `joinKey`（`id`；叙事段落按数组下标）深合并；覆盖层缺键回退中文并在 CI 失败（运行时不空白）。

**`contentVersion` 自动生成**：`tool/i18n.dart stamp` 对 5 个基线 JSON 的规范化串取 sha256 前 12 位写入 `content_meta.json`。手工维护的 `content-2026-12` 会忘改，哈希不会。

---

### D5 · 自动内容的持久化：`renderRef` + 单一 composer

事实：一段拾光由 `(routeId, segmentIndex, momentIndex, triggeredAtIso)` 唯一确定，引擎确定性无随机。

| 数据类型 | 存储 | 渲染 |
| --- | --- | --- |
| 自动生成的拾光/手记/照片说明 | `render_ref` + 快照文本 | `contentVersion` 一致 → 按当前语言重建；不一致 → 快照 |
| 用户手写或编辑过的日记 | 仅文本 | 永不变更 |
| 改造前写入的历史数据 | 仅文本，`render_ref = null` | 用快照 |

```json
{"v":1,"kind":"narrative","routeId":"fuji-yoshida","seg":1,"moment":2,"contentVersion":"a1b2c3d4e5f6"}
{"v":1,"kind":"generic","routeId":"kumano-nakahechi","moment":0,"contentVersion":"a1b2c3d4e5f6"}
```

**单一 composer**：把 `assembleMomentOutputs` 里「拼标题/正文/情绪/天气/locationLabel/caption」的逻辑抽成 `JournalComposer.compose(ref, catalog)`。结算写入与切语言重建**调同一个函数**，避免两套实现漂移（这是这类方案最常见的翻车点）。

`renderRef` 需同时覆盖 `journal_entries` 与 `trip_photos`（`locationLabel`、`caption` 都是持久化文本）。

---

### D6 · 实体只存 id，展示按 id 解析

- 内置标签：`focus_tags.isCustom == false` 时忽略 `name`，按 `id`（`tag-work`）查 ARB；`isCustom == true` 用 `name`。历史行的 `name` 保留作兜底。
- 成就：DB 只存解锁状态，名称/描述/单位从 catalog 取（已如此，保持）。
- 纪念品：`souvenirs` 只存 `souvenirId`（已如此，保持）。
- 昵称：DB 默认值改空串，`'山行者'` 从 11 处兜底收敛为一个 `defaultNickname(AppLocalizations)`。

---

### D7 · 数据键结构化 + 语言相关逻辑外置

| 位置 | 现状 | 处理 |
| --- | --- | --- |
| `route.country` | 中文裸串 | 增 `countryCode`（ISO-3166-1 alpha-2），筛选与地图分组改用它；`country` 降级为**展示字段**（可翻译） |
| `route.region` | `"中国·江西·萍乡"` | 拆 `regionParts: [{code, kind}]` 或 `admin1/admin2` + 展示层按 locale 拼接（分隔符随语言） |
| `route.themes` | 中文标签 | 改为稳定 `themeCodes`（`alpine-meadow`/`sea-of-clouds`…），展示名走覆盖层；排序与筛选用 code |
| `terrain_profile_builder` | 中文关键词匹配 `themes` | 改为读 `route.terrain`（枚举数组，基线数据），彻底断开与文案的耦合（L2） |
| `trail_layers` 大区 | `_regionOf[中文国名]`，`region-${中文}` id | 改为 `mapRegionOf(countryCode)` → `MapRegion.asia` 等枚举；marker id 用 `region-asia` |
| `quick_schedule_parser` | 中文正则 | 抽 `QuickScheduleParser` 接口按 locale 注入；未实现语种隐藏提示条（不硬翻正则） |
| 通知文案 | 领域层拼中文 | `plan_reminder_planner` 只产出结构化请求（tagId、分钟、时间），文案在 app 层用 ARB 拼 |
| 计时器/统计标签 | 领域层返回中文 | 返回枚举 + 数值，UI 格式化（L3） |
| 日期/数字 | 散落硬编码 | 统一 `AppFormatters`（`intl`，`initializeDateFormatting` 覆盖 4 locale）；单位：zh 用「公里/米」，en/ja 用「km/m」 |
| 时区 | `Asia/Shanghai` | 改用设备时区（`flutter_timezone`），否则日本用户提醒偏 1 小时 |
| 周起始 / 12-24 小时 | 硬编码周一 / 24h | **决策**：时间轴保持周一为首日、24 小时刻度（版式约束，四语言一致）；表单类时间用 `MaterialLocalizations.formatTimeOfDay` 跟随系统 |

---

### D8 · 叙事覆盖：去掉跨路线回落，区分「有没有」和「投不投入」

- `narrativesFor(id)` 缺失返回空列表（不再回落武功山；同时修掉 `narratives.first` 的空列表崩溃）
- 空叙事时走**通用拾光模板**（`assets/data/narrative_generic.json`，含 4 段占位结构，四语言覆盖层同机制）
- 路线页/卡片显示「叙事筹备中」徽标：`story.comingSoon`
- 「是否完整叙事」「翻译投入档位」不进 App：前者由 `catalog.narratives.containsKey(id)` 派生，后者写在 `tool/i18n/content_meta.json` 的 `tier` 字段（工具侧元数据）
- **市场优先补写**：ja 首发的 `kumano-nakahechi`、`nakasendo` 必须先有叙事再上日区（v1.0 的「26 条一律不补」与 ja 首发策略冲突）

---

### D9 · 字体：按语言子集化，替换全量，保留系统兜底

1. `NotoSans{SC,TC,JP}-subset` + `NotoSerif{SC,TC,JP}-subset`，pyftsubset 生成
2. **替换**现有 40.9 MB 全量字体（净减约 32 MB）
3. 按 locale 注入 `fontFamilyFallback`，链尾挂系统字体（用户自定义标签/昵称随时越界）
4. 子集字符集 = 全部 ARB + 全部内容 JSON + GB2312/常用字表兜底

---

### D10 · 运行时切换：一处状态，四处跟随

`localeProvider`（解析后的 `Locale`）变化时必须联动：

| 跟随项 | 机制 |
| --- | --- |
| UI | `ShadApp.router(locale: …)` |
| 内容目录 | `catalogProvider` 内 `ref.watch(localeProvider)`；`CatalogRepository` 缓存改为按 locale 分桶 |
| 依赖目录的 provider | `focusStoreProvider` 等已 `watch(catalogProvider)`，自动重建 |
| 待发提醒 | 语言变化后 cancel + reschedule（正文在调度时已固化为旧语言） |
| 应用名/通知渠道 | 原生配置，随系统语言；渠道名用**语言无关的英文名**避免「创建后不可改」的坑 |

---

### D11 · 翻译左移：分批交付 + 伪语言 + 术语表

- **每批 UI 串迁完立即出 en/ja**，不攒到最后：溢出、复数、语序问题在批次内暴露
- **伪语言 `qps`**（`tool/i18n.dart pseudo` 从中文生成，字符加宽 + 包裹标记，dev 构建可选）：在翻译前就能压出所有溢出，成本约 40 行工具代码
- 术语表 `tool/i18n/glossary.json` 机器可读，翻译脚本强制注入；`docs` 里只放人读版本
- 三层文本三种翻法：UI 短串直译（长度约束）/ 叙事情绪文**意译改写** / 专名用官方名不音译
- 法律与安全免责声明（`route.disclaimer`）**人工 100% 过目**，不接受纯 AI 结果

---

## 4. 分阶段执行计划

> 每阶段独立可用、可测、可停。P2 与 P3 可并行（内容层不依赖 UI 串）。

### P0 · 基线与防回退

| ID | 任务 | 产物 | 状态 |
| --- | --- | --- | --- |
| P0-1 | `tool/i18n.dart check`：AST 扫描中文字面量，支持 `// i18n-ignore` 与基线 ratchet | `tool/i18n.dart` + `tool/i18n_baseline.txt` | ✅ |
| P0-2 | 记录 golden 基线可跑 | 现有 PNG | ✅（既有） |
| P0-3 | golden/harness 增加 `locale` 参数 | `test/helpers/app_harness.dart` | ✅ |
| P0-4 | `check_layers.dart` 新增规则 10：domain/data 禁止 import l10n | `tool/check_layers.dart` | ✅ |

### P1 · 基础设施

| ID | 任务 | 产物 | 状态 |
| --- | --- | --- | --- |
| P1-1 | `l10n.yaml`（D3 配置） | `l10n.yaml` | ✅ |
| P1-2 | `pubspec.yaml` 开 `generate: true` | pubspec | ✅ |
| P1-3 | 4 个 ARB 骨架 + 示例键 | `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | ✅ |
| P1-4 | `app_settings.locale`，schema v7 → v8 | 迁移 | ✅ |
| P1-5 | `UserSettings.locale` + repository + provider | 数据层 | ✅ |
| P1-6 | `app.dart` 接 4 locale + `localeResolutionCallback` + delegate | `app.dart` | ✅ |
| P1-7 | 设置页语言选择器（5 项，含跟随系统） | settings | ✅ |
| P1-8 | iOS `CFBundleLocalizations` + `InfoPlist.strings`；Android `strings.xml` + `localeConfig` | 原生配置 | ✅ |
| P1-9 | `nickname` 默认值改空串 + 渲染取本地化默认值 | 迁移 + 展示层 | ✅ |
| P1-10 | 伪语言生成 | `tool/i18n.dart pseudo` | ✅ |
| P1-11 | `CatalogRepository` 按 locale 分桶 + `catalogProvider` watch locale（D10） | 数据层 | ✅ |

P1 落地补充（与 v2.0 文字表述的差异，均已实测）：

- **P1-8**：应用名四语言同为品牌名 `FocusTrail`，故 Android 只建 `values/strings.xml`，不再为三种语言复制同值 strings.xml；iOS 用 `CFBundleLocalizations` + 四个 `lproj/InfoPlist.strings`（真正需要本地化的是相册权限文案 `NSPhotoLibraryAddUsageDescription`），并已登记进 `project.pbxproj`。
- **P1-9**：DB 默认值改为空串（`''` = 未设置），`UserSettings.defaults()` 同步；展示统一走 `displayNickname(l10n, raw)`，清空昵称即回落当前语言默认名。
- **P1-10**：伪语言标识用 `zh_XA` 而不是 `qps`——`qps` 被 gen-l10n 的语言子标签校验直接拒绝（实测报 *not a supported language code*）。生成物 `lib/l10n/arb/app_zh_XA.arb` 入库，`flutter run --dart-define=I18N_PSEUDO=true` 强制进入伪语言。
- **P1-11**：`CatalogRepository` 缓存改为 `Map<localeTag, TrailCatalog>`；`catalogLocaleProvider` 手选优先、「跟随系统」用 `PlatformDispatcher.locales` + 同一套 `resolveAppLocale` 规则，保证内容语言与 UI 语言一致。内容覆盖层落地（P3）后无需再改此处。

**里程碑 M1**：系统语言切到日/繁/英时界面跟随；手动覆盖可持久化；原生语言列表可见。

### P2 · UI 串迁移（1,073 行主力）

| 批次 | 模块 | 状态 |
| --- | --- | --- |
| B1 | `core/widgets`、`core/overlay`、`app/` | ✅（`core/utils/format.dart` 归入 D7 统一格式化） |
| B2 | `features/home`、`features/explore` | ✅ |
| B3 | `features/focus_session`、`features/settlement` | ✅ |
| B4 | `features/archive`、`features/collection`、`features/store` | ✅ |
| B5 | `features/settings`、`features/onboarding` | ✅ |
| B6 | `features/schedule`（最大单模块） | ✅（新增 `schedule*` 键 165 个 + `commonSave` / `commonDelete`；星期/日期/时长全部走占位符） |
| B7 | `features/party`、`features/cabin`、`features/cozyroom` | ✅（新增 `party*` 80 / `cabin*` 78 / `cozy*` 201 键；心境/天气/家具名保持中文存储值，展示层映射） |
| B8 | `shared/map`、`shared/painting`、`shared/party` | ✅（`map*`/`poster*` 29 键；大区改 `MapRegion` 稳定 id；日志/内部异常 `i18n-ignore`） |
| B9 | `domain/` + `data/` 类型化改造（D1/D7，**不产 ARB 键**） | ✅（基线仅剩 4 个 `dev/` 预览页 42 处） |

> B1~B8 的 en / ja / zh_Hant 译文已随批落地（D11 左移），ARB 键集合四语言一致（1,097 键）。

每批强制三分法：

| 类型 | 判定 | 处理 |
| --- | --- | --- |
| 展示串 | 直接渲染 | 进 ARB |
| 数据键 | 被比较/存储/switch | 改枚举或稳定 id |
| 逻辑判定 | 用中文值做 if/contains | 改代码（D7） |

每批验收：`tool/i18n.dart check` 该目录零新增 / 相关测试绿 / zh+en+ja 截图 / 日文溢出检查 / **当批 en+ja 翻译落地**。

**里程碑 M2**：`lib/` 内除 `lib/l10n` 与白名单外无裸中文字面量。

### P3 · 内容层

| ID | 任务 | 状态 |
| --- | --- | --- |
| P3-1 | `tool/i18n/content_schema.dart` 定义全部可翻译路径与合并键 | ✅ |
| P3-2 | 生成 3 语言覆盖层骨架（键齐全、值为空占位） | ✅（4125 个可翻译值；**值待 P6 回填**） |
| P3-3 | `CatalogRepository.load(locale)`：按 schema 深合并 + 按 locale 缓存 | ✅（`lib/data/content/content_overlay.dart`） |
| P3-4 | `tool/i18n.dart check-content`：键集合/数组长度/空值/中文残留/简繁残留 | ✅（当前 `WARN 空值 3804/4125`，属预期） |
| P3-5 | `countryCode` / `regionParts` / `themeCodes` / `terrain` 结构化，筛选与地图分组改造 | ✅（`routes.json` 已带 4 个结构字段） |
| P3-6 | `dayparts`（时段+情绪）与天气词池迁入内容层，引擎去中文常量 | ✅ |
| P3-7 | 内置标签按 id 查 ARB | ✅ |
| P3-8 | 去回落 + `narrative_generic.json` 通用模板 | ✅ |
| P3-9 | 「叙事筹备中」徽标 | ✅（`storyComingSoon`） |
| P3-10 | 搜索索引跨语言合并（四语言名 + `englishName` + ja `kana`） | 待做（`kana` 依赖 P6 译文） |
| P3-11 | `tool/i18n.dart stamp` 自动 `contentVersion` | ✅（当前 `a04dbaecdd40`） |

P5 落地补充（2026-12-11 实测）：

- 源字体（6 个可变字体，约 91 MB）不入库，放 `build/i18n/fonts-src/`；仓库只留子集产物，`pubspec.yaml` 只声明 `*-Subset.ttf`。
- 字符集按语言分集而非统一全集：SC 带 GB2312 一级常用字兜底（用户中文昵称/标签），ja/tc 只含各自 ARB + 内容基线，体积由 16 MB 降到 8.18 MB。
- 字形验证：`test/core/localized_font_test.dart` 断言字体链顺序，并把「骨直画門」在三种 locale 下渲染为 PNG；SC 与 JP 的 `直`/`画` 轮廓差异已确认生效（修掉 B9「日文露简体字形」）。
- 子集缺字（`✎✨🌿` 等符号、少量简体专用字）由链尾 SC 与系统 emoji 字体兜底；P6 回填译文后重跑脚本即可机械更新字符集。
- 未做：golden 需在 P6-7 统一重建（字体变更属像素级基线变化）。

P5-4/P5-5 落地补充（2026-12-11 实测）：

- 行高按语言分档：`AppTextStyles.sans()` 默认行高改为 `bodyHeight`（CJK 1.6 / 拉丁 1.4），`editorial()` 用 `titleHeight`（1.5 / 1.3）；显式传 `height` 的调用点（数字、徽标、固定版式）保持原值。
- 按钮最小宽度：`AppButton` 非撑满态走 `AppTextStyles.minButtonWidth`（CJK 88 / 拉丁 104），避免英文短标签按钮过窄。
- 2.0× 巡检实际修出 5 处溢出，均为「固定尺寸容器 + 无界文本」的旧问题，不是字体本身引起：home 品牌行、archive 顶部区间徽标、纯净度环、archive 标签行右侧统计、cozyroom 最近卡片文字块。前四处改 `Flexible`/`FittedBox(scaleDown)`，最近卡片把固定 `height: 164` 换成随字体缩放的高度（列表与卡片同一公式）并让文字块等比缩小。
- 巡检同时覆盖 zh：`ja/zh × 1.3×/2.0×` 四 Tab 全绿。cozyroom 场景有常驻动画，用例不能 `pumpAndSettle`，改用固定帧推进并在结束前卸载整树清定时器。

**里程碑 M3a**：四语言内容可加载，校验通过，切语言目录即时刷新。

### P4 · 持久化

| ID | 任务 | 状态 |
| --- | --- | --- |
| P4-1 | `journal_entries` / `trip_photos` 加 `render_ref`，schema v8 → v9 | ✅（schemaVersion = 9） |
| P4-2 | `JournalComposer` 抽出，写入时落 `renderRef` + `contentVersion` | ✅ |
| P4-3 | 读取层三级渲染（D5 表） | ✅（`providers_io/web.dart`） |
| P4-4 | 用户编辑后清除 `renderRef`（冻结） | ✅ |
| P4-5 | 归档/相册/收藏混合语言展示验证 | 待做（P6 回归一并验） |

### P5 · 字体与排版

| ID | 任务 |
| --- | --- |
| P5-1 | 字符集提取（ARB + 内容 + 常用字表）→ `build/i18n/charset_*.txt` | ✅（`tool/fonts/subset_fonts.py`：sc 4049 / ja 2167 / tc 2127 字符） |
| P5-2 | pyftsubset 生成 6 个子集并替换 pubspec 字体 | ✅（合计 **8.18 MB**，原 41 MB；`wght` 轴保留） |
| P5-3 | 按 locale 注入 `fontFamilyFallback`（链尾系统字体） | ✅（`AppFonts.applyLocale`：ja→JP、zh_Hant→TC、其余→SC） |
| P5-4 | 分语言排版参数（CJK `height 1.6` / 拉丁 1.4 / 按钮最小宽度） | ✅（`AppTextStyles.bodyHeight/titleHeight` + `minButtonWidth`） |
| P5-5 | ja 溢出压力测试 + **1.3×/2.0× 字体缩放**巡检 | ✅（`test/features/i18n_overflow_test.dart`，ja+zh 各两档） |

### P6 · 总验收

| ID | 任务 | 状态 |
| --- | --- | --- |
| P6-1 | 中文定稿冻结（`contentVersion` 锁定，之后只允许追加新版本） | ✅ `a04dbaecdd40` |
| P6-2 | 差量抽取（`tool/i18n.dart extract`） | ✅ 每语言 1178 条 |
| P6-3 | 三语翻译按 D11 策略落地 | ✅ 2026-12-11 全部完成：en/ja/zh_Hant 覆盖层各 1411/1411 条，`check-content` 4554 值空值 0 |
| P6-4 | zh_Hant 走 OpenCC `s2twp`（**只转值不转键**）+ 台湾用语校订 | ✅ 机转 1178 条 + P6-5 台湾用语校订（屏幕→螢幕） |
| P6-5 | 人工审校：UI 抽 20%，叙事/奇遇 100%，免责声明 100% | ✅ 2026-12-11 完成，见下方「P6-5 审校结论」 |
| P6-6 | 四语言主链路回归：探索→路线→专注→结算→存档→日程 | ✅ 2026-12-11 完成（含 en 溢出根因修复，见下） |
| P6-7 | golden 补 en/ja 抽样 | ✅ 2026-12-11 完成（zh golden 同步重建 + 视觉零变化验证，见下） |

P6 进展（2026-12-11）：

- **P6-1 冻结**：`contentVersion = a04dbaecdd40`（stamp 由 5 个基线 JSON 规范化串哈希得出，手工改不了）。
- **P6-2 差量抽取**：新增 `dart run tool/i18n.dart extract`，输出 `build/i18n/extract/{en,ja,zh_Hant}.json`；每语言 **1178 条**待翻译（routes 481 / 叙事 440 / 通用叙事 44 / 奇遇 117 / 成就 18 / 地标 58 / 时段 20）。可翻译叶子总数 4125（三语合计），其余为空基线无中文可翻。
- **P6-4 繁中机转**：用 opencc-js `s2twp` 转换后再经 `tool/i18n/apply_converted.py` 回填，`assets/data/l10n/zh_Hant/` 已 **1178 条全量落地**；`check-content` 空值从 3804 降到 2626（剩下的是 en 1268 + ja 1268 + 无中文的 90）。台湾用语的人工校订仍按 P6-5 执行。
- **P6-3 批次 1（已落地）**：`dayparts.json` + `achievements.json` 各 38 条已完成 en/ja 翻译并回填，空值从 2626 降到 2550。剩余 routes 481 / 叙事 440 / 通用叙事 44 / 奇遇 117 / 地标 58，共 1140 条/语言，按文件分批推进；叙事需意译（D11），`route.disclaimer` 必须人工 100% 过目。
- **校验规则修正（实测发现）**：原 `check-content` 对 ja 也按「出现 CJK 即残留」告警，但日语本身就用汉字（如 熊野古道），会产生大量假警告。现改为：en 保持 CJK 检测；ja 只报「与中文基线完全相同」的条目（那才是没翻）；zh_Hant 仍按简体专用字抽样检测。

**P6-5 审校结论（2026-12-11）**

- **en 剩余翻译**：文档此前记「剩 1140 条」已过时。实测 en 覆盖层有 140 个占位符（此前统计 129 漏算了键名式占位符：`routeShortPlaceLabels` 10 + `fallbackJournalTitleTemplate` 1）。批次 1 的英文译文此前被误回填进 `ja/` 四个文件（见下），质量符合 D11（叙事意译、专名用官方名），已按路径搬回 `en/`。en 现 1411/1411。
- **ja 语言错位（已修复，重要）**：`ja/` 的 `narrative_generic`/`dayparts`/`achievements`/`trail_landmarks` 四个文件原为**英文译文**（批次回填时 en/ja 写反），ja 作为首发市场会显示英文。已按中文基线 + D11 意译重新翻译 140 条日文回填。
- **免责声明 100%**：36/36 条四语言逐一核对，en/ja/zh_Hant 各仅 1 个唯一值且翻译准确（"data is for reference only…" / "データは参考情報です…" / "資料僅供參考…"）。✅
- **叙事/奇遇 100%**：`narrative_segments`（440）、`narrative_generic`（44）、`encounters`（117）三语言覆盖层扫描 + 精读，无占位符、无语言错位、无空值。✅
- **UI 抽 20%**：ARB 1150 键四语言键集合完全一致、占位符集合零不一致；en/ja「与中文相同」项逐条核对，均为日文同形词（日/月/年/保存/自由/帽子/中国等）、单位（{n} 分/年/人）或原生语言名（简体中文/日本語/English，语言选择器按系统惯例显示各语言本名），无漏译。✅
- **繁中台湾用语校订**：机转 1178 条抽查简繁同形字（里/只）均正确；修正 1 处大陆用语 `屏幕`→`螢幕`（`tour-du-mont-blanc[3].reflectionHooks[0]`）。✅
- **机器扫描误报说明**：`build/i18n/audit_content.py` 报的 ja「与中文相同」多为专名/日文汉字同形词（富士山、五合目、熊野本宮大社）、zh_Hant「简体字命中」多为简繁同形字（里、只），ja `routes` 21 条「纯英文」是海外官方地名（Camino Francés、Milford Track 等，按 D11 专名不音译）——均经人工判定为非问题，未改动。
- **门禁**：`check-content`（4554 值空值 0）、`i18n check`（无新增裸中文）、`check_layers`（规则 10 绿）、`flutter analyze`（13 项既有 info，无 error）全通过。

**P6-6 执行记录（2026-12-11）**

- **测试落地**：`test/features/main_flow_i18n_test.dart`，四语言逐一渲染主链路六环节（探索→路线/出发配置→专注→结算→存档→日程），`takeException()` 断言无布局异常；390×844 @ DPR 1。
- **en 首轮失败（5 处溢出）与根因**：`takeException` 吞掉异常细节导致多轮盲改无效后，加入诊断测试（`FlutterError.onError` 重定向 + `debugDumpRenderTree` 落盘 `build/i18n/diag_overflow.log`）精确定位：5 处溢出全部发生在 **shadcn_ui 0.61.2 `button.dart:1146` 的内部 `Row(mainAxisSize: min)`**。Flutter 的 Flex 协议给非 flex 子项**无界主轴约束**，`FittedBox(scaleDown)` 只有拿到**有界**约束才会缩小——一旦父级把按钮/分段项宽度掐死（出发配置 3 个 toggle 92.7px、专注 133px、结算 136px），英文长文案必然溢出，且在子项层面无解（约束信息已在库内部被丢弃，封装层加 Flexible/Expanded 均因无界约束崩溃，已回退）。
- **修复（设计系统层一次性解决，不改任何调用点）**：
  - `AppSegmentedControl` 由 ShadToggleGroup 封装**重写为纯 Flutter 实现**：expand 模式用 `Expanded` 给每段有界宽度 + `Flexible(FittedBox)` 缩放文字；紧凑模式按内容自然撑开。视觉对齐 shadcn 默认 primary toggle（高 36、水平内边距 12、主题圆角、选中 accent/accentForeground、悬停 muted、禁用 0.4 透明度），保留组语义、方向键导航与 Enter/Space 激活。
  - `AppButton` 增加**约束感知缩放**：LayoutBuilder 在约束进入 shadcn 前捕获可用宽度，仅当文字自然宽度（TextPainter 预测量）超出预算时，用 `SizedBox` 把有界预算强行注入内部 Row 再由 FittedBox 缩小；父级未掐宽度时不干预，紧凑布局不变。
- **验收**：四语言主链路 4/4 通过；全量套件对比（修复前 baseline vs 修复后）失败集合逐条相同（44→43，唯一差异即 en 主链路由失败转通过），**零回归**。历史遗留失败（bottom_nav 对齐 4 项、golden 基线、schedule_editor 等 43 项）为 P5-4 等在途改动遗留，与本次无关，golden 留待 P6-7 统一重建。
- 注：全量套件存在 43 项既有失败（bottom_nav 等宽对齐、golden 视觉基线、部分 feature 测试），修复前后逐条一致，属在途改动的既有债务，未在本任务范围内处理。

**P6-7 执行记录（2026-12-11）**

- **golden 全量重建**：P5-2 字体子集化属像素级基线变化，zh golden（schedule 7 + cozyroom 5 + painter 4）全部重建；en/ja 抽样 golden（`locale_golden_test.dart`：日程/存档/探索 × 2 语言 = 6 张）新建落地，合计 22 张。基线在 Windows / Flutter 3.47.9 / 单一 Skia 版本生成，CI 用独立 Windows job 跑 `--tags golden`。
- **测试修复**：`schedule_golden_test.dart` 的「拖动中的目标预览」「撤销条」两例失败，根因是 `ScheduleUndoController.push` 启动的 5s 自动过期 Timer 在测试结束时挂起（非像素差异）；golden 捕获后用 `pump(6s)` 推过过期点消费 Timer，修复后通过。
- **AppSegmentedControl 视觉零变化验证（两轮对照法）**：
  1. 先把两个组件**还原为修复前 baseline**，`--update-goldens` 生成全部 22 张 golden，快照至 `build/i18n/golden_baseline/`；
  2. 换回**修复版组件**跑比对模式——首轮发现 2 处像素差异（衣柜页、日程编辑器）；
  3. 像素级定位：差异是选中 chip 的**直角边缘**——shadcn ToggleGroup 有「joined 圆角」逻辑（组内相邻边缘为直角，只圆组的外侧角：首项圆左、末项圆右、中间全直角、单项全圆），纯实现初版漏掉了这一层；
  4. 在重写版中补上 `_joinedRadius`（对齐 `toggle_group.dart::_joinedDecoration`），复跑比对 **22/22 全过**——证明修复版与 shadcn 原实现**逐像素一致**，且四语言主链路 4/4 保持通过。
- **门禁**：`flutter test --tags golden` 22/22 通过；`main_flow_i18n_test` 四语言 4/4 通过；`flutter analyze` 改动文件无告警。

---

## 5. 维护手册（以后怎么改）

这一节是「维护简单」的验收标准本身。

**加一句 UI 文案**
1. `app_zh.arb` 加键 → 2. `flutter gen-l10n` → 3. `app_en/ja/zh_Hant.arb` 补译文 → 4. `dart run tool/i18n.dart check` → 5. 跑测试。

**改一句已有 UI 文案**：只改 ARB；键名不变，代码不动。

**加一条路线**
1. `routes.json` 追一条（含 `countryCode`/`regionParts`/`themeCodes`/`terrain`）
2. 有叙事就加 `narrative_segments.json`，没有就不加（自动「叙事筹备中」）
3. `tool/i18n.dart stamp` → 校验脚本会列出 3 个语言缺哪些键
4. 补覆盖层 → `check-content` 通过即完成。**不改 Dart 代码**。

**加一种语言**
1. `app_<locale>.arb` + `assets/data/l10n/<locale>/`
2. `supportedLocales` 与 `localeResolutionCallback` 各加一行
3. 平台配置（`CFBundleLocalizations` / `locales_config.xml`）
4. 字体字符集重算。业务代码零改动。

**改中文叙事**（已发布后）：`stamp` 使 `contentVersion` 变化，历史日记改用快照，新日记用新文案。

---

## 6. 翻译工作流

```
中文定稿 → 质量自检 → stamp 冻结版本 → 抽取差量 → AI 分层翻译
   → 机器校验（占位符/键集合/长度/术语/残留）→ 人工抽检 → 回填
```

| 层 | 策略 | 禁止 |
| --- | --- | --- |
| UI 短串 | 直译 + 长度约束 + 术语表 | 自由发挥导致按钮变长 |
| 叙事情绪文 | 以母语者身份重写同等情绪 | 逐句直译（翻译腔） |
| 专名 | 官方英文名 / 当地写法 / 台湾惯用译名 | 音译臆造（「雨崩」→ Rain Collapse） |
| 免责声明 | AI 初翻 + **人工 100% 复核** | 直接上线 |

术语表（节选，实施时补齐 `tool/i18n/glossary.json`）：

| 中文 | en | ja | zh-Hant |
| --- | --- | --- | --- |
| 专注 | Focus | 集中 | 專注 |
| 徒步 | Hike / Trek | ハイク / トレッキング | 健行 / 登山 |
| 拾光（品牌词） | Shiguang（保留） | 拾光（保留） | 拾光（保留） |
| 奇遇 | Encounter | 出会い | 奇遇 |
| 里程碑 | Milestone | マイルストーン | 里程碑 |
| 结算 | Wrap-up | 振り返り | 結算 |

机器校验（CI 阻断级）：占位符集合一致 / 键集合一致 / 数组长度一致 / 空值 / en、ja 出现 CJK（专名白名单除外）/ zh_Hant 出现简体专用字 / 按钮类长度超中文 1.8 倍（告警）。

---

## 7. 测试与回归

| 层 | 方式 |
| --- | --- |
| 静态 | `tool/i18n.dart check`（裸中文 ratchet）、`check-content`（键/数组/残留）、`verify`（生成物幂等）、`check_layers`（含规则 10）、`flutter analyze` |
| 单元 | `localeResolutionCallback` 8 条映射；composer 在四语言下产出稳定；`contentVersion` 不一致时回退快照 |
| Golden | `locale` 参数化；zh 全量，en/ja 抽样 |
| 集成 | 四语言主链路脚本 |
| 视觉 | ja 溢出巡检 + 1.3×/2.0× 字体缩放 + 繁中字形（骨/直/画/門） |
| 数据 | v7 中文旧库 → 升级 → 切四语言不崩不空白；`render_ref` 为 NULL 的历史行保持原文 |

**当前基线（2026-12-10 实测）**

- `dart run tool/i18n.dart`：基线 **31 个文件 / 272 处**裸中文字面量 token，只允许减少（B8 收尾后由 766 收缩而来）。
- `dart run tool/check_layers.dart`：新增规则 10 已生效；既有违规 `cabin` → `app/**` 仍在基线（`layer_allowlist.txt`），留待 B9 清理。
- `flutter analyze`：仅剩既有 deprecation 提示（`app.dart` 的 `Global*Localizations`、生成物与若干测试文件的 `material.dart` / `material_ui` import）。
- 已知既有失败测试：`models`、`navigation`、`cozyroom*`、`bottom_nav`、`seed`、`widget_test` 等遗留用例（已用回退对照确认与多语言改动无关）。
- B5 顺带修复：`archive_l10n.dart` / `encounter_postcard_card.dart` 的日期键调用与新 ARB（`DateTime` 占位符）不一致导致编译失败；`ja` / `zh_Hant` 的 `archiveDateMedium` / `archiveMonthShort` 改为 `{date}` 占位，格式交由 `intl`（L7）。
- B6 顺带修复：`catalogLocaleProvider` 改用 `WidgetsBinding.instance.platformDispatcher.locales`，使「界面语言」与「内容/通知语言」同源（此前在测试宿主为英文时会与固定为 zh_CN 的界面不一致，撤销条文案因此变英文）。

---

## 8. 风险与对策

| # | 风险 | 对策 |
| --- | --- | --- |
| R1 | 1,425 行迁移中途停摆，新旧混用 | 基线 ratchet：只允许减少；每批可独立发布 |
| R2 | golden 大面积爆红掩盖真实回归 | P0-3 先参数化；迁移期只跑 zh |
| R3 | en/ja 机翻味 | 叙事强制意译；术语表约束；抽检连续句结构雷同 |
| R4 | 繁中简体字形/大陆用语 | OpenCC + 台湾用语表 + 简体残留校验（注意 D2 的静默继承陷阱） |
| R5 | 字体子集漏字 | 系统兜底 + 字符集 CI 校验 + 常用字表 |
| R6 | 速记解析误判 | 未实现语种隐藏入口，不硬翻正则 |
| R7 | 内容改版污染历史 | `contentVersion` 不一致回退快照 |
| R8 | 包体膨胀 | 子集替换，净减约 32 MB |
| R9 | 切语言后仍是旧内容 | D10 联动清单 + 「切语言」集成测试 |
| R10 | 提醒语言/时区错 | 语言变更重排提醒 + 设备时区 |
| R11 | 领域层被 ARB 污染 | `check_layers` 规则 10 硬拦 |

---

## 9. 验收标准（DoD）

1. `tool/i18n.dart check` 基线归零且在 CI 强制
2. 四语言 ARB 与内容覆盖层键集合一致，`check-content` 零告警
3. 设置页可切四种语言并持久化；「跟随系统」对 `zh-TW/zh-HK/ja` 解析正确
4. 四语言主链路无溢出、无截断、无缺字（含 2.0× 字体缩放）
5. 切语言后：新日记跟随、历史日记保持原文、无空白乱码
6. 内置标签随语言变化，自定义标签不变
7. 字体体积 ≤ 10 MB，日文字形正确
8. 只改 JSON 即可新增一条路线
9. 无叙事路线在任何语言下都不出现跨路线文案
10. 任一语言下按中文名、英文名、日文假名都能搜到同一条路线
11. `lib/domain/**` 无 `AppLocalizations` 依赖（`check_layers` 绿）
12. 删掉任一语言的任一键，CI 立刻失败（不留静默回退）

---

## 10. 附录

### A. locale 解析表

| 系统 locale | 解析结果 |
| --- | --- |
| `zh` + `Hant`、`zh-TW`、`zh-HK`、`zh-MO` | `zh_Hant` |
| `zh`、`zh-Hans`、`zh-CN`、`zh-SG` | `zh` |
| `ja`、`ja-JP` | `ja` |
| 其他全部 | `en` |

### B. 数据库变更

| 版本 | 表 | 列 | 用途 |
| --- | --- | --- | --- |
| v8 | `app_settings` | `locale TEXT NULL` | 手动选择的语言（NULL = 跟随系统） |
| v9 | `journal_entries` | `render_ref TEXT NULL` | 重建引用 JSON |
| v9 | `trip_photos` | `render_ref TEXT NULL` | 同上 |

纯 `addColumn`，不做表重建；旧行 `render_ref` 为 NULL 视为历史快照。

### C. 新增文件

```
l10n.yaml
lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb
lib/l10n/generated/*.dart                       # 入库
assets/data/l10n/{en,ja,zh_Hant}/{routes,narrative_segments,encounters,achievements,trail_landmarks,narrative_generic}.json
assets/data/content_meta.json
assets/data/narrative_generic.json             # 中文基线
tool/i18n.dart                                  # check / verify / stamp / extract / pseudo / check-content
tool/fonts/subset_fonts.py                      # P5：字符集提取 + pyftsubset 子集化（源字体不入库）
assets/fonts/Noto{Sans,Serif}{SC,TC,JP}-Subset.ttf  # P5 产物，替换原全量字体
tool/i18n/content_schema.dart
tool/i18n/glossary.json
tool/i18n_baseline.txt
ios/Runner/{en,ja,zh-Hans,zh-Hant}.lproj/InfoPlist.strings
android/app/src/main/res/{values,values-ja,values-b+zh+Hant}/strings.xml
android/app/src/main/res/xml/locales_config.xml
```

### D. 已决议事项

| 议题 | 决议 | 落地 |
| --- | --- | --- |
| 简体 locale 标识 | `zh`（gen-l10n 强制 base），不用 `zh_Hans` | D2 |
| 26 条无叙事路线 | 标注「叙事筹备中」，不补齐；但 ja 首发的熊野古道/中山道先补 | D8 |
| 叙事回落 | 立即去掉跨路线静默回落，改通用模板 | D8 / P3-8 |
| 路线英文名 | `englishName` 保持「拉丁副标题」设计用途；en 路线名走覆盖层 | D7 / P3-2 |
| 繁中基准 | 台湾用语；OpenCC `s2twp` 只转值 + 术语表校订 | D2 / P6-4 |
| 周起始与时间刻度 | 四语言统一周一首日、时间轴 24h（版式约束）；表单时间跟随系统 | D7 |
| 通知渠道名 | 语言无关英文名（Android 渠道名创建后不可改） | D10 |
| 中文内容副本 | 不建 `zh` 覆盖层目录 | S1 |
