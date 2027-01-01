# FocusTrail 设计规范（design.md）

> 状态：**v1.4（2027-01-02：v1.0 G1 冻结基线 + B4 v1.1 / B5 v1.2 / B6 v1.3 / B6 壳层补充 v1.4 兼容新增实现记录——B4 字体/token 与共享组件落地，B5 首页 / 专注会话 / 设置三屏试点对拍完成，B6 全局壳层（底栏玻璃 / Sheet / Confirm / Toast / Tab 转场 / 根级玻璃回退 / iOS 边缘返回）统一落地，B6 补充覆盖层与引导的底层 inert、隐藏底栏、Esc 关闭与 OnboardingHost 语义隔离）**——P1 阶段编写：B1 填写 §1–§2 方向与原则；B2 填写 §3–§5 设计系统；B3 v4/v5 按用户反馈更新字体 / 摄影 / 动效 / 文案规范与样张；G1 已确认并冻结为 v1.0；P2 按本规范执行 Flutter 落地：B4 完成字体定稿 + 主题/tokens，B5 完成三屏试点与 G2 验收材料，B6 完成全局壳层
> 范围：`focustrail_flutter/`（iOS / Android 同一套设计 + Flutter Web 预览）；根目录 `web/` 暂不适用
> 关联：[UI/UX 改版执行计划](ui-ux-redesign-execution-plan.md)、[B0 基线报告](review/ui-ux-baseline-2027-01.md)、[AGENTS.md](../AGENTS.md)、[architecture.md](architecture.md)、[testing.md](testing.md)、[agent-workflow.md](agent-workflow.md)
> 变更规则：任何 token / 字体 / 材质 / 组件 / 动效的改动先改本文档并在 §6 记录，再改代码；G1 前可自由修改，G1 冻结后变更需说明影响范围与受影响 golden。

---

## 1. 设计原则与视觉方向（B1 已完成并经用户确认）

### 1.1 产品与设计论题

**产品**：FocusTrail 是「在真实世界地图上徒步的专注训练工具」——每专注 1 分钟在真实徒步路线上前进 100 米，把计时变成一段可随时扎营续走的山野旅程（[PRD-Flutter.md](PRD-Flutter.md) §1）。核心体验是**少一点喧嚣，多一步山野**：无焦虑、无惩罚、零位置采集、纯净无社交。

**设计论题**：不是把现有界面「换一套颜色和圆角」，而是把 FocusTrail 做成**一本会呼吸的山径手记**——

- **骨架极简**：暖白 / 墨黑的中性基底、克制的层级、每屏一个主行动，让真实路线照片、地图与专注计时成为主角。
- **材质清透**：毛玻璃只出现在悬浮的功能层（底栏、Sheet、地图/照片上的浮层卡片），让内容透出层次，而不是把玻璃当装饰铺满。
- **细节活泼**：更圆润的圆角、柔和阴影与高光描边、明快的点缀色、轻快的曲线与微动效；旅记 / 成就保留贴纸、手写、拼贴的手账节奏。
- **品牌连续**：山径手记、贴纸拼贴、等距插画、暖白 / 墨黑基底、Playfair + Noto Serif 编辑字体是资产，不因改版丢失。

**记忆点（Signature）**：**山径线**——一条细而连续的墨线，从专注进度条、路线轨迹、日程时间轴、结算里程一直延续到旅记时间线与成就进度。它把「专注 → 行走 → 留下手记」串成同一个视觉隐喻；毛玻璃底栏与纸感 / 贴纸层只是它的舞台与收藏盒，不抢它的戏。

> 方向结论：**保留并演进现有视觉语言**，不推倒重来。极简骨架与品牌资产保留；毛玻璃、字阶、圆角、点缀色、动效与可访问性做系统化收口。

---

### 1.2 正式设计原则（8 条）

每条原则都给出「落地要求 / 禁止 / 验收」，作为 B2–B24 所有批次的自检依据。

#### 原则 1 · 极简骨架
- **落地**：留白优先、层级克制；每屏只有一个主行动（primary action），其余动作降为次级 / 文字按钮 / 图标按钮；减少装饰性分隔线与边框，优先用留白、间距与表面层级分组。
- **禁止**：同屏多个实心主按钮竞争；用彩色卡片墙堆叠信息；无意义的描边、分割线、投影叠加。
- **验收**：每个页面走查时能一句话说出「这一屏的主行动是什么」；首屏主行动无需滚动即可见（首页、探索、日程、设置、引导、结算）。

#### 原则 2 · 清透材质
- **落地**：毛玻璃只用于**功能层**（底栏、Sheet、浮层卡片、地图/照片上的信息卡、Toast / 确认浮层）；内容层（页面画布、列表、正文卡片、长文）保持不透明或标准表面。同一屏最多两层模糊叠加；必须提供纯色 / 不透明度回退；文字对比度不依赖模糊效果。
- **禁止**：把玻璃铺到页面背景、内容卡片、列表行、长正文；玻璃上叠玻璃；没有内容可透的「空玻璃」；暗色模式复用浅色玻璃（B0 V1）；无回退的 `BackdropFilter`（B0 V7 / M5）。
- **验收**：材质边界表（§1.4）+ 最坏背景对比度矩阵（B2 定值，B4 起单测）+ 低端机 / Web 预览 / 减弱透明度回退可用（B6 / B21）。

#### 原则 3 · 活泼细节
- **落地**：圆角更圆润（收敛为 5–6 档，见 B2）；柔和阴影 + 1px 高光描边替代硬边框；点缀色面积克制（高饱和色 ≤ 画面约 5%，只强调一个焦点）；轻快曲线（ease-out 强曲线）与微动效（按压回弹、胶囊过渡、贴纸弹跳）；旅记 / 成就保留贴纸、手写、拼贴与纸感节奏。
- **禁止**：把「活泼」做成通用玻璃拟态渐变、霓虹色、随机旋转贴纸、持续漂浮 / 粒子 / 自动轮播；在设置、日程、结算等效率屏堆装饰；用 emoji 充当功能图标。
- **验收**：每屏最多一个视觉焦点；动效遵守 §1.3 与 B2 动效 tokens；品牌资产保留清单（§2.3）逐项核对。

#### 原则 4 · 可读性优先（硬指标）
- **落地**：
  - 文本对比度：普通文本 ≥ **4.5:1**，大字 / 粗体（≥18pt 常规或 ≥14pt 粗体）≥ **3:1**；不依赖模糊或图片内容也满足（按最坏背景计算）。
  - 字号：UI 正文 **≥14–15px**，辅助信息 **≥12px**，脚注 / 徽标 **≥11px**；**不再新增 <11px 的 UI 文本**（仅 canvas / 装饰绘制例外并登记）。
  - 字阶：收敛为 7 级语义字阶（`display` / `headline` / `title` / `body` / `label` / `caption` / `numeric`），页面不直接写原始字号（B0 T2）。
  - 行高 / 行长：正文 CJK 1.6 / 拉丁 1.4，标题 CJK 1.5 / 拉丁 1.3（沿用并校准）；正文行长 ≤ 约 40 个 CJK 字符 / 80 个拉丁字符；数字用等宽 / tabular figures。
  - 文本缩放：系统字号 **200%** 下不破版、不截断关键动作词；地图浮层不把缩放钳制在 1.3× 当默认（B0 A3）。
  - 长文案：4 语言分别验收（en 扩张、ja 禁则 / 断行、zh_Hant 用词与字形）；关键动作词不省略。
- **禁止**：新增 <11px 文本；低对比 `inkMuted` 用于 10–12px 辅助文字；关键按钮 / 标签 `ellipsis` 截断；为装饰牺牲可读性。
- **验收**：对比度脚本 100% 通过；字号分布检查无新增 <11px（canvas 例外登记）；4 语言 × 1.3× / 2.0× 溢出测试与截图（B5 / B18 / B22）。

#### 原则 5 · 跨平台统一
- **落地**：iOS 与 Android 共用同一套布局、组件与交互；只保留系统级差异——安全区、返回手势 / 预测性返回 / 返回键、触觉反馈、系统字号与字体渲染差异。
- **禁止**：为某一平台单独设计一套页面结构或导航；用 Material 默认主题覆盖生产主题；忽略 Android 返回键 / iOS 边缘返回。
- **验收**：Android / iOS 同一套 golden / 截图对拍；返回手势与返回键走查（B20 / B23）。

#### 原则 6 · 品牌连续性
- **落地**：保留暖白 / 墨黑基底、Playfair + Noto Serif 编辑感标题、山径手记 / 纸感、贴纸拼贴（Passport / 成就）、等距插画、Kubai 图标体系与真实路线摄影；品牌资产可以更精致，但不被通用风格覆盖。
- **禁止**：把 Passport 强行暗色化；给旅记 / 成就套通用列表卡片风格；在全局 UI 使用手写装饰字体 / 贴纸 / 胶带；替换 Kubai 图标或引入 Material 图标。
- **验收**：B0 §3.1 保留清单逐项在位；例外登记表（B2）明确品牌例外的理由、范围与复核日期。

#### 原则 7 · 状态完整
- **落地**：每个可交互页面 / 组件覆盖 `default` / `pressed` / `focus` / `disabled` / `loading` / `empty` / `error`（必要时加 `offline` / `permission`）；空态邀请下一步行动；错误说清原因与修复方式；加载优先骨架屏，避免满屏转圈。
- **禁止**：只有默认态就交付；空态只写「暂无数据」；错误只给「出错了」；用颜色作为唯一状态载体（必须配文字 / 图标 / 形状）。
- **验收**：状态清单逐屏走查（B5–B19）；空 / 错 / 载入 / 离线 / 权限统一组件与骨架屏（B18）；色弱与高对比走查（B22）。

#### 原则 8 · 可度量
- **落地**：颜色、字号、间距、圆角、阴影、描边、毛玻璃参数、动效时长 / 曲线、触控尺寸全部落到 token 或规范值；每个规范值有依据（对比度数值、实测尺寸、帧时间或 HIG / WCAG 条款）；新增 / 变更走 `docs/design.md` §6 版本记录。
- **禁止**：没有数值依据的「手感」进入规范；页面直接写原始色值 / 字号 / 时长；HTML demo 反向覆盖规范。
- **验收**：token 单测、对比度矩阵、触控尺寸测试、静态检查（B24）；每批交付带证据（截图 / `文件:行` / 实测数值 / 命令输出）。

#### 工作方式（贯穿全程）
- **先证据后决策**：每个问题带截图 / `文件:行` / 实测数值；B0 是开方前诊断。
- **先修 P0 再扩展**：B0 的 3 个 P0（A1 / A2 / I1）纳入 B4 / B5 首批关闭；任何批次发现新 P0，先停扩展修 P0 并补回归。
- **单一真源 + 版本化**：本文件是唯一设计规范真源；`design-demo/ui-ux-direction-demo.html` 只是样张，不是规范。
- **小步可回滚**：每批一个提交 / PR，独立验收、独立回滚；G0–G3 是硬门禁。
- **真实内容**：样张与截图使用现有 ARB / 页面文案与 demo 数据，不虚构内容、不泄露真实用户数据。

---

### 1.3 视觉方向：保留什么、演进什么

| 维度 | 保留（品牌资产 / 已成型基础） | 演进（本轮要做的） | 批次 |
|---|---|---|---|
| **基底色** | 暖白 `#F6F6F4` / 墨黑 `#0A0A0B` 的 9 色 token 与 3 状态色；与 `web/src/index.css` 的 1:1 契约 | 校准 muted 对比度（优先新增语义 token，保留 9 项对齐）；统一 danger / success 单一语义来源 | B2 / B4 |
| **字体角色** | Allo（UI 拉丁 + 数字 / 计时，B3 v4/v5 用户指定）+ Noto Sans SC/TC/JP；Playfair Display + Noto Serif SC/TC/JP；JetBrains Mono（仅工作台 / 技术元信息）；3 个手写装饰字体 | 定义 7 级语义字阶与最小字号；数字 / 计时统一 Allo 700/800 + tabular；`AppShadTheme` 复用 CJK / 拉丁行高分档；B3 样张同屏对比 Allo / Figtree / Plus Jakarta Sans，Allo 作为默认候选，G1 已确认迁移，B4 实施 | B2 / B3 / B4 |
| **材质** | 现有底栏 / 专注顶栏 / Sheet 的玻璃观感；`AppSurface`、`AppSheet` 的圆润基调 | 毛玻璃收敛为功能层 token + 共享组件 + 暗色玻璃 + 纯色回退；同屏 ≤2 层；正文不进模糊层 | B2 / B4 / B6 |
| **形状与层级** | 16–24px 卡片圆角、胶囊按钮、柔和阴影方向 | 圆角 25 档 → 5–6 档；间距 6–7 档；页面边距统一；阴影 / 高光描边两级化 | B2 / B4 |
| **点缀与图形** | 山径手记、贴纸拼贴、等距插画、真实路线摄影、Kubai 图标、Passport 固定暖纸 | 点缀色克制（每屏一个焦点）；纸张 / 贴纸 / 插画有明确使用边界与例外登记；Onboarding 色板回归 token 派生 | B2 / B12 / B17 |
| **动效** | `MotionTokens` 语义时长 / 曲线与 reducedFade；Flutter 内置动画、可打断重定向 | 单一 `MotionTokens`（合并 `FtMotion` / `OnbMotion` 与 90 处字面量）；补齐 `disableAnimations`；统一时长梯度 | B2 / B21 |
| **交互** | 覆盖层栈 + 返回键语义、确认框安全默认、底栏动效模型、`AppPressable` 按压 / 焦点基础 | 热区 ≥44/48dp；按压 / 焦点 / 触觉规则统一；自建控件回归共享组件 | B2 / B6 / B16 / B20 |
| **状态与内容** | i18n 1300 key × 4 语言对齐、伪语言流程、现有空 / 错状态文案基础 | 统一空 / 载入（骨架屏）/ 错误组件；4 语言长文案与 200% 缩放覆盖；清理可见文案硬编码 | B2 / B18 / B22 |

**点缀色与色彩情绪**：
- 中性色承担 90% 以上画面；状态 / 点缀色只做强调：`warning` 琥珀用于日期、路线印章、山野小标记；`success` 苔绿用于自然 / 完成；`danger` 陶红用于错误 / 危险操作。
- 主行动永远是墨色 CTA（`ctaBg` / `ctaInk`），不把品牌色刷在成排控件上；彩色主按钮 / 成排着色控件不符合本方向。
- 状态不能只靠颜色：配文字、图标或形状（如起点圆点 / 终点小旗、完成实心 / 未完成空心）。
- 暗色模式从同一语义 token 同源派生；暗色纸面 / 玻璃有独立表面与墨色，不复用浅色值（B0 V1 / V2）。

---

### 1.4 毛玻璃与材质规范（方向与边界；token 数值由 B2 定稿）

> 依据：Apple HIG 的「内容层 / 功能层」两层模型与 Liquid Glass 指导（`references/hig/liquid-glass.md`：材质只属于悬浮的控件与导航；减少使用；提供 Reduce Transparency / Increase Contrast 回退；触控不小于平台最小尺寸），翻译到 Flutter（`BackdropFilter` + 半透明填充 + 1px 高光描边）。Flutter 没有系统级「减弱透明度」信号，因此用 `MediaQuery.highContrastOf` + 应用内设置 + 低端机 / Web 检测作为回退触发。

#### 1.4.1 两层模型与使用边界

| 层级 | 放什么 | 材质 | 示例 |
|---|---|---|---|
| **功能层（可玻璃）** | 悬浮在内容之上的导航与控制 | 毛玻璃（regular / clear 两档，B2 定值） | 底部导航、Sheet / 模态顶部、Toast / 确认浮层、地图信息卡与搜索胶囊、专注会话顶栏 / HUD |
| **内容层（不玻璃）** | 文字、图片、列表、卡片、正文 | 不透明或标准表面（`bgCanvas` / `bgSurface` / `bgElevated`） | 页面背景、首页卡片、设置列表、日程网格、旅记正文、Passport 纸面、结算统计卡 |

**使用边界表**：

| 场景 | 适用？ | 说明 / 回退 |
|---|---|---|
| 底部导航（`BottomNav`） | ✅ 常驻功能层 | light / dark 两套玻璃 token；同屏计入 1 层；低端机 / Web / 减弱透明度切纯色托盘 |
| Sheet / 全屏覆盖层顶部 | ✅ 功能层 | 仅顶部表面玻璃；内部列表 / 正文保持不透明；与底栏同屏时合计 ≤2 层 |
| 地图 / 照片上的信息卡、搜索胶囊、专注 HUD | ✅ 功能层（clear 档，仅限内容丰富背景） | 背景是地图 / 照片时才用；必要时加深遮罩层（约 35% 黑）保证可读；对比度按最坏背景计算 |
| Toast / 确认浮层 | ✅ 轻功能层 | 可玻璃或高不透明度表面；文字对比不依赖模糊 |
| 页面画布 / 页面背景 | ❌ | 保持纯色基底，不铺玻璃 |
| 内容卡片 / 列表行 / 表单 | ❌ | 用 `bgSurface` / `bgElevated` + 1px hairline / 柔和阴影 |
| 长正文（旅记日记、Passport 文字、引导正文） | ❌ | 长文永远放在不透明纸面 / 表面上；玻璃上不放长正文 |
| 玻璃上再叠玻璃 | ❌ | 同一屏最多两层模糊叠加（含常驻底栏） |
| 没有内容可透的「空玻璃」 | ❌ | 没有滚动内容 / 媒体在下方时，直接用纯色表面 |

#### 1.4.2 玻璃配方方向（B2 写 token 值，B4 实现共享组件）
- **模糊**：regular 档约 20–30px（收敛现有 28 / 26 / 16 到 1–2 个 token），clear 档约 8–16px；禁止页面散落 `BackdropFilter` 参数。
- **填充**：regular 档约 60–80% 不透明度；light 用暖白 / 白，dark 用暗色表面（如 `bgSurface` / `bgElevated` 派生），**不复用浅色玻璃**；clear 档约 20–40%。
- **饱和度**：约 1.2–1.5× 提亮透出的颜色，避免灰蒙蒙。
- **高光描边**：1px 半透明高光 / hairline；**阴影**：轻、偏移小，暗色模式只保留微弱层次，不加重光晕。
- **清晰变体（clear）**：只在照片 / 地图等视觉丰富背景上使用；亮背景可加约 35% 黑遮罩；文字密的功能层用 regular 档。
- **参数与回退同源**：每个玻璃 token 同时定义「模糊参数 + 表面填充 + 高光描边 + 纯色回退色」；回退不改变布局。

#### 1.4.3 对比度规则
- 玻璃上的文字按**最坏背景**（亮 / 暗照片、地图、滚动内容）计算对比度：普通文本 ≥4.5:1，大字 ≥3:1；**不依赖模糊效果**也满足。
- 计算方式：先把玻璃填充与最坏背景合成，再与文字色计算；若失败，提高填充不透明度或切纯色回退，而不是加深文字阴影 / 依赖模糊。
- 暗色玻璃使用独立的暗色填充与浅色墨，不复用浅色玻璃（关闭 B0 V1）。
- 所有玻璃 token 对（light / dark × regular / clear × 文字色）进入 B2 对比度矩阵，B4 起单测守护。

#### 1.4.4 回退与性能预算
- **回退触发**：系统「增强对比度 / 减弱透明度」（Flutter 可读 `highContrast`；减弱透明度用应用内开关或与系统设置联动）、Web 预览、低端机检测、实测帧预算不达标、页面处于持续动画 / 地图 / 地球渲染时按页面降级。
- **回退表现**：切纯色 / 高不透明度表面，布局不变、对比度不降；回退状态也必须通过对比度与触控验收。
- **性能预算**：同一屏最多 2 层模糊（常驻底栏计入）；不对持续动画 / 滚动中的大区域加 blur；常驻底栏不得在低端机 / 地球页造成掉帧；目标 p95 帧时间 60fps ≤16.7ms、120Hz 设备 ≤8.3ms（B21 / B23 实测）；不达标按页面 / 设备降级。
- **当前已知问题**：3 个 sigma、3 个表面透明度未 token 化；暗色底栏浅色玻璃；探索搜索胶囊已因性能删过一处 blur（B0 V1 / V7 / M5）——B2 定 token，B4 实现共享 Glass 组件，B6 统一底栏 / Sheet / Toast / Confirm，B21 实测。

---

### 1.5 色彩、图形与点缀色方向

