# FocusTrail 文档地图

> 先读 [../AGENTS.md](../AGENTS.md)（仓库规则）与 [architecture.md](architecture.md)（现行架构）。
> 本文件只做导航：**现行**文档优先；**历史/快照**只用于追溯，不要按它们改代码。

## 1. 现行必读

| 文档 | 用途 | 何时读 |
|---|---|---|
| [../AGENTS.md](../AGENTS.md) | 工具链、验证节奏、分层约定、i18n 流程、提交卫生 | 每次任务开始 |
| [architecture.md](architecture.md) | 现行架构、模块边界、依赖规则、关键契约、改动指南 | 改边界/依赖/公共接口前；改完同步更新 |
| [testing.md](testing.md) | 测试分层、改 X 跑哪些测试、覆盖率基线/ratchet、manual tag、golden 政策、失败产物路径 | 改测试/门禁/覆盖率/golden 前 |
| [agent-workflow.md](agent-workflow.md) | 模块 owner/并行边界、共享文件规则、按改动类型自检清单、禁止事项 | 并行开发/改共享文件前 |
| [execution-plan-phase3.md](execution-plan-phase3.md) | 阶段三批次计划：范围/依赖/验收命令/回滚/工作量/风险/并行性 | 做阶段四/排期/验收前 |
| [contracts/README.md](contracts/README.md) | 契约索引：providers / overlay / data-schema / trail-map / route-proxy-api / web-data-sync | 改公共接口/数据契约前 |
| [decisions/README.md](decisions/README.md) | ADR 索引：overlay、i18n、web 冻结、TrailMap、core↔domain、providers、route_proxy、发布合规、覆盖率、测试分层 | 查「为什么这样」/提新决策前 |
| [../focustrail_flutter/README.md](../focustrail_flutter/README.md) | Flutter 工程说明、目录、运行/构建、资产 | 进入 Flutter 开发前 |
| [dev-iteration-speed-plan.md](dev-iteration-speed-plan.md) | 开发迭代提速计划、门禁与基线口径 | 改门禁/测试/构建前 |
| [dx-baseline.md](dx-baseline.md) | 自动测量的 DX 基线（analyze/单测/smoke） | 评估验证耗时 |
| [i18n-key-audit.md](i18n-key-audit.md) | 4 语言重复 key 盘点与合并候选 | 合并/新增 ARB key 前 |
| [地图选点.md](地图选点.md) | 自定义路线/选点方案与 route_proxy 契约 | 改 route_proxy 或自定义路线前 |
| [review/route-spike-report.md](review/route-spike-report.md) | route_proxy 部署、联调与大陆可达性结论 | 接线/上线 route_proxy 前 |
| [runbook-release-rollback.md](runbook-release-rollback.md) | 发布与回滚 runbook（route_proxy 止损/恢复、web 部署回滚、移动端构建与数据恢复） | 发布/回滚/止损前 |
| [configuration.md](configuration.md) | 配置与环境变量清单（`--dart-define`、工具链 env、route_proxy `FEATURE_ENABLED` 默认关、web env、CI Secret） | 配置/部署/排障前 |
| [../tools/README.md](../tools/README.md) | `tools/` 脚本索引（数据/样式/地球/路线/截图/度量/门禁，标注现行/按需/一次性） | 找脚本/加脚本前 |

## 2. 设计与功能说明

