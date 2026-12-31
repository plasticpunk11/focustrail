# ADR-0014：开发期 Flutter Web 预览用 iframe 嵌入参考地球

- 状态：已接受
- 日期：2026-12-31
- 决策者：FocusTrail 架构组
- 相关文档：[architecture.md](../architecture.md) §3、[explore/globe/README.md](../../focustrail_flutter/lib/features/explore/globe/README.md)、[tools/globe-webview/README.md](../../tools/globe-webview/README.md)、[ADR-0004](0004-trailmap-native-only.md)

## 背景

探索页地球的视觉真源是参考 React 项目（`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`，Three.js 实现），Flutter 原生 `flutter_scene` 地球是按它移植的产品实现。原生地球在 Flutter Web 预览里存在性能/观感差距（已知壳层 DPR1 稳态 ~33 ms p95、自适应质量可能降到 low 档甚至退化 2D），调 UI/交互时难以在 Web 预览里看到接近参考的真实观感；而手机端/正式包仍以 Flutter 原生实现为准。后续上线网页版会用 React 重做，本期不做。

## 决策

1. 仅 **Flutter Web debug 构建**（`kIsWeb && kDebugMode`，`--dart-define=EXPLORE_GLOBE_WEBVIEW` 默认 `true`）在探索页用 `GlobeWebView`（`HtmlElementView` + `<iframe>`）替换 `GlobeSceneEngineView`；移动端、release/profile、测试恒走原生地球。
2. iframe 内容从参考项目抽取地球子集，vendored 到 `tools/globe-webview/`（`src/globe/*`、`GlobeViewport.tsx`、`DestinationPinCard.tsx`、`DestinationArtwork.tsx`），新增 embed 入口：默认 `mood=cinematic`、`style=ne2`、`lighting=fusion`、极光/云/行星带/国界开启，隐藏参考项目自带的标签/Pin 卡与整页 UI。构建产物写到 `focustrail_flutter/web/globe_webview/`（gitignore），由 `node tool/web_preview.mjs` 在预览前自动构建，也可 `--dart-define=EXPLORE_GLOBE_WEBVIEW_URL=...` 指向 Vite dev server。
3. 壳层状态机不另起一套：iframe 自己处理拖拽/缩放/自动旋转/双击，通过 JSON `postMessage` 回传 `ready` / `pose`（~30 Hz）/ `preload2d` / `enter2d` / `userInteract`；壳层同步 `GlobeController` 位姿，继续用 Flutter 的 `GlobeLabelLayer`、`_GlobePinLayer`、复位按钮与 2D `TrailMap` 交接。Flutter 侧通过 `pause` / `autoRotate` / `reset` / `restore` 命令驱动 iframe。
4. 回退：iframe 10 s 未 `ready` 或报错时，壳层自动切回原生 `GlobeSceneEngineView`；WebView 预览启用时跳过原生环境探测（软件渲染/无 WebGL2 退化），避免预览被误判直接落到 2D。
5. 该预览不属于 ADR-0004 的「地图统一原生 TrailMap」范围：不是产品地图栈、不进入发布包逻辑，也不代表上线网页版方案；后续 React Web 版另行实施时移除即可。

## 替代方案

| 方案 | 优点 | 缺点 | 为什么没选 |
|---|---|---|---|
| 整页 iframe 嵌参考 App | 零改动 | 自带底部 Dock、标题、右侧工具、目的地卡与 2D 地图，与探索页 UI 冲突 | 只想要地球本体，覆盖层仍用 Flutter |
| 直接 iframe 参考项目 dev server | 无需 vendoring | 依赖本机绝对路径与额外进程，参考项目改 embed 会污染上游 | vendored 子集 + 预构建更稳定，仍可用 URL override 调试 |
| 本期就做 React 上线网页版 | 一步到位 | 超出本期范围 | 用户明确暂不考虑 |
| 继续只用 Flutter 原生地球做 Web 预览 | 单一实现 | Web 预览性能/观感与参考有差距，预览保真度不足 | 开发期预览优先保真 |

## 后果

- 正面：`flutter run -d chrome` 预览里探索页地球直接呈现参考级观感；Flutter 标签/Pin/2D 交接仍可走查；调试参考地球可直接 `npm run dev` + `--dart-define=EXPLORE_GLOBE_WEBVIEW_URL=http://127.0.0.1:3110/`。
- 负面/代价：`tools/globe-webview/` 是参考源码的 vendored 子集，参考项目更新后需手动同步（差异记录在 `tools/globe-webview/README.md`）；iframe 位姿回传约 30 Hz，Flutter 覆盖层有轻微跟随延迟；预览依赖 `tools/globe-webview/node_modules` 与一次 Vite 构建。
- 验证方式：`flutter test test/features/explore/globe_webview_test.dart`；`node tool/web_preview.mjs` + Chrome 走查探索页（拖拽/缩放/进入 2D/缩回 3D/复位）；`EXPLORE_GLOBE_WEBVIEW=false` 对照原生地球。

## 状态变更记录

| 日期 | 变更 | 说明 |
|---|---|---|
| 2026-12-31 | 创建并落地 | 探索页地球 WebView 预览（debug web only）+ 参考地球 vendored embed |
