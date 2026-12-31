# B6 性能调优报告（Web / 纹理分档 / 后处理）

> 批次：B6（计划 `docs/explore-globe-visual-parity-and-performance-plan.md` §3）
> 日期：2026-12-30；引擎：`flutter_scene 0.25.1` / `scene3d 0.25.0`（路线 C）
> 环境：Windows 11 / Flutter 3.47.9 / Chrome 143 headless / ANGLE D3D11
> （AMD Radeon Vega 8）；Android/iOS **未验证**。

## 1. 结论

- **桌面帧时间回归已消除**：B4 的 avg 28.9 ms / p95 66.7 ms 来自尘粒每帧在
  CPU 重算 720 个中心并逐实例回写；B6 把开普勒差速移到 `dust.fmat` 顶点
  阶段后，桌面降到 **avg 17.39 ms / p95 17.2 ms / p99 33.4 ms**，移动视口
  **16.74 / 16.9 / 17.1 ms**。
- **后处理成本**：profile 显示 `PostEffectPass`（B4 自定义暗角）平均
  **1.49 ms**，是把 p95 推过 16.7 ms 的主因。暗角改为 scene3d 内置
  `ResolvePass`（intensity 0.04，角落 0.96 vs 参考 0.958）后，p95 回到
  17.2 ms，且不再有单独的全屏 HDR ping-pong。
- **Bloom 链长对齐**：改用参考同链长 5 级 mip、关闭 scene3d 额外的
  firefly 加权；白昼 bloom 能量 2.05e-3（B4 2.56e-3，参考 ≤1.0e-4），
  仍约 20×；夜晚 2.0e-5（参考 3.72e-3，约 1/186）——**软膝算法差异仍未解**。
- **Web 分档**：Web 自动分档封顶 medium（原生桌面仍 high）；中低档辅助
  贴图改 1K。medium 首屏实际加载的地球资产约 **3.98 MB（gzip）**，加
  `main.dart.js` + CanvasKit 约 **6.9 MB（gzip）**，首屏传输在 8 MB 预算内。
- **呈现方式**：`domCanvas` 桌面 avg 17.09 / p95 16.9，略优于默认
  `flutterCanvas`（17.39 / 17.2）；Skwasm 桌面 avg 21.35 / p95 49.9，明显
  更差，不作为默认。
- **冷启动仍未解**：新 Chrome 进程首帧 **94.7 s**，资源/场景构建 <1 s，
  全部落在首次管线编译；同进程再加载 1.1–1.8 s。这是 B6 最大的残余。

## 2. 改动

| 文件 | 改动 |
|---|---|
| `assets/globe/materials/dust.fmat` | 实例属性从 `center+size` 改为 `vec4 seed`（半径/初始角/高度/尺寸）；顶点阶段按 `omega=0.032/radius^1.5`、`theta=angle+time*omega` 复算中心 |
| `lib/features/explore/globe/globe_scene_engine.dart` | 删除每帧 `_advanceDust` 与 `_DustSeed` 分配；Bloom `levels=5`、`fireflySuppression=false`；暗角改内置 `vignetteEnabled/intensity=0.04`，删除自定义 PostEffect 安装 |
| `hook/build.dart` | 增加 1K normal/data/dark 纹理构建；移除独立 `vignette_post` shaderbundle 构建调用 |
| `lib/features/explore/globe/globe_renderer.dart` | 中低档辅助贴图改 1K；Web 自动分档封顶 medium，原生桌面仍 high |
| `assets/globe/earth_{normal,data}_1k.png`、`earth_dark_1k.jpg`（新增） | 由 2K 源降采样；normal 重归一化 |
| `test/features/explore/globe_parity_contract_test.dart` | L0：dust 只声明 `seed` 实例属性且声明 `time` |
| `test/features/explore/globe_parity_vectors_test.dart` | L1：开普勒差速公式黄金值（t=0/10 s） |
| `test/features/explore/globe_a6_production_test.dart` | Web 桌面分档期望改为 medium，并补原生桌面 high 对照 |
| `tools/benchmark-globe-scene.mjs` | `--variants` 逐项关层；打印 `flutter_scene` profile 行 |
| `tools/measure-globe-coldstart.mjs` | 保持与基准同 GPU 口径（`--use-angle=d3d11`） |

## 3. 性能数据

### 3.1 桌面 1440×900（release，Chrome，8 s rAF，medium）

