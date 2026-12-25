# 地球资产清单（globe-assets）

> 基线：`1a341fa`（2026-12-25）；B11a 整理。真源目录：`focustrail_flutter/assets/globe/`（约 5.4 MB）。
> 来源与逐文件署名见 [../focustrail_flutter/assets/globe/ATTRIBUTION.md](../focustrail_flutter/assets/globe/ATTRIBUTION.md)；烘焙脚本见 [../tools/README.md](../tools/README.md) §3。

## 1. 资产清单

| 文件 | 用途 | 来源 / 生成 | 许可 |
|---|---|---|---|
| `earth_day_4k.webp` / `earth_day_2k.webp` | 地球昼面纹理（高/中档） | Natural Earth II Shaded Relief（z4 瓦片拼接重投影） | CC0（Natural Earth） |
| `earth_night_4k.jpg` / `earth_night_2k.jpg` | 夜面灯光纹理 | NASA Black Marble（经 three-globe 示例包分发） | NASA 公共领域 |
| `earth_dark_2k.jpg` | 暗色底图 | NASA Dark Earth（经 three-globe 示例包分发） | NASA 公共领域 |
| `earth_normal_2k.png` | 法线/地形 | 由 NASA `earth-topology.png` 离线计算 | NASA 公共领域 |
| `earth_data_2k.png` | 数据贴图（水陆/地形） | 由 NASA `earth-topology.png` + `earth-water.png` 离线计算 | NASA 公共领域 |
| `cloud_2k.png` | 云层 | 本项目离线烘焙（`tools/bake_globe_cloud.py`） | 本项目自有 |
| `noise_1k.png` | 噪声 | 本项目离线烘焙 | 本项目自有 |
| `starfield.json` | 星场（4200 星） | 本项目离线烘焙（`tools/bake_globe_starfield.py`） | 本项目自有 |
| `star_atlas.png` / `star_atlas.json` | 星点图集 | 本项目离线烘焙（`focustrail_flutter/tools/bake_globe_stars.py`） | 本项目自有 |
| `borders_ne50m.bin` | 国界/海岸线球面折线 | Natural Earth 1:50m（`tools/bake_globe_borders.py`） | Natural Earth 公有领域；world-atlas（ISC） |
| `cinematic_tokens.json` | 电影感渲染参数（视觉真源导出） | `tools/export_cinematic_globe.mjs` | 本项目自有 |

## 2. 纹理分档与内存

- 高/中/低档位按设备选择（见 `lib/features/explore/globe/` 与 `docs/architecture.md`）；审计实测 high ≈ 105 MiB / medium ≈ 33 MiB / low ≈ 10 MiB。
- 4K 纹理仅高档加载；中低档使用 2K 版本。

## 3. 烘焙与校验

```bash
# 资产烘焙（按需，一次性；产物写 focustrail_flutter/assets/globe/）
python tools/bake_globe_assets.py
python tools/bake_globe_borders.py
python tools/bake_globe_cloud.py
python tools/bake_globe_starfield.py
node tools/export_cinematic_globe.mjs
```

- 原始下载 URL 与 SHA-256 校验记录见 `assets/globe/ATTRIBUTION.md`。
- 对拍基线帧在 `docs/globe-baseline/`（约 75 MB，暂不迁 LFS；后续基线请压缩/归档）。
- 视觉规范见 [explore-globe-style-spec.md](explore-globe-style-spec.md)；样式 parity 见 [globe-baseline/a7/style-parity.md](globe-baseline/a7/style-parity.md)。

## 4. 变更规则

1. 新增/替换地球资产：先更新 `assets/globe/ATTRIBUTION.md`（来源、许可、SHA-256），再更新本清单与 `THIRD_PARTY_NOTICES.md` §6。
2. 不引入许可不明或需额外署名的素材；CC BY 素材必须保留署名。
3. 改纹理分辨率/格式后跑 `flutter test --tags golden` 与地球相关测试（`test/features/explore`、`test/shared/map`）。