#### 1.5.1 色彩
- **保留**：`DesignTokens` 9 个 legacy token（`bgCanvas` / `bgSurface` / `bgElevated` / `inkPrimary` / `inkSecondary` / `inkMuted` / `hairline` / `ctaBg` / `ctaInk`）与 `web/src/index.css` 的 1:1 契约，以及 3 个状态色（`success` / `warning` / `danger`）；`test/theme/design_tokens_test.dart` 继续守护。
- **解决 muted 对比度（B0 A2）**：优先方案是**保留 9 个 legacy token 与 web 对齐不变，新增语义文本 token**（如 `text.muted` / `text.tertiary`）供新 UI 使用，暗色 muted 至少满足 4.5:1（B2 已定值：light `#66666E` / dark `#8E8E96`，见 §3.3），light 在 `bgElevated` 上加深或改用 `inkSecondary`；若确需修改 9 项中的值，必须补 ADR 并由用户确认是否同步 `web/`（本轮不动 `web/`）。**本文件按「新增语义 token、保留 9 项对齐」的推荐默认值冻结（v1.0，见 §2.4）。**
- **统一 danger / success 来源**：`DesignTokens.danger/success` 与 shad `destructive/success` 两套值合并为单一语义来源；危险按钮前景色与底色对比 ≥4.5:1（B2 定值，B4 落地）。
- **点缀色**：`warning` 琥珀（日期、路线印章、山野小标记、Onboarding / 旅记纸张暖色）、`success` 苔绿（自然、完成、正向状态）、`danger` 陶红（错误、危险操作）；高饱和色面积 ≤ 画面约 5%，每屏一个视觉焦点；主行动用墨色 CTA。
- **例外登记候选（B2 逐项确认理由 / 范围 / 复核日期）**：Passport 固定浅色纸、地图 / 海报绘制域色板、日程 6 类标签色、主题预览 swatch、旅记装饰字体（canvas 专用）。**BottomNav 浅色玻璃、Onboarding 自建色板不作为例外**——必须回归 token 派生并修对比度。
- **色弱 / 高对比**：状态不只靠颜色（文字 / 图标 / 形状）；B22 做色弱模拟与高对比走查。

#### 1.5.2 形状、间距与层级
- **圆角**：25 档 → 5–6 档（建议 `8 / 12 / 16 / 24 / 999`，B2 定值）；卡片 16–20、Sheet 顶部 24、按钮 / 开关 / 徽标胶囊 999；页面只引用 token。
- **间距**：4 / 8 / 12 / 16 / 20 / 24 / 32（B2 定值）；页面水平边距统一为单一 `space.page`（建议 16dp，编辑 / 引导页可用 `space.pageWide = 20dp`，同屏不混用）。
- **阴影与描边**：两级柔和阴影（低透明黑、小偏移）+ 1px hairline / 高光描边；暗色模式弱化阴影；禁止重光晕。
- **表面层级**：画布 → 表面 → 抬高表面 → 浮层（玻璃）；用层级与留白分组，不靠边框堆叠。

#### 1.5.3 图标、插画与图形
- **图标**：Kubai Line / Two-tone 统一（313 处引用，生产无 Material / Lucide 图标）；功能图标用 Line，选中 / 强调可用 Two-tone；不用 emoji 充当功能图标；图标按钮必须有 `label` 与 ≥44dp 热区。
- **插画与品牌图形**：等距插画（小木屋 / 路线 / 山野）、纸张、贴纸、印章、胶带、手写体只作为**焦点或收藏层**出现；胶带 / 邮票 / 印章只在关键位置点缀，不铺满页面；卡片保持规整对齐，不随机旋转。
- **摄影**：首页时令策展 / 编辑精选、旅记、明信片以真实路线照片为视觉主角；文字与渐变只做可读性保障，不压过照片。内容摄影统一加暖白画框（B3 v5，详见 §3.7.2），全幅专注背景与地图不加框。
- **山径线（Signature）**：细而连续的墨线贯穿进度条、路线轨迹、时间轴、结算里程与旅记时间线；线宽 / 端点 / 颜色在 B2 定值并统一。

---

### 1.6 字体候选与样张计划

#### 1.6.1 字体候选与取舍

| 角色 | 推荐 / 现状 | 候选与取舍 |
|---|---|---|
| UI 拉丁 | **Allo**（Variable，OFL；B3 v4 用户指定默认候选，G1 已确认迁移） | Josh Puckett 的友好几何无衬线，wght 100–900 / ROND 0–100 / opsz 9–32，带真斜体、tabular figures、70+ 语言；圆润但不幼稚，与「清透 + 活泼」及 Noto CJK 搭配协调。**Figtree** 与 **Plus Jakarta Sans** 保留为对比 / 回退候选；B4 迁移并保留一键回退。 |
| UI CJK | Noto Sans SC / TC / JP（保留现有子集） | 覆盖简 / 繁 / 日，OFL；现有子集化与 locale 回退链成熟，保留。 |
| 编辑 / 展示 | Playfair Display（Variable + Italic）+ Noto Serif SC / TC / JP | 保留旅行手记的编辑感；只用于标题、引文、旅记、结算标题。 |
| 数字 / 计时 | **Allo 700 / 800 + tabular figures**（B3 v5 用户要求更粗、更活泼可爱） | 与 UI 拉丁同源，圆润数字比 JetBrains Mono 更符合「山径手记」气质；计时 / 统计用 800，次级数字用 700，统一 `tnum` 保证跳动不抖宽。JetBrains Mono 降为工作台 / 技术元信息，不再承担产品 UI 数字。 |
| 旅记装饰 | MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei | 保留，canvas 专用，不参与 UI fallback。 |

**Allo 许可与体积**：SIL OFL 1.1（无 Reserved Font Name，允许子集化；须随字体保留 `OFL-Allo.txt` 与版权声明）。官方 release `Allo-1.2.5.zip` 含 `AlloVariable.ttf` 2.4 MB 与 `AlloVariableFriendly.woff2` 376 KB（ROND 固定 50，约半体积）；B3 样张使用 Friendly WOFF2，B4 进 Flutter 前需按项目拉丁字符集子集化并记录体积（`docs/assets-optimization.md`）。

**不选**：MiSans / HarmonyOS Sans（非 OFL，许可限制修改外观与再分发，与子集化 / 打包流程冲突）；Manrope（更中性但活泼感弱于 Allo / Figtree）；不引入其他未授权字体。

#### 1.6.2 字体决策标准（B3 验收）
1. OFL 许可与许可文件齐全，可子集化、可商用；
2. 4 语言（zh / en / ja / zh_Hant，含 ja / zh_Hant 字形）覆盖与 fallback 顺序正确；
3. variable `wght` 轴与等宽数字可用；
4. x-height / 字面率与 CJK 搭配协调；
5. 与现有 Plus Jakarta Sans / Figtree 同屏对比（正文 / 按钮 / 数字 / 长文案）有明确可读性或品牌提升（B3 v4 已提供 Allo / Figtree / Jakarta 三栏同屏对比；v5 数字 / 计时已切 Allo 700/800 + tabular 并实测等宽）；
6. 包体增量与加载性能可接受（Allo 子集化后评估）；
7. 回退方案（保留现有 Plus Jakarta Sans）随时可执行。

#### 1.6.3 样张与落地计划
- **B3**：在 `design-demo/ui-ux-direction-demo.html` 做 4 语言字体样张——标题 / 正文 / 按钮 / 数字 / 长文案 / 空状态；大字号 200%；light / dark；Allo vs Figtree vs Plus Jakarta Sans 同屏对比；同时展示 3 个代表屏（默认首页 / 专注会话 / 设置）、可交互 Tab / 页面转场、Kubai 图标与毛玻璃材质示例（底栏 / 浮层 + 纯色回退 + 最坏背景对比度）。
- **G1**：已确认（2027-01-01）——风格、Allo（含数字 / 计时 700/800）、白框摄影（1A / 2A / 3A）、Kubai、毛玻璃、动效、精简文案与 E1–E8 通过；`docs/design.md` 已冻结 v1.0。
- **B4**（G1 已确认 Allo，待启动）：更新 `pubspec.yaml`、`lib/core/theme/text_styles.dart`（`AppFonts`）、`OFL-Allo.txt`、`docs/assets-optimization.md` 与受影响的 locale golden；对 Allo 做拉丁字符子集化并记录体积；保留 Plus Jakarta Sans 文件与一键回退至 G2 后。

#### 1.6.4 排版方向（B1 定原则，B2 定数值）
- 语义层级：`display` / `headline` / `title` / `body` / `label` / `caption` / `numeric`，每级定义字号、字重、行高、字距、使用场景。
- 最小字号（回应 B0 T1）：正文 ≥14–15px，辅助 ≥12px，脚注 / 徽标 ≥11px；不再新增 <11px UI 文本（canvas / 装饰绘制例外需登记）。
- CJK / 拉丁行高分档沿用并校准；`AppShadTheme.textTheme` 复用同一分档，不另写固定行高（B0 T3）。
- 正文行长 ≤ 约 40 个 CJK 字符 / 80 个拉丁字符；按钮 / 标签不截断关键动作词；长文案 4 语言分别验收（B0 T5）。
- 落地方式：`AppTextStyles` 保留工厂入口，新增语义层级 API，逐步收敛 25 处 `fontSize` 与 35 处裸 `TextStyle`（B0 T4）。

---

### 1.7 信息架构与入口层级调整建议

#### 1.7.1 当前导航与入口
- 底部 5 个主 Tab：**旅程（home）· 探索（explore）· 日程（schedule）· 旅记（journal）· 足迹（archive）**，与 `AppTab` 一致。
- 首页顶栏：品牌字标 `FocusTrail.` + 结伴徒步入口（可选）+ 设置入口；设置页内包含账户 / 专注 / 课表提醒 / 外观与体验 / 数据 / 商店 / 危险区。
- 二级页面（路线详情、出发配置、专注会话、结算、成就详情、明信片、商店、设置等）统一由 `OverlayController` / `OverlayHost` 承载，系统返回键优先关闭最顶层覆盖层。

#### 1.7.2 核心旅程与任务清单

| # | 核心任务（用户目标） | 入口路径 | 每屏主行动 | 成功标准 / 验收关注 | 主要批次 |
|---|---|---|---|---|---|
| 1 | **开始 / 继续一段专注**（主任务） | 旅程 → 继续当前旅程 / 选路线 → 出发配置 → 专注会话 → 结算 | 首页：开始 / 继续专注；出发配置：出发；结算：查看旅记（或收录） | 首屏主行动可见且唯一；主按钮标签可见（A1）；计时数字与暂停 / 结束可读、可点（≥44/48dp）；结算数据层级清晰 | B7 / B8 / B11 |
| 2 | **快速选一条路线出发** | 探索（地图）→ 搜索 / 选路线 → 路线详情 → 出发配置 | 搜索胶囊 / 地图选路；路线详情：出发 | 地图是主角；浮层可读（最坏背景对比、200% 缩放不钳制 1.3×）；4 语言长路线名不截断关键动作 | B9 / B10 |
| 3 | **规划并执行日程** | 日程 Tab → 日 / 三日 / 周视图 → 新建 / 编辑 → 到点提醒 → 专注 | 日程：新增条目（唯一主行动）；编辑 Sheet：保存 | 时间网格可读（清理 8.5–11.5px 小字）；完成勾选 ≥44dp；时长 / 24:00 单位走 ARB；色弱友好 | B14 / B15 |
| 4 | **回顾与收集** | 旅记（日记 / 成就 / 明信片）· 足迹（统计 / 旅程档案） | 旅记：分段切换 / 打开条目；足迹：筛选 / 查看旅程 | 旅记保留手账 / 贴纸 / 纸感；长文排版与 CJK 混排；足迹图表 / 数字可读；Passport 浅色纸例外 | B12 / B13 |
| 5 | **调整偏好与账户** | 首页顶栏设置 → 设置 / 商店 | 设置：切换 / 调整；商店：购买 / 恢复 | 分组层级清晰；步进 / 分段 / 开关热区 ≥44dp（I1）；价格 / 权益状态清晰；危险操作有确认 | B16 |
| 6 | **首次了解产品** | 首次启动 → Onboarding 7 屏 → 旅程 | 引导：下一步 / 开始 | 每屏一件事、主视觉优先；返回 / 跳过 / 页码点热区 ≥44dp；无硬编码可见文案；色板回归 token | B17 |
| 7 | **结伴专注** | 首页顶栏结伴入口 → 创建 / 加入 / 等待 / 结算 | 创建 / 加入；结算：合影 / 收录 | 入口语义清晰（有 label、热区 ≥44dp）；等待与空态完整；暗色 / 半透明层可读 | B17 |
| 8 | **处理异常与长尾** | 全局：空 / 载入 / 错误 / 离线 / 权限 / 极端数据 | 空态：下一步行动；错误：重试 / 修复 | 状态完整、断行与截断正确、4 语言与 200% 不破版、骨架屏统一 | B18 / B22 |

#### 1.7.3 信息架构与入口层级调整点（建议）
1. **首页首屏聚焦「继续 / 开始专注」**：首屏只保留一个主行动（今日专注条 + 进行中旅程卡 + 明确的开始 / 继续 CTA）；时令策展、编辑精选、收藏入口下移为内容流，避免首屏多个焦点竞争（B7）。
2. **保持 5 Tab，不新增主 Tab**：旅程 / 探索 / 日程 / 旅记 / 足迹职责不变；设置、结伴、商店不提升为 Tab；二级页面继续走覆盖层栈（B6）。
3. **探索保持「全屏地图 + 搜索胶囊」第一层级**：搜索 / 筛选面板不遮住地图主行动；地图浮层（路线气泡、端点标签、信息卡）按最坏背景与 200% 缩放验收；不改既有 3D 地球视觉规范（B9 / B10）。
4. **日程顶部只留一个新增主行动**：视图切换（日 / 三日 / 周）与「+」保持清晰层级；时间网格按「时间 → 标题 → 状态 / 时长」重排信息层级，空闲块降权，清理 8.5–11.5px 小字（B14 / B15）。
5. **旅记与足迹分工写清**：旅记 = 内容与收藏（日记 / 成就 / 明信片，编辑感、纸感、贴纸）；足迹 = 数据与里程（统计、热力图、旅程档案，数据可读性优先）；结算页给出两个去向时，只保留一个主行动（B11 / B12 / B13）。
6. **设置分组与商店入口**：账户 / 专注 / 课表与提醒 / 外观与体验 / 数据 / 商店 / 危险区；商店的权益状态与恢复购买在设置内清晰可见；自建步进 / 分段 / 开关回归共享组件或补齐规格（B16）。
7. **空态与错误态成为入口的一部分**：空态邀请下一步（如「去探索选一条路线」「新建第一条日程」），错误说清原因与修复方式；统一空 / 错 / 载入组件与骨架屏，减少 20 处散落的 `AppSpinner`（B18）。
8. **结伴入口保留但降低导航负担**：留在首页顶栏、使用清晰图标 + `label` 与 ≥44dp 热区；不新增底部 Tab；等待厅与结算的深色 / 半透明氛围回归 token 或登记例外（B17）。

---

### 1.8 「不做什么」清单

- **不推倒重来**：不更换暖白 / 墨黑基底与品牌语言；不把界面改成通用玻璃拟态渐变、霓虹色或纯白极简；不引入第三方动画库；不替换 Kubai 图标体系；生产主题不引入 Material 默认组件 / 图标。
- **不滥用毛玻璃**：不把玻璃铺到页面背景、内容卡片、列表行、长正文与无内容可透的表面；不同屏超过 2 层模糊；不做玻璃叠玻璃；不做没有纯色回退的模糊；暗色不复用浅色玻璃。
- **不牺牲可读性**：不新增 <11px 的 UI 文本（canvas 例外需登记）；不新增 <44dp 热区；不在低对比 muted 上放 10–12px 辅助文字；不截断关键动作词；不让颜色成为唯一状态载体。
- **不破坏品牌连续性**：不强行暗色化 Passport；不给旅记 / 成就套通用卡片风；不在全局 UI 使用手写字体 / 贴纸 / 胶带；不做随机旋转贴纸、持续漂浮、粒子、自动轮播。
- **不扩范围**：本轮不动根目录 `web/` 与 `server/`；不改变既有 3D 地球视觉规范；不改生产数据模型 / 迁移；B1 / B2 不改 Flutter 代码（只写文档与 token 草案），B3 只改 `design-demo/` 与评审记录。
- **不破坏工程门禁**：不跳过 analyze / 测试 / golden / 分层 / 文档链接检查；不盲目 `--update-goldens`；不把多个批次混在一个提交里；不把 HTML demo 当规范；不虚构内容或使用真实用户数据；不引入未授权素材或非 OFL 字体。
- **不为动效而动效**：不做不服务内容的装饰动画；动效不承载唯一信息；不忽略 `disableAnimations` / 减弱透明度。

---

### 1.9 对 B0 基线的回应（P0 / P1 逐项）

> B0 共 P0×3 / P1×11 / P2×18 / P3×6，详见 [ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md)。下表保证每个 P0 / P1 在方向与原则中都有明确回应与落点。

| B0 ID | 级别 | 基线问题 | 方向 / 原则回应 | 落地批次 | 验收口径 |
|---|---|---|---|---|---|
| **A1** | **P0** | `AppButton` 主按钮 / 危险按钮标签不可见（primary 1.03 / 1.00:1；destructive 3.36 / 3.59:1） | 原则 4 可读性优先 + 原则 7 状态完整：按钮前景按 variant 派生（primary 用 `ctaInk`、destructive 用合格前景色），`labelColor` 只作显式覆盖；主 CTA 对比 ≥4.5:1 | **独立 hotfix 或 B4 / B5 首批** | 主按钮对比 ≥4.5:1（预期 ~17–18:1）；`AppButton` 对比度单测 + settlement / 出发向导 golden |
| **A2** | **P0** | dark `inkMuted` 3.36–3.92:1、light `bgElevated` 4.27:1、Passport 4.08 / 4.26、Onboarding 4.38、dark destructive 3.59 | 原则 4 + §1.5 色彩：保留 9 legacy token 与 web 对齐，新增语义文本 token 校准 muted（dark 至少 ~`#8A8A92` 或更亮，light elevated 加深 / 换 `inkSecondary`）；Passport / Onboarding 派生同步修正；danger 统一语义来源 | B2 定矩阵，B4 / B5 首批修，B22 复测 | 对比度矩阵 100% 通过（普通 ≥4.5:1、大字 ≥3:1）；脚本 + 单测回归 |
| **I1** | **P0** | 触摸目标 <44dp（设置步进 34×34、分段高 34、开关 46×27、通用分段高 36、日程勾选宽 26、引导返回 34×34、探索关闭 34×34、引导圆点 22×44） | 原则 4 / 7 + 可度量：所有交互热区 ≥44×44dp，主要 CTA 高 ≥48dp；设置控件 / 日程勾选 / 引导返回 / 圆点 / 探索关闭统一到共享组件或补齐规格 | B5–B17 逐屏修，B20 / B22 走查 | 组件单测 + 真机 / Web 走查 100% 达标；相邻热区不误触 |
| **V1** | **P1** | 暗色底栏仍是硬编码浅色玻璃 + 墨色 | 原则 2 清透材质 + §1.4：暗色玻璃独立 token（表面 + 墨色），不复用浅色；底栏作为功能层玻璃，提供纯色回退 | B2 定 token，B4 共享组件，B6 壳层 | light / dark 截图对拍；玻璃对比度矩阵通过；回退可用 |
| **V2** | **P1** | Onboarding 自建整套色板（14 色 × 2）且暗色纸面层级倒置、light muted 4.38 | 原则 6 + §1.5：Onboarding **不作为例外**；纸张由 `DesignTokens + warning` 派生；修正 dark paper 不高于 `bgSurface`、light muted ≥4.5:1 | B2 派生规则，B17 落地 | 对比度 + light / dark 截图；OnbPalette 不再硬编码 |
| **V3** | **P1** | 硬编码色值散落（484 处；feature 300+） | 原则 8 可度量 + 设计系统治理：语义色 / 品牌绘制域 / 例外登记表；feature 私有色板迁移；地图 / 海报绘制域登记为品牌例外 | B2 例外表，B6–B17 逐屏迁移，B24 静态检查 | 静态检查无新增硬编码（例外 allowlist）；例外表有理由 / 范围 / 复核日期 |
| **T1** | **P1** | 小字号泛滥（279/621 ≤11.5px，最小 8 / 8.5px） | 原则 4 硬指标：正文 ≥14–15、辅助 ≥12、脚注 / 徽标 ≥11；不再新增 <11px UI 文本（canvas 例外登记）；B0 的 8–11.5px 逐屏清理 | B2 定字阶，B5–B17 逐屏清理 | 字号分布检查 + 走查；无新增 <11px；关键信息不再用 8.5–11px |
| **T2** | **P1** | 无语义字阶 API，32 档字号（8–72），主题与页面两套并存 | 原则 4 / 8 + §1.6.4：7 级语义字阶；`AppTextStyles` 新增语义入口，`AppShadTheme.textTheme` 复用；页面不直接写原始 size | B2 定义，B4 实现，B5+ 迁移 | 静态检查 / 走查：页面只走语义入口；字号档位收敛 |
| **M1** | **P1** | 动效多源 + 90 处硬编码时长；`MotionTokens` / `FtMotion` / `OnbMotion` 并存 | 原则 3 / 8 + §1.3：单一 `MotionTokens`，删除 / 合并 `FtMotion` / `OnbMotion` 与页面字面量；按「频率 → 目的 → 属性 → 曲线 / 时长」定值 | B2 定 tokens，B21 统一 | UI 动效 100% 使用 `MotionTokens`（例外登记）；token 单测 |
| **M2** | **P1** | 减弱动效覆盖不足（仅 22/45 文件有判断；引导切换、明信片翻面、专注顶栏、设置控件等缺失） | 原则 3 / 7：所有动效尊重 `disableAnimations`，只保留淡入 / 时长 ≤120ms；补齐页面切换、明信片翻面、设置 / 结伴 / 日程 / 出发向导 | B2 定规则，B5 试点，B21 全量审计 | `disableAnimations` 行为正确；动效测试 + 走查 |
| **A3** | **P1** | 地图标签 / 信息卡文本缩放被钳制在 1.3× | 原则 4 / 5：优先允许 200% 或提供可展开文本，不把 1.3× 当默认；地图浮层与 4 语言长文案一起验收 | B2 记录策略，B9 / B10 实现，B22 复测 | 200% 下不破版 / 可读；无关键信息丢失 |
| **L1** | **P1** | 可见文案硬编码（`'FOCUSTRAIL'`、`${minutes}m` / `h`、`'24:00'`） | 原则 5 / 7 + 文案规则：4 语言 100% 走 ARB / 格式化；装饰字改为语言无关图形标记或纳入 ARB（B2 确认）；时长单位 / 24:00 走 ARB / intl | B2 文案规则，B14 / B17 修 | 无硬编码可见文案；4 语言对齐 + 伪语言检查通过 |
| **L2** | **P1** | 4 语言与缩放回归覆盖不足（仅 ja / zh × 4 Tab；缺 schedule / en / zh_Hant） | 原则 4 / 8 + 验收口径：4 语言 × 1.3× / 2.0× 溢出与截图纳入每批 DoD；B22 补 en / zh_Hant × 5 Tab；B18 加长文案用例 | B5 起补 golden，B18 / B22 全量 | 4 语言走查记录；溢出测试覆盖 5 Tab × 4 语言 × 1.3× / 2.0× |
| **Q1** | **P1** | Golden 覆盖不足（暗色仅 2 张；home / focus / settings / settlement / store / party / onboarding 无 golden），A1 未被拦截 | 原则 8 + 质量口径：B4 / B5 起为试点屏与关键状态补 light / dark golden 与对比度 / 触控单测；B19 / B24 扩到核心屏与 4 语言；更新 golden 记录原因 | B4 / B5 起，B19 / B24 扩展 | 关键屏 / 状态 / 主题 / 语言 golden 通过；A1 类缺陷被自动化拦截 |