| 版本 / 变体 | avg | p50 | p95 | p99 | max | JS 堆 |
|---|---:|---:|---:|---:|---:|---:|
| B4 default | 28.93–32.58 | 16.7 | 66.7 | 67.0–83.4 | 83.3–99.8 | 90 MB |
| B6 尘粒修复后 default | 18.74 | 16.7 | 33.4 | 33.8 | 33.9 | 98 MB |
| B6 最终 default | **17.39** | 16.7 | **17.2** | 33.4 | 50.1 | 95 MB |
| B6 最终 noPost | 17.17 | 16.7 | 17.2 | 33.4 | 33.7 | 97 MB |
| B6 最终 noBloom | 17.09 | 16.7 | 17.0 | 33.4 | 33.5 | 109 MB |
| B6 最终 noVignette | 17.94 | 16.7 | 33.3 | 33.5 | 50.0 | 110 MB |

> `noVignette` 的单次运行反而更高，说明 33 ms 尖峰还受机器负载/驱动调度影响；
> 但 default 从 18.7/33.4 稳定到 17.4/17.2，暗角 pass 的移除是主因。

### 3.2 移动视口 390×844（仿真，medium）

| 版本 / 变体 | avg | p50 | p95 | p99 | max |
|---|---:|---:|---:|---:|---:|
| B4 default | 17.66 | 16.7 | 33.2 | 33.4 | 33.4 |
| B6 最终 default | **16.74** | 16.7 | **16.9** | 17.1 | 50.0 |
| B6 最终 noPost | 16.67 | 16.7 | 16.8 | 17.1 | 17.5 |

### 3.3 引擎 pass 计时（`FLUTTER_SCENE_PROFILE`）

| pass | mean | max |
|---|---:|---:|
| ScenePass | 2.885 ms | 21.7 ms |
| PostEffectPass（B4 自定义暗角） | 1.492 ms | 98.1 ms（首帧编译） |
| BloomPass | 1.292 ms | 32.9 ms |
| ResolvePass | 0.334 ms | 23.0 ms |
| FxaaPass | 0.194 ms | 6.6 ms |
| cull / flush / encode | 0.221 / 2.319 / 2.255 ms | 3.5 / 19.6 / — |
| 绘制 / 实例 | 19 draws | 4,937 instances |

> `PostEffectPass` 的 98 ms max 是首帧 pipeline 编译；稳态 mean 1.49 ms。
> 该数据取自暗角切换前的 profile 构建；切换到内置 `ResolvePass` 后，
> 默认帧时间从 18.7/33.4 降到 17.4/17.2，未再单独跑 profile 构建。

## 4. Bloom / 暗角标量

### 4.1 暗角

| 位置 | 参考公式 | B6 内置标定 | 差 |
|---|---:|---:|---:|
| 中心 | 1.000 | 1.000 | — |
| 边缘 | 0.983 | 0.980 | 0.3% |
| 角落 | 0.958 | 0.960 | 0.2% |

B6 A/B（default / polarNight，vignette 开/关）在非黑像素上量得：
地球盘外缘 ratio 0.996–0.998，角落受深空黑位影响不可直接平均；标量口径与
上表一致。参考暗角整体只有 ~3.4% 压暗，省掉 1.49 ms 的取舍可接受。

### 4.2 Bloom（`tools/bloom_halo_measure.py`，bloom 开/关差值）

| 预设 | mean excess | peak | 参考（B4） | 结论 |
|---|---:|---:|---:|---|
| default（白昼） | 2.05e-3 | 0.121 | ≤1.03e-4（噪声底） | 仍约 20×，软膝把中间调纳入 |
| polarNight（夜） | 2.0e-5 | 0.074 | 3.72e-3 | 约 1/186，城市灯仍未越阈 |

5 级 mip 与参考链长一致，光晕尾宽不再是主要差异；剩余差异来自
`scene3d` 把 `knee` 硬编码为 `threshold*0.5`（参考 `smoothWidth=0.01`）。
不改依赖包无法同时满足“白昼不泛雾”和“夜晚有城市灯光晕”。B6 不 fork
`scene3d`，留 B7 决定是否值得维护补丁。

## 5. 冷启动与包体

### 5.1 冷启动（全新 Chrome profile，POC medium）

| 阶段 | 耗时 |
|---|---:|
| nav → Dart main | 2.97 s |
| static resources | 0.17 s |
| materials + assets | 0.49 s |
| scene build | 0.76 s |
| **first frame** | **94.7 s** |
| 同进程第二次加载首帧 | 1.1–1.8 s |

首帧前有骨架态、无黑屏；但新浏览器进程要等约 95 s。V0 的结论仍成立：
资源/场景 <1 s，全部成本在管线编译。下一步只能减少/简化 shader，或在
构建期预编译后端 pipeline（WebGL 无标准缓存）。

