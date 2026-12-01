# CozyRoom 迁移阶段 0 报告

> 执行日期：2026-11-27  
> 状态：基线、门禁、素材与离线参考图已完成；Android 真机/模拟器截图因当前环境无 SDK/AVD 待补。

## 1. 回滚点 R0

- 基线 HEAD：`306a2e34afe939e2034fa580f247b9b9824ffd2d`
- 基线 stash：`stash@{0}` / `a5c19ce664859b94795147aea16e605250410d0a`
- 内容：阶段 0 开始前的全部已跟踪与未跟踪改动。
- 验证：stash 创建后已使用 `git stash apply --index` 恢复，工作区内容恢复后再继续执行。
- 未创建提交。

## 2. 工具链与 schema

- Flutter：`3.47.9`（`D:/flutter-3.47.9`）
- Dart：`3.13.7`
- Node：`v24.16.0`
- FocusTrail schema：`v2`
- 门禁命令：`node tool/run_gates.mjs --skip-builds`

## 3. 既有基线修复

阶段 0 首次门禁发现既有未提交改动无法通过 analyze，主要包括旧路径导入、缺失的 cabin sprite 文件、Material ratchet、BottomNav 测试契约和地图测试口径不一致。经用户确认后完成以下修复：

- 将旧 `app/` 导入更新到 `core/` 与 `data/providers.dart`。
- 移除三处新增 Material 依赖，改用 Framework/Lucide/AppSpinner。
- 恢复与现有测试契约一致的 BottomNav 实现。
- 修复地图端点 LOD 的 `zoom >= 5` 分支。
- 更新地图样式与导航测试到当前代码契约。
- 按用户要求删除旧 `CabinView`、专用场景画笔/布局、diorama 预览入口、旧 cabin assets、基地测试和日/夜 Golden。
- 基地 Tab 暂使用 `FeaturePlaceholder`，标题为“基地”，副标题为“CozyRoom 场景准备中”。
- 保留 `cabin_controller.dart`、base modals 和共享 Overlay，供后续 CozyRoom 复用。

## 4. 最终门禁结果

最新一轮 `--skip-builds` 全量通过：

| 门禁 | 结果 | 日志 |
|---|---|---|
| pub-get | PASS | `gates_log/2026-11-27T13-44-59-168Z-pub-get.log` |
| format-check | PASS | `gates_log/2026-11-27T13-45-04-552Z-format-check.log` |
| analyze | PASS | `gates_log/2026-11-27T13-45-10-145Z-analyze.log` |
| check-layers | PASS | `gates_log/2026-11-27T13-45-24-656Z-check-layers.log` |
| tests | PASS（201） | `gates_log/2026-11-27T13-45-28-857Z-tests.log` |
| golden | PASS（4） | `gates_log/2026-11-27T13-47-01-084Z-golden.log` |

## 5. 场景素材

- 目录：`focustrail_flutter/assets/scene/cozyroom/`
- 数量：9 张 PNG。
- 清单：`focustrail_flutter/assets/scene/cozyroom/manifest.json`
- 校验：复制前后逐文件 SHA-256 一致，全部为带 alpha 通道的 `Format32bppArgb` PNG。
- 阶段 0 未修改 `pubspec.yaml`；assets 注册留到阶段 1。

## 6. 参考图

- 目录：`docs/baselines/cozyroom-phase-0/references/`
- 清单：`docs/baselines/cozyroom-phase-0/references/manifest.json`
- 逻辑视口：`320×640`、`390×844`、`430×932`。
- 每个视口包含 `full`、`scene`、`hud` 三张图。
- 生成方式：使用 CozyRoom 源公式、默认布局、角色分层和原始 PNG 离线渲染。
- 限制：当前环境没有 Android SDK/AVD，因此这些不是设备截图；阶段 1 真机/模拟器对拍前需补采真实截图。

## 7. 源项目只读确认

- 源项目：`C:/Users/<user>/Downloads/cozyroom`
- 文件数：77。
- 完成时目录树 SHA-256：`8C889C70EE07188215136890AF7F5CC4E74A805FA8B67448196AC27B54DD2F22`
- 本次执行只读取和复制源文件，没有写入、删除或修改源项目。

## 8. 阶段 0 验收

- [x] 当前 FocusTrail 构建、测试和分层检查通过（`--skip-builds`）。
- [x] 工作区存在真实回滚点 R0。
- [x] 九张场景 assets 清单完整且校验一致。
- [x] 320 / 390 / 430dp 离线参考图完整。
- [ ] Android 真机/模拟器参考截图待环境具备后补采。
