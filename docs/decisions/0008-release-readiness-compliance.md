# ADR-0008：发布就绪度与合规作为上架前置

- 状态：已接受（2026-12-25；上架时间表待产品确认）
- 日期：2026-12-25
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §9、[architecture-audit-2026-12.md](../architecture-audit-2026-12.md) §6 P1-9 / §15 / §22 / §23 / §26

## 背景

审计 v1.2 实测的发布就绪度缺口：Android/iOS 应用图标仍是 Flutter 默认 logo；Android release 使用 debug 签名（`build.gradle.kts` 有 TODO）；无 `ios/Runner/PrivacyInfo.xcprivacy`；无全局错误边界/崩溃上报；CI 只构建 debug APK / no-codesign iOS；IAP 为本地 demo；`THIRD_PARTY_NOTICES.md` 仅列 2 个 Flutter 包，`assets/journal/fonts/` 4 个字体无许可证文件；Android label 为 `focustrail_flutter`；iOS 相册文案仍写「奇遇明信片」；无生产回滚 runbook。这些不阻塞日常开发，但会直接卡上架/合规。

## 决策

1. 将「发布就绪度 + 合规包」作为上架前置门禁，包含：应用图标、release 签名（密钥走 CI Secret，不进仓库）、`PrivacyInfo.xcprivacy`、全局错误边界/崩溃上报（`FlutterError.onError` + `runZonedGuarded`，可选 Sentry/Crashlytics）、IAP 真实接入或明确免费策略、第三方许可清单（含 journal 字体 OFL）、Android label、iOS 用途文案、生产回滚 runbook。
2. 若产品确认 1–2 个月内提交商店，本项升为 **P0**，优先于大文件拆分；否则按 P1 排期（B9）。
3. 合规资产与文档（图标、许可、隐私清单、runbook）可与代码拆分并行；签名/发布流水线/IAP 需在发布前完成。
4. 不把密钥、keystore、商店凭据提交进仓库；CI 用 Secret。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 上架前临时补 | 平时零投入 | 容易漏项、卡审核；崩溃不可见 | 审计已列出明确清单，提前排期更稳 |
| 先上架后补合规 | 更快提交 | 审核拒绝/下架风险；许可与隐私问题 | 合规是硬门槛 |
| 只做图标/签名，不做监控 | 成本低 | 线上问题不可见 | 最小错误边界成本低，收益直接 |

## 后果

- 正面：上架不被基础项卡住；线上崩溃可见；许可/隐私风险可控。
- 负面/代价：需要产品/设计提供图标与商店素材；IAP 需要真实支付接入或明确免费策略；签名密钥需运维保管。
- 后续动作：B9a 合规资产/文档；B9b release 构建/签名；B9c 错误边界/监控；B9d IAP（产品决策）。
- 验证方式：`flutter analyze`；`flutter test --exclude-tags golden`；`flutter build appbundle --release`（CI Secret 配置后）；`flutter build ipa --no-codesign`；真机/沙盒验证 IAP；人工核对图标/隐私清单/许可清单/runbook。