| 文档 | 主题 |
|---|---|
| [PRD-Flutter.md](PRD-Flutter.md) | 产品需求（Flutter 版） |
| [onboarding-redesign.md](onboarding-redesign.md) | 引导页设计 |
| [travel-journal-design.md](travel-journal-design.md) | 旅记/手账设计 |
| [achievement-design.md](achievement-design.md) | 成就体系设计 |
| [schedule-plan-design.md](schedule-plan-design.md) | 日程设计 |
| [party-trek-focus-design.md](party-trek-focus-design.md) | 结伴专注设计 |
| [soundscape-terrain-design.md](soundscape-terrain-design.md) | 地形音景设计 |
| [explore-map-ia-redesign.md](explore-map-ia-redesign.md) | 探索页信息架构 |
| [explore-globe-style-spec.md](explore-globe-style-spec.md) | 探索页地球视觉规范 |
| [explore-map-illustrated-globe-design.md](explore-map-illustrated-globe-design.md) | 插画地球设计 |
| [globe-assets.md](globe-assets.md) | 地球资产清单（纹理/星场/国界来源、许可、烘焙与校验） |
| [assets-optimization.md](assets-optimization.md) | 资产体积优化记录（音频/图片压缩前后对比、字体保留理由、Web 产物基线） |
| [route-detail-redesign.md](route-detail-redesign.md) | 路线详情改版 |
| [page-transition-motion-design.md](page-transition-motion-design.md) | 页面转场动效（web 移植对拍真源） |
| [focus-session-map-visual-redesign.md](focus-session-map-visual-redesign.md) | 专注页地图视觉方案（WebView 下线依据） |
| [terrain-3d-optimization-design.md](terrain-3d-optimization-design.md) | 3D 地形优化（历史设计） |
| [audio-sourcing-checklist.md](audio-sourcing-checklist.md) | 音频素材来源与许可清单 |
| [roam-mode-execution-plan.md](roam-mode-execution-plan.md) | 漫游模式：领域分析、技术方案与执行计划 v2（紧凑图 + 5–90 分钟自由选时 + 3–5 地点） |
| [design.md](design.md) | 设计规范唯一真源（**v1.4：v1.0 G1 冻结基线 + B4/B5/B6 兼容新增实现记录**，2027-01-02：§1–§2 方向与设计原则；§3–§5 设计系统——Allo + Noto 字体系统与 7 级字阶、数字 / 计时 Allo 700/800 tabular（4A；JetBrains Mono 仅工作台技术元信息）、语义色与逐项对比度矩阵、`photo.frame` / `photo.scrim` 白框摄影 token、间距/圆角/阴影、毛玻璃三档 token 与回退/性能、组件状态矩阵与无障碍契约/迁移表、Kubai 图标规范、内容照片暖白画框（1A 深色暖白 / 2A 均匀框 / 3A 全部内容照片）、单一 MotionTokens（含 release / tabContent / tabRise / iconPop / valueRoll / easePress / easeSpring / linear）、交互模式、文案与「精简解释文字」规则、例外登记 E1–E8（含 E8 计时 200% 上限 104px）、跨平台与可访问性、测试矩阵；P2 进行中：B4/B5/B6/B7/B8/B9 已完成，G2 已签收） |
| [ui-ux-redesign-execution-plan.md](ui-ux-redesign-execution-plan.md) | UI/UX 系统化改版工作流与执行计划（v1.17：G0/G1/G2 已签收、B1 已确认、B2 完成；B3 样张迭代至 v5；49 项自动化审计 0 问题；`docs/design.md` 冻结 v1.0 并记录 B4 v1.1 / B5 v1.2 / B6 v1.3 / v1.4；P2 进行中：B4 完成、B5 三屏试点完成并合并 PR #21（见 [ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md)）、B6 全局壳层完成并合并 PR #23（补充 PR #22，见 [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md)）、B7 首页完整铺开完成并合并 PR #24（见 [ui-ux-home-2027-01.md](review/ui-ux-home-2027-01.md)）、B8 专注会话完成（见 [ui-ux-focus-2027-01.md](review/ui-ux-focus-2027-01.md)）、B9 探索 a 完成（见 [ui-ux-explore-2027-01.md](review/ui-ux-explore-2027-01.md)），下一步 B10 探索 b；极简 + 清透毛玻璃 + 活泼细节；iOS/Android 统一；人工审核/测试/检查由用户一人完成；G0–G3 门禁、P0–P5 批次与并行边界、每批 SOP、设计系统治理/版本、验收指标与测试矩阵、风险/回滚/发布、skills 收敛为 Apple Design + Emil、待确认问题） |

## 3. 计划与执行记录（历史/过程）

> 这些文档记录「当时为什么这么做、做到哪一步」，**不是现行规范**；与代码冲突时以代码与 `architecture.md` 为准。

