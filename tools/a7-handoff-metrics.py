#!/usr/bin/env python3
"""A7 交接投影残差：同一中心/尺度下，3D 透视球面与 2D Web Mercator 的像素偏移。

用途：给计划 §1.2「中心 ±5° ≤3px、外围记录 ±10/20/30°」与 §6.5「clamp 自适应」
提供可复跑数值。
口径与实现一致（`lib/features/explore/globe/globe_transition.dart`）：
- 3D：`GlobeCamera`（lat/lon/distance/fov），`GlobeProjection` 的射线透视投影；
- 2D：MapLibre 512px 基准瓦片的 Web Mercator，`z = log2(2π·cosφ·h/(1024·(d−1)·tan(fov/2)))`；
- 交接 zoom：`min(clamp(clarity, fit+0.35, fit+0.85), max(residualBound, fit+0.35))`，
  其中 `residualBound` 是中心 ±5° 残差 ≤3px 的最大 zoom（二分，与 Dart 同式）。

用法：python tools/a7-handoff-metrics.py
输出：docs/globe-baseline/a7/handoff-residuals.json + 终端表
"""
from __future__ import annotations

import json
import math
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / 'docs/globe-baseline/a7/handoff-residuals.json'

FOV = 40.0
MIN_GLIDE = 0.35
MAX_GLIDE = 0.85
BUDGET_PX = 3.0
GLOBAL_DISTANCE = 3.68
MIN_DISTANCE = 1.11
MAX_DISTANCE = 6.2


def lat_lon_to_vec(lat: float, lon: float):
    phi = math.radians(90.0 - lat)
    theta = math.radians(lon + 180.0)
    return (
        -math.sin(phi) * math.cos(theta),
        math.cos(phi),
        math.sin(phi) * math.sin(theta),
    )


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def mul(a, s):
    return (a[0] * s, a[1] * s, a[2] * s)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return (
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    )


def norm(a):
    n = math.sqrt(dot(a, a)) or 1.0
    return (a[0] / n, a[1] / n, a[2] / n)


def safe_lat(lat: float) -> float:
    return max(-82.0, min(82.0, lat))


def zoom_for_distance(d: float, h: float, lat: float) -> float:
    cos_lat = math.cos(math.radians(safe_lat(lat)))
    return math.log2(
        2 * math.pi * cos_lat * h / (1024 * (d - 1) * math.tan(math.radians(FOV / 2)))
    )


def distance_for_zoom(z: float, h: float, lat: float) -> float:
    cos_lat = math.cos(math.radians(safe_lat(lat)))
    d = 1 + 2 * math.pi * cos_lat * h / (1024 * 2**z * math.tan(math.radians(FOV / 2)))
    return min(MAX_DISTANCE, max(MIN_DISTANCE, d))


def project_3d(lat: float, lon: float, lat0: float, lon0: float, d: float, w: float, h: float):
    forward = norm(lat_lon_to_vec(lat0, lon0))
    right = norm(cross((0.0, 1.0, 0.0), forward))
    up = norm(cross(forward, right))
    eye = mul(forward, d)
    focal = (h / 2) / math.tan(math.radians(FOV / 2))
    v = sub(lat_lon_to_vec(lat, lon), eye)
    depth = -dot(v, forward)
    if depth <= 0.02:
        return None
    k = focal / depth
    return (w / 2 + dot(v, right) * k, h / 2 - dot(v, up) * k)


def merc_x(lon: float) -> float:
    return (lon + 180.0) / 360.0


def merc_y(lat: float) -> float:
    s = math.sin(math.radians(max(-85.05112878, min(85.05112878, lat))))
    return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)


def project_2d(lat: float, lon: float, lat0: float, lon0: float, z: float, w: float, h: float):
    world = 512.0 * 2**z
    return (
        (merc_x(lon) - merc_x(lon0)) * world + w / 2,
        (merc_y(lat) - merc_y(lat0)) * world + h / 2,
    )


def residual_at(z: float, lat: float, w: float, h: float, dlat: float = 5.0, dlon: float = 5.0):
    """中心 ±dlat/dlon 处 3D↔2D 残差（px），取四个方向的最坏值。"""
    d = distance_for_zoom(z, h, lat)
    worst = 0.0
    for sign_lat in (1, -1):
        for sign_lon in (1, -1):
            la, lo = lat + sign_lat * dlat, sign_lon * dlon
            p3 = project_3d(la, lo, lat, 0.0, d, w, h)
            if p3 is None:
                return float('inf')
            p2 = project_2d(la, lo, lat, 0.0, z, w, h)
            worst = max(worst, math.hypot(p2[0] - p3[0], p2[1] - p3[1]))
    return worst


def fit_distance(w: float, h: float) -> float:
    radius = 0.45 * min(w, h)
    s = radius * math.tan(math.radians(FOV / 2)) / (h / 2)
    d = 1 / math.sin(math.atan(s))
    return min(MAX_DISTANCE, max(GLOBAL_DISTANCE, d))


