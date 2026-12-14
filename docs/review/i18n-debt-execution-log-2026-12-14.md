# i18n 遗留项执行记录（W0 / W1 死代码 / W2 地图大区）

| 项 | 内容 |
| --- | --- |
| 依据 | `docs/review/i18n-debt-plan-audit-2026-12-14.md` §6 的修订意见 |
| 代码基线 | `cbf83f0`（`origin/master`）；执行期间工作区另有并行开发中的改动（见 §6） |
| 工具链口径 | **Flutter 3.47.9 / Dart 3.13.7**（本机 `D:/flutter-3.47.9`，与 CI 一致） |
| 日期 | 2026-12-14 |
| 本轮范围 | W0、W1（死代码与基线收缩）、W2（地图大区缺陷）、W3（首页） |
| 未执行 | W4–W6 文案迁移、W7 译文与视觉、W8 CI 门禁 |

## 1. 验证结果（全部在 3.47.9 下实测）

| 命令 | 执行前 | 执行后 |
| --- | --- | --- |
| `flutter analyze` | 31 issues（3.50.2 口径） | **0 issues** |
| `dart format --set-exit-if-changed .` | 83 文件待格式化 | **0 文件**（408 文件一次收口） |
| `flutter test` | 574（3.50.2）/ 569+7 红（3.47.9） | **577 passed** |
| `dart run tool/i18n.dart` | 22 文件 / 355 处 | **18 文件 / 220 处**（-135） |
| `check-content` | ok | ok（3738 值，空值 0） |
| `check_layers` | ok | ok |
| `flutter gen-l10n` 幂等 | HEAD 产物两边都过时 | 连续两次生成一致 |

## 2. SDK 口径：定为 3.47.9（不动 CI）

先做了两边实测，再定：

| | 3.47.9（CI） | 3.50.2（PATH 默认） |
| --- | --- | --- |
| analyze | 0 | 2（`flutter/material` 系 deprecation） |
| test | 569 过 / **7 挂** | 576 全过 |
| golden | 全过 | 全过 |
| format | 83 待格式化 | 84 待格式化 |

结论与依据：

1. 7 条挂全是 `A Timer is still pending`（`schedule_{editor,drag,sheets}_test`）：`ScheduleUndoController`
   的 5 秒撤销条定时器只在 `ref.onDispose` 取消，而 `container.dispose` 挂在 `addTearDown`，
   晚于 `flutter_test` 的“用例体内无 pending timer”断言（3.47.9 断言、3.50.2 放行）。
   这是测试卫生问题，两个版本下都该修。已加 `drainUndoTimers(tester)`（推 5 秒假时钟）到 7 个用例。
2. 不把工具链变更混进 i18n 债务清理：3.50 的代价在 `flutter/material.dart → material_ui`
   迁移（含 `app.dart` 那两个刻意混搭的本地化 delegate），应独立立项。
3. 生成物在两边**各自不同**，只能择一为准；既然 CI 跑 3.47.9 且本机可复现，就以它为准。
   顺带修正审计的一处归因：那份 +5/-2 的差异**不是 3.50 模板造成的**，3.47.9 也能复现，
   根因是 HEAD 里提交的生成物本来就落后于两个 SDK。

## 3. W2 地图大区：从“清理”升级为缺陷修复

原实现用 `route.country`（内容层可翻译字段）作聚合键，en / zh_Hant 下全部失配，
Z0 从 8 个大区胶囊退化成 17 个国家胶囊，marker id 还随 locale 漂移。

- 新增 `lib/domain/models/map_region.dart`：8 个大区的稳定 id + ISO 国家码表，
  沿用 `MapRegionPreset` 的“稳定 id 与展示名分离”模式（domain 不依赖 l10n）。
- `trail_layers.dart`：删除中文 `_regionOf` 表；分组改用 `route.resolvedCountryCode`，
  marker id 变为 `region-<id>`；`TrailMarkerSpec` 增加 `region` 字段，
  未登记国家退化为 `region-<国家码>` 并按内容层国家名展示。