- [explore-globe-scene-execution-plan.md](explore-globe-scene-execution-plan.md)：探索页 3D 地球改用 `flutter_scene`（路线 C）· 执行计划（2026-12-30 v2；替代并已删除 WebView 方案文档；默认引擎已切 `flutter_scene` 并删除 FragmentProgram 路径；记录 B0–B6 现状、C0–C5 剩余批次（冷启动/视觉收口/性能/代码化验收）与已知缺口）。
- [explore-globe-performance-first-principles-plan.md](explore-globe-performance-first-principles-plan.md)：探索页 3D 地球性能提升计划（第一性原理版，2026-12-31 v1.7；**Phase 0（仅剩 GPU 真实时间戳）+ Phase 1 / Phase 2 / Phase 3（像素预算、交互期动态分辨率、自适应质量、环境探测回退、视口换档）+ Phase 4（收口与回归：全矩阵复跑、B7 最终对拍、基准门禁、文档同步）已完成；Phase 4 暴露两项壳层未达标（壳层 DPR1 稳态 33 ms p95；自适应质量误降级并退 2D，待下一批修）**；针对 Web「加载久 + 拖动卡」，按每帧成本账本重排优化项：GPU 噪声烘焙/查表与共享、core-first 渐进揭幕、覆盖层解耦、像素预算与交互期动态分辨率、按需渲染；执行记录 §12；Phase 0 实测把冷启动编译与稳态 GPU 都归因到 `cloud.fmat`，见 [b7/report.md](globe-baseline/b7/report.md)）。
- [explore-globe-visual-parity-and-performance-plan.md](explore-globe-visual-parity-and-performance-plan.md)：探索页 3D 地球视觉复刻与性能优化执行计划（2026-12-30 v12；**B0/B0.5/B1/B2 已完成，B0.5 判定 GO（路线 C）；B3 已完成（尘粒 1113 px、流星 QA、环 render_order），B4 已完成（暗角/ACES/深空黑位达标；Bloom 软膝差异已量化并转 B6）；V0 验证契约已完成，B5 已完成（scene 手势/标签/首帧门控/生命周期 + Chrome 交接走查），B6 已完成（尘粒 GPU 轨道、Bloom 5 级 mip、内置暗角、Web 分档/1K 辅助贴图；桌面 17.39/17.2 ms，移动视口 16.74/16.9 ms），B7 待执行**；目标为完全复刻参考 3D 地球形式 + Web/手机端性能更优；验收为 L0 契约/L1 数值黄金/L2 单层光栅/L3 里程碑全帧；V0 实测首帧 91.6–104.2 s 全在管线编译、只开地球 12.4 s；报告见 [v0](globe-baseline/v0/report.md)、[b0](globe-baseline/b0/report.md)、[b0.5](globe-baseline/b0.5/report.md)、[b1](globe-baseline/b1/report.md)、[b2](globe-baseline/b2/report.md)、[b3](globe-baseline/b3/report.md)、[b4](globe-baseline/b4/report.md)、[b5](globe-baseline/b5/report.md)、[b6](globe-baseline/b6/report.md)）。
- [kubai-icons-migration-plan.md](kubai-icons-migration-plan.md)：图标库全面迁移至 Kubai Icons · 第一性原理分析与执行计划（2026-12-28；B0–B4 与 16 张 Windows golden 基准已实施并合并 `master`，Chrome 点击动效人工走查待完成；按语义分层混用 Line 控件 + Two-tone 对象，线宽/变体/token 派生配色规范与点击动效接入，B0–B4 批次、覆盖率实测与回滚；决策见 [ADR-0013](decisions/0013-kubai-icons-migration.md)）。
- [journal-diary-postcards-execution-plan.md](journal-diary-postcards-execution-plan.md)：旅记 · 日记本 / 明信片 / 三分区切换执行计划（2026-12-28；B0–B7 已实施并合并 `master`，人工走查与后续成就改版待办；手账页改读时派生只读日记、明信片显示+翻面、日记/成就/明信片三段切换且成就页零改动；含文件清单、i18n、验收与待确认项）。
- [new-routes-20-execution-plan.md](new-routes-20-execution-plan.md)：新增 20 条全球徒步路线 · 现状诊断与执行计划（2026-12-28；先修 4 条示意折线 + 9 条跳跃段，再按真值门槛新增 20 条，含门禁与验收）。
- [roam-expand-10-places-execution-plan.md](roam-expand-10-places-execution-plan.md)：漫游模式扩展 10 个策展地点 · 执行计划（2026-12-28；**仅计划未执行**；先正式化建筑侵入容差/内缩与 POI 吸附修复，再按 B0–B3 批次上架 10 地，含锚点定法、四语言落点、视觉抽检与回滚）。
- [footprint-redesign-execution-plan.md](footprint-redesign-execution-plan.md)：足迹页改版执行计划（2026-12-26；已按 A→D 批执行，去「年」+ 任意锚点日期 + 自定义区间 + 同期口径 + 日历锚点；现行实现见 [archive README](../focustrail_flutter/lib/features/archive/README.md)）。
- [flutter-migration-plan.md](flutter-migration-plan.md)：Flutter 迁移总计划（架构与验收依据，部分已过时）
- [dev-iteration-speed-plan.md](dev-iteration-speed-plan.md)：DX 提速计划（现行口径见 §9/§11，其余为过程）
- [iteration-speed-diagnosis-2026-12-25.md](iteration-speed-diagnosis-2026-12-25.md)：小改动慢的第一性原理诊断与改进建议（2026-12-25）
- [i18n-localization-execution-plan.md](i18n-localization-execution-plan.md)、[i18n-debt-quality-execution-plan.md](i18n-debt-quality-execution-plan.md)：i18n 计划
- [explore-cinematic-globe-migration-plan.md](explore-cinematic-globe-migration-plan.md)、[explore-globe-route-a-fidelity-plan.md](explore-globe-route-a-fidelity-plan.md)、[explore-2d-storybook-handoff-plan.md](explore-2d-storybook-handoff-plan.md)：探索页地球迁移/对拍
- [schedule-plan-flutter-execution-plan.md](archive/schedule-plan-flutter-execution-plan.md)、[schedule-timetable-flutter-execution-plan.md](schedule-timetable-flutter-execution-plan.md)：日程执行计划
- [party-trek-flutter-execution-plan.md](archive/party-trek-flutter-execution-plan.md)：结伴执行计划
- [achievement-passport-redesign-execution-plan.md](achievement-passport-redesign-execution-plan.md)：成就护照改版
- [custom-route-execution-plan.md](custom-route-execution-plan.md)、[custom-route-plan-review.md](archive/custom-route-plan-review.md)：自定义路线
- [web-growth-edition-tech-plan.md](web-growth-edition-tech-plan.md)：Web 增长版技术方案（web 冻结前）
- [cozyroom-base-migration-plan.md](archive/cozyroom-base-migration-plan.md)：已下线的 CozyRoom 基地（仅追溯）
- [focus-webview-3d-execution-plan.md](archive/focus-webview-3d-execution-plan.md)：已下线的 WebView 3D 栈（仅追溯）
- [handoff-phase2-3.md](archive/handoff-phase2-3.md)：阶段二/三交接提示词（已完成，仅追溯）
- [archive/review/](archive/review/)：历史审查/交接工作文件（review-prompt、i18n-handoff、_audit、_work）
- [incident-2026-12-11-stale-buffer-recovery.md](incident-2026-12-11-stale-buffer-recovery.md)：事故复盘
- [启动指令.md](启动指令.md)：本地预览命令

