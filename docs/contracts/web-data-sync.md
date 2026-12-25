# 契约：Flutter ↔ web 数据同步

> 基线：`1a341fa`（2026-12-25）。源码真源：`focustrail_flutter/assets/data/**`（唯一真源）、`web/scripts/sync-data.mjs`、`web/lib/data/**`。
> 相关：[architecture.md](../architecture.md) §5–§6、[ADR-0003](../decisions/0003-web-frozen-data-only.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §18.5 / §6 P0-2 / P1-6。

## 1. 当前实测映射

| Flutter `assets/data/` | web `lib/data/` | 同步脚本 | 当前状态（2026-12-25 实测） |
|---|---|---|---|
| `routes.json`（36 条） | `routes.json`（36 条） | 复制 + 校验 | **DIFF**：10 条路线字段不同（`milestones` 10 条、`intro` 1 条；web 文案较旧，如 `note` 带海拔前缀、`kula-kangri` intro 不同） |
| `trail_landmarks.json`（21 地标 / 6 预设 / 37 短地名） | `trail_landmarks.json`（21 / 6 / 10） | 复制 + 校验 | **DIFF**：`landmarks`、`regionPresets` 一致；`routeShortPlaceLabels` 37 vs 10，web 缺 27 条 |
| `narrative_segments.json` | `narrative_segments.json` | 复制 | 一致 |
| （无同名文件） | `achievements.json` | 列表中有，源缺失时 skip | web-only；无代码引用（仅 `sync-data.mjs` 列表） |
| （无同名文件） | `encounters.json` | 列表中有，源缺失时 skip | web-only；无代码引用（仅 `sync-data.mjs` 列表） |
| （无同名文件） | `planet-tiles.json` | 不在同步列表 | web-only；仍被 `web/lib/map-style.ts`、`gen-assets.mjs`、`gen-explore-prototype.mjs` 引用，**保留并纳入契约** |
| `content_meta.json`、`dayparts.json`、`focus_tags.json`、`narrative_generic.json`、`route_search_index.json`、`l10n/<locale>/` | — | 不同步 | Flutter 专用 |

- 同步脚本：`web/scripts/sync-data.mjs` 复制 5 个文件（`routes`、`trail_landmarks`、`achievements`、`encounters`、`narrative_segments`），并校验 routes 非空/id 唯一/坐标/里程碑升序/终点匹配/封面，landmarks 引用路线/坐标/预设结构。
- 触发：`web/package.json` 的 `prebuild` 依次跑 `sync-data`、`gen-assets`、`gen-fonts`、`gen-og`、`copy-worker`、`copy-audio`；无 CI 校验。
- 结论：`web/lib/data` 入库但已漂移；`achievements.json` / `encounters.json` 可清理；`planet-tiles.json` 保留。

## 2. 变更规则

1. **唯一真源**：只改 `focustrail_flutter/assets/data/**`；`web/lib/data/**` 由 `sync-data.mjs` 生成，不手工编辑。
2. 改数据后必须跑 `node web/scripts/sync-data.mjs`，把同步结果与源数据同提交；CI 用 `git diff --exit-code -- web/lib/data` 校验。
3. 新增/删除同步文件：同步更新 `sync-data.mjs` 列表、本契约、`web` 引用检查；删除前先确认无代码引用。
4. `planet-tiles.json` 属于 web 专用资产，保留在 `web/lib/data/` 并纳入契约；不要求 Flutter 侧同名文件。
5. 冻结期只做数据同步与构建修复，不新增 web 功能（ADR-0003）。
6. 内容字段/覆盖层规则见 [data-schema.md](data-schema.md)；Flutter 侧 `CatalogRepository.validateOrThrow()` 是内容校验真源。

## 3. CI 校验方案（B2 落地）

1. 新增 `web-ci.yml`（或并入现有 workflow）：
   - `cd web && npm ci`
   - `npx tsc --noEmit`
   - `npm run build`
   - `node scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`
2. 新增 `tools/check_web_data.mjs`（建议）：对比 Flutter `assets/data` 与 `web/lib/data` 的 routes/landmarks/narrative，输出差异摘要；CI 运行。
3. 先修漂移（B2）：以 Flutter 真源重新同步 `routes.json` / `trail_landmarks.json`；确认 `achievements.json` / `encounters.json` 无引用后删除；保留 `planet-tiles.json`。
4. 触发路径：`web/**`、`focustrail_flutter/assets/data/**`、`tools/check_web_data.mjs`、workflow 自身。

## 4. 验证方式

```bash
# 在仓库根
node web/scripts/sync-data.mjs
git diff --exit-code -- web/lib/data

cd web
npm ci
npx tsc --noEmit
npm run build
```

- 当前基线：`sync-data.mjs` 会覆盖 `routes.json` / `trail_landmarks.json` 并产生 diff（因漂移）；B2 修复后应无 diff。
- Flutter 侧内容契约：`cd focustrail_flutter && flutter test test/data/catalog_test.dart test/data/content_overlay_test.dart`。
