/// IAP 策略开关（ADR-0011）。
///
/// 默认 `false` = **明确免费策略**：全部路线免费开放，商店只展示免费开放说明，
/// 不展示价格 / 试用 / 恢复购买入口；设置页隐藏「恢复购买」。
/// 接入真实 `in_app_purchase` 后用 `--dart-define=IAP_ENABLED=true` 打开。
const bool kIapEnabled = bool.fromEnvironment('IAP_ENABLED');
