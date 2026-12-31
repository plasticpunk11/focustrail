#!/usr/bin/env python3
"""B4：Bloom 光晕标量的参考侧复算模型。

参考项目用 `UnrealBloomPass`（three.js r188），本实现用 `scene3d 0.25.0`
的 bloom pass；两者参数相同但算法不同（见 docs/globe-baseline/b4/report.md）。
本脚本按两边源码里的 shader/参数，在线性 HDR 下复算「单点高光」的冲激响应，
输出可对拍的光晕标量：

- peak       归一化峰值（=1，仅用于形状对齐）
- half_width 峰值 50% 处的半径（px）
- r50        含 50% 溢出能量的半径（px）
- r90        含 90% 溢出能量的半径（px）
- tail30     距源 30 px 处的归一化亮度
- energy     溢出总能量 / 源能量（光晕把多少高光搬到周围）

参考侧参数：strength 0.17、radius 0.58、threshold 0.90、基座 = 渲染尺寸/2、
5 级 mip、kernel [6,10,14,18,22]、composite 3*strength*lerp(factor,1.2-factor,radius)。
本实现侧参数：threshold 0.90、intensity 0.17、scatter 0.58、基座 = min(尺寸/2, 256)、
6 级 mip、13-tap 下采样 + 3x3 tent 上采样、upsample 权重见 bloomUpsampleWeights。

用法：
  python tools/bloom_halo_model.py [--json-out docs/globe-baseline/b4/bloom-halo-model.json]
"""
import argparse
import json
import math

import numpy as np
from scipy.ndimage import zoom


def gaussian_blur(img, sigma):
    if sigma <= 0:
        return img
    radius = int(math.ceil(sigma * 3))
    x = np.arange(-radius, radius + 1)
    k = np.exp(-0.5 * (x / sigma) ** 2)
    k /= k.sum()
    out = np.apply_along_axis(lambda row: np.convolve(row, k, mode='same'), 1, img)
    out = np.apply_along_axis(lambda col: np.convolve(col, k, mode='same'), 0, out)
    return out


def downsample2(img):
    h, w = img.shape
    h2, w2 = (h + 1) // 2, (w + 1) // 2
    padded = np.zeros((h2 * 2, w2 * 2), dtype=img.dtype)
    padded[:h, :w] = img
    return padded.reshape(h2, 2, w2, 2).mean(axis=(1, 3))


def upsample_to(img, shape):
    if img.shape == shape:
        return img
    return zoom(img, (shape[0] / img.shape[0], shape[1] / img.shape[1]), order=1)


