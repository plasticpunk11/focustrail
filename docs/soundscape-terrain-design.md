# 路况驱动声景（白噪音）设计文档

> 状态：设计稿（待评审）
> 适用范围：`focustrail_flutter/`（Flutter 移动端为主，Web 用于开发预览）
> 关联代码：`lib/features/focus_session/audio/`、`lib/domain/models/`、`lib/features/focus_session/controller/`
> 关键约束：**音频一律使用「开源可商用」的预录音频素材，不再运行时合成白噪音**
> 日期：2026-12-01

---

## 1. 背景与目标

现有环境音（`ambient_audio_synth.dart` + `flutter_soloud`）是 4 个通道（风 / 溪流 / 篝火 / 雨）的**运行时合成循环声**，与专注会话绑定。本设计要把它升级为「**随虚拟徒步路况自动变化的声景（soundscape）**」。

目标：

1. 专注过程中，环境音能根据当前在路线上的位置自动变化，营造"真的在徒步"的沉浸感。
2. 变化平滑无缝，用户全程无需手动操作。
3. 声音素材可商用、合规、听感自然可信。
4. 尊重用户已有的音景偏好，自动逻辑不粗暴覆盖。

### 1.1 已确认决策

| 决策项 | 结论 |
|---|---|
| 「路况」定义 | **虚拟路线进度**：按专注进度推进路线位置，取当前所在路段的海拔/地形特征驱动音景（非真实 GPS/传感器） |
| 声音丰富度 | **扩充声部 + 地形映射**：在现有 4 声部基础上新增鸟鸣/脚步/树叶/风雪/夜虫等，按地形自动配比 |
| 自动程度 | **全自动无缝切换**：进入新路段时平滑淡入淡出 |
| 切换粒度 | **随进度分段过渡**（按里程/里程碑），专注阶段跟随路况，**休息/番茄间歇切回安静的营地篝火氛围** |
| 音频来源 | **开源可商用预录音频素材**（CC0 优先，CC-BY 需署名），移除合成，不再自合成白噪音 |
| 铃音来源 | 里程碑/结算铃音**也使用开源可商用素材**（`assets/audio/chimes/*.ogg`），全部音频可追溯、不做合成 |
| 声部上线节奏 | **第一批 7 个**（wind/stream/campfire/rain/birds/footsteps/leaves）+ 2 铃音；**第二批** snowwind/crickets |

---

## 2. 设计总览

核心思路：**把"路况"抽象成连续参数 → 映射成一组目标音量权重 → 用现有 `fadeVolume` 机制平滑混过去**，即「参数化动态混音」，不做硬切。

```
 Route(坐标+海拔+里程碑)         专注进度(米)     用户偏好(ambientMix)
        │                          │                   │
        ▼                          ▼                   ▼
 [TerrainProfileBuilder] ──► [SoundscapeDirector] ──► [AmbientAudioService]
   派生地形段表                进度→当前段→目标权重        融合偏好/防抖/淡变
                                                              │
                                                              ▼
                                        [SoLoud Backend] 多声部常驻循环 + fadeVolume
                                                  ▲
                                        assets/audio/ambient/*.ogg（开源可商用预录）
```

- **数据层**：从 `Route` 派生 `List<TerrainSegment>`（不改 `routes.json` 结构）。
- **决策层**：`SoundscapeDirector` 根据当前进度所在段算出目标权重向量。
- **播放层**：沿用现有"所有声部常驻、以 0 音量循环、靠 `fadeVolume` 过渡"的机制，把 `loadMem` 换成从 asset 加载预录音频。

---

## 3. 数据层：地形段派生

### 3.1 原则
`routes.json` 里 `Route` 只有 `coordinates`（`lat/lng/ele`）、`milestones`（`km/icon`）、`intro`、`themes` 等，**没有 segment/路况字段**。本设计**不强制修改原始路线数据**，而是新增一个"派生层"。

### 3.2 派生算法（`terrain_profile_builder.dart`）

输入：`Route`。输出：`List<TerrainSegment>`，可缓存（按 routeId，App 启动时可预计算）。

