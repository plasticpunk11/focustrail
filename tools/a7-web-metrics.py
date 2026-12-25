#!/usr/bin/env python3
"""A7 Web 指标：probe 状态、交接窗口逐帧指标、2D 色板、控制台错误汇总。

用法：
    python tools/a7-web-metrics.py [webDir]

默认读取 docs/globe-baseline/a7/web/<viewport>/*.png、<viewport>/transition/*.jpg
与 walkthrough.json（A7-v2，含 `window.__a7` 快照与 rAF 采样），
输出 docs/globe-baseline/a7/web/metrics.json 与 docs/globe-baseline/a7/web-metrics.md。

口径：
- **状态来自 probe**（stage / zoom / mapZoom / handoffZoom），不再用亮度阈值推断；
- 交接连续性用 `transition/` 里 screencast 逐帧（~60fps）计算：
  相邻帧中心 64×64 平均色 ΔE2000（峰值 / 中位）、中心 192×192 相位相关位移（px）、
  窗口时长与 fade 单调性（来自 rAF 采样）；
- 2D 色板：03_flat 中心高频色 vs Storybook land/ocean/route ΔE2000（合成像素，只证明
  「落在色域内」，不是与参考工程逐像素比对）。
"""
from __future__ import annotations

import json
import math
import statistics
import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
WEB = Path(sys.argv[1]) if len(sys.argv) > 1 else REPO / 'docs/globe-baseline/a7/web'

LAND = (0xEE, 0xE4, 0xCD)
OCEAN = (0x69, 0xC2, 0xE0)
ROUTE = (0xF2, 0x8B, 0x30)
CASING = (0x7A, 0x3E, 0x10)

# 交接窗口验收（计划 §6.2）：300ms cross-dissolve + 1 帧容差。
HANDOFF_WINDOW_BUDGET_MS = 300
FRAME_TOLERANCE_MS = 20
CENTER_SHIFT_BUDGET_PX = 2.0


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lab(rgb) -> tuple[float, float, float]:
    r, g, b = [srgb_to_linear(v / 255.0) for v in rgb]
    x = r * 0.4124 + g * 0.3576 + b * 0.1805
    y = r * 0.2126 + g * 0.7152 + b * 0.0722
    z = r * 0.0193 + g * 0.1192 + b * 0.9505
    xn, yn, zn = 0.95047, 1.0, 1.08883

    def f(t: float) -> float:
        return t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116

    fx, fy, fz = f(x / xn), f(y / yn), f(z / zn)
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


def de2000(a, b) -> float:
    l1, a1, b1 = lab(a)
    l2, a2, b2 = lab(b)
    c1, c2 = math.hypot(a1, b1), math.hypot(a2, b2)
    cb = (c1 + c2) / 2
    g = 0.5 * (1 - math.sqrt(cb**7 / (cb**7 + 25**7)))
    a1p, a2p = (1 + g) * a1, (1 + g) * a2
    c1p, c2p = math.hypot(a1p, b1), math.hypot(a2p, b2)
    h1p = math.degrees(math.atan2(b1, a1p)) % 360
    h2p = math.degrees(math.atan2(b2, a2p)) % 360
    dl, dc = l2 - l1, c2p - c1p
    dh = h2p - h1p
    if c1p * c2p == 0:
        dh = 0
    elif dh > 180:
        dh -= 360
    elif dh < -180:
        dh += 360
    dh_term = 2 * math.sqrt(c1p * c2p) * math.sin(math.radians(dh / 2))
    lbp, cbp = (l1 + l2) / 2, (c1p + c2p) / 2
    if abs(h1p - h2p) <= 180:
        hbp = (h1p + h2p) / 2
    elif h1p + h2p < 360:
        hbp = (h1p + h2p + 360) / 2
    else:
        hbp = (h1p + h2p - 360) / 2
    t = (
        1
        - 0.17 * math.cos(math.radians(hbp - 30))
        + 0.24 * math.cos(math.radians(2 * hbp))
        + 0.32 * math.cos(math.radians(3 * hbp + 6))
        - 0.20 * math.cos(math.radians(4 * hbp - 63))
    )
    d_theta = 30 * math.exp(-(((hbp - 275) / 25) ** 2))
    rc = 2 * math.sqrt(cbp**7 / (cbp**7 + 25**7))
    sl = 1 + 0.015 * (lbp - 50) ** 2 / math.sqrt(20 + (lbp - 50) ** 2)
    sc, sh = 1 + 0.045 * cbp, 1 + 0.015 * cbp * t
    rt = -math.sin(math.radians(2 * d_theta)) * rc
    return math.sqrt(
        (dl / sl) ** 2
        + (dc / sc) ** 2
        + (dh_term / sh) ** 2
        + rt * (dc / sc) * (dh_term / sh)
    )


