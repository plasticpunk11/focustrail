# FocusTrail 仓库规则

本文件适用于整个仓库。产品功能真源是 `focustrail_flutter/`；`web/` 是 Flutter 完成后移植的上线网页版。
更完整的决策与验收依据见 `docs/dev-iteration-speed-plan.md` 和 `focustrail_flutter/README.md`。

## 工具链

- Flutter 固定 **3.47.9**（Dart 3.13.7）。进入 `focustrail_flutter/` 后优先用项目 wrapper：
  - PowerShell：`. .\tool\use-flutter.ps1`
  - cmd：`tool\use-flutter.cmd <flutter 子命令>`
- 其他机器可通过 `FOCUSTRAIL_FLUTTER_SDK` 指定 3.47.9 SDK 根目录。
- 不要混用 PATH 上其他版本的 Flutter；`tool/run_gates.mjs` 会在开始时校验 SDK 与 `.dart_tool/version`。

## 验证节奏

在 `focustrail_flutter/` 下执行：

```bash
node tool/run_gates.mjs --smoke        # 日常改动的快速验证
node tool/run_gates.mjs --skip-builds  # 提交前全量门禁（含测试与 golden，不构建）
node tool/run_gates.mjs                # 发布前全量门禁（含 Web/APK 构建）
```

- 不要并发跑两个 `flutter test` / `flutter build`；`.dart_tool` 构建锁会互相阻塞。
- golden 以 Windows 基准为准；只有确认视觉变更是预期时才更新基准。
- 测试专用实现放 `test/support/`，不要放回 `lib/`。

## 分层约定

- 分层边界以 `dart run tool/check_layers.dart` 为准：domain 零 Flutter 依赖、feature 之间禁止交叉 import、feature 只通过 `lib/data/providers.dart` 访问数据层。
- `lib/core/**` 是叶子基础设施层，禁止依赖 domain；`lib/shared/**` 仅依赖显式允许的层。
- 大文件优先按变更原因拆 section widget / 纯函数到 `ui/widgets/` 或 feature 内独立文件；不以单纯抽 `_buildXxx()` 作为拆分完成。

## i18n（ARB）流程

- 人工维护 `lib/l10n/arb/app_zh.arb` / `app_en.arb` / `app_ja.arb` / `app_zh_Hant.arb`。
- **不要手工编辑** `lib/l10n/generated/**`、`lib/data/database/*.g.dart` 和伪语言 `lib/l10n/arb/app_zh_XA.arb`。
- 改完真实 ARB 后，在同一提交里执行：

```bash
dart run tool/i18n.dart pseudo
flutter gen-l10n
```

- CI 会校验 `lib/l10n/generated` 与 `app_zh_XA.arb` 是否最新；生成物在 `.gitattributes` 中已标记 `linguist-generated`。
- `docs/i18n-key-audit.md` 记录了 4 语言重复 key 盘点与合并候选；合并 key 时同步更新所有调用点并跑全量门禁。

## Web 与地图

- 开发预览走 Flutter web：`tool\use-flutter.cmd run -d chrome`。
- 仓库根 `web/`（Next.js）在 Flutter v1 冻结前**只跟随数据并保持可构建，不新增功能**；移植时按 `docs/page-transition-motion-design.md` 对拍。
- 地图统一走原生 `TrailMap`（`focustrail_flutter/lib/shared/map/trail_map.dart`），探索页与专注页共用同一引擎。原「3D 单一真源 `assets/webview/focus_map.html`」约定已作废：WebView 真 3D 栈（`focus_terrain_webview*.dart`、`assets/webview/`、桥接协议）于 2026-12-21 整体下线，不要在 Next.js 另写第三套实现。方案依据见 `docs/focus-session-map-visual-redesign.md`。
- 预览盲区：`providers_web` 为内存态、不持久化；持久化/迁移类改动需要真机或集成测试验证。

## 提交卫生

- 不提交 `.temp/`、`gates_log/`、`build/`、`.dart_tool/`、截图产物、`node_modules/`、`.box-agent-scratch/` 等临时/构建文件。
- 工作区可能已有用户未提交改动；只添加本次任务涉及的文件，不回滚、不覆盖无关改动。
- 关键基线、行数验收或待办收口变化，同步更新 `docs/dev-iteration-speed-plan.md` 或对应 `docs/*.md`。