- `trail_map.dart`：`_regionCapsuleLabel` 按 `region` 解析现成的 `mapRegion*` 四个语种键（不新增键）。
- 测试：新增“同一数据在 zh / en / zh_Hant 国名下聚合 id 与条数一致”与
  “catalog 内所有路线都有可解析大区的 countryCode”。

## 4. 清理与删除

| 类别 | 对象 | 说明 |
| --- | --- | --- |
| 死资源 3.7 MB | `assets/scene/{cozyroom,cabin,source}`、`assets/icons/kubai/`、`assets/images/hiker_map_marker.svg`、`assets/mapstyles/{clear_light,clear_dark,osm,topo}.json` | 同步删掉 `pubspec.yaml` 对应的两行声明 |
| 死代码 | `app_select.dart`、`home_actions.dart`、`schedule_small_action.dart`、`overlay_api.dart`、`achievement.dart`、`curated_routes.dart`、`dev/component_gallery_page.dart` | 全仓零 import |
| 无读取方的标题 | `AppOverlay.title` 抽象 getter + 10 个实现 | overlay_controller 清零 |
| 无调用方的 getter | `AmbientSoundTypeWire.isNone` | 删除扩展 |
| 入库垃圾 | `System.Drawing.Drawing2D.GraphicsPath`、`analyze_out.txt`、根目录 3 个 probe 文件 | `.gitignore` 补同类模式 |

未跟踪的 `_arb_delete.txt`、`.trae-html-share-packages/` 只加入 `.gitignore`，**未删除文件**。

## 5. 内容方案：首页 28 条**复用 ARB**

`assets/data/**` 是打进安装包的资产，不是远端配置：迁到 `home_editorial.json`
今天拿不到“不发版改文案”的收益，却要多一条 4 语覆盖层链路、多一个 schema 文档类型与
stamp 依赖，并删掉 140 条已译好的 ARB 条目。因此 W3 只做“const 列表 → `l10n.homeSeason*`”。
若将来要做 CMS / 远端下发，再作为独立项目迁，那时删键成本一样低。

## 6. 发现：执行期间工作区被并行写入

复核过程中发现工作区在两次工具调用之间出现了 100+ 个文件的改动（journal 创作台、
explore 地图卡等），文件 mtime 落在检查进行中。据此：

- 我改动的文件单独 `dart analyze` 均为 0 issue；无关文件的问题不记在本轮账上，也没有回滚别人的改动。
- `route_detail_sheet.dart` 曾因 `_MapCard` 少 `super.key` 导致全仓无法编译；该文件在我复核时
  已被其作者补全，我未再改动它。
- 顺手修掉并行改动带进来的 3 处 `curly_braces`（否则 analyze 不 0）。
- ARB 与 `lib/l10n/generated/**` 是共用文件（并行改动已新增 `exploreUnlockPrice` 等键），
  W3 开始前需要确认那条并行分支已经收工，否则会互相覆盖。

## 7. 教训：`// i18n-ignore` 与 `dart format` 会打架

`tool/i18n.dart` 的行级豁免只认“本行或上一行”。原先写成

```dart
throw ArgumentError.value(achievementId, 'achievementId', '未知成就 ID'); // i18n-ignore
```

这类超长语句一旦被 `dart format` 拆行，注释会落到字面量下方第 3 行，豁免**静默失效**，
门禁报“新增裸中文”。已改为把注释挂在字面量所在行：

```dart
throw ArgumentError.value(
  achievementId,
  'achievementId',
  '未知成就 ID', // i18n-ignore: 内部异常消息
);
```

这个写法 format 稳定。**W3 起新增豁免一律按此写法**，并在 W8 之前全仓扫一遍是否还有
被拆行挤掉的 `i18n-ignore`。

## 8. 与审计清单的偏差

- 清单 #5 `ElevationProfile` widget：**未删除**。它被 `test/golden/visual_baseline_test.dart`
  与 2 张 golden 基线引用，属“产品是否还要海拔剖面 UI”的决策，不是纯清理。
