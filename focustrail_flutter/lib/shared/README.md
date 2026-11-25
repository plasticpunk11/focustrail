# shared — 跨 feature 业务共享层

允许放业务代码，但**禁止放页面**（页面属于 `features/`）。

- `map/`：5 种 mode 的统一 `MapLibreMap` 组件、单实例生命周期、6 种样式注册、运行期图层、
  轨迹三层、专注页 hillshade / extrusion、视野内路线过滤。
- `painting/`：海拔剖面（源自 Web SVG 算法）、奇遇明信片 720×900、结算海报 720×960、
  `PictureRecorder` 离屏导出。

跨 feature 复用时从这里 import；`features/*` 之间仍然禁止互相 import。