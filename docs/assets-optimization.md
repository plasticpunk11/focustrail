# 资产体积优化记录（B11e）

> 测量日期：2026-12-26。基线命令：`du -sb focustrail_flutter/assets`、`du -sb build/web`。

## 改动

| 资产 | 处理 | 说明 |
|---|---|---|
| `assets/audio/ambient/*.ogg`（9 个） | `ffmpeg -ar 44100 -c:a libvorbis -q:a 2` 重编码 | 原文件 192 kHz / ~170–215 kbps；环境循环音 44.1 kHz q2 足够，时长不变 |
| `assets/audio/chimes/*.ogg`（2 个） | `ffmpeg -ar 44100 -c:a libvorbis -q:a 3` 重编码 | 提示音保留更高码率 |
| `assets/images/*.jpg`（路线封面 / 照片） | Pillow `quality=82, optimize=True, progressive=True` 重压缩 | 保持原分辨率；不参与 golden |
| `assets/journal/fonts/NotoSerifSC.ttf`（25.1 MB） | **不裁剪** | 手账画布/导出需覆盖用户任意输入（含生僻字）；pubspec 已注明仅全量 |
| 字体子集（`assets/fonts/*-Subset.ttf`） | 不改 | 已按语言子集化并参与 locale golden |
| `assets/fonts/AlloVariable.ttf`（B4） | 完整 `AlloVariable.ttf` 2,461,008 B → 固定 `ROND=50`（Friendly，与 B3 样张一致）+ 子集 651,940 B（437 码位，保留 `wght` / `opsz` 轴） | OFL 1.1（`OFL-Allo.txt`）；覆盖 Latin / Latin-1 / Latin Extended-A/B、常用标点 / 货币 / 数学 / 几何符号；CJK 走 Noto Sans 链；Plus Jakarta Sans（176 KB）保留为 G2 前一键回退 |

## 前后体积

| 项 | 前（bytes） | 后（bytes） | 变化 |
|---|---:|---:|---:|
| `assets/` 总计 | 99,808,258 | 81,653,907 | −18.2% |
| `assets/audio` | 18,190,312 | 9,420,896 | −48.2% |
| `assets/images` | 24,940,118 | 15,555,183 | −37.6% |
| `flutter build web --release` 产物（`build/web`） | — | 132,062,232 | 记录基线 |

## 验证

- `flutter test --no-pub -j 1 test/golden/visual_baseline_test.dart test/golden/schedule_golden_test.dart test/golden/locale_golden_test.dart test/golden/globe_transition_golden_test.dart test/features/journal/passport_golden_test.dart`：全部通过（字体/贴纸/地图视觉未变）。
- `flutter build web --release`：通过，产物 132,062,232 bytes。
- 未改动的后续候选：`assets/globe/*` 纹理转 WebP/KTX2、`assets/journal/stickers` 贴纸压缩、`NotoSerifSC` 按 Unicode 区段拆包按需加载（需评估导出与生僻字覆盖）。
- 字体候选（B3 v4/v5，G1 已确认迁移，**B4 已落地**）：UI 拉丁 + 数字 / 计时 Allo（OFL 1.1；样张 `design-demo/assets/fonts/AlloVariableFriendly.woff2` 376 KB；完整 `AlloVariable.ttf` 2.4 MB）。数字 / 计时统一 Allo 700/800 + tabular 后，产品 UI 不再依赖 JetBrains Mono（仅工作台技术元信息保留）。B4 产出 `assets/fonts/AlloVariable.ttf` 651,940 B（2,461,008 B → 651,940 B，−73.5%；ROND=50 固定 + 437 码位子集），`OFL-Allo.txt` 随包；`pubspec.yaml` 同时保留 Plus Jakarta Sans（`AppFonts.legacySans`，改 `AppFonts.sans` 一键回退，G2 后清理）。
