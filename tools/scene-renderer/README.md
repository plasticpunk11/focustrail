# scene-renderer（占位子项目）

> 状态：**占位**（B10c 整理）。目前只有 `package.json` / `package-lock.json` 与依赖声明（`pngjs`、`puppeteer-core`），没有渲染源码；`npm test` 只跑占位元数据测试（`node --test placeholder.test.mjs`），避免误报失败。

- 用途：预留的离线场景/贴图渲染工具目录（生成产物写 `tools/scene-renderer/out/`，已 gitignore）。
- 现状：无入口文件、无调用方；不参与任何 CI 门禁。
- 后续：真正落地时补 `index.js`、测试与 `tools/README.md` 登记；不需要时可直接删除本目录。
