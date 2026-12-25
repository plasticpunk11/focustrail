# ADR-0005：core ↔ domain 按层搬迁，不改 AppOverlay 载荷

- 状态：已接受并落地（2026-12-25；B4.1–B4.6 完成，`core→domain = 0`，`domain→core = 1`，allowlist 已删除）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §2 / §4 / §9、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §3.2 / §6 P1-1 / §11

## 背景

`core` 名义上是叶子基础设施层，但当前有 8 处 `core → domain` import（5 个文件在 `tool/core_domain_allowlist.txt`），同时 `domain → core` 有 6 处（`date_key` / `format`），形成真实循环。审计 v1.2 对比了「按层搬迁」与「overlay 载荷纯值化」两种修法，结论是搬迁风险最低、无行为变更；§11 已确认归属：`date_key`/`format` → `domain/support/`；`AppLocalePref` → `core/l10n/app_locale_pref.dart`；`focus_tag_label` → `shared/l10n/`；`overlay_controller` + `overlay_motion` → `shared/overlay/`；`notification_service*` + `notification_providers` → `shared/notifications/`。

## 决策

按文件小步搬迁，每步只移动文件 + 改 import，不改业务逻辑与 `AppOverlay` 载荷：

| 动作 | 文件 | 目标 |
|---|---|---|
| 纯工具归 domain | `core/utils/date_key.dart`、`core/utils/format.dart` | `domain/support/`（`core/utils/` 清空后删除） |
| 枚举归 core 纯文件 | `domain/models/enums.dart` 中的 `AppLocalePref` | `core/l10n/app_locale_pref.dart`（纯 Dart，无 Flutter） |
| 文案适配归 shared | `core/l10n/focus_tag_label.dart` | `shared/l10n/` |
| 覆盖层状态归 shared | `core/overlay/overlay_controller.dart`、`core/navigation/overlay_motion.dart`（可选 `overlay_presentation.dart`） | `shared/overlay/` |
| 通知适配归 shared | `core/services/notification_service*.dart`、`notification_providers.dart` | `shared/notifications/`（`notification_permission.dart`、`pending_schedule_departure.dart` 留 core） |
| 清理 | `tool/core_domain_allowlist.txt` | 删除；`core→domain = 0`，`domain→core ≤ 1`（`AppLocalePref` 向下依赖） |

约束：`features` 仍只通过 `data/providers.dart` 访问数据层；`notification_service*` 不迁 `data/`（会违反规则 9）；`AppOverlay` 载荷字段不变。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| overlay 载荷纯值化（把 domain 模型移出 core） | 理论上 core 更纯 | 改动大、触及覆盖层载荷与序列化，行为风险高 | 搬迁即可消除循环，风险最低 |
| 保留 allowlist 永久豁免 | 零改动 | core 永远依赖 domain，无法独立抽包/测试 | 与「core 是叶子层」目标冲突 |
| 把 `date_key`/`format` 复制到 domain | 不改 core 调用点 | 两份实现漂移 | 单一真源优先 |

## 后果

- 正面：`core` 真正成为叶子层；依赖图无环；`check_layers` 规则 11 无豁免；domain 可独立单测。
- 负面/代价：一次跨多文件的 import 调整；需要按文件小步提交并跑全量测试；`domain → core` 保留 1 条向下依赖（`AppLocalePref`）。
- 后续动作：B4.1–B4.5 分步搬迁；B4.6 删除 allowlist；每步跑 `check_layers` + analyze + 相关测试 + 全量非 Golden。
- 验证方式：`dart run tool/check_layers.dart`；`flutter analyze`；`flutter test --exclude-tags golden`；`flutter test --tags golden`；`grep -rn "core/overlay/overlay_controller\|core/services/notification_service\|core/utils/date_key\|core/utils/format" lib` 应无残留（除目标路径）。
