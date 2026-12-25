# 发布与回滚 Runbook

> 基线：`1a341fa`（2026-12-25）。适用：web（Cloudflare Pages）、route_proxy（Cloudflare Worker）、Flutter 移动端（Android/iOS）。
> 相关：[contracts/route-proxy-api.md](contracts/route-proxy-api.md)、[ADR-0007](decisions/0007-route-proxy-stop-loss.md)、[ADR-0008](decisions/0008-release-readiness-compliance.md)、[contracts/data-schema.md](contracts/data-schema.md)。

## 1. route_proxy（Cloudflare Worker）

### 1.1 止损（默认状态：`FEATURE_ENABLED = "false"`）

`server/route_proxy/wrangler.toml` 的 `[vars]` 已设 `FEATURE_ENABLED = "false"`（ADR-0007 方案 A，可逆）。部署后：

```bash
curl -s https://route_proxy.example.workers.dev/health
# 期望：{"ok":true,"featureEnabled":false}
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://route_proxy.example.workers.dev/v1/plan \
  -H 'content-type: application/json' -d '{"start":{"lat":30,"lon":120},"end":{"lat":30.1,"lon":120.1}}'
# 期望：503（响应体 error.code = feature_disabled）
```

本地降级验证（无需 Cloudflare 凭据）：

```bash
cd server/route_proxy
npm ci
npx tsc --noEmit
npx wrangler dev --port 8787 --ip 127.0.0.1
# 另开终端：curl http://127.0.0.1:8787/health → featureEnabled:false
#           curl -X POST http://127.0.0.1:8787/v1/plan → 503 feature_disabled
```

### 1.2 恢复服务（自定义路线排期确认后）

1. B10b 代码加固已完成（CORS 白名单、单 IP 限流、单测、CI）；恢复前还需完成外部项：绑定 Cloudflare 自定义域名并复测大陆可达性（`workers.dev` 大陆不可直连）。
2. 将 `wrangler.toml` 的 `FEATURE_ENABLED` 改为 `"true"`（或移除该变量，代码默认开启）。
3. 部署：`cd server/route_proxy && npx wrangler deploy`（需 Cloudflare 登录凭据；`ORS_API_KEY` 走 Worker Secret，不进仓库）。
4. 验证：`/health` 返回 `featureEnabled:true`；用合法起终点调 `/v1/plan`，检查 `selected_profile`、`geometry`、`warnings`。
5. 回滚：把 `FEATURE_ENABLED` 改回 `"false"` 并重新部署上一版本。

### 1.3 下线 Worker（方案 B，仅在确认长期不做时）

```bash
cd server/route_proxy && npx wrangler delete
```

重新上线需重新 `wrangler deploy` 并 `npx wrangler secret put ORS_API_KEY`。

## 2. web（Cloudflare Pages）

- 部署：`cd web && npm ci && npm run deploy`（`wrangler pages deploy out --project-name focustrail-web`，手动）。
- 回滚：在 Cloudflare Pages 控制台把生产部署切回上一个成功版本，或本地 `git checkout <上一版本>` 后重新构建部署。
- 数据同步：部署前 `node web/scripts/sync-data.mjs && git diff --exit-code -- web/lib/data` 必须无差异（CI 已校验）。

## 3. Flutter 移动端

### 3.1 构建

- Android AAB：`cd focustrail_flutter && flutter build appbundle --release`（release 签名配置见 `android/app/build.gradle.kts` 与 `docs/configuration.md`；keystore 走 CI Secret，不进仓库）。
- iOS：`flutter build ipa --no-codesign`（签名在 Xcode/CI 配置，见 `docs/configuration.md`）。

### 3.2 回滚

- 代码回滚：`git revert <commit>` 后重新构建；商店已提交版本不可撤回，需在提交前完成验证。
- 数据/迁移回滚：回滚代码后，用升级前自动备份 `focustrail.v{from}.bak` 恢复（见 [contracts/data-schema.md](contracts/data-schema.md) §2）；不删除用户数据。
- 签名/密钥：回滚配置；若密钥泄露，轮换 CI Secret / keystore，不把密钥写回仓库。

## 4. 发布前检查清单

- [ ] `flutter analyze`、`flutter test --exclude-tags golden,manual`、`flutter test --tags golden` 全绿。
- [ ] `dart run tool/check_layers.dart`、`node tool/check_coverage.mjs --min-domain=88.0` 通过。
- [ ] 图标/Android label/iOS 文案/隐私清单/许可清单已核对（B9a）。
- [ ] release 签名与 CI Secret 已配置（B9b）。
- [ ] 全局错误边界已启用（B9c）。
- [ ] IAP 策略已确认（B9d）。
- [ ] route_proxy 保持 `FEATURE_ENABLED=false`（未接线前）。
