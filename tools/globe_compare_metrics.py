#!/usr/bin/env python3
"""A0 同参帧指标：圆盘内亮度/饱和度/p95、中心与边缘分区、可选对拍差分。

用法：
  "$BOX_AGENT_PYTHON" tools/globe_compare_metrics.py \
    --ref docs/globe-baseline/hw-v2/global_desktop_1440x900.png \
    --cur docs/globe-baseline/a0/cur/global_desktop_1440x900.png \
    --viewport desktop --json-out docs/globe-baseline/a0/metrics-global-desktop.json
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image

FOV_DEG = 40.0
DEFAULT_DIST = 3.68


def screen_radius(height: int, distance: float = DEFAULT_DIST) -> float:
    return (height / 2.0) * math.tan(math.asin(1.0 / distance)) / math.tan(
        math.radians(FOV_DEG) / 2.0
    )


VIEWPORTS = {
    "desktop": (1440, 900),
    "mobile": (390, 844),
}


def disc_mask(shape: tuple[int, int], center: tuple[float, float], radius: float) -> np.ndarray:
    h, w = shape
    yy, xx = np.mgrid[0:h, 0:w]
    return ((xx - center[0]) ** 2 + (yy - center[1]) ** 2) <= radius * radius


def stats(path: Path, viewport: str) -> dict:
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float64) / 255.0
    h, w, _ = im.shape
    vw, vh = VIEWPORTS[viewport]
    cx, cy = w / 2.0, h / 2.0
    radius = screen_radius(h)
    mask = disc_mask((h, w), (cx, cy), radius)
    if bool((im.shape[1] != vw) or (im.shape[0] != vh)):
        # allow custom size but still use the image's own center/height formula
        pass
    px = im[mask]
    luma = px @ np.array([0.2126, 0.7152, 0.0722])
    mx = px.max(axis=1)
    mn = px.min(axis=1)
    sat = np.where(mx > 1e-6, (mx - mn) / np.maximum(mx, 1e-6), 0.0)

    yy, xx = np.mgrid[0:h, 0:w]
    rr = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / max(radius, 1e-6)
    inner = mask & (rr <= 0.55)
    outer = mask & (rr > 0.55)
    inner_luma = float((im[inner] @ np.array([0.2126, 0.7152, 0.0722])).mean()) if inner.any() else None
    outer_luma = float((im[outer] @ np.array([0.2126, 0.7152, 0.0722])).mean()) if outer.any() else None

    return {
        "file": str(path),
        "width": w,
        "height": h,
        "center": [cx, cy],
        "radius": radius,
        "disc_pixels": int(mask.sum()),
        "mean_rgb": [float(v) for v in px.mean(axis=0)],
        "mean_luma": float(luma.mean()),
        "mean_sat": float(sat.mean()),
        "p05_luma": float(np.percentile(luma, 5)),
        "p50_luma": float(np.percentile(luma, 50)),
        "p95_luma": float(np.percentile(luma, 95)),
        "dark_frac_lt_0.08": float((luma < 0.08).mean()),
        "bright_frac_gt_0.9": float((luma > 0.9).mean()),
        "inner_luma_r_le_0.55": inner_luma,
        "outer_luma_r_gt_0.55": outer_luma,
    }


def compare(ref_path: Path, cur_path: Path, viewport: str) -> dict:
    a = Image.open(ref_path).convert("RGB")
    b = Image.open(cur_path).convert("RGB")
    if a.size != b.size:
        return {"aligned": False, "reason": f"size mismatch {a.size} vs {b.size}"}
    aa = np.asarray(a).astype(np.float64) / 255.0
    bb = np.asarray(b).astype(np.float64) / 255.0
    h, w, _ = aa.shape
    mask = disc_mask((h, w), (w / 2.0, h / 2.0), screen_radius(h))
    pa, pb = aa[mask], bb[mask]
    la = pa @ np.array([0.2126, 0.7152, 0.0722])
    lb = pb @ np.array([0.2126, 0.7152, 0.0722])
    return {
        "aligned": True,
        "mean_abs_rgb_diff": float(np.abs(pa - pb).mean()),
        "mean_abs_luma_diff": float(np.abs(la - lb).mean()),
        "luma_corr": float(np.corrcoef(la, lb)[0, 1]) if la.std() > 0 and lb.std() > 0 else None,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ref", required=True)
    ap.add_argument("--cur", required=True)
    ap.add_argument("--viewport", choices=sorted(VIEWPORTS), default="desktop")
    ap.add_argument("--json-out")
    args = ap.parse_args()

    ref_path = Path(args.ref)
    cur_path = Path(args.cur)
    out = {
        "viewport": args.viewport,
        "ref": stats(ref_path, args.viewport),
        "cur": stats(cur_path, args.viewport),
        "compare": compare(ref_path, cur_path, args.viewport),
    }
    text = json.dumps(out, ensure_ascii=False, indent=2)
    if args.json_out:
        Path(args.json_out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json_out).write_text(text + "\n", encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
