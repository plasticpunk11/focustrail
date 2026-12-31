#!/usr/bin/env python3
"""B4：从「Bloom 开 / 关」两帧量 bloom 溢出场标量（参考与本实现同一口径）。

输入两张同尺寸 PNG（同相机/太阳/相位，仅 bloom 开关不同），输出：

- mean_excess   全帧平均溢出亮度（0–1 显示亮度）
- peak          bloom 溢出的峰值
- half_width_px 以峰值为中心径向平均后，降到峰值 50% 的半径
- r50_px / r90_px 含 50% / 90% 溢出能量的半径
- tail30 / tail60 距峰值 30 / 60 px 的溢出亮度相对峰值
- disc_mean     地球盘（半径由 --disc-radius 给出，默认取 0.42*min(w,h)）内平均溢出
- bright_excess 源图亮度 > --bright（默认 0.6）的像素上的平均溢出

用法：
  python tools/bloom_halo_measure.py --on ref/bloomOn.png --off ref/bloomOff.png \
      --json-out docs/globe-baseline/b4/metrics/ref-bloom.json
"""
import argparse
import json

import numpy as np
from PIL import Image

LUMA = np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)


def load(path):
    return np.asarray(Image.open(path).convert('RGB')).astype(np.float32) / 255.0


def metrics(on, off, disc_radius, bright_threshold, pair2=None):
    if on.shape != off.shape:
        raise SystemExit(f'size mismatch: {on.shape} vs {off.shape}')
    on_l = on @ LUMA
    off_l = off @ LUMA
    diff = np.maximum(on_l - off_l, 0.0)
    if pair2 is not None:
        # 两对开/关取逐像素较小值：单帧瓦片/动画噪声只出现在一对里，会被滤掉，
        # 真正的 bloom 溢出在两对里都同号出现。
        on2, off2 = pair2
        diff2 = np.maximum((on2 @ LUMA) - (off2 @ LUMA), 0.0)
        diff = np.minimum(diff, diff2)
    h, w = diff.shape
    total = float(diff.sum())
    peak = float(diff.max())
    py, px = np.unravel_index(np.argmax(diff), diff.shape)
    yy, xx = np.mgrid[0:h, 0:w]
    dist = np.hypot(xx - px, yy - py)
    order = np.argsort(dist.ravel())
    cum = np.cumsum(diff.ravel()[order]) / max(total, 1e-9)
    radii = dist.ravel()[order]
    r50 = float(radii[np.searchsorted(cum, 0.5)])
    r90 = float(radii[np.searchsorted(cum, 0.9)])

    prof = np.zeros(min(h, w) // 2, dtype=np.float64)
    for r in range(prof.size):
        mask = (dist >= r) & (dist < r + 1)
        prof[r] = diff[mask].mean() if mask.any() else 0.0
    half = np.where(prof <= peak * 0.5)[0]
    half_width = float(half[0]) if half.size else float('nan')

    disc = np.hypot(xx - w / 2.0, yy - h / 2.0) <= disc_radius
    bright = off_l > bright_threshold
    return {
        'width': w,
        'height': h,
        'peak_px': [int(px), int(py)],
        'mean_excess': float(diff.mean()),
        'peak': peak,
        'half_width_px': half_width,
        'r50_px': r50,
        'r90_px': r90,
        'tail30_over_peak': float(prof[30] / peak) if prof.size > 30 else None,
        'tail60_over_peak': float(prof[60] / peak) if prof.size > 60 else None,
        'disc_mean': float(diff[disc].mean()) if disc.any() else None,
        'bright_excess': float(diff[bright].mean()) if bright.any() else None,
        'bright_pixels': int(bright.sum()),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--on', required=True)
    ap.add_argument('--off', required=True)
    ap.add_argument('--on2', default='')
    ap.add_argument('--off2', default='')
    ap.add_argument('--disc-radius', type=float, default=0.0)
    ap.add_argument('--bright', type=float, default=0.6)
    ap.add_argument('--json-out', default='')
    args = ap.parse_args()
    on = load(args.on)
    off = load(args.off)
    disc_radius = args.disc_radius or 0.42 * min(on.shape[0], on.shape[1])
    pair2 = None
    if args.on2 and args.off2:
        pair2 = (load(args.on2), load(args.off2))
    out = {
        'on': args.on,
        'off': args.off,
        'on2': args.on2 or None,
        'off2': args.off2 or None,
        'metrics': metrics(on, off, disc_radius, args.bright, pair2),
    }
    print(json.dumps(out['metrics'], indent=2))
    if args.json_out:
        with open(args.json_out, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=2)
            f.write('\n')
        print(f'wrote {args.json_out}')


if __name__ == '__main__':
    main()