## 4. 评审、审计与基线（快照）

| 文档 | 说明 |
|---|---|
| [architecture-audit-2026-12.md](architecture-audit-2026-12.md) | **2026-12-25 架构审计（阶段一 · v1.2 完整版）**：实测基线、问题清单、重构计划、执行前后对比；§15–§27 补齐依赖/许可、配置/env、数据模型、API/契约、并发/一致性、性能/缓存、日志/监控、部署/回滚、安全/隐私/权限/IAP、各 feature 流程与量化指标 |
| [architecture-review-2026-11.md](architecture-review-2026-11.md) | 2026-11-26 架构评审（历史快照；部分数字已过时） |
| [review/code-review.md](review/code-review.md) | 2026-12-11 代码审查 145 条（历史快照；§10 跟踪表未随修复更新） |
| [review/journal-notebook-demo-review-2026-12-28.md](review/journal-notebook-demo-review-2026-12-28.md) | 旅记「日记本」HTML 原型评审与修改报告（taste skill + Flutter 风格一致性 + 实测对比度/触摸/溢出；P0–P2 清单与验收门槛） |
| [review/ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md) | UI/UX 系统化改版 B0 基线诊断（2027-01-01）：设计资产盘点、四维现状审查、a11y 与 4 语言基线、P0–P3 问题清单（含对比度实测/代码证据）、保留与收敛清单、逐 feature 对照、21 张 light/dark 基线截图（`review/assets/ui-ux-baseline-2027-01/`） |
| [review/ui-ux-direction-demo-review-2027-01.md](review/ui-ux-direction-demo-review-2027-01.md) | UI/UX 改版 B3 方向与设计系统样张评审（2027-01-01，v5，G1 已确认）：`design-demo/ui-ux-direction-demo.html`（首页可交互 5 Tab / 专注会话 / 设置，light/dark、4 语言、Allo 默认 + Figtree/Jakarta 对比、Allo Numeric 700/800 tabular（数字 / 计时）、内容照片暖白画框（1A / 2A / 3A）、Kubai Line 真实图标、毛玻璃三档 + 纯色回退、200% 字号、减弱动效/透明度；Tab 胶囊、页面推入/返回、按钮按压、分段滑块、开关、暂停卡、混音 Sheet、数值滚动）；v1–v5 迭代、字体角色分析、文案精简清单、对比度矩阵、apple-design 交叉校验、49 项状态审计、37 张截图（`review/assets/ui-ux-direction-demo-2027-01/`）与 G1 确认记录 |
| [review/ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md) | UI/UX 改版 B5 试点对拍记录（2027-01-01，G2 已签收，PR #21 已合并）：首页 / 专注会话 / 设置三屏 light/dark 对拍、`photo.frame` / `photo.scrim` token、11 张截图（`review/assets/ui-ux-pilot-2027-01/`）、6 张 pilot golden、4 语言 × 1.3×/2.0× 溢出与 B0 试点 P0/P1 关闭表 |
| [review/ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md) | UI/UX 改版 B6 全局壳层交付记录（2027-01-02，PR #23 已合并，补充 PR #22）：底栏 `GlassSurface(glass.regular)` light/dark token 派生 + `solid` 回退、角标 11px 并入语义、E6 标签钳制；Sheet `glass.thick` / Confirm / 根级 Toast 统一；Tab 交叉淡入 + 8dp 上移；根级 `GlassQualityScope` 回退；语义 `surface.scrim` 与 iOS 边缘右滑返回；覆盖层/引导 inert、隐藏底栏与 Esc 关闭；测试 / golden / 10 张截图（`review/assets/ui-ux-shell-2027-01/`）、B0 关闭表与遗留项 |
| [review/ui-ux-home-2027-01.md](review/ui-ux-home-2027-01.md) | UI/UX 改版 B7 首页改造记录（2027-01-02，基于 B6 壳层，PR #24 已合并）：首屏唯一主 CTA（继续旅程 / 开始旅程 / 快照态让位恢复卡）、分区「全部」≥44dp 入口、加载骨架 / 错误重试 / 空态去探索、时令大卡 200% 自适应高度、`camino-frances` 数据修复、8 个 ARB 键四语言对齐；首页 12/12 测试、溢出 8/8、试点 UI 4/4、对比度矩阵、analyze 0 issue、`check_layers`、`check_docs_links` 159 文件 / 527 链接 / 0 断链、pilot 首页 golden 2/2 与 7 张 manual 截图（`review/assets/ui-ux-home-2027-01/`） |
| [review/ui-ux-focus-2027-01.md](review/ui-ux-focus-2027-01.md) | UI/UX 改版 B8 专注会话改造记录（2027-01-02，基于 B6 壳层 + B7 首页，待验收）：出发配置 / 漫游出发配置 `GlassSurface(glass.thick)` + 44dp 热区 + 倒计时 72/800 tabular、`AppScrubber` 语义化与 11px 刻度、专注模态 `FocusScope` 安全默认 / Esc 与返回键只关模态 / 场景 inert、暂停 dock 排除焦点与暂停卡安全默认、暂停遮罩 solid 回退、触觉补齐、4 语言 200% 溢出修复；`focus_b8_test` 7/7、`focus_b8_overflow_test` 8/8、专注 + 试点 + 壳层 + 导航 73/73、pilot golden 6/6、analyze 0 issue、`check_layers` / `check_docs_links` 通过、14 张 manual 截图（`review/assets/ui-ux-focus-2027-01/`） |
| [review/ui-ux-explore-2027-01.md](review/ui-ux-explore-2027-01.md) | UI/UX 改版 B9 探索 a 改造记录（2027-01-02，基于 B6 壳层 + B7 首页 + B8 专注会话，待验收）：搜索胶囊 48dp 与 44dp 热区、搜索面板固定搜索行 + 滚动/空态重置、筛选抽屉 44dp 与 en 200% 修复、漫游地点卡语义色与 200% 滚动、路线详情语义字阶与不可用空态、路线气泡按实际高度避让、MapPinCard / 3D Pin 去 1.3× 钳制与地图标签 ≥11px；`explore_b9_test` 5/5、`explore_b9_overflow_test` 8/8、回归 64/64、golden 27/27（5 张预期更新）、manual 12 张截图（`review/assets/ui-ux-explore-2027-01/`）、analyze 0 issue、`check_layers` / `check_docs_links` / `run_gates --smoke` 通过 |
| [review/i18n-debt-execution-log-2026-12-14.md](review/i18n-debt-execution-log-2026-12-14.md) 等 | i18n 遗留项执行/审计记录 |
| [globe-baseline/](globe-baseline/) | 地球 A0–A7 对拍帧与报告（75 MB 基线图；后续基线请压缩/归档）；新增 [b0/report.md](globe-baseline/b0/report.md)（B0 基线/对拍/性能）、[b0.5/report.md](globe-baseline/b0.5/report.md)（`flutter_scene` spike 最终报告，GO）、[b1/report.md](globe-baseline/b1/report.md)（场景骨架/地球/色彩管线）、[b2/report.md](globe-baseline/b2/report.md)（极光/云/大气）、[b5/report.md](globe-baseline/b5/report.md)（交接/手势/Pin/生命周期）、[b6/report.md](globe-baseline/b6/report.md)（性能/纹理分档/呈现方式）与 [b7/report.md](globe-baseline/b7/report.md)（第一性原理性能计划 Phase 0–4：交互矩阵、逐层 GPU/编译归因、Phase 1–3 改动与 DPR2 像素预算 A/B、Phase 4 全矩阵复跑 / B7 最终对拍 / 基准门禁） |

