# FocusTrail UI/UX 系统化改版 · 工作流与执行计划

> 状态：**v1.18（2027-01-02：G0/G1/G2 已签收；B1–B3 完成；`docs/design.md` 冻结 v1.0；P2 进行中：B4 字体/tokens、B5 三屏试点（已合并 PR #21）、B6 全局壳层（已合并 PR #23，补充 PR #22）、B7 首页完整铺开（已合并 PR #24）、B8 专注会话（已完成，待验收）、B9 探索 a（已完成，待验收）完成**（B6：底栏统一 `GlassSurface(glass.regular)` + dark token 派生与回退、Sheet `glass.thick` / Confirm / Toast 统一、Tab 交叉淡入 + 8dp 上移、根级 `GlassQualityScope` 回退、iOS 边缘右滑返回、语义 `surface.scrim`、覆盖层/引导底层 inert 与隐藏底栏、Esc 关闭顶层覆盖层或退出全屏课表，见 [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md)；B7：首屏唯一主 CTA、分区「全部」可点击、加载骨架 / 错误重试 / 空态去探索、时令卡 200% 自适应、`camino-frances` 数据修复、8 个 ARB 键四语言对齐，见 [ui-ux-home-2027-01.md](review/ui-ux-home-2027-01.md)；B8：出发 / 漫游出发玻璃 Sheet 与 44dp 热区、`AppScrubber` 语义化与 11px 刻度、专注模态焦点域 / Esc 与返回键只关模态、暂停 dock inert 与暂停卡安全默认、触觉补齐、4 语言 200% 溢出修复，见 [ui-ux-focus-2027-01.md](review/ui-ux-focus-2027-01.md)；B9：探索搜索胶囊 / 面板 / 筛选抽屉 44/48dp 热区、结果行 72dp 与空态重置、漫游地点卡语义色与 200% 滚动、路线详情语义字阶与不可用空态、气泡按实际高度避让、MapPinCard / 地图标签去 1.3× 钳制并迁 ≥11px 语义字阶，见 [ui-ux-explore-2027-01.md](review/ui-ux-explore-2027-01.md)）；下一步 **B10 探索 b**）**
> 前序：v1.16（2027-01-02：B8 专注会话完成，见 [ui-ux-focus-2027-01.md](review/ui-ux-focus-2027-01.md)）；v1.15（2027-01-02：B7 首页完整铺开完成，见 [ui-ux-home-2027-01.md](review/ui-ux-home-2027-01.md)）；v1.14（2027-01-02：B6 全局壳层完成，新增 2 张底栏 golden 与 10 张截图，更新 `schedule_editor.png`，见 [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md)）；v1.13（2027-01-01：B5 首页 / 专注会话 / 设置三屏试点对拍完成，见 [ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md)）；v1.11（2027-01-01：G0/B1/B2/B3/G1 完成，49 项自动化审计 0 问题，`docs/design.md` 冻结 v1.0）；v1.8（2027-01-01：B3 HTML 风格确认 demo 完成并迭代 3 版，自动化检查通过）；v1.7（2027-01-01：B2 设计系统定义完成）；v1.6（2027-01-01：B1 方向与设计原则完成）；v1.5（2027-01-01：B0 基线完成；按专业领域视角重审；Skills 收敛为 Apple Design（dickwu）+ Emil 两套；明确所有人工审核/测试/检查由用户一人完成；新增门禁 G0–G3、设计系统治理、验收指标/测试矩阵、风险与发布策略、待确认问题）
> 日期：2027-01-01（v1.18：2027-01-02）
> 范围：`focustrail_flutter/`（Android / iOS 真源 + Flutter Web 预览）；根目录 `web/`、`server/` 本轮不动
> 依据：[AGENTS.md](../AGENTS.md)、[architecture.md](architecture.md)、[testing.md](testing.md)、[agent-workflow.md](agent-workflow.md)、[B0 基线报告](review/ui-ux-baseline-2027-01.md)、现有主题代码与各 feature 设计文档
> 参考先例：[journal-notebook-demo-review-2026-12-28.md](review/journal-notebook-demo-review-2026-12-28.md)（HTML 原型评审 + Flutter 风格一致性 + 实测对比度/触摸/溢出）

---

## 0. 已确认的决策

| 事项 | 结论 |
|---|---|
| 优先级 | 视觉一致性、排版可读性、交互效率、动效手感**四项并重** |
| 推进方式 | **全面铺开、一步一步来**：按批次逐屏改造，每批独立验收、独立回滚；P0 基线问题优先于新增视觉 |
| 视觉方向 | 保持**极简**基底，加入**毛玻璃 / 更清透 / 更活泼**的材质与细节，保留山径手记 / 贴纸拼贴 / 等距插画品牌语言 |
| 平台策略 | **iOS 与 Android 同一套设计**（布局、交互、视觉一致），仅保留系统级差异（安全区、返回手势/返回键、触觉、系统字号）；支持设备/系统范围见 §14 待确认 |
| 语言与可访问性 | 4 语言（zh / en / ja / zh_Hant）与可访问性都纳入审查与验收；目标 WCAG 2.2 AA + Apple HIG + Material 触控基线，文本缩放 200% |
| 风格确认门禁 | **P0 与 P1 完成后做 HTML 简单 demo（G1）给你确认风格**；可修改调整或返工 P1；确认后才进入 P2（Flutter 落地与铺开）；另设 G0/G2/G3 门禁（见 §3） |
| Skills | **2 套主用**：**Apple Design Skill（dickwu 版）** 主审 + **Emil Kowalski Skills 子集** 做交互/动效专项；`ui-ux-pro-max` **不再作为必需来源**（默认不启用，见 §6）；不再装其他 skill |
| 字体 | 本轮选定一套字体系统：P1 定义与样张验证，P2 定稿落地（推荐见 §2.2）；**B3 v4 将 UI 拉丁默认候选切为 Allo（OFL 1.1），v5 将数字 / 计时改为 Allo 700/800 + tabular（JetBrains Mono 降为工作台技术元信息），样张同屏对比 Allo / Figtree / Plus Jakarta Sans；G1 已确认，B4 迁移并保留 Plus Jakarta Sans 回退** |
| 约束 | 无截止时间 / 资源约束；**所有人工审核、测试、检查与验收由用户一人完成**（不做外部用户测试）；Agent 负责执行、自测、自动化测试、截图/对比度/清单等证据产出与修复，CI 做自动门禁（风险见 §9） |
| 基线 P0 快修 | B0 已发现 3 个 P0（`AppButton` 主按钮/危险按钮标签不可见、muted 文本对比度不足、触控目标 <44dp）：**纳入 B4/B5 首批关闭项，不等到 B22** |

---

## 1. 专业领域视角与工作方法

> 这不是"换一套颜色和圆角"，而是一次跨学科的设计系统改造。下面先明确涉及哪些领域、专业人士会盯住什么，以及本计划把它们落在哪个批次、用什么证据验收；后续章节据此展开。

### 1.1 涉及的领域与专业人士做法

| 领域 | 专业人士会盯住什么 | 本计划的落点 | 验收证据 |
|---|---|---|---|
| **产品设计 / UX / 信息架构** | 核心旅程与任务完成率、入口层级、信息密度、首屏主行动、空/载入/错误状态、文案与心智模型；先画用户流程/任务清单、做启发式评估与轻量可用性验证，再动视觉 | §2 方向、B1 IA 与入口建议、B3 三个代表屏、B5 试点、B18 全局状态、B19 一致性 | 核心旅程走查记录、任务清单、B0 问题闭环表、空/错/载入状态清单 |
| **设计系统 / Design Ops** | 单一真源、token 分层（primitive → semantic → component）、命名/版本/弃用、组件 API 与状态矩阵、例外登记、变更评审 | §7 设计系统治理、B2 规范、B4 token 实现、B6 全局组件、B24 固化 | `docs/design.md` 版本与变更记录、token 单测、例外登记表、组件迁移清单 |
| **视觉 / 品牌设计** | 品牌连续性、色彩体系与对比度、层级/留白/圆角/阴影、插画/图标/贴纸语言、light/dark 两套一致性 | §2.1/§2.5、B1 方向、B2 色彩与形状、B3 样张、B4 token、B6–B17 逐屏 | 对比度矩阵、light/dark 截图对拍、品牌资产保留/例外清单 |
| **排版与本地化** | 字阶/行高/行长、CJK 与拉丁混排、4 语言字体 fallback、变体与子集、等宽数字、断行/截断/标点规则 | §2.2/§2.3、B2 字阶、B4 字体落地、B5 试点、B12 旅记、B14 日程、B22 QA | 字号/行高矩阵、4 语言 1.3×/2.0× 溢出与截图、OFL 许可与体积记录 |
| **无障碍（a11y）** | WCAG 2.2 AA、HIG 触控/动态字体、对比度、44/48dp 热区、语义标签与读屏、焦点顺序、颜色独立、减弱动效/透明度、高对比 | B0 基线、B2 §5、B4/B5 首批 P0 修复、每批 DoD、B22 全量 QA、B24 自动检查 | P0/P1 清零或豁免、对比度脚本 100% 通过、TalkBack/VoiceOver 走查、200% 无溢出 |
| **交互设计 / 手势** | 导航与返回（Android 返回键/预测性返回、iOS 边缘返回）、Sheet detents、下拉/横滑/长按/拖拽、触觉、状态转换、误触与撤销 | §2.1 原则、B2 交互模式草案、B6 全局壳层、B20 交互审计与修复 | 手势/返回走查、热区 ≥44/48dp、状态转换无跳变、触觉规则表 |
| **动效设计 / Design Engineering** | 频率→目的→属性→曲线/时长、可打断/可重定向、多元素编排、减弱动效、帧预算与性能 | B2 动效 tokens、B4 MotionTokens、B5 试点、B6 转场、B20–B21 专项、B24 防回归 | 动效 token 收敛、`disableAnimations` 行为正确、p95 帧时间、无掉帧回归 |
| **移动平台 / Flutter 工程** | 无 Material 的生产主题边界、`DesignTokensScope`、分层与共享文件、字体加载/子集、平台视图与地图、Web 预览盲区、iOS/Android 差异 | B4 主题/tokens、B6 壳层、B7–B17 页面、§10 文件边界 | `check_layers`、analyze、测试/golden、真机/模拟器走查 |
| **性能工程** | 毛玻璃 GPU 成本、动画帧预算、图片解码、字体与包体、内存、低端机/Web 回退 | §2.4 材质预算、§8 指标、B4/B6 实现、B21/B23 实测 | 帧时间/启动/内存/包体基线、回退路径可用、低端机与 Web 预览记录 |
| **内容设计 / i18n** | 术语与语气、按钮动词、错误/空态文案、4 语言长度/日期/数字/单位、ARB key 治理、伪语言 | §2.3 文案规则、B2 文案规范、B5–B17 文案走查、B18/B22 | ARB 4 语言对齐、伪语言生成、4 语言走查、无硬编码可见文案 |
| **QA / 测试工程** | 测试金字塔、golden 策略、截图/对比度/触控/溢出自动化、设备矩阵、回归证据、可回滚 | §8 测试矩阵、B4/B5 golden、B19 回归、B22/B23、B24 防回归 | 门禁全绿、矩阵覆盖、问题闭环、golden 更新记录 |
| **交付与风险管理** | 批次依赖与并行边界、风险登记、变更控制、发布/灰度/回滚、监控与反馈 | §3 门禁、§4 依赖与并行、§9 风险与发布、§12 进度 | 每批独立提交/回滚、G0–G3 签收、发布后观察记录 |