1. **累计里程**：对 `coordinates` 逐点用 Haversine 算累积距离，得到每个点的 `km`。总长可用 `distanceKm` 校正。
2. **分段（切段策略）**：
   - 优先以 `milestones[].km` 为天然断点（里程碑自带语义 `icon`：start/village/camp/pass/peak）。
   - 里程碑区间过大时（如 > 5km），按固定间距（默认 3~5km）或累计海拔变化阈值（如 ±150m）继续细分。
   - 得到一个有序的段列表，覆盖 [0, distanceKm]。
3. **每段聚合**：
   - `meanEle`（平均海拔）、`startEle`/`endEle`；
   - `slope` = (endEle − startEle) / 段长（正=上坡，负=下坡，小=平缓）；
   - `anchor`：若段尾/段首正好是里程碑，记录其 `MilestoneIcon`。
4. **地形标签 `tags`（TerrainTag 集合）**：
   - **可算法派生**：海拔带（`snow`/`alpine`/`montane`/`forest`/`lowland`）、坡度（`climb`/`descent`/`flat`）。
   - **需辅助推断/标注**：`creek`（溪谷）、`meadow`（草甸）、`camp`（营地）、`village`（村落）、`scree`（碎石坡）。来源优先级：
     1. `milestones[].icon`（camp/village/pass/peak 直接映射）；
     2. `Route.intro` / `name` / `themes` 中的关键词（如"溪/冰川/垭口/森林/草甸/creek/glacier/ridge"）；
     3. **可选人工覆盖**：新增 `assets/data/terrain_overrides.json`，按 `routeId + 段区间` 手动补 `tags`，用于修正算法误判。
   - **诚实边界**：溪谷/林间等"非几何"信息无法 100% 自动准确，必须以关键词 + 人工覆盖兜底。

### 3.3 模型（`lib/domain/models/terrain_profile.dart`）

```
enum TerrainTag { forest, meadow, creek, scree, snow, alpine, montane, lowland, camp, village, pass, peak }

class TerrainSegment {
  final double startKm, endKm;
  final double meanEle;
  final double slope;          // 正上坡 / 负下坡
  final Set<TerrainTag> tags;
  final MilestoneIcon? anchor; // 段边界里程碑语义
  final double weightOf('wind'|'stream'|...) // 或由映射器计算
}
```

---

## 4. 地貌 → 声景映射

输出为每个声部的**权重 0..1**（可叠加，最后归一/裁剪）。见附录 A 的伪代码；核心规则：

| 地形/条件 | 主影响声部 | 说明 |
|---|---|---|
| 高海拔 / 雪线（`snow`, meanEle>3500） | `snowwind`↑、`wind`↑、低频略降 | 空气稀薄、风雪感 |
| 垭口（`pass`） | `wind`↑↑、`stream`↓ | 大风呼啸 |
| 溪谷（`creek`） | `stream`↑ | 近水声 |
| 林间 / 草甸（`forest`/`meadow`，白天） | `leaves`↑、`birds`稀疏、`wind`低 | 林间鸟鸣 |
| 林间（夜间） | `crickets`↑、`birds`↓ | 夜虫 |
| 碎石坡 / 上坡（`scree`/`climb`） | `footsteps`↑、`wind`略升 | 脚步碎石、喘息感 |
| 营地（`camp`） | `campfire`↑、`wind`↓、`rain`↓ | 温暖安静 |
| 村落（`village`） | `campfire`/生活底噪↑ | 烟火气 |
| 天气池=雨/阴（来自 `NarrativeSegment.weatherPool`） | `rain`↑、`birds`↓ | 雨声 |
| 平缓下坡（`descent`/`flat`） | `stream`/`leaves` 略升、`footsteps`↓ | 轻快 |

- 映射表集中放在 `soundscape_mapping.dart`，便于调音，不散落在业务逻辑里。
- 同一声部权重取各规则的最大值或加权和（建议加权和 + 上限 clamp 1.0）。

---

## 5. 音频资源方案（开源可商用）★

