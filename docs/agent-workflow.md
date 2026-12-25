# Agent 开发规范（并行边界 / 共享文件 / 自检清单）

> 适用对象：在本仓库工作的 AI Agent 与人类开发者。入口规则见 [../AGENTS.md](../AGENTS.md)；架构见 [architecture.md](architecture.md)；契约见 [contracts/](contracts/README.md)；测试见 [testing.md](testing.md)。
> 基线：`1a341fa`（2026-12-25）。本文不替代 `AGENTS.md`，而是把并行协作与自检清单写细。

## 1. 模块 owner 与并行边界

| 范围 | 目录 | 说明 |
|---|---|---|
| 组合根 | `lib/app/`、`lib/main.dart` | 路由/外壳/覆盖层宿主/主题装配；改动影响全 App |
| 基础设施 | `lib/core/` | 主题、通用组件、overlay、feedback、navigation、clock、纯工具 |
| 领域层 | `lib/domain/` | 纯 Dart 模型与服务；零 Flutter 依赖 |
| 数据层 | `lib/data/` | drift、repository、store、seed、content、providers |
| 共享层 | `lib/shared/` | map、painting、party（目标：overlay、notifications、l10n） |
| 功能模块 | `lib/features/<name>/` | 11 个 feature；每个 feature 自治，禁止交叉 import |
| 开发入口 | `lib/dev/` | 冒烟/POC，不打包进生产 |
| 多端/工具 | `web/`、`server/route_proxy/`、`tools/` | 冻结期 web 只跟随数据；route_proxy 先止损 |
| 文档/门禁 | `docs/`、`.github/workflows/`、`tool/` | 文档与 CI 门禁 |

- **可并行**：不同 feature 目录；feature 与 docs；web 与 server；tools 与 docs；测试补充与文档（不改同一文件）。
- **必须串行/单列任务**：共享文件（见 §2）、golden 基准更新、`pubspec*` / `package*.json`、`.github/workflows/*`、`dart_test.yaml`、`tool/check_layers.dart`、`tool/run_gates.mjs`、`assets/data/*.json`、`web/lib/data/*`（生成物）。
- **Golden 是共享资源**：同一时间只允许一个批次更新 golden；合并冲突时以最新基准重跑，不手工合并 PNG。
- **接口变更顺序**：先改契约文档（`docs/contracts/*.md`）→ 再改实现与调用点 → 再改测试；破坏性变更先写/更新 ADR。

## 2. 共享文件规则