- 清单 #9 mapstyles 四份样式：确认 `tools/stylegen.mjs` / `bake_gomap_styles.js` 只产出不读取，
  因此按“删除”执行。
- 审计 §3.1 把生成物 +5/-2 归因给 3.50 模板：不成立，3.47.9 同样复现（见 §2）。
- `app.dart` 剩余 2 条 `deprecated_member_use` 只出现在 3.50.2；3.47.9 下 analyze 为 0，
  随工具链升级一并处理。

## 9. W3 首页：78 处全量复用，零新增键

`home_view.dart` 的 78 个 token 全部对应现成 `home*` 键（zh 值与硬编码逐字相同），
因此本轮**没有新增任何 ARB 键**，只做接线：

- 三个 `const` 数据表（时令 4 组、心境 4 项、诗句 12 条）改成 `_seasonalPicks(l10n)` /
  `_moods(l10n)` / `_editorialQuotes(l10n)`。
- 诗句洗牌从“洗字符串”改成“洗下标”（`_quoteOrder`），否则 `late final` 会把首次渲染的
  语言版本钉死，切语言不刷新。
- 数字/单位全部走占位符：`homeStreakDays`、`homeGoalMinutes`、`homeScheduleSummary`、
  `homeGoalLeft*`、`homeRouteMeta`、`homeDifficultyShort`、`homePendingFocusMinutes`。
- `_diffBadge` 加 `l10n` 形参（3 个调用点）；其余 widget 在 `build` 里就地取
  `AppLocalizations.of(context)`，不改构造函数。
- 新增 `test/features/home/home_i18n_test.dart`：en 下断言分区标题与今日卡渲染英文 ARB 值、
  且不再出现迁移前的中文原文。
- 基线 298 → **220**（18 文件），`home_view.dart` 清零。

## 10. 下一步（W4 起）

W4 专注页（72）→ W5 结伴（79）→ W6 地图与开发页（约 30，多为 `i18n-ignore`）。按已建立的
“先查现成键 → 就地取 l10n → 只补真缺的键”节奏推进；`trail_map.dart` 按“7 处 A（复用 `map*`）
+ 7 处 D（忽略）”；`partySettle*Failed` 等参数化键复用；`GalleryPermissionDenied` 与 demo 昵称
两处 `i18n-ignore` 下的用户可见中文单独修。

## 11. W4 专注页：78 处清零，零新增键

`focus_session_view.dart`（72）与 `focus_session_controller.dart`（6）全部复用现成键：

- 音频名 9 个走 `focusSessionSound*`：`_soundChannels` 只保留 `channel + icon`，
  展示名由 `_soundChannelLabel(l10n, channel)` 解析（`const` 表里不再放中文）。
- 阶段/模式走 `focusSessionPhase*`、`focusSessionTargetMode`、`focusSessionCountupMode`、
  `focusSessionPomodoroRound`、`focusSessionOvertime`；controller 用
  `_l10n`（`lookupAppLocalizations(ref.read(catalogLocaleProvider))`）解析里程碑 Toast、
  结算失败与默认标签，避免引擎层写死中文。
- 进度条、海拔、倍速语义、暂停遮罩、结束确认、放弃抽屉、队伍条与目标条分别复用
  `focusSessionProgressStats`、`commonElevationMeters`、`focusSessionSpeedSemantics`、
  `focusSessionPaused*`、`focusSessionEnd*`、`focusSessionAbandon*`、`focusSessionParty*`。
- 第 262 行 WebView 回退日志按 D 类行内 ignore（ct 审计 §3.6）。
- 子组件一律在 `build` 里 `AppLocalizations.of(context)`，不改构造函数。
- 基线 220 → **142**；`test/features/focus_session` 18 条通过。

## 12. W5 结伴：79 处清零 + 两处 ignore 下的用户可见中文

