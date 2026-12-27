# 「此刻的远方」P0 / P1 执行计划

| 项 | 内容 |
| --- | --- |
| 状态 | **已完成**（2026-12-28 落地 P0-1～P0-4、P1-1～P1-3、P1-5、P1-7；P1-4 暂缓，P1-6 / P1-8 顺延 P2） |
| 日期 | 2026-12-27 |
| 范围 | `focustrail_flutter/`；`web/` 冻结期只跟随数据，不新增功能 |
| 依据 | [world-now-inspiration.md](world-now-inspiration.md)、[PRD-Flutter.md](PRD-Flutter.md)、[architecture.md](architecture.md) |
| 已确认 | 离线时令即可；鼓励用户写下心愿 / 未来信；留存 + 传播 + 品牌都要；无焦虑 / 无社交 / 零位置不动摇；世界明信片 = 双锚点 + 短路线每次完成 / 长路线每 2–3 次完成生成 + 地点覆盖整条路线旅途（含沿途地点）+ 矢量纸感 + 竖版主版 + 背面寄语 chips + 世界信箱独立 + 不补发历史路线；探索页 =「远方此刻」（底部悬浮卡，约 6–8 秒轮换；始终显示世界地点，不随选中路线切换）；专注页 =「此刻在路上」（底部 `whisper` 槽，系统按不规则节奏选择，不固定间隔；不必每句用「我」）；「此刻在路上」感受收集到结算「这一路」/ 手账 / 明信片 |

## 1. 目标与非目标

**目标**：把「此刻的远方」做成 FocusTrail 的情感主轴——专注时看见世界此刻在别处发生，结算时得到一张世界明信片，长期能看见「自己的心愿」和「写给未来的自己」。

**非目标**：

- 实时在线数据（极光 Kp、实时天气、在线人数）；
- 社交、排行、评论、好友；
- 第二种货币 / 积分；
- 专注中弹窗 / 推送；
- 复杂项目管理 / 任务系统；
- `web/` 新功能（冻结期只跟随数据）。

## 2. 约束与原则

