# FocusTrail 仓库规则

本文件适用于整个仓库。产品功能真源是 `focustrail_flutter/`；`web/` 是 Flutter 完成后移植的上线网页版。
更完整的决策与验收依据见 `docs/dev-iteration-speed-plan.md` 和 `focustrail_flutter/README.md`。

> **改模块边界、依赖方向、公共接口或数据契约前，先读 `docs/architecture.md`；改完同步更新该文档与对应模块 README。**
> 文档地图见 `docs/README.md`（现行 / 历史 / 快照）；历史计划与评审不要当作现行规范。
> 契约见 `docs/contracts/`，架构决策见 `docs/decisions/`，测试分层见 `docs/testing.md`，并行/共享文件规则见 `docs/agent-workflow.md`，阶段三批次见 `docs/execution-plan-phase3.md`。

## 工具链

- Flutter 固定 **3.47.9**（Dart 3.13.7）。进入 `focustrail_flutter/` 后优先用项目 wrapper：
  - PowerShell：`. .\tool\use-flutter.ps1`
  - cmd：`tool\use-flutter.cmd <flutter 子命令>`
- 其他机器可通过 `FOCUSTRAIL_FLUTTER_SDK` 指定 3.47.9 SDK 根目录。
- 不要混用 PATH 上其他版本的 Flutter；`tool/run_gates.mjs` 会在开始时校验 SDK 与 `.dart_tool/version`。

## 验证节奏

在 `focustrail_flutter/` 下执行：

```bash
node tool/run_gates.mjs --fast         # 秒级内环：只跑 3 个冒烟测试
node tool/run_gates.mjs --smoke        # 日常改动：纯 Dart 检查 + 冒烟测试（不跑 analyze/golden/构建）
node tool/run_gates.mjs --changed      # 确定性增量选测：显式映射并集 ∪ import/part 闭包，40% 文件/35% 用例双封顶回退全量（ADR-0012）；可加 --changed-from <ref> 回放批次 diff
node tool/run_gates.mjs --skip-builds  # 提交前全量门禁（含 analyze、测试与 golden，不构建）
node tool/run_gates.mjs                # 发布前全量门禁（含 Web/APK 构建）
```

**低内存本机降级路径（本机 6.9 GB RAM / D 盘余量紧张时）**：本地只跑 `node tools/gate_loop.mjs`（`--fast` + 可用内存足够时跑选测单测）或 `node tools/gate_loop.mjs --plan`（纯 Node 查看选中测试，不启 Dart），全量非 Golden、覆盖率 ratchet 与 Windows golden 一律交给 GitHub Actions；推送 `focustrail_flutter/**` 改动即自动触发 `flutter-ci.yml`，也可 `node tools/gate_loop.mjs --ci [--watch]` 手动触发。CI 全量结果以 `gh run list --workflow=flutter-ci.yml` 为准。

- 新 worktree 首次运行会自动 `pub get`（`package_config.json` 缺失或过期时）。
- `lint` / `analyze` / `golden` 按输入指纹缓存（`gates_log/.stamps.json`）：输入没变时重复跑会跳过，`--no-cache` 可强制重跑；只改 docs 等非代码路径时整套门禁直接跳过。
- 已安装轻量 pre-commit hook（`git config core.hooksPath .githooks`）：仅当暂存了 `focustrail_flutter/**/*.dart` 时跑 `--fast`。
- 本机 C 盘空间紧张：`focustrail_flutter/build` 用 junction 指向 `D:\focustrail-build\<jam>\build`，`TEMP/TMP` 指向 `D:\Temp`；`run_gates` 也会把子进程 `TEMP/TMP` 指到 `D:/tmp-flutter`。
- 改动类型 → 验证矩阵：文案/样式（`--fast` + 受影响 widget/golden）；逻辑（受影响单测 + `--smoke`）；数据层（io/web 双测）；视觉地球（`tool\use-flutter.cmd run -d chrome` 热重载调参，里程碑再 release 走查）；提交前 `--skip-builds`，CI 全量兜底。
- CI 频率：PR 跑 analyze/test/golden；Web/Android/iOS 构建只在 push 到 `master` 或手动 `workflow_dispatch` 时跑。

- 不要并发跑两个 `flutter test` / `flutter build`；`.dart_tool` 构建锁会互相阻塞。
- golden 以 Windows 基准为准；只有确认视觉变更是预期时才更新基准；更新政策与失败产物路径（`test/**/failures/`）见 `docs/testing.md`。
- CI 的 golden job 只跑 5 个 `@Tags('golden')` 文件；旧 `test/features/journal/journal_{visual_preview,screen_preview,evidence_capture}_test.dart` 手动截图工具已随旅记日记本计划 B6 删除，CI 仍使用 `--exclude-tags golden,manual`（`manual` tag 保留给后续手动用例）。
- 测试分层、改 X 跑哪些测试、覆盖率基线（domain 88.6% / 手写 75.5% / 整体 63.2%，2026-12-25 实测）与 ratchet 见 `docs/testing.md`。
- 测试专用实现放 `test/support/`，不要放回 `lib/`。
- 非 Windows 环境：用 `FOCUSTRAIL_FLUTTER_SDK` 指定 3.47.9 SDK（或把该 SDK 的 `bin` 放到 PATH 前面）；`tool/run_gates.mjs` 已跨平台（B11b：Linux/macOS 直接 spawn、超时按进程组杀），可直接执行 `node tool/run_gates.mjs --smoke` 等门禁。
- 其他子项目：`cd web && npm ci && npx tsc --noEmit && npm run build`（冻结期只跟随数据）；`cd server/route_proxy && npm ci && npx tsc --noEmit`；`node --check tools/*.mjs tools/*.js`（tools CI 语法门禁；route_proxy 单测在 B10b 补）；`node tools/check_web_data.mjs`（Flutter↔web 数据契约）。

