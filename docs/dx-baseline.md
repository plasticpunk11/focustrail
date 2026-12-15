# DX 基线（自动生成）

> 测量时间：2026-12-15T04:07:44.327Z
> SDK：3.47.9 / Dart 3.13.7
> 生成命令：`node tool/measure_dx.mjs --quick`（在 `focustrail_flutter/` 下）
> 本文件的自动测量段由脚本覆盖生成；**手工项（热重载）重跑不会被脚本填充，请勿把手工数据写在此文件内**。

## 自动测量（机器计时，可复现）

| 指标 | 实测 | 目标（§9.1） | 判定 | 日志 |
|---|---|---|---|---|
| analyze --no-pub | 51.0s | ≤25s | 未达标 | focustrail_flutter\gates_log\2026-12-15T04-04-40-164Z-measure-analyze.log |
| 单文件测试 bottom_nav_test.dart | 21.6s | ≤20s | 未达标 | focustrail_flutter\gates_log\2026-12-15T04-05-31-115Z-measure-single-test.log |
| 日常验证 --smoke（3 文件） | 111.6s | <60s | 未达标 | focustrail_flutter\gates_log\2026-12-15T04-05-52-755Z-measure-smoke.log |

## 需人工测量（脚本不自动填，绝不编造）

| 指标 | 值 | 测量方法 |
|---|---|---|
| 热重载 P50（5 次） | 待测 | `tool\use-flutter.cmd run -d chrome` 后改一行 Dart，秒表记「保存→界面更新」5 次取中位数 |
| 热重载 P90 | 待测 | 同上，取第 90 百分位 |
| 连续 3 次热重载 SDK 指纹 | 待测 | 每次后看 `.dart_tool/version` 是否恒为 3.47.9（P0-2 已用 analyze 连续验证通过） |

## 口径说明

- `gates-no-build` = `run_gates --skip-builds`：跑 analyze/format/check-layers/tests/golden，**不含** web/apk 构建；串行执行。
- `--quick` 会跳过 `gates-no-build`，日常只跑前三项。
- 热重载无法由脚本可靠计时（需人工观察界面更新时刻），故不自动测量；在 P0-3 手工填入前，任何「整体提速 X%」都不成立（§13.4）。
- ⚠️ 环境噪音：若日志出现 `磁盘空间不足 / errno 112 / output.dill writeFrom failed`，说明 C 盘写满导致 dart 编译器失败，`flutter test` 会卡在 loading 后超时——本轮数字全部作废。先释放磁盘空间再重测。判定以「达标/未达标」为准，跨轮对比须在相近负载下多测取中位数，勿用单轮数字推导趋势（§9.1 / §13.4）。

## 受影响测试选择（P1-6）评估结论：不启用

计划要求 `--changed` 上线前回放历史提交验证 **0 漏检**，否则不交付。评估后决定**不启用**，维持 `--smoke` + 全量门禁两级：

1. 验证 0 漏检需对每个历史提交 checkout 后跑「启发式选出集」与「全量」两轮对比；当前 101 测试文件 / 509 例，每轮都要在 3.47.9 下重新编译，成本不可接受，且属一次性投入、无法随每次提交持续保证。
2. 本轮刚做 P1-4 文件迁移（`lib/dev/` → `test/support/`）与字体删除，历史提交的树结构与当前不一致，回放样本失真，无法作为可信的 0 漏检证据。
3. 启发式一旦误判就会漏测，代价（漏过回归）远高于收益（省几分钟），符合计划「宁可不做」的取舍。

`run_gates.mjs` 现仅提供 `--smoke` / `--skip-golden` / `--skip-builds`；日常 `--smoke`，提交前全量，边界清晰、无漏测风险。