## 5. 架构决策（ADR）

> 决策记录：背景 / 决策 / 替代方案 / 后果 / 状态；索引见 [decisions/README.md](decisions/README.md)。

| ADR | 主题 | 状态 |
|---|---|---|
| [0001](decisions/0001-overlay-not-in-router.md) | 覆盖层不进路由，统一走栈 + OverlayStage | 已接受 |
| [0002](decisions/0002-i18n-generated-committed.md) | i18n 生成物入库 + CI 新鲜度校验 | 已接受 |
| [0003](decisions/0003-web-frozen-data-only.md) | web/ 冻结期只跟随数据，不新增功能 | 已接受 |
| [0004](decisions/0004-trailmap-native-only.md) | 地图统一原生 TrailMap，WebView 3D 栈已下线 | 已接受 |
| [0005](decisions/0005-core-domain-layer-migration.md) | core ↔ domain 按层搬迁，不改 AppOverlay 载荷 | 已接受 |
| [0006](decisions/0006-providers-platform-split.md) | data/providers 循环拆出 providers_platform.dart | 已接受 |
| [0007](decisions/0007-route-proxy-stop-loss.md) | route_proxy 先止损，接线前再加固 | 已接受（止损方式/排期待确认） |
| [0008](decisions/0008-release-readiness-compliance.md) | 发布就绪度与合规作为上架前置 | 已接受（上架时间表待确认） |
| [0009](decisions/0009-coverage-strategy.md) | 覆盖率策略：domain ratchet + diff coverage | 已接受（初始阈值待确认） |
| [0010](decisions/0010-test-layering-manual-tag.md) | 测试分层与手动测试标记（manual tag） | 已接受 |
| [0011](decisions/0011-free-strategy-iap.md) | 上架前明确免费策略，`IAP_ENABLED` 默认关 | 已接受 |