**P2 / P3 方向摘要**（详见 B0 报告 §2）：
- 视觉 / 材质：圆角 25 档、间距无尺度、自建设置控件分叉、玻璃无 token（V4–V7）→ 由 B2 的圆角 / 间距 / 组件 / 玻璃 token 统一，B6 / B16 落地；图标与基础组件语言已统一（V8）→ 保留。
- 排版：行高不随语言分档、裸 `fontSize` / `TextStyle`、长文案与截断无约束（T3–T5）→ B2 字阶 / 行高 / 行长规则，B4 语义入口，B12 / B18 / B22 验收。
- 交互：触觉与按压反馈不一致、自建控件缺焦点 / 禁用态、空 / 载入 / 错误分散、危险确认已有安全默认（I2–I5）→ B2 交互模式草案，B18 统一状态组件，B20 交互审计，B16 控件回归。
- 动效：`FtMotion` / `OnbMotion` 重复、同类交互时长不一致、毛玻璃性能与回退缺失、动画实现方式健康（M3–M6）→ B2 动效 tokens，B6 / B21 落地与实测。
- 可访问性：语义标签覆盖不均、大字号破版风险、颜色独立多数路径已健康（A4–A6）→ B20 补关键控件语义，B18 / B22 补 200% 与读屏走查，A6 保留。
- i18n：日期 / 数字 / 单位格式不统一风险、i18n 基础健康（L3–L4）→ B2 格式规则，B14 / B15 统一，L4 保留。
- 测试：无自动化设计约束检查、manual 截图工具未固化、本机低内存降级（Q2–Q4）→ B24 静态检查 / 对比度 / 触控单测，B5 前固化截图脚本，Q4 保留。

---

## 2. 基线问题与目标（B0 / B1 已完成并经用户确认）

### 2.1 基线摘要

- **基线报告**：[review/ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md)（21 张 light / dark 截图在 `review/assets/ui-ux-baseline-2027-01/`）。
- **问题计数**：P0×3、P1×11、P2×18、P3×6。总体评级 **Needs work**：方向与骨架 Good，落地质量需要系统性收口。
- **三个 P0**：A1 主按钮标签不可见；A2 muted / 危险按钮等文本对比度不足；I1 触摸目标 <44dp。
- **五个最关键发现**：主按钮标签与底色同色（1.00–1.03:1）；muted 对比度（dark 3.36–3.92、light elevated 4.27）；触控目标 26–36dp 普遍存在；279/621 次字号 ≤11.5px、32 档字号；484 处硬编码色、90 处硬编码时长、25 档圆角、毛玻璃无 token / 回退、22/45 文件有减弱动效判断。
- **基线限制**：widget test 不加载平台视图 / GPU，探索与专注会话中的地图 / 地球为 2D 退化示意；3D 地球视觉由 `explore-globe-style-spec.md` 与既有 golden 另行约束（本轮不改）。

### 2.2 目标与验收口径

| 维度 | 目标 | 验证方式 | 批次 |
|---|---|---|---|
| **对比度** | 普通文本 ≥4.5:1，大字 / 粗体 ≥3:1；token、组件、页面 100% 通过；不依赖模糊 | 对比度脚本 + 矩阵单测 + 截图抽查 | B4 / B5 / B22 / B24 |
| **触控** | 所有交互 ≥44×44dp；主要 CTA 高 ≥48dp；相邻热区不误触 | 组件单测 / 走查 + 真机 / 模拟器 | B5–B17 / B20 / B22 |
| **排版** | UI 文本 ≥11px；正文 ≥14–15px；辅助 ≥12px；页面不直接写原始 size | 静态检查 + 走查 | B2 / B4 / B5–B17 / B24 |
| **文本缩放** | 4 语言核心屏 1.3× / 2.0× 无溢出、不截断关键动作词 | 溢出测试 + 截图 | B5 / B18 / B22 |
| **i18n** | ARB 4 语言对齐；无硬编码可见文案；日期 / 数字 / 单位走格式化；无截断 / 歧义 | `i18n.dart` 检查 + 伪语言 + 4 语言走查 | B2 / B5–B17 / B18 / B22 |
| **a11y** | 图标按钮 100% `label`；核心旅程 TalkBack / VoiceOver 通过；状态不只靠颜色；焦点顺序合理 | Semantics 测试 + 真机读屏走查 | B22 / B23 |
| **动效** | UI 动效 100% 使用 `MotionTokens`（例外登记）；`disableAnimations` 覆盖所有动效；可打断 | 静态检查 + 测试 + 走查 | B4 / B5 / B20 / B21 / B24 |
| **性能** | 核心旅程无明显掉帧；p95 帧时间 60fps ≤16.7ms、120Hz ≤8.3ms；毛玻璃 ≤2 层 / 屏；低端机 / Web 回退可用；启动 / 内存 / 包体无显著回退 | 性能采样 + 真机 / 模拟器 + Web 预览 | B4 / B6 / B21 / B23 |
| **视觉回归** | 关键屏 / 状态 / 主题 / 语言 golden 通过；更新有原因记录；前后对拍一致 | golden + 截图脚本 + review | B4 / B5 / B19 / B24 |
| **工程** | analyze 0 issue；`check_layers` ok；测试 / golden / 文档链接通过；无新增硬编码（或已登记） | 仓库门禁 + CI | 每批 / B24 |
| **发布** | 无新增崩溃 / ANR 回归；反馈问题有分诊；回滚路径验证 | 发布后观察 + 反馈渠道 | B23 / 发布后 |

> 具体数值（最小字号、帧时间目标、包体增量阈值、对比度矩阵、玻璃 token）在 B2 / B4 定稿并写入本文件 §3–§5。

### 2.3 保留 / 收敛清单

**保留（品牌资产与已成型基础）**：
- `DesignTokens` 9 色 + 3 状态色（暖白 / 墨黑），与 Web CSS 1:1、单测守护（仅校准 muted / 统一 danger / success 来源）。
- 字体角色与 `AppTextStyles` 工厂、`AppFonts.applyLocale`、CJK / 拉丁行高分档、OFL 许可与子集化流程。
- `MotionTokens` 语义时长 / 曲线 + reducedFade、Flutter 内置动画与可打断模型。
- 核心组件：`AppButton`（修前景色）、`AppIconButton`、`AppPressable`、`AppSurface`、`AppActionRow`、`AppSegmentedControl`、`AppSheet`、`AppPage`、`AppSwitch`、`AppIcon`、`BottomNav` 动效模型。
- Kubai 图标体系（Line / Two-tone，313 处）；无 Material / Lucide 残留。
- 品牌资产：山径手记 / 贴纸拼贴（Passport 固定暖纸、HoloSticker、明信片纸张）、手写字体、Onboarding 纸张叙事、3D 地球视觉规范。
- i18n：1300 key × 4 语言全对齐、`untranslated.json` 为空、伪语言与 CI 校验；现有 golden（21 张）、manual tag、`test/helpers/app_harness.dart`。

**收敛（需要统一）**：
- 文本对比度 → 全部普通文本 ≥4.5:1、大字 ≥3:1，矩阵 + 自动测试。
- 字号与字阶 → 7 级语义字阶；正文 ≥14–15、辅助 ≥12、脚注 ≥11；页面只走语义入口。
- 圆角 / 间距 → 圆角 5–6 档、间距 6–7 档；页面边距统一。
- 毛玻璃 → glass token（sigma / alpha / highlight / fallback）+ 共享组件；同屏 ≤2 层；低端机 / Web / 减弱透明度回退。
- 动效 → 单一 `MotionTokens`；补齐 `disableAnimations`；补动效单测。
- 触控与反馈 → ≥44/48dp；统一按压 / 焦点 / 触觉规则。
- 硬编码色 → 全部走 token 或登记例外（地图 / 海报绘制域、Passport 纸、Onboarding 纸张、Schedule 分类色、主题预览 swatch）。
- 组件 → 设置自建控件回归共享组件或补齐规格后入 core。
- 状态与测试 → 统一状态组件 / 骨架屏；golden 扩到核心屏、暗色与 4 语言；加静态检查。

### 2.4 已知豁免与待确认项

#### 2.4.1 例外登记候选（B2 写入正式例外表：对象 / 理由 / 范围 / 负责人 / 复核日期）
| 对象 | 处理方向 |
|---|---|
| Passport 固定浅色纸 | **登记为品牌例外**（`achievement-passport-redesign-execution-plan.md §1` 明确决策）；仍需满足对比度 / 触控，不强行暗色化 |
| 地图 / 海报绘制域色板（`shared/map`、`shared/painting`） | **登记为品牌绘制例外**；不进入通用 UI token，但文字 / 控件对比度仍需达标 |
| 日程 6 类标签色 | 迁入语义 token（或登记为例外并统一来源 / 对比度） |
| 主题预览 swatch（设置页 8 个硬编码色） | **登记为示意图例外**；其余阴影 / 描边仍走 token |
| 旅记装饰字体（MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei） | **登记为 canvas 专用例外**；不参与 UI fallback |
| BottomNav 浅色玻璃 | **不作为例外**——改为 token 派生 light / dark 玻璃 + 回退 |
| Onboarding 自建色板 | **不作为例外**——回归 `DesignTokens + warning` 派生并修对比度 |

#### 2.4.2 执行计划 §14 问题（G1 已确认项与仍待确认项）
| # | 问题 | 本文件采用的默认值 |
|---|---|---|
| 1 | Skills 收敛为 Apple Design（dickwu）+ Emil 子集，`ui-ux-pro-max` 默认不启用 | 已按此执行 B1 |
| 2 | 字体：B3 v4 用户指定英文尝试 Allo；样张同屏对比 Allo / Figtree / Plus Jakarta Sans | 已按此写入 §1.6 / §3.1，Allo 为默认候选；G1 已确认迁移，B4 实施并保留回退 |
| 3 | 设备 / 系统范围：360–430dp 主流手机 + 320dp 小屏 + Web 预览；平板 / 横屏按实际需要 | 暂按此范围验收；待你确认 |
| 4 | `DesignTokens` 与 web CSS 契约：保留 9 个 legacy token，新增语义 token | 已按此写入 §1.5.1；若改 9 项需 ADR + 你确认是否动 `web/` |
| 5 | 品牌例外：Passport 固定浅色纸保留；BottomNav 暗色玻璃改 token 派生；Onboarding 回归 token；Schedule 6 类标签色迁入语义 token | 已按此写入 §1.5.1 / §2.4.1 |
| 6 | 发布方式：TestFlight / Android internal track / 灰度与监控渠道 | 未定，影响 §9.3 与 G3，待你回答 |

> **G0 说明**：G0 基线已签收（2027-01-01）；B1 方向与 B2 设计系统已完成，G1 已确认并冻结 v1.0。

---

## 3. 设计系统（B2 已完成，v1.0 冻结）

> 本章是 P2 实现与 B3 样张的规范依据；所有数值均为可执行 token。实现落点见 `lib/core/theme/*`、`lib/app/theme/*`、`lib/core/widgets/*`（B4 起）。本章未改任何 Flutter 代码。

### 3.0 Token 分层、命名与版本

| 层级 | 定义 | 示例 | 使用方 |
|---|---|---|---|
| **Primitive（原始值）** | 原始色值、透明度、字号、时长、曲线、间距数值；不承载语义 | `#66666E`、`rgba(255,255,255,.72)`、`24ms`、`Cubic(0.23,1,0.32,1)` | 只允许 theme 层引用 |
| **Semantic（语义）** | 按角色命名、随 light / dark 同源派生 | `surface.canvas`、`text.muted`、`action.destructive`、`glass.regular`、`space.4`、`radius.md`、`motion.enter` | 页面与共享组件只使用 semantic / component |
| **Component（组件）** | 仅某个组件内部使用的派生值 | `button.primary.fill`、`nav.item.inactiveOpacity`、`badge.fontSize`、`schedule.category.*`、`passport.*` | 组件内部；不得跨组件复用 |

**命名规则**：`类别.角色[.状态]`（小写点分）；light / dark 用同一语义名，不出现 `lightXxx` / `darkXxx` 页面分支；Dart 侧保持现有 camelCase 字段（如 `bgCanvas`）作为 legacy 映射，新增语义 token 用 `AppSemanticTokens`（字段名如 `textMuted`、`glassRegularFill`、`actionDestructiveFill`），组件 token 放组件文件或 `*_tokens.dart`。

**版本规则**：
- 兼容新增 token / 组件 / 规则 → `v1.x`（minor）：更新本文档 §6 变更记录 + 对应单测 / 主题 demo，在批次记录注明，不需重新 G1。
- 视觉 / 语义破坏性变更（改既有 token 含义、字体、方向、圆角 / 玻璃性格）→ `v2.0`（major）：暂停后续批次，回到 G1 更新本文档与 B3 demo，经用户确认后继续。
- 废弃 token / 组件 → 迁移表（§3.6.4、§4.5），标注旧 → 新、迁移批次、删除条件。

**Legacy 契约**：`DesignTokens` 的 9 个 token（`bgCanvas`、`bgSurface`、`bgElevated`、`inkPrimary`、`inkSecondary`、`inkMuted`、`hairline`、`ctaBg`、`ctaInk`）与 `web/src/index.css` 保持 1:1，**B4 不改其值**；`inkMuted` 作为 legacy 值保留，但**所有启用状态文字改用 `text.muted`**（§3.3），`tokens.inkMuted` 仅保留给 web 契约与过渡期兼容，B24 静态检查禁止新增直接使用。3 个状态色（`success` / `warning` / `danger`）沿用现有字段，作为 `status.*` 的唯一来源；`shad_color_scheme.dart` 中的 `destructive` / `success` 自定义色收敛到 `action.destructive` / `status.success`（§3.3）。

---

### 3.1 字体系统

#### 3.1.1 角色、字体族与回退链

| 角色 | 字体族 | 文件与体积 | 回退链（`AppFonts.applyLocale`） | 用途 | 许可 |
|---|---|---|---|---|---|
| **UI 拉丁 + 数字 / 计时（B3 v4/v5 默认候选）** | **Allo**（Variable；wght 100–900 / ROND 0–100 / opsz 9–32） | 样张：`AlloVariableFriendly.woff2` 376 KB（ROND 50）；B4：`AlloVariable.ttf` 2.4 MB 子集化后入包 | 无（拉丁）；CJK 字符走下方 CJK 链 | 按钮、正文、标签、标题、数字与计时（700/800 + tabular figures） | `OFL-Allo.txt`（SIL OFL 1.1；版权 Josh Puckett + Inter Project Authors） |
| **UI CJK** | Noto Sans SC / TC / JP（子集） | `NotoSansSC-Subset.ttf` 1.9 MB；`NotoSansTC-Subset.ttf` 820 KB；`NotoSansJP-Subset.ttf` 764 KB | ja → `[NotoSansJP, NotoSansSC]`；zh_Hant → `[NotoSansTC, NotoSansSC]`；zh / en → `[NotoSansSC]` | UI 正文 / 标题 / 标签的 CJK 字形 | OFL-NotoSansSC.txt（覆盖 Noto Sans 系列） |
| **编辑 / 展示** | Playfair Display（Variable + Italic）+ Noto Serif SC / TC / JP | `PlayfairDisplay-Variable.ttf` 296 KB + `-Italic-Variable.ttf` 276 KB；`NotoSerifSC.ttf` 24 MB（全量，journal 导出/生僻字，勿删）；`NotoSerifTC-Subset.ttf` 1.2 MB；`NotoSerifJP-Subset.ttf` 1.1 MB | 同 UI CJK 规则（serif 链） | 展示标题、引文、旅记 / 结算标题、Passport 文学体 | OFL-PlayfairDisplay.txt；OFL-NotoSerifSC.txt |
| **技术元信息（B3 v5 降级）** | JetBrains Mono（Variable） | `JetBrainsMono-Variable.ttf` · 184 KB | 无 CJK 字形 → 回退 UI CJK 链 | 仅工作台技术标签 / 代码 / 导出元信息；不用于产品 UI 主数字与计时 | OFL-JetBrainsMono.txt |
| **旅记装饰** | MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei | 5.6 MB / 1.5 MB / 6.1 MB（`assets/journal/fonts/`） | 不参与 UI fallback；仅 canvas 专用 | 旅记 / 成就 / 明信片 / 引导的手写与贴纸画布 | OFL-MaShanZheng.txt、OFL-ZCOOLKuaiLe.txt、OFL-ZCOOLXiaoWei.txt |
| **对比 / 回退（未打包）** | Plus Jakarta Sans（Variable，wght 200–800，176 KB，OFL） · Figtree（静态 4 字重 / Variable，OFL） | 现有 `PlusJakartaSans-Variable.ttf`；样张 `Figtree-{400,500,600,700}.ttf`（4 × ~36 KB） | 若 G1 回退：UI 拉丁保留 Plus Jakarta Sans；Figtree 仅作样张对比，不迁移 | 同 UI 拉丁 | OFL-PlusJakartaSans.txt；OFL-Figtree.txt |

- 所有字体族名由 `AppFonts` 常量集中管理；`AppTextStyles.sans / editorial / numeric / mono` 通过 `fontVariations` 的 `wght` 轴设置字重，同时保留 `fontWeight` 语义；`numeric` 与 `sans` 同源 Allo，`mono` 仅技术元信息。
- `AppFonts.applyLocale` 在 locale 变化时更新 CJK 回退顺序；主题 `static final` 缓存的 `TextStyle` 必须在构建时用当前 `AppFonts.*CjkFallback` 覆盖（现有 `AppButton` 已处理，B4 推广到所有主题文本）。
- **打包与体积约束**（对齐 [assets-optimization.md](assets-optimization.md)）：UI 字体约 6.6 MB、旅记字体约 38 MB（B0 基线）；不新增运行时字体下载；新增字体必须有 OFL 许可文件、子集化 / 体积记录，并在 `docs/assets-optimization.md` 更新；单文件 > 500 KB 需在 PR 说明理由；不删除 `NotoSerifSC` 全量（导出与生僻字覆盖）。
- **Allo 迁移条件**（B3 v4/v5 / G1 已确认）：满足 §1.6.2 全部标准且 G1 已确认迁移 Allo；B4 迁移时替换 `AppFonts.sans / numeric` 与 `pubspec.yaml` 资产、新增 `OFL-Allo.txt`、对 Allo 做拉丁字符子集化并在 `docs/assets-optimization.md` 记录体积、更新 locale golden 并记录原因；保留 Plus Jakarta Sans 文件与一键回退至 G2 后。
- **Allo 轴与特性使用**：UI 文本默认 `ROND 50`（Friendly，样张使用 Friendly 子集）；标题 / 展示可随 `opsz` 自动光学尺寸（`font-optical-sizing: auto`）；需要同列对齐的数字统一使用 Allo 700/800 + `tnum`（`font-variant-numeric: tabular-nums` / `FontFeature.tabularFigures()`）；不启用 `ss02` 等改变识别特征的替代字形，避免跨语言不一致。