这是本方案的重点。**所有循环声部使用预录音频文件**，不再用 `ambient_audio_synth.dart` 现场合成白噪音。

### 5.1 许可要求（硬性）
- **只接受允许商业使用**的素材。优先级：**CC0 / Public Domain > 明确的 Royalty-Free / Pixabay License > CC-BY（可商用但需署名）**。
- **一律排除**：CC-BY-NC（非商用）、"仅供个人/教育使用"、来源不明的转载。
  - 特别注意 **BBC Sound Effects** 为「个人/教育」用途，**不可商用，禁止使用**。
- **CC-BY 素材必须在 App 内做署名展示**（见 5.5）。
- 逐文件核对许可证，不能凭记忆假设；不同素材即使同一站点许可也可能不同。

### 5.2 候选音源（自行下载并逐一核对许可）
- **freesound.org**：按许可证筛选，仅取 CC0（首选）或 CC-BY（需署名）；排除 NC 与 Sampling+。
- **Pixabay**（音效/音乐）：Pixabay License，通常可商用免署名（仍以页面条款为准）。
- **OpenGameArt.org**：混合许可，仅取 CC0/CC-BY 条目。
- **Sonniss GDC 免费音频包**：Royalty-Free，可商用（核对当年授权说明）。
- **ZapSplat / Free Music Archive**：需逐条看许可，仅取允许商用者。

> 说明：以上为站点清单，具体素材需人工检索与逐条核验；不预置任何文件 URL，避免误用。

### 5.3 素材规范（下载后统一处理）
- **格式**：**OGG Vorbis**（体积小、`flutter_soloud` 可直接解码）；铃音可用 OGG/WAV。
- **采样率/声道**：44.1kHz；场景循环可单声道或双声道（建议立体声增强空间感，注意体积）。
- **无缝循环**：文件必须可无缝首尾衔接。处理方法：选取天然 loop 素材，或做 **首尾交叉淡化**（crossfade loop point，约 200~500ms），必要时用淡入淡出抹平接缝。循环长度建议 **20~60s**，避免短循环的机械重复感。
- **响度归一**：各声部统一到相近感知响度（建议 **−23 LUFS 左右**，或用峰值归一），避免某个声部特别炸；后期再乘通道增益。
- **静音头尾修剪**：去掉首尾静音，保证 loop 干净。
- 处理可用 Audacity / ffmpeg / sox 等工具，处理脚本步骤记录在案以便复现。

### 5.4 目录与命名（`assets/audio/`）

```
assets/audio/
  ambient/
    wind.ogg
    stream.ogg
    campfire.ogg
    rain.ogg
    birds.ogg
    footsteps.ogg
    leaves.ogg
    snowwind.ogg
    crickets.ogg
  chimes/
    milestone.ogg
    completion.ogg
  CREDITS.md          # 每个文件的来源/作者/许可证/URL（见 5.5）
```

`pubspec.yaml` 需在 `flutter.assets` 增加：
```
- assets/audio/ambient/
- assets/audio/chimes/
```

### 5.5 合规记录
- 每个素材在 `assets/audio/CREDITS.md` 记录：文件名、标题、作者、来源 URL、许可证（含版本）、是否需署名、是否修改（如循环处理）。
- 同步更新 `focustrail_flutter/THIRD_PARTY_NOTICES.md`（现有合规入口）追加"音频素材"章节。
- CC-BY 素材需在 App 内新增「设置 → 关于 → 素材致谢」页展示对应署名；CC0/Pixabay 建议也列出以示尊重。

### 5.6 铃音（里程碑/结算）
**已确认采用方案 A**：里程碑/结算铃音换成开源可商用铃音素材（`assets/audio/chimes/milestone.ogg`、`completion.ogg`），与循环声部一致，全部走音频资源，使"全部音频都来自合规素材"这一约束彻底、可追溯，合成器可整体移除。

---

## 6. 声部清单

