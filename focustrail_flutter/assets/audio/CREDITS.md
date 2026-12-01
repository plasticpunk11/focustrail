# 音频素材归属与许可（Audio Credits）

本目录下的环境音与铃音均来自**开源可商用**来源。逐文件记录来源、作者、许可证与修改说明。

> 许可红线：仅使用 CC0 / Public Domain / CC BY（需署名）/ Pixabay Content License。
> 当前仅 **Rain** 为 CC BY（需署名），其余为 CC0 / Public Domain / Pixabay。

---

## 来源一：Blanket（核心 5 声部）

- 仓库：https://github.com/rafaelmardojai/blanket
- 许可表：https://github.com/rafaelmardojai/blanket/blob/master/SOUNDS_LICENSING.md
- 原始目录：`data/resources/sounds/`
- 说明：Blanket 应用为 GPL-3.0，但**音频素材各自独立许可**；这些 ogg 已由 Blanket 编辑为适合循环。

| 本地文件 | 原始文件 | 声音 | 作者 / 编辑 | 许可证 | 需署名 | 来源 |
|---|---|---|---|---|---|---|
| `assets/audio/ambient/wind.ogg` | `wind.ogg` | Wind | felix.blume（edit: Porrumentzio） | **CC0** | 否 | https://freesound.org/people/felix.blume/sounds/217506/ |
| `assets/audio/ambient/stream.ogg` | `stream.ogg` | Stream | gluckose | **CC0** | 否 | https://freesound.org/people/gluckose/sounds/333987/ |
| `assets/audio/ambient/campfire.ogg` | `fireplace.ogg` | Fireplace | ezwa | **Public Domain** | 否 | https://soundbible.com/1543-Fireplace.html |
| `assets/audio/ambient/rain.ogg` | `rain.ogg` | Rain | alex36917（edit: Porrumentzio） | **CC BY** | **是** | https://freesound.org/people/alex36917/sounds/524605/ |
| `assets/audio/ambient/birds.ogg` | `birds.ogg` | Birds | kvgarlic（edit: Porrumentzio） | **CC0** | 否 | https://freesound.org/people/kvgarlic/sounds/156826/ |
| `assets/audio/ambient/snowwind.ogg` | `storm.ogg` | Storm（风雪近似） | Digifish music（edit: Porrumentzio） | **CC BY** | **是** | https://freesound.org/people/digifishmusic/sounds/41739/ |
| `assets/audio/ambient/crickets.ogg` | `summer-night.ogg` | Summer night（夜虫） | Lisa Redfern | **Public Domain** | 否 | https://soundbible.com/2083-Crickets-Chirping-At-Night.html |

---

## 来源二：Moodist（缺口声部 + 铃音）

- 仓库：https://github.com/remvze/moodist
- 许可：项目 **MIT**；README 声明部分音频来自第三方，许可为 **Pixabay Content License** 或 **CC0**（均可商用）。**Moodist 未提供逐文件归属**。
- 原始目录：`public/sounds/`

| 本地文件 | 原始文件 | 用途 | 许可证 | 需署名 | 来源 |
|---|---|---|---|---|---|
| `assets/audio/ambient/footsteps.ogg` | `nature/walk-on-gravel.mp3` | 碎石脚步 | Pixabay / CC0（项目声明） | 否 | https://github.com/remvze/moodist/blob/main/public/sounds/nature/walk-on-gravel.mp3 |
| `assets/audio/ambient/leaves.ogg` | `nature/wind-in-trees.mp3` | 树叶沙沙 | Pixabay / CC0（项目声明） | 否 | https://github.com/remvze/moodist/blob/main/public/sounds/nature/wind-in-trees.mp3 |
| `assets/audio/chimes/milestone.ogg` | `things/wind-chimes.mp3` | 里程碑铃音 | Pixabay / CC0（项目声明） | 否 | https://github.com/remvze/moodist/blob/main/public/sounds/things/wind-chimes.mp3 |
| `assets/audio/chimes/completion.ogg` | `things/singing-bowl.mp3` | 结算铃音 | Pixabay / CC0（项目声明） | 否 | https://github.com/remvze/moodist/blob/main/public/sounds/things/singing-bowl.mp3 |

> ⚠️ Moodist 素材为**项目级许可声明**，非逐文件归属。上线前建议：①保留本记录与 Moodist 许可页快照；②如需更严格的逐条可查，后续可将这 4 个替换为 freesound CC0 单条素材。

---

## 修改说明

- **已处理（2026-12-01）**：全部 11 个音频文件（9 个环境音 + 2 个铃音）统一转码为 **OGG Vorbis（q5）**，并做响度归一 **`loudnorm I=-23 LUFS, TP=-2, LRA=11`**。工具：`ffmpeg-static`（安装在临时目录 `.audio-tools/`，未进入项目依赖）。
- 处理后已替换为 `assets/audio/ambient/*.ogg`、`assets/audio/chimes/*.ogg`；原始文件备份在临时目录。
- 待办：
  1. **首尾 crossfade 做无缝循环并试听接缝**（Blanket 源本已循环化；Moodist 源需试听确认）；
  2. 去首尾静音（如需要）。

---

## App 内署名要求

- **CC BY — Rain**：作者 alex36917，编辑 Porrumentzio，来源 freesound；需在「设置 → 关于 → 素材致谢」展示。
- **CC BY — Storm（snowwind）**：作者 Digifish music，编辑 Porrumentzio，来源 freesound；同上需署名。
- **Blanket**：建议整体致谢项目（含编辑者 Porrumentzio）。
- Moodist（CC0/Pixabay）与其余 CC0/PD 素材无强制署名要求，建议一并列出以示尊重。