#### 3.1.2 字体加载与回退规则
- CJK 字形始终通过 `fontFamilyFallback` 命中对应语言子集；禁止裸 `TextStyle(` 与 `fontFamily:` 字面量（B0 T4：35 处裸 `TextStyle`、25 处 `fontSize:` 在 B4–B17 收敛）。
- 装饰字体只允许在 `shared/painting`、旅记 / 成就 / 明信片 canvas 内使用；不得进入 `AppTextStyles` 的 UI fallback。
- 数字列 / 计时 / 统计使用 `AppTextStyles.numeric`（Allo 700/800 + `FontFeature.tabularFigures()`）；正文中的普通数字可用 sans 的默认数字；同列对齐的数字必须启用 tabular figures。JetBrains Mono 仅用于工作台技术标签 / 代码 / 导出元信息，不进入产品 UI 主数字。

---

### 3.2 字阶与排版

#### 3.2.1 七级语义字阶

| 级别 | 字体角色 | 字号 | 字重 | 行高（CJK / 拉丁） | 字距（拉丁 / CJK） | 使用场景 | 最小 / 最大约束 |
|---|---|---|---|---|---|---|---|
| **`display`** | editorial（Playfair + Noto Serif） | 34 | 600 | `titleHeight`：1.5 / 1.3 | -0.4 / 0 | 结算主标题、引导标题、旅记章节标题、空态大标题、Passport 头衔 | 单屏 ≤1 处；≤2 行（长标题最多 3 行） |
| **`headline`** | sans（Allo + Noto Sans） | 28 | 700 | `titleHeight`：1.5 / 1.3 | -0.3 / 0 | 页面主标题（设置 / 旅记 / 商店 / 探索面板）、Sheet 大标题 | 单屏 ≤1 处 |
| **`title`** | sans（旅记卡片可用 editorial 修饰） | 20 | 600 | `titleHeight`：1.5 / 1.3 | -0.2 / 0 | 卡片标题、分组标题、路线名、弹窗标题、Section Header | ≤2 行 |
| **`body`** | sans（长文可用 editorial 修饰） | 15 | 400 | `bodyHeight`：1.6 / 1.4；长文 editorial 1.75 / 1.6 | 0 / 0 | 正文、列表主文案、输入内容、设置行标题、结算说明 | 正文最小 15；长文行宽 ≤ 40 CJK / 80 拉丁 |
| **`label`** | sans | 14 | 600 | 1.3 | 0.1 / 0 | 按钮、分段控件、Tab 标签、表单标签、Chip、导航项 | 按钮文字不省略关键动作词 |
| **`caption`** | sans | 12 | 500 | 1.4 | 0.2 / 0 | 辅助说明、脚注、时间戳、错误 / 空态辅助文案、设置行副标题 | 最小 12（正文辅助信息不得低于此级） |
| **`numeric`** | sans（Allo；B3 v5 数字 / 计时） | 15（默认） | 700（主数字 / 计时 800） | 1.2（计时 1.05） | -0.1 / 0（计时 -1.6） | 计时、里程、统计、表格数字、日期块；tabular figures | 组件级尺寸：`numericSm 13` / `numericMd 15` / `numericLg 24`（800）/ `numericXl 34`（800）/ `numericTimer 64`（800）；最小 13 |

**组件级最小字号**：`badge.fontSize = 11`（仅底部导航角标、计数角标、贴纸角标等极短徽标；字重 600；不得用于句子 / 辅助说明 / 按钮）。**全 UI 禁止 < 11px 文本**；canvas / 装饰绘制（Passport 纸面、手账画布、贴纸）例外，登记在 §4.6。

**字重**：w400 Regular（正文）、w500 Medium（caption / 轻强调）、w600 Semibold（label / title）、w700 Bold（headline / 次级数字）、w800 ExtraBold（主数字 / 计时 / 今日专注 / 统计）；≤14px 禁用 w300 及以下。

#### 3.2.2 行高、行长与对齐
- 行高分档由 `AppTextStyles.bodyHeight / titleHeight` 统一提供：正文 CJK 1.6 / 拉丁 1.4；标题 CJK 1.5 / 拉丁 1.3。**`AppShadTheme.textTheme` 必须复用同一分档**，不再写固定 1.45 / 1.08–1.25（修复 B0 T3）。
- 长文（旅记正文、Passport 引文、引导正文）：editorial 15px，行高 CJK 1.75 / 拉丁 1.6；容器最大宽度 600dp（移动端自然受 `kAppMaxWidth = 430` 约束）。
- 行长：正文目标 25–40 个 CJK 字符 / 45–80 个拉丁字符；超过时增加容器宽度上限或分栏，不让行宽无限拉伸。
- 对齐：正文左对齐（CJK / 拉丁 / 阿拉伯数字混排不两端对齐）；数字列右对齐或等宽对齐；标题左对齐；居中仅用于结算 / 引导 / 空态。
- 垂直节奏：段落间距 12（同组）/ 20–24（跨组）；标题与正文间距 8；列表行内标题 / 副标题间距 2–4。

#### 3.2.3 换行、截断与混排
- **禁止省略**：按钮 / 链接 / 关键动作词、错误信息、表单标签、结算主数据不得 `ellipsis` 截断；按钮在 200% 字号下换行（最多 2 行）或增高，**不得用 `FittedBox.scaleDown` 把文字缩小到小于用户字号**（B4 修 `AppButton`）。
- 页面主标题 / 卡片标题最多 2 行（`display` 最多 3 行），超出才 `ellipsis`；列表元信息（时间、地点、标签）最多 1 行，允许 `ellipsis`，但详情页必须可见完整内容。
- CJK / 拉丁混排：中英文之间不手动加空格；标点使用全角（zh / ja）或半角（en）按 ARB 文案；ja 遵守禁则（行首不出现 `。、」』）` 等，依赖 Flutter / ICU 断行，不手动硬换行）；zh_Hant 使用繁体字形与台湾 / 香港用词。
- 数字与单位：不拆行（`+0 m`、`37.8%`、`00:01` 作为整体）；数字用等宽 / tabular；单位与数字之间按语言使用空格或本地化格式，**不得手工拼接 `${minutes}m` / `${hours}h`**（B0 L1）；日期 / 时间 / 数字走 `intl` 或 ARB 占位符；`24:00` 走 ARB 本地化。
- 文本缩放：尊重 `MediaQuery.textScaler`，不设全局 `clamp`；固定高度改为 `minHeight`，行 / 卡片随内容增长并可滚动；底部导航标签上限 1.3× 并登记为例外（§4.6），地图浮层不钳制 1.3×，允许 200% 并通过展开 / 滚动保证完整可读（修复 B0 A3）。

#### 3.2.4 现有字号收敛映射（B4–B17 执行）
| 现状（B0） | 目标 |
|---|---|
| 32 档字号（8–72）、279 次 ≤11.5px | 7 级语义字阶 + `badge` 11；≤11.5px 文本逐屏提到 12（caption）/ 14（label）/ 15（body）；8–11px 仅保留 canvas 例外 |
| `AppShadTheme` h1Large 40 / h1 34 / h2 28 / h3 24 / h4 20 / p 14 / small 12 / muted 12 | 映射到 `display / headline / title / body / label / caption`，不再独立一套 |
| 25 处 `fontSize:` 字面量、35 处裸 `TextStyle(` | 全部走 `AppTextStyles` 语义入口；B24 静态检查禁止新增 |

---

### 3.3 色彩与对比度

#### 3.3.1 语义色 token 表（light / dark 同源）

> **实现方式（B4）**：`DesignTokens` 9 项与 3 状态色保持现有字段与值不变；新增 `AppSemanticTokens`（或 `DesignTokens` 扩展 getter）承载下表语义 token。页面与组件只读语义 token；`text.muted`、`action.destructive*`、`border.control`、`status.*Soft`、`glass.*` 为新增。

| 语义 token | Light | Dark | 来源 / 说明 |
|---|---|---|---|
| `surface.canvas` | `#F6F6F4` | `#0A0A0B` | `DesignTokens.bgCanvas` |
| `surface.default` | `#FFFFFF` | `#131315` | `DesignTokens.bgSurface` |
| `surface.raised` | `#ECECE8` | `#1C1C20` | `DesignTokens.bgElevated` |
| `surface.scrim` | `rgba(0,0,0,.32)` | `rgba(0,0,0,.62)` | 遮罩（Sheet / Dialog / 全屏覆盖） |
| `text.primary` | `#111112` | `#F5F5F3` | `inkPrimary` |
| `text.secondary` | `#5C5C62` | `#A1A1A8` | `inkSecondary` |
| **`text.muted`** | **`#66666E`** | **`#8E8E96`** | **新增**：所有启用状态辅助文字；替代 legacy `inkMuted`（B0 A2） |
| `text.onCta` | `#F8F8F6` | `#0A0A0B` | `ctaInk`；主按钮 / 主 CTA 前景 |
| **`text.onDestructive`** | **`#F8F8F6`** | **`#0A0A0B`** | **新增**：危险按钮前景（B0 A1） |
| `text.onMedia` | `#F5F5F3` | `#F5F5F3` | 照片 / 媒体上的文字；配 ≥65% 黑遮罩（对比 6.39:1） |
| **`photo.frame`** | **`#FFFFFF`** | **`#F5F5F3`** | **新增（B5 落地 v1.2）**：内容摄影暖白画框（1A / 2A / 3A）；全幅专注背景与地图不加框 |
| **`photo.scrim`** | **`#000000`** | **`#000000`** | **新增（B5 落地 v1.2）**：照片文字保护遮罩基色；配 44 / 66 / 84% 渐变，底部 ≥65%，文字用 `text.onMedia` |
| `text.disabled` | `text.muted` @ 0.40 | `text.muted` @ 0.40 | 仅禁用态（WCAG 豁免）；不用于启用内容 |
| `action.primary` | `#141416` | `#F5F5F3` | `ctaBg` |
| `action.primaryInk` | `#F8F8F6` | `#0A0A0B` | `ctaInk` |
| **`action.destructive`** | **`#C42B32`** | **`#E5484D`** | 危险按钮 / 破坏性确认底色（统一 shad destructive） |
| **`action.destructiveInk`** | **`#F8F8F6`** | **`#0A0A0B`** | 危险按钮前景（5.28 / 5.06:1） |
| `status.success` | `#3F6B52` | `#9BC7A9` | `DesignTokens.success`；唯一成功语义来源 |
| `status.warning` | `#806037` | `#D6B783` | `DesignTokens.warning`；唯一警告 / 点缀琥珀来源 |
| `status.danger` | `#9B463D` | `#E0A198` | `DesignTokens.danger`；文字 / 图标危险语义 |
| `status.successSoft` | `status.success` 12% over surface → `#E8EDEA` | → `#232927` | 派生浅底；其上文字用 `status.success`（5.17 / 7.88:1） |
| `status.warningSoft` | → `#F0ECE7` | → `#2A2722` | 其上文字用 `status.warning`（4.89 / 7.78:1） |
| `status.dangerSoft` | → `#F3E9E8` | → `#2C2425` | 其上文字用 `status.danger`（5.28 / 7.02:1） |
| `border.hairline` | `rgba(17,17,18,.10)` | `rgba(255,255,255,.10)` | `hairline`；分隔 / 装饰描边 |
| **`border.control`** | **`text.muted` `#66666E`** | **`#8E8E96`** | **新增**：输入框 / 开关 / 勾选框等必要边界（≥4.5:1 非文本对比） |
| `focus.ring` | `text.primary` `#111112` | `#F5F5F3` | 2dp 焦点环 + 2dp 偏移 |
| `state.pressed` | `text.primary` 6% over surface | `text.primary` 8% over surface | 按压 / 选中叠层；其上 `text.muted` 5.03 / 4.70:1 |
| `state.selected` | `surface.raised` | `surface.raised` | 选中槽 / 分段底色 |
| `overlay.badge` | `action.destructive` | `action.destructive` | 角标底色；文字 `action.destructiveInk`（5.28 / 5.06:1） |

**Legacy `inkMuted` 处理**：`DesignTokens.inkMuted`（light / dark 均 `#6E6E76`）**值不变**以维持 web CSS 契约与 `design_tokens_test.dart`；但它在 light `bgElevated` 4.27:1、dark `bgCanvas/Surface/Elevated` 3.92 / 3.67 / 3.36:1 不达标，**不得再用于任何启用状态文字**。B4 新增 `text.muted`；B4/B5 起把共享组件、主题 `textTheme.muted`、设置 / 日程 / 结算 / 漫游卡等迁移到 `text.muted`；B24 静态检查禁止新增 `tokens.inkMuted` 文字使用（web 契约代码与测试除外）。

#### 3.3.2 对比度矩阵（WCAG 2.1 相对亮度；普通文本 ≥4.5:1，大字 / 粗体 ≥3:1）

**文字 on 表面（light）**

| 前景 | on `surface.canvas` `#F6F6F4` | on `surface.default` `#FFFFFF` | on `surface.raised` `#ECECE8` | 判定 |
|---|---:|---:|---:|---|
| `text.primary` `#111112` | 17.44 | 18.87 | 15.93 | PASS |
| `text.secondary` `#5C5C62` | 6.14 | 6.64 | 5.61 | PASS |
| **`text.muted` `#66666E`** | **5.26** | **5.69** | **4.80** | **PASS** |
| legacy `inkMuted` `#6E6E76`（仅过渡 / 禁用） | 4.67 | 5.05 | **4.27** | FAIL（禁止用于启用文字） |
| `status.success` `#3F6B52` | 5.65 | 6.11 | 5.16 | PASS |
| `status.warning` `#806037` | 5.32 | 5.76 | 4.86 | PASS |
| `status.danger` `#9B463D` | 5.82 | 6.29 | 5.31 | PASS |

**文字 on 表面（dark）**

| 前景 | on `surface.canvas` `#0A0A0B` | on `surface.default` `#131315` | on `surface.raised` `#1C1C20` | 判定 |
|---|---:|---:|---:|---|
| `text.primary` `#F5F5F3` | 18.13 | 17.00 | 15.56 | PASS |
| `text.secondary` `#A1A1A8` | 7.71 | 7.23 | 6.62 | PASS |
| **`text.muted` `#8E8E96`** | **6.09** | **5.71** | **5.22** | **PASS** |
| legacy `inkMuted` `#6E6E76`（仅过渡 / 禁用） | **3.92** | **3.67** | **3.36** | FAIL（禁止用于启用文字） |
| `status.success` `#9BC7A9` | 10.49 | 9.84 | 9.01 | PASS |
| `status.warning` `#D6B783` | 10.33 | 9.69 | 8.87 | PASS |
| `status.danger` `#E0A198` | 9.16 | 8.59 | 7.86 | PASS |

**按钮 / 状态浅底 / 叠层**

| 组合 | Light | Dark | 判定 |
|---|---:|---:|---|
| `text.onCta` on `action.primary`（主按钮） | 17.30 | 18.13 | PASS |
| `text.onDestructive` on `action.destructive`（危险按钮） | 5.28 | 5.06 | PASS |
| `status.success` on `status.successSoft` | 5.17 | 7.88 | PASS |
| `status.warning` on `status.warningSoft` | 4.89 | 7.78 | PASS |
| `status.danger` on `status.dangerSoft` | 5.28 | 7.02 | PASS |
| `text.muted` on `state.pressed`（over `surface.default`） | 5.03 | 4.70 | PASS |
| `text.onMedia` `#F5F5F3` on 65% 黑遮罩（最坏亮照片） | 6.39 | 6.39 | PASS |
| 角标 `text.onDestructive` on `action.destructive` | 5.28 | 5.06 | PASS（11px 徽标） |
| `focus.ring`（`text.primary`）on `surface.default` | 18.87 | 17.00 | PASS（非文本 ≥3:1） |
| `border.control`（`text.muted`）on `surface.default` | 5.69 | 5.71 | PASS（非文本 ≥3:1） |

> 玻璃材质对比度见 §3.5.3；Passport / Onboarding 例外与派生色见 §3.3.4–3.3.5。

#### 3.3.3 色彩使用规则
- **中性为主**：`surface.*` + `text.*` 覆盖 ≥90% 画面；点缀 / 状态色只强调一个焦点，高饱和色面积 ≤ 画面约 5%。
- **主行动永远墨色 CTA**（`action.primary` / `action.primaryInk`）；不要成排彩色主按钮，不要把品牌色刷到大量控件上。
- **单一语义来源**：`status.*` 是成功 / 警告 / 危险文字与图标的唯一来源；`action.destructive` 是危险按钮底色的唯一来源；`shad_color_scheme.dart` 的 `destructive` / `success` 改为引用它们，不再保留两套红 / 绿。
- **状态不只靠颜色**：配文字、图标或形状（完成实心 / 未完成空心、起点圆点 / 终点小旗、成功对勾 / 警告三角 / 危险感叹号）；图表配标签或数值。
- **暗色同源**：dark 从同一语义 token 派生，不把 light 玻璃 / 纸面直接搬过去；Passport 固定浅色纸是唯一纸面例外（§3.3.4）。
- **不使用未登记色值**：feature 私有色板必须迁入语义 / 组件 token 或登记例外（§4.6）。

#### 3.3.4 品牌例外：Passport 固定浅色纸（登记例外 E1）
成就页刻意保持实体手帐浅色纸（不随暗色主题变暗），`PassportPalette` 保留为固定色板，但**修正对比度失败项**：

| Passport 角色 | 现值 | 新值 | on `canvas` `#F7F5F0` | on `paperSurface` `#FCFBF7` | 说明 |
|---|---|---:|---:|---:|---|
| `ink` | `#1F2924` | 不变 | 13.76 | 14.48 | PASS |
| `inkSecondary` | `#55544D` | 不变 | 6.98 | 7.34 | PASS |
| **`inkMuted`** | `#7A7469`（4.26 / 4.48） | **`#6A6459`** | **5.38** | **5.67** | 修复 B0 A2 |
| **`lockedInk`** | `#7E7B73`（3.88 / 4.08） | **`#6C6961`** | **5.03** | **5.29** | 修复 B0 A2 |
| `accent` | `#C83E37` | 不变 | 4.59 | 4.83 | PASS（仅作强调 / 文字） |
| `deepGreen` | `#395A4F` | 不变 | 7.01 | 7.38 | PASS |
| `deepBlue` | `#2B4C65` | 不变 | 8.29 | 8.73 | PASS |
| `rust` | `#9E5B24` | 不变 | 4.85 | 5.10 | PASS |
| **`ochre`** | `#C79238` | 不变 | **2.54** | **2.67** | **仅装饰 / 色块，禁止作文字或唯一语义图标色** |

纸面纹理、贴纸、印章、手写字体（canvas 专用）继续保留；纸张外的外层顶栏 / 底栏仍用全局 dark token。

#### 3.3.5 Onboarding 色板：回归 token 派生（不作为例外，修复 B0 V2）
`OnbPalette` 不再硬编码 14 色 × 2 套，改为由 `DesignTokens + 语义 token` 派生：

| 角色 | Light 派生 / 值 | Dark 派生 / 值 |
|---|---|---|
| `paper` | `Color.lerp(bgSurface #FFFFFF, warning #806037, 0.04)` → `#FAF9F7` | `bgSurface` → `#131315`（**不再亮于 surface**） |
| `paperDeep` | `Color.lerp(paper, warning, 0.04)` → `#F5F3EF` | `bgElevated` → `#1C1C20` |
| `paperDeepest` | `Color.lerp(paper, warning, 0.08)` → `#F0EDE8` | `Color.lerp(bgElevated, inkPrimary, 0.05)` → `#27272B` |
| `surface` | `bgSurface` → `#FFFFFF` | `bgElevated` → `#1C1C20` |
| `ink` / `inkSecondary` / `inkMuted` | `text.primary` / `text.secondary` / `text.muted` | `text.primary` / `text.secondary` / `text.muted` |
| `accent` / `accentSoft` | `status.warning` / `status.warning` @ 11% | `status.warning` / `status.warning` @ 12% |
| `moss` / `halo` | `status.success` / `status.warning` @ 24% | `status.success` / `status.warning` @ 18% |
| `hairline` / `hairlineSoft` | `hairline` / `inkPrimary` @ 6% | `hairline` / `#FFFFFF` @ 7% |
| `onPhoto` | `#FBF8F1`（配照片遮罩 ≥65%） | `#FBF8F1` |

**对比度验证（paper / paperDeep / paperDeepest）**：

| 前景 | Light | Dark |
|---|---|---|
| `ink`（`#111112` / `#F5F5F3`） | 17.94 / 17.03 / 16.16 | 17.00 / 15.56 / 13.63 |
| `inkSecondary`（`#5C5C62` / `#A1A1A8`） | 6.31 / 5.99 / 5.69 | 7.23 / 6.62 / 5.79 |
| `inkMuted`（`#66666E` / `#8E8E96`） | 5.41 / 5.13 / 4.87 | 5.71 / 5.22 / 4.58 |
| `accent`（`#806037` / `#D6B783`） | 5.47 / 5.20 / 4.93 | 9.69 / 8.87 / 7.77 |
| `moss`（`#3F6B52` / `#9BC7A9`） | 5.81 / 5.51 / 5.23 | 9.84 / 9.01 / 7.89 |