| 通道 `AmbientSoundChannel` | 中文 | 素材类型 | 建议 loop | 主要触发地形 | 备注 |
|---|---|---|---|---|---|
| `wind` | 风 | 山林风声 | 30~45s | 高山/垭口/通用 | 基础声部 |
| `stream` | 溪流 | 溪水 | 20~40s | 溪谷/下坡 | 近水 |
| `campfire` | 篝火 | 篝火爆裂 | 20~40s | 营地/村落/休息 | 温暖 |
| `rain` | 雨 | 雨声 | 30~60s | 天气池=雨 | 需覆盖鸟鸣 |
| `birds` | 鸟鸣 | 林间鸟叫 | 30~60s | 林间（白天） | **稀疏点缀**，勿持续 |
| `footsteps` | 脚步 | 碎石脚步 | 10~20s | 碎石坡/上坡 | 节奏感 |
| `leaves` | 树叶 | 树叶沙沙 | 30~45s | 林间/草甸 | 环境底噪 |
| `snowwind` | 风雪 | 风雪呼啸 | 30~45s | 雪线/高海拔 | 寒冷感 |
| `crickets` | 夜虫 | 夜间虫鸣 | 30~60s | 林间（夜间） | 仅夜间 |

> **上线节奏（已确认）**：第一批交付 **7 个声部**——4 基础（wind/stream/campfire/rain）+ `birds`/`footsteps`/`leaves`；**第二批**——`snowwind`/`crickets`。并发声部增多需评估移动端 CPU/内存/耗电（见 13）。

---

## 7. 声景导演（`soundscape_director.dart`）

职责：把"当前进度 + 用户偏好 + 阶段"转成目标权重，并管理切换时机。

### 7.1 输入
- `metersAlongRoute`：专注进度换算的沿线里程（现有 `kMetersPerFocusMinute = 100` 米/分钟，已有进度数据）。
- `route` 的 `TerrainProfile`。
- 用户偏好 `AmbientMixLevels`（用户手动设定 = 风格/上限）。
- 当前 `PomodoroPhase`（focus/shortBreak/longBreak）。

### 7.2 逻辑
1. 根据 `metersAlongRoute` 定位当前 `TerrainSegment`。
2. 用映射表算出目标向量 `target[channel]`（0..1）。
3. **融合用户偏好**：
   - 用户关闭（=0）的通道，自动永不拉起（尊重选择）。
   - 若用户处于"完全手动静音/自定义"模式，则不启用自动导演。
   - 提供开关「路况自动音景」；关闭时退回现有静态 mix 行为。
4. **阶段处理**：
   - `focus`：用目标向量。
   - `break`/`longBreak`：固定输出"营地休憩"向量（campfire 高、wind 低、其余≈0），低总增益。
5. **防抖**（关键，避免段边界横跳）：
   - **最小驻留时间** dwell（默认 20~30s）：刚切换后短时间内不再切。
   - **滞回**：进度需越过段边界一定余量（如 ±50m）才确认换段。
   - **变化阈值**：新旧目标向量差异小于 ε（如最大分量差<0.1）则不触发。
6. **过渡**：对目标向量调用 `AmbientAudioService.setSoundscape(target, fade: 2~4s)`，后端用 `fadeVolume` 做 **equal-power crossfade**。

### 7.3 状态机（简）
```
[Idle] --会话开始--> [Focusing] --每tick/进度更新--> 计算目标 → 若满足(超段边界 && 驻留到期 && 差异>ε) → 淡变
[Focusing] --进入休息--> [Break] 输出营地休憩向量
[Break] --回到专注--> [Focusing]
[Focusing/Break] --会话结束/离开--> stop
```

---

## 8. 与专注 / 番茄 / 里程碑的集成

改造点在 `lib/features/focus_session/controller/focus_session_controller.dart`（现有已在会话进入/里程碑/结束时调 `_audio.setMix / playMilestoneChime / playCompletionChime / stop / resume`）：

- **会话进入**：3~5s 淡入当前段音景。
- **进度 tick / 进度变化**：驱动 `SoundscapeDirector`（注意节流，如每 5~10s 或里程每变化 X 米评估一次，勿每帧计算）。
- **番茄阶段切换**：focus↔break 时切到/切回对应向量。
- **里程碑 / 结算**：保留 `playMilestoneChime()` / `playCompletionChime()`（铃音素材）。

