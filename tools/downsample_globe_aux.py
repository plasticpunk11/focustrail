#!/usr/bin/env python3
"""Generate the 1K globe auxiliary textures from their 2K sources.

B6 uses 1K normal/data/dark maps for the medium/low texture tiers, so the web
and mobile first screen loads ~1.1 MB less than the 2K auxiliary maps. The
normal map is re-normalized after Lanczos downsampling so its RGB still
decodes to unit vectors.

Usage:
    python tools/downsample_globe_aux.py
"""

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "focustrail_flutter" / "assets" / "globe"

# (source, output, kind)
TEXTURES = [
    ("earth_normal_2k.png", "earth_normal_1k.png", "normal"),
    ("earth_data_2k.png", "earth_data_1k.png", "data"),
    ("earth_dark_2k.jpg", "earth_dark_1k.jpg", "dark"),
]


def downsample(source: Path, output: Path, kind: str) -> None:
    image = Image.open(source)
    small = image.resize((1024, 1024), Image.LANCZOS)
    if kind == "normal":
        vector = np.asarray(small).astype(np.float32) / 127.5 - 1.0
        length = np.linalg.norm(vector, axis=2, keepdims=True)
        vector = vector / np.maximum(length, 1e-6)
        small = Image.fromarray(
            ((vector * 0.5 + 0.5) * 255).clip(0, 255).astype(np.uint8),
            "RGB",
        )
        small.save(output, optimize=True)
    elif kind == "dark":
        small.save(output, quality=92, optimize=True)
    else:
        small.save(output, optimize=True)
    print(f"{output.name}: {output.stat().st_size / 1024:.0f} KiB")


def main() -> None:
    for source, output, kind in TEXTURES:
        downsample(ROOT / source, ROOT / output, kind)


if __name__ == "__main__":
    main()
