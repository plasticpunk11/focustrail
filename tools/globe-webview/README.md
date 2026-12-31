# tools/globe-webview — 探索页地球 WebView 预览包（仅开发期）

> 从参考项目 `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（AI Studio React + Three.js 原型）抽取的**地球子集**，用于 Flutter Web debug 预览时以 iframe 承载探索页 3D 地球。
> 不是产品实现、不进入发布包逻辑；产品真源仍是 `focustrail_flutter/lib/features/explore/globe/` 的原生 `flutter_scene` 地球。决策见 [ADR-0014](../../docs/decisions/0014-dev-web-preview-globe-webview.md)。

## 来源与差异

- 复制自参考项目（2026-12-31）：
  - `src/globe/*`（`shaders.ts`、`styles.ts`、`textureBuilder.ts`、`tileLayer.ts`、`vectorBorders.ts`、`vectorTileCanvas.ts`、`markers.ts`、`realMaps.ts`、`mapPalette.ts`、`geoData.ts`、`destinations.ts`）
  - `src/components/GlobeViewport.tsx`、`DestinationPinCard.tsx`、`DestinationArtwork.tsx`
  - `src/index.css`
- 相对参考项目的改动：
  - `GlobeViewport.tsx` 新增 `showOverlays?: boolean`（默认 true；embed 传 false，隐藏参考自带语义标签与 Polaroid Pin 卡，由 Flutter 覆盖层接管）；
  - `ViewPose` 抽到本地 `src/components/viewPose.ts`（不再依赖 `Map2DViewport.tsx` 与 MapLibre 运行时）；
  - 位姿回调节流 `120ms → 33ms`，方便 Flutter 标签/Pin 跟手；
  - `src/embed.tsx` + `index.html` 为新增 embed 入口：固定默认观感（`ne2` / `cinematic` / `fusion` / 极光/云/行星带/国界开），通过 `postMessage` 与 Flutter 壳层通信；不渲染参考 App 的标题、Dock、右侧工具与 2D 地图；
  - embed 在首次 `restore` 前不回传 `pose`（1.5s 兜底），避免参考默认距离 3.68 抢在 Flutter 视口适配位姿之前触发自动旋转暂停/2D 预热。
- 未复制参考项目的 `src/assets/images` 与 `public/assets`（embed 不渲染参考 Pin 卡，不加载这些图片）。

## 与 Flutter 的消息协议

协议真源：`focustrail_flutter/lib/features/explore/globe/globe_webview_protocol.dart`；消息统一为 JSON 字符串，`source = 'focustrail-globe-webview'`。

- iframe → Flutter：`ready`、`pose {lat, lon, zoomMl}`、`preload2d {lat, lon, zoomMl}`、`enter2d {lat, lon, zoomMl}`、`userInteract`、`error {message}`。
- Flutter → iframe：`pause {paused}`、`autoRotate {value}`、`reset {lat, lon, zoomMl}`（平滑飞回，目标距离按当前视口换算）、`restore {lat, lon, zoomMl}`（立即对齐位姿）。

## 构建与调试

```bash
cd tools/globe-webview
npm install
npm run build          # 输出到 focustrail_flutter/web/globe_webview/（已 gitignore）
npm run dev            # 可选：Vite dev server http://127.0.0.1:3110/
```

- 推荐从 `focustrail_flutter/` 执行 `node tool/web_preview.mjs`：自动在需要时安装依赖并构建本包，再启动 `flutter run -d chrome`。
- 用 dev server 调试 embed 时，Flutter 侧加 `--dart-define=EXPLORE_GLOBE_WEBVIEW_URL=http://127.0.0.1:3110/`。
- 关闭预览回原生地球：`--dart-define=EXPLORE_GLOBE_WEBVIEW=false`。

## 注意

- embed 仍会联网加载参考地球的远程纹理（`cdn.jsdelivr.net/npm/three-globe/example/img`）与 Natural Earth / Esri 瓦片；断网时原生贴图仍可渲染，但细节会降级。
- 本目录依赖 Node 20.19+（Vite 8）；`npm run typecheck` 可做 TypeScript 检查（不参与构建门禁）。
- 参考项目更新后需要手动同步本目录；同步时保留上述改动（`showOverlays`、`viewPose`、位姿节流）。
