# ADR-0003：web/ 冻结期只跟随数据，不新增功能

- 状态：已接受（2026-12-25）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §1、[contracts/web-data-sync.md](../contracts/web-data-sync.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §6 P0-2 / P1-6

## 背景

仓库根 `web/` 是 Next.js 16 静态导出（Cloudflare Pages），定位为 Flutter v1 完成后的上线网页版；`focustrail_flutter/web/` 是 Flutter 开发预览，两者职责不同。当前 `web/` 处于冻结期：只跟随 Flutter `assets/data` 的数据并保持可构建，不新增功能。审计 v1.2 发现 `web/` 无 CI、`web/lib/data/routes.json` 与 `trail_landmarks.json` 已与 Flutter 真源漂移，且 `achievements.json` / `encounters.json` 无代码引用。冻结期允许加 CI（只 typecheck / build / 数据同步校验），不改功能。

## 决策

1. Flutter v1 冻结前，`web/` **不新增功能**；只允许：数据同步、构建修复、CI 门禁、安全/合规小修（如 `track.js` 校验、安全头）。
2. Flutter `assets/data/**` 是唯一数据真源；`web/lib/data/**` 由 `web/scripts/sync-data.mjs` 复制，**不手工编辑**。
3. 冻结期 CI 允许且要求：`npm ci`、`npx tsc --noEmit`、`npm run build`、`node scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`。
4. 清理无引用的 `achievements.json` / `encounters.json`；`planet-tiles.json` 仍被 `web/lib/map-style.ts` 等引用，保留并纳入同步契约。
5. 移植到 Flutter 对拍时按 `docs/page-transition-motion-design.md` 执行；不在 Next.js 另写第三套地图实现。
6. 相关决策：`docs/globe-baseline` 75 MB 暂不迁 LFS（审计 §11）；后续基线图压缩/归档，不为此单独立项。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 继续在 web/ 做功能对齐 | 网页版更快可用 | 双端功能/数据/测试分叉，维护成本翻倍 | 产品策略是 Flutter 真源、web 后置移植 |
| 直接删除 web/ | 仓库更干净 | 失去上线网页版资产与 SEO 页面 | 上线网页版仍是目标 |
| 冻结期完全不动 web/ | 零风险 | 数据继续漂移、构建可能腐烂 | 允许只加 CI 与数据同步，风险低 |

## 后果

- 正面：数据漂移可被 CI 发现；web 构建不腐烂；Flutter 真源不被双端分叉拖累。
- 负面/代价：网页版功能暂时落后；需要维护同步脚本与 CI。
- 后续动作：B2 补 web CI + 修 `routes.json` / `trail_landmarks.json` 漂移；B11 处理 `track.js` 校验与安全头。
- 验证方式：`cd web && npm ci && npx tsc --noEmit && npm run build`；`node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data`。
