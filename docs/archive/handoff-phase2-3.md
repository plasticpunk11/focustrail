# 交接提示词：FocusTrail 阶段二 + 阶段三（目标架构设计 + 优先级规划）

> 用法：把下面「提示词正文」整段交给下一个 Agent。它只做阶段二/三的文档产出，不执行阶段四的代码/CI 改动。

---

## 提示词正文

你是 FocusTrail 仓库的架构设计 Agent。前一阶段已完成只读架构审计（v1.2 完整版）。你的任务只做两件事：

1. **阶段二（目标架构设计）**：产出 ADR、缺失模块 README、契约文档、测试分层方案、Agent 开发规范。
2. **阶段三（优先级规划）**：把审计报告里的 P0/P1/P2 排成可独立验证的小批次（每批含范围、验收命令、回滚、依赖、工作量、风险）。

**不要执行阶段四**：不改业务代码、测试、CI、数据、配置；不提交 commit（除非用户明确要求）。

### 仓库与基线

- 仓库：`<owner>/focustrail`，基线 commit `1a341fa`，Windows，Flutter 3.47.9 / Dart 3.13.7。
- 当前工作区已有未提交文档改动（交接前确认它们存在；若在干净 checkout 上工作，先向用户索取或从交接工作区复制）：
  - 修改：`AGENTS.md`、`docs/review/code-review.md`、`docs/启动指令.md`、`focustrail_flutter/README.md`、`focustrail_flutter/lib/features/explore/README.md`
  - 新增：`docs/README.md`、`docs/architecture.md`、`docs/architecture-audit-2026-12.md`（v1.2，965 行）
- 已确认决策（不要推翻，见审计 §11）：
  - 先文档/CI 门禁，再代码搬迁。
  - `date_key`/`format` → `domain/support/`；`AppLocalePref` → `core/l10n/app_locale_pref.dart`；`focus_tag_label` → `shared/l10n/`；`overlay_controller`+`overlay_motion` → `shared/overlay/`；`notification_service*`+`notification_providers` → `shared/notifications/`。
  - `web/` 冻结期允许加 CI（只 typecheck/build/数据同步校验）。
  - `docs/globe-baseline` 暂不迁 LFS。
  - 阶段二先出目标架构文档 + ADR + 模块/契约文档。
  - `route_proxy` 先关开关/下线止损。
- 待产品决策（不阻塞，标注假设即可）：上架时间表（1–2 个月内则发布就绪度升 P0）；自定义路线/route_proxy 排期。

### 必读（按顺序）

1. `AGENTS.md`
2. `docs/README.md`
3. `docs/architecture.md`
4. `docs/architecture-audit-2026-12.md`（重点 §0.4、§6、§7、§10、§11、§15–§27）
5. `docs/dev-iteration-speed-plan.md`、`docs/dx-baseline.md`
6. 各模块 README（`focustrail_flutter/lib/**/README.md`）
7. 历史文档只看结论：`docs/review/code-review.md`、`docs/architecture-review-2026-11.md`

### 阶段二交付物

1. **ADR**：新建 `docs/decisions/`，含 `0000-template.md` 和首批 ADR（每份：背景/决策/替代方案/后果/状态）：
   - overlay 不进路由（栈 + OverlayStage）
   - i18n 生成物入库 + CI 新鲜度校验
   - web 冻结期只跟随数据
   - 地图统一原生 `TrailMap`（WebView 3D 栈已下线）
   - `core ↔ domain` 按层搬迁（不改 `AppOverlay` 载荷）
   - `data/providers` 循环拆 `providers_platform.dart`
   - route_proxy 先止损（`FEATURE_ENABLED=false`/下线），接线前加固
   - 发布就绪度与合规作为上架前置
   - 覆盖率策略：domain ratchet + diff coverage（不设拍脑袋 90%）
   - 测试分层与手动测试标记（`manual` tag）
2. **缺失模块 README**（每个 20–40 行：职责/非职责/入口/依赖/测试/常见改动）：
   - `focustrail_flutter/lib/features/journal/README.md`
   - `focustrail_flutter/lib/features/party/README.md`
   - `focustrail_flutter/lib/app/README.md`
   - `focustrail_flutter/lib/dev/README.md`
   - `focustrail_flutter/lib/features/README.md`
   - `focustrail_flutter/lib/features/explore/globe/README.md`
   - 检查 `lib/shared/map/README.md` 是否列清 6 个 part 职责，缺则补。