全部 ≥4.5:1。B17 落地时删除 `OnbPalette` 硬编码常量，改为从 `DesignTokens` / `AppSemanticTokens` 构造；`OnbMotion` 并入 `MotionTokens`（§3.8）。

#### 3.3.6 日程 6 类标签色（组件级 token，登记例外 E3）
- 6 类色（`obsidian` `#18181B` / `cobalt` `#0284C7` / `moss` `#059669` / `amber` `#D97706` / `rose` `#E11D48` / `violet` `#7C3AED`）从 `schedule_palette.dart` 迁入组件 token `schedule.category.{key}`；每个 token 定义 `dot` / `surface` / `border` 三元组，light 用原色，dark 用现有公式（dot 与白 36% 混合；surface = dot 14% over `surface.canvas`；border = dot 38%）。
- **使用边界**：只用于左侧竖条 / 圆点 / 极浅底色 / 描边；块内文字始终 `text.primary`；分类名必须同时以文字显示，颜色不是唯一载体。dot 只作装饰 / 辅助编码，不承担对比度硬指标；若作状态点需 ≥3:1（B14 逐色校验）。
- 允许保留 6 个固定色相作为**组件调色例外**（不做通用语义映射），但必须集中在 `schedule.category.*`，不得散落页面；复核日期 2027-06-30。

#### 3.3.7 主题预览 swatch（登记例外 E4）
设置页主题预览的 8 个硬编码 swatch 色仅用于「示意图」，不作为 UI 控件 / 文字色；保留为示意图例外，其余阴影 / 描边 / 背景走 token；复核日期 2027-06-30。

---

### 3.4 间距、圆角、阴影、描边

#### 3.4.1 间距尺度（`space.*`）

| Token | 值 | 典型用途 |
|---|---:|---|
| `space.1` | 4 | 图标与文字微间距、标题与副标题、紧凑 chip 内边距 |
| `space.2` | 8 | 同组控件间距、图标按钮之间、卡片内小间距 |
| `space.3` | 12 | 卡片内边距（紧凑）、段落间距、列表行内元素间距 |
| `space.4` | 16 | 页面默认水平边距 `space.page`、卡片内边距、列表行水平边距 |
| `space.5` | 20 | 编辑型页面水平边距 `space.pageWide`（旅记 / 引导）、Sheet 水平内边距 |
| `space.6` | 24 | 区块间距、卡片间距（大）、Sheet 顶部 / 底部留白 |
| `space.7` | 32 | 章节间距、首屏主视觉上下留白 |

- **页面边距**：默认 `space.page = 16`；编辑 / 引导页 `space.pageWide = 20`；同一屏不混用 16 与 20（B0 V5：现状 16 / 18 / 20 并存 → 统一）。
- **禁止**：新增 6 / 10 / 14 / 18 / 22 等非尺度间距；现有字面量在 B5–B17 迁移到最近尺度（视觉差异记录在批次记录）。
- **触控间距**：相邻可点击目标间距 ≥8；列表行之间无额外间隙时依赖行高（≥56）分隔；底部安全区 ≥16（`BottomNav` 已占位 70 + 安全区）。

#### 3.4.2 圆角尺度（`radius.*`，由 25 档收敛为 5 档）

| Token | 值 | 用途 |
|---|---:|---|
| `radius.xs` | 8 | 小方形控件（checkbox / 缩略图 / 小标签容器）、步进按钮内块 |
| `radius.sm` | 12 | 输入框、搜索胶囊内元素、小卡片、Toast / 提示条 |
| `radius.md` | 16 | 标准卡片（`AppSurface`）、列表卡片、空态卡片 |
| `radius.lg` | 24 | Sheet 顶部、Dialog、Hero / 特色卡片、引导卡片 |
| `radius.pill` | 999 | 按钮、分段控件轨道与选中项、开关、Chip / 徽标、进度条、BottomNav 托盘与项 |

- 卡片默认 16；强调 / 特色卡片 24；不再使用 20 / 18 / 14 / 10 / 9 / 35 / 28 等字面量（迁移到最近档并记录）。
- 同心圆规则：内层圆角 = 外层圆角 − 内边距（如 24 圆角 Sheet 内 16 圆角卡片 + 8 内边距）。

#### 3.4.3 阴影与描边（`shadow.*` / `border.*`）

| Token | Light | Dark | 用途 |
|---|---|---|---|
| `shadow.sm` | `0 1px 2px rgba(0,0,0,.04)` | `0 1px 2px rgba(0,0,0,.24)` | 卡片 / 控件轻浮起 |
| `shadow.md` | `0 8px 24px rgba(0,0,0,.06)` | `0 8px 24px rgba(0,0,0,.36)` | 卡片组 / 弹出层 |
| `shadow.glass` | `0 12px 34px rgba(0,0,0,.08)` | `0 12px 34px rgba(0,0,0,.42)` | 悬浮玻璃托盘 / Sheet 浮层 |
| `border.hairline` | `rgba(17,17,18,.10)` 1dp | `rgba(255,255,255,.10)` 1dp | 分隔线、卡片描边、输入默认边界（与 fill 配合） |
| `border.control` | `text.muted` 1dp（≥4.5:1） | `text.muted` 1dp | 需要明确识别边界的输入框 / 开关 / 勾选框 / 选择器 |
| `border.focus` | `text.primary` 2dp + 2dp offset | 同左 | 焦点环（所有可聚焦元素） |
| `border.glass` | `rgba(17,17,18,.08)` 1dp + 顶部高光 `rgba(255,255,255,.80)` 1dp | `rgba(255,255,255,.12)` 1dp + 顶部高光 `rgba(255,255,255,.18)` 1dp | 玻璃表面描边 / 高光（§3.5） |

- 阴影不用于文字；暗色模式只保留微弱层次，不加重光晕；不使用彩色阴影。
- 分隔优先用留白与表面层级；必须分隔时用 1dp `border.hairline`，不叠加多条边框 / 阴影。
- 布局常量：`kAppMaxWidth = 430`；Sheet 高度比 0.9 / 0.8；BottomNav 占位 70 + max(安全区, 16)。

---

### 3.5 毛玻璃材质（`glass.*`）

> 依据 B1 §1.4 与 Apple HIG Liquid Glass 两层模型。Flutter 实现：`ClipRRect` → `BackdropFilter(ImageFilter.blur(sigma))` → 半透明填充 + 饱和度矩阵（1.2–1.5×）+ 1dp 高光描边；统一封装为共享组件 `GlassSurface`（B4），页面禁止直接使用 `BackdropFilter`（B0 V7：4 处散落、3 个 sigma）。

#### 3.5.1 Token 定义

| Token | Blur σ | 填充 Light | 填充 Dark | 描边 / 高光 | 回退色（Light / Dark） | 允许的文字角色 | 典型用途 |
|---|---:|---|---|---|---|---|---|
| **`glass.regular`** | 24 | `rgba(255,255,255,.72)` | `rgba(19,19,21,.72)` | 见 `border.glass` | `surface.default`（`#FFFFFF` / `#131315`） | **仅 `text.primary`**；非激活态用 `text.primary` @ ≥0.80 或图标形态区分 | 底部导航（BottomNav）、地图 / 照片上的短标签控件、悬浮胶囊、搜索胶囊 |
| **`glass.thick`** | 24 | `rgba(255,255,255,.94)` | `rgba(19,19,21,.94)` | 见 `border.glass` | `surface.default` | `text.primary` / `text.secondary` / `text.muted` | Sheet 顶部表面、地图信息卡、Toast、确认浮层、任何含辅助文字的玻璃 |
| **`glass.clear`** | 12 | `rgba(10,10,11,.44)` | `rgba(10,10,11,.44)` | `rgba(255,255,255,.20)` 描边 + `rgba(255,255,255,.24)` 高光 | `#0A0A0B` | `text.onMedia` `#F5F5F3`（仅图标或单个短标签） | 照片 / 地图上的图标按钮、媒体控制；亮背景需叠 35% 黑遮罩（`rgba(0,0,0,.35)`） |

- **饱和度**：1.2–1.5×（`ColorFilter.matrix` 或 `BackdropFilter` 后叠加矩阵）；不改变文字色相。
- **填充色来源**：light 用白，dark 用 `surface.default`（`#131315`），**不复用浅色玻璃**（关闭 B0 V1）。BottomNav 的暗色托盘、图标与墨色全部从 dark token 派生。
- **Blur σ 收敛**：现有 28 / 26 / 16 统一为 24（regular / thick）与 12（clear）；新增页面不得写自定义 sigma。
- **回退色**：每个玻璃 token 的 fallback 为不透明 `surface.default` + `border.hairline`；回退不改变布局、圆角、文字色与对比度。
- **叠层上限**：同一屏最多 2 层模糊（常驻 BottomNav 计入 1 层）；Sheet 顶部玻璃 + BottomNav 同屏 = 2 层，Sheet 内容卡片不再玻璃；地图浮层 + BottomNav = 2 层。禁止玻璃叠玻璃（`glass` on `glass`）。

#### 3.5.2 使用边界（适用 / 不适用 / 回退）

| 场景 | 适用？ | 规则 |
|---|---|---|
| 底部导航 `BottomNav` | ✅ `glass.regular` | light / dark 两套；文字全部 `text.primary`；非激活项用 ≥0.80 不透明度或图标形态区分（最坏背景 6.40 / 5.06:1）；回退 `surface.default` |
| Sheet / 模态顶部表面 | ✅ `glass.thick` | 仅顶部表面玻璃；内部列表 / 表单 / 卡片不透明；同屏与 BottomNav 合计 ≤2 层 |
| 地图 / 照片上的信息卡 | ✅ `glass.thick` | 含辅助文字时用 thick；背景为地图 / 照片，必要时加遮罩；按最坏背景验收 |
| 地图 / 照片上的图标控件、搜索胶囊 | ✅ `glass.regular` 或 `glass.clear` | regular 仅短标签 + `text.primary`；clear 仅图标 / 单短标签 + `text.onMedia`，亮背景加 35% 黑遮罩 |
| 专注会话顶栏 / HUD | ✅ `glass.regular` / `glass.thick` | 顶栏短标签用 regular；含计时辅助信息用 thick；底栏不叠加超过 2 层 |
| Toast / 确认浮层 | ✅ `glass.thick` | 可玻璃或高不透明度表面；文字对比不依赖模糊；回退 `surface.default` |
| 页面画布 / 页面背景 | ❌ | 纯色 `surface.canvas` |
| 内容卡片 / 列表行 / 表单 / 设置分组 | ❌ | `surface.default` / `surface.raised` + 描边 / 阴影 |
| 长正文（旅记日记、Passport、引导正文） | ❌ | 永远放在不透明纸面 / 表面上 |
| 无内容可透的「空玻璃」 | ❌ | 没有滚动 / 媒体内容在下方时用纯色表面 |
| 玻璃上叠玻璃 | ❌ | 同屏最多 2 层 |
| 持续动画 / 地球 / 地图快速移动中的大区域 | ❌ | 暂停模糊或降级纯色，避免 GPU 掉帧 |

#### 3.5.3 玻璃对比度矩阵（最坏背景：全黑 / 全白，保守合成）

| 组合 | 最坏合成背景 | 对比度 | 判定 |
|---|---|---:|---|
| `glass.regular` light + `text.primary`（黑背景） | `#B8B8B8` | 9.47 | PASS |
| `glass.regular` light + `text.primary`（白背景） | `#FFFFFF` | 18.87 | PASS |
| `glass.regular` light + 非激活 0.80（黑背景） | `#B8B8B8` | 6.40 | PASS |
| `glass.regular` dark + `text.primary`（白背景） | `#555557` | 6.81 | PASS |
| `glass.regular` dark + `text.primary`（黑背景） | `#0E0E0F` | 17.71 | PASS |
| `glass.regular` dark + 非激活 0.80（白背景） | `#555557` | 5.06 | PASS |
| `glass.thick` light + `text.primary`（黑背景） | `#F0F0F0` | 16.52 | PASS |
| `glass.thick` light + `text.secondary`（黑背景） | `#F0F0F0` | 5.81 | PASS |
| `glass.thick` light + `text.muted`（黑背景） | `#F0F0F0` | 4.98 | PASS |
| `glass.thick` dark + `text.primary`（白背景） | `#212123` | 14.70 | PASS |
| `glass.thick` dark + `text.secondary`（白背景） | `#212123` | 6.25 | PASS |
| `glass.thick` dark + `text.muted`（白背景） | `#212123` | 4.94 | PASS |
| `glass.clear` + `text.onMedia`（35% 黑遮罩 over 白） | `#616162` | 5.65 | PASS |
| `glass.clear` + `text.onMedia`（黑背景） | `#040405` | 18.73 | PASS |

> **规则**：`glass.regular` 上禁止放 `text.secondary` / `text.muted`（最坏背景仅 3.35 / 2.87 light、2.90 / 2.29 dark）；需要辅助文字时改用 `glass.thick` 或纯色表面。玻璃上不放长正文、不放 `status.*` 彩色文字（状态用图标 + `text.primary` 文字表达）。半透明叠层按最坏背景计算，不依赖模糊效果。

#### 3.5.4 回退与性能预算
- **回退触发**（任一满足即切 `solid`）：
  1. 系统增强对比度（`MediaQuery.highContrastOf(context)`）或应用内「减弱透明度」设置（B6 已挂根级 `reduceTransparencyProvider` / `lowEndDeviceProvider`，B16 接设置页开关，默认关闭）；
  2. Flutter Web 预览（`kIsWeb`）；
  3. 低端机判定（B4/B6 定义：低内存 / 低端 GPU / 帧预算超限）或页面处于持续动画 / 地球 / 地图快速交互；
  4. B21 实测 p95 帧时间超过预算（60fps > 16.7ms；120Hz > 8.3ms）。
- **回退表现**：使用 `surface.default`（light `#FFFFFF` / dark `#131315`）+ `border.hairline`；保持相同圆角、尺寸、文字色、布局；对比度只升不降。
- **实现**：`GlassSurface` 接收 `GlassVariant` 与 `GlassQuality`；`GlassQuality` 由根级 provider 根据上述信号计算；回退路径与完整路径走同一布局 widget，仅材质装饰不同（B4/B6）。测试需覆盖 full / solid 两条路径与 highContrast。
- **性能预算**：≤2 层模糊 / 屏；常驻 BottomNav 不计入内容滚动重建；不对滚动中的大列表区域加 blur；`BackdropFilter` 外使用 `RepaintBoundary`；玻璃区域尽量小（托盘 / 卡片 / 顶栏，不铺满屏）；B21/B23 记录 p95 帧时间、低端机与 Web 预览表现；不达标按页面降级为 solid。
- **Flutter 注意**：Flutter 无系统级 reduce-transparency 信号 → 用 `highContrast` + 应用内设置 + Web / 低端机判定；不把 blur 作为对比度前提。

---

### 3.6 组件清单、状态矩阵与无障碍契约

#### 3.6.1 通用状态定义

| 状态 | 视觉 | 语义 / 行为 |
|---|---|---|
| `default` | 基础填充 / 描边 / 文字 | 可交互时 `Semantics(button/role, label, enabled: true)` |
| `pressed` | `state.pressed` 叠层或缩放 0.98（`MotionTokens.press` 100ms，可打断） | 键盘 Enter / Space 同步触发；不改变布局 |
| `focus` | `border.focus` 2dp + 2dp offset；`focus.visible` 时显示 | 焦点顺序符合视觉顺序；关闭浮层后焦点回到触发元素 |
| `disabled` | `opacity 0.40`（`disabledOpacity`），无 pointer / 无焦点 | `Semantics(enabled: false)`；不响应点击 / 键盘；不用于启用内容 |
| `loading` | `AppSpinner` 18 / 骨架屏；按钮内 spinner 阻止重复提交 | `Semantics(label: busy)` 或 live region；不假装可点击 |
| `empty` | 线性图标 + 一句状态 + 下一步行动按钮 | 空态不是错误；文案给出行动（如「去探索选一条路线」） |
| `error` | `status.danger` 图标 + 原因 + 修复方式 + 重试 / 行动按钮 | `Semantics(liveRegion: true)` 或错误摘要；不仅靠颜色 |
| `selected` | `state.selected` / 胶囊 / 墨点 / 填充图标（至少两种编码） | `Semantics(selected/toggled/checked: true)`；组语义（radio/tab）正确 |
| `busy` | 同 loading；按钮保留宽度防跳动 | 防重复提交；`isBusy` 期间不可再次触发 |

**状态验收**：每个可交互页面 / 组件在 B5–B19 走查中逐项检查；缺少任何适用状态的组件视为未完成。

#### 3.6.2 触控与尺寸基线（修复 B0 I1）

| 元素 | 最小热区 | 视觉尺寸 / 备注 |
|---|---|---|
| 所有交互元素 | **≥44×44dp** | 视觉可小于热区（用 `SizedBox` / `ConstrainedBox` / `HitTestBehavior` 扩展） |
| 主要 CTA（`AppButton` primary / outline / destructive） | 高 **≥48dp**，宽 ≥88 CJK / 104 Latin | 胶囊圆角 `radius.pill`；高随文本缩放增长（minHeight 48） |
| 图标按钮 `AppIconButton` | **44×44** | 图标 18–24；`label` 必填 |
| 设置步进按钮 | **44×44** | 视觉 36×36 内块；替代 34×34（B16） |
| 分段控件 `AppSegmentedControl` | 高 **44**（原 36） | 每段最小宽 44；`radius.pill`；键盘方向键 / Enter / Space |
| 开关 `AppSwitch` | 热区 ≥44×44（建议 48×44） | 视觉轨道 52×32（原 46×27）；`Semantics(toggled, role: switch)` |
| 日程完成勾选 | **44×44** | 视觉 20×20（原宽 26 / 视觉 17）；`Semantics(checked)` |
| 引导返回 / 探索搜索关闭 | **44×44** | 替代 34×34 |
| 引导页码点 | 热区 **44×44** / 点 | 视觉点 8；替代 22×44 |
| 列表行 `AppActionRow` | 高 **≥56** | 水平内边距 16；行内点击整行热区 |
| 输入框 `AppInput` | 高 **≥48** | 水平内边距 12–16 |
| 底部导航项 | 高 56 / 托盘 70 | 5 项等分；每项宽度 ≥ 屏宽 / 5（约 78+ @ 390） |
| 底部导航角标 | 视觉 ≥16×16 | 字号 **11**（原 8px，B6 修复） |
| 相邻热区间距 | ≥8 | 防误触；卡片内图标按钮之间 8 |

#### 3.6.3 组件清单与状态 / 无障碍契约

