#!/usr/bin/env python3
"""按参考项目 shaders.ts:1650-1799 精确重烘 4200 星场（B3）。

输出：focustrail_flutter/assets/globe/starfield.json
字段：[x, y, z, size, colorIndex, phase, isHero]
- 方向、尺寸、色温分段、银道面聚集与 65 颗四芒星芒 hero 星均与参考同种子 88123 一致。
- 参考中星点世界半径 r=22..54 只影响点尺寸，不影响屏幕方向；本文件保存单位方向。

用法：python tools/bake_globe_starfield.py
"""
from __future__ import annotations

import json
import math
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "focustrail_flutter" / "assets" / "globe" / "starfield.json"

COUNT = 4200
SEED = 88123


def main() -> None:
    s = SEED

    def rand() -> float:
        nonlocal s
        s = (s * 16807) % 2147483647
        return (s - 1) / 2147483646

    gal_n = (0.38, 0.80, -0.46)
    nl = math.sqrt(sum(v * v for v in gal_n))
    gal_n = tuple(v / nl for v in gal_n)
    # galU = (1,0,0) × galN, galV = galN × galU
    gal_u = (
        0.0 * gal_n[2] - 0.0 * gal_n[1],
        0.0 * gal_n[0] - 1.0 * gal_n[2],
        1.0 * gal_n[1] - 0.0 * gal_n[0],
    )
    ul = math.sqrt(sum(v * v for v in gal_u))
    gal_u = tuple(v / ul for v in gal_u)
    gal_v = (
        gal_n[1] * gal_u[2] - gal_n[2] * gal_u[1],
        gal_n[2] * gal_u[0] - gal_n[0] * gal_u[2],
        gal_n[0] * gal_u[1] - gal_n[1] * gal_u[0],
    )

    stars = []
    for i in range(COUNT):
        is_galactic = i < int(COUNT * 0.44)
        is_hero = i >= COUNT - 65
        if is_galactic and not is_hero:
            ang = rand() * math.pi * 2
            spread = (rand() + rand() + rand() - 1.5) * 0.28
            x = math.cos(ang) * gal_u[0] + math.sin(ang) * gal_v[0] + spread * gal_n[0]
            y = math.cos(ang) * gal_u[1] + math.sin(ang) * gal_v[1] + spread * gal_n[1]
            z = math.cos(ang) * gal_u[2] + math.sin(ang) * gal_v[2] + spread * gal_n[2]
        else:
            u = rand() * 2 - 1
            phi = rand() * math.pi * 2
            root = math.sqrt(max(0.0, 1 - u * u))
            x, y, z = root * math.cos(phi), u, root * math.sin(phi)
        n = math.sqrt(x * x + y * y + z * z)
        x, y, z = x / n, y / n, z / n

        pick = rand()
        if pick < 0.16:
            color = 0  # #a8cbff O/B
        elif pick < 0.42:
            color = 1  # #edf4ff A
        elif pick < 0.72:
            color = 2  # #fff5e4 G
        elif pick < 0.90:
            color = 3  # #ffd3a1 K
        else:
            color = 4  # #ffb58e M

        if is_hero:
            size = 8.5 + rand() * 7.5
        elif is_galactic:
            size = 0.7 + rand() ** 3.8 * 2.3
        else:
            size = 0.8 + rand() ** 3.4 * 3.1
        phase = rand() * math.pi * 2
        stars.append([
            round(x, 5),
            round(y, 5),
            round(z, 5),
            round(size, 4),
            color,
            round(phase, 4),
            1 if is_hero else 0,
        ])

    payload = {
        "count": COUNT,
        "seed": SEED,
        "galacticPlaneNormal": [round(v, 5) for v in gal_n],
        "colors": ["#a8cbff", "#edf4ff", "#fff5e4", "#ffd3a1", "#ffb58e"],
        "fields": ["x", "y", "z", "size", "colorIndex", "phase", "hero"],
        "stars": stars,
    }
    OUT.write_text(json.dumps(payload, separators=(",", ":")), encoding="utf-8")
    heroes = sum(1 for st in stars if st[6] == 1)
    print(f"[stars] {len(stars)} stars, {heroes} hero, seed {SEED} -> {OUT}")


if __name__ == "__main__":
    main()
