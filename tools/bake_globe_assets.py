#!/usr/bin/env python3
"""B1a 离线地球资产烘焙：NASA 纹理 + NE2 z4 全瓦片拼接 + SRTM 法线/dataMap + 云/噪声/星场。

用法：
    python tools/bake_globe_assets.py [--proxy http://127.0.0.1:7897]

缓存原始下载到 .temp/globe_src/（不入库），产物写入 focustrail_flutter/assets/globe/。

注意：云层与星场的**权威产物**分别由 `tools/bake_globe_cloud.py` 与
`tools/bake_globe_starfield.py` 生成（B2/B3 已按参考重烘并调优）。本脚本第 5、6 段
仍是 B1a 旧实现，复跑会覆盖调优后的 `cloud_2k.png` / `starfield.json`（后者字段
也少于当前 7 字段格式），除非确认要回到 B1a 资产，否则不要整脚本复跑。
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / ".temp" / "globe_src"
OUT = REPO / "focustrail_flutter" / "assets" / "globe"
NASA_CDN = "https://cdn.jsdelivr.net/npm/three-globe/example/img"
NE2_TPL = "https://klokantech.github.io/naturalearthtiles/tiles/natural_earth_2_shaded_relief.raster/4/{x}/{y}.png"

NASA_FILES = {
    "earth-night.jpg": f"{NASA_CDN}/earth-night.jpg",
    "earth-topology.png": f"{NASA_CDN}/earth-topology.png",
    "earth-dark.jpg": f"{NASA_CDN}/earth-dark.jpg",
    "earth-water.png": f"{NASA_CDN}/earth-water.png",
}


def make_opener(proxy: str):
    handler = urllib.request.ProxyHandler({"http": proxy, "https": proxy})
    return urllib.request.build_opener(handler)


def fetch(url: str, dest: Path, opener) -> Path:
    if dest.exists() and dest.stat().st_size > 1024:
        return dest
    dest.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "FocusTrail-GlobeBaker/1.0"})
    with opener.open(req, timeout=60) as resp:
        data = resp.read()
    dest.write_bytes(data)
    return dest


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def periodic_noise(w: int, h: int, base_lon: int, base_lat: int, seed: int) -> np.ndarray:
    """经度严格周期、纬度平滑的多频正弦噪声（无需外部噪声库，确定性可复现）。"""
    rng = np.random.default_rng(seed)
    u = np.linspace(0, 1, w, endpoint=False, dtype=np.float32)[None, :]
    v = np.linspace(0, 1, h, endpoint=False, dtype=np.float32)[:, None]
    acc = np.zeros((h, w), dtype=np.float32)
    amp = 1.0
    norm = 0.0
    for octave in range(4):
        kx = base_lon * (2 ** octave)
        ky = base_lat * (2 ** octave)
        for _ in range(3):
            fx = int(rng.integers(1, kx + 1))
            fy = int(rng.integers(1, ky + 1))
            phase = float(rng.uniform(0, 2 * math.pi))
            acc += amp * np.sin(2 * math.pi * (fx * u + fy * v) + phase)
            norm += amp
        amp *= 0.52
    # 极点经线收敛：振幅随 |lat|→90° 衰减到 0，避免等距柱状极区放射状条纹
    pole_fade = np.sin(np.pi * v) ** 0.55
    return (acc / norm) * pole_fade * 0.5 + 0.5


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--proxy", default="http://127.0.0.1:7897")
    args = ap.parse_args()
    opener = make_opener(args.proxy)
    CACHE.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    manifests: list[dict] = []

    # 1. NASA 4 张原始纹理
    for name, url in NASA_FILES.items():
        p = fetch(url, CACHE / name, opener)
        manifests.append({"file": name, "url": url, "sha256": sha256(p), "bytes": p.stat().st_size})
        print(f"[nasa] {name} {p.stat().st_size} bytes", flush=True)

    # 2. NE2 z4 全 256 张 Mercator 瓦片拼 4096x4096，再重投影为等距柱状 4096x2048
    tiles_dir = CACHE / "ne2_z4"
    tiles_dir.mkdir(parents=True, exist_ok=True)
    tasks = [(x, y) for y in range(16) for x in range(16)]
    with ThreadPoolExecutor(max_workers=12) as pool:
        futs = {
            pool.submit(fetch, NE2_TPL.format(x=x, y=y), tiles_dir / f"{x}_{y}.png", opener): (x, y)
            for x, y in tasks
        }
        for fut in as_completed(futs):
            x, y = futs[fut]
            fut.result()
    tile0 = Image.open(tiles_dir / "0_0.png")
    tile_size = tile0.width  # klokantech NE2 瓦片为 512x512（@2x）
    merc = Image.new("RGB", (16 * tile_size, 16 * tile_size))
    for y in range(16):
        for x in range(16):
            tile = Image.open(tiles_dir / f"{x}_{y}.png").convert("RGB")
            merc.paste(tile, (x * tile_size, y * tile_size))
    # Mercator y ∈ [0,1] → lat ∈ [+85.0511°, -85.0511°]，等距柱状 v = (90 - lat)/180
    merc_arr = np.asarray(merc, dtype=np.uint8)
    mh = merc_arr.shape[0]
    v_eq = (np.arange(2048, dtype=np.float32) + 0.5) / 2048.0
    lat_rad = (0.5 - v_eq) * math.pi
    merc_y = (0.5 - np.log(np.tan(math.pi / 4.0 + np.clip(lat_rad, -1.484, 1.484) / 2.0)) / (2.0 * math.pi)) * mh - 0.5
    yi = np.clip(np.floor(merc_y).astype(np.int32), 0, mh - 2)
    wy = np.clip((merc_y - yi)[:, None, None], 0.0, 1.0)
    top = merc_arr[yi]
    bot = merc_arr[yi + 1]
    eq = np.clip(top * (1.0 - wy) + bot * wy, 0, 255).astype(np.uint8)
    # 极区（|lat|>65°）沿经度做渐进平滑，消除 Mercator→Equirect 重投影的径向拉伸条纹
    lat_deg = 90.0 - (np.arange(2048, dtype=np.float32) + 0.5) / 2048.0 * 180.0
    polar_w = np.clip((np.abs(lat_deg) - 65.0) / 20.0, 0.0, 1.0)[:, None, None] * 0.72
    for step in (2, 4, 8, 16, 32):
        smooth = (np.roll(eq, step, axis=1).astype(np.float32) +
                  np.roll(eq, -step, axis=1).astype(np.float32)) * 0.5
        eq = np.clip(eq * (1.0 - polar_w) + smooth * polar_w, 0, 255).astype(np.uint8)
    day4 = Image.fromarray(eq, "RGB")
    # 拼接宽度为 16×512=8192；按 4K 资产约定重采样到 4096×2048，
    # 否则单张 RGBA8 含 mipmap 会达 85.3 MiB，超出 §2.3 的高端预算。
    day4 = day4.resize((4096, 2048), Image.Resampling.LANCZOS)
    day4.save(OUT / "earth_day_4k.webp", "WEBP", quality=90, method=4)
    day4.resize((2048, 1024), Image.Resampling.LANCZOS).save(
        OUT / "earth_day_2k.webp", "WEBP", quality=88, method=4
    )
    manifests.append({"file": "earth_day_4k.webp", "url": NE2_TPL.format(x="{x}", y="{y}") + " z4 16x16 Mercator→Equirect", "sha256": sha256(OUT / "earth_day_4k.webp"), "bytes": (OUT / "earth_day_4k.webp").stat().st_size})
    print(f"[ne2] stitched {16 * tile_size}x{16 * tile_size} from 256 z4 tiles → equirect 4096x2048", flush=True)

    # 3. 夜灯
    night4 = Image.open(CACHE / "earth-night.jpg").convert("RGB")
    if night4.size != (4096, 2048):
        night4 = night4.resize((4096, 2048), Image.Resampling.LANCZOS)
    night4.save(OUT / "earth_night_4k.jpg", "JPEG", quality=88, optimize=True)
    night4.resize((2048, 1024), Image.Resampling.LANCZOS).save(
        OUT / "earth_night_2k.jpg", "JPEG", quality=86, optimize=True
    )

    # 4. 由 NASA topology + water mask 计算 SRTM 法线与 dataMap
    topo = np.asarray(Image.open(CACHE / "earth-topology.png").convert("L").resize((2048, 1024), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
    water = Image.open(CACHE / "earth-water.png").convert("L").resize((2048, 1024), Image.Resampling.LANCZOS)
    land = np.asarray(water, dtype=np.float32) / 255.0
    # earth-water.png 中海洋为白/黑需按参考 realMaps.ts 逻辑核对：THREE 中 water>0.5 判为海
    land = 1.0 - np.clip((land - 0.35) / 0.30, 0.0, 1.0)

    # 与参考 realMaps.ts:77-119 逐项对齐
    is_land = (land > 0.5).astype(np.float32)
    lat = np.linspace(90.0, -90.0, 1024, dtype=np.float32)[:, None]
    cos_scale = np.maximum(np.cos(np.deg2rad(lat)), 0.28)
    h_l = np.roll(topo, 1, axis=1)
    h_r = np.roll(topo, -1, axis=1)
    h_u = np.roll(topo, 1, axis=0)
    h_d = np.roll(topo, -1, axis=0)
    strength = is_land * 8.8 + (1.0 - is_land) * 0.8
    nx = -(h_r - h_l) * strength / cos_scale
    ny = (h_d - h_u) * strength
    nz = np.ones_like(topo)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    normal = np.stack([(nx * inv) * 0.5 + 0.5, (ny * inv) * 0.5 + 0.5, (nz * inv) * 0.5 + 0.5], axis=-1)
    Image.fromarray((np.clip(normal, 0, 1) * 255).astype(np.uint8), "RGB").save(OUT / "earth_normal_2k.png", optimize=True)

    rough = is_land * np.where(topo > 0.65, 0.64, 0.88) + (1.0 - is_land) * 0.28
    data = np.stack([rough, is_land, topo], axis=-1)
    Image.fromarray((np.clip(data, 0, 1) * 255).astype(np.uint8), "RGB").save(OUT / "earth_data_2k.png", optimize=True)
    Image.open(CACHE / "earth-dark.jpg").convert("RGB").resize((2048, 1024), Image.Resampling.LANCZOS).save(
        OUT / "earth_dark_2k.jpg", "JPEG", quality=85, optimize=True
    )
    print("[srtm] normal_2k + data_2k + dark_2k", flush=True)

    # 5. 云 RGBA 2K（经纬周期无缝）+ 通用噪声 1K
    cloud_density = np.clip(periodic_noise(2048, 1024, 6, 4, 20261223) * 0.68 + periodic_noise(2048, 1024, 24, 12, 77) * 0.32, 0, 1)
    band = 0.72 + 0.28 * np.cos(np.deg2rad(np.linspace(-180, 180, 1024, dtype=np.float32)[:, None] * 2.0))
    cloud_alpha = np.clip((cloud_density * band - 0.48) * 2.15, 0, 1) ** 1.15
    cloud_rgba = np.zeros((1024, 2048, 4), dtype=np.uint8)
    cloud_rgba[..., 0] = 255
    cloud_rgba[..., 1] = 253
    cloud_rgba[..., 2] = 249
    cloud_rgba[..., 3] = (cloud_alpha * 255).astype(np.uint8)
    Image.fromarray(cloud_rgba, "RGBA").save(OUT / "cloud_2k.png", optimize=True)

    noise_rgba = np.zeros((1024, 1024, 4), dtype=np.uint8)
    for ch, (bl, ba, sd) in enumerate([(4, 3, 11), (16, 12, 29), (2, 2, 43), (32, 24, 57)]):
        noise_rgba[..., ch] = (periodic_noise(1024, 1024, bl, ba, sd) * 255).astype(np.uint8)
    Image.fromarray(noise_rgba, "RGBA").save(OUT / "noise_1k.png", optimize=True)
    print("[proc] cloud_2k + noise_1k", flush=True)

    # 6. 4200 星场固定种子 88123
    s = 88123
    def rand():
        nonlocal s
        s = (s * 16807) % 2147483647
        return (s - 1) / 2147483646
    stars = []
    for i in range(4200):
        gal = i < int(4200 * 0.44)
        z = rand() * 2 - 1
        a = rand() * 2 * math.pi
        r = math.sqrt(max(0.0, 1 - z * z))
        x, y = r * math.cos(a), r * math.sin(a)
        if gal:
            # 银道面聚集（倾角约 62°）
            tilt = math.radians(62)
            y2 = y * math.cos(tilt) - z * math.sin(tilt)
            z2 = y * math.sin(tilt) + z * math.cos(tilt)
            y2 *= 0.24
            n = math.sqrt(x * x + y2 * y2 + z2 * z2)
            x, y, z = x / n, y2 / n, z2 / n
        mag = rand() ** 2.6
        temp = rand()
        stars.append([round(x, 5), round(y, 5), round(z, 5), round(mag, 4), round(temp, 4), 1 if i < 65 else 0])
    (OUT / "starfield.json").write_text(json.dumps({"count": 4200, "seed": 88123, "stars": stars}, separators=(",", ":")), encoding="utf-8")

    # 7. 署名与校验清单
    lines = [
        "# 地球资产来源与署名",
        "",
        "| 资产 | 来源 | 许可 / 署名 |",
        "|---|---|---|",
        "| `earth_day_4k.webp` / `earth_day_2k.webp` | Natural Earth II Shaded Relief（klokantech/naturalearthtiles，z4 16×16 共 256 张 512×512 瓦片拼接后重投影为 4096×2048） | CC0 公有领域；Natural Earth |",
        "| `earth_night_4k.jpg` / `earth_night_2k.jpg` | NASA Black Marble（经 three-globe 示例包 `earth-night.jpg` 分发） | NASA 公共领域（原始 credits 待 B5 逐张复核） |",
        "| `earth_normal_2k.png` / `earth_data_2k.png` | 由 NASA `earth-topology.png`（ETOPO/SRTM）与 `earth-water.png` 离线计算 | NASA 公共领域（原始 credits 待 B5 逐张复核） |",
        "| `earth_dark_2k.jpg` | NASA Dark Earth（经 three-globe 示例包 `earth-dark.jpg` 分发） | NASA 公共领域（原始 credits 待 B5 逐张复核） |",
        "| `cloud_2k.png` / `noise_1k.png` / `starfield.json` | 本项目离线程序烘焙（固定种子） | 本项目自有 |",
        "",
        "## 原始下载校验（SHA-256）",
        "",
        "| 文件 | URL | SHA-256 |",
        "|---|---|---|",
    ]
    for m in manifests:
        lines.append(f"| `{m['file']}` | `{m['url']}` | `{m['sha256']}` |")
    (OUT / "ATTRIBUTION.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[done] {len(list(OUT.iterdir()))} files in {OUT}", flush=True)


if __name__ == "__main__":
    main()