| 共享文件/目录 | 规则 |
|---|---|
| `lib/data/providers.dart`、`providers_platform.dart`、`providers_io.dart`、`providers_web.dart`、`derived_providers.dart` | 新增/改名 provider 先改 [contracts/providers.md](contracts/providers.md)，再补 io/web/derived；feature 只 import `data/providers.dart`；不并行改同一文件 |
| `lib/core/theme/*` | 改 token 同步 `test/theme/design_tokens_test.dart`、golden、web CSS 对齐；保持 9 个颜色 token，不随意新增 |
| `lib/domain/models/*` | 改字段同步 repository、seed、测试、内容 schema（如涉及）；保持 `==`/`hashCode`/`copyWith`；不引入 Flutter |
| `lib/l10n/arb/*` | 4 份真实 ARB 同改；跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`；不手改生成物；合并 key 先看 `docs/i18n-key-audit.md` |
| `lib/shared/map/trail_map.dart` + 6 个 part | 改构造参数先改 [contracts/trail-map.md](contracts/trail-map.md)；保持 part 结构；跑地图测试 + golden |
| `lib/shared/overlay/overlay_controller.dart`、`lib/shared/overlay/overlay_motion.dart`、`lib/shared/overlay/overlay_presentation.dart`、`lib/app/overlay_host.dart` | 按 [contracts/overlay.md](contracts/overlay.md) 改 4 处；不改 `AppOverlay` 载荷 |
| `lib/app/router.dart`、`lib/app/app_shell.dart` | 改 Tab/外壳需同步 `AppTab`、测试与 `architecture.md` §3；不新增覆盖层路由 |
| `assets/data/*.json`、`assets/data/l10n/**` | Flutter 侧是唯一真源；改完跑 `dart run tool/i18n.dart check-content`、`test/data/catalog_test.dart`、`content_overlay_test.dart`；同步 web 数据 |
| `web/lib/data/*` | 生成物，不手工编辑；由 `web/scripts/sync-data.mjs` 从 Flutter 复制 |
| `.github/workflows/*`、`dart_test.yaml`、`tool/*` | 一次只改一个 workflow/门禁文件；改完本地跑对应命令；不并发改同一文件 |
| 生成物 `lib/l10n/generated/**`、`app_zh_XA.arb`、`*.g.dart` | **禁止手改**；改源后重新生成并同提交 |

## 3. 按改动类型的自检清单

### 文案 / ARB
- [ ] 4 份真实 ARB 同步（`zh` / `en` / `ja` / `zh_Hant`），key 对齐。
- [ ] `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`，生成物同提交。
- [ ] `dart run tool/i18n.dart`、`dart run tool/i18n.dart check-content`。
- [ ] 相关 i18n/overflow 测试 + 需要时 locale golden。

### 主题 / 视觉
- [ ] 只从 `DesignTokens` 派生颜色；不引入默认蓝紫/Material 配色。
- [ ] `test/theme/design_tokens_test.dart`、相关 widget 测试、golden（Windows 参考）。
- [ ] 视觉变更说明预期；不盲目 `--update-goldens`。

### 数据 / 迁移
- [ ] 递增 `schemaVersion`，迁移分支幂等（`_addColumnIfMissing` / `_tableExists`）。
- [ ] 补 `test/data/database_test.dart` 迁移用例；不手改 `app_database.g.dart`。
- [ ] 更新 [contracts/data-schema.md](contracts/data-schema.md) 与 `lib/data/README.md`。
- [ ] 真机/集成验证持久化（Web 预览不持久化）。

### 内容 JSON / 覆盖层
- [ ] 改 `assets/data/*.json` 或 `l10n/<locale>/`；结构字段不进覆盖层。
- [ ] `dart run tool/i18n.dart check-content`；`test/data/catalog_test.dart`、`content_overlay_test.dart`。
- [ ] 同步 web 数据（`node web/scripts/sync-data.mjs`）并检查 diff。

### Provider / 数据入口
- [ ] 先改 [contracts/providers.md](contracts/providers.md)；补 io/web/derived。
- [ ] feature 只 import `data/providers.dart`；`dart run tool/check_layers.dart`。
- [ ] `test/data`、`test/app`、相关 feature 测试；parity 测试。

### 覆盖层
- [ ] 改 `AppOverlay` 子类 / `OverlayHost` 分支 / `overlayMotionOf` / `overlayFrameKey` / 语义标题。
- [ ] 更新 [contracts/overlay.md](contracts/overlay.md) 与测试；不注册路由；不用 Material dialog/sheet。
- [ ] `test/core/overlay_controller_test.dart`、`test/app/overlay_stage_test.dart`、相关 golden。

### 地图 / 地球
- [ ] 先改 [contracts/trail-map.md](contracts/trail-map.md)（如改构造参数）。
- [ ] feature 不直接 import `maplibre_gl`；保持 `part` 结构。
- [ ] `test/shared/map`、`test/features/explore`、`test/features/focus_session`、相关 golden。

### Feature UI / 拆分
- [ ] 只动一个 feature/一个文件；按变更原因拆 section widget/纯函数，不单纯抽 `_buildXxx()`。
- [ ] 不跨 feature import；不 feature→app；数据只经 `providers.dart`。
- [ ] 该 feature 测试 + 相关 golden；`fn_scan` 观察大函数。

### 测试 / 门禁
- [ ] 不删除/弱化既有测试；新增测试放对应层；测试专用实现放 `test/support/`。
- [ ] 手动测试打 `manual` tag；CI 默认 `--exclude-tags golden,manual`（B5a 已落地）。
- [ ] 改 CI 后本地跑对应命令；golden 失败产物路径 `test/**/failures/`。

### web / route_proxy / tools
- [ ] web：冻结期只跟随数据；`npm ci`、`npx tsc --noEmit`、`npm run build`、`sync-data` diff。
- [ ] route_proxy：`npx tsc --noEmit`；不提交 secret；未接线前保持 `FEATURE_ENABLED=false`。
- [ ] tools：`node --test` / `node --check`；一次性脚本标注用途。

### 发布 / 合规
- [ ] 图标/签名/隐私清单/许可/错误边界/回滚 runbook 按 B9 清单核对。
- [ ] 密钥/keystore/商店凭据不进仓库；CI 用 Secret。

## 4. 验证命令速查

在 `focustrail_flutter/` 下：

```bash
dart run tool/check_layers.dart
flutter analyze
dart format --output=none --set-exit-if-changed lib test tool
flutter test --exclude-tags golden
flutter test --tags golden
node tool/run_gates.mjs --smoke
node tool/run_gates.mjs --skip-builds
node tool/run_gates.mjs
```

其他子项目：

```bash
cd web && npm ci && npx tsc --noEmit && npm run build
node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data
cd server/route_proxy && npm ci && npx tsc --noEmit
node --check tools/*.mjs tools/*.js
node tools/check_docs_links.mjs
node tools/check_web_data.mjs
# route_proxy 单测在 B10b 补
```

## 5. 禁止事项

1. 不手工编辑生成物：`lib/l10n/generated/**`、`lib/l10n/arb/app_zh_XA.arb`、`lib/data/database/*.g.dart`。
2. 不违反分层：feature 交叉 import、feature→app、feature 直连 `data/` 其他文件、`core→domain`（目标 0）、`domain` 引 Flutter/l10n。
3. 不在 feature 使用 `Scaffold` / `ScaffoldMessenger` / `SnackBar` / `showDialog` / `showModalBottomSheet` / `showShadDialog` / `showShadSheet`；不注册覆盖层路由。
4. 不提交 secrets、keystore、`.env`、临时/构建文件（`.temp/`、`gates_log/`、`build/`、`.dart_tool/`、`node_modules/`、`.box-agent-scratch/`、截图产物）。
5. 不并发跑两个 `flutter test` / `flutter build`；不为 CI 变绿盲目更新 golden；不删除/弱化测试。
6. 不把历史文档当现行规范；不写死可派生数字；不虚构未测数据；未测项写「未测/无基线」。
7. 不擅自推翻审计 §11 已确认决策；冲突先标「待确认」并给选项。
8. 不回滚/覆盖工作区已有无关改动；不提交 commit/push，除非用户明确要求。

## 6. 交接/PR 自检

- [ ] `git status --short` 只包含本次任务文件；无临时/生成物误入。
- [ ] 改边界/契约/测试策略时，已更新 `docs/architecture.md`、对应 README/契约/ADR。
- [ ] 相关测试 + 全量非 Golden（+ 需要时 Golden）通过；记录命令与结果。
- [ ] 说明回滚方式（revert commit / 恢复配置 / 重新部署）。
- [ ] 未测项与风险已写明。