- `party_settle_view`（38）、`party_waiting_view`（33）、`party_widgets`（2）、
  `party_poster_painter`（5）、`party_avatar`（1）全部复用 `party*` / `common*` / `poster*`。
- 海报 painter 新增 `PartyPosterCopy` 文案快照（label / meta / progress / footer），
  由 `party_settle_view` 按当前语言解析后传入；painter 不读 Locale，内部 PNG 编码异常
  改为中性英文（调用方用 `partySettlePosterFailed` 展示）。
- **相册权限**：新增 `galleryPermissionDenied` 键；`party_settle_view` 与
  `settlement_view` 的 `{error}` 在 `GalleryPermissionDenied` 时映射为该键，
  en/ja 不再出现「未获得相册保存权限」。
- **demo 昵称**：`kDefaultRobotTeammates` 改为 `defaultRobotTeammates(l10n)`；
  `RobotTeammateSpec` 类型移到 `party_source.dart`（数据源契约），`createRoom` 增加
  可选 `robots` 参数，由 `party_create_sheet` 注入当前语言的机器人池；`partySourceProvider`
  不再依赖具体语言，`LocalPartySource.demo(l10n)` 的队长昵称回落到 `settingsDefaultNickname`。
- 新增 5 个键（1080 × 4 locale + zh_XA）：

| 键 | zh | en | ja | zh_Hant |
| --- | --- | --- | --- | --- |
| `galleryPermissionDenied` | 未获得相册保存权限 | Photo library access was not granted | 写真アルバムへのアクセスが許可されていません | 未取得相簿儲存權限 |
| `partyRobotAlan` | 阿岚 | Alan | アラン | 阿藍 |
| `partyRobotXiaoye` | 小野 | Xiaoye | シャオイエ | 小野 |
| `partyRobotAche` | 阿澈 | Ache | アチェ | 阿澈 |
| `partyWaitingShareReady` | 已生成分享链接 | Share link ready | 共有リンクを作成しました | 已產生分享連結 |

> `partyRobotAlan` 的 zh_Hant 用「阿藍」：TC 字体子集未收录「嵐」，避免缺字（见 §13）。
- 新增 `test/features/party/party_i18n_test.dart`：en 下等待厅与结算页的可见文本无 CJK
  （路线名/里程碑名来自内容层，测试夹具未加载 en 覆盖层，按内容缺口跳过）。
- 基线 142 → **63**；party/settlement/shared 相关测试全过。

## 13. W6 地图与开发页：63 处全部清零

- `trail_map.dart`：7 处 A 复用 `mapZoomIn/Out`、`mapGlobalOverview`、`mapTeammateLabel*`；
  7 处 `debugPrint` 按 D 类忽略。
- `focus_extras.dart`（7）、`focus_terrain_webview_io.dart`（3）全部是仅进调试日志的回退原因，
  按 D 类忽略（`onUnavailable` 唯一消费方是 `focus_session_view` 的 `debugPrint`）。
- `debug_camera_panel.dart`（5）与 `lib/dev/theme_preview_page.dart`（17）、
  `map_style_smoke_page.dart`（7）逐条行前 ignore，并在文件头注明仅开发预览。
- W1 遗留 10 处（catalog 5 / route 1 / app_state_data 1 / plan_reminder 1 /
  notification_service_io 2）同样按 D 类忽略。
- **修正既有失效豁免**：`catalog.dart`、`route.dart` 等原有 `// i18n-ignore` 写在
  `);` 行尾，被 format 拆行后落在字面量下一行而静默失效；统一改成「字面量上一行」写法，
  这类写法 format 后仍稳定（工具认本行与上一行）。
- 基线 63 → **0**（`tool/i18n_baseline.txt` 只剩 3 行注释头）。

## 14. W7 译文、字体与视觉

- 5 个新键当批补齐 en / ja / zh_Hant；`dart run tool/i18n.dart pseudo` 重新生成
  `app_zh_XA.arb`（1080 键），`flutter gen-l10n` 后 `untranslated.json` 仍为 `{}`。