def residual_bound_zoom(lat: float, w: float, h: float) -> float:
    """中心 ±5° 残差 ≤BUDGET_PX 的最大 zoom；不可达时返回滑行段下限。"""
    fit_z = zoom_for_distance(fit_distance(w, h), h, lat)
    lower = fit_z + MIN_GLIDE
    upper = min(fit_z + MAX_GLIDE, max(zoom_for_distance(MIN_DISTANCE, h, lat), lower))
    if upper <= lower:
        return lower
    if residual_at(lower, lat, w, h) > BUDGET_PX:
        return lower
    if residual_at(upper, lat, w, h) <= BUDGET_PX:
        return upper
    lo, hi = lower, upper
    for _ in range(24):
        mid = (lo + hi) / 2
        if residual_at(mid, lat, w, h) <= BUDGET_PX:
            lo = mid
        else:
            hi = mid
    return lo


def run_case(w: float, h: float, lat0: float, dpr: float, tex: int, lon0: float = 74.0):
    d = fit_distance(w, h)
    fit_z = zoom_for_distance(d, h, lat0)
    clarity_d = 1 + dpr * math.pi * h * math.cos(math.radians(safe_lat(lat0))) / (
        tex * math.tan(math.radians(FOV / 2))
    )
    clarity_z = zoom_for_distance(clarity_d, h, lat0)
    lower = fit_z + MIN_GLIDE
    clarity_handoff = min(max(clarity_z, lower), fit_z + MAX_GLIDE)
    bound = residual_bound_zoom(lat0, w, h)
    handoff_z = min(clarity_handoff, max(bound, lower))
    handoff_d = distance_for_zoom(handoff_z, h, lat0)
    rows = []
    for dlon in (5, 10, 20, 30):
        for dlat in (5, 10, 20, 30):
            p3 = project_3d(lat0 + dlat, lon0 + dlon, lat0, lon0, handoff_d, w, h)
            p2 = project_2d(lat0 + dlat, lon0 + dlon, lat0, lon0, handoff_z, w, h)
            if p3 is None:
                continue
            rows.append(
                {
                    'dlat': dlat,
                    'dlon': dlon,
                    'dx': round(p2[0] - p3[0], 2),
                    'dy': round(p2[1] - p3[1], 2),
                    'dist': round(math.hypot(p2[0] - p3[0], p2[1] - p3[1]), 2),
                }
            )
    center5 = residual_at(handoff_z, lat0, w, h)
    return {
        'viewport': f'{int(w)}x{int(h)}',
        'lat': lat0,
        'dpr': dpr,
        'dayTextureWidth': tex,
        'initialDistance': round(d, 3),
        'fitZoom': round(fit_z, 3),
        'clarityDistance': round(clarity_d, 3),
        'clarityZoom': round(clarity_z, 3),
        'clarityHandoffZoom': round(clarity_handoff, 3),
        'residualBoundZoom': round(bound, 3),
        'handoffZoom': round(handoff_z, 3),
        'handoffDistance': round(handoff_d, 3),
        'center5ResidualPx': round(center5, 2),
        'budgetReachable': bool(bound > lower + 1e-9),
        'points': rows,
        'center5Max': round(
            max(
                (r['dist'] for r in rows if r['dlat'] <= 5 and r['dlon'] <= 5),
                default=center5,
            ),
            2,
        ),
        'outer30': next(
            (r['dist'] for r in rows if r['dlat'] == 30 and r['dlon'] == 30), None
        ),
    }


def main() -> None:
    cases = [
        run_case(440, 900, 26, 1, 4096),
        run_case(1440, 900, 26, 1, 4096),
        run_case(390, 844, 26, 1, 2048),
        run_case(1000, 700, 26, 1, 2048),
        run_case(440, 900, 60, 1, 4096),
    ]
    sweep = []
    for lat in (0, 26, 40, 50, 60, 65, 70, 75, 82):
        row = run_case(440, 900, lat, 1, 4096)
        sweep.append(
            {
                'lat': float(lat),
                'fitZoom': row['fitZoom'],
                'handoffZoom': row['handoffZoom'],
                'handoffDistance': row['handoffDistance'],
                'center5ResidualPx': row['center5ResidualPx'],
                'budgetReachable': row['budgetReachable'],
            }
        )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(
        json.dumps({'cases': cases, 'latitudeSweep': sweep}, ensure_ascii=False, indent=2),
        encoding='utf-8',
    )
    print(
        f"{'viewport':12s} {'lat':>4s} {'handoffZ':>9s} {'handoffD':>9s}"
        f" {'center5':>8s} {'±30°':>7s} {'bound':>7s} {'reach':>6s}"
    )
    for c in cases:
        print(
            f"{c['viewport']:12s} {c['lat']:4d} {c['handoffZoom']:9.3f} {c['handoffDistance']:9.3f}"
            f" {c['center5ResidualPx']:8.2f} {c['outer30'] or 0:7.2f}"
            f" {c['residualBoundZoom']:7.3f} {str(c['budgetReachable']):>6s}"
        )
    print()
    print(f"{'lat':>4s} {'fitZ':>7s} {'handoffZ':>9s} {'center5':>8s} {'reach':>6s}")
    for s in sweep:
        print(
            f"{s['lat']:4.0f} {s['fitZoom']:7.3f} {s['handoffZoom']:9.3f}"
            f" {s['center5ResidualPx']:8.2f} {str(s['budgetReachable']):>6s}"
        )
    print(f'-> {OUT.relative_to(REPO)}')


if __name__ == '__main__':
    main()