### 1.2 专业人士的工作习惯（本计划采纳）

1. **先证据后决策**：每个问题带截图 / `文件:行` / 实测数值（对比度、点击尺寸、帧时间），B0 基线是开方前诊断。
2. **单一真源 + 版本化**：`docs/design.md` 是规范真源，代码 token 必须与之一致，HTML demo 只是样张不是规范；变更走版本与评审（§7）。
3. **Shift-left（左移）**：可访问性、动效、文案、状态规则在 P1 定义、P2 试点验证，P3/P4 做专项审计与收口；不把 a11y/动效留到最后补。
4. **可度量的 Definition of Done**：每条验收有数值、命令或证据，不接受"看起来更好"作为唯一结论（§8）。
5. **小步可回滚 + 明确门禁**：每批一个提交/PR、独立回滚；G0–G3 是硬门禁（§3）。
6. **真实内容、不编造**：HTML 样张与截图使用现有 ARB/页面文案与 demo 数据，不虚构内容、不泄露真实用户数据。
7. **闭环**：问题清单 → 修复 → 回归 → 记录或登记豁免；不重复报已知问题，不静默改规范。

---

## 2. 视觉方向与字体系统

### 2.1 设计原则（P0 的 B1 细化为正式文档）

1. **极简骨架**：留白优先、层级克制、每屏只有一个主行动；减少装饰性分隔与边框。
2. **清透材质**：毛玻璃（backdrop blur）用于底栏、Sheet、浮层卡片、地图上信息卡等"悬浮层"，让背景透出层次；同一屏最多两层模糊叠加；必须提供不透明度/纯色回退（低端机、Web 预览、减弱透明度场景）；文字对比度不依赖模糊效果。
3. **活泼细节**：更圆润的圆角、柔和阴影/高光描边、明快点缀色、轻快曲线与微动效；旅记/成就保留贴纸、手写、拼贴的节奏。
4. **可读性优先**：字阶、行高、行长、对比度、文本缩放（200%）优先于装饰；毛玻璃上不放长正文。
5. **跨平台统一**：iOS/Android 共用一套布局与交互；尊重安全区、返回手势/返回键、触觉反馈、系统字体缩放。
6. **品牌连续性**：山径手记、贴纸拼贴、等距插画、暖白/墨黑基底是资产，不因改版丢失。
7. **状态完整**：每个可交互页面/组件都要覆盖 default / pressed / focus / disabled / loading / empty / error（§2.4 与 §8）；空态邀请下一步行动，错误说清原因与修复方式。
8. **可度量**：颜色、字号、间距、圆角、动效、触控尺寸都落到 token 或规范值；没有数值依据的"手感"不进入规范。

### 2.2 字体系统选型（P1 定义与 HTML 样张验证，P2 定稿落地）

**推荐一套（全部 OFL，可子集化、可商用）**：

| 角色 | 字体 | 说明 |
|---|---|---|
| UI 拉丁 | **Allo**（Variable，B3 v4 用户指定默认候选） | Josh Puckett 的友好几何无衬线；wght 100–900 / ROND 0–100 / opsz 9–32；OFL 1.1；圆润但不幼稚，契合"清透 + 活泼"；样张使用 Friendly WOFF2 376 KB；同时承担数字 / 计时（700/800 + tabular） |
| UI CJK | **Noto Sans SC / TC / JP**（保留现有子集） | 覆盖简/繁/日，OFL，现有子集化与 locale 回退链成熟 |
| 编辑 / 展示 | **Playfair Display**（Variable + Italic）+ **Noto Serif SC / TC / JP** | 保留旅行手记的编辑感；仅用于标题、引文、旅记 |
| 数字 / 计时 | **Allo 700/800 + tabular**（B3 v5 用户要求更粗、更活泼可爱） | 与 UI 同源；计时 / 统计 800，次级数字 700，`tnum` 等宽；JetBrains Mono 降为工作台 / 技术元信息 |
| 旅记装饰 | MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei | 保留，canvas 专用，不参与 UI fallback |

**备选与取舍**：
- **Allo（G1 已确认迁移）**：B3 v4 用户明确要求英文尝试 Allo；友好圆润、界面优化、带 tabular figures / 真斜体 / 70+ 语言；OFL 1.1（无 Reserved Font Name，可子集化）；完整 TTF 2.4 MB，B4 需子集化并记录体积。
- **Plus Jakarta Sans（回退）**：现有品牌字体，零迁移成本；G1 未确认 Allo 时保留。
- **Figtree（对比候选）**：几何感与圆润曲线同样契合；B3 样张保留同屏对比，不默认迁移。
- **Manrope**：更中性清透，但活泼感弱于 Allo / Figtree；不选。
- **不选 MiSans / HarmonyOS Sans**：非 OFL，许可限制修改外观与再分发，和子集化/打包流程冲突。

**字体决策标准（B3 验收）**：OFL 许可与许可文件齐全；4 语言（含 ja/zh_Hant）字形覆盖与 fallback 顺序正确；variable wght 与等宽数字可用；x-height/字面率与 CJK 搭配协调；与 Plus Jakarta Sans / Figtree 同屏对比有明确优势；包体增量与加载性能可接受；回退方案（保留 Plus Jakarta Sans）随时可执行。

**HTML 样张验证内容（G1 已确认）**：在 `design-demo/ui-ux-direction-demo.html` 里做 4 语言样张（标题 / 正文 / 按钮 / 数字 / 长文案 / 空状态）、大字号 200%、light/dark、Allo / Figtree / Plus Jakarta Sans 三栏同屏对比；G1 已确认，P2 的 B4 将更新 `pubspec.yaml`、`lib/core/theme/text_styles.dart`（`AppFonts`）、`OFL-Allo.txt`、`docs/assets-optimization.md` 与受影响的 locale golden。

### 2.3 字阶与排版规范（P1 定值，P2 落地）

- 命名层级：`display` / `headline` / `title` / `body` / `label` / `caption` / `numeric`，每级定义字号、字重、行高、字距、使用场景。
- 最小字号（回应 B0）：UI 正文 ≥14–15px，辅助 ≥12px，脚注/徽标 ≥11px；**不再新增 <11px 的 UI 文本**（仅 canvas/装饰绘制例外，需登记）；B0 的 8/8.5/9.5/10/10.5px 逐屏清理。
- CJK 行高沿用分档（正文 CJK 1.6 / 拉丁 1.4，标题 CJK 1.5 / 拉丁 1.3），按新字体 x-height 重新校准；`AppShadTheme.textTheme` 必须复用同一分档，不另写固定行高。
- 规则：正文行长 ≤ 约 40 个 CJK 字符 / 80 拉丁字符；数字统一 Allo 700/800 + tabular figures；按钮/标签不截断关键动作词；长文案按 4 语言分别验收；en 扩张、ja 禁则/断行、zh_Hant 用词与字形分别检查。
- 落地方式：`AppTextStyles` 保留工厂入口，新增语义层级 API，逐步收敛散落的直接 `TextStyle` 与 `fontSize` 字面量（B0：25 处 fontSize、35 处裸 TextStyle、32 档字号）。

### 2.4 毛玻璃与材质规范（B2 定值，B4/B6 实现）

- **使用边界**：底栏、Sheet、浮层卡片、地图信息卡等悬浮层；正文与长文不放模糊层；同一屏最多两层模糊叠加。
- **Token 字段**：blur sigma、surface alpha（light/dark）、高光描边/阴影、fallback 纯色/不透明度；禁止散落 `BackdropFilter` 参数（B0：3 个 sigma、3 个 alpha 未 token 化）。
- **对比度**：按最坏背景（亮/暗照片、地图、滚动内容）计算文字对比度，必须不依赖模糊效果也满足 ≥4.5:1；暗色模式必须有独立玻璃表面与墨色，不复用浅色玻璃（B0 底栏暗色仍是浅色玻璃）。
- **回退**：低端机 / Web 预览 / 减弱透明度 / 性能不达标时切换纯色表面；回退不改变布局与对比度。
- **性能预算**：毛玻璃层数与每层成本纳入 §8；常驻底栏不得在低端机/地球页造成掉帧；必要时按页面/设备降级。

### 2.5 色彩与点缀方向（B1/B2 细化）

- 保留现有暖白/墨黑 9 色 token 与状态色；B0 发现 `inkMuted` 对比度不足、danger/success 存在两套值（`DesignTokens` vs shad semantic），B2 必须统一语义来源并给出对比度矩阵。
- 点缀色保持克制：每个页面一个视觉焦点；品牌资产（山径手记/贴纸/等距插画）不被通用风格覆盖。
- 高对比/色弱友好：状态不能只靠颜色（配文字/图标/形状）；B22 做一次色弱与高对比走查。
- 例外登记：Passport 固定浅色纸、地图/海报绘制色板、日程 6 类标签色、主题预览 swatch 等，B2 逐项登记理由、范围与复核日期（§7）。

---

## 3. 工作流总览与门禁

```
P0 基线与方向（B0 基线 → B1 方向）
      ↓  G0 基线签收（B0 P0/P1 清单确认）
P1 设计系统规范（B2 规范；只写文档与 token 草案，不改 Flutter 代码）
      ↓
B3 HTML 风格确认 demo → G1 风格确认门禁（已确认 2027-01-01 → 冻结 design.md v1.0）
      ↓
P2 Flutter 落地与铺开（进行中：B4 字体/token 实现 → B5 三屏试点 → G2 试点验收 → B6 壳层 → B7–B19 逐屏）
      ↓
P3 交互与动效专项（B20–B21；规则已在 B2 定义、B5 试点，此处做全量审计/收口）
      ↓
P4 设计 QA 与可访问性（B22 全量 QA → B23 设备与端到端 → G3 发布就绪）
      ↓
P5 固化与防回归（B24）→ 发布/观察（§9）
```

**唯一设计真源：[design.md](design.md)**——B1 填写 §1–§2（设计原则、方向、毛玻璃规则、字体候选）；B2 填写 §3–§5（字体、字阶、色彩、间距/圆角/材质、组件状态、动效 tokens、使用规则、跨平台与可访问性）；B3 的 HTML demo 逐项验证它；G1 已确认并冻结 v1.0；P2 起实现以它为准，任何 token/风格改动先改 `docs/design.md` 再改代码。**真源层级**：用户确认的决策 > 冻结版 `docs/design.md` > 代码 token（必须与之一致） > HTML demo / 截图（说明性，不是规范）。

### 3.1 门禁总表

> 所有人工审核、测试、检查与门禁签收由用户一人完成；Agent 负责准备证据、检查清单、自动化测试与修复，CI 负责自动校验。

