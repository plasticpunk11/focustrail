# ADR-0006：data/providers 循环拆出 providers_platform.dart

- 状态：已接受（2026-12-25）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §4 / §6、[contracts/providers.md](../contracts/providers.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §3.2 / §6 P1-2

## 背景

当前 `lib/data/providers.dart` 导出 `derived_providers.dart`，而 `derived_providers.dart` 又 import `providers.dart` 取 `treksProvider` 等，形成导出/导入循环。Dart 允许库循环，但依赖图不干净；替换平台实现或做依赖分析时容易踩坑。审计 v1.2 建议拆出 `providers_platform.dart` 作为条件导出层，`providers.dart` 只做统一入口。

## 决策

1. 新建 `lib/data/providers_platform.dart`，内容为条件导出：
   ```dart
   export 'providers_web.dart' if (dart.library.io) 'providers_io.dart';
   ```
2. `lib/data/providers.dart` 只保留统一入口：
   ```dart
   export 'providers_platform.dart';
   export 'derived_providers.dart';
   ```
3. `derived_providers.dart` 改为 import `providers_platform.dart`（不再 import `providers.dart`）。
4. feature 仍只允许 import `lib/data/providers.dart`（`check_layers` 规则 9 不变）；不新增 feature 对 `providers_platform.dart` 的直接依赖。
5. 平台实现（io/web）继续各自定义同名 provider；新增 provider 先补 io/web（或 derived），再经 `providers.dart` 导出。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 保持现状（Dart 允许循环） | 零改动 | 依赖图有环；工具/分析易误报；替换平台实现易踩坑 | 修复成本仅 0.5 小时，收益明确 |
| 把 derived 合并进 providers_io/web | 少一个文件 | 派生逻辑重复两份，io/web 漂移 | 派生逻辑应平台无关 |
| 让 feature 直接 import providers_platform | 少一层导出 | 违反单一入口约定，feature 感知平台 | 规则 9 必须保持 |

## 后果

- 正面：文件级 SCC 只剩生成物；`providers.dart` 成为清晰统一入口；平台替换点集中。
- 负面/代价：多一个文件；需要同步更新 `derived_providers.dart` 的 import 与契约文档。
- 后续动作：B3 执行拆分；更新 `docs/contracts/providers.md` 的入口图。
- 验证方式：`dart run tool/check_layers.dart`；`flutter analyze`；`flutter test test/data test/app test/features`；`flutter test --exclude-tags golden`；`grep -rn "import 'providers.dart'" lib/data/derived_providers.dart` 应为空。
