# ADR-0007：route_proxy 先止损，接线前再加固

- 状态：已接受并落地（2026-12-25；B10a 采用方案 A：`FEATURE_ENABLED="false"`；B10b 代码加固已完成，自定义域名与自定义路线排期待确认）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[contracts/route-proxy-api.md](../contracts/route-proxy-api.md)、[地图选点.md](../地图选点.md)、[review/route-spike-report.md](../review/route-spike-report.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §6 P1-7 / §11

## 背景

`server/route_proxy` 是 Cloudflare Worker（ORS/Pelias 代理），已部署到 `route_proxy.example.workers.dev` 且 secret 已配置，但 Flutter / web / tools 均无客户端调用；`workers.dev` 大陆不可直连（见 `docs/review/route-spike-report.md`）。当前 CORS 为 `*`、无限流/鉴权/缓存、无测试/CI，`FEATURE_ENABLED` 在 `wrangler.toml` 中被注释、代码默认开启。审计 v1.2 建议先做零成本风险消除，等自定义路线排期时再加固 + 接线 + 自定义域名。

## 决策

1. **立即止损**：将 `FEATURE_ENABLED` 设为 `"false"`（或在确认近期不做自定义路线时下线 Worker），使 `/v1/*` 返回 `feature_disabled`，避免配额被滥用。
2. **接线前必须完成**：CORS 白名单、限流（Cloudflare Rate Limiting 或 Worker 令牌桶）、请求体上限（已有 8192）、`providers.ts` / `geo.ts` / `parsePlanRequest` 单测、`tsc --noEmit` CI、自定义域名（大陆可达性）。
3. 止损方式二选一（待确认）：
   - A（推荐）：保留部署，`FEATURE_ENABLED="false"`，可逆、可随时恢复；
   - B：`wrangler delete` 下线 Worker，零配额风险，但重新上线需重新部署与配置 secret。
4. 自定义路线排期确认前，不投入完整加固；排期确认后按 B10b 执行。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 保持现状（默认开启、CORS `*`） | 零改动 | 配额滥用/维护成本；无客户端却暴露 | 与「不为未使用服务付维护费」冲突 |
| 立即完整加固 | 一步到位 | 1 天投入，但功能未排期，可能白做 | 先止损，排期确认后再加固 |
| 直接删除代码 | 仓库干净 | 自定义路线方案与 spike 结论仍在，重写成本高 | 保留代码，只关开关/下线 |

## 后果

- 正面：消除未使用服务的配额/滥用风险；把投入推迟到需求确认后。
- 负面/代价：若近期要做自定义路线，需要先恢复开关并完成加固；`/health` 仍可访问（返回 `featureEnabled: false`）。
- 后续动作：B10a 止损；B10b 加固（待排期）；更新 `docs/contracts/route-proxy-api.md` 的「现状/目标」。
- 验证方式：`cd server/route_proxy && npx tsc --noEmit`；部署后 `curl https://<worker>/health` 应返回 `featureEnabled:false`；`curl -X POST https://<worker>/v1/plan` 应返回 503 `feature_disabled`。