---

## 9. 设置与可视化

- **设置页**新增「路况自动音景」开关（默认开）+ 可能的分档（切换频率/灵敏度：舒缓 / 标准 / 灵敏）。
- **界面**：可在会话 HUD 放一个极简「当前地形 · 海拔 xxx m」小标签（遵循黑白灰、简洁清透的既有视觉 token），让用户理解"声音为何在变"。不加图表，保持克制。

---

## 10. 代码改动清单

| 文件 | 类型 | 说明 |
|---|---|---|
| `lib/domain/models/enums.dart` | 修改 | `AmbientSoundChannel` 增加 `birds/footsteps/leaves/snowwind/crickets`；`AmbientSoundType` 相应扩展（或重构为"预设"概念） |
| `lib/domain/models/departure_config.dart` | **破坏性修改** | `AmbientMixLevels` 扩展为 7 个字段（wind/stream/campfire/rain/birds/footsteps/leaves，等价 Map）；`fromJson` 兼容旧 4 键（缺失默认 0）；同步 `levelFor/withChannel/toJson/==/hashCode` |
| `lib/domain/models/terrain_profile.dart` | 新增 | `TerrainSegment` / `TerrainTag` |
| `lib/domain/services/terrain_profile_builder.dart` | 新增 | 从 `Route` 派生地形段表 + 缓存 |
| `lib/domain/services/soundscape_mapping.dart` | 新增 | 地形 → 权重映射表（集中调音） |
| `lib/domain/services/soundscape_director.dart` | 新增 | 进度/阶段 → 目标向量、防抖、切换 |
| `lib/features/focus_session/audio/ambient_audio_backend_soloud.dart` | 修改 | `loadMem(合成 WAV)` → `loadAsset('assets/audio/ambient/x.ogg')`；通道扩到 9；保留 `setVolumes/fadeVolume`。如该版本无 `loadAsset`，退路：`rootBundle.load` 后 `loadMem` |
| `lib/features/focus_session/audio/ambient_audio_service.dart` | 修改 | 新增 `setSoundscape(Map<channel,weight>, {fade})`；`warmUp` 改为预加载 asset；`setMix` 保留为"用户偏好"；`_hasAnyLevel` 适配动态通道 |
| `lib/features/focus_session/audio/ambient_audio_synth.dart` + `_runner/_io/_stub` | 简化/移除 | 预录方案下噪声合成不再需要；铃音若选方案 A 也可移除。需同步清理 `AmbientPcmBundle` 相关引用 |
| `lib/features/focus_session/controller/focus_session_controller.dart` | 修改 | 接入 director；阶段切换/进度更新驱动声景 |
| `pubspec.yaml` | 修改 | assets 增加 `assets/audio/ambient/`、`assets/audio/chimes/` |
| `assets/audio/**` | 新增 | 预录素材 + `CREDITS.md` |
| `assets/data/terrain_overrides.json` | 新增(可选) | 人工修正地形标签 |
| `THIRD_PARTY_NOTICES.md` | 修改 | 追加音频素材致谢 |
| 设置页 / 会话 HUD | 修改 | 自动音景开关 + 地形小标签（如采纳） |

> **迁移注意**：`AmbientMixLevels` 与 `AmbientSoundType` 是持久化模型（`toJson/fromJson`），改动需处理历史数据兼容（旧 JSON 只有 `wind/stream/campfire/rain` 四键 → 读入为 Map 时其余键默认 0）。改动前先跑现有相关单测/回归。

---

## 11. 分阶段实施