## 6. 契约文档

> 每份含「当前实测清单 + 变更规则 + 验证方式」；索引见 [contracts/README.md](contracts/README.md)。

| 契约 | 覆盖 |
|---|---|
| [providers.md](contracts/providers.md) | 数据层 Provider 入口、条件导出、io/web/derived 清单、feature 只 import `data/providers.dart` |
| [overlay.md](contracts/overlay.md) | 10 个 `AppOverlay` 类型、载荷、`OverlayHost` 分支、`overlay_motion` 映射、四相位 |
| [data-schema.md](contracts/data-schema.md) | drift v11 12 表、3 索引、迁移链、备份、内容 JSON、web localStorage 7 key |
| [trail-map.md](contracts/trail-map.md) | `TrailMap` 33 个构造参数、5 模式、主题/回调/控件、6 个 part |
| [route-proxy-api.md](contracts/route-proxy-api.md) | 4 端点、12 错误码、请求上限、CORS/限流现状与目标 |
| [web-data-sync.md](contracts/web-data-sync.md) | Flutter `assets/data` ↔ `web/lib/data` 映射、同步状态、同步脚本与 CI 校验 |

## 7. 按任务找文档

| 我要做… | 先读 |
|---|---|
| 改 feature UI | `architecture.md` §3 + 对应 feature README + `agent-workflow.md` §3 |
| 改数据/迁移 | `architecture.md` §6 + `contracts/data-schema.md` + `focustrail_flutter/lib/data/README.md` |
| 改文案 | `AGENTS.md` i18n 流程 + `i18n-key-audit.md` + ADR-0002 |
| 改地图/地球 | `focustrail_flutter/lib/features/explore/README.md` + `lib/features/explore/globe/README.md` + `lib/shared/map/README.md` + `contracts/trail-map.md` + `globe-assets.md` |
| 改门禁/测试 | `testing.md` + `dev-iteration-speed-plan.md` + `dx-baseline.md` + `architecture.md` §7 |
| 改 route_proxy/自定义路线 | `contracts/route-proxy-api.md` + `地图选点.md` + `review/route-spike-report.md` + ADR-0007 |
| 改 web | `architecture.md` §1 + `contracts/web-data-sync.md` + `web/package.json` scripts（冻结期只跟随数据） |
| 改 provider/覆盖层 | `contracts/providers.md` / `contracts/overlay.md` + `agent-workflow.md` §2 |
| 并行开发/改共享文件 | `agent-workflow.md` §1–§2 |
| 做架构重构/阶段四 | `execution-plan-phase3.md` + `architecture-audit-2026-12.md` §6/§10 + `architecture.md` §9 |
| 查「为什么这样」 | `decisions/README.md` + `architecture-audit-2026-12.md` §11 |
| 接手阶段二/三（设计 + 排期） | `archive/handoff-phase2-3.md` + `architecture-audit-2026-12.md` §10/§11 + `execution-plan-phase3.md` |

