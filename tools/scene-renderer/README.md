# scene-renderer（占位子项目）

> 状态：**占位**（B10c 整理）。目前只有 `package.json` / `package-lock.json` 与依赖声明（`pngjs`、`puppeteer-core`），没有源码与测试；原 `test` 脚本是占位 `exit 1`，已移除，避免误报失败。

- 用途：预留的离线场景/贴图渲染工具目录（生成产物写 `tools/scene-renderer/out/`，已 gitignore）。
- 现状：无入口文件、无调用方；不参与任何 CI 门禁。
- 后续：真正落地时补 `index.js`、测试与 `tools/README.md` 登记；不需要时可直接删除本目录。
