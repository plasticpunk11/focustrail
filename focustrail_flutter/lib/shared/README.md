# shared — 跨 feature 业务共享层

允许放业务代码，但**禁止放页面**（页面属于 `features/`）。

- `map/`：5 种 mode 的统一 `MapLibreMap` 组件、单实例生命周期、6 种样式注册、运行期图层、
  轨迹三层、专注页 hillshade / extrusion、视野内路线过滤。
- `painting/`：海拔剖面（源自 Web SVG 算法）、奇遇明信片 720×900、结算海报 720×960、
  `PictureRecorder` 离屏导出。
- `overlay/`：`overlay_controller.dart`（`AppOverlay` 栈）、`overlay_motion.dart`（运动语法）、
  `overlay_presentation.dart`（呈现态 scope）。
- `notifications/`：`notification_service*.dart`（IO/Web 条件导出）与 `notification_providers.dart`。
- `l10n/`：`focus_tag_label.dart`（内置标签文案适配）。
- `social/`：`social_launcher.dart`（社交平台外跳：App/Universal Link → Web 兜底）、`social_keywords_loader.dart`（加载 `assets/data/social_keywords.json`）。

跨 feature 复用时从这里 import；`features/*` 之间仍然禁止互相 import。