| 门禁 | 时机 | 输入 | 通过条件 | 不通过 |
|---|---|---|---|---|
| **G0 基线签收** | B0 完成后、B1 开始前 | B0 基线报告 + 截图 | P0/P1 问题与级别确认；P0 修复归属（B4/B5 或独立 hotfix）明确 | 补充诊断/证据后再进入 B1 |
| **G1 风格确认** | **已通过（2027-01-01）** | `docs/design.md` v1.0 冻结 + B3 v5 demo + 评审记录 | 用户已确认「风格 OK，进入 P2」；对比度/触摸/溢出实测通过；4 语言与 light/dark 样张通过；Allo（含数字 4A）/ 白框摄影（1A / 2A / 3A）/ Kubai / 动效 / 精简文案 / E1–E8 已确认；P2 待用户发令启动 | 已通过；返工 P1 仅改文档与 demo，不动 Flutter 代码 |
| **G2 试点验收** | B5 完成后、B6–B19 铺开前 | 3 个试点屏前后截图 + golden + 走查记录 | 试点屏与 demo 逐项对拍一致；token/字体/玻璃/回退在 light/dark、4 语言、200%、低端机/Web 下通过；B0 相关 P0 关闭 | 修 B4/B5；必要时回到 P1 调整规范 |
| **G3 发布就绪** | B23 完成后、发布前 | QA 报告 + 设备矩阵 + 性能记录 + 回滚/发布方案 | P0/P1 清零或登记豁免；CI 全绿；核心旅程通过；性能预算达标；回滚/灰度方案明确 | 修复后重新验收；不得带 P0 发布 |

### 3.2 关键原则

1. **审查贯穿全程**：B0 基线审查是开方前诊断；每批改造用审查清单验收；P4 由用户按 Agent 准备的清单做设计 QA 验收（Agent 提供证据/脚本/修复）。
2. **先规范后实现**：P1 只产出设计系统规范与 token 草案，**不改 Flutter 代码**；G1 确认前不做昂贵的 Flutter/golden 改动。
3. **G1 是硬门禁**：你确认风格前不进入 P2；不通过就修改或返工 P1（只改文档与 HTML demo），确认后冻结设计系统 v1.0。
4. **P2 先试点再铺开**：先做 Flutter 字体/token 实现与 3 屏试点对拍，验证与 HTML 样张一致后再逐屏铺开。
5. **每批独立**：一个批次一个提交/PR，独立验收、独立回滚，不混批。
6. **Shift-left**：a11y、动效、文案与状态规则在 P1 定稿、P2 试点；P3/P4 是加固与验收，不是第一次考虑这些问题。
7. **P0 优先**：B0 的 P0（主按钮不可见、对比度、触控目标）在 B4/B5 首批关闭；任何批次发现新 P0，停止扩展、先修 P0 并补回归。

---

## 4. 阶段与批次

### P0 · 基线与方向

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B0** 基线诊断（只读） | 设计资产盘点（tokens / 字体 / 组件 / 硬编码色值字号时长）；四维现状审查（视觉一致性 / 排版 / 交互 / 动效）；a11y 与 4 语言基线；核心页面 light/dark 截图留档；对照各 feature 设计文档 | [docs/review/ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md)（P0×3 / P1×11 / P2×18 / P3×6 + 证据 + 保留/收敛清单）+ 21 张 light/dark 截图 | **已完成 2027-01-01**：问题有截图或代码证据与级别；`node tools/check_docs_links.mjs` 通过；未改 `lib/`/golden |
| **B1** 方向与设计原则 | 填写 `docs/design.md` §1–§2：将 §2.1 细化为正式设计原则；毛玻璃使用规范（层级、对比度、回退、性能预算）；色彩/图形/点缀色方向；信息架构与入口层级调整建议（含核心旅程/任务清单）；字体候选与样张计划；"不做什么"清单；回应 B0 的 P0/P1 | `docs/design.md` v0.2（§1–§2） | 方向、材质规则、IA 调整点、字体候选经确认；B0 每个 P0/P1 在方向中有回应；文档链接检查通过 |

### P1 · 设计系统规范（编写 `docs/design.md`，只写文档与 token 草案，不改 Flutter 代码）

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B2** 设计系统定义 | 基于 P0 产出与现有 `DesignTokens` / `AppTextStyles` / `MotionTokens` / `layout.dart`，填写 `docs/design.md` §3–§5（升至 v1.0 草案）：token 分类/命名/版本（primitive → semantic → component）、字体系统、字阶与排版（含 CJK 分档与最小字号）、色彩与对比度矩阵、间距/圆角/阴影/描边、毛玻璃材质 token（blur sigma / 表面透明度 / 高光描边 / 回退色 / 性能预算）、组件清单与状态矩阵/无障碍契约、图标与插画、动效 tokens（时长/曲线/编排/减弱动效）、交互模式草案、文案与术语规则、使用规则与禁止项、跨平台差异矩阵与可访问性、例外登记表 | `docs/design.md` v1.0 草案 | 文档完整；对比度矩阵逐项计算；4 语言字体/字阶/断行规则明确；毛玻璃含回退规则；组件/动效/文案/平台/a11y 规则齐全；未改 `lib/` |

### G1 · 风格确认门禁（审阅 `docs/design.md` + HTML 简单 demo → 你确认风格 → 不认同可修改/返工 P1）

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B3** HTML 风格确认 demo（v5） | 在 `design-demo/ui-ux-direction-demo.html` 做自包含 HTML 原型：430px 手机框、light/dark、4 语言切换；3 个代表屏（首页可交互 5 Tab + 专注会话 + 设置）+ 设计 token 与字体样张面板（Allo vs Figtree vs Plus Jakarta Sans、Noto Sans CJK、Playfair、Allo Numeric）+ Kubai 图标面板；内容照片暖白画框（大图 5dp / 缩略图 3dp，全幅专注与地图不加框）；毛玻璃材质示例（底栏 / 控制坞 / 浮层 + 纯色回退 + 最坏背景对比度）；交互动效（Tab 胶囊滑动、页面推入/返回、按钮按压回弹、分段滑块、开关、暂停卡、混音 Sheet、数值滚动、山径线生长）；大字号 200%、减弱动效/透明度；文案精简并取自现有 ARB / 页面；用 `apple-design`、对比度脚本评审并迭代 | `design-demo/ui-ux-direction-demo.html` + 评审记录 `docs/review/ui-ux-direction-demo-review-2027-01.md` + `docs/design.md` v1.0 冻结 | 已完成并获 G1 确认：对比度/触摸/溢出实测通过；与现有品牌语言一致；4 语言与 light/dark 样张完整；light/dark、4 语言、Allo 含数字、白框摄影（1A / 2A / 3A）、Kubai、毛玻璃、动效、精简文案确认 |
| **G1 门禁** | 用户审阅 B3 v5 demo 与 `docs/design.md` v1.2 草案：**已通过（2027-01-01）** → 冻结 `docs/design.md` v1.0；P2 待用户发令启动（用户要求先不执行） | `docs/design.md` v1.0（冻结）+ 确认记录（1A / 2A / 3A / 4A） | 已确认「风格 OK，进入 P2」；P2 尚未执行 |

### P2 · Flutter 落地与全面铺开（G1 确认后执行）

| 批次 | 范围 | 重点 / 验收 |
|---|---|---|
| **B4** 字体定稿 + Flutter 主题/tokens 实现 | 落地字体资产、OFL、`pubspec.yaml`、`AppFonts`；实现 `DesignTokens` / `AppTextStyles` / `MotionTokens` / `layout.dart` 的新增 token 与毛玻璃材质（不改页面）；**首批修复 B0 P0：`AppButton` 按 variant 取前景色（primary/destructive）、`inkMuted` 对比度校准或新增语义 token、补对比度单测 + 主题 demo**；明确 9 个 DesignTokens 与 web CSS 的契约（见 §7） | `node tool/run_gates.mjs --smoke`；`dart run tool/check_layers.dart`；token/对比度单测 + 主题 demo；locale golden 按预期更新并记录；B0 P0 修复有回归测试 |
| **B5** 试点屏对拍（首页 / 专注会话 / 设置） | 按冻结的设计系统改 3 个试点屏，与 HTML 样张逐项对拍；验证 light/dark、4 语言、1.3×/2.0× 字号、毛玻璃性能与回退；**关闭试点屏相关的 B0 P0/P1**；通过 **G2** 后才铺开 | `node tool/run_gates.mjs --changed` + 受影响 golden + 前后截图（`docs/review/assets/`）+ 人工走查 + G2 签收；对比度/触控/溢出/性能记录 |
| **B6** 全局壳层 | `app_shell.dart`、`BottomNav`、`OverlayHost/OverlayStage`、Sheet / Dialog / Toast、Tab 转场、全局背景与材质、Android 返回键/iOS 边缘返回、安全区 | 底栏毛玻璃（含暗色表面）与对比度、浮层层级、转场一致性、安全区、键盘/焦点、减弱动效与透明度回退 |
| **B7** 首页 `home` | 全部卡片、主 CTA、空/载入/错误状态 | 首屏主行动、信息层级、卡片节奏、毛玻璃边界；B0 相关 P0/P1 关闭 |
| **B8** 专注会话 `focus_session` | 出发配置 Sheet、进行中、暂停/结束确认、漫游出发配置 | 计时数字、点击区域、专注态低干扰、动效与触觉、地图浮层可读性 |
| **B9** 探索 `explore` a | 搜索面板、路线列表/详情、地图覆盖层/标签/空状态 | 搜索效率、列表密度、地图浮层可读性、4 语言长文案 |
| **B10** 探索 `explore` b | 地球/地图周边控件、加载/错误/降级状态 | 加载态、错误回退、控件层级；不改既有 3D 地球视觉规范 |
| **B11** 结算 `settlement` | 专注结算、漫游结算、分享/导出 | 数据展示层级、主行动（验证 A1 修复）、庆祝动效节制、数字可读性 |
| **B12** 旅记 `journal` | 日记 / 成就 / 明信片三分区、日记详情、日历/时间流 | 保留手账/贴纸语言；长文排版、图片加载、CJK 混排；Passport 浅色纸例外登记 |
| **B13** 足迹 `archive` | 列表、详情、trek report、统计/日历 | 图表与数字可读性、筛选效率、空状态、色弱友好 |
| **B14** 日程 `schedule` a | 课表/列表展示、空状态、提醒 | 时间网格可读性、密度、色弱友好、B0 的 8.5–11.5px 小字清理 |
| **B15** 日程 `schedule` b | 编辑/表单/时间选择/冲突与错误 | 表单校验、错误提示、键盘与输入类型、保存反馈、触控目标 |
| **B16** 设置 `settings` + 商店 `store` | 设置列表/分组/开关、购买与权益状态 | 分组层级、开关触控区（回归共享组件）、价格/权益信息清晰度、自建控件收敛 |
| **B17** 引导 `onboarding` + 结伴 `party` | 引导流程、结伴创建/等待/结算 | 首启转化路径、进度感、等待与空状态、分享海报；Onboarding 色板回归 token/对比度修复 |
| **B18** 全局状态与长尾 | 空/载入（骨架屏）/错误/离线/权限；长文案与 i18n 极端；大字号；Toast/反馈；`break-ui` 极端数据 | 状态覆盖完整、断行与截断、文本缩放不破版、4 语言极端数据；状态组件统一 |
| **B19** 全量设计一致性回归 | 所有页面 vs 设计系统 v1.0 / HTML 样张的一致性走查（token、材质、字阶、组件状态）；B0 问题闭环；例外登记复核 | 偏差清单清零或登记豁免；产出走查记录；例外表更新 |

