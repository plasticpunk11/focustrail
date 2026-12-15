'use client';

import { useEffect, useRef, useState } from 'react';
import 'maplibre-gl/dist/maplibre-gl.css';

type Milestone = { name: string; km: number };
type Landmark = {
  name: string;
  kind?: string;
  lat: number;
  lng: number;
  eleM?: number;
};
export type FocusRoute = {
  id: string;
  name: string;
  region: string;
  distanceKm: number;
  coords: [number, number][];
  milestones: Milestone[];
  landmarks: Landmark[];
};

/* ===== 与 focus_map.html 保持一致的参数（真 3D 唯一真源） ===== */
const AWS_DEM =
  'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png';
const TILE_STYLE = 'https://tiles.openfreemap.org/styles/liberty';
const PITCH = 55; // §5：pitch 55°
const EXAGGERATION = 1.2; // §5：exaggeration 1.2
const toR = Math.PI / 180;

const GLYPH: Record<string, string> = {
  peak: '▲',
  water: '≈',
  pass: '◆',
  town: '●',
};

function hav(a: [number, number], b: [number, number]) {
  const R = 6371000;
  const dLat = (b[1] - a[1]) * toR;
  const dLon = (b[0] - a[0]) * toR;
  const la1 = a[1] * toR;
  const la2 = b[1] * toR;
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(la1) * Math.cos(la2) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}
function bearingBetween(a: [number, number], b: [number, number]) {
  const dLon = (b[0] - a[0]) * toR;
  const la = ((a[1] + b[1]) / 2) * toR;
  const east = dLon * Math.cos(la);
  const north = (b[1] - a[1]) * toR;
  const deg = (Math.atan2(east, north) * 180) / Math.PI;
  return (deg + 360) % 360;
}
function el(cls: string, html?: string) {
  const d = document.createElement('div');
  d.className = cls;
  if (html) d.innerHTML = html;
  return d;
}
const emptyFC = { type: 'Feature' as const, geometry: { type: 'LineString' as const, coordinates: [] as number[][] }, properties: {} };
const lineFC = (coords: number[][]) => ({
  type: 'Feature' as const,
  geometry: { type: 'LineString' as const, coordinates: coords },
  properties: {},
});

type Status = 'loading' | 'ready' | 'nogpu' | 'error';