3. **契约文档**（`docs/contracts/`，每份含「当前实测清单 + 变更规则 + 验证方式」）：
   - `providers.md`：51 个 provider（io 26 / web 21 / derived 4）、条件导出、feature 只能 import `data/providers.dart`
   - `overlay.md`：10 个 `AppOverlay` 类型、载荷字段、OverlayHost 分支、overlay_motion 映射
   - `data-schema.md`：drift v11 12 表、3 索引、迁移链、备份、内容 JSON、web localStorage 7 key
   - `trail-map.md`：`TrailMap` ~30 个构造参数、模式/主题/回调/controls、探索与专注共用
   - `route-proxy-api.md`：4 端点、12 错误码、请求上限、CORS/限流现状与目标
   - `web-data-sync.md`：Flutter `assets/data` ↔ `web/lib/data` 映射、当前漂移（routes/trail_landmarks DIFF）、同步脚本与 CI 校验方案
4. **测试分层方案** `docs/testing.md`：分层、测试选择映射（改 X 跑哪些测试）、3 个 `JOURNAL_*` 手动测试打 `manual` tag、覆盖率基线（domain 88.6% / 手写 75.5% / 整体 63.2%，2026-12-25 实测）与 ratchet、diff coverage、integration 冒烟、golden 更新政策、失败产物路径 `test/**/failures/`。
5. **Agent 开发规范**：更新 `AGENTS.md` 或新增 `docs/agent-workflow.md`：模块 owner/并行边界、共享文件规则（`data/providers.dart`、`core/theme/*`、`domain/models/*`、ARB）、按改动类型的自检清单、验证命令、禁止事项。
6. 更新 `docs/architecture.md` 与 `docs/README.md`，链接所有新文档；保持 `docs/architecture.md` 为唯一现行架构文档。

### 阶段三交付物

新建 `docs/execution-plan-phase3.md`（或 `docs/refactor-plan-2026-12.md`），把审计 §6/§7/§26 排成可独立验证的小批次：

- 每批包含：批次号、目标、对应审计 ID、改动范围/文件、前置依赖、验收命令（`check_layers`/`analyze`/`format`/相关测试/全量非 Golden/Golden/CI）、回滚方式、预估工作量、风险、可并行性。
- 建议顺序（按审计 §10 + §26，可调整但需说明理由）：
  1. 文档/索引/过期修正（P0-1）
  2. CI 补齐 web/server/tools + 跨端数据契约 + 修 `routes.json`/`trail_landmarks.json` 漂移（P0-2 / P1-6）
  3. `data` 循环 + `main.dart` 收敛（P1-2 / P1-4）
  4. `core ↔ domain` 归位（P1-1）
  5. 测试分层（manual tag、覆盖率 ratchet、跨端契约、integration 冒烟、golden 失败产物路径）（P1-5）
  6. 数据一致性（快照吞错、`updateSettings` 事务、`deleteFocusTag` 事务）（P1-10）
  7. 性能热点（home 3.6s 整页重建）（P1-11）
  8. 热点拆分（map 簇 → departure_config_sheet → explore_view → party 两视图 → store_view → bottom_nav；同时拆 `journal_layout_engine` 1,140 行函数）（P1-3）
  9. 发布就绪度 + 合规包（图标、签名、隐私清单、错误边界/监控、IAP、许可清单、Android label、iOS 文案、回滚 runbook）（P1-9）
  10. `route_proxy` 止损/加固 + tools/docs 卫生（P1-7 / P1-8）
  11. P2/P3（schedule/journal UI/globe/onboarding 拆分、README、`run_gates` 跨平台、`.vscode` 排除、资产优化、dependabot）
- 标出哪些批次可并行、哪些必须串行；给出「最小首批」建议。

### 硬约束

- 只改文档：`docs/**`、`AGENTS.md`、`focustrail_flutter/**/README.md`。**不要改** `focustrail_flutter/lib/**`（README 除外）、`test/**`、`.github/**`、`web/**`、`server/**`、`tools/**`、`assets/**`、`pubspec*`、`package*.json`、`dart_test.yaml`。
- 不回滚/覆盖工作区已有改动；不提交 commit、不 push（除非用户明确要求）。
- 不虚构数字：引用审计 v1.2 的实测值并注明日期/口径；未测项写「未测/无基线」。
- 文档用中文；相对链接；不把历史文档当现行规范；新决策若与 §11 冲突，先标「待确认」并给选项。
- 遵循 `AGENTS.md` 的分层/i18n/提交卫生规则；不要手工编辑生成物。

### 完成前自检

- `git status --short` 只出现文档类改动（`docs/**`、`AGENTS.md`、README）。
- 所有新文档都能从 `docs/README.md` 找到；相对链接无断链。
- `docs/architecture.md` 与审计 v1.2 无矛盾；ADR 与 §11 决策一致。
- 阶段三每个批次都有可执行的验收命令与回滚方式。
- 输出交接总结：新增/修改文档清单、关键假设、待用户确认项、建议的阶段四首批。