### P3 · 交互与动效专项（规则已在 B2/B5 左移，此处全量审计与收口）

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B20** 交互规范与审计 | 导航/返回（Android 返回键/预测性返回、iOS 边缘返回）、手势（下拉、横滑、长按、拖拽、底部弹层）、表单输入、触控反馈与触觉、状态转换、键盘/焦点；修复不一致 | `docs/design.md` 交互章节 + 代码修复 + 走查记录 | 真机/模拟器/Web 预览走查；点击区域 ≥44/48dp；状态转换无跳变；手势可打断 |
| **B21** 动效审计与统一 | 硬编码时长/曲线盘点、转场编排、微交互、减弱动效、性能（60/120fps、低端机/Web 预览、毛玻璃成本） | 动效 token 收敛 + 性能记录 | 无掉帧回归；`disableAnimations` 行为正确；与 `MotionTokens` 一致；p95 帧时间达标 |

### P4 · 设计 QA 与可访问性

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B22** 可访问性 + 语言 + 极端数据 | 对比度、点击区域、语义标签/屏幕阅读器（TalkBack/VoiceOver）、文本缩放 200%、颜色独立、减弱动效/透明度、高对比（如支持）；4 语言长文案/断行/数字日期/空状态；`break-ui` 极端数据（空列表、超长名、大数字、错误输入） | `docs/review/ui-ux-qa-report.md` + 修复 | P0/P1 清零或明确豁免；对比度脚本 100% 通过；4 语言走查记录；极端数据用例通过 |
| **B23** 设备与端到端验收 | Android / iOS 真机或模拟器、light/dark、Web 预览、小屏/平板/横屏（按 §14 确认范围）、性能抽查、发布候选冒烟 | QA 报告更新 + 修复 | 核心旅程走通；P0/P1 清零或豁免；CI 全绿；性能预算达标；通过 **G3** |

### P5 · 固化

| 批次 | 内容 | 产出 | 验收 |
|---|---|---|---|
| **B24** 固化与防回归 | 设计系统文档与代码同步；token 使用约束（禁止硬编码色值/字号/时长，必要时加测试/lint）；关键状态补 golden；涉及公共主题接口/边界的改动更新 `docs/architecture.md` 或补 ADR；把 UI/UX 自检清单并入 `docs/agent-workflow.md` 或 PR 模板；`design.md` 版本/变更记录与例外登记复核；manual 截图脚本固化 | 文档、测试、必要的 ADR | `node tools/check_docs_links.mjs`、`node tool/run_gates.mjs --skip-builds`（或 CI 全量）；新增约束检查生效 |

### 4.1 批次依赖与并行边界

| 依赖/并行 | 规则 |
|---|---|
| B0 → B1 → B2 → B3 → G1 | 串行；B1/B2 只改文档，B3 只改 `design-demo/` 与评审记录 |
| G1 → B4 → B5 → G2 → B6 | 串行；B4 只动主题/tokens/核心组件，B5 只动 3 个试点屏；G2 未通过不铺开 |
| B6 → B7–B17 | 壳层先于逐屏；B7–B17 之间如并行，必须 feature 目录互不重叠且不共用同一共享文件/golden/ARB（见 [agent-workflow.md](agent-workflow.md) §2） |
| B7–B17 内部顺序 | 按 B0 问题密度与核心旅程可调整（B0 建议优先关注 schedule / settings / settlement / onboarding 的 P0/P1），但每批范围/验收独立 |
| B18/B19 | 在 B7–B17 完成后；B18 可提前准备状态组件，B19 必须最后做一致性回归 |
| B20–B21 | 在 P2 之后全量审计；可在 B18/B19 期间开始准备/审计，但修复以 B19 后基线为准 |
| B22 → B23 → G3 → B24 | 串行；B24 最后固化，不与其他批混提交 |
| 共享资源 | `core/theme/*`、`l10n/arb/*`、`data/providers.dart`、`shared/map/trail_map.dart`、`app/overlay_host.dart`、golden 基准、`pubspec*` 必须串行；同一时间只允许一个批次改 golden |

---

## 5. 每批执行流程（SOP）

> 回答「执行 P1 及以下时具体要做什么、要读什么」：每批都按同一套入口条件 → 执行 → 自检 → 门禁 → 交付流程走，避免漏读上阶段产出或跳过验收。

### 5.1 入口必读文档（Definition of Ready）

| 执行阶段 | 必须先读 | 目的 |
|---|---|---|
| 所有批次 | [AGENTS.md](../AGENTS.md)、[architecture.md](architecture.md)、[testing.md](testing.md)、[agent-workflow.md](agent-workflow.md) §2、本计划当前批次与 §12 进度记录 | 仓库规则、分层、门禁、共享文件与并行边界 |
| 涉及某 feature 时 | 该 feature 的 README 与现有设计文档（如 `docs/travel-journal-design.md`、`docs/schedule-plan-design.md`、`docs/onboarding-redesign.md`、`docs/explore-map-ia-redesign.md`、`docs/achievement-design.md`、`docs/party-trek-focus-design.md`、`docs/page-transition-motion-design.md` 等） | 不推翻既有设计意图；明确哪些是品牌资产 |
| P0 的 B1 | B0 产出的 [docs/review/ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md) | 方向与原则必须回应基线问题 |
| P1 的 B2 | B0 基线报告、B1 方向文档、`DesignTokens` / `AppTextStyles` / `MotionTokens` / `layout.dart`、`docs/assets-optimization.md`；`apple-design` 的 `SKILL.md` 与 improvement mode 说明（`ui-research` 仅在查具体先例时按需调用） | 设计系统定义不脱离现有 token 与品牌 |
| G1 的 B3 | P1 的 `docs/design.md` v1.2 草案（已冻结为 v1.0）、B1 方向文档、B0 基线中的问题清单、`apple-design` 的 `SKILL.md` 与对比度脚本说明 | HTML demo 逐项验证 P1 规范与基线问题 |
| P2 的 B4–B5 | G1 确认后的冻结版 `docs/design.md`、`design-demo/ui-ux-direction-demo.html` 与评审记录、`docs/assets-optimization.md`、`pubspec.yaml`、`lib/core/theme/*`、`lib/app/theme/*`、B0 P0 清单 | 字体/token 实现与试点对拍有唯一真源；P0 有归属 |
| P2 的 B6–B19 | 冻结版设计系统、B5 试点对拍记录、该批 feature 的设计文档与 README、P0 基线中与该 feature 相关的问题 | 逐屏改造不偏离已确认风格 |
| P3 的 B20–B21 | 冻结版设计系统、`MotionTokens`、P2 各批交付记录、Emil 对应子 skill 的 `SKILL.md`（`emil-design-eng` / `improve-animations` / `choreograph` / `gestures`）+ `apple-design` 的 HIG/动效章节 | 交互/动效审计有依据、有方法 |
| P4 的 B22–B23 | P0 基线、冻结版设计系统、P2/P3 变更记录、`apple-design` 对比度脚本说明、Emil `break-ui` 的 `SKILL.md` | 对照基线验证问题已闭环 |
| P5 的 B24 | 全部阶段产出、[docs/README.md](README.md)、门禁与测试文档 | 文档与防回归完整 |

> 使用任何 skill 前先读它的 `SKILL.md` 与对应章节；skill 的通用建议必须先用现有设计文档与品牌语言过滤，不直接套用；每批最多 1 主 + 1 辅（§6）。

### 5.2 每批执行步骤（8 步）

1. **读入口文档**：按 §5.1 读完本批必读项；确认本批范围、依赖、门禁与「不做什么」；确认本批使用的 skill 入口（§6）。
2. **检查共享文件与工作区**：确认是否触及 `core/theme/*`、`l10n/arb/*`、`data/providers.dart`、`shared/map/trail_map.dart`、`app/overlay_host.dart` 或 golden（见 [agent-workflow.md](agent-workflow.md) §2）；确认工作区没有需要保留的无关改动；确认当前分支/提交可回滚。
3. **留基线快照**：涉及页面的 light/dark 前后对照截图；记录当前 golden 状态；审查类批次先记录现状证据；性能相关批次先记录帧时间/启动/内存基线。
4. **执行**：
   - **审查类**（B0、B18 走查、B19 回归、B20、B22）：按 skill 流程产出 P0–P3 问题清单，每条带证据（截图 / `文件:行` / 对比度数值 / 点击尺寸 / 帧时间 / 复现步骤）；对照 B0 基线去重，不重复报已知问题。
   - **规范类**（B1、B2）：只改 `docs/`（与设计 token 草案），**不改 `lib/` 代码**；每个规则写清「适用 / 不适用 / 回退」；新增/变更 token 走 §7 版本流程。
   - **样张类**（B3）：只改 `design-demo/` 与评审记录；文案取现有 ARB/页面，不编造内容；样张不是规范，规范在 `docs/design.md`。
   - **实现类**（B4–B17、B20–B21、B24）：严格使用冻结版设计系统 token，不临时发明新风格；需要新增/变更 token 时先更新 `docs/design.md`（并判断是否触发 G1 复审），再改 theme 层，再改页面；B0 相关 P0/P1 在对应批次关闭并补回归测试/golden。