def mean_patch(img: Image.Image, box) -> tuple[float, float, float]:
    crop = img.crop(box).convert('RGB').resize((1, 1), Image.BOX)
    return crop.getpixel((0, 0))


def luminance(rgb) -> float:
    r, g, b = [srgb_to_linear(v / 255.0) for v in rgb]
    return 100 * (0.2126 * r + 0.7152 * g + 0.0722 * b)


def quantized_top(img: Image.Image, box, top=3):
    crop = img.crop(box).convert('RGB')
    crop.thumbnail((160, 160))
    counts = Counter()
    for px in crop.getdata():
        counts[(px[0] // 8 * 8, px[1] // 8 * 8, px[2] // 8 * 8)] += 1
    total = sum(counts.values()) or 1
    return [(color, round(n / total, 3)) for color, n in counts.most_common(top)]


def app_box(w: int, h: int):
    col = min(440, w)
    left = (w - col) // 2
    size = int(min(col, h) * 0.8)
    cx, cy = left + col // 2, h // 2
    return (cx - size // 2, cy - size // 2, cx + size // 2, cy + size // 2)


def phase_shift(prev_gray: np.ndarray, next_gray: np.ndarray) -> tuple[float, float, float]:
    """相位相关求平移（dx, dy, 峰值）；用于「交接时中心不位移」。"""
    win = np.outer(np.hanning(prev_gray.shape[0]), np.hanning(prev_gray.shape[1]))
    a = (prev_gray - prev_gray.mean()) * win
    b = (next_gray - next_gray.mean()) * win
    fa, fb = np.fft.fft2(a), np.fft.fft2(b)
    cross = fa * np.conj(fb)
    cross /= np.abs(cross) + 1e-12
    corr = np.fft.ifft2(cross).real
    idx = int(np.argmax(corr))
    dy, dx = np.unravel_index(idx, corr.shape)
    h, w = corr.shape
    if dy > h // 2:
        dy -= h
    if dx > w // 2:
        dx -= w
    return float(dx), float(dy), float(corr.flat[idx])


def analyze_transition(trans_dir: Path):
    frames = sorted(trans_dir.glob('*.jpg'), key=lambda p: int(p.stem.split('_')[-1]))
    if len(frames) < 2:
        return None
    rows = []
    prev_center = None
    prev_gray = None
    for frame in frames:
        img = Image.open(frame).convert('RGB')
        w, h = img.size
        center = mean_patch(
            img, (w // 2 - 32, h // 2 - 32, w // 2 + 32, h // 2 + 32)
        )
        band = mean_patch(
            img, (w // 2 - 32, int(h * 0.30), w // 2 + 32, int(h * 0.30) + 64)
        )
        shift = None
        crop = img.crop((w // 2 - 96, h // 2 - 96, w // 2 + 96, h // 2 + 96))
        gray = np.asarray(crop.convert('L'), dtype=np.float64)
        if prev_gray is not None:
            dx, dy, peak = phase_shift(prev_gray, gray)
            shift = {'dx': round(dx, 2), 'dy': round(dy, 2), 'peak': round(peak, 3)}
        rows.append(
            {
                'file': frame.name,
                't': int(frame.stem.split('_')[-1]),
                'centerRGB': [round(v) for v in center],
                'bandRGB': [round(v) for v in band],
                'centerDeltaE_prev': None
                if prev_center is None
                else round(de2000(prev_center, center), 2),
                'bandDeltaE_prev': None,
                'shift': shift,
                'centerLum': round(luminance(center), 1),
            }
        )
        if len(rows) > 1:
            rows[-1]['bandDeltaE_prev'] = round(
                de2000(rows[-2]['bandRGB'], rows[-1]['bandRGB']), 2
            )
        prev_center = center
        prev_gray = gray
    deltas = [r['centerDeltaE_prev'] for r in rows if r['centerDeltaE_prev'] is not None]
    shifts = [
        math.hypot(r['shift']['dx'], r['shift']['dy'])
        for r in rows
        if r['shift'] is not None
    ]
    span_ms = rows[-1]['t'] - rows[0]['t']
    return {
        'frameCount': len(rows),
        'sufficientForPerFrame': len(rows) >= 4 and (span_ms / max(1, len(rows) - 1)) <= 40,
        'spanMs': span_ms,
        'fps': round((len(rows) - 1) / (span_ms / 1000), 1) if span_ms else None,
        'centerDeltaE': {
            'peak': round(max(deltas), 2) if deltas else None,
            'median': round(statistics.median(deltas), 2) if deltas else None,
        },
        'bandDeltaE': {
            'peak': round(
                max(r['bandDeltaE_prev'] for r in rows if r['bandDeltaE_prev'] is not None),
                2,
            )
            if len(rows) > 1
            else None
        },
        'centerShiftPx': {
            'peak': round(max(shifts), 2) if shifts else None,
            'median': round(statistics.median(shifts), 2) if shifts else None,
        },
        'frames': rows,
    }


def fade_window(result):
    """交接窗口的应用内逐帧时间线（probe 每帧一条，权威于 rAF 轮询）。"""
    timeline = result.get('timeline') or []
    if len(timeline) < 3:
        return None
    fades = [p['fade'] for p in timeline if isinstance(p.get('fade'), (int, float))]
    if len(fades) < 3:
        return None
    monotone = all(b <= a + 0.002 for a, b in zip(fades, fades[1:]))
    span = timeline[-1]['t'] - timeline[0]['t']
    gaps = [b['t'] - a['t'] for a, b in zip(timeline, timeline[1:])]
    # 300ms 过渡在 <10fps 的环境里只跨 1 帧：采样里没有任何中间值。
    collapsed = not any(0.05 < f < 0.95 for f in fades)
    return {
        'samples': len(fades),
        'first': fades[0],
        'last': fades[-1],
        'monotoneNonIncreasing': monotone,
        'collapsedToOneFrame': collapsed,
        'windowSpanMs': span,
        'frameGapMs': {
            'median': round(statistics.median(gaps), 1) if gaps else None,
            'max': max(gaps) if gaps else None,
        },
        'min': round(min(fades), 3),
        'max': round(max(fades), 3),
    }


def handoff_metrics(result):
    """交接瞬间的相机一致性 + 交接后漂移（Web 平台视图的原生滚轮副作用）。"""
    timeline = result.get('timeline') or []
    event = result.get('handoffEvent') or {}
    flat = [p for p in timeline if p.get('stage') == 'flat']
    instant = None
    drift = None
    if flat:
        first = flat[0]
        if isinstance(first.get('zoom'), (int, float)) and isinstance(
            first.get('mapZoom'), (int, float)
        ):
            instant = round(first['mapZoom'] - first['zoom'], 3)
        diffs = [
            abs(p['mapZoom'] - p['zoom'])
            for p in flat
            if isinstance(p.get('zoom'), (int, float))
            and isinstance(p.get('mapZoom'), (int, float))
        ]
        drift = round(max(diffs), 3) if diffs else None
    converge_frames = None
    if isinstance(event.get('zoom'), (int, float)):
        index = 0
        for p in timeline:
            if p.get('stage') != 'flat' or not isinstance(p.get('mapZoom'), (int, float)):
                continue
            index += 1
            if abs(p['mapZoom'] - event['zoom']) <= 0.01:
                converge_frames = index
                break
    return {
        'zoom3dAtHandoff': event.get('zoom'),
        'mapZoomAtHandoffEvent': event.get('mapZoom'),
        'first2dFrameZoomError': instant,
        'cameraConvergeFrames': converge_frames,
        'postHandoffDriftZoom': drift,
        'flatFrames': len(flat),
    }


def analyze_viewport(result, dir_path: Path):
    tag = result.get('tag') or dir_path.name
    probe_frames = result.get('frameProbes') or []
    frames = []
    prev_center = None
    max_jump = (0.0, None)
    for frame in sorted(dir_path.glob('*.png')):
        if frame.name.startswith('_'):
            continue
        img = Image.open(frame).convert('RGB')
        w, h = img.size
        col = min(440, w)
        left = (w - col) // 2
        cy = int(h * 0.34)
        corner = mean_patch(img, (left + 6, cy, left + 42, cy + 36))
        center = mean_patch(img, (w // 2 - 32, h // 2 - 32, w // 2 + 32, h // 2 + 32))
        probe_entry = next(
            (p['probe'] for p in probe_frames if p['name'] == frame.stem), None
        )
        jump = de2000(prev_center, center) if prev_center else 0.0
        if jump > max_jump[0]:
            max_jump = (jump, frame.name)
        frames.append(
            {
                'frame': frame.name,
                'stage': (probe_entry or {}).get('stage'),
                'zoom': (probe_entry or {}).get('zoom'),
                'mapZoom': (probe_entry or {}).get('mapZoom'),
                'fade': (probe_entry or {}).get('fade'),
                'cornerLum': round(luminance(corner), 1),
                'centerRGB': [round(v) for v in center],
                'centerDeltaE_prev': round(jump, 2),
            }
        )
        prev_center = center

    # 交接帧：probe 里第一张 stage=flat 的静帧（及其前一帧）。
    handoff = None
    for i in range(1, len(frames)):
        if frames[i - 1]['stage'] == 'globe' and frames[i]['stage'] == 'flat':
            handoff = {
                'from': frames[i - 1]['frame'],
                'to': frames[i]['frame'],
                'centerDeltaE': frames[i]['centerDeltaE_prev'],
                'zoom3d': frames[i - 1]['zoom'],
                'mapZoom': frames[i]['mapZoom'],
                'source': 'probe',
            }
            break
    if handoff is None:
        zoom_rows = [r for r in frames if r['frame'].startswith('02_zoom_in')]
        for i in range(1, len(zoom_rows)):
            if zoom_rows[i - 1]['cornerLum'] < 58 <= zoom_rows[i]['cornerLum']:
                handoff = {
                    'from': zoom_rows[i - 1]['frame'],
                    'to': zoom_rows[i]['frame'],
                    'centerDeltaE': zoom_rows[i]['centerDeltaE_prev'],
                    'source': 'pixel-fallback',
                }
                break

    palette = None
    flat = next((p for p in sorted(dir_path.glob('*.png')) if p.name.startswith('03_flat')), None)
    if flat is not None:
        img = Image.open(flat).convert('RGB')
        w, h = img.size
        top = quantized_top(img, app_box(w, h), top=3)
        palette = {
            'topColors': [
                {
                    'rgb': list(color),
                    'share': share,
                    'dE_land': round(de2000(color, LAND), 1),
                    'dE_ocean': round(de2000(color, OCEAN), 1),
                    'dE_route': round(de2000(color, ROUTE), 1),
                    'dE_casing': round(de2000(color, CASING), 1),
                }
                for color, share in top
            ]
        }

    trans_dir = dir_path / 'transition'
    transition = analyze_transition(trans_dir) if trans_dir.is_dir() else None
    fade = fade_window(result)
    handoff_metric = handoff_metrics(result)

    event = result.get('handoffEvent') or {}

    loaded = (result.get('enterProbe') or {}).get('loadedMs')
    final = result.get('finalProbe') or {}

    return {
        'viewport': tag,
        'frames': frames,
        'handoff': handoff,
        'maxCenterJump': {'deltaE': round(max_jump[0], 2), 'frame': max_jump[1]},
        'flatPalette': palette,
        'probe': {
            'available': bool((result.get('summary') or {}).get('probeAvailable')),
            'loadedMs': None if loaded is None else round(float(loaded), 1),
            'frameMs': final.get('frameMs'),
            'tier': final.get('tier'),
            'dayTextureWidth': final.get('dayTextureWidth'),
            'dpr': (result.get('summary') or {}).get('dpr'),
            'handoffZoom': event.get('zoom'),
            'mapZoomAtHandoffEvent': event.get('mapZoom'),
            'first2dFrameZoomError': handoff_metric['first2dFrameZoomError'],
            'cameraConvergeFlatFrames': handoff_metric['cameraConvergeFrames'],
            'postHandoffDriftZoom': handoff_metric['postHandoffDriftZoom'],
            'handoffs': final.get('handoffs'),
            'screencastError': result.get('screencastError'),
        },
        'transition': transition,
        'fadeWindow': fade,
        'handoffMetrics': handoff_metric,
        'errors': result.get('errors') or [],
    }


def main() -> None:
    report = {'root': str(WEB), 'viewports': []}
    walk = WEB / 'walkthrough.json'
    results_by_tag = {}
    if walk.exists():
        data = json.loads(walk.read_text(encoding='utf-8'))
        report['consoleErrors'] = data.get('errors', [])
        report['generatedAt'] = data.get('generatedAt')
        results_by_tag = {r.get('tag'): r for r in data.get('results', [])}
    for dir_path in sorted(p for p in WEB.iterdir() if p.is_dir()):
        if not any(dir_path.glob('*.png')):
            continue
        report['viewports'].append(
            analyze_viewport(results_by_tag.get(dir_path.name, {}), dir_path)
        )

    out = WEB / 'metrics.json'
    out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')

    lines = ['# A7 Web 截图 / probe 指标（自动生成）', '']
    lines.append(f"- 根目录：`{WEB.relative_to(REPO)}`")
    if report.get('generatedAt'):
        lines.append(f"- 走查时间：{report['generatedAt']}")
    app_errors = [
        e for e in report.get('consoleErrors', []) if '[boot]' not in e
    ]
    boot_notes = [e for e in report.get('consoleErrors', []) if '[boot]' in e]
    lines.append(
        f"- 控制台/请求错误（不含 harness 记录）：{len(app_errors)}；harness 提示：{len(boot_notes)}"
    )
    lines.append('')
    lines.append('## 交接（probe）')
    lines.append('')
    lines.append(
        '| 视口 | probe | loadedMs | frameMs | tier | handoffZoom | 首帧 2D zoom 偏差 | 相机收敛 | 交接后漂移 | 静帧 ΔE（粗检） | 时间线 |'
    )
    lines.append('|---|---|---|---|---|---|---|---|---|---|---|')
    for vp in report['viewports']:
        p = vp['probe']
        ho = vp['handoff'] or {}
        fade = vp['fadeWindow'] or {}
        hm = vp.get('handoffMetrics') or {}
        lines.append(
            '| {} | {} | {} | {} | {} | {} | {} | {} | {} | {} |'.format(
                vp['viewport'],
                '✅' if p['available'] else '—',
                p['loadedMs'] if p['loadedMs'] is not None else '-',
                p['frameMs'] if p['frameMs'] is not None else '-',
                p['tier'] or '-',
                p['handoffZoom'] if p['handoffZoom'] is not None else ho.get('zoom3d', '-'),
                hm.get('first2dFrameZoomError', '-'),
                f"第 {hm['cameraConvergeFrames']} 个 2D 帧"
                if hm.get('cameraConvergeFrames') is not None
                else '-',
                hm.get('postHandoffDriftZoom', '-'),
                f"{ho.get('from', '-')} → {ho.get('to', '-')}（ΔE {ho.get('centerDeltaE', '-')}）",
                f"{fade.get('samples', '-')} 帧 / {fade.get('windowSpanMs', '-')} ms",
            )
        )
    drifts = [
        (vp['viewport'], (vp.get('handoffMetrics') or {}).get('postHandoffDriftZoom') or 0)
        for vp in report['viewports']
    ]
    if any(abs(d) > 0.05 for _, d in drifts):
        lines.append('')
        lines.append(
            '> 注：`交接后漂移` 是 **Web 预览** 的平台视图副作用——`maplibre_gl_web` 的 `buildView` 忽略 '
            '`gestureRecognizers`（`maplibre_gl_web-0.28.1/lib/src/maplibre_web_gl_platform.dart`），'
            '藏在 3D 下面的 2D 地图仍接收原生滚轮事件并在交接后继续惯量缩放；'
            '移动端平台视图走纹理层、触摸只进 Flutter，不受影响（真机待验）。'
        )
    lines.append('')
    lines.append('## 交接窗口 screencast 帧（受预览环境帧率限制）')
    lines.append('')
    lines.append(
        '| 视口 | 帧数 | 实测 fps | 中心 ΔE 峰值 | 中心 ΔE 中位 | 中带 ΔE 峰值 | 中心位移峰值 | fade 单调 | 300ms 内跨 1 帧 |'
    )
    lines.append('|---|---|---|---|---|---|---|---|---|')
    for vp in report['viewports']:
        t = vp.get('transition')
        if not t:
            lines.append(f"| {vp['viewport']} | - | - | - | - | - | - | - | - |")
            continue
        fade = vp.get('fadeWindow') or {}
        lines.append(
            '| {} | {} | {} | {} | {} | {} | {} | {} | {} |'.format(
                vp['viewport'],
                t['frameCount'],
                t['fps'],
                t['centerDeltaE']['peak'],
                t['centerDeltaE']['median'],
                t['bandDeltaE']['peak'],
                t['centerShiftPx']['peak'],
                '✅' if fade.get('monotoneNonIncreasing') else '❌',
                '是' if fade.get('collapsedToOneFrame') else '否',
            )
        )
    lines.append('')
    lines.append('## 2D 色板（03_flat 中心区高频色）')
    for vp in report['viewports']:
        pal = vp.get('flatPalette')
        if not pal:
            continue
        lines.append('')
        lines.append(f"### {vp['viewport']}")
        lines.append(
            '| RGB | 占比 | ΔE vs 陆地 | ΔE vs 海 | ΔE vs 路线 | ΔE vs 描边 |'
        )
        lines.append('|---|---|---|---|---|---|')
        for c in pal['topColors']:
            lines.append(
                f"| {tuple(c['rgb'])} | {c['share']:.1%} | {c['dE_land']} | "
                f"{c['dE_ocean']} | {c['dE_route']} | {c['dE_casing']} |"
            )
    lines.append('')
    lines.append('## 静帧跳变（粗检，仅用于发现闪烁）')
    lines.append('')
    lines.append('| 视口 | 最大相邻帧中心 ΔE | 帧 |')
    lines.append('|---|---|---|')
    for vp in report['viewports']:
        lines.append(
            f"| {vp['viewport']} | {vp['maxCenterJump']['deltaE']} | {vp['maxCenterJump']['frame']} |"
        )
    (WEB.parent / 'web-metrics.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print('\n'.join(lines))


if __name__ == '__main__':
    main()