| 组件 | 变体 / 关键规格 | 状态覆盖 | 无障碍契约 | 备注 / 批次 |
|---|---|---|---|---|
| `AppButton` | primary / outline / ghost / destructive / link；高 48；`radius.pill`；`label` 14/600；primary 前景 `text.onCta`、destructive 前景 `text.onDestructive`（**B0 A1 修复**）；outline 描边 `border.hairline` + `text.primary`；ghost/link 无填充 | default / pressed / focus / disabled / loading（spinner 18）/ error（外部文案） | `Semantics(button, enabled, label)`；loading 时 busy；焦点环；键盘 Enter/Space；禁用不可聚焦；文本缩放 200% 换行 / 增高不缩小 | B4 修前景与圆角；B5 试点 |
| `AppIconButton` | primary / outline / destructive / ghost；热区 44；图标 18–24 | default / pressed / focus / disabled / selected（可） | `label` 必填；`Semantics(button)`；图标装饰时排除语义 | 保留；B4 统一 token |
| `AppPressable` | 通用可按压容器；缩放 0.98 / 叠层；`MotionTokens.press` 100ms（原 120，B4/B20 对齐） | default / pressed / focus / disabled | Focus + Enter/Space + `Semantics(button)`；可排除子语义 | 保留；B4 对齐时长 |
| `AppActionRow` | minHeight 56；leading 20；title body 15；subtitle caption 12；trailing chevron 18 | default / pressed / focus / disabled / destructive | 整行 button；destructive 带 `commonDangerousAction` 语义前缀；标题 / 副标题可读 | 保留；设置自建行回归（B16） |
| `AppActionSurface` | 可点击 `AppSurface` 包装 | 同 `AppPressable` | 继承 `AppPressable` | 保留 |
| `AppSurface` | 卡片 `radius.md` 16；`surface.default`；`border.hairline` / `shadow.sm`；内边距 16 / 20 | default / pressed（可点）/ focus | 可点时有 button 语义；非交互时无 | 保留；B5+ 迁移卡片 |
| `AppSheet` | 顶部 `radius.lg` 24；grabber 36×4；高度比 0.9 / 0.8；`glass.thick` 顶部 + 内容不透明；遮罩 `surface.scrim` | open / closing / drag / loading / error（内容） | 模态焦点陷阱；返回键 / 遮罩关闭；grabber 有语义；键盘避让；`disableAnimations` 淡入 | B6 统一玻璃；B2 定规格 |
| `AppPage` | 页面骨架；maxWidth 430；`space.page` 16；安全区；loading / empty / error 插槽 | default / loading（骨架屏）/ empty / error / offline | 状态视图语义；错误可重试；空态行动可聚焦 | B18 统一状态组件 / 骨架屏 |
| `FullscreenPage` | 全屏覆盖层页面；安全区；返回 | default / loading / error | 返回语义；焦点管理 | 保留 |
| `AppInput` | 高 48；`radius.sm` 12；`surface.default`；`border.control` 1dp；focus `border.focus`；placeholder `text.muted` | default / focus / filled / error / disabled / readonly | 可见 label（不仅 placeholder）；`Semantics(textField, label, hint, error)`；错误 `status.danger` + 文字；键盘类型 / 自动填充 | B4 调边框 / 高度；B15 表单 |
| `AppSwitch` | 视觉 52×32；热区 ≥44；开 `action.primary` + `text.onCta` 滑块；关 `surface.raised` + `border.control`；`radius.pill` | default / pressed / focus / disabled / on / off | `Semantics(toggled, role: switch, label)`；Enter/Space 切换 | B4 新规格；B16 替换 `SettingsSwitch` |
| `AppSegmentedControl` | 高 44；`radius.pill`；轨道 `surface.raised`；选中 `surface.default` + `shadow.sm` + `text.primary`；未选 `text.muted`（4.80 / 5.22:1） | default / selected / pressed / focus / disabled | 组语义（tab/radio）；方向键 / Enter / Space；选中态不只靠颜色（底色 + 字重） | B4 高度 / token；B16 替换 `SettingsSegmentedItem` |
| `AppSlider` | 热区 ≥44；轨道 4；滑块 20；`action.primary` / `surface.raised` | default / drag / focus / disabled | `Semantics(slider, value, min, max)`；键盘步进 | B4 对齐 |
| `AppScrubber` | 时间轴拖动；热区 ≥44；`MotionTokens` 过渡 | default / drag / focus / disabled | 值语义；可点击替代 | B14/B15 复核 |
| `AppSpinner` | 16 / 18 / 24；`status` 语义；`disableAnimations` → 静态 / 低动效 | loading | `Semantics(label: loading)`；不单独承载关键信息 | B18 用骨架屏替代大部分 spinner |
| `AppProgress` | 轨道 4–6；`radius.pill`；`surface.raised` → `action.primary` | determinate / indeterminate / loading | `Semantics(value)`；数值文字可见 | 保留 |
| `AppSectionHeader` | title 20/600 + action label 14；间距 `space.3` | default / pressed（action） | 标题语义 heading；action 可聚焦 | 保留 |
| `AppSeparator` | 1dp `border.hairline`；仅必要时使用 | — | 装饰性排除语义 | 保留 |
| `AppIcon` | Kubai Line / Two-tone；尺寸 16 / 18 / 20 / 24 / 28；颜色继承 | — | 功能图标需 `Semantics(label)` 或由父级提供；纯装饰排除 | 保留 |
| `BottomNav` | 高 70 + 安全区；`radius.pill` 托盘 / 项；`glass.regular`（light / dark 两套）；文字 `text.primary`；非激活 0.80；**单胶囊 220ms 滑动** + 图标 pop 280ms + 墨点；角标 11px；图标 Kubai Line 2.0/2.25 | default / pressed / selected / hidden（让位）/ disabled（无） | 每个 Tab `Semantics(button/selected, label)`；角标数并入 label；`hidden` 时不可聚焦；reduce motion 即时 / 淡入 | B6 重写玻璃与角标；B0 V1 / I1 |
| `Toast` | `glass.thick` 或 `surface.default`；`radius.sm` 12；最大宽 360；自动消失 2.5–3s；destructive 用 danger 图标 + 文字 | show / hide / action（可选） | `liveRegion` 播报；不抢焦点；不阻塞操作；关键错误需同时出现在页面内 | B6 统一 |
| `AppConfirm` | 模态 Dialog；`radius.lg` 24；`surface.default`；遮罩 `surface.scrim`；按钮 outline + primary/destructive | default / loading（确认中）/ error | 初始焦点在取消；destructive 语义；返回键取消；焦点陷阱与恢复 | B6 统一；A1 修复危险按钮前景 |
| `DashedRoundedBox` | 1dp 虚线 `border.hairline`；`radius.md` 16 | default / pressed（可点） | 可点时 button 语义 | 保留 |
| `ViewSwap` | 同容器切换；`MotionTokens.viewIn / viewOut`；reduce motion 淡入 | entering / exiting | 切换后焦点留在内容；live region（必要时） | 保留 |
| `InvertedImage` | 照片 + 暗角 / 渐变遮罩；文字用 `text.onMedia` + ≥65% 黑遮罩 | default / loading（淡入） | 图片 `Semantics(label)`；装饰图排除 | 保留；对比度按最坏照片 |

#### 3.6.4 组件迁移 / 废弃表

| 旧实现 | 目标 | 批次 | 删除条件 |
|---|---|---|---|
| `SettingsStepperButton` 34×34 | `AppIconButton` 44×44 或 `AppStepper`（视觉 36，热区 44） | B16 | 无调用后删除 |
| `SettingsSegmentedItem` 高 34 | `AppSegmentedControl` 高 44 | B16 | 无调用后删除 |
| `SettingsSwitch` 46×27 | `AppSwitch` 52×32 / 热区 44 | B16 | 无调用后删除 |
| 设置自建 action row（minHeight 60） | `AppActionRow`（56） | B16 | 无调用后删除 |
| `BottomNav` 自绘玻璃 / 硬编码色 / 8px 角标 | `GlassSurface(glass.regular)` + dark token + 11px 角标 | B6 | 替换即删旧常量 |
| `AppSheet` 纯色表面 | 顶部 `glass.thick`（含回退）+ 内容不透明 | B6 | 替换即删旧参数 |
| `AppButton` 默认取 `textTheme.p.color` 作标签色 | 按 variant 取 `text.onCta` / `text.onDestructive`；`labelColor` 仅显式覆盖 | B4（或独立 hotfix） | 单测 + golden 通过后删除旧逻辑 |
| `AppPressable` 120ms | `MotionTokens.press`（100ms） | B4 / B20 | 替换即删字面量 |
| `FtMotion`（`core/theme/motion.dart`） | `MotionTokens`；`FtMotion.instant` → 直接终态 / `Duration.zero` | B21 | 无引用后删除文件 |
| `OnbMotion`（`onboarding_theme.dart`） | `MotionTokens.settle / develop / grow / breathe / easeSettle` | B17 / B21 | 无引用后删除 |
| `OnbPalette` 硬编码 14×2 色 | 由 `DesignTokens` + 语义 token 派生（§3.3.5） | B17 | 替换即删硬编码 |
| `PassportPalette` 固定色板 | 保留例外 E1；仅更新 `inkMuted` / `lockedInk` | B12 | 不删除 |
| `schedule_palette.dart` 散落 Tailwind 色 | `schedule.category.*` 组件 token | B14 | 替换即删页面字面量 |
| `archive_palette.dart` 固定 18 / 20 / 14 | `space.page` 16 / `radius.md` 16 / `space.3` 12 等 token | B13 | 替换即删常量 |
| `AppSpinner` 20 处直接使用 | 统一 loading / empty / error 状态组件 + 骨架屏 | B18 | 保留组件本身，减少页面直用 |
| `BottomNav` 旧底栏（如仍有引用） | `BottomNav` 新规格 | B6 | 无引用后删除 |

---

### 3.7 图标与插画

#### 3.7.1 图标
- **体系**：Kubai Line（功能图标默认）与 Kubai Two-tone（选中 / 强调 / 品牌图形）；生产 `lib/` 禁止 Material / Lucide 图标；开发面板（`lib/dev`）除外。**B3 v4 样张已把全部手绘近似图标替换为 Kubai Icons 0.35.2 `svg-line` 真实路径（内联 44 个 symbol，其中 32 个在屏内 / 图标面板使用；0 自绘）**：底栏 `compass / telescope / calendar-days / notebook-pen / route`；操作 `arrow-left / arrow-right / chevron-right / plus / minus / check / x / sliders / search`；对象 `mountain / map-pin / flag / timer / flame / cloud-rain / wind / sparkles / bell / globe / shield / sun / target / eye-off / clock / users / settings / notebook`。
- **尺寸**：16（辅助 / 内联）、18（小按钮 / 尾随）、20（行首 / 输入）、24（底栏 / 主导航）、28（空态 / 强调）；同一行图标尺寸一致。
- **颜色**：继承 `text.primary` / `text.secondary` / `text.muted` / `status.*` / `text.onCta`；功能图标对比度按非文本 ≥3:1（`text.muted` 在表面 ≥4.8:1）；玻璃上图标用 `text.primary`（regular/thick）或 `text.onMedia`（clear）。
- **触控**：图标按钮热区 ≥44×44，不随图标尺寸缩小；纯装饰图标从语义树排除；功能图标必须有 `Semantics(label)` 或由父级提供。
- **禁止**：emoji 充当功能图标；混用两套线性风格；为装饰给图标加彩色阴影 / 发光。

#### 3.7.2 插画、贴纸与摄影
- **品牌资产**：等距插画（小木屋 / 路线 / 山野）、纸张与胶带、邮票 / 印章、贴纸拼贴（Passport / 成就）、手写体（MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei）、真实路线摄影、3D 地球视觉规范。
- **使用边界**：
  - 首页：真实路线摄影为卡片主角；时令 / 编辑精选保持编辑感标题（`display` / `title`）；不在卡片上叠加装饰贴纸。
  - 旅记 / 成就 / 明信片 / 结算：允许纸感、贴纸、印章、手写、胶带作为焦点或收藏层；胶带 / 邮票 / 印章只点缀关键位置，不铺满；卡片规整对齐，不随机旋转。
  - 引导：纸张叙事与照片显影 / 生长动效，但色板已回归 token（§3.3.5），装饰字改为语言无关图形标记或 ARB（B17）。
  - 设置 / 日程 / 结算统计 / 足迹图表：不使用手写体 / 贴纸 / 胶带；以可读性与数据层级优先。
- **照片白框（B3 v5，G1 定稿 1A / 2A / 3A）**：内容摄影统一加暖白画框，像一张被认真收好的照片，增强「山径手记」的收藏感与活泼度。大图（时令策展 / 旅记头图）5dp 画框，路线卡 / 探索 / 旅记 / 足迹缩略图 3dp 画框 + 1dp hairline + 柔和阴影；圆角随容器。画框色 token `photo.frame`：light `#FFFFFF`，dark 保持暖白 `#F5F5F3`（1A；暗色下像相册照片，后续如需切换只需改 token）。**全幅专注背景与地图不加框**（避免把沉浸场景切碎）；头像、图标、插画不加框。采用均匀画框（2A），不采用拍立得式底边留白；范围覆盖全部内容照片（3A）。
- **面积与对比**：高饱和色 ≤ 画面约 5%；插画 / 贴纸上的文字必须有独立不透明底或 ≥65% 遮罩，对比度按最坏背景 ≥4.5:1；照片上的文字用 `text.onMedia` + 遮罩。
- **图片加载**：列表缩略图使用 `cacheWidth` / `BoxFit.cover`；加载短淡入（不做逐个闪烁）；暗色不对照片整体加暗色滤镜。
- **禁止**：随机旋转 / 持续漂浮 / 粒子 / 自动轮播；用 emoji 作功能图标；把装饰字体 / 贴纸带入全局 UI；未授权素材。

---

### 3.8 动效 tokens（单一来源 `MotionTokens`）

#### 3.8.1 原则
1. **频率 → 目的 → 属性 → 曲线 / 时长**：高频交互（Tab / 分段 / 开关 / 按压）只允许近不可察的过渡；低频（引导 / 结算 / 贴纸）才允许编排。
2. **只动 opacity / transform**；避免 layout 属性动画；几何变化集中在一个元素（如底栏胶囊）。
3. **一个编排时刻**：每屏最多一个主动效；其余元素用 70–110ms 错峰淡入；不做同时多轴运动。
4. **可打断 / 可重定向**：使用 Flutter 内置 `AnimationController` / 隐式动画；不引入动画库；从当前值重定向。
5. **动效不承载唯一信息**；`disableAnimations` 时全部退化为淡入或终态。
6. **单一来源**：所有 UI 动效使用 `MotionTokens`；删除 `FtMotion`、合并 `OnbMotion` 与 90 处页面字面量（B0 M1）。

#### 3.8.2 时长与曲线

| 分组 | Token | 时长 | 曲线 | 用途 | 减弱动效（`disableAnimations`） |
|---|---|---:|---|---|---|
| 按压 / 微交互 | `press` | 100ms | `easePress` `Cubic(0.3,0,0.2,1)` | 按下：缩放 0.96 / 叠层 / 图标轻推 2px | 直接终态 |
| 按压 / 微交互 | `release`（新增） | 220ms | `easeSpring` `Cubic(0.34,1.32,0.64,1)` | 释放：spring 回弹（按钮 / 分段 / 开关）；可打断 | 直接终态 |
| 微交互 | `segment`（120→160） | 160ms | `easeOutStrong` | 分段滑块（单 thumb 位移 / 尺寸） | 直接终态 |
| 微交互 | `toggle`（120→180） | 180ms | `easeSpring` | 开关滑块（替代 160/180ms 字面量） | 直接终态 |
| 微交互 | `valueRoll`（新增） | 180ms | `easeOutStrong` | 步进数值上滚淡入 / 数值变更 | 直接终态 |
| 导航 | `tabOut` | 180ms | `linear` | Tab 切换旧页淡出 | 淡入 120ms |
| 导航 | `tabContent`（新增） | 180ms | `linear`（位移 `easeOutStrong`） | Tab 内容交叉淡入 + 8dp 上移（`tabRise 8dp`） | 淡入 120ms |
| 导航 | `capsule`（180→220） | 220ms | `easeOutStrong` | 底栏单胶囊滑动 / 槽位（图标 pop `iconPop` 280ms `easeSpring`） | 直接终态 |
| 导航 | `label` | 180ms | `linear` | 选中项文字透明度 | 直接终态 |
| 导航 | `chrome` | 200ms | `easeOutStrong` | 底栏让位（拖地图 / 搜索 / 全屏课表） | 直接终态 |
| 页内 | `viewOut` / `viewIn` | 100 / 160ms | `linear` / `easeOutStrong` | 同容器内容切换；位移 `viewShift 12`、`viewShiftOut 4` | 淡入 120ms |
| 页内 | `searchPanelIn` | 180ms | `easeOutStrong` | 探索搜索面板（−8dp + 淡入） | 淡入 120ms |
| 浮层 | `lightOut` | 120ms | `linear` | 确认框 / Toast 退场 | 直接终态 |
| 浮层 | `toastIn` | 180ms | `linear` | Toast 进入 | 淡入 120ms |
| 浮层 | `scrim` / `scrimOut` | 200 / 180ms | `linear` | 遮罩淡入 / 淡出 | 直接终态 |
| 浮层 | `sheetIn` / `sheetOut` | 320 / 220ms | `easeDrawer` / `easeOutStrong` | 底部 Sheet 升起 / 关闭 | 淡入 150ms |
| 浮层 | `modalIn` / `modalOut` | 340 / 260ms | `easeOutStrong` | 纵向模态（创作台等） | 淡入 150ms |
| 浮层 | `expandIn` / `expandOut` | 260 / 220ms | `easeInOutStrong` | 全屏课表就地展开 / 收起 | 淡入 150ms |
| 页面 | `pagePush` / `pagePop` | 320 / 260ms | `easePage` | 页面推入 / 返回：进入 24dp 位移 + 0.98 缩放 + 淡入；底层页面 0.985 缩放让位；返回反向（iOS / Android 统一基调） | 淡入 120ms |
| 页面 | `fadeForwards` | 450ms | `easePage` | Android 下钻（视差 `fadeForwardsShift 0.25`） | 淡入 150ms |
| 结果 | `resultIn` / `resultOut` | 320 / 180ms | `easeOutStrong` | 结算结果层进场（升 24dp）/ 退场（沉 16dp） | 淡入 150ms |
| 结果 | `resultRise` / `resultFall` | 24 / 16dp | — | 结果层位移 | 0 |
| 减弱 | `reducedFade` / `reducedFadeSlow` / `reducedFadeResult` | 120 / 150 / 100ms | `linear` | 减弱动效统一淡入 | — |
| 叙事（引导 / 旅记） | `onboardingFade` | 240ms | `linear` | 引导容器淡入淡出 | 160ms 淡入 |
| 叙事 | `settle`（新增，原 `OnbMotion.settle`） | 460ms | `easeSettle` `Cubic(0.22,0.9,0.28,1)` | 引导页切换 / 卡片落位（仅引导 / 旅记叙事） | 160ms 淡入 |
| 叙事 | `develop`（新增，原 `OnbMotion.develop`） | 1200ms | `easeOutStrong` | 照片从模糊到清晰（引导 / 明信片） | 直接终态 |
| 叙事 | `grow`（新增，原 `OnbMotion.grow`） | 1600ms | `easeOutStrong` | 轨迹线 / 刻度 / 数字生长（引导） | 直接终态 |
| 叙事 | `breathe`（新增，原 `OnbMotion.breathe`） | 2400ms | `easeOutStrong` | 可领取贴纸呼吸 / 旅者点（循环，离屏暂停） | 静止 |
| 叙事 | `flip`（新增） | 500ms | `easeInOutStrong` | 明信片翻面 | 150ms 淡入 |
| 叙事 | `stickerSparkle`（新增） | 800ms | `easeOutStrong` | 可领取星芒 | 静止 |
| 叙事 | `stickerBreathe`（新增，原 2200/2600 循环） | 2400ms | `easeOutStrong` | 可领取贴纸呼吸 | 静止 |
| 叙事 | `stamp`（新增） | 420ms | `easeStamp` `Cubic(0.2,1.2,0.4,1)` | 印章 / 完成盖章（仅一次） | 直接终态 |
| 导航 / 地图 | `mapCamera`（新增，原 550/750ms） | 550ms | `easeOutStrong` | 探索 / 专注地图相机移动 | 直接终态 |
| 导航 / 地图 | `mapFocus`（新增） | 750ms | `easeInOutStrong` | 地图 fitBounds 聚焦 | 直接终态 |

**曲线定义**：
- `easeOutStrong = Cubic(0.23, 1, 0.32, 1)`：位移 / 形变 / 胶囊 / 模态（默认位移曲线）。
- `easeInOutStrong = Cubic(0.77, 0, 0.175, 1)`：几何展开 / 地图聚焦 / 翻面。
- `easeDrawer = Cubic(0.32, 0.72, 0, 1)`：Sheet / 抽屉。
- `easePage = Curves.fastEaseInToSlowEaseOut`（样张近似 `Cubic(0.2,0.8,0.2,1)`）：页面下钻 / 推入。
- `easePress = Cubic(0.3, 0, 0.2, 1)`：按压缩放（快而稳，不拖泥带水）。
- `easeSpring = Cubic(0.34, 1.32, 0.64, 1)`：释放回弹 / 开关 / 图标 pop（过冲 ≤1.32，仅一次回弹，不连续抖动）。
- `easeSettle = Cubic(0.22, 0.9, 0.28, 1)`：引导落位（仅叙事）。
- `easeStamp = Cubic(0.2, 1.2, 0.4, 1)`：盖章 / 贴纸弹跳（仅叙事；过冲 ≤ 1.2，不连续回弹）。
- `linear`：透明度淡入淡出（强曲线会把 180ms 淡入压成硬切）。

#### 3.8.3 编排规则
- **进入 / 退出**：进入 320ms / 退出 180ms（浮层、结果层）；同屏多元素错峰 70–110ms；主视觉比文字晚 80ms（引导 / 结算），让文字先被读到。
- **共享元素**：山径线（进度条 / 路线 / 时间轴 / 结算里程 / 旅记时间线）在转场中保持线宽、端点、颜色连续；跨屏不做无关元素飞入。
- **按压**：按下 100ms 内缩到 0.96（图标轻推 2dp）；释放 220ms spring 回弹；不改变布局；长按不触发动画；连续点击从当前值重定向。
- **Tab**：新页立即不透明就位，旧页上层淡出（保持合成恒为 1，不闪画布）；**单胶囊** 220ms 在旧 / 新槽位间滑动（不是两个背景交叉淡入）；图标 pop 280ms；内容 180ms 交叉淡入 + 8dp 上移；胶囊可中途重定向。
- **页面转场**：推入 320ms（24dp 位移 + 0.98→1 缩放 + 淡入），返回 260ms 反向；底层页面 0.985 缩放 + 淡出至 0.5 让位；覆盖层内元素 `inert`，返回 / Esc 只关最顶层；focus 模式用纵向「山径」位移，settings 用横向位移，同一套 `easePage`。
- **Sheet**：混音 / 模态 Sheet 320ms `easeDrawer` 自底升起，遮罩 200ms 淡入；关闭 220ms；Sheet 内滑块 / 关闭按钮 ≥44dp。
- **列表 / 卡片**：不做逐项入场瀑布（高频页面）；滚动不触发动画；仅内容加载短淡入。
- **禁止**：无目的持续动画 / 自动轮播 / 装饰粒子 / 全屏视差（除引导叙事）；一个交互多个元素同时多轴运动；用动画延迟操作可用性（加载必须可取消 / 可离开）。

