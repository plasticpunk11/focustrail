# 阶段三：优先级规划与可独立验证批次（2026-12）

> 基线：`1a341fa`（2026-12-25）。依据：[architecture-audit-2026-12.md](architecture-audit-2026-12.md) §6 / §7 / §10 / §11 / §26、[architecture.md](architecture.md)、[testing.md](testing.md)、[agent-workflow.md](agent-workflow.md)。
> 本文只做排期，不执行阶段四改动。每批 = 一个可独立提交/回滚的 PR；批次内可再拆小提交，但验收与回滚以批为单位。

## 0. 假设与约定

### 0.1 待产品决策（不阻塞，按假设排期）

| 待确认 | 当前假设 | 若变化 |
|---|---|---|
| 上架时间表 | 默认 **> 2 个月**，B9 按 P1 排期 | 若 1–2 个月内提交商店：B9 升 **P0**，在 B1/B2 后与 B3/B4 并行，B9a/B9b/B9d 走关键路径 |
| 自定义路线 / route_proxy 排期 | 默认 **近期不排期**；B10a 立即止损，B10b 延后 | 若近期要做：B10b 提前，先加固 + 自定义域名 + 接线，再恢复开关 |
| route_proxy 止损方式 | 推荐 A：`FEATURE_ENABLED="false"`（可逆） | 若确认长期不做：可选 B `wrangler delete` 下线 Worker |
| IAP 策略 | 待产品确认：接真实 `in_app_purchase` 或明确免费策略 | 免费策略则 B9d 缩为文案/入口清理（约 0.5 天） |
| 覆盖率初始阈值 | domain floor 88.0%（基线 88.6%），diff coverage 先告警 | B5b 按实测确认；只升不降 |

### 0.2 验收命令约定

- 未注明时，Flutter 命令在 `focustrail_flutter/` 下执行；web/server/tools 命令在仓库根或对应子目录执行。
- 常用命令：
  - `dart run tool/check_layers.dart`
  - `flutter analyze`
  - `dart format --output=none --set-exit-if-changed lib test tool`
  - `flutter test --exclude-tags golden`（全量非 Golden）
  - `flutter test --tags golden`（Windows 参考环境）
  - `node tool/run_gates.mjs --skip-builds`（全量测试 + golden，不构建）
  - `node tool/run_gates.mjs`（发布前全量，含 Web/APK 构建）
  - `cd web && npm ci && npx tsc --noEmit && npm run build`
  - `node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`
  - `cd server/route_proxy && npx tsc --noEmit`
  - `node --check tools/*.mjs`
- 代码批次提交前至少跑：`check_layers` + `analyze` + `format` + 相关测试 + 全量非 Golden；涉及 UI/视觉/地图/主题的批次加 Golden；涉及构建/发布/CI 的批次加对应构建/CI 验证。
- 纯文档/CI/部署批次（B1、B2、B10a 等）跑对应验证（链接检查、CI、curl/部署检查），不强制跑 Flutter 全量；若同时改了 Flutter 文件则按代码批次执行。

### 0.3 回滚约定

- 代码/文档/测试/CI：`git revert <batch-commit>`（批次内多提交则按逆序 revert）。
- 数据/迁移：回滚代码后，用升级前自动备份 `focustrail.v{from}.bak` 恢复（见 [contracts/data-schema.md](contracts/data-schema.md) §2）；不删除用户数据。
- 配置/部署：route_proxy 恢复 `FEATURE_ENABLED=true` 并重新部署上一版本；web 重新部署上一版本；CI 回滚 workflow 文件。
- 签名/密钥：回滚配置；若密钥泄露，轮换 CI Secret / keystore，不把密钥写回仓库。

## 1. 批次总览

| 批次 | 目标 | 审计 ID | 前置依赖 | 预估工作量 | 风险 | 并行性 |
|---|---|---|---|---|---|---|
| B1 | 文档/索引/过期修正收口 + 链接检查 | P0-1 | 阶段二文档 | 0.25–0.5 天 | 无 | 与 B2/B10a 并行 |
| B2 | CI 补齐 web/server/tools + 跨端数据契约 + 修数据漂移 | P0-2 / P1-6 | B1（文档口径） | 0.5–1 天 | 低 | 与 B1/B10a 并行 |
| B3 | data 循环拆 `providers_platform.dart` + `main.dart` 收敛 | P1-2 / P1-4 | B2（CI 安全网） | 0.5–1 天 | 低–中 | 与 B4/B5a 并行 |
| B4 | `core ↔ domain` 按层搬迁（B4.1–B4.6） | P1-1 | B2 | 1–2 天 | 中 | 子批串行；可与 B3/B5a/B6/B7 并行 |
| B5 | 测试分层（manual tag / 覆盖率 ratchet / integration 冒烟） | P1-5 | B2、B4（B5b） | 1–2 天 | 低–中 | B5a 可早并行；B5b 在 B4 后 |
| B6 | 数据一致性（快照吞错 / 事务） | P1-10 | B2 | 0.5–1 天 | 中 | 与 B7/B8 并行（不同文件） |
| B7 | 性能热点（home 3.6s 整页重建） | P1-11 | B2 | 0.5 天 | 低–中 | 与 B6/B8 并行 |
| B8 | 热点拆分（B8a–B8h，含 1,140 行函数） | P1-3 | B4（import 稳定） | 3–5 天 | 中–高 | 子批串行（golden 共享）；可与 B6/B7 并行 |
| B9 | 发布就绪度 + 合规包（B9a–B9d） | P1-9 | B3/B4（B9c）；产品决策（B9d） | 2–4 天（不含审核） | 中–高 | 与 B10/B11 并行；CI 文件需协调 |
| B10 | route_proxy 止损/加固 + tools/docs 卫生（B10a–B10c） | P1-7 / P1-8 | B2（tools CI）；产品决策（B10b） | 1–1.5 天 | 低–中 | B10a 可立即；B10b 待排期；B10c 可并行 |
| B11 | P2/P3（README/跨平台/CI 效率/web 加固/数据层/资产/UI 拆分） | P2/P3 | B8/B9/B10 | 3–5 天 | 低–中 | 子批可并行（按目录） |

