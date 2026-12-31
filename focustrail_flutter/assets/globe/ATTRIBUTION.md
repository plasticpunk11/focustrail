# 地球资产来源与署名

| 资产 | 来源 | 许可 / 署名 |
|---|---|---|
| `earth_day_4k.webp` / `earth_day_2k.webp` | Natural Earth II Shaded Relief（klokantech/naturalearthtiles，z4 16×16 共 256 张 512×512 瓦片拼接后重投影为 4096×2048） | CC0 公有领域；Natural Earth |
| `earth_night_4k.jpg` / `earth_night_2k.jpg` | NASA Black Marble（经 three-globe 示例包 `earth-night.jpg` 分发） | NASA 公共领域（原始 credits 待 B5 逐张复核） |
| `earth_normal_2k.png` / `earth_data_2k.png` | 由 NASA `earth-topology.png`（ETOPO/SRTM）与 `earth-water.png` 离线计算 | NASA 公共领域（原始 credits 待 B5 逐张复核） |
| `earth_dark_2k.jpg` | NASA Dark Earth（经 three-globe 示例包 `earth-dark.jpg` 分发） | NASA 公共领域（原始 credits 待 B5 逐张复核） |
| `cloud_2k.png` / `noise_1k.png` / `starfield.json` | 本项目离线程序烘焙（固定种子） | 本项目自有 |
| `cloud_field_2k.png` | 本项目离线程序烘焙（`tools/bake_globe_cloud_field.py`：复算 `cloud.fmat` 的 `sampleClouds` / `sampleCirrus` 程序化噪声为等距柱状图，R=cumulus / G=cirrus） | 本项目自有 |
| `star_atlas.png` / `star_atlas.json` | 本项目离线程序烘焙（参考点精灵 PSF 公式；`tools/bake_globe_stars.py`） | 本项目自有 |
| `borders_ne50m.bin` | Natural Earth 1:50m 国界/海岸线（`world-atlas@2/countries-50m.json` TopoJSON 转球面折线；`tools/bake_globe_borders.py`） | Natural Earth 公有领域；world-atlas（ISC）。烘焙时 TW 并入 CN，台湾仅作海岸线，不单独描国界 |

## 原始下载校验（SHA-256）

| 文件 | URL | SHA-256 |
|---|---|---|
| `earth-night.jpg` | `https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-night.jpg` | `355ab23dd1323315b393d7b91dd2d7ee223a1cbaaba2b48dc72ba90d371ced24` |
| `earth-topology.png` | `https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-topology.png` | `839b12da2e4dd346b256cebae72e10c479a102c8980a22084c41275e4b9a0e12` |
| `earth-dark.jpg` | `https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-dark.jpg` | `8b8f3a4e258428b6e669a0799fb8b6f2db15c6240825d6a7c75963829b576994` |
| `earth-water.png` | `https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-water.png` | `3a8132db56aac4e64e7fcbf2928ee970c075ac6a96b38798d0bb8be82836a4d3` |
| `earth_day_4k.webp` | `https://klokantech.github.io/naturalearthtiles/tiles/natural_earth_2_shaded_relief.raster/4/{x}/{y}.png z4 16x16 Mercator→Equirect` | `7ea5d2c2e1755ebfd39cb6762ba92ca0e4ff2c24986b896dd69ae61030bb1320` |