export default function FocusMap({ route }: { route: FocusRoute }) {
  const containerRef = useRef<HTMLDivElement>(null);
  const [status, setStatus] = useState<Status>('loading');
  const [errMsg, setErrMsg] = useState('');
  const [totalM, setTotalM] = useState(0);
  const [walkedM, setWalkedM] = useState(0);

  useEffect(() => {
    let cancelled = false;
    let map: any = null;
    let rafId = 0;
    let hikerMarker: any = null;
    const markers: any[] = [];

    (async () => {
      try {
        const maplibregl: any = await import('maplibre-gl');
        if (maplibregl.setWorkerUrl) {
          maplibregl.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs');
        }
        if (cancelled || !containerRef.current) return;

        const test = document.createElement('canvas');
        const gl =
          test.getContext('webgl2') || test.getContext('webgl');
        if (!gl) {
          setStatus('nogpu');
          return;
        }

        const coords = route.coords;
        const cum: number[] = [0];
        for (let i = 1; i < coords.length; i++) {
          cum[i] = cum[i - 1] + hav(coords[i - 1], coords[i]);
        }
        const total = cum[coords.length - 1] || 1;
        setTotalM(total);

        map = new maplibregl.Map({
          container: containerRef.current,
          style: TILE_STYLE,
          center: coords[0],
          zoom: 13.4,
          pitch: PITCH,
          bearing: 0,
          maxPitch: 82,
          attributionControl: true,
        });
        (window as any).__ftmap = map;

        function pointAt(dist: number) {
          const n = coords.length;
          if (n === 0) return { pos: [0, 0] as [number, number], idx: 0, bearing: 0 };
          if (n === 1) return { pos: coords[0], idx: 0, bearing: 0 };
          let i = 1;
          while (i < n && cum[i] < dist) i++;
          if (i >= n) i = n - 1;
          const seg = cum[i] - cum[i - 1] || 1;
          const t = Math.min(1, Math.max(0, (dist - cum[i - 1]) / seg));
          const a = coords[i - 1];
          const b = coords[i];
          return {
            pos: [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t] as [
              number,
              number
            ],
            idx: i,
            bearing: bearingBetween(a, b),
          };
        }

        function updateWalked(dist: number) {
          if (!map || !map.getSource('walked')) return;
          const p = pointAt(dist);
          const walked = coords.slice(0, p.idx);
          walked.push(p.pos);
          const rem = [p.pos].concat(coords.slice(p.idx));
          map.getSource('walked').setData(walked.length >= 2 ? lineFC(walked) : emptyFC);
          map
            .getSource('remaining')
            .setData(rem.length >= 2 ? lineFC(rem) : emptyFC);
          if (!hikerMarker) {
            hikerMarker = new maplibregl.Marker({ element: el('ft-hiker') })
              .setLngLat(p.pos)
              .addTo(map);
          } else {
            hikerMarker.setLngLat(p.pos);
          }
          map.jumpTo({ center: p.pos, bearing: p.bearing, pitch: map.getPitch() });
        }

        map.on('load', () => {
          if (cancelled) return;

          if (!map.getSource('dem')) {
            map.addSource('dem', {
              type: 'raster-dem',
              tiles: [AWS_DEM],
              encoding: 'terrarium',
              tileSize: 256,
              maxzoom: 15,
            });
          }
          if (!map.getLayer('focus-hillshade')) {
            map.addLayer({
              id: 'focus-hillshade',
              type: 'hillshade',
              source: 'dem',
              paint: {
                'hillshade-exaggeration': 0.55,
                'hillshade-shadow-color': '#8da399',
                'hillshade-highlight-color': '#ffffff',
                'hillshade-accent-color': '#b7cbbd',
                'hillshade-illumination-anchor': 'viewport',
              },
            });
          }
          try {
            map.setTerrain({ source: 'dem', exaggeration: EXAGGERATION });
          } catch (e) {
            /* 低端机降级见 §6 */
          }

          if (!map.getSource('remaining')) {
            map.addSource('remaining', { type: 'geojson', data: emptyFC });
          }
          if (!map.getSource('walked')) {
            map.addSource('walked', { type: 'geojson', data: emptyFC });
          }
          if (!map.getLayer('remaining')) {
            map.addLayer({
              id: 'remaining',
              type: 'line',
              source: 'remaining',
              layout: { 'line-join': 'round', 'line-cap': 'round' },
              paint: {
                'line-color': '#9ca3af',
                'line-width': 3,
                'line-dasharray': [2, 2.2],
                'line-opacity': 0.85,
              },
            });
          }
          if (!map.getLayer('walked')) {
            map.addLayer({
              id: 'walked',
              type: 'line',
              source: 'walked',
              layout: { 'line-join': 'round', 'line-cap': 'round' },
              paint: {
                'line-color': '#0a0a0b',
                'line-width': 5,
                'line-opacity': 0.95,
                'line-blur': 0.3,
              },
            });
          }

          if (coords.length >= 2) {
            markers.push(
              new maplibregl.Marker({ element: el('ft-ep') })
                .setLngLat(coords[0])
                .addTo(map),
            );
            markers.push(
              new maplibregl.Marker({ element: el('ft-ep end') })
                .setLngLat(coords[coords.length - 1])
                .addTo(map),
            );
          }

          route.landmarks.forEach((lm) => {
            const g = GLYPH[lm.kind || ''] || '●';
            const html =
              `<span class="gl">${g}</span>${lm.name}` +
              (lm.eleM != null
                ? ` <span class="ele">${Math.round(lm.eleM)}m</span>`
                : '');
            markers.push(
              new maplibregl.Marker({ element: el('ft-lm', html) })
                .setLngLat([lm.lng, lm.lat])
                .addTo(map),
            );
          });

          setStatus('ready');

          const speed = total / 60;
          let walked = 0;
          let cur = 0;
          let last = 0;
          const tick = (ts: number) => {
            if (cancelled) return;
            const dt = last ? Math.min(0.1, (ts - last) / 1000) : 0;
            last = ts;
            walked += speed * dt;
            if (walked >= total) walked -= total;
            const diff = walked - cur;
            cur += diff * Math.min(1, dt * 6);
            if (Math.abs(diff) < 0.3) cur = walked;
            updateWalked(cur);
            setWalkedM(cur);
            rafId = requestAnimationFrame(tick);
          };
          rafId = requestAnimationFrame(tick);
        });

        map.on('error', (e: any) => {
          if (e && e.sourceId) return;
        });
      } catch (err: any) {
        setStatus('error');
        setErrMsg(String(err?.message || err));
      }
    })();

    return () => {
      cancelled = true;
      if (rafId) cancelAnimationFrame(rafId);
      markers.forEach((m) => {
        try {
          m.remove();
        } catch {}
      });
      if (hikerMarker) {
        try {
          hikerMarker.remove();
        } catch {}
      }
      if (map) {
        try {
          map.remove();
        } catch {}
      }
    };
  }, [route]);

  const pct = totalM > 0 ? Math.min(100, (walkedM / totalM) * 100) : 0;
  const walkedKm = (walkedM / 1000).toFixed(2);
  const totalKm = (totalM / 1000).toFixed(1);

  return (
    <div className="ft-shell">
      <div className="ft-map" ref={containerRef} />

      <div className="ft-top">
        <span className="ft-chip">
          <span className="dot" />
          真 3D · setTerrain
        </span>
        <span className="ft-chip ft-mono">pitch {PITCH}° · DEM AWS</span>
      </div>

      <div className="ft-card">
        <div className="ft-title">{route.name}</div>
        <div className="ft-sub">
          {route.region} · 全程 {route.distanceKm} km · 真 3D 地形跟随
        </div>
        <div className="ft-bar">
          <i style={{ width: `${pct}%` }} />
        </div>
        <div className="ft-meta">
          <span>
            已走 <b className="ft-mono">{walkedKm}</b> km
          </span>
          <span className="ft-mono">
            {totalKm} km · {Math.round(pct)}%
          </span>
        </div>
      </div>

      {status !== 'ready' && (
        <div className="ft-state">
          {status === 'loading' && (
            <>
              <div className="ft-spinner" />
              <div className="big">正在加载真 3D 地形…</div>
              <div className="small">
                首次加载需拉取境外底图与 DEM 瓦片，请稍候。
              </div>
            </>
          )}
          {status === 'nogpu' && (
            <>
              <div className="big">当前设备不支持 WebGL</div>
              <div className="small">
                真 3D 地形需要 WebGL。正式版将在此降级为 2D 地图（无地形），计时等功能仍可用。
              </div>
            </>
          )}
          {status === 'error' && (
            <>
              <div className="big">地图加载失败</div>
              <div className="small">{errMsg}</div>
            </>
          )}
        </div>
      )}
    </div>
  );
}