| 阶段 | 内容 | 目标 |
|---|---|---|
| **P0 资源与合规** | 收集/处理开源可商用素材，统一格式/循环/响度，建立 `CREDITS.md` 与 notices | 素材就绪、许可可追溯 |
| **P1 预录替换** | 后端 `loadMem`→`loadAsset`，用预录替换现有 4 声部，行为与现状等价（不动地形逻辑） | 验证跨端播放、无缝循环、能出声 |
| **P2 扩声部与模型** | `AmbientSoundChannel` 扩 9、`AmbientMixLevels` 重构 + 迁移、UI 适配 | 模型层面支持多声部，回归通过 |
| **P3 地形派生 + 导演** | TerrainProfile 派生、映射、director（先无 UI 自动运行） | 声景能随进度自动变化 |
| **P4 集成与可控** | 专注/番茄/里程碑集成、自动音景开关、地形小标签、防抖调优 | 完整体验闭环 |
| **P5 调优** | 响度/淡变/切换频率/性能实测 | 听感与性能达标 |

每阶段结束跑 `flutter analyze` + 相关测试；P1/P4 需真机试听。

---

## 12. 验收标准

1. 专注开始时 3~5s 内淡入当前路段音景，无明显爆音/断点。
2. 跨入新地形段时，声音在 2~4s 内平滑过渡，无突兀跳变；段边界不来回横跳。
3. 进入休息/番茄间歇，切到安静营地篝火氛围；回到专注切回路况声景。
4. 用户手动关闭的声部不会被自动拉起；关闭"路况自动音景"后回到静态 mix。
5. 所有音频素材均为开源可商用，`CREDITS.md`/notices 完整；CC-BY 素材在 App 内有署名。
6. 移动端 9 声部并发下无卡顿/明显耗电异常（必要时按 13 降并发）。
7. 旧配置数据（4 通道 JSON）能正常读取，不丢字段。

---

## 13. 风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| 许可不合规（误用 NC/个人用途素材） | 法律风险 | 严格按 5.1 筛选；逐文件核验；BBC SFX 等明确排除 |
| 循环接缝明显 | 听感差 | 交叉淡化 loop point / 选天然 loop / 修剪静音 |
| 声部响度不均 | 某声部过炸/过弱 | 统一 LUFS 归一 + 通道增益 |
| 多声部并发性能 | 卡顿/耗电 | 实测；必要时减少并发或合并声部（先 7 后 9） |
| 地形标签不准（溪谷/林间无法纯算法判断） | 声景与画面对不上 | 关键词 + 里程碑 + 人工 override 兜底 |
| 段边界频繁切换 | 声音抖动 | 最小驻留 + 滞回 + 变化阈值 |
| `AmbientMixLevels` 破坏性改动 | 历史数据/回归 | 兼容旧 JSON；改前先跑回归 |

---

## 附录 A：映射伪代码

```
Map<Channel,double> mapSegment(TerrainSegment s, {required bool isNight, required bool isRainy}) {
  final w = <Channel,double>{ for (c in Channel.values) c: 0.0 };

  // 海拔/雪线
  if (s.tags.contains(snow) || s.meanEle > 3500) { w[snowwind] += 0.7; w[wind] += 0.4; }
  else if (s.meanEle > 2500) { w[wind] += 0.4; }
  else { w[wind] += 0.2; }

  // 垭口
  if (s.tags.contains(pass) || s.anchor == pass) { w[wind] += 0.6; }

  // 近水
  if (s.tags.contains(creek)) { w[stream] += 0.8; }

  // 林间/草甸
  if (s.tags.contains(forest) || s.tags.contains(meadow)) {
    w[leaves] += 0.5;
    if (isNight) w[crickets] += 0.6; else w[birds] += 0.25; // 鸟鸣稀疏
  }

  // 碎石/上坡
  if (s.tags.contains(scree) || s.slope > 0.05) { w[footsteps] += 0.6; w[wind] += 0.1; }

  // 营地/村落
  if (s.tags.contains(camp) || s.anchor == camp) { w[campfire] += 0.8; w[wind] -= 0.2; }
  if (s.tags.contains(village)) { w[campfire] += 0.4; }

  // 天气
  if (isRainy) { w[rain] += 0.7; w[birds] -= 0.2; }

  // 裁剪到 0..1
  return w.map((k,v) => MapEntry(k, v.clamp(0.0, 1.0)));
}
```

> `isNight`/`isRainy` 可取 `NarrativeSegment.weatherPool` 与时段；若暂无，可先默认白天、非雨，后续接入。