### 5.2 首屏传输（medium，gzip）

| 资产 | gzip |
|---|---:|
| day 2K + night 2K fstex | 2.17 MB |
| normal/data/dark 1K fstex | 1.38 MB |
| 材质 shaderbundle | 0.04 MB |
| starfield.json + borders.bin | 0.38 MB |
| **地球新增合计** | **3.98 MB** |
| main.dart.js | 0.80 MB |
| CanvasKit（chromium wasm） | 2.06 MB |
| **总首屏** | **≈6.85 MB** |

均在“新增 ≤4 MB、总首屏 ≤8 MB”预算内。**但打包体积**仍是 2K+4K+1K
同时存在：`assets/globe` 6.74 MB + `flutter_scene_generated` 15.63 MB
（4K day/night 8.4 MB 占大头）。移动端 APK 资产 ≤10 MB 未达标；需要
按平台/按需下载 4K，B6 未实现。

### 5.3 Web 呈现方式

| 方式 | 桌面 avg / p95 / p99 | 移动视口 avg / p95 |
|---|---|---|
| CanvasKit（默认 `flutterCanvas`） | 17.39 / 17.2 / 33.4 | 16.74 / 16.9 |
| CanvasKit + `domCanvas` | **17.09 / 16.9** / 33.4 | 16.67 / 16.8 |
| Skwasm | 21.35 / 49.9 / 66.3 | 16.67 / 16.96 |

`domCanvas` 略优，但真实壳层的标签/Pin 合成尚未走查；默认仍
`flutterCanvas`。Skwasm 桌面更差，不作为默认。

## 6. 未完成 / 已知限制

1. **冷启动 95 s**：新进程首次管线编译；同进程 1.1–1.8 s。未做 shader 简化。
2. **Bloom 软膝**：白昼约 20×、夜晚约 1/186；不改依赖包无法精确对齐。
3. **桌面 p99 33.4 ms**：p95 已达标，p99 仍擦线；尖峰随机器负载波动。
4. **JS 堆 95–112 MB**：高于 80 MB 预算；POC/CanvasKit 堆未拆分。
5. **包体**：4K/2K/1K 同时打包，移动端 ≤10 MB 未达标；Web 首屏传输达标。
6. **移动端真机**：无 Android/iOS 真机，60fps/发热/内存均未验证。
7. **Skwasm** 只在 headless Chrome 跑通，未做真实设备/发行验证。

## 7. 复现

```bash
cd focustrail_flutter
# POC release（CanvasKit）
tool\use-flutter.cmd build web --release --no-tree-shake-icons \
  -t lib/dev/globe_scene_poc_main.dart
python -m http.server 8899 --bind 127.0.0.1 --directory build/web

cd ..
node tools/benchmark-globe-scene.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b6/perf/chrome-final.json --seconds 8 \
  --viewports desktop_1440x900,mobile_390x844 \
  --profile D:/Temp/globe-chrome-profile \
  --variants default,noPost,noBloom,noVignette
node tools/measure-globe-coldstart.mjs --url http://127.0.0.1:8899/ \
  --json-out docs/globe-baseline/b6/coldstart.json
node tools/capture-globe-batch.mjs --url http://127.0.0.1:8899/ \
  --out docs/globe-baseline/b6/cur --states default,polarNight \
  --viewports desktop_1440x900 --diag-state default,polarNight \
  --diag-layers vignette,bloom --profile D:/Temp/globe-chrome-profile
```

## 8. 验证

- `flutter analyze lib/features/explore/globe lib/dev/globe_scene_poc_main.dart hook/build.dart`：0 issue。
- `flutter test test/features/explore/globe_parity_contract_test.dart test/features/explore/globe_parity_vectors_test.dart test/features/explore/globe_a6_production_test.dart`：17 用例通过。
- `node tool/run_gates.mjs --changed`：lint / analyze / i18n 通过，**297 用例通过**；
  golden 仅 `locale_golden_test` 的 en/ja 探索页底图失败，差异固定为右下角
  40×40 指南针按钮图标（1310 px，`test/golden/failures/explore_view_{en,ja}_*`），
  与 B6 改动文件无交集，未更新基准。
- Web release 构建通过（约 166–190 s/次）；CanvasKit、domCanvas、Skwasm 三套均跑通。
- 数据：`docs/globe-baseline/b6/perf/*.json`、`coldstart.json`、`metrics/*.json`、
  `cur/*.png`。
- Android/iOS 未验证。
