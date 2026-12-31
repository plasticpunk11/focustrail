#!/usr/bin/env python3
"""B4：深空黑位 / 城市灯 / 晨昏线的同口径取色（参考 vs 本实现）。

两帧同预设、同视口，按内容自适应掩码取色，避免手挑 ROI 带来的偏差：

- space      地球盘外 15% 以外的深空：中位/均值亮度、p99、>2% 亮度像素占比
- disc       地球盘整体：平均 RGB、平均亮度、饱和度
- terminator 盘内亮度 0.30–0.55 的晨昏过渡带：平均 RGB、像素数
- city       盘内「亮斑 + 周围暗」的城市灯：像素数、平均亮度、平均 RGB
- night_base 盘内亮度 < 0.15 的夜面底：平均亮度（黑位）

用法：
  python tools/globe_color_parity.py --ref a.png --cur b.png \
      --state default --viewport desktop --json-out docs/globe-baseline/b4/metrics/color-default.json
"""
import argparse
import json
import math

import numpy as np
from PIL import Image
from scipy.ndimage import uniform_filter

LUMA = np.array([0.2126, 0.7152, 0.0722], dtype=np.float64)


def screen_radius(height, distance, fov=40.0):
    alpha = math.asin(1.0 / distance)
    return (height / 2.0) * math.tan(alpha) / math.tan(math.radians(fov) / 2)


def load(path):
    img = np.asarray(Image.open(path).convert('RGB')).astype(np.float64) / 255.0
    return img


def stats(img, distance):
    h, w, _ = img.shape
    luma = img @ LUMA
    yy, xx = np.mgrid[0:h, 0:w]
    r = screen_radius(h, distance)
    dist = np.hypot(xx - w / 2.0, yy - h / 2.0)
    disc = dist <= r
    space = dist > r * 1.15

    local = uniform_filter(luma, size=25)
    city = disc & (luma > 0.45) & (local < 0.15)
    term = disc & (luma >= 0.30) & (luma <= 0.55)
    night = disc & (luma < 0.15)

    def rgb(mask):
        if not mask.any():
            return None
        return [float(v) for v in img[mask].mean(axis=0)]

    def mean_luma(mask):
        return float(luma[mask].mean()) if mask.any() else None

    sat = disc & (luma > 0.05)
    mx = img.max(axis=2)
    mn = img.min(axis=2)
    return {
        'radius_px': r,
        'space': {
            'pixels': int(space.sum()),
            'median_luma': float(np.median(luma[space])),
            'mean_luma': float(luma[space].mean()),
            'p99_luma': float(np.percentile(luma[space], 99)),
            'lit_share': float((luma[space] > 0.02).mean()),
        },
        'disc': {
            'mean_rgb': rgb(disc),
            'mean_luma': mean_luma(disc),
            'mean_sat': float(((mx - mn) / np.maximum(mx, 1e-6))[sat].mean()) if sat.any() else None,
        },
        'terminator': {
            'pixels': int(term.sum()),
            'mean_rgb': rgb(term),
            'mean_luma': mean_luma(term),
        },
        'city': {
            'pixels': int(city.sum()),
            'mean_luma': mean_luma(city),
            'mean_rgb': rgb(city),
        },
        'night_base': {
            'pixels': int(night.sum()),
            'mean_luma': mean_luma(night),
        },
    }


def delta_e(a, b):
    if a is None or b is None:
        return None
    a = np.array(a)
    b = np.array(b)
    # sRGB → 线性 → XYZ(D65) → Lab，CIE76
    def lab(rgb):
        lin = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
        m = np.array([[0.4124, 0.3576, 0.1805],
                      [0.2126, 0.7152, 0.0722],
                      [0.0193, 0.1192, 0.9505]])
        xyz = m @ lin / np.array([0.95047, 1.0, 1.08883])
        f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
        return np.array([116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2])])
    return float(np.linalg.norm(lab(a) - lab(b)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--ref', required=True)
    ap.add_argument('--cur', required=True)
    ap.add_argument('--state', default='default')
    ap.add_argument('--viewport', default='desktop')
    ap.add_argument('--distance', type=float, default=3.68)
    ap.add_argument('--json-out', default='')
    args = ap.parse_args()

    ref = load(args.ref)
    cur = load(args.cur)
    if ref.shape != cur.shape:
        raise SystemExit(f'size mismatch {ref.shape} vs {cur.shape}')
    out = {
        'state': args.state,
        'viewport': args.viewport,
        'distance': args.distance,
        'ref': args.ref,
        'cur': args.cur,
        'ref_stats': stats(ref, args.distance),
        'cur_stats': stats(cur, args.distance),
    }
    rows = []
    for key in ('disc', 'terminator', 'city'):
        de = delta_e(out['ref_stats'][key]['mean_rgb'], out['cur_stats'][key]['mean_rgb'])
        out[f'delta_e_{key}'] = de
        rows.append((key, out['ref_stats'][key]['mean_rgb'], out['cur_stats'][key]['mean_rgb'], de))
    if args.json_out:
        with open(args.json_out, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=2)
            f.write('\n')
    for key, a, b, de in rows:
        fmt = lambda v: '—' if v is None else '(' + ', '.join(f'{c:.3f}' for c in v) + ')'
        de_s = '—' if de is None else f'{de:.1f}'
        print(f'{args.state:12s} {args.viewport:16s} {key:10s} ref={fmt(a)} cur={fmt(b)} dE={de_s}')
    s = out['ref_stats']['space']
    t = out['cur_stats']['space']
    print(f'{args.state:12s} {args.viewport:16s} space      ref_luma={s["median_luma"]:.4f} cur_luma={t["median_luma"]:.4f} '
          f'ref_lit={s["lit_share"]:.3f} cur_lit={t["lit_share"]:.3f}')
    n = out['ref_stats']['night_base']; m = out['cur_stats']['night_base']
    print(f'{args.state:12s} {args.viewport:16s} night_base ref={n["mean_luma"]} cur={m["mean_luma"]} '
          f'city_px ref={out["ref_stats"]["city"]["pixels"]} cur={out["cur_stats"]["city"]["pixels"]}')


if __name__ == '__main__':
    main()
