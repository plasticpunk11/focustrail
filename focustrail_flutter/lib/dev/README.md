# dev — 开发/冒烟入口（不打包进生产）

> 仅用于本地验证与对拍；非 dev 文件禁止 import `lib/dev/**`（`check_layers` 规则 8）。
> 测试专用实现放 `test/support/`，不要放回 `lib/`。

## 职责

| 文件 | 职责 |
|---|---|
| `map_style_smoke_page.dart` | 地图样式冒烟页：验证 `assets/mapstyles/` 样式能被 MapLibre 原生/Web 加载，并用 `getLayerIds` 检查关键图层 |
| `web_map_smoke_main.dart` | Web 冒烟独立入口（`flutter build web -t lib/dev/web_map_smoke_main.dart`） |
| `globe_poc_main.dart` | 3D 地球 POC 对拍独立入口（`flutter run -d chrome -t lib/dev/globe_poc_main.dart`；支持 `lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/borders/labels/tier/frozen` 查询参数） |

## 非职责

- 不承载产品功能；不进入正式 App 启动链路。
- 不放测试断言/测试数据（放 `test/`）；不放业务逻辑（放 `domain/` / `shared/`）。
- 不替代 `shared/map/trail_map.dart`；冒烟页只做样式/图层验证。

## 入口与用法

```bash
cd focustrail_flutter
# Web 地图样式冒烟（独立入口）
flutter run -d chrome -t lib/dev/web_map_smoke_main.dart
# 或构建验证
flutter build web -t lib/dev/web_map_smoke_main.dart
# 3D 地球 POC 对拍（独立入口；查询参数与旧 ?globePoc=1 一致）
flutter run -d chrome -t lib/dev/globe_poc_main.dart
```

- B3 已把原 `main.dart` 的 `?globePoc=1` 对拍入口移到 `lib/dev/globe_poc_main.dart`，`main.dart` 只 import `app/`（`check_layers` 规则 13）。

## 依赖与测试

- 依赖：`core/`（主题/布局）、`maplibre_gl`、`flutter_riverpod`；不依赖 `features/`（目标）。
- 测试：无直接单测；由人工冒烟/构建验证。地图逻辑测试在 `test/shared/map/` 与 `test/features/explore/`。

## 常见改动

- 新增开发入口：放本目录，命名 `*_main.dart` / `*_page.dart`；在 README 登记命令；确认不被生产代码 import。
- 改样式冒烟：同步 `assets/mapstyles/` 与 `test/data/map_styles_test.dart`。
- 不要把临时探针/截图脚本放进 `lib/dev/`；一次性脚本放 `tools/`。
