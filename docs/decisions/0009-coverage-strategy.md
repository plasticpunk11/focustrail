# ADR-0009：覆盖率策略采用 domain ratchet + diff coverage

- 状态：已接受并落地（2026-12-25；B5b 完成，domain floor 88.0% + diff coverage 告警）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[testing.md](../testing.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §5.1 / §25 / §0.1 #9

## 背景

2026-12-25 实测（`flutter test --coverage --exclude-tags golden`，745 用例全绿，6m21.6s）：整体行覆盖 63.2%（28,193/44,606，363 文件）、剔除生成物后手写 75.5%（24,302/32,173，358 文件）、domain 88.6%（4,883/5,514，65 文件）。分层：app 92.1%、core 83.2%、features 75.7%、data 66.9%（不含 `.g.dart`）、shared 49.4%、l10n 生成物 31.1%。lcov 只统计被测试 import 的文件（363/381 手写文件），真实整体覆盖率略低于上述值。CI 目前生成 coverage 但无阈值门禁。审计 v1.2 明确不建议设拍脑袋的全局 90%，建议 domain ratchet + 变更行覆盖。

## 决策

1. **domain ratchet**：以 2026-12-25 实测 88.6% 为基线，CI 设「不低于基线」的阈值（建议初始 floor 88.0%，留 0.6pp 测量波动；之后只升不降，每次批次后按实测上调）。不设全局 90% 硬阈值。
2. **diff coverage**：优先对变更行做覆盖检查（domain/data/core/shared 的新增/修改行），建议目标 ≥80%；初期作为建议/告警，稳定后对 domain 变更行阻断。具体实现见 B5b。
3. **不刷数字**：不为达标写无断言测试；低覆盖的纯数据模型/构造器不强制补测，优先补服务层与回归风险高的路径。
4. 覆盖率口径固定为 `flutter test --coverage --exclude-tags golden`；报告需注明日期、命令、是否含生成物。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 全局 90% 硬阈值 | 简单 | 诱导刷数字；shared/data 当前差距大，短期不可达 | 审计明确反对拍脑袋 90% |
| 不设门禁 | 零维护 | 覆盖率回退无感 | 已有实测基线，ratchet 成本低 |
| 按文件 100% | 严格 | 纯模型/生成物不现实 | 不务实 |

## 后果

- 正面：覆盖率只升不降；变更行有针对性保护；避免为数字写无效测试。
- 负面/代价：需要维护覆盖率解析脚本与基线；diff coverage 需要 git diff 与 lcov 映射。
- 后续动作：B5b 新增覆盖率检查脚本 + CI 门禁；每批完成后更新基线。
- 验证方式：`flutter test --coverage --exclude-tags golden`；`node tool/check_coverage.mjs --min-domain=88.0`（B5b 创建）；CI `analyze-and-test` 增加覆盖率检查步骤。