- 字体子集**未重跑**（`build/i18n/fonts-src` 的 91 MB 源字库不在工作区）。改用 fontTools
  直接核对 6 个子集字体的 cmap：新文案字符除 TC 的「嵐」外全部命中；因此 zh_Hant 昵称
  改为「阿藍」，并在 `app_zh.arb` 的 `@partyRobotAlan` 写明原因。若后续要保留「嵐」，
  需补源字库重跑 `tool/fonts/subset_fonts.py`。
- `i18n_overflow_test.dart`（ja/zh × 1.3/2.0）与 `main_flow_i18n_test.dart`（四语言六环节）
  通过；golden 16 张全部通过，无需更新基线（zh 文案逐字未变）。
- 未重建 `route_search_index.json`：本批未改内容层路线名/译名。

## 15. W8 基线与 CI

- 基线已清零：`dart run tool/i18n.dart` 输出 `ok: 无新增裸中文字面量`。
- `flutter gen-l10n` 幂等：连续两次生成的 4 个 `lib/l10n/generated/*.dart` 哈希一致。
- CI 门禁：已在 `analyze-and-test` 作业的 `Analyze` 与 `Layer boundaries` 之间接入三步
  （`dart run tool/i18n.dart`、`dart run tool/i18n.dart check-content`、
  `flutter gen-l10n` + `git diff --exit-code -- lib/l10n/generated`），**未改** Flutter 版本、
  测试与构建步骤；`golden-regression` 作业不重复 gen-l10n diff（避免 Windows golden 重生成干扰）。
- 该幂等步骤要求 **ARB 与 `lib/l10n/generated/**` 同提交**；只改 ARB 不重新生成会在 CI 直接红。
  本地等价验证：连续两次 gen-l10n 后 `git diff --numstat -- lib/l10n/generated` 完全不变。
- 收尾门禁（3.47.9）：analyze 0、format 0 变更、test 579 全过、i18n/check-content/check_layers ok。

## 16. 未引用 ARB 键：226 → 0（白名单 1）

W3–W6 接线后重扫（`lib/**` + `test/**` 标识符匹配，排除 `generated`），未引用键从审计时的
226 降到 21。逐个判定后删除 20 个，ARB 从 1080 → **1060 键 × 5 文件**：

- `notificationFocusTargetTitle`、`notificationPlanReminderTitle/…Untitled`、
  `notificationPlanReminderBody/…Untitled`：提醒已统一走 `planReminderTitle` / `planReminderBody`。
- `homeNextSchedule`、`homeDepart`、`homeOrphanSnapshotTitle/Body/Discard`：首页改版后无入口。
- `storyComingSoonHint`、`posterPartyFailed`、`posterPostcardCollector`、
  `partyWaitingExpired`、`partyWaitingShareGenerated`：功能/文案已被新键取代
  （`partyWaitingShareReady`、`partySettlePosterFailed`）。
- `commonPleaseSelect`、`commonExpand`、`commonDeleteFailed`、`focusSessionsToday`、
  `focusSessionMomentSummary`：零引用。
- **白名单保留 `appName`**：品牌名，供原生/商店/包名场景使用，不参与 UI 渲染。
  白名单只有这一条，记录在本节（暂未工具化，避免为一个键新增门禁脚本）。

删除后 `pseudo` 重生成 `zh_XA`（1060）、`gen-l10n` 重生成、`untranslated.json` 仍为 `{}`；
五语言键集合各 1060 且完全一致。

## 17. 字体子集：本轮不需要重跑

W7 的规则是「新增字符必须进入子集」。本批新增文案的全部字符（含 zh_Hant「阿藍」）经
fontTools 核对 6 个子集字体的 cmap **全部命中**，因此没有新增字符需要入子集，重跑子集脚本
不会改变产物。唯一被规避的是「嵐」（TC 子集未收录），zh_Hant 昵称改用「阿藍」并在
`@partyRobotAlan` 注明。若产品坚持「阿嵐」，需补 `build/i18n/fonts-src` 源字库后重跑。
