# 架构决策记录（ADR）

> 本目录记录 FocusTrail 的关键架构决策：背景 / 决策 / 替代方案 / 后果 / 状态。
> 新决策使用 [0000-template.md](0000-template.md)；决策与 [architecture.md](../architecture.md)、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §11 保持一致。

| ADR | 主题 | 状态 |
|---|---|---|
| [0001](0001-overlay-not-in-router.md) | 覆盖层不进路由，统一走栈 + OverlayStage | 已接受 |
| [0002](0002-i18n-generated-committed.md) | i18n 生成物入库 + CI 新鲜度校验 | 已接受 |
| [0003](0003-web-frozen-data-only.md) | web/ 冻结期只跟随数据，不新增功能 | 已接受 |
| [0004](0004-trailmap-native-only.md) | 地图统一原生 TrailMap，WebView 3D 栈已下线 | 已接受 |
| [0005](0005-core-domain-layer-migration.md) | core ↔ domain 按层搬迁，不改 AppOverlay 载荷 | 已接受 |
| [0006](0006-providers-platform-split.md) | data/providers 循环拆出 providers_platform.dart | 已接受 |
| [0007](0007-route-proxy-stop-loss.md) | route_proxy 先止损，接线前再加固 | 已接受（止损方式/排期待确认） |
| [0008](0008-release-readiness-compliance.md) | 发布就绪度与合规作为上架前置 | 已接受（上架时间表待确认） |
| [0009](0009-coverage-strategy.md) | 覆盖率策略：domain ratchet + diff coverage | 已接受（初始阈值待确认） |
| [0010](0010-test-layering-manual-tag.md) | 测试分层与手动测试标记（manual tag） | 已接受 |
| [0011](0011-free-strategy-iap.md) | 上架前明确免费策略，`IAP_ENABLED` 默认关 | 已接受 |
| [0012](0012-incremental-gate-strategy.md) | 分层门禁与确定性增量选测（本地快循环，CI 仍全量） | 已接受 |
| [0013](0013-kubai-icons-migration.md) | 图标库迁移至 Kubai Icons，Line 控件 + Two-tone 对象按语义分层 | 已接受 |
| [0014](0014-dev-web-preview-globe-webview.md) | 开发期 Flutter Web 预览用 iframe 嵌入参考地球（仅 debug web） | 已接受 |
| [0015](0015-design-tokens-semantic-layer.md) | 保留 9 个 DesignTokens 契约，新增语义 token 层 | 已接受 |

## 维护规则

1. 改模块边界、依赖方向、公共接口、数据契约或测试/发布策略前，先查本目录是否已有决策。
2. 新决策复制 `0000-template.md`，编号递增，文件名 `NNNN-短标题.md`。
3. 决策变更不删除旧 ADR：新增 ADR 并在旧 ADR 状态标「被 ADR-XXXX 取代」。
4. 与审计 §11 已确认决策冲突的提案，先标「待确认」并给出选项，不直接落地。
