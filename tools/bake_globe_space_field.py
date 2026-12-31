#!/usr/bin/env python3
"""烘焙深空静态色场（性能计划 2.1）：把 `space.fmat` 里与太阳无关的程序化
结果（星云带 + 银河 + 核球，每像素 3×fbm3 = 96 次 hash31）离线烘成一张等距
柱状图，运行期 1 次纹理采样；太阳日冕/圆盘（依赖 sun_dir）仍由轻量 shader
按解析式叠加。

产物：`focustrail_flutter/assets/globe/space_field_1k.png`（1024x512 RGB，
`TextureContent.color`）：
  字节 = sRGB_encode(clamp(col_static * SPACE_GAIN, 0, 1))，shader 端
  sRGB 解码后除以 SPACE_GAIN 还原线性 HDR 量级（静态色最大约 0.059，取
  SPACE_GAIN=16 后落在 0..0.95，避免 8bit 线性直存量化的黑位台阶）。

坐标系与 earth/cloud 的 eqUv 一致：
  lat = asin(y)，lon = atan(-z, x)，u = (lon + π) / 2π，v = 0.5 - lat / π
像素中心 (i+0.5, j+0.5) 反推方向后求值。

用法：
  python tools/bake_globe_space_field.py              # 烘焙并自检
  python tools/bake_globe_space_field.py --no-write   # 只做数值自检（不写文件）
  python tools/bake_globe_space_field.py --size 2048x1024 --no-write
"""
from __future__ import annotations

import argparse
import time
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "focustrail_flutter" / "assets" / "globe" / "space_field_1k.png"
WIDTH, HEIGHT = 1024, 512

# 与 engine `_linear()` / loadCore 里深空参数同一组常量。
SPACE_GAIN = 16.0
BG_HEX = "#040811"
TINT_A_HEX = "#0b182c"
TINT_B_HEX = "#081222"
MILKY_WAY_HEX = "#1a2b44"
MILKY_WAY_CORE_HEX = "#3a3028"

_f32 = np.float32


def _linear(hex_color: str) -> np.ndarray:
    v = int(hex_color[1:], 16)
    out = []
    for shift in (16, 8, 0):
        c = ((v >> shift) & 0xFF) / 255.0
        s = c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
        out.append(s)
    return np.array(out, dtype=_f32)


BG = _linear(BG_HEX)
TINT_A = _linear(TINT_A_HEX)
TINT_B = _linear(TINT_B_HEX)
MILKY_WAY = _linear(MILKY_WAY_HEX)
MILKY_WAY_CORE = _linear(MILKY_WAY_CORE_HEX)


def _fract(x):
    return x - np.floor(x)


def _hash31(px, py, pz):
    """与 space.fmat 的 hash31 逐项一致（highp float，列主序 mat3 见 _fbm3）。"""
    px = _fract(px * _f32(0.1031))
    py = _fract(py * _f32(0.1031))
    pz = _fract(pz * _f32(0.1031))
    d = (
        px * (pz + _f32(31.32))
        + py * (py + _f32(31.32))
        + pz * (px + _f32(31.32))
    )
    px = px + d
    py = py + d
    pz = pz + d
    return _fract((px + py) * pz)


def _vnoise3(px, py, pz):
    ix = np.floor(px)
    iy = np.floor(py)
    iz = np.floor(pz)
    fx = px - ix
    fy = py - iy
    fz = pz - iz
    fx = fx * fx * (_f32(3.0) - _f32(2.0) * fx)
    fy = fy * fy * (_f32(3.0) - _f32(2.0) * fy)
    fz = fz * fz * (_f32(3.0) - _f32(2.0) * fz)
    n000 = _hash31(ix, iy, iz)
    n100 = _hash31(ix + _f32(1), iy, iz)
    n010 = _hash31(ix, iy + _f32(1), iz)
    n110 = _hash31(ix + _f32(1), iy + _f32(1), iz)
    n001 = _hash31(ix, iy, iz + _f32(1))
    n101 = _hash31(ix + _f32(1), iy, iz + _f32(1))
    n011 = _hash31(ix, iy + _f32(1), iz + _f32(1))
    n111 = _hash31(ix + _f32(1), iy + _f32(1), iz + _f32(1))
    a = n000 + (n100 - n000) * fx
    b = n010 + (n110 - n010) * fx
    c = n001 + (n101 - n001) * fx
    d = n011 + (n111 - n011) * fx
    e = a + (b - a) * fy
    f = c + (d - c) * fy
    return e + (f - e) * fz


