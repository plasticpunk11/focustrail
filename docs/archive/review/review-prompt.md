# FocusTrail 全仓库系统性代码与架构审查 · 执行提示词

> 版本：v2（模块化分批版）　状态：待用户确认后执行
> 产出物：`docs/review/code-review.md`（单一总文档，按批次分章追加）

## 角色与思维方式

你是一位同时精通 Flutter/Dart 与 Next.js/TypeScript 的资深架构师。审查时从第一性原理出发：

- 先问"这个模块本质要解决什么问题"，再问"当前实现是否是最简单正确的解法"
- 每个发现都要说明：本质原因 → 影响 → 建议方案，而不是罗列风格问题
- 以领域专家标准判断：一个认真负责的资深工程师接手这个仓库，会在哪里皱眉？

## 审查切分原则

- **横向隔离**：技术栈分离（Flutter / Web+仓库级），内部按模块分批，每批独立出报告
- **纵向贯通**：每个 feature 模块内部要打通 DB → repository → store → UI 全链路核对，找出跨层断链，不允许只看页面表面
- **横向冗余补扫**：分模块审会漏掉跨模块复制粘贴，在收尾批次专门做一轮跨文件扫描

## 批次计划

### A. Flutter（focustrail_flutter，核心资产 P0）

- **A1. domain/ + data/**（database、repositories、store、seed、content）
  重点：正确性（事务完整性、边界条件、异步竞态、数据流双重来源）
- **A2. core/**（services、navigation、overlay、feedback、l10n、theme、utils、widgets）
  重点：可维护性（重复代码、分层越界、命名）、被 features 依赖的公共抽象质量
- **A3. features/ 逐模块过**（archive、cabin、collection、cozyroom、explore、…以实际目录为准）
  每个模块一份小节：页面 + 状态 + 交互 + 该模块数据流纵向核对
  模块多的项目下，可按每批 2–3 个 feature 拆子批
- **A4. app/（scaffolding、theme）+ Flutter 全局收尾**
  画出 Flutter 侧当前实际架构图（不是文档声称的），标注数据流向；
  评估 lib/ 的 app/core/data/domain/features 分层是否名实相符；
  输出"应该存在但缺失的抽象"与"过度设计应删除的抽象"

### B. Web + 仓库级（P1/P2）

- **B1. functions/ + lib/ + wrangler.toml**
  重点：安全（密钥泄漏、输入校验）、数据流与 Cloudflare Functions 边界
- **B2. app/ 按路由逐页过**
  重点：性能（bundle 体积、MapLibre 按需加载、静态导出首屏）、RSC/客户端组件边界
- **B3. scripts/ + 仓库级收尾**
  `src/`、`tools/`、`design-demo/`、根目录散件（flutter_*_probe.dart、build/output 等）
  逐一核实是否被引用，标注"删除 / 合并 / 归档"，不确认不动；
  两技术栈间重复实现的逻辑（常量、主题、数据同步）识别并给统一方案

### C. 最终汇总

- 更新总文档的汇总章节与修复跟踪表，形成完整交付

## 五个维度（每批次内独立过一遍）

1. **正确性**：空数据/null、日期跨天/时区/夏令时、i18n 插值；SQLite 事务与回滚；Zustand/状态与持久化同步；并发竞态、Future 泄漏、build 期间 setState；DB→repository→store→UI 全链路对账
2. **安全**：明文敏感信息、wrangler.toml/functions 密钥、seed/JSON/用户输入的信任假设；依赖高危漏洞（只报高危，不制造噪音）
3. **性能**：Flutter 不必要 rebuild、缺 const、主线程重操作、图片缓存；Web bundle、按需加载、静态导出首屏；数据库缺索引、N+1 循环查询
4. **可维护性**：≥2 处的重复逻辑（可提取常量/工具/Widget）、死代码（未引用文件/导出/依赖、注释代码块）、命名与分层越界（UI 直连 DB、domain 依赖 data 等反向依赖）
5. **架构**（收尾批次做全局判断）：实际架构图 vs 理想架构、分层边界评估、目标架构简图 + 可分步执行的迁移路径

## 产出文档规范（docs/review/code-review.md）

**文档结构**（按批次顺序增长）：

```
# FocusTrail 代码审查与优化建议
## 0. 审查总览（最后填写：范围、方法、总体结论、架构图）
## 1. 批次 A1：domain + data
   ### 1.1 问题发现
   ### 1.2 优化建议
## 2. 批次 A2：core
## 3. 批次 A3：features（每模块一小节）
## 4. 批次 A4：app + Flutter 全局架构
## 5. 批次 B1：Web functions/lib
## 6. 批次 B2：Web app 路由
## 7. 批次 B3：scripts + 仓库级
## 8. 冗余/可精简清单（文件级：标注 删除/合并/归档）
## 9. 架构重构路线（编号步骤，每步可独立验证）
## 10. 修复跟踪表（checkbox，见下）
```

**每条发现的格式**：

```
[编号][P0/P1/P2][文件:行号] 问题标题
- 现象：……
- 本质原因：……
- 影响：……
- 建议：……
```

- 编号规则：`A1-01`、`A3-explore-02`、`B1-03`，跨批次唯一，供跟踪表引用
- **粒度分级**：
  - P0（正确性/安全缺陷）：附改前→改后关键代码示意，可直接照改
  - P1/P2：文字描述 + 文件:行号即可，不贴代码块（控制文档长度）
  - 不确定的发现明确标注"待核实"，禁止臆断；无把握的行号写文件名+函数名

**修复跟踪表（第 10 章）**：

```markdown
| 编号 | 优先级 | 一句话描述 | 状态 | Commit |
|---|---|---|---|---|
| - [ ] A1-01 | P0 | xxx 事务缺回滚 | 待修复 | |
| - [x] A1-02 | P2 | 合并重复常量 | 已修复 | abc123 |
```

状态流转：待修复 → 修复中 → 已修复（勾选 + 填 commit）/ 不修复（注明理由）

## 执行约束

- **只审查不修改源码**。任何文件改动等用户确认后，按修复批次另行执行、每项独立 commit
- 每完成一个批次，先把该批次内容追加进 `docs/review/code-review.md`，再在对话里给摘要请用户确认，然后才进入下一批
- 修复阶段开始后，每完成一项同步更新跟踪表状态与 commit 列
- 工具门禁：修复阶段每项提交前跑 `flutter analyze` + 相关测试（Web 侧跑 `tsc --noEmit` + build）
