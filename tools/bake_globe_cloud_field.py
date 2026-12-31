#!/usr/bin/env python3
"""烘焙等距柱状云场贴图（性能计划 2.2）：把 cloud.fmat / earth.fmat 里
`sampleClouds` / `sampleCirrus` 的程序化 fbm 噪声（每像素上百次 hash31）
离线烘成一张 2D 图，运行期 1 次纹理采样。

产物：`focustrail_flutter/assets/globe/cloud_field_2k.png`（2048x1024 RGBA，
`TextureContent.data` 线性数据）：
  R = cumulus：sampleClouds(dir, t=0) 的最终平滑密度（smoothstep 之后，0..1）
  G = cirrus ：sampleCirrus(dir, t=0) 的最终值（含 |dir.y| 纬带权重，0..1）
  B/A 保留（0 / 255），不参与采样。

坐标系与 earth.fmat 的 eqUv 一致：
  lat = asin(y)，lon = atan(-z, x)，u = (lon + π) / 2π，v = 0.5 - lat / π
像素中心 (i+0.5, j+0.5) 反推方向后求值。

用法：
  python tools/bake_globe_cloud_field.py            # 烘焙并自检
  python tools/bake_globe_cloud_field.py --no-write # 只做数值自检（不写文件）
"""
from __future__ import annotations

import argparse
import time
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "focustrail_flutter" / "assets" / "globe" / "cloud_field_2k.png"
WIDTH, HEIGHT = 2048, 1024

_f32 = np.float32


def _fract(x):
    return x - np.floor(x)


def _hash31(px, py, pz):
    """与 earth/cloud .fmat 的 hash31 逐项一致（highp float）。"""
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


def _smoothstep(e0: float, e1: float, x):
    t = np.clip((x - _f32(e0)) / _f32(e1 - e0), _f32(0), _f32(1))
    return t * t * (_f32(3) - _f32(2) * t)


def sample_clouds(dx, dy, dz):
    """cloud.fmat / earth.fmat 的 sampleClouds(dir, t=0)。"""
    px = dx * _f32(2.7)
    py = dy * _f32(3.5)
    pz = dz * _f32(2.7)
    qx = _fbm3(px + _f32(1.7), py + _f32(9.2), pz + _f32(3.1))
    qy = _fbm3(px + _f32(8.3), py + _f32(2.8), pz + _f32(5.4))
    qz = _fbm3(px + _f32(4.1), py + _f32(6.5), pz + _f32(1.2))
    c = _fbm3(
        px + qx * _f32(1.45),
        py + qy * _f32(1.45),
        pz + qz * _f32(1.45),
    )
    ay = np.abs(dy)
    lat_band = (
        _f32(0.86)
        + _f32(0.22) * np.sin(ay * _f32(5.6))
        + _f32(0.08) * np.exp(-(dy * dy) * _f32(28.0))
    )
    return _smoothstep(0.50, 0.80, c * lat_band)


def sample_cirrus(dx, dy, dz):
    """cloud.fmat 的 sampleCirrus(dir, t=0)。"""
    px = dx * _f32(4.4)
    py = dy * _f32(9.5)
    pz = dz * _f32(4.4)
    swirl = _fbm3(dx * _f32(2.2), dy * _f32(2.2) + _f32(3.4), dz * _f32(2.2))
    wisp = _fbm3(px + swirl * _f32(2.1), py, pz + swirl * _f32(1.4))
    return _smoothstep(0.56, 0.84, wisp) * (
        _f32(0.45) + _f32(0.55) * np.abs(dy)
    )


def dirs_for_uv(u, v):
    """eqUv -> 方向单位向量（earth.fmat eqUv 的逆）。"""
    lat = (_f32(0.5) - v) * _f32(np.pi)
    lon = u * _f32(2.0 * np.pi) - _f32(np.pi)
    cl = np.cos(lat)
    return cl * np.cos(lon), np.sin(lat), -cl * np.sin(lon)


def bake(width: int = WIDTH, height: int = HEIGHT, rows_per_chunk: int = 32):
    cloud = np.zeros((height, width), dtype=_f32)
    cirrus = np.zeros((height, width), dtype=_f32)
    xs = (np.arange(width, dtype=_f32) + _f32(0.5)) / _f32(width)
    for y0 in range(0, height, rows_per_chunk):
        y1 = min(height, y0 + rows_per_chunk)
        ys = (np.arange(y0, y1, dtype=_f32) + _f32(0.5)) / _f32(height)
        uu, vv = np.meshgrid(xs, ys)
        dx, dy, dz = dirs_for_uv(uu, vv)
        cloud[y0:y1] = sample_clouds(dx, dy, dz)
        cirrus[y0:y1] = sample_cirrus(dx, dy, dz)
    return cloud, cirrus


def _bilinear(img: np.ndarray, u: np.ndarray, v: np.ndarray) -> np.ndarray:
    h, w = img.shape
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
    a = img[y0m, x0m] * (1 - tx) + img[y0m, x1m] * tx
    b = img[y1m, x0m] * (1 - tx) + img[y1m, x1m] * tx
    return a * (1 - ty) + b * ty


def report_error(cloud, cirrus, samples: int = 20000) -> None:
    """8bit 图 + 双线性采样 vs 程序化精确值的误差（写进烘焙日志）。"""
    qc = (np.round(cloud * 255) / 255).astype(_f32)
    qg = (np.round(cirrus * 255) / 255).astype(_f32)
    rng = np.random.default_rng(20261231)
    u = rng.random(samples).astype(_f32)
    v = rng.random(samples).astype(_f32)
    dx, dy, dz = dirs_for_uv(u, v)
    ex = sample_clouds(dx, dy, dz)
    ey = sample_cirrus(dx, dy, dz)
    for name, img, exact in (("cumulus", qc, ex), ("cirrus", qg, ey)):
        err = np.abs(_bilinear(img, u, v) - exact)
        print(
            f"[cloud-field] {name} err mean={err.mean():.5f} "
            f"p95={np.percentile(err, 95):.5f} max={err.max():.5f}"
        )


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--no-write", action="store_true")
    ap.add_argument("--width", type=int, default=WIDTH)
    ap.add_argument("--height", type=int, default=HEIGHT)
    args = ap.parse_args()
    t0 = time.time()
    cloud, cirrus = bake(args.width, args.height)
    print(
        f"[cloud-field] bake {args.width}x{args.height} in {time.time() - t0:.1f}s; "
        f"cumulus mean={cloud.mean():.3f} cov>0.05={(cloud > 0.05).mean():.3f}; "
        f"cirrus mean={cirrus.mean():.3f}"
    )
    report_error(cloud, cirrus)
    if args.no_write:
        return
    rgba = np.zeros((args.height, args.width, 4), dtype=np.uint8)
    rgba[..., 0] = np.round(np.clip(cloud, 0, 1) * 255).astype(np.uint8)
    rgba[..., 1] = np.round(np.clip(cirrus, 0, 1) * 255).astype(np.uint8)
    rgba[..., 3] = 255
    OUT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(rgba, "RGBA").save(OUT, optimize=True)
    print(f"[cloud-field] wrote {OUT} ({OUT.stat().st_size / 1024:.0f} KB)")


if __name__ == "__main__":
    main()