def _fbm3(px, py, pz):
    """4 层 fbm；GLSL mat3 是列主序：c0=(0,.8,.6) c1=(-.8,.36,-.48) c2=(-.6,-.48,.64)。"""
    v = np.zeros_like(px, dtype=_f32)
    a = _f32(0.52)
    for _ in range(4):
        v = v + a * _vnoise3(px, py, pz)
        nx = _f32(-0.80) * py + _f32(-0.60) * pz
        ny = _f32(0.80) * px + _f32(0.36) * py + _f32(-0.48) * pz
        nz = _f32(0.60) * px + _f32(-0.48) * py + _f32(0.64) * pz
        px = nx * _f32(2.06)
        py = ny * _f32(2.06)
        pz = nz * _f32(2.06)
        a = a * _f32(0.49)
    return v


def _norm(v):
    v = np.array(v, dtype=_f32)
    return v / np.sqrt((v * v).sum())


def _smoothstep(e0: float, e1: float, x):
    t = np.clip((x - _f32(e0)) / _f32(e1 - e0), _f32(0), _f32(1))
    return t * t * (_f32(3) - _f32(2) * t)


_BAND1 = _norm((0.55, 0.30, -0.78))
_BAND2 = _norm((-0.62, -0.22, -0.70))
_GAL_NORMAL = _norm((0.38, 0.80, -0.46))
_CORE_DIR = _norm((-0.74, 0.16, -0.65))


def static_space(dx, dy, dz):
    """space.fmat 中与 sun_dir / night_weight 无关的静态色（含背景）。"""
    dot1 = np.maximum(_f32(0), dx * _BAND1[0] + dy * _BAND1[1] + dz * _BAND1[2])
    dot2 = np.maximum(_f32(0), dx * _BAND2[0] + dy * _BAND2[1] + dz * _BAND2[2])
    band1 = dot1 ** _f32(2.8)
    band2 = dot2 ** _f32(3.2)
    neb = _fbm3(
        dx * _f32(2.8) + _f32(0.4),
        dy * _f32(2.8) + _f32(2.1),
        dz * _f32(2.8) - _f32(1.7),
    )
    plane_dist = np.abs(
        dx * _GAL_NORMAL[0] + dy * _GAL_NORMAL[1] + dz * _GAL_NORMAL[2]
    )
    milky_mask = np.exp(-plane_dist * plane_dist * _f32(13.0))
    mw_cloud = _fbm3(
        dx * _f32(4.5) + _f32(1.1),
        dy * _f32(4.5) + _f32(0.4),
        dz * _f32(4.5) + _f32(2.3),
    )
    mw_warp = _fbm3(
        dx * _f32(8.2) + _f32(1.4) * mw_cloud,
        dy * _f32(8.2) - _f32(1.1) * mw_cloud,
        dz * _f32(8.2) + _f32(0.8),
    )
    dust_rift = np.exp(-plane_dist * plane_dist * _f32(120.0)) * _smoothstep(
        0.40, 0.72, mw_warp
    )
    milky = (
        milky_mask
        * _smoothstep(0.28, 0.82, mw_cloud)
        * (_f32(1.0) - dust_rift * _f32(0.68))
    )
    dotc = np.maximum(_f32(0), dx * _CORE_DIR[0] + dy * _CORE_DIR[1] + dz * _CORE_DIR[2])
    core_glow = (dotc ** _f32(5.5)) * milky_mask * (_f32(0.65) + _f32(0.55) * mw_cloud)

    cols = []
    for i in range(3):
        c = _f32(BG[i])
        c = c + TINT_A[i] * band1 * (_f32(0.28) + _f32(0.34) * neb)
        c = c + TINT_B[i] * band2 * (_f32(0.26) + _f32(0.32) * neb)
        c = c + MILKY_WAY[i] * milky * _f32(0.82)
        c = c + MILKY_WAY_CORE[i] * core_glow * _f32(0.95)
        cols.append(c)
    return cols[0], cols[1], cols[2]