def impulse(size):
    h, w = size
    img = np.zeros((h, w), dtype=np.float64)
    img[h // 2, w // 2] = 1.0
    return img


def reference_field(viewport, hdr=8.0):
    """UnrealBloomPass：bright 基座 = 渲染尺寸/2，5 级 mip，逐级模糊后继续降采样。"""
    w, h = viewport
    base = (max(1, round(w / 2)), max(1, round(h / 2)))
    # 全分辨率 1px 高光进半分辨率基座时被 2x2 平均，单纹素值为 hdr/4
    bright = impulse((base[1], base[0])) * (hdr / 4.0)
    mips = []
    cur = bright
    for kernel in (6, 10, 14, 18, 22):
        sigma = kernel / 3.0
        cur = gaussian_blur(cur, sigma)
        mips.append(cur)
        cur = downsample2(cur)
    # composite：lerpBloomFactor(f) = mix(f, 1.2 - f, 0.58)
    factors = np.array([1.0, 0.8, 0.6, 0.4, 0.2])
    lerped = factors * (1 - 0.58) + (1.2 - factors) * 0.58
    out = np.zeros((h, w), dtype=np.float64)
    for f, mip in zip(lerped, mips):
        out += f * upsample_to(mip, (h, w))
    out *= 3.0 * 0.17
    return out


def scene3d_weights(level_weight, level, levels, normalization=6):
    coarser = 0.0
    for _ in range(levels - level - 2, -1, -1):
        coarser = 1.0 + level_weight * coarser
    coarser *= level_weight
    scale = normalization / (1.0 + coarser) if level == 0 else 1.0 / (1.0 + coarser)
    return coarser * scale, scale


def downsample13(img):
    """flutter_scene_bloom_downsample.frag 的非 Karis 分支（texel 单位采样）。"""
    h, w = img.shape
    pad = np.pad(img, 2, mode='constant')
    def tap(dx, dy):
        return pad[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
    out = tap(0, 0) * 0.125
    for dx, dy in ((-2, -2), (2, -2), (-2, 2), (2, 2)):
        out += tap(dx, dy) * 0.03125
    for dx, dy in ((0, -2), (-2, 0), (2, 0), (0, 2)):
        out += tap(dx, dy) * 0.0625
    for dx, dy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        out += tap(dx, dy) * 0.125
    return out


def upsample_tent(img):
    """3x3 tent（source），基座用 bilinear 采样 base。"""
    h, w = img.shape
    pad = np.pad(img, 1, mode='edge')
    out = pad[1:1 + h, 1:1 + w] * 4.0
    for dx, dy, wt in ((-1, -1, 1), (0, -1, 2), (1, -1, 1), (-1, 0, 2), (1, 0, 2),
                       (-1, 1, 1), (0, 1, 2), (1, 1, 1)):
        out += pad[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] * wt
    return out / 16.0


def scene3d_field(viewport, hdr=8.0):
    """scene3d BloomPass：基座 max 边 256、6 级 mip、13-tap 下采样 + tent 上采样。"""
    w, h = viewport
    larger = max(w, h) / 2.0
    scale = 256.0 / larger if larger > 256.0 else 1.0
    bw = max(1, int(w / 2.0 * scale))
    bh = max(1, int(h / 2.0 * scale))
    footprint_x = w / bw
    footprint_y = h / bh
    # 阈值 + box 预滤波：单点高光按覆盖比例进入基座纹素
    size = [bh, bw]
    down = [impulse((bh, bw)) * hdr / (footprint_x * footprint_y)]
    # 与 bloomBaseSize 一致，逐级半分辨率
    width, height = bw, bh
    for _ in range(5):
        width = max(1, (width + 1) // 2)
        height = max(1, (height + 1) // 2)
        down.append(downsample13(upsample_to(down[-1], (height, width))))
    level_weight = 2.0 ** ((0.58 - 0.7) * 2.5)
    up = [None] * len(down)
    up[-1] = down[-1]
    for i in range(len(down) - 2, -1, -1):
        src_w, base_w = scene3d_weights(level_weight, i, len(down))
        up[i] = (upsample_tent(upsample_to(up[i + 1], down[i].shape)) * src_w
                 + down[i] * base_w)
    out = upsample_to(up[0], (h, w)) * 0.17
    return out


def metrics(field):
    h, w = field.shape
    peak = float(field.max())
    cy, cx = np.unravel_index(np.argmax(field), field.shape)
    yy, xx = np.mgrid[0:h, 0:w]
    dist = np.hypot(xx - cx, yy - cy)
    total = field.sum()
    order = np.argsort(dist.ravel())
    cum = np.cumsum(field.ravel()[order]) / total
    radii = dist.ravel()[order]
    r50 = float(radii[np.searchsorted(cum, 0.5)])
    r90 = float(radii[np.searchsorted(cum, 0.9)])
    # 径向平均后找 50% 峰值半径
    prof = []
    for r in range(0, int(min(w, h) / 2)):
        mask = (dist >= r) & (dist < r + 1)
        if mask.any():
            prof.append(field[mask].mean())
        else:
            prof.append(0.0)
    prof = np.array(prof)
    half = np.where(prof <= peak * 0.5)[0]
    half_width = float(half[0]) if len(half) else float('nan')
    tail30 = float(prof[30]) if len(prof) > 30 else float('nan')
    return {
        'peak': peak,
        'half_width_px': half_width,
        'r50_px': r50,
        'r90_px': r90,
        'tail30_over_peak': tail30 / peak,
        'energy': float(total),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--json-out', default='')
    args = ap.parse_args()
    out = {'reference': {}, 'scene3d': {}}
    for name, vp in (('desktop_1440x900', (1440, 900)), ('mobile_390x844', (390, 844))):
        ref = metrics(reference_field(vp))
        cur = metrics(scene3d_field(vp))
        out['reference'][name] = ref
        out['scene3d'][name] = cur
        print(f'== {name}')
        print(f"  reference: half_width={ref['half_width_px']:.1f}px r50={ref['r50_px']:.1f} "
              f"r90={ref['r90_px']:.1f} tail30={ref['tail30_over_peak']:.4f} "
              f"energy={ref['energy']:.3f} peak={ref['peak']:.4g}")
        print(f"  scene3d  : half_width={cur['half_width_px']:.1f}px r50={cur['r50_px']:.1f} "
              f"r90={cur['r90_px']:.1f} tail30={cur['tail30_over_peak']:.4f} "
              f"energy={cur['energy']:.3f} peak={cur['peak']:.4g}")
    if args.json_out:
        with open(args.json_out, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=2)
            f.write('\n')
        print(f'wrote {args.json_out}')


if __name__ == '__main__':
    main()