## 8. 文档维护规则

1. 现行文档：`AGENTS.md`、`architecture.md`、`focustrail_flutter/README.md`、`docs/README.md`、`testing.md`、`agent-workflow.md`、`execution-plan-phase3.md`、`contracts/*.md`、`decisions/*.md`、`dx-baseline.md`、`i18n-key-audit.md`。改代码影响这些内容时同步更新。
2. 历史文档不删除、不覆盖；需要归档时移入 `docs/archive/` 并在本文件登记。
3. 关键架构决策新增 ADR：`docs/decisions/NNNN-短标题.md`（背景 / 决策 / 替代方案 / 后果 / 状态）；索引同步更新。
4. 契约变更先改 `docs/contracts/*.md`，再改实现与调用点；破坏性变更先写/更新 ADR。
5. 不写死可派生数字（表数量、schema 版本、测试数量、路线条数）；写当前基线时注明日期与测量命令。
6. 大图/基线帧不要直接堆进 `docs/`；确需入库时先压缩，并在本文件说明。
7. 阶段二/三文档与阶段一文档同处 `docs/`（ADR 在 `docs/decisions/`、契约在 `docs/contracts/`）；模块 README 按约定放在对应 `lib/**/README.md`。
8. 改文档后跑 `node tools/check_docs_links.mjs` 检查相对链接；本文件 §3/§4 标注的历史文档与已知断链走 allowlist，新文档必须 0 断链。

## 9. 仓库根目录杂项说明

| 路径 | 说明 | 处理 |
|---|---|---|
| `design-demo/` | 早期设计原型 HTML（探索/专注/手账/首页等），只读参考，不参与构建 | 保留；预览截图 `design-demo/*.png` 已 gitignore |
| `*.miora`（根目录 2 个） | 设计画布导出文件（专注页/地球迁移设计稿），只读参考，不参与构建 | 保留；不要当现行规范 |
| `skills-lock.json` | Agent 技能锁文件（工具生成），不参与构建 | 保留；不手工编辑 |
| `docs/globe-baseline/` | 地球 A0–A7 对拍基线帧（约 75 MB） | 暂不迁 LFS；后续基线请压缩/归档 |
| `tools/scene-renderer/` | 占位子项目（无源码/测试） | 见 `tools/scene-renderer/README.md` |
| `tools/` | 跨子项目脚本 | 索引见 [../tools/README.md](../tools/README.md) |