#### 3.8.4 减弱动效与性能
- `MediaQuery.disableAnimationsOf(context)` 为真：所有位移 / 缩放 / 视差 / 翻转 / 过冲 / 循环动画移除，只保留 120ms 淡入（`reducedFade`，必要时 150ms / 100ms）；数字直接显示终值；贴纸 / 星芒 / 呼吸静止；引导页面切换用 160ms 淡入；明信片翻面用 150ms 淡入；spinner 改为静态或低速（不依赖旋转表达状态，配文字）。B3 v4 样张已实测：覆盖层 / Tab 面板 `transform: none`、过渡 0.12s；底栏胶囊直接跳位；按钮无缩放。
- 覆盖要求：45 个含动画文件 100% 判断 `disableAnimations`（B0 M2：当前 22/45）；B21 全量审计并补测试。
- 性能：只动画 opacity / transform；避免在动画区域上叠 blur；`RepaintBoundary` 隔离；离屏暂停 `Ticker`；目标 p95 帧时间 60fps ≤16.7ms、120Hz ≤8.3ms；B21/B23 实测；不达标降级为淡入或直接终态。
- 动效 token 单测：断言每个 `MotionTokens` 值存在且 reduced 分支生效；静态检查禁止新增 `Duration(` / `Cubic(` 字面量（例外登记）。

#### 3.8.5 旧动效映射
| 旧值 / 来源 | 新 token |
|---|---|
| `FtMotion.instant`（archive_period_filter） | 直接终态 / `Duration.zero`（无过渡需求） |
| `OnbMotion.settle 460ms` / `settleCurve` | `MotionTokens.settle` / `easeSettle` |
| `OnbMotion.develop 1200ms` | `MotionTokens.develop` |
| `OnbMotion.grow 1600ms` | `MotionTokens.grow` |
| `OnbMotion.breathe 2400ms` | `MotionTokens.breathe` |
| 引导页面切换 460ms | `MotionTokens.settle`（reduce → `onboardingFade` 160ms） |
| 设置控件 160 / 180ms | `MotionTokens.toggle` 180 / `segment` 160 / `valueRoll` 180 / `viewIn` 160 |
| 结伴控件 160ms | `MotionTokens.toggle` / `viewIn` |
| 日程 header 180ms | `MotionTokens.tabOut` / `viewIn` |
| 出发向导 220ms | `MotionTokens.sheetOut` / `viewIn` |
| 明信片翻面 500ms | `MotionTokens.flip`（reduce → 150ms 淡入） |
| 专注顶栏 `AnimatedSwitcher` 400ms | `MotionTokens.viewIn` 160 / `viewOut` 100 |
| 探索地图相机 550 / 750 / 320ms | `mapCamera` 550 / `mapFocus` 750 / `pagePush` 320 |
| 贴纸循环 2200 / 800 / 2600ms | `stickerBreathe` 2400 / `stickerSparkle` 800 / `breathe` 2400 |
| `AppPressable` 120ms | `MotionTokens.press` 100ms + `release` 220ms |
| 底栏胶囊 180ms（B3 v3） | `MotionTokens.capsule` 220ms + `tabContent` 180ms |
| 页面推入 320 / 返回 260ms | `MotionTokens.pagePush` / `pagePop`（24dp + 0.98 缩放） |
| 页面自建 160–500ms Toast | `MotionTokens.toastIn` 180 / `lightOut` 120 |

---

### 3.9 交互模式草案（B2 定稿，P3 完善）

#### 3.9.1 导航与返回
- **一级导航**：5 Tab（旅程 / 探索 / 日程 / 旅记 / 足迹），`StatefulShellRoute.indexedStack` 保留各 Tab 状态；Tab 切换：单胶囊 220ms 滑动 + 图标 pop 280ms + 内容 180ms 交叉淡入 + 8dp 上移（reduce → 120ms 淡入），不整页重建。
- **页面转场**：推入 320ms / 返回 260ms（`pagePush` / `pagePop`，24dp 位移 + 0.98 缩放 + 淡入）；覆盖层打开时底层内容 `inert` 并轻缩放让位，关闭后焦点回到触发元素；返回 / Esc 只关最顶层覆盖层；focus 使用纵向位移，settings / 详情使用横向位移，共用 `easePage`。
- **覆盖层栈**：所有二级页面（路线详情、出发配置、专注会话、结算、成就详情、明信片、商店、设置、引导）由 `OverlayController` / `OverlayHost` 管理；返回键 / 边缘返回只关闭最顶层覆盖层；栈空时再退出 Tab / App。
- **Android**：系统返回键与预测性返回（`PopScope` / `onPopInvokedWithResult`）关闭顶层覆盖层或收起 Sheet；有未保存修改时先弹确认；不拦截返回做无意义动画。
- **iOS**：全屏覆盖层 / 详情页支持左边缘右滑返回（`CupertinoPageRoute` 语义或自定义手势），进度跟手、可取消；Bottom Sheet 支持下拉关闭。
- **Tab 内返回**：日程全屏 / 探索搜索展开 / 专注会话等状态在返回时回到上一级，不直接退出 Tab。
- **深链 / 恢复**：应用回到前台恢复当前 Tab 与顶层覆盖层；不丢失专注会话计时。

#### 3.9.2 手势
- **下拉**：Bottom Sheet / 模态顶部下拉关闭（跟手、超过阈值或速度触发）；列表下拉刷新仅在数据确实需要刷新时使用（本地优先数据不强行加刷新）。
- **横滑**：首页时令 / 编辑精选、旅记成就轮播、明信片切换使用分页横滑；页面边缘横滑让位给系统返回手势；横滑不与纵向滚动冲突（轴向判定）。
- **长按 / 拖拽**：日程块拖拽改时间、长按进入编辑；拖拽有 44dp 把手 / 触觉反馈；所有拖拽操作必须提供按钮 / 菜单替代路径（无障碍与 Web）。
- **点击**：移动端无 hover；所有悬停显示的操作必须有轻触展开替代；点击热区 ≥44×44；相邻目标间距 ≥8。
- **取消 / 撤销**：可逆操作（删除日程、切换完成、取消收藏）优先提供撤销（Toast action）或确认；破坏性操作（清空数据、删除全部）必须确认，初始焦点在取消。
- **触觉**（B20 落地）：
  - 轻（`selectionClick`）：Tab 切换、分段切换、选择项、拖拽跨格；
  - 轻（`lightImpact`）：按钮 / 卡片按下反馈（可随「基地微动画」关闭，不改变操作结果）；
  - 中（`mediumImpact`）：专注完成 / 结算出现、盖章 / 领取成就；
  - 重（`heavyImpact`）：仅破坏性确认执行后（谨慎使用）；
  - 不在滚动、输入、普通页面切换、错误提示时滥用触觉；不依赖触觉传达唯一信息。

#### 3.9.3 Sheet / Dialog / Toast
- **Sheet**：高度比 0.9（普通）/ 0.8（编辑器 + 固定底栏）；顶部 `radius.lg` 24 + grabber 36×4；`glass.thick` 顶部表面（可回退纯色）；内容区可滚动；底部安全区 + 键盘避让；遮罩点击 / 下拉 / 返回 / Esc 关闭；打开时焦点进入 Sheet，关闭后回到触发元素；B3 v4 样张以专注页「环境音混音台」演示（实心 `surface.default` 模态 Sheet，320ms `easeDrawer`，关闭 220ms，滑块 / 关闭按钮 ≥44dp）。
- **Dialog / Confirm**：`radius.lg` 24；`surface.default`；标题 `title` + 说明 `caption` / `body`；按钮竖排或横排（长文案 en / ja 换行）；destructive 使用 `action.destructive` + `action.destructiveInk`；初始焦点取消；返回键取消；不嵌套 Dialog。
- **Toast**：非模态、不抢焦点、不阻塞；最大宽 360；2.5–3s 自动消失（带 action 的延长到 4–5s）；`liveRegion` 播报；关键错误（保存失败、数据损坏）同时显示在页面内，不能只靠 Toast。
- **加载**：页面级首载用骨架屏（B18 定义）；局部按钮 / 控件用 spinner；超过 400ms 才显示加载指示，避免闪烁；加载可离开 / 可取消。

#### 3.9.4 表单与输入
- 标签始终可见（不仅 placeholder）；必填 / 可选说明在标签旁；输入框高 ≥48；`radius.sm` 12；`border.control` 1dp，focus 2dp `border.focus`；错误 2dp `status.danger` + 下方 `caption` 错误文字 + 图标。
- 键盘类型 / 自动填充 / 输入格式按字段配置；提交时校验，错误滚动到首个错误项并聚焦；错误文案说清原因 + 修复方式（不写「无效输入」）。
- 保存 / 取消：保存主按钮固定底栏或表单底部；保存中禁用重复提交 + spinner；成功 Toast；失败保留输入并显示错误；返回时若有未保存修改先确认。
- 文本缩放 200%：输入框高度增长、标签换行、错误文字换行；不截断输入内容。
- 4 语言：输入长度 / 计数按本地化格式；数字 / 日期输入用本地化键盘与解析；占位符走 ARB。

#### 3.9.5 焦点与键盘
- 所有可交互元素可聚焦；焦点环 2dp `focus.ring` + 2dp offset，清晰可见；焦点顺序符合视觉 / 逻辑顺序。
- Enter / Space 激活按钮与可按压项；方向键在分段控件 / 轮播 / 列表中移动；Esc 关闭最顶层浮层；Tab 循环限制在模态内。
- 关闭浮层 / 删除列表项后焦点回到触发元素或合理相邻元素；路由 / Tab 切换后焦点落在页面标题或首个可操作元素。
- 键盘快捷键（Web / 桌面 / 外接键盘）：保留平台惯例，不拦截系统快捷键；表单 Enter 提交 / 下一项。

---

## 4. 使用规则与禁止项

### 4.1 必须使用 token
- 页面与共享组件**禁止**直接写原始 `Color(0x...)` / `Colors.*`、`fontSize:` 字面量、裸 `TextStyle(`、`Duration(milliseconds: ...)` / `Curves.*` / `Cubic(...)`、非尺度圆角与间距字面量、`BackdropFilter` 参数。
- 所有颜色 / 文字 / 间距 / 圆角 / 阴影 / 描边 / 玻璃 / 动效 / 触控尺寸引用 §3 的 semantic / component token；例外必须登记在 §4.6，并在 PR 说明理由与范围。
- **过渡期**：B0 存量硬编码（484 处色、90 处时长、25 档圆角等）由 B4–B17 逐屏迁移；B24 静态检查禁止新增（allowlist 仅保留已登记例外与开发面板）。

### 4.2 分层使用规则
- Primitive 只在 theme 层（`lib/core/theme/*`、`lib/app/theme/*`）出现；页面只依赖 semantic / component token。
- 不跨 feature 复制色板 / 动效常量 / 组件；共享能力上移 `lib/core/widgets` 或 `lib/core/theme`（遵守 [architecture.md](architecture.md) 分层）。
- `DesignTokens` 9 项与 web CSS 契约不变；新增语义 token 走 `AppSemanticTokens`，不往 `DesignTokens` 塞非契约字段（状态色已有字段除外）。
- 组件 token 只允许组件内部引用；需要跨组件复用时上移为 semantic token 并先改本文档。

### 4.3 毛玻璃与可读性
- 玻璃只用于功能层，遵守 §3.5 的变体、文字角色、≤2 层、回退与性能预算；任何新玻璃用法先在 §3.5.2 边界表确认。
- 可读性优先于装饰：文本对比度不依赖模糊；玻璃上不放长正文 / 彩色状态文字；最坏背景计算不达标时提高填充不透明度或切纯色，不加深阴影。
- 回退状态（`solid`）与完整玻璃共用同一布局与对比度验收；新增玻璃组件必须测试 full / solid 两条路径。

### 4.4 文案与本地化规则

#### 4.4.1 语气与用词
- **旅行者的语言**：用「山行、晨光、归途、扎营、出发、收录」等手记词汇；不写「任务完成、效率提升、连续打卡、生产力」等效率黑话（对齐 `achievement-design.md` §3）。
- **简洁、具体、无焦虑**：不惩罚、不催促；错误说清原因与修复；空态邀请下一步；按钮用动词 + 对象（「开始专注」「继续旅程」「保存日程」「查看旅记」「删除条目」），避免模糊「确定 / 提交」。
- **一致**：同一动作在所有页面用同一动词；「确定」仅用于无更好动词的确认场景；破坏性按钮用明确动词（「删除」「清空数据」），不用「确定」。
- **精简解释文字（B3 v4 用户要求）**：删除不承载决策或信任信息的解释句——不重复标题的副标题、按钮下方的补充说明、分区标题右侧的英文眉标、与上方进度卡重复的标签 / 统计、可自解释开关的副标题。B3 v4 样张已删除 / 缩短：首页「开始一段旅程」副标题与季节描述；首页 / 专注重复的 kicker 与进度标签；专注暂停提示句与底部重复统计；设置 6 条副标题与 3 个分区英文眉标；工作台面板长段说明。保留的副标题仅限「不写会误解」的规则（如切出宽限期、课表提醒条件、本地数据信任说明），且用一句话。新增文案先问：删掉它用户是否仍能完成任务？
- **大小写与标点**：zh / ja 标签与短句不加句号；en 按钮 / 标签用 sentence case，标题按品牌（编辑标题可用 Title Case，但同一页面一致）；省略号用单字符 `…`；不重复标点（`。。` / `!!`）；中英文混排不手动加空格。

#### 4.4.2 核心术语表（4 语言，取自现有 ARB）

| 概念 | zh | en | ja | zh_Hant |
|---|---|---|---|---|
| 旅程 Tab | 旅程 | Journey | 旅 | 旅程 |
| 探索 Tab | 探索 | Explore | 探索 | 探索 |
| 日程 Tab | 日程 | Schedule | 予定 | 日程 |
| 旅记 Tab | 旅记 | Journal | 旅ノート | 旅記 |
| 足迹 Tab | 足迹 | Footprints | 軌跡 | 足跡 |
| 专注 | 专注 | Focus | 集中 | 專注 |
| 出发 / 启程 | 出发 | Depart | 出発 | 出發 |
| 结算 | 结算 | Summary | まとめ | 結算 |
| 路线 | 路线 | Route | ルート | 路線 |
| 成就 / 贴纸 | 成就 | Achievements | 実績 | 成就 |
| 明信片 | 明信片 | Postcard | ポストカード | 明信片 |
| 取消 / 确定 / 保存 / 删除 | 取消 / 确定 / 保存 / 删除 | Cancel / Confirm / Save / Delete | キャンセル / 決定 / 保存 / 削除 | 取消 / 確定 / 儲存 / 刪除 |

- 新增术语先查现有 ARB，复用已有 key / 译法；确需新增时同步 4 语言并更新本表（B24 可抽成术语表文档）。