> 工作量均为**预估**，不是实测；风险按「对现有行为/数据/发布的影响」评估。

## 2. 串行与并行关系

```mermaid
flowchart LR
  B1[B1 文档收口] --> B2[B2 CI + 数据契约]
  B2 --> B3[B3 data 循环 + main]
  B2 --> B4[B4 core↔domain]
  B2 --> B5a[B5a manual tag]
  B3 --> B5d[B5d integration 冒烟]
  B4 --> B5b[B5b 覆盖率 ratchet]
  B4 --> B8[B8 热点拆分 串行]
  B3 --> B9c[B9c 错误边界]
  B4 --> B9c
  B2 --> B6[B6 数据一致性]
  B2 --> B7[B7 home 性能]
  B1 --> B9a[B9a 合规资产]
  B9a --> B9b[B9b release 签名]
  B9a --> B9d[B9d IAP]
  B10a[B10a route_proxy 止损] --> B10b[B10b 加固]
  B2 --> B10c[B10c tools/docs 卫生]
  B8 --> B11[B11 P2/P3]
  B9 --> B11
  B10 --> B11
```

- **必须串行**：
  - B4.1 → B4.2 → B4.3 → B4.4 → B4.5 → B4.6（同一 import 图，逐文件小步）。
  - B8a → B8b → B8c → B8d → B8e → B8f → B8g → B8h（golden 基准共享，一次只允许一个子批更新 golden）。
  - B9a → B9b；B3/B4 → B9c；B2 → B11c；B8 → B11f（避免同文件冲突）。
  - B10a → B10b（先止损，排期确认后再加固）。
- **可并行**：
  - 首批：B1、B2、B10a（文件集不相交）。
  - 第二批：B3、B4、B5a、B9a（若上架临近）、B10c（按目录分工；B4 与 B8 不要同时改 feature import）。
  - 第三批：B5b、B5d、B6、B7、B9b、B9c、B10b、B11a/B11b/B11d（注意 CI workflow 与 golden 的共享文件协调）。
  - B8 子批可与 B6/B7/B9/B10/B11 并行，但 **golden 更新必须排队**；合并时先合并非 golden 批次，再合 golden 批次。
- **共享文件冲突提示**：`main.dart`（B3/B9c）、`app/`（B4/B9c）、`.github/workflows/*`（B2/B9b/B10b/B11b）、`web/lib/data/*`（B2/B11c）、`features/focus_session/*`（B6/B8c）、`features/journal/*`（B8b/B11f）。冲突时按「先基础搬迁（B4）→ 再功能拆分（B8）→ 再 P2（B11）」顺序合并。

## 3. 批次详情

### B1 文档/索引/过期修正收口（P0-1）

- **目标**：把阶段二产出的文档地图、架构、ADR、契约、测试、Agent 规范、执行计划合并入库；修正剩余过期引用；加一个文档相对链接检查脚本，防止断链。
- **对应审计 ID**：P0-1；§6 P0-1；§8.2 #2。
- **改动范围/文件**：
  - `docs/README.md`、`docs/architecture.md`、`docs/decisions/**`、`docs/contracts/**`、`docs/testing.md`、`docs/agent-workflow.md`、`docs/execution-plan-phase3.md`。
  - `AGENTS.md`、`focustrail_flutter/README.md`、`focustrail_flutter/lib/**/README.md`（含新增 journal/party/app/dev/features/globe、shared/map 6 part）。
  - `docs/启动指令.md`、`docs/review/code-review.md`（历史快照标注）。
  - 新增 `tools/check_docs_links.mjs`（扫描现行 `docs/**/*.md`、`AGENTS.md`、`**/README.md` 的相对链接，忽略外链/锚点/代码块；历史文档（`docs/README.md` §3/§4 标注）或已知断链走 allowlist，新文档必须 0 断链）。
- **前置依赖**：阶段二文档已产出（本工作区）。
- **验收命令**：
  ```bash
  git status --short   # 只应出现 docs/**、AGENTS.md、**/README.md、tools/check_docs_links.mjs
  git diff --check
  node tools/check_docs_links.mjs
  grep -rn "focus_map.html\|src/components\|D:\\\\Download" docs/architecture.md docs/README.md focustrail_flutter/README.md focustrail_flutter/lib/features/explore/README.md
  ```
  - 最后一条应无输出（历史文档中的旧引用保留，不在此列）。
- **回滚方式**：`git revert <B1-commit>`；纯文档/脚本，无数据影响。
- **预估工作量**：0.25–0.5 天（阶段二已完成主体）。
- **风险**：无（纯文档）；注意不要覆盖工作区已有未提交文档改动。
- **可并行性**：与 B2、B10a 并行。

### B2 CI 补齐 web/server/tools + 跨端数据契约 + 修数据漂移（P0-2 / P1-6）