5. **自检（Definition of Done）**：逐项过视觉一致性（无硬编码色值/字号/时长，例外已登记）、排版（字阶/行高/截断/混排/最小字号/200% 缩放）、交互（状态/点击区 ≥44/48dp/反馈/手势/返回）、动效（token/减弱动效/可打断/帧时间）、a11y（对比度/语义/读屏/颜色独立/减弱透明度）、i18n（4 语言走查、伪语言、日期/数字/单位、无硬编码可见文案；改 ARB 后 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`）、平台（iOS/Android 安全区与返回）、性能（毛玻璃/动画/启动无回归）、内容（文案真实、动作词一致）。
6. **跑门禁**：小改 `node tool/run_gates.mjs --smoke`；每批 `node tool/run_gates.mjs --changed`；提交前 `--skip-builds` 或 CI 全量兜底；改文档跑 `node tools/check_docs_links.mjs`。不要并发跑两个 `flutter test` / `flutter build`；本机低内存时按 AGENTS 降级到 `gate_loop` 与 CI。
7. **交付与记录**：改动摘要 + 前后截图（如适用）+ 验收命令/实测数据 + 回滚方式；更新本计划 §12 进度记录（状态/日期/备注/更新的 golden/关闭的 B0 问题）；设计系统或例外变更同步 `docs/design.md` §6 变更记录/例外表。
8. **评审与合并**：每批一个提交/PR，附验收证据与回滚点；不把多个批次混在一个提交里；合并前确认 CI、review 与门禁；合并后观察一次 CI/回归。

### 5.3 门禁与返工规则

| 情况 | 处理 |
|---|---|
| G0 未签收（B0 问题级别有争议/缺证据） | 补证据或补充诊断后再进入 B1；不跳过基线直接做规范 |
| G1 未通过（风格不满意） | 返工 P1：修改 `docs/design.md` 与 B3 HTML demo 后再次确认；**不动 Flutter 代码**，直到确认 |
| G2 未通过（试点与样张不一致/性能或 a11y 不达标） | 修 B4/B5 后重新验收；必要时回到 P1 调整规范并更新 demo；不进入 B6–B19 铺开 |
| G3 未通过（QA/设备/性能/CI 不达标） | 修复后重新验收；P0 未清零不得发布；必要时缩小发布范围/回滚 |
| P2 中发现设计系统缺口（小改，兼容） | 先更新 `docs/design.md`（v1.x + 变更记录）与 token 测试，再改 theme 与页面；在批次记录里注明 |
| P2 中发现设计方向需大改（不兼容） | 暂停后续批次，回到 G1 重新确认（更新 HTML demo + 设计系统），确认后再继续 |
| 新发现 P0（对比度/不可见/触控/崩溃级 UI 缺陷） | 停止扩展，先修 P0 并补回归测试/golden；必要时开独立 hotfix 提交，不混入大批次 |
| 某批验收失败或视觉不达预期 | 回退该批提交（独立可回滚），不影响其他批次；必要时回到 P1 调整设计系统；更新风险记录 |
| 门禁失败（测试/golden/analyze） | 先修失败原因再交付；golden 仅在确认视觉变更为预期时更新并记录原因与文件 |
| skill 建议与设计真源冲突 | 按 §6 裁决顺序处理（用户/design.md > apple-design > Emil > 参考库），把裁决记入评审/交付记录 |
| 人工审核/测试由用户一人完成（无外部用户测试） | Agent 提供可复现的检查清单、截图、对比度/尺寸/性能数据与一键命令；用户按清单做走查、真机/读屏/4 语言验收；在 QA 报告登记范围限制（§9） |

---

## 6. Skills 分工与安装位置

**主用 2 套来源**，已安装到用户目录 `~/.agents/skills/`（`~/.claude/skills/` 有对应副本）；`ui-ux-pro-max` **默认不启用**（如需查特定 token/模式，仅在用户明确要求时作参考，不参与裁决）：

| 来源 | 已装 skill | 用途 | 不用于 |
|---|---|---|---|
| **Apple Design Skill**（`dickwu/apple-design-skill`） | `apple-design`（**dickwu 版**） | 主审查器：HIG + 设计工艺视角，支持 Flutter（`references/cross-platform.md`）；review / improvement mode、对比度脚本 `scripts/contrast.mjs` | 不替代产品决策与品牌判断；不照搬其 Web/CSS 实现 |
| **Emil Kowalski Skills**（`emilkowalski/skills`） | `emil-design-eng`、`improve-animations`、`choreograph`、`gestures`、`ui-research`、`break-ui` | 交互与动效专项：动画决策/审计/编排、手势、竞品模式（按需）、极端数据（**不含** `apple-design`，见下） | 不做整体设计系统/可访问性裁决；Web/React 代码不直接照搬 |

已移除（避免 skill 过多）：`flutter-improve-design`、`flutter-ui-essentials`、Taste Skill（安全扫描风险）；`ui-ux-pro-max` 从必需来源中移除（需要时可显式作为可选参考，不进默认流程）。

**同名冲突与安装现状（2027-01-01 核实）**：
- `emilkowalski/skills` 仓库里也有一个叫 `apple-design` 的 skill（MIT，内容是从 WWDC 流体交互提炼的 **Web 原语**：Pointer Events、springs、CSS；见其 `skills/apple-design/SKILL.md`），与 `dickwu/apple-design-skill`（HIG 123 页 + 对比度脚本 + Flutter 翻译）**同名但不同内容**。
- 当前磁盘上 `~/.agents/skills/apple-design` 与 `~/.claude/skills/apple-design` 都是 **dickwu 版**（README 指向 `dickwu/apple-design-skill`，含 `scripts/contrast.mjs` 与 `references/hig/`）；**不要安装/更新 Emil 的同名 `apple-design`**，否则同名目录会被覆盖。
- 仓库根 `skills-lock.json` 与磁盘不一致：它把 `apple-design` 记在 `emilkowalski/skills` 名下，锁定 24 个 skill（22 个 Emil + 已移除的 `design-taste-frontend` + `stringers`），其中实际安装的 Emil 子集只有 `emil-design-eng`、`improve-animations`、`choreograph`、`gestures`、`ui-research`、`break-ui` 六个（`ui-research` 还不在 lock 里）。**本轮不执行 `npx skills update` / 全量重装**；`skills-lock.json` 已在架构审计中标记为仓库噪音，清理/归档另行处理。
- 另：`docs/page-transition-motion-design.md` 中“本地 `.agents/skills/` 是 emilkowalski/skills 全量”的表述已过时（实际是用户目录子集）；方法论结论仍有效。

**每批 skill 使用表**：

| 批次 | 主 skill | 辅助（可选/按需） | 用法 |
|---|---|---|---|
| B0（已完成） | `apple-design`（review）+ 对比度脚本 | — | HIG/a11y 视角 + hex 对比度计算 + 截图证据 |
| B1 | `apple-design`（improvement mode） | `ui-research`（仅在需要竞品/先例时） | 方向与原则、IA 建议；不套通用风格 |
| B2 | `apple-design`（规范/审查） | `ui-research`（按需） | token/字阶/材质/组件/动效/文案/a11y 规范；对比度矩阵 |
| B3 | `apple-design`（review）+ 对比度脚本 | — | HTML 样张评审 v1–v5 迭代；对比度/触摸/溢出/动效实测 |
| B4–B19 | `apple-design`（review） | `ui-research`（按需） | 每批审查清单 + 对比度/触控/a11y 证据；B18 可加 `break-ui` |
| B20–B21 | `emil-design-eng` / `improve-animations` / `choreograph` / `gestures`（按问题选一个入口） | `apple-design`（HIG/对比度复核） | 交互/动效审计、编排、手势、性能；方法论→Flutter 翻译 |
| B22 | `apple-design`（a11y/对比度） | `break-ui` | 全量 a11y + 4 语言 + 极端数据 |
| B23 | `apple-design`（设备走查清单） | — | 真机/模拟器/Web 预览验收 |
| B24 | — | — | 仓库门禁与文档固化 |

**搭配原则（多 skill 怎么一起用）**：
1. **每批最多 1 个主 skill + 1 个辅助 skill**：不是所有 skill 同时投票；审查/规范批（B0–B3、B22）由 `apple-design` 主审；动效/交互批（B20–B21）由 Emil 主刀（按问题在 `emil-design-eng` / `improve-animations` / `choreograph` / `gestures` 中选一个入口），`apple-design` 只复核 HIG/对比度；`break-ui` 只在 B18/B22 压测；`ui-research` 只在需要查竞品/先例时按问题调用。
2. **裁决顺序**：用户确认的决策 / 冻结版 `docs/design.md` > `apple-design`（可访问性、HIG、对比度） > Emil（动效/手势细节） > 其他参考。冲突时以高优先级为准，并把裁决记入对应批次的评审/交付记录。
3. **方法论可迁移，代码不照搬**：Emil 与 Emil 版 `apple-design` 的示例是 Web/React/CSS（如 Base UI、Vaul、Motion、Pointer Events），落到 Flutter 必须翻译为 `AnimationController` / `Animated*` / `GestureDetector` / `AppPressable` 等原语；任何 skill 的通用风格/色板不得覆盖品牌资产与现有 `DesignTokens`。
4. **Emil 内部职责重叠**：`emil-design-eng` 管“该不该动 + 单个交互”，`improve-animations` 管“已有动效审计/修复”，`choreograph` 管“多元素编排”，`gestures` 管“拖拽/滑动/Sheet”；同一问题只选一个入口，不并行套用。

**阶段对应**：
- P0：B0 → `apple-design`（review）+ 对比度脚本（已执行）；B1 → `apple-design`（improvement mode）。
- P1：B2 → `apple-design`（规范/审查）；B3 → `apple-design` + 对比度脚本。
- P2：B4–B19 → `apple-design`（review）+ `ui-research` / `break-ui`（按需）。
- P3：B20–B21 → Emil `emil-design-eng`、`improve-animations`、`choreograph`、`gestures` + `apple-design` HIG/对比度复核。
- P4：B22–B23 → `apple-design` 对比度脚本 + Emil `break-ui`（B22）。
- P5：B24 → 仓库门禁。

---

## 7. 设计系统治理与版本

### 7.1 真源与文件关系

| 层级 | 文件/产物 | 约束 |
|---|---|---|
| 决策 | 用户确认记录、本计划 §0 | 最高优先级；改变方向需重新走 G1 |
| 规范 | `docs/design.md`（冻结版 v1.0 → 后续版本） | 唯一设计规范真源；所有 token/规则以它为准 |
| 代码 | `lib/core/theme/*`、`lib/app/theme/*`、`lib/core/widgets/*` | 必须与 `docs/design.md` 一致；不一致视为缺陷 |
| 样张/证据 | `design-demo/ui-ux-direction-demo.html`、`docs/review/**`、`docs/review/assets/**`、golden | 说明与验收证据，不是规范；不得反向覆盖 `design.md` |
| 架构/契约 | `docs/architecture.md`、`docs/contracts/*`、`docs/decisions/*` | 改公共主题接口/边界/数据契约时同步；必要时补 ADR |

### 7.2 Token 分类、命名与契约

- **分层**：primitive（原始色/字号/时长）→ semantic（bgCanvas、inkMuted、textBody、blurSheet）→ component（仅组件内部使用）；页面只使用 semantic/component token，不直接引用原始值。
- **命名**：语义 + 角色（如 `bg.canvas`、`text.secondary`、`space.4`、`radius.md`、`blur.sheet`、`motion.enter`）；新增/改名先在 `docs/design.md` 定义。
- **主题**：light/dark 两套必须同源派生；如支持高对比/减弱透明度，作为 token 的变体或回退，不另起一套色板。
- **DesignTokens 与 web CSS 契约**：现有 9 个 `DesignTokens` 与根目录 `web/src/index.css` 逐项对齐，由 `test/theme/design_tokens_test.dart` 守护。B0 发现 `inkMuted` 需校准：
  - 优先方案：**保留 9 个 legacy token 与 web 对齐不变，新增语义 token（如 `text.muted`/`text.tertiary`）供新 UI 使用**；
  - 若确需改 9 个 token 的值，必须补 ADR 并决定是否同步 `web/src/index.css`（本轮范围不动 `web/`，需用户确认后另行处理）；不得静默破坏对齐测试。

### 7.3 版本与变更流程

| 变更类型 | 版本 | 流程 |
|---|---|---|
| 兼容新增（新 token/组件/规则） | v1.x（minor） | 更新 `docs/design.md` §6 变更记录 + 对应单测/主题 demo；在批次记录注明；不需要重新 G1 |
| 视觉/语义破坏性变更（改既有 token 含义、字体、方向） | v2.0（major） | 暂停后续批次，回到 G1：更新 `design.md` 与 demo，经用户确认后继续 |
| 品牌例外 | 登记表 | 在 `docs/design.md` 例外表登记：对象、理由、范围、负责人、复核日期；B19/B22 复核 |
| 组件废弃 | 迁移表 | 标注旧组件 → 新组件、迁移批次、删除条件；B24 清理 |

**例外登记候选（B2 确认）**：Passport 固定浅色纸（成就页刻意决策）、地图/海报绘制域色板、日程 6 类标签色、主题预览 swatch、旅记装饰字体（canvas 专用）。例外不是免检：仍需满足对比度/触控/性能，或明确记录豁免理由。

### 7.4 角色与职责（RACI 简版）

| 角色 | 职责 |
|---|---|
| 用户（产品 owner / 唯一人工审核、测试、验收与最终裁决） | 确认方向（B1）、风格（G1）、试点（G2）、发布就绪（G3）、例外与重大取舍；执行人工走查、真机/模拟器、读屏、4 语言与极端数据验收 |
| 设计/实现负责人（执行 Agent） | 编写 `design.md`、基线/样张/评审、实现与自测；运行自动化测试/门禁；准备检查清单、截图、对比度/尺寸/性能证据与修复；维护 token/例外/变更记录 |
| 工程门禁（仓库测试/CI/review） | analyze/test/golden/layers/docs links；自动校验不回退（人工结论仍由用户确认） |
| 设计 QA 产出（B22–B23，用户执行） | 用户按 Agent 准备的清单做 a11y/4 语言/设备/极端数据走查；Agent 修复并更新 QA 报告与豁免清单 |

---

## 8. 验收指标与测试矩阵

### 8.1 可度量验收指标

| 类别 | 指标 | 目标 | 验证方式 | 批次 |
|---|---|---|---|---|
| 对比度 | 普通文本/大字对比度 | 普通文本 ≥4.5:1；大字/粗体 ≥3:1；token、组件、页面 100% 通过 | 对比度脚本 + 矩阵单测 + 截图抽查 | B4/B5/B22/B24 |
| 触控 | 交互热区 | 所有交互 ≥44×44dp；主要 CTA 高 ≥48dp；相邻热区不误触 | 组件单测/走查 + 真机/模拟器 | B5–B17/B20/B22 |
| 排版 | 字号与语义字阶 | UI 文本 ≥11px；正文 ≥14–15px；辅助 ≥12px；页面不直接写原始 size | 静态检查 + 走查 | B2/B4/B5–B17/B24 |
| 文本缩放 | 200% 不破版 | 4 语言核心屏 1.3×/2.0× 无溢出/截断关键动作词 | 溢出测试 + 截图 | B5/B18/B22 |
| i18n | 4 语言质量 | ARB 4 语言对齐；无硬编码可见文案；日期/数字/单位走格式化；无截断/歧义 | `i18n.dart` 检查 + 伪语言 + 4 语言走查 | B2/B5–B17/B18/B22 |
| a11y | 语义/读屏/焦点/颜色独立 | 图标按钮 100% label；核心旅程 TalkBack/VoiceOver 通过；状态不只靠颜色；焦点顺序合理 | Semantics 测试 + 真机读屏走查 | B22/B23 |
| 动效 | token 与减弱动效 | UI 动效 100% 使用 `MotionTokens`（例外登记）；`disableAnimations` 覆盖所有动效；可打断 | 静态检查 + 测试 + 走查 | B4/B5/B20/B21/B24 |
| 性能 | 帧时间/毛玻璃/启动/内存/包体 | 核心旅程无明显掉帧；p95 帧时间在目标设备达标（60fps ≤16.7ms，120Hz 设备目标 ≤8.3ms）；毛玻璃 ≤2 层/屏；低端机/Web 回退可用；启动/内存/包体无显著回退 | 性能采样 + 真机/模拟器 + Web 预览 | B4/B6/B21/B23 |
| 视觉回归 | golden / 截图 | 关键屏/状态/主题/语言 golden 通过；更新有原因记录；前后对拍一致 | golden + 截图脚本 + review | B4/B5/B19/B24 |
| 工程 | 门禁 | analyze 0 issue；check_layers ok；测试/golden/文档链接通过；无新增硬编码（或已登记） | 仓库门禁 + CI | 每批/B24 |
| 发布 | 稳定性与反馈 | 无新增崩溃/ANR 回归；反馈问题有分诊；回滚路径验证 | 发布后观察 + 反馈渠道 | B23/发布后 |

> 具体数值（如最小字号、帧时间目标、包体增量阈值）在 B2/B4 定稿并写入 `docs/design.md`；本表是验收口径框架。

### 8.2 测试矩阵

| 维度 | 覆盖 | 自动化（Agent/CI） | 人工（用户一人执行） |
|---|---|---|---|
| 主题 | light / dark | 截图/golden、对比度脚本 | 真机观感/暗色走查 |
| 语言 | zh / en / ja / zh_Hant（+ 伪语言） | ARB 对齐、溢出测试、locale golden | 4 语言走查（用户按清单） |
| 字号 | 1.0× / 1.3× / 2.0× | 溢出/布局测试、截图 | 真机动态字体 |
| 动效 | 正常 / `disableAnimations` / 减弱透明度 | 组件测试/走查 | 真机设置切换 |
| 页面 | 5 Tab + 专注会话 + 结算 + 设置 + 商店 + 引导 + 结伴 + 关键 Sheet/Dialog/Toast | 关键屏 golden/截图 | 全量走查 |
| 状态 | default / loading / empty / error / offline / permission / 极端数据 | 单测/widget 测试 | `break-ui` 极端数据走查 |
| 设备 | Android / iOS 真机或模拟器；小屏 320/360dp、大屏、平板/横屏（按 §14）；Web 预览 | CI/模拟器冒烟 | 真机/模拟器/Web 预览 |
| 性能 | 低端机/Web 预览/地球页/长列表 | 基准/采样脚本 | 真机帧时间/内存 |
| 内容 | 4 语言长文案、超长名、大数字、空列表、错误输入 | 溢出/极端数据测试 | `break-ui` + 走查 |

**证据标准**：每个问题/验收项至少带以下之一：截图（路径/前后对比）、`文件:行`、对比度数值、点击尺寸、帧时间、测试/门禁输出；截图统一存 `docs/review/assets/<批次或主题>/`；golden 更新在 PR 中列明文件与原因。

**分工约定**：自动化测试/门禁/截图脚本由 Agent 编写并运行，CI 兜底；所有人工审核、测试、检查与门禁签收由用户一人完成，Agent 负责把待验项整理成可逐条勾选的清单并附证据，修复后再交回复验。

### 8.3 自动化建议（B24 落地）

- 对比度矩阵单测（token/语义色对，light/dark）。
- 静态检查：禁止新增硬编码 `Color(0x...)` / `fontSize:` / `Duration(`（允许清单 + 例外登记）；token 使用率检查。
- 关键组件测试：最小触控尺寸、Semantics label/role、文本缩放不溢出、`disableAnimations` 行为。
- 可复用 manual 截图脚本（多语言 × 主题 × 字号；B5 前固化，替代 B0 临时脚本）。
- 主题/组件 gallery golden（独立于页面 golden，降低页面 golden 噪音）。

---

## 9. 风险、回滚与发布策略

### 9.1 风险登记

| 风险 | 影响 | 可能性 | 缓解措施 | 触发/负责人 |
|---|---|---|---|---|
| 字体迁移导致缺字/断行/宽度溢出/包体增大 | 高 | 中 | Allo 为 B3 v4/v5 默认候选（完整 TTF 2.4 MB；数字 / 计时也走 Allo 700/800 + tabular）；B3 4 语言样张 + 体积/许可核对；B4 子集化并记录体积；保留 Plus Jakarta Sans 回退；golden/溢出测试；B4 可一键回退字体 | B3/B4；设计负责人 |
| 毛玻璃在低端机/Web 掉帧或对比度不稳 | 高 | 中 | 性能预算、≤2 层/屏、最坏背景对比度测试、纯色回退、低端机/Web 实测；不达标降级 | B2/B4/B6/B21 |
| 设计系统漂移/过度设计 | 中 | 中 | 单一真源 + 版本/变更记录 + 例外表；G1/G2；B19/B24 回归 | 全程；设计负责人 |
| B0 P0 修复被推迟 | 高 | 中 | 纳入 B4/B5 首批；P0 stop-the-line；补对比度单测 + settlement golden | B4/B5；设计负责人 |
| Golden/截图回归噪音或漏检 | 中 | 中 | 主题/组件 gallery golden 与页面 golden 分层；更新记录原因；CI 全量兜底 | B4/B5/B24 |
| 批次范围膨胀/混批 | 中 | 中 | 每批独立提交/PR + 验收证据 + 回滚点；不混批；必要时拆批 | 每批 |
| 并行修改共享文件/golden 冲突 | 中 | 中 | §4.1 并行边界；共享文件/golden/ARB 串行；worktree 隔离 | 并行时 |
| 单人人工验收导致覆盖/主观偏差 | 中 | 中 | 用户按 Agent 准备的启发式清单逐项走查；Agent 提供截图/对比度/尺寸/性能等客观证据与自动化测试；QA 报告登记验收范围与未覆盖项；不做外部用户测试 | B1/B5/B22/B23 |
| 设备/系统覆盖不足（无真机/低端机） | 中 | 中 | 模拟器 + Web 预览 + CI；明确未验证项；条件允许借设备补测 | B22/B23 |
| Skills 同名覆盖/误用（Emil `apple-design`、Pro Max 通用风格） | 中 | 中 | §6 规则；不执行 `npx skills update`；每批 1 主 + 1 辅；裁决顺序；冲突记录 | 全程 |
| DesignTokens 9 项与 web CSS 对齐被破坏 | 中 | 中 | §7.2：优先新增语义 token；改 9 项需 ADR + 用户确认；单测守护 | B2/B4 |
| 4 语言文案/本地化缺口（zh_Hant 用词、ja 断行、en 扩张） | 中 | 中 | ARB 对齐 + 伪语言 + 4 语言样张/溢出/走查；条件允许母语审校 | B2/B5/B22 |
| 发布后回归/回滚困难 | 高 | 低 | 每批独立可回滚；灰度/内测；发布前 G3；发布后监控/反馈；回滚 runbook | B23/发布后 |

### 9.2 回滚策略

- **批次级**：每批一个提交/PR，独立验收、独立回滚；回滚不牵连其他批次；回滚后在 §12 记录原因。
- **设计规范级**：`docs/design.md` 版本化；回退到上一冻结版本 + 代码 token 同步回退；golden 基准随批次更新并记录，回滚时一并恢复。
- **发布级**：优先内部/测试渠道验证（TestFlight / internal track / 内部包），再考虑分阶段发布；保留上一版本可回滚；本轮不动 `server/` 与 `web/`，无需服务端回滚；发布前确认回滚 runbook（参考 `docs/runbook-release-rollback.md`）。
- **回滚验证**：每次回滚后跑对应门禁/冒烟，确认回到基线；重大回滚更新风险登记与复盘。

### 9.3 发布与观察

- 发布前：G3 签收 + 发布候选冒烟（核心旅程）+ 已知问题/豁免清单。
- 发布中：灰度/分阶段（如可用）；观察崩溃/ANR/性能/用户反馈；准备 hotfix 分支。
- 发布后：1–2 周观察期；收集反馈与性能数据；把设计修正沉淀到 `docs/design.md` 与后续批次；更新 QA 报告与进度记录。

---

## 10. 执行约定（每批通用）

- **提交粒度**：每批一个提交/PR，独立验收、独立回滚；不把多个批次混在一个提交里（遵循 `docs/execution-plan-phase3.md` 的批次精神）。
- **共享文件**：改 `core/theme/*`、`l10n/arb/*`、`data/providers.dart`、`shared/map/trail_map.dart`、`app/overlay_host.dart` 等前先读 [agent-workflow.md](agent-workflow.md) §2；并行任务不得同时改同一共享文件或 golden 基准。
- **Token 纪律**：页面不直接写原始色值/字号/时长；新增/变更 token 先改 `docs/design.md` 与 §7 流程；`DesignTokens` 9 项与 web CSS 的契约见 §7.2；例外必须登记。
- **i18n**：改 ARB 后同步执行 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`，提交生成物；不手改生成物；4 语言文案同改。
- **golden**：仅在确认视觉变更是预期时更新基准，每批记录更新的基准文件与原因（政策见 [testing.md](testing.md)）；Windows 基准；不盲目 `--update-goldens`。
- **文档**：每批完成后更新本计划 §12 进度记录；设计系统/例外变更更新 `docs/design.md` §6/例外表；改文档后跑 `node tools/check_docs_links.mjs`。
- **素材/许可**：新增字体/图片/图标必须有许可记录（OFL 等）并更新 `docs/assets-optimization.md`；不使用未授权素材。
- **隐私/截图**：样张、截图、demo 数据只用 seeded demo / 非真实用户数据；不泄露 PII。
- **不做**：不动 `web/`、`server/`；不在本计划外顺手重构架构；不把 skill 的通用风格建议直接套到品牌语言上；不改变既有 3D 地球视觉规范（除非单独批次确认）；不跳过门禁合并。

---

## 11. 涉及文件与边界

- **会改**：`focustrail_flutter/lib/core/theme/*`、`lib/app/theme/*`、`lib/app/app_shell.dart`、各 `lib/features/**/ui/**`、`lib/l10n/arb/*`、`pubspec.yaml` 与 `assets/fonts/*`（P2 的 B4 字体定稿）、受影响 golden、`docs/design.md`、`docs/review/ui-ux-*.md`、`docs/review/assets/ui-ux-*/`、`design-demo/ui-ux-direction-demo.html`、必要的 `test/support/` 截图/测试工具。
- **可能涉及**：`lib/shared/overlay/*`、`lib/core/widgets/*`、`lib/shared/map/*`（仅覆盖层/控件样式，不动引擎）。
- **不动**：根目录 `web/`、`server/`；不改变既有 3D 地球视觉规范（除非单独批次确认）；不改生产数据模型/迁移（除非 UI 需要且单独评审）。

---

## 12. 进度记录

| 批次 | 状态 | 完成日期 | 备注 / 验收证据 |
|---|---|---|---|
| B0 基线诊断 | **已完成** | 2027-01-01 | [ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md) + 21 张 light/dark 截图（`docs/review/assets/ui-ux-baseline-2027-01/`）；P0×3 / P1×11 / P2×18 / P3×6；未改 `lib/`/golden/`web/`/`server/`；`check_docs_links` 通过；P0 纳入 B4/B5 |
| G0 基线签收 | **已签收** | 2027-01-01 | 用户确认 B0 P0/P1 清单与修复归属（B4/B5 首批；A1 可独立 hotfix），与 B1 方向确认一并签收 |
| B1 方向与设计原则 | **已完成并确认** | 2027-01-01 | [design.md](design.md) v0.2 §1–§2：正式设计原则 8 条、视觉方向与记忆点（山径线）、毛玻璃材质边界/对比度/回退/性能方向、色彩与图形/点缀色方向、字体候选与样张计划、IA 与入口层级建议（含核心旅程/任务清单）、「不做什么」清单、B0 全部 P0×3 / P1×11 逐项回应、基线摘要/验收口径/保留与收敛/例外候选/待确认项默认值；未改 `lib/`/golden/`web/`/`server/`；`node tools/check_docs_links.mjs` 通过；用户已确认方向/材质规则/IA 调整点/字体候选（确认进入 B2） |
| B2 设计系统定义 | **已完成（v1.0 草案）** | 2027-01-01 | [design.md](design.md) 升至 v1.0 草案（§3–§5）：token 分层/命名/版本；字体系统与 7 级语义字阶；语义色 token 与逐项对比度矩阵（`text.muted` light `#66666E` / dark `#8E8E96`、危险按钮前景 `#F8F8F6` on `#C42B32` 5.28 / `#0A0A0B` on `#E5484D` 5.06、status 单一来源、Passport 修正、Onboarding 派生色板）；间距/圆角/阴影/描边尺度；毛玻璃三档 token（regular/thick/clear）+ 最坏背景对比矩阵 + 回退与性能预算；组件清单/状态矩阵/无障碍契约/迁移表；图标与插画；单一 `MotionTokens` 动效 tokens 与旧值映射；交互模式草案；文案与术语/4 语言规则；例外登记 E1–E7；跨平台差异矩阵与可访问性契约；自动化测试矩阵；未改 `lib/`/golden/`web/`/`server/`；`node tools/check_docs_links.mjs` 通过（154 文件 / 479 链接 / 0 断链） |
| B3 HTML 风格确认 demo | **已完成 v5，G1 已确认** | 2027-01-01 | [design-demo/ui-ux-direction-demo.html](../design-demo/ui-ux-direction-demo.html)（3 屏 430px：首页可交互 5 Tab / 专注会话 / 设置；light/dark、4 语言、Allo 默认 + Figtree/Jakarta 对比、Allo Numeric 700/800 tabular（数字 / 计时）、内容照片暖白画框、Kubai Line 真实图标 44 symbol、毛玻璃 regular/thick/clear + 纯色回退、200% 字号、减弱动效/透明度；可交互 Tab 胶囊、页面推入/返回、按钮按压、分段滑块、开关、暂停卡、混音 Sheet、数值滚动；37 张截图在 `docs/review/assets/ui-ux-direction-demo-2027-01/`）；评审记录 [docs/review/ui-ux-direction-demo-review-2027-01.md](review/ui-ux-direction-demo-review-2027-01.md)：v5 迭代、对比度 14 组（13 PASS + legacy 弃用）、apple-design `contrast.mjs` 交叉校验 6 组、49 项状态审计 0 溢出 / 0 触控失败 / 0 控制台错误、减弱动效 transform none、Allo tabular 等宽实测；未改 `lib/`/golden/`web/`/`server/`；`docs/design.md` 已冻结 v1.0；`check_docs_links` 通过 |
| G1 风格确认门禁 | **已通过** | 2027-01-01 | 用户确认 B3 v5 与 `docs/design.md` 定稿：① 深色白框选 1A（保持暖白 `#F5F5F3`）；② 2A 均匀画框；③ 3A 覆盖全部内容照片（不含全幅专注与地图）；④ 4A Allo 800/700 当前数字方案；Allo（含数字）、Kubai、毛玻璃、动效、精简文案与 E1–E8 随规范冻结；`docs/design.md` 冻结 v1.0；P2 待用户发令启动 |
| B4 字体定稿 + Flutter 主题/tokens | **已完成** | 2027-01-01 | 字体：`assets/fonts/AlloVariable.ttf` 651,940 B（完整 2,461,008 B，固定 `ROND=50` + 437 码位子集，保留 `wght`/`opsz` 轴）+ `OFL-Allo.txt`，`pubspec.yaml` 保留 Plus Jakarta Sans 一键回退；`AppFonts.sans/numeric = Allo`，`AppTextStyles` 七级语义字阶（display/headline/title/body/label/caption/numeric + badge/长文）。Token：`AppSemanticTokens`（`tokens.textMuted` 等扩展 getter，9 个 legacy `DesignTokens` 与 web CSS 1:1 不变，[ADR-0015](decisions/0015-design-tokens-semantic-layer.md)）；`AppSpacing/AppRadii/AppShadows/AppBorders`；`GlassTokens/GlassQualityScope` + 共享 `GlassSurface`（full/solid/highContrast/reduceTransparency）；`MotionTokens` 全量时长曲线 + `adaptive`/`reducedMotionOf`；`AppShadTheme` 动态按 locale fallback 生成并映射语义色/输入/开关/滑块/按钮主题。P0 修复：A1 `AppButton` 按 variant 取 `text.onCta` / `text.onDestructive` / `text.primary`，移除 `FittedBox.scaleDown`，48dp minHeight + 200% 换行增高；A2 全库 91 个文件 `tokens.inkMuted` → `tokens.textMuted`，Passport `inkMuted`/`lockedInk` 与 Onboarding muted 修正；共享组件 B4 规格（AppPressable 100/220ms + reduced、AppActionRow 56/body/caption、AppSegmentedControl 44/pill/语义色、AppSwitch 52×32/热区 44、AppSlider 热区 44、AppInput 48/border.control）。测试：新增 `contrast_matrix_test`（§3.3.2 + §3.5.3 全矩阵）、`app_button_test`（A1 对比度 + 200%）、`glass_surface_test`、`motion_tokens_test`、`component_specs_test`（AppSwitch 52×32/热区 44、分段 44、ActionRow 56、Input 48、Slider 热区 44）；主题 demo 增加语义色/按钮/玻璃/字阶；`node tool/run_gates.mjs --smoke` 通过、`dart run tool/check_layers.dart` ok、`flutter analyze` 0 issue；受影响非 golden 测试通过；20 张 golden（locale/schedule/visual/passport/globe flat）按预期更新（字体迁移 + text.muted + 共享组件规格）；`check_docs_links` 通过；`web/`、`server/` 未动 |
| B5 试点屏对拍 | **已完成，G2 已签收；已合并 PR #21** | 2027-01-01 | [ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md) + 11 张截图（`docs/review/assets/ui-ux-pilot-2027-01/`）+ 6 张 pilot golden（`pilot_{home,settings,focus}_{light,dark}.png`）；首页今日卡/旅程卡/时令与编辑精选白框摄影、专注 2 层玻璃 + 64/800 计时卡 + 暂停卡 + 混音 Sheet、设置 header/账号卡/共享分段开关/44dp 步进/主题预览；新增 `photo.frame` / `photo.scrim` token、`MotionTokens.linear`、ARB 4 语言精简与季节短标签；4 语言 × 1.3×/2.0× 溢出 8/8、试点 UI 断言 4/4、对比度矩阵、`roam_session_controller_test`、pilot golden 6/6、manual 截图 9/9 通过；3 张探索页既有 golden 随地图离线 chip 10→11px 更新并复验；关闭 B0 试点相关 P0 A1/A2/I1 与 P1 T1/T2/M1/M2/Q1/L2（V3 部分）；`web/`、`server/` 未动；PR plasticpunk11/focustrail#21 已合并（merge commit `e4b15a03`） |
| G2 试点验收 | **已签收** | 2027-01-01 | 用户确认 G2，并授权合并 PR #21、更新计划并进入 B6 全局壳层改造；G2 人工走查清单见 [ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md) §7 |
| B6 全局壳层 | **已完成（已合并 PR #23；补充 PR #22）** | 2027-01-02 | [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md) + 10 张截图（`docs/review/assets/ui-ux-shell-2027-01/`）+ 2 张新 golden（`shell_nav_{light,dark}.png`）；底栏统一 `GlassSurface(glass.regular)`（light/dark token 派生、选中胶囊 `state.selected`、文字/图标 `text.primary`、非激活 ≥0.80、图标 pop 280ms、角标 11px 并入语义、E6 标签 1.3×、hidden 排除焦点/语义）；Sheet 顶部 `glass.thick`（含回退）+ grabber 36×4 + 底部安全区，修复探索筛选 Sheet 双层 AppSheet；Confirm 统一 `surface.default`/`radius.lg`/`surface.scrim`/`title`+`body`/初始焦点取消；Toast 改根级 `AppToastHost`（`glass.thick`、最大宽 360、2.8s、`liveRegion`、destructive 图标、底栏上方定位）；Tab 转场改为交叉淡入 + 8dp 上移（旧页置底不透明、完成后 Offstage 保留状态、reduce 120ms 淡入）；根级 `GlassQualityScope` + `reduceTransparencyProvider` / `lowEndDeviceProvider` 回退；覆盖层遮罩改语义 `surface.scrim`；iOS drill 边缘右滑返回；`schedule_editor.png` 随 Sheet 玻璃表面更新（390×800→390×802）；关闭 B0 V1 / V7（壳层）/ M5（根级回退）/ I1（底栏角标）/ 补充 Q1；`ui_ux_shell_test` 10/10、golden 全量、manual 截图 10/10、`dart analyze` 相关 0 issue；补充 PR #22 增加覆盖层/引导底层 Tab 与底栏 inert + 隐藏底栏、Esc 关闭顶层覆盖层或退出全屏课表、`OnboardingHost` 不可见时排除焦点/语义，`navigation_test` 新增 inert 回归；`web/`、`server/` 未动 |
| B7 首页 | **已完成（已合并 PR #24）** | 2027-01-02 | [ui-ux-home-2027-01.md](review/ui-ux-home-2027-01.md) + 7 张截图（`docs/review/assets/ui-ux-home-2027-01/`）；首屏唯一主 CTA（继续旅程 → 出发配置 / 开始旅程 → 探索；快照态让位恢复卡）、分区「全部」≥44dp 可点击、加载骨架 / 错误重试 / 空态去探索、时令大卡 200% 自适应高度、`camino-sarria` → `camino-frances`、世界路线 / 成就单位走 ARB、间距统一 `AppSpacing`、首页无玻璃 / 硬编码色值 / `<11px`；新增 8 个 ARB 键四语言对齐；首页测试 12/12（新增 B7 7 项）、试点溢出 8/8、试点 UI 4/4、对比度矩阵通过、analyze 0 issue、`check_layers` 通过、`check_docs_links` 159 文件 / 527 链接 / 0 断链、pilot 首页 golden 2/2 更新、manual 7/7；未改 `web/`、`server/`、B6 壳层文件；PR plasticpunk11/focustrail#24 已合并 |
| B8 专注会话 | **已完成（待验收）** | 2027-01-02 | [ui-ux-focus-2027-01.md](review/ui-ux-focus-2027-01.md) + 14 张截图（`docs/review/assets/ui-ux-focus-2027-01/`）；出发配置 / 漫游出发配置：`GlassSurface(glass.thick)` + 24 圆角 + 36×4 grabber、44dp 热区（关闭 / 邀请 / 标签 / 删除 / 新建 / 开发者折叠 / 开关 / 主次按钮 48）、倒计时 72/800 tabular、语义 token；共享 `AppScrubber` 迁语义字阶（数字 700 tabular、刻度 11px、单位 caption）+ 减弱动效直接跳位；专注会话：模态 `FocusScope` 循环焦点 + 安全默认（结束确认取消 / 抽屉返回专注 / 暂停卡继续行进）、场景与非模态横幅 inert、Esc / Android 返回键经 `OverlayController.backHandler` + `AppShell` 只关模态、暂停 dock 排除焦点 / 语义、暂停遮罩 solid 回退、横幅安全区、结束确认 / 放弃抽屉 200% 滚动；触觉：暂停 / 恢复轻震、确认结束中震；200% 溢出修复（标签头 / 开发者折叠 / 倍速行 / 计时模式头 / 漫游目标里程 / 标尺数值）；测试：`focus_b8_test` 7/7、`focus_b8_overflow_test` 8/8（4 语言 × 1.3×/2.0×）、专注 + 试点 + 壳层 + 导航 + AppScrubber / 地点卡 73/73、pilot golden 6/6（专注基准无变化）、manual 11 用例 / 14 张截图、analyze 0 issue、`check_layers` 与 `check_docs_links` 通过；未改 `web/`、`server/`、主题 token |
| B9 探索 a | **已完成（待验收）** | 2027-01-02 | [ui-ux-explore-2027-01.md](review/ui-ux-explore-2027-01.md) + 12 张截图（`docs/review/assets/ui-ux-explore-2027-01/`）；搜索胶囊 48dp / 搜索·清空·取消·筛选·区域预设 ≥44dp、搜索面板固定搜索行 + `CustomScrollView`、结果计数 `liveRegion`、结果行 72dp + 48px 白框摄影 + 合并读屏标签、空态图标 + 标题 + 说明 + 48dp 重置、Esc / Android 返回先收起搜索；筛选 chip/重置 44dp、图例 en 200% 修复；漫游地点卡 `statusWarning` + 去硬编码琥珀/发光 + 200% 滚动、地点抽屉全语义字阶与 44/48dp；路线详情全量语义 token/字阶、去 `FittedBox`、200% 可换行/滚动、不可用空态、返回 44 / CTA 48；`RouteBubble` 语义字阶 + 本地化距离、`ExploreBubbleOverlay` 按实际高度避让；`MapPinCard` / 3D Pin 去 1.3× 钳制、200% 上下排布与动态半宽；地图标签/漫游标签/聚合/队友名/离线 chip ≥11px 语义字阶；4 语言新增 4 键 + `exploreGainAndMax` NBSP；测试：`explore_b9_test` 5/5、`explore_b9_overflow_test` 8/8（4 语言 × 1.3×/2.0×）、探索 + 地图 + 壳层 + 导航 64/64、golden 全量 27/27（5 张预期更新）、manual 7 用例 / 12 张截图、analyze 0 issue；未改 `web/`、`server/`、主题 token 与 3D 地球视觉规范 |
| B10 探索 b | 待开始 | — | — |
| B11 结算 | 待开始 | — | — |
| B12 旅记 | 待开始 | — | — |
| B13 足迹 | 待开始 | — | — |
| B14 日程 a | 待开始 | — | — |
| B15 日程 b | 待开始 | — | — |
| B16 设置 + 商店 | 待开始 | — | — |
| B17 引导 + 结伴 | 待开始 | — | — |
| B18 全局状态与长尾 | 待开始 | — | — |
| B19 全量设计一致性回归 | 待开始 | — | — |
| B20 交互规范与审计 | 待开始 | — | — |
| B21 动效审计与统一 | 待开始 | — | — |
| B22 可访问性 + 语言 + 极端数据 | 待开始 | — | — |
| B23 设备与端到端验收 | 待开始 | — | — |
| G3 发布就绪 | 待开始 | — | B23 完成后、发布前签收 |
| B24 固化与防回归 | 待开始 | — | — |

---

## 13. 文档同步清单

- 本计划与 [design.md](design.md) 已在 [docs/README.md](README.md) §2 登记。
- B0 基线报告已在 [docs/README.md](README.md) §4 登记：[review/ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md)（含截图目录 `docs/review/assets/ui-ux-baseline-2027-01/`）。
- B3 产出已登记：`design-demo/ui-ux-direction-demo.html`（含 `design-demo/assets/fonts/AlloVariableFriendly.woff2` + `OFL-Allo.txt`、`Figtree-*` 候选与 OFL）、`docs/review/ui-ux-direction-demo-review-2027-01.md`（含 37 张截图目录 `docs/review/assets/ui-ux-direction-demo-2027-01/`）。
- B5 产出已登记：`docs/review/ui-ux-pilot-2027-01.md`（含 `docs/review/assets/ui-ux-pilot-2027-01/`）。
- B6 产出已登记：`docs/review/ui-ux-shell-2027-01.md`（含 `docs/review/assets/ui-ux-shell-2027-01/`）。
- B7 产出已登记：`docs/review/ui-ux-home-2027-01.md`（含 `docs/review/assets/ui-ux-home-2027-01/`）。
- B8 产出已登记：`docs/review/ui-ux-focus-2027-01.md`（含 `docs/review/assets/ui-ux-focus-2027-01/`）。
- B9 产出已登记：`docs/review/ui-ux-explore-2027-01.md`（含 `docs/review/assets/ui-ux-explore-2027-01/`）。
- 后续产出（登记前不建链接）：`docs/review/ui-ux-qa-report.md`。
- 若改公共主题接口或模块边界：同步更新 [architecture.md](architecture.md)，必要时在 `docs/decisions/` 补 ADR（尤其 `DesignTokens` 9 项与 web CSS 契约）。
- 每批完成后更新本文件 §12；改文档后执行 `node tools/check_docs_links.mjs`。

---

## 14. 待确认问题（B1 前 / B3 前回答即可）

> 这些问题不阻塞 B1 文档起草，但会影响 B2/B3/B4 的具体取舍；未回答时按括号内的推荐默认值执行，并在 `docs/design.md` 记录。

1. **Skills**：确认收敛为「Apple Design（dickwu）+ Emil 子集」两套，`ui-ux-pro-max` 默认不启用？（推荐：确认；如需查特定模式再临时调用）
2. **字体 / 白框（G1 已确认）**：UI 拉丁 + 数字 / 计时均迁 Allo（4A：Allo 800/700 + tabular；JetBrains Mono 仅工作台技术元信息）；内容照片白框按 1A 深色保持暖白 `#F5F5F3`、2A 均匀画框、3A 覆盖全部内容照片（不含全幅专注与地图）；拍立得式底边留白未采用。B4 子集化并保留 Plus Jakarta Sans 回退。
3. **设备/系统范围**：Android 最低版本 / iOS 最低版本、是否支持 320dp 小屏、平板/横屏、Web 预览是否纳入验收？（推荐：先覆盖主流手机 360–430dp + 小屏 320dp + Web 预览；平板/横屏按实际用户需要决定）
4. **DesignTokens 与 web CSS 契约**：`inkMuted` 对比度修复是否接受「保留 9 个 legacy token 不变，新增语义 token」？还是允许改 9 项并同步/接受 `web/` 漂移？（推荐：新增语义 token，保留 9 项对齐；如必须改，补 ADR 并由你确认是否动 `web/`）
5. **品牌例外**：Passport 固定浅色纸（保留为品牌例外？）、BottomNav 暗色玻璃（改为 token 派生暗色）、Onboarding 色板（回归 token 派生并修对比度）、Schedule 6 类标签色（迁入语义 token）——哪些确认按此处理？
6. **发布方式**：是否有 TestFlight / Android internal track / 灰度发布渠道与发布后监控/反馈渠道可用？（影响 §9.3 与 G3 验收）