#### 4.4.3 4 语言与格式
- **唯一来源**：所有可见文案（含按钮、Toast、空 / 错态、语义标签、单位、装饰字）必须走 `AppLocalizations` / ARB；**禁止硬编码可见字符串**（B0 L1：`FOCUSTRAIL`、`${minutes}m`、`24:00`）。
- **占位符**：使用命名占位符（`{count}`、`{minutes}`），不拼接句子片段；复数 / 性别用 ICU select / plural；不手写 `"${a} ${b}"` 拼接可见单位。
- **日期 / 数字 / 单位**：日期、时间、数字、货币、时长用 `intl` / ARB 占位符与本地化格式；单位（分 / 时 / 米 / 公里 / 公里每小时）随语言本地化；`24:00` 用 ARB key；数字列用 tabular figures。
- **长度与断行**：en 预期扩张 30–40%，ja / zh_Hant 字形更宽；所有按钮 / 标题 / 列表按 4 语言验收；ja 禁则断行；zh_Hant 用繁体字形与台湾 / 香港用词（如「儲存」「設定」「足跡」）。
- **装饰字**：Onboarding 的 `FOCUSTRAIL` 等装饰字改为语言无关图形标记（canvas / SVG）或纳入 ARB 4 语言；不得写死英文（B17）。
- **伪语言**：改 ARB 后执行 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`，提交生成物；不手改生成物。
- **空 / 错 / 载入文案**：空态 = 状态 + 下一步；错误 = 原因 + 修复 + 行动；载入 = 进度或骨架，不写「请稍候」超过 2 秒无反馈。

### 4.5 新增 / 变更 token 与组件流程
1. 先改 `docs/design.md`（对应章节 + §6 变更记录）并说明影响范围 / 受影响 golden；
2. 在 theme 层（`DesignTokens` / `AppSemanticTokens` / `MotionTokens` / `AppTextStyles` / `GlassTokens`）实现 token 与单测（对比度、触控、reduced motion）；
3. 再改共享组件，再改页面；不临时发明风格；
4. 兼容新增走 v1.x（minor）；破坏性变更走 v2.0 + 回 G1；
5. 废弃 token / 组件登记迁移表（§3.6.4），迁移完成且无引用后删除；
6. 例外必须登记 §4.6，写清对象 / 理由 / 范围 / 负责人 / 复核日期，并说明仍满足的对比度 / 触控 / 性能要求。

### 4.6 例外登记表（B2 确认）

| ID | 对象 | 理由 | 范围 | 仍须满足 | 负责人 | 复核日期 | 状态 |
|---|---|---|---|---|---|---|---|
| **E1** | Passport 固定浅色纸（`PassportPalette`） | 实体手帐品牌决策（`achievement-passport-redesign-execution-plan.md §1`）；不随暗色主题变暗 | 成就页纸面 / 贴纸 / 印章 / 手写；`inkMuted` / `lockedInk` 已修正；`ochre` 仅装饰 | 对比度 ≥4.5:1（文字）；触控 ≥44dp；`ochre` 不作文字 | 设计 / 实现负责人 | 2027-06-30 | 已确认 |
| **E2** | 地图 / 海报绘制域色板（`shared/map`、`shared/painting`） | 地图轨迹 / 端点 / 地形与海报绘制需要独立色板（黑白灰清透、贴纸海报印刷色） | 仅绘制域；不进入通用 UI token | 地图文字 / 控件对比度 ≥4.5:1；非文本 ≥3:1；不引入彩色路线 | 设计 / 实现负责人 | 2027-06-30 | 已确认 |
| **E3** | 日程 6 类标签色（`schedule.category.*`） | 6 类固定色相是日程分类的视觉语言，不做通用语义映射 | 仅 dot / 极浅 surface / border；块内文字 `text.primary`；分类名必须同时显示 | 颜色不是唯一载体；dot 若承担状态需 ≥3:1（B14 校验） | 设计 / 实现负责人 | 2027-06-30 | 已确认（迁入组件 token） |
| **E4** | 主题预览 swatch（设置页 8 色） | 仅作主题预览示意图，非 UI 控件 / 文字 | 设置页外观分组的预览图 | 其余阴影 / 描边 / 背景走 token | 设计 / 实现负责人 | 2027-06-30 | 已确认 |
| **E5** | 旅记装饰字体（MaShanZheng / ZCOOLKuaiLe / ZCOOLXiaoWei） | 手写 / 贴纸 / 明信片画布品牌资产 | canvas 专用，不参与 UI fallback | 不用于正文 / 按钮 / 系统标签；导出图内文字可读 | 设计 / 实现负责人 | 2027-06-30 | 已确认 |
| **E6** | 底部导航标签文本缩放上限 1.3× | 5 个 Tab 固定宽度下 200% 标签无法完整显示；图标 + 完整语义标签（TalkBack / VoiceOver）仍可用 | 仅 `BottomNav` 标签；其余文本仍须支持 200% | 图标 24 + `Semantics(label)` 完整；图标 / 选中态 ≥3:1；B22 读屏走查 | 设计 / 实现负责人 | 2027-06-30 | 待 B22 复核 |
| **E7** | 画布 / 装饰绘制中的 <11px 文本与硬编码色 | 手账画布、贴纸、海报、Passport 纸面纹理属于绘制内容，不是 UI 文本 | 仅 `shared/painting`、Passport 纸面、贴纸 / 明信片 canvas | 可读性按导出尺寸验收；UI 层仍禁止 <11px | 设计 / 实现负责人 | 2027-06-30 | 已确认 |
| **E8** | 专注计时数字文本缩放上限 104px（1.6×） | 200% 下 64px 计时器会超出 430dp 屏宽；上限 104px 仍大于常规 64px 且保持完整可读 | 仅 `t-timer` 计时数字；其余文本仍须支持 200% | 104px 时 5 字符（00:00）不溢出 430dp；颜色 / 对比度不变；B22 复核 | 设计 / 实现负责人 | 2027-06-30 | **已确认（G1）** |

**明确不作为例外**：BottomNav 浅色玻璃（B6 改 token 派生）、Onboarding 自建色板（B17 回归 token 派生）、设置自建控件尺寸（B16 回归共享组件）、地图浮层 1.3× 缩放钳制（B9/B10 改 200% / 可展开）、主按钮 / 危险按钮前景色（B4/B5 修）。

### 4.7 禁止项汇总
- 禁止硬编码色值 / 字号 / 时长 / 曲线 / 圆角 / 间距 / 玻璃参数（例外仅 §4.6）。
- 禁止玻璃铺内容层、玻璃叠玻璃、同屏 >2 层、无回退模糊、暗色复用浅色玻璃、玻璃上放长正文 / 彩色状态文字。
- 禁止新增 <11px UI 文本、<44dp 热区、低对比 muted 文字、截断关键动作词、用 `FittedBox` 缩小用户字号。
- 禁止颜色作为唯一状态载体；禁止成排彩色主按钮；禁止在效率屏堆装饰 / 贴纸 / 手写体。
- 禁止硬编码可见文案、拼接单位、手写 `24:00`；禁止不更新 ARB 生成物。
- 禁止动效不判断 `disableAnimations`、持续装饰动画、第三方动画库、用动画阻塞操作。
- 禁止未登记的新字体 / 素材 / 色板；禁止改 `DesignTokens` 9 项与 web 契约而不走 ADR + 用户确认。
- 禁止跳过门禁、盲目更新 golden、混批提交、把 HTML demo 当规范。

---

## 5. 跨平台与可访问性

### 5.1 跨平台差异矩阵（iOS / Android 同一套设计）

| 维度 | iOS | Android | 统一规则 |
|---|---|---|---|
| 布局 / 组件 | 同一套 Flutter widget 与 token | 同一套 | 不按平台分叉页面结构；不引入 Material 生产主题 |
| 安全区 | 顶部刘海 / 灵动岛、底部 Home Indicator | 状态栏、手势导航条 / 三键导航 | `SafeArea` + `MediaQuery.padding`；底部导航额外 ≥16；Sheet / 键盘避让 |
| 返回 | 左边缘右滑返回；下拉 Sheet 关闭 | 系统返回键 / 预测性返回；下拉 Sheet 关闭 | 覆盖层栈 LIFO；未保存修改先确认；不拦截返回做动画 |
| 触觉 | 轻 / 中 / 重（Taptic） | 轻 / 中 / 重（HapticFeedback） | 语义分级（§3.9.2）；不依赖触觉传达唯一信息 |
| 字号 | 动态字体（`textScaler`） | 字体大小 / 显示大小（`textScaler`） | 尊重系统缩放至 200%；不全局 clamp；E6 除外 |
| 字体渲染 | 系统字体平滑 / 字重差异 | 各厂商字体渲染差异 | 打包字体保证字形一致；不依赖系统字体做 UI 主字体 |
| 滚动 / 手势 | 惯性滚动、边缘返回 | 惯性滚动、系统手势 | 横滑不与返回 / 纵向滚动冲突；轴向判定 |
| 键盘 / 焦点 | 软键盘、外接键盘 | 软键盘、外接键盘、TV / 桌面 | 焦点环、Enter/Space、Esc、Tab 顺序一致 |
| 玻璃 / 透明度 | 系统减弱透明度不可直接读取 | 系统减弱透明度不可直接读取 | `highContrast` + 应用内「减弱透明度」+ Web / 低端机判定回退（§3.5.4） |
| 分享 / 导出 | 系统分享 | 系统分享 | 使用现有能力；不改变设计规格 |
| 状态栏 / 系统 UI | 浅色 / 深色图标随主题 | 同左 | 跟随 light / dark；不透明画布 |

### 5.2 可访问性契约
- **对比度**：普通文本 ≥4.5:1，大字 / 粗体 ≥3:1；非文本 UI 边界 / 图标 ≥3:1；玻璃按最坏背景；所有 token 对进入 §3.3.2 / §3.5.3 矩阵并由脚本 / 单测守护；Passport / Onboarding 同步达标（§3.3.4–3.3.5）。
- **触控**：所有交互 ≥44×44dp；主要 CTA 高 ≥48dp；相邻目标间距 ≥8；滑块 / 开关 / 勾选 / 页码点 / 步进按钮热区不小于视觉；不依赖 hover。
- **文本缩放**：1.0× / 1.3× / 2.0× 下 4 语言不溢出、不截断关键动作词；固定高度改 minHeight；可滚动 / 换行；按钮不被缩小；底部导航 E6 例外并保留完整语义标签。
- **语义与读屏**：图标按钮 100% `label`；按钮 / 开关 / 分段 / Tab / 滑块 / 进度 / 输入框 role 正确；`selected / toggled / checked / disabled / busy / expanded` 状态声明；装饰图排除语义；图片有 label；表单错误与 Toast `liveRegion`；模态焦点陷阱与恢复；路由 / Tab 切换有语义提示。
- **焦点顺序**：视觉顺序 = 焦点顺序；不跳过 / 不困在不可见元素；模态打开时背景不可聚焦；关闭后回到触发元素。
- **颜色独立**：状态配文字 / 图标 / 形状；选中态至少两种编码（底色 + 墨点 / 填充图标）；图表有标签 / 数值；色弱模拟（B22）复核。
- **减弱动效**：100% 动效判断 `disableAnimations`；位移 / 缩放 / 回弹 / 循环全部移除，只留 120ms 淡入；数字终值；循环动画静止；B21 补测试。B3 v4 样张已实测：覆盖层 / Tab 面板 `transform: none`、过渡 0.12s；胶囊直接跳位；按钮无缩放。
- **覆盖层语义**：覆盖层打开时底层 Tab / 底栏 `inert` 且不可聚焦；覆盖层 `role=dialog` + `aria-modal`；Esc / 返回只关最顶层（先 Sheet 后覆盖层）。
- **减弱透明度 / 高对比**：`highContrast` 或应用内设置 → 玻璃回退纯色 + 高不透明度描边；对比度不降；布局不变；测试覆盖。
- **手势替代**：所有拖拽 / 横滑 / 长按操作提供按钮 / 菜单替代；返回 / 关闭有可见按钮或系统返回。
- **超时与动效**：不设强制阅读倒计时；自动消失的 Toast 不承载唯一关键信息；动画可打断。

### 5.3 4 语言验收
- **语言**：zh（简体）、en、ja、zh_Hant（繁体）；字体回退按 §3.1；行高按 CJK / 拉丁分档（ja / zh / zh_Hant CJK，en 拉丁）。
- **长度**：en 扩张 30–40% 不溢出；ja / zh_Hant 断行正确；长路线名 / 长标题 / 长按钮 4 语言逐屏验收；关键动作词不截断。
- **术语**：核心术语按 §4.4.2；zh_Hant 用词与字形（旅記 / 足跡 / 儲存 / 設定）与简体区分；ja 用「旅ノート」「予定」「軌跡」。
- **格式**：日期 / 时间 / 数字 / 单位 / 货币按 locale；`intl` / ARB 占位符；不硬编码 `24:00`、`m/h`、英文装饰字。
- **伪语言**：`app_zh_XA.arb` 与生成物保持最新；CI 校验；伪语言用于溢出与截断走查。
- **测试覆盖**：ARB 4 语言 key 对齐；溢出测试覆盖 5 Tab × 4 语言 × 1.3× / 2.0×（B18/B22 补 schedule / en / zh_Hant）；locale golden 扩到 4 语言关键屏（B5 起）；4 语言人工走查由用户按清单执行（B22/B23）。

### 5.4 文本缩放 200% 策略
- 所有文本尊重 `textScaler`；不写 `textScaleFactor` 全局限制；不使用 `FittedBox` 缩小正文 / 按钮文字。
- 布局：固定高度 → `minHeight`；Row 内文本用 `Expanded` / `Flexible` + 换行；卡片高度随内容；BottomNav 高度可随安全区但不随字号无限增高（E6：标签上限 1.3×，图标 + 语义标签保留）；Sheet / Dialog 内容可滚动；地图浮层卡片允许 200%，超出可展开 / 滚动（去掉 1.3× clamp，B0 A3）。
- 验证矩阵：4 语言 × 1.3× / 2.0× × 核心屏（5 Tab + 专注会话 + 结算 + 设置 + 商店 + 引导 + 结伴 + 关键 Sheet / Dialog / Toast）；溢出测试 + 截图；B5 试点、B18 长尾、B22 全量。

### 5.5 自动化与测试矩阵（B4 / B24 落地）

| 检查 | 内容 | 工具 / 位置 | 批次 |
|---|---|---|---|
| 对比度矩阵单测 | §3.3.2 / §3.5.3 全部 token 对；light / dark；玻璃最坏背景 | `test/theme/contrast_matrix_test.dart`（B4） | B4 / B24 |
| 触控尺寸测试 | `AppButton` 48、`AppIconButton` 44、`AppSegmentedControl` 44、`AppSwitch` 热区 44、`AppActionRow` 56、`AppInput` 48、日程勾选 44、引导圆点 44 | widget 测试（B4 起） | B4 / B5–B17 |
| 玻璃回退测试 | `GlassQuality.solid` / `highContrast` 下无 `BackdropFilter`、布局不变、对比度通过 | widget 测试（B6） | B6 / B21 |
| 减弱动效测试 | `disableAnimations` 下无位移 / 缩放 / 循环；时长 ≤150ms | widget 测试 + 走查 | B5 / B21 |
| 文本缩放溢出 | 4 语言 × 1.3× / 2.0× × 核心屏 / 组件 | `i18n_overflow_test.dart` 扩展 + 截图 | B5 / B18 / B22 |
| ARB / 伪语言 | 4 语言 key 对齐、`untranslated` 为空、生成物最新 | `tool/i18n.dart` + CI | 每批 |
| 静态约束 | 禁止新增硬编码 `Color(0x...)` / `fontSize:` / `Duration(` / `Cubic(` / `BackdropFilter`；`tokens.inkMuted` 新增使用；allowlist 仅 §4.6 | B24 脚本 + CI | B24 |
| golden | 关键屏 / 状态 / light / dark / 4 语言；更新记录原因 | `test/golden/*`（B5 起扩） | B4 / B5 / B19 / B24 |
| 语义 / 读屏 | 图标按钮 label、控件 role / 状态、模态焦点、live region | Semantics 测试 + 真机读屏走查 | B20 / B22 / B23 |

### 5.6 未决项与风险
- **Allo**：G1 已确认迁移（4A：Allo 800/700 当前方案）；B3 v4 起成为 UI 拉丁，v5 把产品 UI 数字 / 计时统一为 Allo 700/800 + tabular（实测 `1111` / `8888` 同宽 158.86px），JetBrains Mono 仅保留工作台技术元信息；B4 迁移并子集化（完整 TTF 2.4 MB，需评估包体并保留 Plus Jakarta Sans 一键回退，§3.1）。Figtree 保留为样张对比候选。
- **白框摄影**：G1 已定稿——1A 深色保持暖白 `#F5F5F3`、2A 均匀画框（大图 5dp / 缩略图 3dp）、3A 覆盖全部内容照片（时令 / 旅记头图、路线卡、探索 / 旅记 / 足迹缩略图）；全幅专注背景与地图不加框；拍立得式底边留白未采用。
- **设备 / 系统范围**：暂按 360–430dp 主流手机 + 320dp 小屏 + Web 预览；平板 / 横屏按实际需要确认（执行计划 §14 #3）。
- **发布渠道**：TestFlight / Android internal track / 灰度与监控渠道待用户确认（§14 #6），影响 G3。
- **真机 / 低端机验证**：本机低内存与无真机限制（B0 Q4）；性能与玻璃回退需 B21/B23 在真机 / Web 预览验证，未验证项在 QA 报告登记。
- **风险**：玻璃 / 字体 / 动效改动可能导致 golden 抖动与性能回归 → 每批独立提交 / 回滚，B4 起主题 / 组件 gallery golden 与页面 golden 分层，B21 实测帧时间。

---

## 6. 变更记录

| 版本 | 日期 | 变更 | 触发阶段 |
|---|---|---|---|
| v0.1 | 2027-01-01 | 建立 design.md 骨架与章节结构 | 计划准备 |
| v0.2 | 2027-01-01 | B1 完成 §1–§2：正式设计原则 8 条、视觉方向与记忆点、毛玻璃材质边界 / 对比度 / 回退 / 性能方向、色彩与图形 / 点缀色方向、字体候选与样张计划、信息架构与入口层级建议、核心旅程任务清单、「不做什么」清单、B0 P0/P1 逐项回应、基线摘要 / 验收口径 / 保留与收敛清单 / 例外候选与待确认项 | B1 方向与设计原则 |
| **v1.0 草案** | 2027-01-01 | B2 完成 §3–§5：token 分层 / 命名 / 版本；字体系统与 7 级语义字阶；语义色 token 与逐项对比度矩阵（`text.muted` light `#66666E` / dark `#8E8E96`、危险按钮前景修复、status 单一来源）；间距 / 圆角 / 阴影 / 描边尺度；毛玻璃三档 token（regular / thick / clear）与回退 / 性能预算；组件清单、状态矩阵、无障碍契约与迁移表；图标与插画边界；单一 `MotionTokens` 动效 tokens 与旧值映射；交互模式草案；文案 / 术语 / 4 语言规则；例外登记表 E1–E7；跨平台差异矩阵与可访问性契约；自动化测试矩阵 | B2 设计系统定义 |
| **v1.1 草案** | 2027-01-01 | 按用户 B3 反馈迭代 v4：UI 拉丁字体默认候选改为 Allo（OFL 1.1；Figtree / Plus Jakarta Sans 保留对比与回退）；图标规范明确全部使用 Kubai Line 真实路径（44 symbol / 32 展示）；`MotionTokens` 增补 `release` 220ms、`tabContent` 180ms、`valueRoll` 180ms、`easePress` / `easeSpring`，调整 `segment` 160 / `toggle` 180 / `capsule` 220；补充页面推入 / 返回、Tab 胶囊、按压回弹、混音 Sheet、覆盖层 `inert` 与 Esc；文案规则新增「精简解释文字」并列出 v4 删除项；新增 E8 计时数字 200% 上限 104px（待 G1 确认）；更新 §7 产出链接 | B3 v4 反馈迭代 |
| **v1.2 草案** | 2027-01-01 | 按用户 B3 v5 反馈：数字 / 计时从 JetBrains Mono 改为 Allo 700/800 + tabular figures（计时 800 / 64px / 104px 上限，今日专注与统计 24px / 800，次级数字 700），JetBrains Mono 降为工作台 / 技术元信息；内容照片新增暖白画框（大图 5dp、缩略图 3dp + hairline + 柔和阴影，`photo.frame` light `#FFFFFF` / dark `#F5F5F3`，全幅专注背景与地图不加框）；季节眉标从 mono 改为 Allo 700，产品 UI 不再使用 mono；新增白框深色 / 拍立得 / 范围待确认项 | B3 v5 反馈迭代 |
| **v1.0 冻结** | 2027-01-01 | G1 确认 B3 v5 样张与规范并冻结：Allo 承担 UI 拉丁 + 数字 / 计时（4A：Allo 800/700 + tabular），JetBrains Mono 仅工作台技术元信息；内容照片白框（1A 深色保持暖白 `#F5F5F3`、2A 均匀画框、3A 覆盖全部内容照片，不含全幅专注与地图）；E1–E8（含 E8 计时 200% 上限 104px）随规范确认；P2 待启动 | G1 |
| **v1.1** | 2027-01-01 | B4 实现记录（兼容新增，不改规范值）：`assets/fonts/AlloVariable.ttf` 651,940 B（完整 2,461,008 B 固定 `ROND=50` + 437 码位子集，保留 `wght`/`opsz` 轴）+ `OFL-Allo.txt`；新增 `AppSemanticTokens`（`semantic_tokens.dart`，`DesignTokens` 9 项与 web CSS 1:1 不变，见 [ADR-0015](decisions/0015-design-tokens-semantic-layer.md)）、`GlassTokens` / `GlassQualityScope` / `GlassSurface`、`AppSpacing` / `AppRadii` / `AppShadows` / `AppBorders`、`MotionTokens` 全量 token 与 `adaptive`；`AppTextStyles` 七级语义字阶；共享组件 B4 规格与 B0 A1/A2 修复落地 | B4 |
| **v1.2** | 2027-01-01 | B5 试点实现记录（兼容新增，不改规范值）：新增 `AppSemanticTokens.photoFrame`（`photo.frame` light `#FFFFFF` / dark `#F5F5F3`）与 `photoScrim`（`photo.scrim` `#000000` 基色，首页时令卡 44/66/84% 渐变），首页时令大卡 5dp / 路线与缩略图 3dp 白框落地；首页今日卡 / 旅程卡 / 时令与编辑精选、专注玻璃路线胶囊 / 64px 800 tabular 计时卡 / 底部玻璃 dock / 暂停卡 / 混音 Sheet、设置 header / 账号卡 / 共享分段与开关 / 44dp 步进 / 主题预览按 §3–§5 对拍；ARB 4 语言精简与季节短标签；`pilot_screens_golden_test` 6 张 light/dark golden + `ui_ux_pilot_screenshots_test` 截图工具；地图离线 chip 10→11px（探索页 3 张既有 golden 随之更新）；4 语言 × 1.3×/2.0× 溢出巡检通过；详见 [ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md) | B5 |
| **v1.3** | 2027-01-02 | B6 全局壳层实现记录（兼容新增，不改规范值）：`BottomNav` 统一 `GlassSurface(glass.regular)`（light / dark token 派生 + `solid` 回退），选中胶囊 `state.selected`、图标 / 文字 `text.primary`、非激活 ≥0.80、角标 11px `overlay.badge` / `action.destructiveInk` 且数量并入语义标签、标签按 E6 钳制 1.3×；新增 `MotionTokens.tabRise`（8dp）与 `iconPop`（280ms），Tab 切换改为新页上层 180ms 交叉淡入 + 8dp 上移（旧页置底不透明，完成后 `Offstage` 保留状态）；`AppSheet` 顶部 `glass.thick` + 顶部圆角 24 + grabber 36×4 + 底部安全区；`AppConfirm` 统一 `surface.default` / `radius.lg` / `surface.scrim` / `title` + `body`；Toast 改为根级 `AppToastHost`（`glass.thick`、最大宽 360、2.8s、`liveRegion`、destructive 图标、底栏上方定位）；根级挂载 `GlassQualityScope` 与 `reduceTransparencyProvider` / `lowEndDeviceProvider`；覆盖层遮罩改语义 `surface.scrim`，iOS `drill` 覆盖层新增左边缘右滑返回；`schedule_editor.png` 随 Sheet 玻璃表面更新，新增 `shell_nav_{light,dark}.png`；详见 [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md) | B6 |
| **v1.4** | 2027-01-02 | B6 壳层补充（兼容新增，不改规范值）：覆盖层或引导可见时底层 Tab 壳与底栏 `IgnorePointer` / `ExcludeSemantics` / `ExcludeFocus` 并隐藏底栏，`OverlayPresentationScope.isEmpty` 计入引导；Esc 关闭顶层覆盖层或退出全屏课表；`OnboardingHost` 不可见时排除焦点/语义；补充回归见 [ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md) §7 | B6 补充 |

## 7. 相关文档与产出

- 执行计划：[ui-ux-redesign-execution-plan.md](ui-ux-redesign-execution-plan.md)
- 基线报告：[ui-ux-baseline-2027-01.md](review/ui-ux-baseline-2027-01.md)（B0，含截图目录 `review/assets/ui-ux-baseline-2027-01/`）
- HTML 风格确认样张（v5，G1 已确认）：`design-demo/ui-ux-direction-demo.html`（含 `design-demo/assets/fonts/AlloVariableFriendly.woff2` + `OFL-Allo.txt`、Figtree 候选 + OFL）
- 评审记录：`docs/review/ui-ux-direction-demo-review-2027-01.md`（v5，含 G1 确认记录）；试点对拍：[ui-ux-pilot-2027-01.md](review/ui-ux-pilot-2027-01.md)（B5，含 G2 走查清单与截图目录）；壳层交付：[ui-ux-shell-2027-01.md](review/ui-ux-shell-2027-01.md)（B6，含壳层补充）；待产出：`docs/review/ui-ux-qa-report.md`
- 先例：[journal-notebook-demo-review-2026-12-28.md](review/journal-notebook-demo-review-2026-12-28.md)
- 字体 / 资产：[assets-optimization.md](assets-optimization.md)
- 产品与品牌依据：[PRD-Flutter.md](PRD-Flutter.md)、[travel-journal-design.md](travel-journal-design.md)、[achievement-design.md](achievement-design.md)、[onboarding-redesign.md](onboarding-redesign.md)、[schedule-plan-design.md](schedule-plan-design.md)、[explore-map-ia-redesign.md](explore-map-ia-redesign.md)、[party-trek-focus-design.md](party-trek-focus-design.md)、[page-transition-motion-design.md](page-transition-motion-design.md)、[achievement-passport-redesign-execution-plan.md](achievement-passport-redesign-execution-plan.md)