- **目标**：让 web/server/tools 有最小门禁；建立 Flutter↔web 数据契约；修复 `routes.json` / `trail_landmarks.json` 漂移；清理无引用数据。
- **对应审计 ID**：P0-2、P1-6；§18.5；§26。
- **改动范围/文件**：
  - `.github/workflows/web-ci.yml`：Node 24；`cd web && npm ci && npx tsc --noEmit && npm run build`；仓库根 `node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`；触发 `web/**`、`focustrail_flutter/assets/data/**`、`tools/check_web_data.mjs`、workflow。
  - `.github/workflows/server-ci.yml`：Node 24；`cd server/route_proxy && npm ci && npx tsc --noEmit`（单测在 B10b 加）。
  - `.github/workflows/tools-ci.yml`：Node 24；`node --check tools/*.mjs tools/*.js`（语法门禁）。
  - 新增 `tools/check_web_data.mjs`（对比 Flutter `assets/data` 与 `web/lib/data` 的 routes/landmarks/narrative，输出差异并 exit 1；在 `web-ci.yml` 中运行）。
  - 删除失效的 `tools/geo.test.mjs`（引用已删除的 `src/utils/geo.ts`；route_proxy geo 单测在 B10b 补）。
  - `web/scripts/sync-data.mjs`：从复制列表移除 `achievements.json`、`encounters.json`；保留 `planet-tiles.json` 为 web 专用（不复制）；补 `routeShortPlaceLabels` 校验（可选）。
  - 删除 `web/lib/data/achievements.json`、`web/lib/data/encounters.json`（确认无代码引用后）。
  - 重新同步 `web/lib/data/routes.json`、`web/lib/data/trail_landmarks.json`（以 Flutter 真源为准）。
  - 更新 `docs/contracts/web-data-sync.md` 的「当前漂移」为「已同步」；更新 `AGENTS.md` 中 `tools/geo.test.mjs` 的失效说明（删除后改为指向 B10b 的 server 单测）。
- **前置依赖**：B1（文档口径）；无代码依赖。
- **验收命令**：
  ```bash
  node web/scripts/sync-data.mjs
  git diff --exit-code -- web/lib/data
  node tools/check_web_data.mjs
  cd web && npm ci && npx tsc --noEmit && npm run build
  cd ../server/route_proxy && npm ci && npx tsc --noEmit
  cd ../.. && node --check tools/*.mjs tools/*.js
  ```
  - CI：`web-ci`、`server-ci`、`tools-ci` 全绿。
- **回滚方式**：`git revert <B2-commit>`；删除的 web 数据文件从 git 恢复；无 DB/运行时数据影响。
- **预估工作量**：0.5–1 天。
- **风险**：低（只加门禁 + 数据同步）；注意 `web` 构建可能暴露既有类型/构建问题，若阻塞先记录并拆小修。
- **可并行性**：与 B1、B10a 并行；B2 必须先于 B11c。

### B3 data 循环 + main.dart 收敛（P1-2 / P1-4）

- **目标**：拆出 `providers_platform.dart` 消除 `providers ↔ derived` 循环；`main.dart` 只 import `app/`，POC 入口移 `lib/dev/`，音频预热移 app bootstrap。
- **对应审计 ID**：P1-2、P1-4；§3.2；§0.2 #7。
- **改动范围/文件**：
  - 新增 `lib/data/providers_platform.dart`（条件导出 io/web）。
  - `lib/data/providers.dart`：只 `export 'providers_platform.dart'; export 'derived_providers.dart';`。
  - `lib/data/derived_providers.dart`：改 import `providers_platform.dart`。
  - `lib/main.dart`：只保留 `ProviderContainer` + `FocusTrailApp`；移除 globe POC 分支与 `ambientAudioProvider` 直接 import。
  - 新增 `lib/dev/globe_poc_main.dart`（独立 `flutter run -t lib/dev/globe_poc_main.dart`；保留 `?globePoc=1` 同参能力或 query 解析在 dev 入口内）。
  - `lib/app/app.dart` 或新增 `lib/app/bootstrap.dart`：非 Web 预热 `ambientAudioProvider.warmUp()`（app 作为组合根可 import feature）。
  - `tool/check_layers.dart`：可选新增「`main.dart` 只允许 import `app/`」规则（规则 13）。
  - 更新 `lib/features/explore/README.md` / `lib/features/explore/globe/README.md` 的 POC 入口说明；更新 `docs/contracts/providers.md` 入口图。
- **前置依赖**：B2（CI 安全网）。
- **验收命令**：
  ```bash
  cd focustrail_flutter
  dart run tool/check_layers.dart
  flutter analyze
  dart format --output=none --set-exit-if-changed lib test tool
  flutter test test/data test/app test/features/navigation_test.dart
  flutter test --exclude-tags golden
  flutter test --tags golden
  grep -rn "providers.dart" lib/data/derived_providers.dart   # 应为空
  grep -rn "features/" lib/main.dart                          # 应为空
  ```
- **回滚方式**：`git revert <B3-commit>`；恢复 `main.dart` 与 providers 文件；无数据/schema 变更。
- **预估工作量**：0.5–1 天。
- **风险**：低–中（启动链路/音频预热时机；POC 入口移动后需手动验证 `flutter run -t lib/dev/globe_poc_main.dart`）。
- **可并行性**：与 B4、B5a 并行；若与 B4 都改 `app/app.dart` 则串行合并。

### B4 core ↔ domain 归位（P1-1，B4.1–B4.6）