## 分层约定

- 分层边界以 `dart run tool/check_layers.dart` 为准：domain 零 Flutter 依赖、feature 之间禁止交叉 import、feature 只通过 `lib/data/providers.dart` 访问数据层。
- `lib/core/**` 是叶子基础设施层，禁止依赖 domain；`lib/shared/**` 仅依赖显式允许的层。
- 改分层/模块边界/公共接口前先读 `docs/architecture.md`，改完同步更新；关键架构决策写 `docs/decisions/NNNN-*.md`（ADR）；契约变更先改 `docs/contracts/*.md`。
- 共享文件（`data/providers.dart`、`core/theme/*`、`domain/models/*`、`lib/l10n/arb/*`、`shared/map/trail_map.dart`、`app/overlay_host.dart` 等）修改前先读 `docs/agent-workflow.md` §2；并行任务不得同时改同一共享文件或 golden 基准。
- 大文件优先按变更原因拆 section widget / 纯函数到 `ui/widgets/` 或 feature 内独立文件；不以单纯抽 `_buildXxx()` 作为拆分完成。

## 搜索与阅读

- 生成物不参与阅读/搜索：`lib/l10n/generated/**`、`lib/data/database/*.g.dart`、`test/golden/goldens/**`、`test/features/journal/{journal-evidence,journal-preview,journal-screen-preview,passport-golden}/**`。
- 现行架构看 `docs/architecture.md`；契约看 `docs/contracts/`；决策看 `docs/decisions/`；并行/自检清单看 `docs/agent-workflow.md`；历史计划/评审只看结论，不要按过期文档改代码。

## i18n（ARB）流程

- 人工维护 `lib/l10n/arb/app_zh.arb` / `app_en.arb` / `app_ja.arb` / `app_zh_Hant.arb`。
- **不要手工编辑** `lib/l10n/generated/**`、`lib/data/database/*.g.dart` 和伪语言 `lib/l10n/arb/app_zh_XA.arb`。
- 改完真实 ARB 后，在同一提交里执行：

```bash
dart run tool/i18n.dart pseudo
flutter gen-l10n
```

- CI 会校验 `lib/l10n/generated` 与 `app_zh_XA.arb` 是否最新；生成物在 `.gitattributes` 中已标记 `linguist-generated`；决策见 `docs/decisions/0002-i18n-generated-committed.md`。
- `docs/i18n-key-audit.md` 记录了 4 语言重复 key 盘点与合并候选；合并 key 时同步更新所有调用点并跑全量门禁。

## Web 与地图

- 开发预览走 Flutter web：`node tool/web_preview.mjs`（自动构建 `tools/globe-webview` 预览包再启动）或 `tool\use-flutter.cmd run -d chrome`。Flutter Web debug 预览下探索页地球默认用 iframe 嵌入参考地球（`web/globe_webview/` 为 gitignore 构建产物，`--dart-define=EXPLORE_GLOBE_WEBVIEW=false` 关闭并回原生；决策见 `docs/decisions/0014-dev-web-preview-globe-webview.md`，不影响 ADR-0004 的原生地图栈约定）。
- 仓库根 `web/`（Next.js）在 Flutter v1 冻结前**只跟随数据并保持可构建，不新增功能**；移植时按 `docs/page-transition-motion-design.md` 对拍。数据映射与漂移见 `docs/contracts/web-data-sync.md`；决策见 `docs/decisions/0003-web-frozen-data-only.md`。
- 地图统一走原生 `TrailMap`（`focustrail_flutter/lib/shared/map/trail_map.dart`），探索页与专注页共用同一引擎。原「3D 单一真源 `assets/webview/focus_map.html`」约定已作废：WebView 真 3D 栈（`focus_terrain_webview*.dart`、`assets/webview/`、桥接协议）于 2026-12-21 整体下线，不要在 Next.js 另写第三套实现。方案依据见 `docs/focus-session-map-visual-redesign.md`；参数契约见 `docs/contracts/trail-map.md`；决策见 `docs/decisions/0004-trailmap-native-only.md`。
- 预览盲区：`providers_web` 为内存态、不持久化；持久化/迁移类改动需要真机或集成测试验证。

## 提交卫生

- 不提交 `.temp/`、`gates_log/`、`build/`、`.dart_tool/`、截图产物、`node_modules/`、`.box-agent-scratch/` 等临时/构建文件。
- 工作区可能已有用户未提交改动；只添加本次任务涉及的文件，不回滚、不覆盖无关改动。
- 关键基线、行数验收或待办收口变化，同步更新 `docs/dev-iteration-speed-plan.md` 或对应 `docs/*.md`。
- 改文档后跑 `node tools/check_docs_links.mjs` 检查相对链接；历史文档（`docs/README.md` §3/§4）与已知断链走 allowlist，新文档必须 0 断链。
- 阶段四按 `docs/execution-plan-phase3.md` 的批次执行：每批独立验收、独立回滚；不把多个批次混在一个提交里。
