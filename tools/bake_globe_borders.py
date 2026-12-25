#!/usr/bin/env python3
"""烘焙 Natural Earth 50m 国界 / 海岸线为球面线资产。

来源：`world-atlas/countries-50m.json`（TopoJSON，Natural Earth 1:50m，公有领域）。
参考项目 `src/globe/vectorBorders.ts` 同样用它生成 borders / coastlines 两套线：

- 共享弧（同一弧被两个不同国家引用，且双方地理相邻）→ 国界（opacity 0.34）
- 独占弧（只被一个国家引用）→ 海岸线（opacity 0.24）

合规：Natural Earth 把台湾列为独立 country feature。按
`docs/explore-cinematic-globe-migration-plan.md` §7，烘焙前把 TW(158) 并入 CN(156)：
台湾岛的弧只会落入海岸线层，不会被画成国界；香港/澳门在 50m 数据中不是独立 feature。

兜底：若某条「共享弧」其实不在双方各自的范围内（数据错挂），降级为海岸线，
避免把海岸线画成国界。

用法：
    python tools/bake_globe_borders.py \
        --input <path>/countries-50m.json \
        --out focustrail_flutter/assets/globe/borders_ne50m.bin

输出格式（小端）：
    magic  4s   b'FTB1'
    version u16 = 1
    reserved u16 = 0
    borderPolylineCount u32
    coastPolylineCount u32
    border polylines, then coast polylines:
        pointCount u32
        points: pointCount × (lonQ u16, latQ u16)
        lon = lonQ / 65535 * 360 - 180
        lat = latQ / 65535 * 180 - 90
"""
from __future__ import annotations

import argparse
import json
import struct
from pathlib import Path

# Natural Earth / world-atlas 的 country id：台湾并入中国（合规要求）。
ID_MERGE = {"158": "156"}


def decode_arcs(topology: dict) -> list[list[tuple[float, float]]]:
    transform = topology.get("transform")
    if transform:
        sx, sy = transform["scale"]
        tx, ty = transform["translate"]
    else:
        sx = sy = 1.0
        tx = ty = 0.0
    arcs: list[list[tuple[float, float]]] = []
    for arc in topology["arcs"]:
        x = y = 0
        pts: list[tuple[float, float]] = []
        for dx, dy in arc:
            x += dx
            y += dy
            pts.append((x * sx + tx, y * sy + ty))
        arcs.append(pts)
    return arcs


def arc_index(ref: int) -> int:
    """TopoJSON 弧引用：非负=正向 arc i；负数=反向 arc (~i) = -i-1。"""
    return ref if ref >= 0 else ~ref


def country_arcs(topology: dict) -> dict[str, list[int]]:
    """country id → 它引用的 arc 索引（反向后归一，去重）。"""
    result: dict[str, list[int]] = {}
    for geom in topology["objects"]["countries"]["geometries"]:
        cid = str(geom.get("id", ""))
        polys = [geom["arcs"]] if geom["type"] == "Polygon" else geom["arcs"]
        seen = result.setdefault(cid, [])
        for poly in polys:
            for ring in poly:
                for ref in ring:
                    idx = arc_index(ref)
                    if idx not in seen:
                        seen.append(idx)
    return result


def arc_boxes(
    arcs: list[list[tuple[float, float]]],
) -> list[tuple[float, float, float, float]]:
    boxes: list[tuple[float, float, float, float]] = []
    for arc in arcs:
        if not arc:
            boxes.append((0.0, 0.0, 0.0, 0.0))
            continue
        lons = [p[0] for p in arc]
        lats = [p[1] for p in arc]
        boxes.append((min(lons), min(lats), max(lons), max(lats)))
    return boxes


def bbox_excluding(
    cid: str,
    idx: int,
    country_idxs: dict[str, list[int]],
    boxes: list[tuple[float, float, float, float]],
) -> tuple[float, float, float, float] | None:
    """国家包围盒（排除当前弧）：用于判断共享弧的另一方是否真的相邻。"""
    west, south, east, north = 180.0, 90.0, -180.0, -90.0
    found = False
    for other in country_idxs.get(cid, []):
        if other == idx:
            continue
        b = boxes[other]
        west, south = min(west, b[0]), min(south, b[1])
        east, north = max(east, b[2]), max(north, b[3])
        found = True
    return (west, south, east, north) if found else None