- **目标**：按 ADR-0005 逐文件搬迁，`core→domain = 0`、`domain→core ≤ 1`（`AppLocalePref`），删除 `tool/core_domain_allowlist.txt`；不改 `AppOverlay` 载荷。
- **对应审计 ID**：P1-1；§3.2；§11。
- **前置依赖**：B2；B4 子批必须串行；B4 必须早于 B8（避免 import 搬迁与拆分冲突）。
- **子批与范围**：

| 子批 | 动作 | 文件 | 验收（除通用 check_layers/analyze/format） |
|---|---|---|---|
| B4.1 | `date_key`/`format` → `domain/support/` | `core/utils/date_key.dart`、`core/utils/format.dart`；更新 domain/data/features/shared/app import；删除空 `core/utils/` | `flutter test test/domain test/data test/core test/shared test/features`；全量非 Golden |
| B4.2 | `AppLocalePref` → `core/l10n/app_locale_pref.dart` | `domain/models/enums.dart` 移除枚举；更新 9 个调用点 import | `flutter test test/app/app_locale_test.dart test/features/settings test/core`；全量非 Golden |
| B4.3 | `focus_tag_label` → `shared/l10n/` | `core/l10n/focus_tag_label.dart`；更新 app/features import | `flutter test test/features/schedule test/features/archive test/features/focus_session`；全量非 Golden |
| B4.4 | `overlay_controller` + `overlay_motion`（可选 `overlay_presentation`）→ `shared/overlay/` | `core/overlay/overlay_controller.dart`、`core/navigation/overlay_motion.dart`；更新 app/features import；不改载荷 | `flutter test test/core/overlay_controller_test.dart test/app/overlay_stage_test.dart test/features/navigation_test.dart`；全量非 Golden + Golden |
| B4.5 | `notification_service*` + `notification_providers` → `shared/notifications/` | `core/services/notification_service*.dart`、`notification_providers.dart`；`notification_permission.dart`、`pending_schedule_departure.dart` 留 core；更新 import | `flutter test test/app/notification_bootstrap_test.dart test/features/focus_session test/features/settings`；全量非 Golden |
| B4.6 | 删除 allowlist，验证方向 | 删除 `tool/core_domain_allowlist.txt`；确认 `core→domain = 0`、`domain→core ≤ 1` | `dart run tool/check_layers.dart`；`grep -rn --include='*.dart' "domain/" lib/core` 为空；`grep -rn --include='*.dart' "core/" lib/domain` 仅指向 `core/l10n/app_locale_pref.dart`；全量非 Golden + Golden |

- **通用验收命令**（每个子批）：
  ```bash
  cd focustrail_flutter
  dart run tool/check_layers.dart
  flutter analyze
  dart format --output=none --set-exit-if-changed lib test tool
  flutter test --exclude-tags golden
  # B4.4 / B4.6 加：
  flutter test --tags golden
  ```
- **回滚方式**：每个子批独立 commit，`git revert <B4.x-commit>`；B4.6 回滚时恢复 `tool/core_domain_allowlist.txt` 与对应文件。无数据/schema 变更。
- **预估工作量**：1–2 天（B4.1–B4.3 各 0.25–0.5 天；B4.4–B4.5 各 0.5 天；B4.6 0.25 天）。
- **风险**：中（跨多文件 import；B4.4 覆盖层转场需 golden 保护；B4.5 通知链路需测试保护）。
- **可并行性**：B4 子批串行；B4 整体可与 B3、B5a、B6、B7 并行（不同文件）；B4 必须早于 B8。

### B5 测试分层（P1-5，B5a–B5d）

- **目标**：消除手动测试假绿；建立覆盖率 ratchet；补 integration 冒烟；golden 失败产物路径完整。
- **对应审计 ID**：P1-5；§5；§13；§0.2 #10。
- **前置依赖**：B2（跨端契约已并入 B2）；B5b 依赖 B4（文件搬迁后覆盖率口径稳定）；B5d 依赖 B3/B4。

#### B5a manual tag + CI 排除 + golden 失败产物路径

- **范围**：`dart_test.yaml` 声明 `manual` tag；3 个 `JOURNAL_*` 测试加 `@Tags(<String>['manual'])`；`.github/workflows/flutter-ci.yml` 测试命令改 `--exclude-tags golden,manual`；golden 失败产物上传路径改 `focustrail_flutter/test/**/failures/`；更新 `docs/testing.md` / `AGENTS.md` 的「当前/目标」状态。
- **验收**：
  ```bash
  cd focustrail_flutter
  flutter test --exclude-tags golden,manual
  flutter test --tags golden
  flutter test --tags manual --dart-define=JOURNAL_PREVIEW=true   # 按需，确认可运行
  ```
  - CI `analyze-and-test` 与 `golden-regression` 通过；失败产物路径覆盖 `test/features/journal/failures/`。
- **回滚**：`git revert <B5a-commit>`。
- **工作量**：0.25–0.5 天；**风险**：低；**并行**：可与 B3/B4/B6/B7 并行。

#### B5b 覆盖率 ratchet + diff coverage

- **范围**：新增 `tool/check_coverage.mjs`（解析 `coverage/lcov.info`，计算整体/手写/domain 覆盖率；`--min-domain=88.0`；`--diff-base=origin/master` 计算变更行覆盖，先告警后阻断）；CI `analyze-and-test` 在测试后加覆盖率检查；更新 `docs/testing.md` 基线/阈值。
- **验收**：
  ```bash
  cd focustrail_flutter
  flutter test --coverage --exclude-tags golden,manual
  node tool/check_coverage.mjs --min-domain=88.0
  ```
  - CI 通过；domain 覆盖率不低于基线；diff coverage 报告可读。
