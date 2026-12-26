# ADR-0011：上架前采用明确免费策略，暂不接真实 IAP

- 状态：已接受并落地（2026-12-26；B9d 降级为文案/入口清理；接真实 `in_app_purchase` 时用 `IAP_ENABLED=true` 恢复付费路径）
- 日期：2026-12-26
- 决策者：FocusTrail 产品 / 架构组（产品排期未定，按阶段三默认假设先收口）
- 相关文档：[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §23.3 / §26、[configuration.md](../configuration.md)、[execution-plan-phase3.md](../execution-plan-phase3.md) B9d

## 背景

商店（`features/store`）当前是**本地 demo**：`activateProDemo` / `unlockRoute` / `restorePurchases` 只读写本地 `unlocked_routes`，没有 `in_app_purchase` 依赖，也没有商店后台商品配置。界面却展示「年付 ¥45」「月付 ¥18」「免费试用 7 天」等真实计费口径，并在探索页与设置页保留「解锁此路线」「恢复购买」入口。若直接上架，会构成虚假付费引导且无法真实恢复购买。

## 决策

1. **默认采用明确免费策略**：编译期开关 `kIapEnabled = bool.fromEnvironment('IAP_ENABLED')` 默认 `false`（`lib/domain/support/billing_policy.dart`）。
2. 开关关闭时：
   - 全部路线免费开放（`RouteAccess` / `TrekProgressEngine` 解锁判定直接返回 true）；
   - 取消免费版 3 条搁置上限（`selectOrResumeRoute` 跳过上限拦截）；
   - 商店只展示「全部路线免费开放」说明卡与全部路线列表，不出现价格 / 试用 / 买断 / 恢复购买入口；
   - 设置页隐藏「恢复购买」；探索筛选抽屉隐藏「解锁方式」筛选。
3. 商店 demo 动作与 `unlocked_routes` 数据保留（`IAP_ENABLED=true` 时可恢复原有付费路径）；DB schema 不变。
4. 接入真实 IAP 时：补 `in_app_purchase` 依赖、平台商品配置、服务端校验与沙盒测试，再把默认值改为 `true`。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 直接接 `in_app_purchase` | 一步到位可售卖 | 需商店后台商品、真机沙盒、服务端校验；排期未确认 | 待产品确认后再做，先用开关隔离 |
| 保持 demo 文案不变 | 零改动 | 虚假价格/试用/恢复购买入口，上架合规风险 | 不可接受 |
| 删除商店与解锁表 | 代码最少 | 删除用户资产与后续付费能力，回滚成本高 | 保留数据与开关，可逆 |

## 后果

- 正面：上架不再有虚假计费文案；全部路线可体验；保留未来接真实 IAP 的代码路径。
- 负面/代价：暂无付费收入；`unlocked_routes` 与 demo 动作成为非默认路径，需在接 IAP 时重新验证。
- 验证方式：`flutter analyze`；`flutter test test/features/store test/features/explore test/features/settings test/domain/trek_progress_engine_test.dart test/shared/map_registry_test.dart`；`--dart-define=IAP_ENABLED=true` 构建可恢复付费路径。