def inside_box(
    arc: list[tuple[float, float]],
    box: tuple[float, float, float, float] | None,
    tol: float = 2.0,
) -> bool:
    if box is None:
        return False
    west, south, east, north = box
    return any(
        west - tol <= lon <= east + tol and south - tol <= lat <= north + tol
        for lon, lat in arc
    )


def arc_usage(
    topology: dict, arcs: list[list[tuple[float, float]]]
) -> tuple[dict[int, set[str]], dict[int, set[str]], int]:
    """返回 (raw_usage, usage, rejected)。

    - raw_usage：原始 country id 集合（含 158/156 区分）；
    - usage：按 ID_MERGE 归一后的国家集合，用于判定国界/海岸线；
    - rejected：因共享方地理不相邻而降级的错挂弧数量。
    """
    raw: dict[int, set[str]] = {}
    for cid, idxs in country_arcs(topology).items():
        for idx in idxs:
            raw.setdefault(idx, set()).add(cid)

    usage = {idx: {ID_MERGE.get(c, c) for c in ids} for idx, ids in raw.items()}
    country_idxs = country_arcs(topology)
    boxes = arc_boxes(arcs)

    rejected = 0
    for idx, ids in list(usage.items()):
        if len(ids) < 2:
            continue
        # 共享弧必须落在双方「其余弧」的包围盒附近，否则判定为数据错挂。
        owners = [
            cid
            for cid in raw[idx]
            if inside_box(arcs[idx], bbox_excluding(cid, idx, country_idxs, boxes))
        ]
        if len(owners) < 2:
            keep = owners[0] if owners else sorted(raw[idx])[0]
            usage[idx] = {ID_MERGE.get(keep, keep)}
            rejected += 1
    return raw, usage, rejected


def split_antimeridian(
    pts: list[tuple[float, float]],
) -> list[list[tuple[float, float]]]:
    parts: list[list[tuple[float, float]]] = []
    current: list[tuple[float, float]] = []
    for lon, lat in pts:
        if current and abs(lon - current[-1][0]) > 180:
            if len(current) > 1:
                parts.append(current)
            current = []
        current.append((lon, lat))
    if len(current) > 1:
        parts.append(current)
    return parts


def quantize(lon: float, lat: float) -> tuple[int, int]:
    lon = max(-180.0, min(180.0, lon))
    lat = max(-90.0, min(90.0, lat))
    lon_q = int(round((lon + 180.0) / 360.0 * 65535))
    lat_q = int(round((lat + 90.0) / 180.0 * 65535))
    return lon_q, lat_q


def encode_polylines(polylines: list[list[tuple[float, float]]]) -> bytes:
    chunks: list[bytes] = []
    for line in polylines:
        chunks.append(struct.pack("<I", len(line)))
        for lon, lat in line:
            chunks.append(struct.pack("<HH", *quantize(lon, lat)))
    return b"".join(chunks)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, help="countries-50m.json")
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    topology = json.loads(Path(args.input).read_text(encoding="utf-8"))
    arcs = decode_arcs(topology)
    raw, usage, rejected = arc_usage(topology, arcs)

    tw_arcs = [idx for idx, ids in raw.items() if "158" in ids]
    if not tw_arcs:
        raise SystemExit("compliance check failed: no Taiwan arc found")
    tw_borders = [idx for idx in tw_arcs if len(usage[idx]) >= 2]
    if tw_borders:
        raise SystemExit(
            f"compliance check failed: Taiwan arcs classified as border: {tw_borders}"
        )

    border: list[list[tuple[float, float]]] = []
    coast: list[list[tuple[float, float]]] = []
    for idx, countries in usage.items():
        target = border if len(countries) >= 2 else coast
        for part in split_antimeridian(arcs[idx]):
            target.append(part)

    header = struct.pack("<4sHHII", b"FTB1", 1, 0, len(border), len(coast))
    payload = header + encode_polylines(border) + encode_polylines(coast)

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(payload)

    print(
        f"compliance: {len(tw_arcs)} Taiwan arcs -> coastline only; "
        f"rejected {rejected} mis-referenced shared arcs"
    )
    print(
        f"borders: {len(border)} polylines / {sum(len(p) for p in border)} pts; "
        f"coastlines: {len(coast)} polylines / {sum(len(p) for p in coast)} pts; "
        f"{len(payload) / 1024:.1f} KiB -> {out}"
    )


if __name__ == "__main__":
    main()