def dirs_for_uv(u, v):
    """eqUv -> 方向单位向量（earth/cloud eqUv 的逆）。"""
    lat = (_f32(0.5) - v) * _f32(np.pi)
    lon = u * _f32(2.0 * np.pi) - _f32(np.pi)
    cl = np.cos(lat)
    return cl * np.cos(lon), np.sin(lat), -cl * np.sin(lon)


def _srgb_encode(x):
    x = np.clip(x, _f32(0), _f32(1))
    return np.where(x <= _f32(0.0031308), x * _f32(12.92), _f32(1.055) * (x ** _f32(1 / 2.4)) - _f32(0.055))


def _srgb_decode(x):
    x = np.clip(x, _f32(0), _f32(1))
    return np.where(x <= _f32(0.04045), x / _f32(12.92), ((x + _f32(0.055)) / _f32(1.055)) ** _f32(2.4))


def bake(width: int = WIDTH, height: int = HEIGHT, rows_per_chunk: int = 32):
    pixels = np.zeros((height, width, 3), dtype=_f32)
    xs = (np.arange(width, dtype=_f32) + _f32(0.5)) / _f32(width)
    for y0 in range(0, height, rows_per_chunk):
        y1 = min(height, y0 + rows_per_chunk)
        ys = (np.arange(y0, y1, dtype=_f32) + _f32(0.5)) / _f32(height)
        uu, vv = np.meshgrid(xs, ys)
        dx, dy, dz = dirs_for_uv(uu, vv)
        r, g, b = static_space(dx, dy, dz)
        pixels[y0:y1, :, 0] = r
        pixels[y0:y1, :, 1] = g
        pixels[y0:y1, :, 2] = b
    encoded = _srgb_encode(np.clip(pixels * _f32(SPACE_GAIN), _f32(0), _f32(1)))
    return pixels, encoded


def _bilinear(img: np.ndarray, u: np.ndarray, v: np.ndarray) -> np.ndarray:
    h, w = img.shape[:2]
    x = u * _f32(w) - _f32(0.5)
    y = v * _f32(h) - _f32(0.5)
    x0 = np.floor(x).astype(np.int64)
    y0 = np.floor(y).astype(np.int64)
    tx = (x - x0).astype(_f32)
    ty = (y - y0).astype(_f32)
    x0m = x0 % w
    x1m = (x0 + 1) % w
    y0m = np.clip(y0, 0, h - 1)
    y1m = np.clip(y0 + 1, 0, h - 1)
    tx = tx[..., None]
    ty = ty[..., None]
    a = img[y0m, x0m] * (1 - tx) + img[y0m, x1m] * tx
    b = img[y1m, x0m] * (1 - tx) + img[y1m, x1m] * tx
    return a * (1 - ty) + b * ty


def report_error(encoded: np.ndarray, samples: int = 20000) -> None:
    """sRGB 编码 8bit + 双线性 + shader 解码 vs 程序化精确值的误差。"""
    quant = np.round(encoded * _f32(255.0)) / _f32(255.0)
    rng = np.random.default_rng(20261231)
    u = rng.random(samples).astype(_f32)
    v = rng.random(samples).astype(_f32)
    dx, dy, dz = dirs_for_uv(u, v)
    ex = np.stack(static_space(dx, dy, dz), axis=-1)
    sampled = _bilinear(quant, u, v)
    decoded = _srgb_decode(sampled) / _f32(SPACE_GAIN)
    err = np.abs(decoded - ex)
    print(
        f"[space-field] static err |d| mean={err.mean():.6f} "
        f"p95={np.percentile(err, 95):.6f} max={err.max():.6f} "
        f"(exact max={ex.max():.4f})"
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--no-write", action="store_true")
    parser.add_argument("--size", default=f"{WIDTH}x{HEIGHT}")
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args()
    width, height = (int(v) for v in args.size.lower().split("x"))
    t0 = time.time()
    pixels, encoded = bake(width, height)
    print(
        f"[space-field] baked {width}x{height} in {time.time() - t0:.2f}s; "
        f"exact max={pixels.max():.5f} mean={pixels.mean():.5f}"
    )
    report_error(encoded)
    if args.no_write:
        return
    rgb = np.round(encoded * _f32(255.0)).astype(np.uint8)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgb, "RGB").save(out, optimize=True)
    print(f"[space-field] wrote {out} ({out.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