- **分层**：domain 零 Flutter；feature 之间禁止交叉 import；feature 只通过 `lib/data/providers.dart` 访问数据层；`core/**` 不依赖 domain；`shared/**` 仅依赖允许层（以 `dart run tool/check_layers.dart` 为准）。
- **内容**：中文基线 `assets/data/*.json` + 覆盖层 `assets/data/l10n/{en,ja,zh_Hant}/`；新增内容文件必须登记 `lib/data/content/content_schema.dart`，并跑 `dart run tool/i18n.dart scaffold` / `check-content` / `stamp`。ARB 改动跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`。
- **确定性**：文案由纯函数 + 内容资产生成，无随机、无 LLM、离线可用。
- **无焦虑**：不红字、不「只剩」、不排行、不惩罚；文案用「还有 / 此刻 / 慢慢走」。
- **隐私**：零位置采集；目标 / 未来信只存本地；分享卡默认不出现精确位置。
- **性能**：专注中不新增常驻 Timer；轮换由现有 tick 的 `effectiveSeconds` 分桶派生；尊重减少动效。
- **兼容**：P0 不改数据库；P1 如需 schema v14（当前 v13），必须走备份 + 幂等迁移 + 迁移测试。
- **共享文件**：改 `data/providers.dart`、`domain/models/*`、`lib/l10n/arb/*`、`app/overlay_host.dart` 等前先读 [agent-workflow.md](agent-workflow.md) §2；并行任务不同时改同一共享文件或 golden 基准。

## 3. 批次总览

| 批次 | 内容 | 依赖 | 数据库 | 风险 | 粗估 |
| --- | --- | --- | --- | --- | --- |
| P0-1 | 内容资产 + 领域模型 / 引擎（`world_now` + 第一人称路途感受） | — | 无 | 低 | 2–3 人日 |
| P0-2 | 专注页「此刻在路上」（第一人称） | P0-1 | 无 | 低 | 2–3 人日 |
| P0-3 | 路线完成「世界明信片」（按路线长度分级生成 + 矢量纸感 + 背面寄语 chips） | P0-1 | 无 | 中（海报视觉 / golden） | 3–4 人日 |
| P0-4 | 探索页「远方此刻」 | P0-1 | 无 | 低 | 2–3 人日 |
| P1-1 | 数据层 v14（心愿 / 未来信 / 明信片记录） | — | v13→v14 | 中（迁移 / 备份） | 2–3 人日 |
| P1-2 | 「心愿」（想去的地方 + 想做的事） | P1-1 | 有 | 中 | 3–4 人日 |
| P1-3 | 「写给做到那天的自己」 | P1-1 | 有 | 中 | 2–3 人日 |
| P1-4 | 地球晨昏线（**暂缓**：等参考项目对照后再定方案） | — | 无 | — | 未排期 |
| P1-5 | 内容与微细节（时令志页 / 旅程回响 / 0.25° / 计时环天空 / 自动手记 / 引导页 / 结算「这一路」汇总） | P0-1、P1-1 | 部分 | 中 | 3–5 人日 |
| P1-6（先不做，顺延 P2） | 环境音「远方」通道 | — | 无 | — | 未排期 |
| P1-7 | 世界信箱（独立入口）+ 背面寄语持久化 + 横版 3:2 收藏版 | P0-3、P1-1 | 有 | 中 | 3–4 人日 |
| P1-8（先不做，顺延 P2） | 探索页「远方此刻」增强（地球标记 / 飞向地点）+ 首页小卡 | — | 无 | — | 未排期 |

```mermaid
flowchart LR
  P01[P0-1 内容与引擎] --> P02[P0-2 此刻在路上]
  P01 --> P03[P0-3 世界明信片]
  P01 --> P04[P0-4 探索页远方此刻]
  P11[P1-1 数据层 v14] --> P12[P1-2 心愿]
  P11 --> P13[P1-3 未来信]
  P01 --> P15[P1-5 内容与微细节]
  P11 --> P15
  P03 --> P17[P1-7 世界信箱]
  P11 --> P17
```

## 4. P0 详细计划

### P0-1 内容资产 + 领域模型 / 引擎

**目标**：建立「远方此刻」（探索页 / 明信片）与「此刻在路上」（专注页第一人称）的唯一数据源与纯函数引擎。

**新增 / 改动**：

- `assets/data/world_now.json`（中文基线）：
  - `places[]`：`id`、`name`、`shortLabel`、`countryCode`、`lat`、`lng`、`utcOffsetMinutes`、可选 `dstRule`（月份 / 周 / 星期 / 偏移）、`region`、`scope`（`world` / `route`）、可选 `routeIds[]` / `milestoneIndex` / `landmarkId`（路线沿途地点）、`motifKey`（矢量母题）、`palette`（晨 / 昼 / 暮 / 夜四套色板）。
  - `almanac[]`：`id`、`placeId`、`months`（1–12）、`dayparts`（dawn / day / dusk / night）、`title`、`line`、`kind`（wildlife / vista / phenomenon）、`sourceNote`、可选 `routeIds[]`。
  - `templates`：环境行 / 明信片正面模板（诗性 + 纪实 + 寄语混合；占位符 `{place}`、`{time}`、`{event}`、`{degrees}`、`{minutes}`、`{route}`、`{km}`）。
  - `encouragements[]`：明信片背面的预设寄语（诗性 + 自我鼓励混合；`id`、`text`、`tone`），供点选填入。
  - 地点范围：世界地点（阿拉斯加、南太平洋、北极圈……）+ **整条路线的沿途地点**（里程碑 / 地标 / 途经区域），不只路线终点。
  - 所有事件明确标为「时令」而非「实时」；`sourceNote` 记录口径。
- `assets/data/narrative_segments.json`：首批 10 条有叙事路线的每个叙事段新增 `firstPersonLines[]`（路线专属第一人称路途感受，每段 2–3 条；如「我看见一只小松鼠从石阶边窜过。」「空气很清新，混着竹叶和湿土的味道。」）；其余路线走通用池兜底。
- `assets/data/dayparts.json`：新增 `firstPersonPools[]`（通用第一人称池：雪 / 雨 / 风 / 森林 / 山脊 / 溪流 / 清晨 / 夜晚 / 小动物；`id`、`kind`、`lines[]`），作为路线专属不足时的兜底。
- `lib/domain/models/world_now.dart`：`WorldPlace`、`WorldAlmanacEvent`、`WorldMoment`、`WorldPostcardData`、`WorldNowCatalog`（`fromJson` + fail-fast 校验，风格对齐现有模型）。
- `lib/domain/models/journey_whisper.dart`（或并入 `narrative.dart`）：`JourneyWhisper`（text、place、weather、daypart、segmentIndex）。
- `lib/domain/services/world_now_engine.dart`（纯 Dart，零 Flutter）：
  - `localTimeAt(place, utcNow)`：按 `utcOffsetMinutes` + `dstRule` 计算当地此刻时间；
  - `eventFor(place, month, daypart)`：按月份 + 当地时段选当季事件，稳定排序，无事件返回 `null`；
  - `ambientLine(catalog, now, slot)`：返回 `WorldMoment`（地点 + 当地时刻 + 事件 + 文案）；
  - `exploreMoments(catalog, now)`：探索页用；返回世界地点 3–5 条，不随选中路线切换（路线沿途地点只用于明信片）；
  - `postcardIntervalFor(route)`：按路线长度返回生成间隔（1 / 2 / 3 次完成）；
  - `shouldGeneratePostcard({route, finishedCount})`：`finishedCount` 含本次完成；`finishedCount % interval == 0` 时生成；
  - `postcardFor({completedAt, effectiveSeconds, catalog, route, completionCount})`：返回 `WorldPostcardData`（`earthDegrees = effectiveSeconds / 60 * 0.25`、地点、当地时刻、事件、文案）；地点优先从本次路线的沿途地点里选，再与世界地点轮换；
  - `rotationIndex(now, count)`：确定性轮换（所有界面共用同一索引）。
- `lib/domain/services/journey_whisper_engine.dart`（或并入 `narrative_engine.dart`）：
  - `firstPersonLineFor({routeId, segmentIndex, effectiveSeconds, now, elevationM, month})`：优先路线专属 `firstPersonLines[]`，不足时按天气 / 地形 / 时段 / 季节从 `firstPersonPools[]` 兜底；确定性、不连续重复；无内容时回退现有 `sensoryDetails`。
- `lib/domain/models/catalog.dart`：`TrailCatalog` 增加 `worldNow` 字段（默认空目录），`fromJson` 增加 `worldNowJson` 参数；`NarrativeSegment` 增加 `firstPersonLines`；`DaypartsCatalog` 增加 `firstPersonPools`。
- `lib/data/content/content_schema.dart`：新增 `TranslatableDoc worldNow`（`places` 的 `name` / `shortLabel`，`almanac` 的 `title` / `line` / `sourceNote`，`templates` 的字符串映射，`encouragements` 的 `text`），加入 `docs`；`narrativeSegments` 增加 `firstPersonLines[]`；`dayparts` 增加 `firstPersonPools`（`lines[]`）。
- `lib/data/content/content_overlay.dart`：修复 `[]` 列表字段（如 `weatherPool[]` / `firstPersonLines[]` / `lines[]`）的合并——当前 `_mergeFields` 只处理字符串，列表字段实际未覆盖；补单测。
- `lib/data/repositories/catalog_repository.dart`：加载 `world_now.json` 并传入 `parse`；覆盖层缺失时回退中文基线。
- 覆盖层：`assets/data/l10n/en/world_now.json`、`ja`、`zh_Hant`、`zh_XA`（由 `scaffold` 生成骨架后补翻译）；`narrative_segments.json` / `dayparts.json` 的覆盖层同步补 `firstPersonLines` / `firstPersonPools`；`content_meta.json` 由 `stamp` 更新。
- 测试：`test/domain/world_now_engine_test.dart`（时区、DST 边界、事件选择、无事件兜底、明信片确定性、地球角度、探索页轮换与空态）；`test/domain/journey_whisper_engine_test.dart`（路线专属优先、通用兜底、确定性、不连续重复、无内容回退）；`test/data/catalog_repository_world_now_test.dart`（覆盖层合并 / 回退）；内容校验。

**验收**：

```bash
cd focustrail_flutter
dart run tool/i18n.dart scaffold
dart run tool/i18n.dart check-content
dart run tool/i18n.dart stamp
dart run tool/check_layers.dart
node tool/run_gates.mjs --changed
```

**回滚**：单提交回滚；无数据库改动。

### P0-2 专注页「此刻在路上」（第一人称）

**目标**：专注中安静地显示「我」一路上的经历和感受（看见小松鼠、空气很清新、雪哗啦啦地飘……），不打断心流。

**新增 / 改动**：

- `FocusSessionPresentation` 增加 `journeyWhisper`（`JourneyWhisper?`）：由 `JourneyWhisperEngine.firstPersonLineFor(...)` + 当前进度 / 路段 / 海拔 / 时段 / 月份派生；**由系统按不规则节奏选择**（确定性调度：间隔约 30–180 秒不等，跨段必换；不固定间隔），不新增 Timer，由现有 tick 检查当前槽位；暂停时保留最后一条；不连续重复。
- `FocusSessionScene` 把 `whisper: presentation.journeyWhisper?.text` 传给 `FocusSessionSheet`（当前为 `null`）；顶部 `feeling` 继续显示「天气 · 短地名」，两者不抢位置。
- 样式：单行 / 两行、11–12px、`inkSecondary`、`maxLines: 2` + ellipsis、300ms 淡入淡出；减少动效时即时切换；不可点击、无声音、无输入。
- 语气：写实感官 + 轻诗意；不必每句都用「我」——动作 / 经历可用「我」，感官 / 环境可省略主语；避免「天气非常冷啊」「阳光非常好」这类生硬句式；不用感叹号，不喊口号。
- 收集：把本次出现的 `JourneyWhisper` 记入 `JourneyFeelings` / `JourneyWhisperLog`（更多菜单可看「这一路」）；结算页显示 3–5 条（P1-5）；手账可收录；明信片可选一条。
- i18n：如需要前缀标签（如「此刻在路上」）走 ARB；内容行来自 `narrative_segments.json` / `dayparts.json` 覆盖层。
- 测试：引擎测试（路线专属优先 / 通用兜底 / 确定性 / 不规则调度 / 不连续重复）；widget 测试（渲染 / 轮换 / 省略 / 暂停保持 / 减少动效）；视觉变化时补 golden。

**验收**：`node tool/run_gates.mjs --changed` + 受影响 golden；`tool\use-flutter.cmd run -d chrome` 手动预览。

### P0-3 路线完成「世界明信片」

**目标**：路线完成时，按路线长度分级生成一张可保存 / 可分享的矢量纸感「世界明信片」；地点覆盖整条路线旅途（含沿途地点）。

**生成规则（建议阈值，实现时按路线目录校准）**：

| 路线类型 | 建议判定 | 生成间隔 |
| --- | --- | --- |
| 短路线 | `daysSuggested <= 2` 或 `distanceKm <= 30` | 每次完成 1 张 |
| 中长路线 | `daysSuggested 3–5` 或 `distanceKm 30–100` | 每 2 次完成 1 张 |
| 超长路线 | `daysSuggested >= 6` 或 `distanceKm > 100` | 每 3 次完成 1 张 |

- `finishedCount` = 该路线已完成 trek 数（含本次）；`finishedCount % interval == 0` 时生成。
- 不补发历史路线（开发阶段，无老用户）。
- 地点：优先从本次路线的沿途地点（里程碑 / 地标 / 途经区域）里选，再与世界地点轮换；不只路线终点。

**新增 / 改动**：

- 领域：`WorldPostcardData` 由 `world_now_engine.postcardFor(...)` 生成；使用完成时刻（`completedAt`）、本次 `effectiveSeconds`、路线坐标 / 时区、`completionCount`；`earthDegrees = effectiveSeconds / 60 * 0.25`；`postcardIntervalFor` + `shouldGeneratePostcard` 判定是否生成。
- 文案模板：正面 = 诗性 + 纪实混合（`你专注的 {minutes} 分钟里，地球转过了 {degrees}°。此刻，{place} {time}，{event}。`）；背面 = 用户点选的寄语（`encouragements[]`，诗性 + 自我鼓励混合）。走内容覆盖层 / ARB，不在 domain 写死中文。
- 视觉：**矢量纸感，不用照片**。奶油纸底、邮票齿孔、圆形邮戳、波浪邮戳、`PAR AVION`；主视觉 = 版画 / 木刻感矢量母题 + 当地时刻天空渐变（晨 / 昼 / 暮 / 夜）+ 路线海拔剪影；邮票面值 `0.25°` 或 `1 MIN = 100 M`。每个地点只需 1–2 个矢量母题 + 一套时间色板，不依赖照片数量。
- 版式：主版竖版 3:4（720×960，2x 导出 1440×1920），与现有海报管线一致；P1 再做横版 3:2 收藏 / 打印版。
- 海报：新增 `lib/shared/painting/world_postcard_painter.dart`，提供 `renderWorldPostcardPng(...)`；复用 `PosterActions` 做保存 / 分享；不替换现有分享卡，并列入口。
- 背面一句话：3–4 个预设寄语 chips，点一下自动填入；可「换一批」、可自己改；不写也 OK；P0 不落库（仅本次展示 / 分享），P1 持久化。
- 入口：路线完成结算页增加「世界明信片」按钮，或海报预览内切换「分享卡 / 世界明信片」。
- 测试：纯函数测试（间隔 / 计数 / 沿途地点选择 / 确定性 / 地球角度）；海报渲染测试（非空、720×960）；按钮 / 寄语 chips widget 测试；视觉变化时补 golden（Windows 基准）。

**验收**：`node tool/run_gates.mjs --changed` + golden；`node tool/run_gates.mjs --smoke`；手动预览。

### P0-4 探索页「远方此刻」

**目标**：探索页显示「远方此刻在发生什么」——世界地点 + 当地时刻 + 当季事件；始终显示世界地点，不随选中路线切换。

**新增 / 改动**：

- 新增 `lib/features/explore/ui/widgets/explore_world_now_card.dart`（底部悬浮小卡 / 胶囊，位于底部导航上方 `safeBottom + 84`，不挡地图 / 地球）；一次显示 1 条 `WorldMoment`（地点 · 当地时刻 · 当季事件），点开展开 3–5 条列表（底部 Sheet 或展开卡）。
- 数据：`WorldNowEngine.exploreMoments(catalog, now)`；始终返回世界地点（路线沿途地点只用于 P0-3 明信片）。
- 轮换：约 6–8 秒轮换一条（可调），按 `rotationIndex` 确定性选择；不无限滚动、不推送；展开后暂停轮换。
- 交互：MVP 只展示 + 展开；地球标记 / 飞向地点顺延 P2。
- 空态：`worldNow` 为空时隐藏卡片，不崩溃。
- 测试：widget 测试（渲染 / 展开 / 空态隐藏）；视觉变化时补 golden。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`；手动预览。

## 5. P1 详细计划

### P1-1 数据层 v14（心愿 / 未来信 / 明信片记录）

**目标**：为「心愿」「未来信」「世界信箱」提供本地持久化。

**新增 / 改动**：

- 新表（命名可在实现时微调）：
  - `aspirations`：`id`（TEXT PK）、`kind`（`place` / `event`）、`title`、`placeId`（nullable，关联 `world_now.json` 精选地点；地点型用）、`countryCode`、`lat`、`lng`、`utcOffsetMinutes`（地点型用，nullable）、`note`、`targetDate`（TEXT nullable，`YYYY-MM-DD`）、`targetKm`（REAL nullable，地点型可设「走够 N km 抵达」）、`targetFocusMinutes`（INTEGER nullable，事件型可设「专注够 N 分钟」）、`baselineKm`（REAL，创建时的累计里程快照，进度 = 当前累计 − 基线）、`baselineFocusMinutes`（REAL，创建时的累计专注分钟快照）、`status`（`active` / `achieved`）、`achievedAt`、`photoPath`（nullable）、`createdAt`、`updatedAt`。
  - `future_letters`：`id`（TEXT PK）、`aspirationId`（nullable；null = 写给未来的自己，不挂具体心愿）、`body`、`createdAt`、`deliverAt`（nullable，无归属信可自设投递日期）、`openedAt`（nullable）。
  - `world_postcards`：`id`（TEXT PK）、`routeId`、`trekId`、`completionCount`、`placeId`、`eventId`、`templateId`、`note`（nullable）、`phraseId`（nullable）、`createdAt`、`savedAt`。
- 迁移：`schemaVersion` 13 → 14；沿用 `_tableExists` / `_addColumnIfMissing` 幂等守卫；升级前备份沿用 `openConnection()` 现有逻辑；`app_database.g.dart` 用 `dart run build_runner build --delete-conflicting-outputs` 生成，不手改。
- 仓储：`aspiration_repository.dart`、`future_letter_repository.dart`、`world_postcard_repository.dart`；Provider 加到 `lib/data/providers.dart`（共享文件，按 [agent-workflow.md](agent-workflow.md) §2 串行改）。
- Web：`providers_web` 为内存态，补内存实现或优雅降级；持久化 / 迁移需真机或集成测试验证。
- 文档：更新 [contracts/data-schema.md](contracts/data-schema.md)（表、迁移链、备份）；必要时更新 `lib/data/README.md`。
- 测试：v13→v14 迁移测试；仓储 io / web 双测；备份路径测试。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`；提交前 `--skip-builds`。

### P1-2 「心愿」：想去的地方 + 想做的事

**目标**：把「对未来的期许」变成可见的进度——不只「想去哪里」，也包括「想做成什么」。两类心愿共用一个名册与一张首页卡。

**新增 / 改动**：

- 领域：`aspiration.dart` 模型（`kind`：`place` / `event`）+ `aspiration_engine.dart`（剩余天数、已为它走的 km / 已为它专注的时长、达成判定；文案用「还有 N 天」，不用「只剩」）。
- 进度口径：心愿创建时记录累计里程 / 累计专注分钟作基线（`baselineKm` / `baselineFocusMinutes`），之后的增量都算「为它」；地点型可另设 `targetKm`（走够即抵达）；事件型用期限（`targetDate`）或专注时长目标（`targetFocusMinutes`）。
- 达成：手动「做到了」；或目标日到达 / 里程达标时自动提示确认。地点型达成接世界明信片 / 抵达仪式；事件型 P1 先做「已做到 · {date}」状态与文案，专属完成卡视觉顺延（实现时可复用 P0-3 海报管线）。
- 首页：`home_aspiration_card.dart`，同一张卡随类型变化：地点型 `距离去见你还有 {days} 天 · 已为它走了 {km} km`；事件型 `距离 {title} 还有 {days} 天 · 已为它专注了 {hours}`；无期限时只显示已走 km / 已专注时长；已达成显示 `已做到 · {date}` / `已抵达 · {date}`。
- 覆盖层：`AspirationsOverlay`（列表 / 添加 / 编辑 / 删除 / 标记做到）；地点型从 `world_now.json` 精选地点选，支持自定义名称（P1 不做自定义坐标）；事件型自由文本标题 + 可选期限。
- 覆盖层契约：新增 `AppOverlay` 类型，更新 `app/overlay_host.dart`、`overlay_motion` 映射与 [contracts/overlay.md](contracts/overlay.md)。
- 测试：引擎测试（跨年、闰年、本地日期边界、基线增量、自动达成判定）；widget / 覆盖层流程测试。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`；手动预览。

### P1-3 「写给做到那天的自己」未来信

**目标**：给现在的自己一个理由，给做到那天的自己一个回响。信可以挂在某个心愿上，也可以不挂、只写给未来的自己。

**新增 / 改动**：

- 领域：`future_letter.dart` 模型 + `future_letter_engine.dart`（投递条件：所属心愿达成（手动标记 / 目标日到达 / 里程达标）；无归属信按自设 `deliverAt` 日期解锁；`isDeliverable`）。
- 入口：创建 / 编辑心愿时可选写一句话（上限约 200 字）；出发配置新增可选写入口（挂当前路线对应的目标）；封存态，封存后不可改、可删除。
- 回显：心愿达成时在心愿详情回显「这是你当时写下的」；路线完成结算页新增回显（走对应心愿 / 路线锚点）。
- 与明信片背面寄语的关系：P0 的背面寄语是「点选预设 chips」；未来信是「现在写、做到那天解锁」的长文本，两者并存，是否共用待确认。
- 隐私：只存本地；默认不进入分享海报。
- 测试：投递条件测试（心愿达成 / 日期解锁 / 未到期）；widget 测试；删除 / 重读流程测试。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`。

### P1-4 地球晨昏线（暂缓，未排期）

> 暂缓原因：等参考项目确定后，对照参考项目的实际效果再定实现方案与验收口径；本批不动。

**目标**：在探索地球上看真实的昼夜边界。

**新增 / 改动**：

- 纯函数：`lib/domain/services/solar_terminator.dart`（由 UTC 计算太阳直射点 / 晨昏线，离线可算，不依赖定位权限）。
- 渲染：`lib/features/explore/globe/terminator_layer.dart`（或并入现有 atmosphere / space 层），在 `globe_scene.dart` 装配；尊重减少动效；不改变现有极光 / 大气层视觉主次。
- 测试：已知节气 / 分点数值测试；globe 几何测试；视觉走查（`tool\use-flutter.cmd run -d chrome`）；必要时更新 golden 与 `lib/features/explore/globe/README.md`。

**验收**：globe 相关测试 + golden；`node tool/run_gates.mjs --changed`。

### P1-5 内容与微细节

| 项 | 内容 | 主要落点 |
| --- | --- | --- |
| 世界时令志月度页 | 手账 / 首页的月度世界页，内容来自 `world_now.json` | `features/journal/` 或 `features/home/` |
| 旅程回响 | 完成路线时在旅程报告显示「这段时间世界发生了什么」 | `features/archive/` 旅程报告 |
| 1 分钟 = 100 米 = 地球转 0.25° | 规则页 / 引导页文案 | `features/onboarding/` + ARB |
| 专注页计时区目的地天空 | 按路线目的地当地时刻做极淡昼 / 夜 / 晨昏背景 | `features/focus_session/ui/widgets/focus_session_sheet.dart` |
| 自动手记追加路途感受 | 叙事引擎生成随笔时追加一条本次第一人称路途感受 | `domain/services/narrative_engine.dart` + journal |
| 结算「这一路」感受汇总 | 结算页显示本次专注出现的 3–5 条第一人称感受 | `features/settlement/` + `JourneyWhisperLog` |
| 明信片可选一条路途感受 | 世界明信片正面 / 背面可选一条本次路途感受 | `world_postcard_painter` + `WorldPostcardData` |
| 引导页三格「书桌 → 窗外 → 地球」 | 3 秒动效；减少动效时静态三格 | `features/onboarding/` |

**验收**：逐项 `--changed`；文案改动跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`；视觉改动补 golden；`--smoke`。

### P1-6（先不做，顺延 P2）环境音「远方」通道

- 先按 [audio-sourcing-checklist.md](audio-sourcing-checklist.md) 确认素材与许可；在混音器新增「远方」通道（远海 / 极地风），按路线切换；评估包体与首播延迟。素材未定则顺延 P2。

### P1-7 世界信箱（独立入口）

**目标**：把「抵达明信片」收进一个独立于奇遇图鉴的「世界信箱」，可回看、写寄语、保存 / 分享。

**新增 / 改动**：

- 入口：旅记（手账）/ 首页的「世界信箱」；与手账 / 拾光分开命名与视觉（手账 = 路线上的记录；世界信箱 = 抵达时刻的世界切片）。
- 列表：按日期 / 地点归组；显示首次收到标记；按生成规则展示（短路线每次完成、长路线每 2–3 次完成）；支持筛选（地点 / 季节）。
- 详情：正面 / 背面查看；背面寄语可点选 chips、换一批、自己改；保存 / 分享 / 删除。
- 持久化：`world_postcards` 表（P1-1）；不补发历史路线（开发阶段无老用户），P1 只持久化上线后生成的明信片。
- 收藏反馈：世界地图 / 邮戳收集（温和，不做限时 / 排行）；可选成就（「收到第一张世界明信片」「集齐四季」）。
- 横版 3:2 收藏 / 打印版（P1）。
- 测试：列表 / 详情 / 寄语编辑 / 删除流程；持久化 io / web 双测；视觉变化补 golden。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`；手动预览。

### P1-8（先不做，顺延 P2）探索页「远方此刻」增强 + 首页小卡

- 地球标记 / 脉冲：在探索地球的世界地点与路线沿途地点上显示「此刻」标记；点击飞到对应位置 / 展开卡片；「此刻」图层开关。
- 首页「此刻的世界」小卡（A10）：3 条 `WorldMoment` 轮播；点击跳探索 Tab。
- 尊重减少动效；不改变现有地球视觉主次；性能与 golden 走查。
- 测试：标记投影 / 点击 / 图层开关 widget 测试；视觉变化补 golden。

**验收**：`node tool/run_gates.mjs --changed`；`--smoke`；手动预览。

## 6. 验收与门禁

- **每批内环**：`node tool/run_gates.mjs --fast`；单 feature：`--changed`；日常：`--smoke`；提交前：`--skip-builds`。
- **内容 / i18n**：新增内容文件跑 `dart run tool/i18n.dart scaffold` / `check-content` / `stamp`；ARB 改动跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`。
- **分层**：`dart run tool/check_layers.dart`。
- **文档**：`node tools/check_docs_links.mjs`；P1-1 更新 [contracts/data-schema.md](contracts/data-schema.md)，P1-2 更新 [contracts/overlay.md](contracts/overlay.md)，模块边界变化同步 [architecture.md](architecture.md) 与对应模块 README。
- **Web 数据**：`node tools/check_web_data.mjs`（新增 `world_now.json` 不在现有映射内，确认不破坏校验）。
- **Golden**：Windows 基准；只有确认视觉变更是预期时才更新；失败产物路径见 [testing.md](testing.md)。
- **手动预览**：`tool\use-flutter.cmd run -d chrome` 看视觉；持久化 / 迁移用真机或集成测试（`providers_web` 为内存态）。
- **CI**：PR 跑 analyze / test / golden；Web / Android / iOS 构建只在 push 到 `master` 或手动 `workflow_dispatch` 时跑。

## 7. 风险与回滚

| 风险 | 影响 | 缓解 | 回滚 |
| --- | --- | --- | --- |
| 时区 / DST 不准 | 「此刻」文案失真 | JSON 存 `utcOffsetMinutes` + `dstRule`；单测覆盖 DST 边界；文案标「当地时间」 | 纯函数可独立回退 |
| 内容编辑成本 / 准确性 | 时令文案被质疑 | 每条带 `sourceNote`；明确标「时令」非「实时」；首批先做 8–12 个地点 | 内容资产独立回滚 |
| 海报视觉 / golden 波动 | 基准频繁变动 | 新海报独立文件，不改旧分享卡；golden 单独文件 | revert 对应提交 |
| P1 迁移 | 老用户数据风险 | 备份 + 幂等迁移 + 迁移测试 | 回退版本 + 备份恢复 |
| 共享文件冲突 | 并行阻塞 | 按 [agent-workflow.md](agent-workflow.md) §2 排期；providers / overlay / ARB 串行 | 拆批提交 |
| 过度打扰 / 焦虑 | 违背产品原则 | 只做环境层；文案审查；不红字 / 不排行 | 关掉环境行 / 回退文案 |
| 版权 | 原句商用风险 | 原创文案；不直接照搬原句 | 文案替换 |

## 8. 工作量粗估

- P0 合计约 9–13 人日（P0-1 2–3、P0-2 2–3、P0-3 3–4、P0-4 2–3）。
- P1 合计约 13–19 人日（P1-1 2–3、P1-2 3–4、P1-3 2–3、P1-5 3–5、P1-7 3–4；P1-4 暂缓、P1-6 / P1-8 顺延 P2，均未排期）。
- 估算在 P0-1 完成后按实际内容量与视觉走查轮次再校准。

## 9. 开工前待确认

- 世界时令志首批地点 / 事件清单与文案定稿（世界地点 + 路线沿途地点；建议首批 8–12 个地点 × 每地 2–4 个当季事件）。
- 世界明信片：竖版主版 + 横版 P1 是否 OK；短 / 长路线判定阈值（建议按 `daysSuggested` / `distanceKm` 分档）。
- 世界明信片是替换现有分享卡，还是并列两个入口（建议并列）。
- 世界信箱的入口位置（旅记 / 首页）。
- 心愿事件型的进度基线口径（创建时累计值快照，之后增量归它）与自动达成判定（目标日 / 里程达标）是否 OK。
- 事件型心愿达成后的「完成卡」视觉是否 P1 做（建议先做「已做到」状态与文案，视觉顺延）。
- 目标日是否与现有日程模块打通（建议 P1 先独立，后续再联动）。
- 未来信是否允许修改 / 删除（建议允许删除，封存后不可改）；与明信片背面寄语是否共用。
- 心愿地点是否支持自定义（建议 P1 先做精选地点 + 自定义名称，坐标后续）。
- 首页小卡点击行为（属 P1-8，已顺延 P2，暂不讨论）。
- 是否需要设置项关闭「远方此刻」/「此刻在路上」（建议 P1 随 schema v14 加列，默认开）。
- 探索页「远方此刻」的形态：底部悬浮小卡 / 胶囊（已确认 MVP）、地球地点标记 / 脉冲（P2，已随 P1-8 顺延）、顶部搜索栏下方轮播、独立「此刻」图层。
- 探索页内容（已确认）：始终显示世界地点，不随选中路线切换；路线沿途地点只用于明信片。
- 专注页「此刻在路上」：底部 `whisper` 槽（已确认）、顶部保留「天气 · 短地名」；由系统按不规则节奏选择（已确认，不固定间隔）；具体间隔范围（建议 30–180 秒）待定。
- 第一人称句式：不必每句用「我」，按句式自然选择；避免「天气非常冷啊」「阳光非常好」这类生硬句式。
- 第一人称内容量：路线专属每段 2–3 条 + 通用池 30–40 条，首批 10 条路线（已确认）。
- 收集（已确认）：专注中出现的感受收集到结算「这一路」3–5 条、手账、明信片可选一条。
- 命名：探索页 =「远方此刻」，专注页 =「此刻在路上」（已确认）。

## 10. 落地情况与遗留（2026-12-28）

**已落地**：

- P0-1：`assets/data/world_now.json`（11 个世界地点 + 38 个路线沿途地点、54 条时令事件、31 个模板、8 条鼓励语）、`narrative_segments.json` 首批 10 条路线 `firstPersonLines`、`dayparts.json` 通用池（9 类 × 4 条）、`world_now` / `journey_whisper` 模型与引擎、覆盖层（en / ja / zh_Hant / zh_XA）、内容校验与覆盖层列表合并修复。
- P0-2：专注页底部 `whisper` 槽（`FocusSessionPresentation.journeyWhisper`，不规则间隔 37–150 秒，暂停保留，不连续重复，漫游不显示）；更多菜单可看本次「这一路」。
- P0-3：`world_postcard_painter.dart`（竖版 720×960，横版 960×640）、结算页世界明信片入口、背面寄语 chips / 换一批 / 自定义、保存 / 分享。
- P0-4：探索页 `ExploreWorldNowCard`（底部悬浮卡、约 7 秒轮换、展开 3–5 条、展开暂停、空态隐藏）。
- P1-1：schema v13→v14（`aspirations` / `future_letters` / `world_postcards` 三表 + 4 索引）、仓储与 Web 内存存储、迁移测试、契约与模块 README 同步。
- P1-2：`Aspiration` 模型 / 引擎、`AspirationsOverlay`（地点型 + 事件型、自定义名称、基线增量、自动达成提示）、首页心愿卡。
- P1-3：`FutureLetter` 模型 / 引擎、心愿创建时写信、出发配置写信、结算页回显、心愿达成回显。
- P1-5：首页世界时令志卡、旅程回响、引导页三格与 1 分钟 = 100 米 = 0.25°、专注页计时区目的地天空、结算「这一路」、明信片可选路途感受、叙事引擎 `whisper` 支持。
- P1-7：世界信箱（首页 / 旅记入口、按日期归组、地点 / 季节筛选、首次收到标记、成就行、竖版 / 横版切换、寄语编辑、保存 / 分享 / 删除、持久化）。

**未做 / 顺延**：

- P1-4 地球晨昏线：暂缓，等参考项目对照后再定方案。
- P1-6 环境音「远方」通道、P1-8 探索页增强 + 首页小卡：顺延 P2。
- 事件型心愿完成卡视觉、目标日与日程模块打通：按计划顺延。
- 设置项关闭「远方此刻」/「此刻在路上」：§9 待确认，当前默认常开，未加 schema 列。
- 地点型心愿达成目前为状态 + toast（`aspirationArrivedToast`），未接世界明信片 / 完整抵达仪式。
- 「自动手记追加路途感受」引擎层已支持 `whisper` 参数并有单测；生产结算 `newlyGeneratedJournals` 目前为空（master 既有行为），尚未接线。
- P1-1 备份路径测试未单独补（v13→v14 迁移测试与仓储 io / web 双测已补）。

**验证**：GitHub Actions `Flutter CI`（format / analyze / i18n / layers / 1000 用例 / domain 覆盖率 91.6% ≥ 88.0% / Windows golden）与 `Web CI` 数据契约；本地仅做轻量格式化与 `--fast` 冒烟。
