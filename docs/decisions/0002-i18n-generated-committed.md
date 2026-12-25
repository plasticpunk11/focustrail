# ADR-0002：i18n 生成物入库 + CI 新鲜度校验

- 状态：已接受（2026-12-25）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §6、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §1.3 / §5.1 / §15

## 背景

项目维护 4 份人工 ARB（`app_zh.arb` / `app_en.arb` / `app_ja.arb` / `app_zh_Hant.arb`，各 1,203 key，2026-12-25 审计口径），另有伪语言 `app_zh_XA.arb` 与 `lib/l10n/generated/**` 由工具生成。生成物入库让 CI 能用 `git diff --exit-code` 校验新鲜度，也让本地无需先跑生成即可编译；代价是 28,410 行生成代码进入仓库，搜索时产生噪音。DX 计划已评估「拆分/不入库」收益低，结论是保留入库并通过搜索排除与 CI 校验管理。

## 决策

1. 4 份真实 ARB 人工维护；`app_zh_XA.arb` 与 `lib/l10n/generated/**` **由工具生成、禁止手改**。
2. 生成物**入库**；改完真实 ARB 后在同一提交执行：
   ```bash
   dart run tool/i18n.dart pseudo
   flutter gen-l10n
   ```
3. CI 校验：`flutter gen-l10n` 后 `git diff --exit-code -- lib/l10n/generated`；`dart run tool/i18n.dart pseudo` 后 `git diff --exit-code -- lib/l10n/arb/app_zh_XA.arb`；另跑 `dart run tool/i18n.dart`（裸中文字面量基线）与 `check-content`（覆盖层）。
4. 生成物在 `.gitattributes` 标记 `linguist-generated`；阅读/搜索时排除 `lib/l10n/generated/**`（见 `AGENTS.md` 与 `.vscode/settings.json` 目标）。
5. `domain` / `data` 禁止 import `l10n/**`（`check_layers` 规则 10）；领域层只产出类型化值。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 生成物不入库，构建前生成 | 仓库更小、搜索更干净 | CI/本地每次先跑生成；无法用 diff 校验新鲜度；离线构建多一步 | 新鲜度校验与可复现构建优先 |
| 运行时加载 ARB，不生成 Dart | 改文案无需编译 | 失去类型安全与编译期 key 校验；性能/复杂度上升 | 现有 gen-l10n 类型安全收益更大 |
| 拆分 `l10n/generated` 按 feature | 单文件更小 | 生成器产物结构不可控；维护成本高 | DX 计划已结论不拆 |

## 后果

- 正面：文案 key 编译期校验；CI 能发现「改了 ARB 没重新生成」；4 语言对齐可机器检查。
- 负面/代价：生成物占仓库体积与搜索噪音；每次改 ARB 必须同提交生成物。
- 后续动作：B1 文档/索引已记录流程；B11 补 `.vscode` 搜索排除；不手工编辑生成物。
- 验证方式：`dart run tool/i18n.dart`；`dart run tool/i18n.dart check-content`；`flutter gen-l10n && git diff --exit-code -- lib/l10n/generated`；`dart run tool/i18n.dart pseudo && git diff --exit-code -- lib/l10n/arb/app_zh_XA.arb`。