- **回滚**：`git revert <B5b-commit>`；移除 CI 步骤。
- **工作量**：0.5–1 天；**风险**：低–中（阈值波动；diff coverage 先告警）；**并行**：B4 之后可与 B6/B7/B8 并行。

#### B5c 跨端数据契约

- 已并入 B2（`tools/check_web_data.mjs` + `web-ci.yml`），不单列批次；route_proxy API 契约测试在 B10b。

#### B5d integration 冒烟

- **范围**：新增 `integration_test/app_smoke_test.dart`（首启 seed → 首页 → 探索选路线 → 出发配置 → 专注短时长 → 结算 → 保存旅记 → 重启恢复）；可选 CI 定时/手动 job；更新 `docs/testing.md`。
- **验收**：
  ```bash
  cd focustrail_flutter
  flutter test integration_test/app_smoke_test.dart -d <device>
  flutter analyze
  flutter test --exclude-tags golden,manual
  ```
- **回滚**：删除 `integration_test/app_smoke_test.dart` 与 CI job。
- **工作量**：0.5–1 天；**风险**：中（设备/模拟器、时序稳定性）；**并行**：B3/B4 合并后可与 B6/B7/B8 并行。

### B6 数据一致性（P1-10）

- **目标**：快照保存失败可见；`updateSettings` 读改写事务化；`deleteFocusTag` 多步事务化。
- **对应审计 ID**：P1-10；§19.2；§26。
- **改动范围/文件**：
  - `lib/data/store/io_focus_store.dart`：`updateSettings` 用 `_db.transaction` 包住 get→save；`deleteFocusTag` 用事务包住 archive/reassign/delete/lastTag 回退。
  - `lib/features/focus_session/controller/focus_session_controller.dart`：`saveSnapshot` 不再静默 `catchError((_) {})`；失败记录/上报（最小日志或错误回调），不阻塞计时。
  - 测试：`test/data/focus_store_test.dart`、`test/data/focus_tag_archive_test.dart`、`test/features/focus_session/focus_flow_test.dart`（补并发/失败用例）。
- **前置依赖**：B2。
- **验收命令**：
  ```bash
  cd focustrail_flutter
  dart run tool/check_layers.dart
  flutter analyze
  dart format --output=none --set-exit-if-changed lib test tool
  flutter test test/data/focus_store_test.dart test/data/focus_tag_archive_test.dart test/features/focus_session
  flutter test --exclude-tags golden
  ```
- **回滚方式**：`git revert <B6-commit>`；无 schema 变更，事务回滚不影响既有数据。
- **预估工作量**：0.5–1 天。
- **风险**：中（事务边界/错误处理改变行为；需测试覆盖并发与失败路径）。
- **可并行性**：与 B7、B8 并行（不同文件）；与 B8c 同属 focus_session，建议 B6 先合并。

### B7 性能热点：home 3.6s 整页重建（P1-11）

- **目标**：消除 `home_view.dart` 每 3.6s `setState` 重建整页；只重建引用文案区域。
- **对应审计 ID**：P1-11；§20；§26。
- **改动范围/文件**：`lib/features/home/ui/home_view.dart`（`Timer.periodic` + `setState` → 局部 `ValueNotifier`/`ValueListenableBuilder` 或 `select`；保持轮播行为与生命周期取消）；`test/features/home/` 补/改用例。
- **前置依赖**：B2。
- **验收命令**：
  ```bash
  cd focustrail_flutter
  dart run tool/check_layers.dart
  flutter analyze
  dart format --output=none --set-exit-if-changed lib test tool
  flutter test test/features/home test/features/navigation_test.dart
  flutter test --exclude-tags golden
  flutter test --tags golden
  ```
- **回滚方式**：`git revert <B7-commit>`。
- **预估工作量**：0.5 天。
- **风险**：低–中（定时器/视觉行为；无性能基准，收益需后续测量）。
- **可并行性**：与 B6、B8 并行（不同文件）；golden 更新排队。

### B8 热点拆分（P1-3，B8a–B8h）

- **目标**：按 churn × 体量拆热点；先拆 `journal_layout_engine` 的 1,140 行函数；保持行为与 golden。
- **对应审计 ID**：P1-3；§6 P1-3 矩阵；§25。
- **前置依赖**：B4（import 稳定）；B8 子批必须串行（golden 共享）；B8 必须早于 B11f。
- **通用验收**（每个子批）：
  ```bash
  cd focustrail_flutter
  dart run tool/check_layers.dart
  flutter analyze
  dart format --output=none --set-exit-if-changed lib test tool
  flutter test <相关测试>
  flutter test --exclude-tags golden
  flutter test --tags golden
  dart run tool/fn_scan.dart --max-lines=150 --top=20
  ```
- **子批**：

