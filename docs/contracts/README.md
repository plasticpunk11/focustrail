# 契约文档索引

> 契约 = 跨模块/跨端必须保持一致的接口、数据与行为。每份契约包含「当前实测清单 + 变更规则 + 验证方式」。
> 基线：`1a341fa`（2026-12-25）。改契约前先读对应文档；改完同步更新文档与测试。

| 契约 | 覆盖 | 何时读 |
|---|---|---|
| [providers.md](providers.md) | 数据层 Provider 入口、条件导出、io/web/derived 清单、feature 只 import `data/providers.dart` | 新增/改 provider、改数据入口 |
| [overlay.md](overlay.md) | 10 个 `AppOverlay` 类型、载荷、`OverlayHost` 分支、`overlay_motion` 映射、四相位 | 新增/改覆盖层、改转场 |
| [data-schema.md](data-schema.md) | drift v11 12 表、3 索引、迁移链、备份、内容 JSON、web localStorage 7 key | 改 schema/迁移/内容数据 |
| [trail-map.md](trail-map.md) | `TrailMap` 33 个构造参数、5 模式、主题/回调/控件、6 个 part | 改地图/地球/专注页地图 |
| [route-proxy-api.md](route-proxy-api.md) | 4 端点、12 错误码、请求上限、CORS/限流现状与目标 | 改 route_proxy、接线自定义路线 |
| [web-data-sync.md](web-data-sync.md) | Flutter `assets/data` ↔ `web/lib/data` 映射、当前漂移、同步脚本与 CI 方案 | 改内容数据、改 web 数据 |

## 维护规则

1. 契约变更先改文档（含变更规则/验证方式），再改实现与调用点；破坏性变更需新增/更新 ADR。
2. 当前实测清单必须注明日期与基线；可派生数字（表数量、provider 数量等）以源码清点为准，不沿用过期文档。
3. 未测项写「未测/无基线」，不编造。
4. 与审计 §11 已确认决策冲突的提案先标「待确认」并给选项。
