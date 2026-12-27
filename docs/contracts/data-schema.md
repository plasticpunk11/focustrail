# 契约：数据模型与持久化（drift v14 / 内容 JSON / web localStorage）

> 基线：`1a341fa`（2026-12-25）；2026-12-27 增补 `roam_sessions`（M3，v13）；2026-12-28 增补 `aspirations` / `future_letters` / `world_postcards`（此刻的远方 P1，v14）。源码真源：`focustrail_flutter/lib/data/database/app_database.dart`、`lib/data/database/tables/*.dart`、`lib/data/content/content_schema.dart`、`web/lib/focus-store.ts`、`web/lib/analytics.ts`。
> 相关：[architecture.md](../architecture.md) §6、[data/README.md](../../focustrail_flutter/lib/data/README.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §17。

## 1. drift schema v14（16 张表）

| 表 | 主键 | 关键列 | 用途 |
|---|---|---|---|
| `app_settings` | `id`（单行=1） | theme、mapStyle、convertRate、dailyGoalMinutes、graceSeconds、lockScreenCountsAsDistraction、focusModeSync、scheduleEnabled、animationQuality、nickname、cloudSyncedEmail、lastSyncedAt、screenAlwaysOn、locale | 用户设置 |
| `app_state` | `id`（单行=1） | hasSeenOnboarding、isPro、streakDays、lastActiveDate、lastTagId、lastTimerMode、activeFocusSnapshot(JSON)、planStartedJson、seededAt | 应用级状态与专注快照 |
| `focus_sessions` | `id` | trekId、routeId、startedAt、endedAt、effectiveSeconds、metersEarned、pauseSeconds、distractSeconds、distractCount、convertRate、tagId、planOccurrenceId、timerMode、plannedSeconds | 专注会话记录 |
| `focus_tags` | `id` | name、iconKey、colorKey、isCustom、sortOrder、archivedAt | 专注标签 |
| `journal_claimed_achievements` | `achievementId` | claimedAtMs | 手账成就领取 |
| `journal_creative_stats` | `id`（单行） | remixCount、usedTemplateIdsJson、strokeCountTotal、stickerAddCount、frameChangeCount、exportCount | 创作统计 |
| `journal_draft` | `id` | editingPageId、isDirty、tripId、tripSnapshotJson、templateId、styleVariant、paperStyle、fontStyle、elementsJson、strokesJson、savedAtMs | 手账草稿 |
| `journal_pages` | `id` | tripId、tripTitle、location、dateLabel、templateId、styleVariant、tripSnapshotJson、paperStyle、fontStyle、elementsJson、strokesJson、savedAtMs、updatedAtMs | 手账成品页 |
| `plan_items` | `id` | title、notes、tagId、startDate、startMinute、durationMinutes、repeatFrequency、repeatWeekdays、endDate、reminderMinutesBefore、enabled、createdAt | 日程项/重复规则 |
| `plan_occurrence_overrides` | `itemId + originalDate` | scheduledDate、startMinute、durationMinutes、title、tagId、reminderMinutesBefore、skippedAt、completionOverride、completionChangedAt、deletedAt、updatedAt | 单次覆盖/跳过/完成 |
| `roam_sessions` | `id` | routeId、placeId、seed、graphVersion、algorithmVersion、startedAt、endedAt、distanceM、effectiveSeconds、durationMinutes、timerMode、encountersJson、journalPageId、trekId、sessionId、routeSnapshotJson、createdAt | 漫游会话记录（M3 落库；M4 结算/手账/统计消费） |
| `treks` | `id` | routeId、status、walkedMeters、focusSecondsTotal、distractionCount、abandonCount、startedAt、updatedAt、finishedAt、hitMilestoneIndices | 旅程进度 |
| `unlocked_routes` | `routeId` | — | 已解锁路线（IAP demo 也写这里） |
| `aspirations` | `id` | kind、title、placeId、countryCode、lat、lng、utcOffsetMinutes、note、targetDate、targetKm、targetFocusMinutes、baselineKm、baselineFocusMinutes、status、achievedAt、photoPath、createdAt、updatedAt | 心愿（想去的地方 / 想做的事，此刻的远方 P1） |
| `future_letters` | `id` | aspirationId、routeId、body、createdAt、deliverAt、openedAt | 未来信（写给做到那天的自己） |
| `world_postcards` | `id` | routeId、trekId、completionCount、placeId、eventId、templateId、note、phraseId、effectiveSeconds、frontText、createdAt、savedAt | 已生成的世界明信片记录（世界信箱） |

- 索引（13 个）：`idx_focus_sessions_ended_at`、`idx_focus_sessions_route_id`、`idx_focus_sessions_tag_id`、`idx_treks_route_id`、`idx_treks_status`、`idx_journal_pages_trip_id`、`idx_plan_items_tag_id`、`idx_plan_overrides_item_id`、`idx_roam_sessions_route_id`、`idx_aspirations_status`、`idx_future_letters_aspiration_id`、`idx_world_postcards_route_id`、`idx_world_postcards_created_at`。
- 无 `references()` / 外键；引用完整性由 store/repository 保证。
- `contentTableNames`（可清空/重建白名单，13 张）：`treks`、`focus_sessions`、`focus_tags`、`plan_items`、`plan_occurrence_overrides`、`journal_pages`、`journal_draft`、`journal_claimed_achievements`、`journal_creative_stats`、`roam_sessions`、`aspirations`、`future_letters`、`world_postcards`；刻意排除 `app_state`、`app_settings`、`unlocked_routes`。
- 单行表由 `ensureSingletonRows()` 幂等保证（显式 `id=1`）。

## 2. 迁移链与备份

- 迁移链：v1→v14；全部走 `_addColumnIfMissing` / `_tableExists` 守卫，可重复执行。
- v7：丢弃旧课表前把 `plan_blocks` / `plan_occurrence_overrides` 整表留档到 `*_pre_v7_backup`。
- v10：`app_state.seeded_at` 安装级首启标记；老库升级补写，避免被当成新安装再次铺底；补建 3 个索引。
- v11：DROP 旧收集品/奇遇/纪念品/山行日记/Cozy 表，新建手账四表；兼容 v11 开发期旧中间版本，幂等补列/补表。
- v12：补齐查询索引（`journal_pages(trip_id)`、`treks(route_id/status)`、`focus_sessions(route_id/tag_id)`）；`beforeOpen` 执行 `PRAGMA quick_check` 并记录异常（不阻塞启动）。
- v13：新建 `roam_sessions` 表与 `idx_roam_sessions_route_id` 索引（`_tableExists` 守卫 + 幂等补索引），保留既有数据。
- v14：新建 `aspirations` / `future_letters` / `world_postcards` 三表与 4 个索引（`_tableExists` 守卫 + 幂等补索引），保留既有数据。
- 升级前备份：`openConnection()` 打开前若 `focustrail.schema` 标记与当前版本不同，复制 `focustrail.sqlite` 为 `focustrail.v{from}.bak`（未知版本用 `unknown`），只保留最近 2 份；备份失败不阻塞启动。
- `PRAGMA quick_check`：已接入 `beforeOpen`（失败写 `focustrail.db` 日志）并提供 `AppDatabase.quickCheck()` 供测试/诊断。
- DB 加密评估（P2-12）：未引入 SQLCipher（需替换原生 sqlite 依赖、管理密钥与迁移旧库，收益仅限本地物理访问场景）；当前依赖 OS 应用沙盒 + 升级前备份；若后续需要加密，按「SQLCipher + 平台密钥链 + 一次性迁移」单独立项。

## 3. 内容 JSON（`assets/data/`）

| 文件 | 内容 | 说明 |
|---|---|---|
| `routes.json` | 36 条路线 | 基线中文；结构字段不进覆盖层 |
| `trail_landmarks.json` | 21 个地标、6 个区域预设、37 条短地名 | 覆盖层可翻 `routeShortPlaceLabels` 值 |
| `narrative_segments.json` | 路线叙事段 | 按 routeId 分桶、段按下标对齐；首批 10 条路线每段含 2 条 `firstPersonLines` |
| `narrative_generic.json` | 通用拾光模板 | 无叙事路线占位 |
| `focus_tags.json` | 内置标签 | 名称仅作 DB 历史兜底 |
| `dayparts.json` | 时段文案 | 含 `firstPersonPools`（此刻在路上第一人称池，每池 4 条） |
| `world_now.json` | 世界此刻（11 个世界地点 + 38 个路线沿途地点、54 条时令事件、明信片模板、8 条鼓励语） | 覆盖层可翻文案字段；结构字段不进覆盖层 |
| `route_search_index.json` | 跨语言搜索索引 | 由 `tool/i18n.dart` 生成，不影响 `contentVersion` |
| `content_meta.json` | `contentVersion` | 缺失时回退快照 |
| `l10n/<locale>/` | 覆盖层 | `en` / `ja` / `zh_Hant`（另有 `zh_XA` 伪语言）；中文不建目录 |
| `roam/places.json` | 漫游策展地点（首批巴黎/京都/鼓浪屿） | 只读资产，不进 `content_schema` 覆盖层；`RoamRepository` 加载并校验 |
| `roam/graphs/<placeId>.json` | 每个地点的紧凑步行图（节点/边/POI/起点锚点） | 与 `places.json` 的 `graphAsset` 一一对应；`RoamCatalog.validateOrThrow()` fail-fast |
| `roam/build_manifest.json` | 烘焙清单 | 构建期产物，运行期不读取 |

- 唯一契约：`lib/data/content/content_schema.dart`（可翻译字段路径 + 合并对齐方式）；`CatalogRepository` 启动期 `validateOrThrow()` fail-fast；覆盖层空串/缺失回退基线。
- 结构字段（`id` / `countryCode` / `terrain` / `themeCodes` / `regionParts` 等）不进覆盖层。
- 漫游资产（M1 烘焙、M2 接入）：`RoamRepository` 只读加载 `assets/data/roam/places.json` 与各 `graphAsset` 并缓存；校验规则见 `lib/domain/models/roam_catalog.dart`（id 唯一、坐标/bbox、锚点、图节点/边/几何连续、POI 吸附 ≤35 m、连通性、精选路线 `atM` 严格递增且在里程内）；地点文案走 ARB（`shared/l10n/roam_place_copy.dart`），未知地点回退 JSON 字段。

## 4. web localStorage（Next.js 上线网页版，7 个 key）

| key | 位置 | 用途 |
|---|---|---|
| `ft.attribution.v1` | `web/lib/analytics.ts` | 归因信息 |
| `ft.completedRoutes.v1` | `web/lib/client-data.ts`、`web/lib/focus-store.ts` | 已完成路线 |
| `ft.focusDraft.v1` | `web/lib/focus-store.ts` | 专注草稿 |
| `ft.focusHistory.v1` | `web/lib/focus-store.ts` | 专注历史 |
| `ft.focusResult.v1` | `web/lib/focus-store.ts` | 专注结果 |
| `ft.routeProgress.v1` | `web/lib/focus-store.ts` | 路线进度 |
| `ft.totalMeters.v1` | `web/lib/focus-store.ts` | 累计里程 |

- 注意：这是根 `web/`（Next.js）的 localStorage；Flutter Web 预览的 `providers_web` 是**内存态、不持久化**，不使用这些 key。

## 5. 变更规则

1. 改 schema：递增 `schemaVersion`，补幂等迁移分支与 `test/data/database_test.dart` 迁移用例；同步更新本文件与 `lib/data/README.md`；不手工编辑 `app_database.g.dart`（跑 build_runner）。
2. 新增表：默认不在 `contentTableNames`（白名单），除非明确是内容表；权益/设置/已购路线不得进入清空白名单。
3. 改内容 JSON：同步 `content_schema.dart`、覆盖层（`assets/data/l10n/<locale>/`）、`tool/i18n.dart check-content`、`test/data/catalog_test.dart` / `content_overlay_test.dart`；改完跑 `dart run tool/i18n.dart` 与 `check-content`。
4. 改 web localStorage key：同步 `web/lib/*`、隐私政策文案、本文件；冻结期只做必要修复。
5. 迁移失败/备份策略变更需更新本文件与回滚 runbook（B9a）。

## 6. 验证方式

```bash
cd focustrail_flutter
flutter test test/data
flutter test --exclude-tags golden
dart run tool/i18n.dart check-content
dart run tool/check_layers.dart
flutter analyze
```

- 迁移：`test/data/database_test.dart`（v1→v2、v3→v7、v6→v7、v9→v10、v10→v11、v11→v12、v12→v13、v13→v14 等）；新表仓储 CRUD 见 `test/data/world_now_repositories_test.dart`。
- 内容：`test/data/catalog_test.dart`（4 locale 全量 + `validateOrThrow`）、`test/data/content_overlay_test.dart`。
- Web 数据同步：见 [web-data-sync.md](web-data-sync.md)。