| 子批 | 目标/文件 | 相关测试 | 预估 | 风险 |
|---|---|---|---|---|
| B8a | map 簇：`shared/map/trail_map_layers.dart`（`_installLayers` 189 行）、`trail_map_overlays.dart`；保持 part 结构 | `test/shared/map`、`test/features/explore`、`test/features/focus_session`；golden `visual_baseline` / `globe_transition` / `locale` | 0.5–1 天 | 中（视觉/地图） |
| B8b | `domain/services/journal_layout_engine.dart`：`generateJournalLayoutElements` ~1,140 行按 9 个 `JournalTemplateId` 拆 `journal_templates/<template>.dart`；`JournalExtractedContentBag` 1,491 行同步拆 | `test/domain/journal_*`（含 `journal_layout_golden_test.dart`，非 golden tag）、`test/features/journal`；golden `passport_golden_test` | 1–2 天 | 中–高（布局行为） |
| B8c | `features/focus_session/ui/departure_config_sheet.dart` 1,333 行按区块拆 section widget | `test/features/focus_session`、`test/features/party`；golden | 0.5–1 天 | 中 |
| B8d | `features/explore/ui/explore_view.dart` 534 行拆搜索/筛选/轮播/详情入口 section | `test/features/explore`、`test/shared/map`；golden `locale` / `globe_transition` | 0.5–1 天 | 中 |
| B8e | `features/party/ui/party_settle_view.dart` 927 / `party_waiting_view.dart` 860 拆 section widget | `test/features/party`、`test/shared/party_*`；golden（如有） | 0.5–1 天 | 中 |
| B8f | `features/store/ui/store_view.dart` 576 行拆 section widget | `test/features/store`；golden | 0.25–0.5 天 | 低–中 |
| B8g | `core/widgets/bottom_nav.dart` 589 行：抽动画数学纯函数 + 测试 | `test/core/widgets/bottom_nav_test.dart`、`test/features/navigation_test.dart`；golden | 0.5 天 | 中（动画） |
| B8h | `features/schedule/ui/widgets/schedule_editor_sheet.dart` 1,733 行：先拆 `build()` 378 行为 section widget（审计 P1-3 表内；若 schedule churn 低可延后到 B11f） | `test/features/schedule`；golden `schedule_golden_test` | 0.5–1 天 | 中 |

- **回滚方式**：每个子批独立 commit，`git revert <B8.x-commit>`；golden 变更随子批回滚。
- **可并行性**：子批串行（golden 共享）；可与 B6/B7/B9/B10/B11 并行（不同文件），但 golden 更新排队；合并时先合并非 golden 批次。

### B9 发布就绪度 + 合规包（P1-9；上架临近则 P0）

- **目标**：上架前清零图标、签名、隐私清单、错误边界/监控、IAP、许可、Android label、iOS 文案、回滚 runbook。
- **对应审计 ID**：P1-9；§15 / §22 / §23 / §26；§0.2 #1。
- **前置依赖**：B9a 无代码依赖；B9b 依赖 B9a；B9c 依赖 B3/B4；B9d 依赖产品决策。
- **子批**：

| 子批 | 范围/文件 | 验收 | 预估 | 风险 |
|---|---|---|---|---|
| B9a 合规资产/文档 | 应用图标（Android `mipmap-*`、iOS `AppIcon`）；Android label `FocusTrail`；iOS `Info.plist` 相册文案；`ios/Runner/PrivacyInfo.xcprivacy`；`assets/journal/fonts/` 4 个字体 OFL + `THIRD_PARTY_NOTICES.md` + 许可扫描脚本；`docs/runbook-release-rollback.md`；`docs/globe-assets.md`（可选） | `flutter analyze`；`flutter test --exclude-tags golden`；`flutter build ios --no-codesign`；人工核对图标/许可/隐私清单 | 1–2 天 | 低–中 |
| B9b release 构建/签名 | `android/app/build.gradle.kts` release signing（keystore 走 CI Secret）；新增/扩展 release workflow：`flutter build appbundle --release`、`flutter build ipa --no-codesign` 冒烟；iOS 签名文档 | CI release job 通过；本地 `flutter build appbundle --release`（有 keystore）；`flutter build ipa --no-codesign` | 1–2 天 | 高（签名/密钥/商店） |
| B9c 错误边界/监控 | `main.dart`/app bootstrap：`FlutterError.onError`、`PlatformDispatcher.instance.onError`、`runZonedGuarded`；可选 Sentry/Crashlytics（依赖决策）；最小日志；测试 | `flutter analyze`；`flutter test test/app test/features`；全量非 Golden；手动触发错误验证 | 0.5–1 天 | 中（启动链路） |
| B9d IAP | 真实 `in_app_purchase` 或明确免费策略；`store_controller.dart`、`unlock_repository.dart`、平台配置、沙盒测试 | 沙盒购买/恢复购买（真机）；`flutter test test/features/store`；全量非 Golden | 2–4 天（或 0.5 天免费策略） | 高（支付/商店） |

- **通用验收**：
  ```bash
  cd focustrail_flutter
  flutter analyze
  flutter test --exclude-tags golden
  flutter build appbundle --release   # B9b 配置后
  flutter build ipa --no-codesign     # B9b
  ```
- **回滚方式**：`git revert <B9.x-commit>`；签名/密钥回滚配置并轮换泄露密钥；IAP 可先保留功能开关/远程配置降级；商店提交不可撤回，需在提交前完成验证。
- **可并行性**：B9a 可与 B10/B11 并行；B9b 与 B10b 都改 `.github/workflows/*`，需协调或分文件；B9c 在 B3/B4 后；B9d 待产品决策。

### B10 route_proxy 止损/加固 + tools/docs 卫生（P1-7 / P1-8）

- **目标**：先止损未使用的 route_proxy；排期确认后再加固；整理 tools 索引与文档卫生。
- **对应审计 ID**：P1-7、P1-8；§16 / §18.3 / §26。
- **前置依赖**：B2（tools CI）；B10a 无依赖；B10b 依赖 B10a + 产品排期；B10c 可与 B10a 并行。
- **子批**：

