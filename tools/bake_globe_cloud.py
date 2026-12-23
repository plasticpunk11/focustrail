#!/usr/bin/env python3
"""单独重烘 2K 云层（B2）：修正 B1a 云透明度覆盖过低（alpha 均值 1.5%）的问题。

用法：python tools/bake_globe_cloud.py
"""
from __future__ import annotations

import importlib.util
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "focustrail_flutter" / "assets" / "globe" / "cloud_2k.png"

spec = importlib.util.spec_from_file_location(
    "bake", REPO / "tools" / "bake_globe_assets.py"
)
bake = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bake)


def main() -> None:
    w, h = 2048, 1024
    density = np.clip(
        bake.periodic_noise(w, h, 6, 4, 20261223) * 0.42
        + bake.periodic_noise(w, h, 12, 8, 41) * 0.24
        + bake.periodic_noise(w, h, 24, 12, 77) * 0.20
        + bake.periodic_noise(w, h, 48, 24, 131) * 0.14,
        0,
        1,
    )
    band = 0.72 + 0.28 * np.cos(
        np.deg2rad(np.linspace(-180, 180, h, dtype=np.float32)[:, None] * 2.0)
    )
    # 覆盖率从 1.2% 提到约 27%，alpha 均值约 0.14，接近参考 cumulus + cirrus 观感
    alpha = np.clip((density * band - 0.38) * 3.1, 0, 1) ** 1.35
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., 0] = 255
    rgba[..., 1] = 253
    rgba[..., 2] = 249
    rgba[..., 3] = (alpha * 255).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(OUT, optimize=True)
    print(
        f"[cloud] alpha mean={alpha.mean():.3f} frac>0.25={(alpha > 0.25).mean():.3f} "
        f"max={alpha.max():.2f} -> {OUT}"
    )


if __name__ == "__main__":
    main()
