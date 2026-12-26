# ADR-0010：测试分层与手动测试标记（manual tag）

- 状态：已接受并落地（2026-12-25；B5a 完成）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[testing.md](../testing.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §5 / §6 P1-5 / §13

## 背景

当前测试分层为 `test/domain`（32 文件）、`test/features`（49 + 1 harness）、`test/data`（10）、`test/shared`（10）、`test/app`（5）、`test/core`（6）、`test/golden`（4）、`test/theme`（1）、`test/widget_test.dart`（1），共 128 个 dart 文件；非 Golden 745 用例（6m20s 冷）、Golden 18 用例（2m51s 冷）。3 个 `JOURNAL_*` 预览/证据测试（`journal_visual_preview_test` / `journal_screen_preview_test` / `journal_evidence_capture_test`）默认直接 return，在 CI 中显示为通过，形成假绿；CI golden 失败产物只上传 `test/golden/failures/`，漏掉 `test/features/journal/passport_golden_test.dart` 的 `test/features/journal/failures/`。无 `integration_test/` 目录（pubspec 已有依赖）。

## 决策

1. 测试分层固定为：Unit（domain/data/core/shared）、Widget/流程（features/app）、Contract（内容/跨端/API）、Golden（Windows 参考）、Integration（真机/模拟器冒烟）、Manual（截图/证据工具）。
2. 3 个 `JOURNAL_*` 测试加 `@Tags(['manual'])`，在 `dart_test.yaml` 声明 `manual` tag；CI 默认 `--exclude-tags golden,manual`；本地需要时显式 `flutter test --tags manual --dart-define=JOURNAL_*=true`。
3. Golden 更新政策：只有确认视觉变更是预期时才更新基准；更新命令 `flutter test --update-goldens --tags golden`（Windows 参考环境）；golden 变更与代码同提交，并在 PR 说明原因；不为了 CI 变绿盲目更新。
4. CI golden 失败产物上传路径改为 `focustrail_flutter/test/**/failures/`，覆盖所有 golden 测试。
5. 补 1 条 integration 冒烟（首启 → 专注 → 结算 → 重启恢复），覆盖 Web 预览内存态不持久化的盲区；无设备环境时标记为手动/定时任务。
6. 不引入启发式 `--changed` 测试选择（DX 计划已评估不启用）；用文档化的「改 X 跑哪些测试」映射（见 `docs/testing.md`）。
   - 适用范围（2026-12-27，[ADR-0012](0012-incremental-gate-strategy.md)）：CI 与总体测试口径继续全量兜底；本地 `--changed` 补充「显式路径映射并集 ∪ import/part 反向依赖闭包 + 文件/用例双封顶」的确定性选测，不属于启发式选测。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 把 3 个手动测试移到 `test/manual/` | 物理隔离清晰 | 移动文件/相对路径/截图目录需调整 | tag 改动更小，且可保留现有目录 |
| 删除手动预览测试与 43 张 PNG | 仓库更小 | 失去视觉走查/证据工具 | 仍有验收价值，保留但标记 manual |
| 保留空跑 | 零改动 | 假绿、基准腐烂 | 测试诚实性优先 |

## 后果

- 正面：CI 不再把空跑当通过；golden 失败产物完整；手动测试可按需运行；测试选择有文档。
- 负面/代价：需要改 `dart_test.yaml`、3 个测试文件与 CI；integration 冒烟需要设备/模拟器环境。
- 后续动作：B5a manual tag + CI 排除 + 失败产物路径；B5b 覆盖率 ratchet；B5d integration 冒烟。
- 验证方式：`flutter test --exclude-tags golden,manual`；`flutter test --tags golden`；`flutter test --tags manual --dart-define=JOURNAL_PREVIEW=true`（按需）；CI 失败时检查 `test/**/failures/` 产物。