| 子批 | 范围/文件 | 验收 | 预估 | 风险 |
|---|---|---|---|---|
| B10a 止损 | `server/route_proxy/wrangler.toml` 设 `FEATURE_ENABLED = "false"`（或按决策 `wrangler delete`）；部署；更新 `docs/contracts/route-proxy-api.md` 现状；`docs/runbook-release-rollback.md` 记录恢复步骤 | `cd server/route_proxy && npx tsc --noEmit`；部署后 `curl /health` 返回 `featureEnabled:false`；`curl -X POST /v1/plan` 返回 503 `feature_disabled` | 0.1 天 | 低 |
| B10b 加固（待排期） | CORS 白名单；限流（Cloudflare Rate Limiting 或令牌桶）；`providers.ts`/`geo.ts`/`parsePlanRequest` 单测；`server-ci.yml` 加 `node --test`；自定义域名；更新契约 | `cd server/route_proxy && npm ci && npx tsc --noEmit && node --test`；CI 通过；自定义域名可达性验证 | 1 天 | 中 |
| B10c tools/docs 卫生 | `tools/README.md` 按用途分组（数据/样式/地球/路线/截图/度量）标注现行/一次性；清理/归档一次性脚本；修复缺失脚本引用（`storybook_style.mjs`、`check_storybook_style.mjs`、`port_storybook_style.mjs`、`bake_atlas_styles.js`）；`docs/globe-baseline` 暂不迁 LFS；根目录杂项（`.miora`、`skills-lock.json`、`design-demo`）标注/归档；配置/env 清单文档（`docs/configuration.md`，含 `--dart-define`、env、`FEATURE_ENABLED` 默认关）；`tools/scene-renderer` 占位处理；更新 `docs/README.md` 索引 | `node --check tools/*.mjs tools/*.js`；`node tools/check_docs_links.mjs`；CI tools 通过 | 0.5–1 天 | 低 |

- **回滚方式**：B10a 恢复 `FEATURE_ENABLED=true` 并重新部署上一版本（或重新部署 Worker）；B10b `git revert` + 重新部署上一版本；B10c `git revert`。
- **可并行性**：B10a 可立即与 B1/B2 并行；B10b 待排期；B10c 可与 B10a/B11 并行。

### B11 P2/P3（B11a–B11g）

- **目标**：收口 P2/P3 债务；不阻塞上架与核心重构。
- **对应审计 ID**：P2-1–P2-11、P3；§6 P2/P3；§26。
- **前置依赖**：B8/B9/B10（按子批）。
- **子批**：

| 子批 | 范围/文件 | 验收 | 预估 | 风险 |
|---|---|---|---|---|
| B11a README/边界 | `features/archive/dev/archive_mock_data.dart` 移 `lib/dev/` 或 `test/support/`；`check_layers` 禁止 feature 内 `dev/`；补 `docs/globe-assets.md`；README 收口 | `dart run tool/check_layers.dart`；`flutter analyze`；相关测试 | 0.5 天 | 低 |
| B11b 跨平台/IDE/CI 效率 | `tool/run_gates.mjs` 跨平台（`process.platform`、shell/kill、SDK 优先 `FOCUSTRAIL_FLUTTER_SDK`/PATH）；`.vscode/settings.json` 搜索排除生成物；CI `concurrency`、build job 仅 main/label、dependabot；根 `package.json` 脚本；`tools/scene-renderer` test 占位 | `node tool/run_gates.mjs --smoke`（Windows/Linux/macOS 至少 CI Linux）；CI 通过 | 1–2 天 | 中（脚本可移植性） |
| B11c web 加固 | `web/functions/api/track.js` 字段/大小白名单、不记原始 UA/自由文本、CORS 收敛；`web/next.config.mjs`/`_headers` 安全头/CSP；web 测试/typecheck | `cd web && npm ci && npx tsc --noEmit && npm run build`；`node --test`（如有）；手动 curl | 0.5–1 天 | 中（CSP 可能破坏页面） |
| B11d 数据层 P2-12 | 评估/补索引（`journal_pages(tripId)`、`treks(routeId/status)`、`focus_sessions(routeId/tagId)`）；`PRAGMA quick_check`；DB 加密评估 | `flutter test test/data/database_test.dart`；全量非 Golden；迁移测试 | 0.5–1 天 | 中（迁移） |
| B11e 资产优化 | 先测首启/包体收益；字体/图片/音频压缩或子集化（`NotoSerifSC.ttf` 24MB；assets 96MB）；验证 golden | `flutter test --tags golden`；`flutter build web --release`；记录前后体积 | 1–2 天 | 中（视觉/字体覆盖） |
| B11f UI 拆分 P2 | `schedule_grid.dart` 1,698、`journal_element_views.dart` 1,518、`journal_tool_dock.dart` 1,255、`globe/explore_map_shell.dart` 1,142 / `globe_scene.dart` 607、`onboarding_pages.dart` 2,204、`focus_session_controller.dart` 558 等按 churn 观察拆分 | 对应 feature 测试 + 全量非 Golden + Golden | 3–5 天 | 中 |
| B11g 杂项 | Android/iOS bundle id 统一（`com.focustrail.focustrail_flutter` vs `com.focustrail.focustrailFlutter`）；根目录杂项清理；`docs/globe-baseline` 不迁 LFS；`design-demo` 标注 | `flutter analyze`；构建；文档链接检查 | 0.5–1 天 | 低–中（bundle id 影响商店，发布前做） |

