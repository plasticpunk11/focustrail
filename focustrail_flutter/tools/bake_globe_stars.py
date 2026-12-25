#!/usr/bin/env python3
"""A4 星点精灵图集烘焙：按参考点精灵 PSF 公式烘「原尺寸」精灵，运行时 1:1 贴图。

真源：参考项目 `src/globe/shaders.ts:1730-1780`（createStarfield 的 fragmentShader）
    vec2 uv = gl_PointCoord - vec2(0.5);
    float d = length(uv);
    // 普通星：glow = exp(-d*d*18.0)
    // hero 星：core = exp(-d*d*95.0)
    //          halo = exp(-d*9.5)*0.42
    //          sx = exp(-abs(uv.y)*58.0)*exp(-abs(uv.x)*4.8)
    //          sy = exp(-abs(uv.x)*58.0)*exp(-abs(uv.y)*4.8)
    //          crossSpike = (sx+sy)*0.62*uSpikeBoost   (uSpikeBoost = mood.starSpikeBoost = 0.92)
    // alpha = (core*1.25 + halo + crossSpike)         [hero]
    // alpha = glow                                    [普通星]
参考在片元里按 `gl_PointSize` 逐像素算 PSF；Flutter 没有顶点着色器 / 点精灵，
且把一张大精灵缩到 1–3px 会被双线性采样糊成方块（A4 首轮实测），故这里**按实际
像素尺寸逐个预烘**（1/2/3/4px 普通星，8/10/12/14/16px hero 星），运行时 1:1 绘制。

输出：
    focustrail_flutter/assets/globe/star_atlas.png   （横向排列 + 2px 间隔）
    focustrail_flutter/assets/globe/star_atlas.json  （每个精灵的 x/y/w/h/kind）

用法：python tools/bake_globe_stars.py
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "assets" / "globe"

SPIKE_BOOST = 0.92
GLOW_SIZES = (1, 2, 3, 4)
SPIKE_SIZES = (8, 10, 12, 14, 16)
GUTTER = 2


def _coords(size: int) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """gl_PointCoord 等价归一化坐标：像素中心 → (x+0.5)/size - 0.5。"""
    xs = (np.arange(size, dtype=np.float64) + 0.5) / size - 0.5
    ux, uy = np.meshgrid(xs, xs)
    d = np.sqrt(ux * ux + uy * uy)
    return ux, uy, d


def bake_glow(size: int) -> np.ndarray:
    _, _, d = _coords(size)
    return np.exp(-d * d * 18.0)


def bake_spike(size: int) -> np.ndarray:
    ux, uy, d = _coords(size)
    core = np.exp(-d * d * 95.0)
    halo = np.exp(-d * 9.5) * 0.42
    sx = np.exp(-np.abs(uy) * 58.0) * np.exp(-np.abs(ux) * 4.8)
    sy = np.exp(-np.abs(ux) * 58.0) * np.exp(-np.abs(uy) * 4.8)
    cross = (sx + sy) * 0.62 * SPIKE_BOOST
    return core * 1.25 + halo + cross


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sprites: list[dict] = []
    entries: list[tuple[str, int, np.ndarray]] = [
        *[("glow", n, bake_glow(n)) for n in GLOW_SIZES],
        *[("spike", n, bake_spike(n)) for n in SPIKE_SIZES],
    ]
    width = GUTTER + sum(n + GUTTER for _, n, _ in entries)
    height = max(n for _, n, _ in entries) + GUTTER * 2
    canvas = np.zeros((height, width, 4), dtype=np.uint8)
    canvas[..., :3] = 255

    x = GUTTER
    for kind, size, alpha in entries:
        y = GUTTER
        canvas[y : y + size, x : x + size, 3] = np.clip(
            np.rint(alpha * 255.0), 0, 255
        ).astype(np.uint8)
        sprites.append(
            {"kind": kind, "size": size, "x": x, "y": y, "w": size, "h": size}
        )
        x += size + GUTTER

    png = OUT / "star_atlas.png"
    Image.fromarray(canvas, mode="RGBA").save(png, optimize=True)
    manifest = {
        "generatedBy": "tools/bake_globe_stars.py",
        "reference": "shaders.ts:1730-1780 createStarfield fragmentShader",
        "spikeBoost": SPIKE_BOOST,
        "width": width,
        "height": height,
        "sprites": sprites,
    }
    (OUT / "star_atlas.json").write_text(
        json.dumps(manifest, indent=1, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print(f"star_atlas.png: {width}x{height} {png.stat().st_size} bytes")
    print("sprites:", ", ".join(f"{s['kind']}{s['size']}" for s in sprites))


if __name__ == "__main__":
    main()
