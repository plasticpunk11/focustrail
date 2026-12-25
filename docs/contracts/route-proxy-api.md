# 契约：route_proxy API（Cloudflare Worker）

> 基线：`1a341fa`（2026-12-25）。源码真源：`server/route_proxy/src/index.ts`、`providers.ts`、`geo.ts`、`wrangler.toml`。
> 相关：[地图选点.md](../地图选点.md) §6、[review/route-spike-report.md](../review/route-spike-report.md)、[ADR-0007](../decisions/0007-route-proxy-stop-loss.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §18.3。

## 1. 当前实测清单：4 个端点

| 方法 | 路径 | 请求 | 成功响应 |
|---|---|---|---|
| `GET` | `/health` | 无 | `{ ok: true, featureEnabled: boolean }`（在 `FEATURE_ENABLED` 检查之前返回） |
| `POST` | `/v1/plan` | JSON `{ start: {lat, lon}, end: {lat, lon}, locale?: string }`；body ≤ 8192 字符 | `{ plan_id, selected_profile, distance_meters, ascent_meters, descent_meters, geometry: { type: "LineString", coordinates: [lat, lng, ele][] }, start: {lat, lon, snap_meters}, end: {lat, lon, snap_meters}, steps, warnings, attribution }` |
| `GET` | `/v1/geocode` | query `q`（1–120 字符）、`focus.lat`、`focus.lon`、`lang`、`limit`（1–8，默认 6） | `{ results: GeocodeResult[] }` |
| `GET` | `/v1/reverse-geocode` | query `lat`、`lon`（有限且在范围内）、`lang` | `{ result: GeocodeResult \| null }` |

- `/v1/plan` 自动 profile：先 `foot-hiking`；若结果城市特征高（`urbanShare >= 0.5`）或类步道占比低（`trailLikeShare < 0.1`）或首次失败，再试 `foot-walking`；最多 2 次上游调用。直线距离 `< 500m` → `same_point`；`> 80km` → `route_too_long`。
- 上游：HeiGIT ORS directions / Pelias；单次超时 7s；响应坐标统一 `[lat, lng, ele]`。
- 成功响应 `warnings` 可能包含 `snap_far`（起点/终点吸附 >150m）、`road_share_high`（城市道路占比 ≥0.5）；它们不是错误码。
- 日志脱敏：只记 requestId、耗时、状态、距离分桶、错误码、profile；不记原始坐标与用户标识。

## 2. 当前实测清单：12 个错误码

| 错误码 | 典型 HTTP | 触发 |
|---|---|---|
| `feature_disabled` | 503 | `FEATURE_ENABLED === "false"`（`/v1/*`） |
| `invalid_request` | 400 | body 非法/超 8192、坐标非法、geocode `q` 为空、reverse 坐标越界 |
| `not_found` | 404 | 未知路径 |
| `provider_unavailable` | 502 / 503 / 500 | 上游失败、缺少 `ORS_API_KEY`、未归类异常 |
| `route_too_long` | 422（或上游状态） | 直线 > 80km；ORS 2004 |
| `same_point` | 422 | 直线 < 500m |
| `no_path` | 404（或上游状态） | ORS 2009 / 2003 |
| `offline` | 502 | fetch 网络错误 |
| `timeout` | 504 | 上游 7s 超时（TimeoutError / AbortError） |
| `rate_limited` | 429（或上游状态） | 上游 429 |
| `quota_exhausted` | 403（或上游状态） | 上游 403 |
| `no_walkable_network` | 上游状态 | ORS 2010 |

错误响应体：`{ "error": { "code": "...", "message": "..." } }`。

## 3. 请求上限、CORS、限流现状与目标

| 项 | 现状（2026-12-25） | 目标（接线前） |
|---|---|---|
| 请求体上限 | 8192 字符（`parsePlanRequest`） | 保持；补测试 |
| 路线距离 | 500m–80km 直线 | 保持；补测试 |
| geocode 参数 | `q` 1–120、`limit` 1–8、`lang` 归一 | 保持；补测试 |
| 上游超时 | 7s，最多 2 次 | 保持 |
| CORS | B10b：白名单（`ALLOWED_ORIGINS`，默认 `https://focustrail-web.pages.dev` + `http://localhost:<port>` / `http://127.0.0.1:<port>` 本地预览）；非白名单不回显 `Access-Control-Allow-Origin`；`Vary: Origin` | 保持白名单；新增域名走 `ALLOWED_ORIGINS` |
| 限流 | B10b：单 IP 固定窗口（`RATE_LIMIT_PER_MINUTE`，默认 30/分钟，单 isolate 内存态）；超限返回 429 `rate_limited` | 生产级全局限流用 Cloudflare Rate Limiting 规则 |
| 鉴权/缓存 | 无 | 评估；至少限流 + 配额告警 |
| 开关 | `wrangler.toml` 已设 `FEATURE_ENABLED = "false"`（B10a 止损，ADR-0007 方案 A）；代码默认开启（`!== "false"`） | 默认关闭；接线前保持 false |
| 部署/客户端 | 已部署 `route_proxy.example.workers.dev`，secret 已配置；Flutter/web/tools 均无调用；`workers.dev` 大陆不可直连。B10a 已改配置并本地 `wrangler dev` 验证（`/health` → `featureEnabled:false`、`/v1/plan` → 503 `feature_disabled`）；线上重新部署需 Cloudflare 凭据（见 `docs/runbook-release-rollback.md` §1） | 先止损；自定义路线排期后加固 + 自定义域名 + 接线 |
| 测试/CI | `server-ci.yml` 跑 `npm ci && npx tsc --noEmit && npm test`（B10b 起）；`src/*.test.ts` 覆盖 `geo` / `providers` / `cors` / `rate_limit` / `parsePlanRequest` / 端点行为（Node 24 原生 TS 测试） | 保持；新增端点/错误码先补测试 |
| 自定义域名 | 未配置（`workers.dev` 大陆不可直连，见 `review/route-spike-report.md`） | 接线前绑定 Cloudflare 自定义域名并复测大陆可达性 |

## 4. 变更规则

1. 端点、错误码、请求/响应字段变更：先更新本文件与 `docs/地图选点.md` §6，再改实现与测试；保持错误码兼容，不静默改语义。
2. 密钥只走 Worker Secret（`ORS_API_KEY`），不进仓库、不进日志；日志不记原始坐标/用户标识。
3. 新增上游或切换供应商：封装在 `providers.ts`，保持客户端契约不变。
4. 接线前必须完成：CORS 白名单、限流、单测、CI、自定义域名；未完成前保持 `FEATURE_ENABLED=false` 或下线。
5. 不提交 `.dev.vars`、secret、部署凭据。

## 5. 验证方式

```bash
cd server/route_proxy
npx tsc --noEmit
npm test   # node --test src/*.test.ts（B10b）
```

- 止损验证（部署后）：`curl https://<worker>/health` 返回 `featureEnabled:false`；`curl -X POST https://<worker>/v1/plan` 返回 503 `feature_disabled`。
- 恢复验证：`FEATURE_ENABLED=true` 部署后，用合法 `start/end` 调 `/v1/plan`，检查 `selected_profile`、`geometry`、`warnings`。
- CI：`server-ci.yml` 已跑 `npm ci` + `npx tsc --noEmit`（B2）；B10b 加 `node --test` 单测步骤。