- **回滚方式**：每个子批独立 commit，`git revert`；资产/字体回滚需重新构建；bundle id 变更需在发布前确认，回滚需同步商店配置。
- **可并行性**：B11a/B11b/B11c/B11d/B11e/B11g 可按目录并行；B11f 在 B8 后按 feature 串行（golden 共享）。

## 4. 最小首批建议

**最小首批 = B1 + B2（可并行）**，理由：

1. B1 是纯文档/索引/链接检查，零风险，先把「可信地图」立起来；阶段二文档已产出，B1 主要是合并与收口。
2. B2 只加 CI 门禁 + 修数据漂移，不改业务逻辑；它给后续所有批次提供安全网，并消除 Flutter↔web 数据不一致。
3. 两者文件集不相交，可并行；合计约 1–1.5 天。
4. 可选追加 **B10a**（0.1 天，route_proxy 止损）作为首批并行项：独立、可逆、零代码风险，能立即消除未使用服务的配额风险。
5. 若上架在 1–2 个月内：首批同时启动 **B9a**（合规资产/文档），并在 B1/B2 后立即并行 B9b/B9d；B3/B4 仍按计划推进，但 B9 走关键路径。

**不建议**把 B3/B4 放进首批：它们改代码/import，虽然风险可控，但应先让 B1/B2 的文档与 CI 安全网就位（符合审计 §11「先文档/CI 门禁，再代码搬迁」）。

## 5. 待用户确认项

1. **上架时间表**：是否 1–2 个月内提交商店？若是，B9 升 P0 并提前（见 §0.1）。
2. **自定义路线 / route_proxy 排期**：近期是否要做？若不做，B10a 止损即可，B10b 延后；若做，B10b 提前并安排自定义域名。
3. **route_proxy 止损方式**：A `FEATURE_ENABLED="false"`（推荐，可逆）还是 B `wrangler delete` 下线。
4. **IAP 策略**：接真实 `in_app_purchase` 还是明确免费策略（影响 B9d 工作量与商店配置）。
5. **覆盖率初始阈值**：domain floor 88.0% + diff coverage 先告警是否接受（B5b 可按实测调整）。
6. **B8h（schedule_editor_sheet）是否延后**：审计列为 P1，但当前 schedule churn 低；若想先做高 churn 热点，可把 B8h 移到 B11f。

## 6. 阶段四首批执行清单（建议）

- [x] B1：合并阶段二文档；跑 `node tools/check_docs_links.mjs`；确认 `git status` 只有文档类改动。
- [x] B2：加 web/server/tools CI；加 `tools/check_web_data.mjs`；修 `routes.json` / `trail_landmarks.json` 漂移；删 `achievements.json` / `encounters.json`；跑 web/server/tools 验收命令。
- [x] （可选）B10a：`FEATURE_ENABLED="false"` 部署；验证 `/health` 与 `/v1/plan`。
- [x] 记录首批前后指标：测试时间、覆盖率、数据 diff、CI 状态（按审计 §9 口径）。
- [x] 进入第二批：B3 + B4（+ B5a）；每批独立 commit/PR，按 §0.3 回滚。

## 7. 执行状态（2026-12-26）

阶段三 B1–B11 全部批次已落地（每批独立 commit，可单独 revert）：

| 批次 | 状态 | 关键提交 / 说明 |
|---|---|---|
| B1–B2、B3、B4.1–B4.6、B5a–B5d、B6、B7、B8a–B8e、B9a–B9b、B10a–B10c | 已完成 | 见 `git log`（`d29e1d7` 起至 `5155c29`） |
| B8f | 已完成 | `4ebd4eb` 商店页拆 Pro 卡与路线列表 section widget |
| B8g | 已完成 | `2819361` 底部导航几何纯函数 `bottom_nav_math.dart` + 单测 |
| B8h | 已完成 | `900aca4` 日程编辑器 build 拆头部/基础/安排/备注 section |
| B9c | 已完成 | 全局错误边界 `app/error_boundary.dart`（FlutterError / PlatformDispatcher / runZonedGuarded）+ 单测 |
| B9d | 已完成（免费策略） | 按 ADR-0011：`IAP_ENABLED` 默认关，全部路线免费、隐藏价格/试用/恢复购买入口；商店 demo 与 `unlocked_routes` 保留 |
| B11a | 已完成 | `2c23894` archive 模拟数据移至 `lib/dev/`，`check_layers` 禁止 feature 内 `dev/` |
| B11b | 已完成 | `9968293` `run_gates` 跨平台、IDE 搜索排除、dependabot、CI label、根脚本 |
| B11c | 已完成 | track 字段/CORS 白名单 + `web/public/_headers` CSP + `node --test` 单测 |
| B11d | 已完成 | schema v12 补 8 索引 + `PRAGMA quick_check` + 加密评估；迁移测试 |
| B11e | 已完成 | 音频/图片压缩 assets 99.8MB→81.7MB；golden 与 `flutter build web --release` 通过（见 `docs/assets-optimization.md`） |
| B11f | 已完成 | 引导页 7 页、日程网格 helper、手账元素装饰/工具坞面板、地球壳/场景、专注状态拆为独立文件 |
| B11g | 已完成 | Android/iOS bundle id 统一为 `com.focustrail.app`；根目录杂项/基线/design-demo 说明沿用 `docs/README.md` §9 |

仍需外部条件（非代码缺口）：B9b 生产 keystore / 商店后台配置；B10b 自定义域名与恢复 `FEATURE_ENABLED=true` 的排期；B9d 若改接真实 `in_app_purchase` 需商品配置与真机沙盒验证。
