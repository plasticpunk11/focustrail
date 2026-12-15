'use client';

import { useEffect, useRef, useState } from 'react';
import 'maplibre-gl/dist/maplibre-gl.css';
import type { Landmark, MapRoute } from '@/lib/types';
import { PAPER_STYLE } from '@/lib/map-style';

const AWS_DEM =
  'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png';
const TILE_STYLE = 'https://tiles.openfreemap.org/styles/liberty';
const toR = Math.PI / 180;

const GLYPH: Record<string, string> = {
  peak: '▲',
  water: '≈',
  pass: '◆',
  town: '●',
  camp: '⌂',
};

function hav(a: number[], b: number[]) {
  const R = 6371000;
  const dLat = (b[1] - a[1]) * toR;
  const dLon = (b[0] - a[0]) * toR;
  const la1 = a[1] * toR;
  const la2 = b[1] * toR;
  const h =
    Math.sin(dLat / 2) ** 2 + Math.cos(la1) * Math.cos(la2) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

function bearingBetween(a: number[], b: number[]) {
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

const lineFC = (coords: number[][]) => ({
  type: 'Feature' as const,
  geometry: { type: 'LineString' as const, coordinates: coords },
  properties: {},
});
const emptyFC = {
  type: 'Feature' as const,
  geometry: { type: 'LineString' as const, coordinates: [] as number[][] },
  properties: {},
};

export type MapStatus = 'loading' | 'ready' | 'nogpu' | 'error';

export default function Focus3DMap({
  routeId,
  landmarks,
  walkedMeters,
  pitch = 55,
  onStatus,
}: {
  routeId: string;
  landmarks: Landmark[];
  walkedMeters: number;
  pitch?: number;
  onStatus?: (status: MapStatus) => void;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<any>(null);
  const cumRef = useRef<number[]>([]);
  const coordsRef = useRef<number[][]>([]);
  const targetRef = useRef(0);
  const curRef = useRef(0);
  const hikerRef = useRef<any>(null);
  const rafRef = useRef(0);
  const [status, setStatus] = useState<MapStatus>('loading');
  const [degraded, setDegraded] = useState(false);

  useEffect(() => {
    onStatus?.(status);
  }, [status, onStatus]);

  useEffect(() => {
    targetRef.current = walkedMeters;
  }, [walkedMeters]);

  useEffect(() => {
    let cancelled = false;
    let map: any = null;
    const markers: any[] = [];
    let ro: ResizeObserver | null = null;

    const report = (s: MapStatus) => {
      if (!cancelled) setStatus(s);
    };

    (async () => {
      try {
        const maplibregl: any = await import('maplibre-gl');
        if (maplibregl.setWorkerUrl) {
          maplibregl.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs');
        }
        const all: MapRoute[] = await fetch('/data/routes-map.json').then((r) => r.json());
        const route = all.find((r) => r.id === routeId);
        if (cancelled || !containerRef.current || !route) return;

        const coords = route.coords as number[][];
        coordsRef.current = coords;
        const cum: number[] = [0];
        for (let i = 1; i < coords.length; i += 1) cum.push(cum[i - 1] + hav(coords[i - 1], coords[i]));
        cumRef.current = cum;

        const test = document.createElement('canvas');
        const gl = test.getContext('webgl2') || test.getContext('webgl');
        if (!gl) {
          report('nogpu');
          return;
        }

        map = new maplibregl.Map({
          container: containerRef.current,
          style: PAPER_STYLE,
          center: coords[0],
          zoom: 12,
          pitch,
          bearing: 0,
          maxPitch: 82,
          attributionControl: true,
        });
        mapRef.current = map;
        (window as any).__focusmap = map;
        ro = new ResizeObserver(() => {
          try {
            map.resize();
          } catch {
            /* noop */
          }
        });
        ro.observe(containerRef.current);

        function pointAt(dist: number) {
          const n = coords.length;
          if (n < 2) return { pos: coords[0], idx: 0, bearing: 0 };
          let i = 1;
          while (i < n && cum[i] < dist) i += 1;
          if (i >= n) i = n - 1;
          const seg = cum[i] - cum[i - 1] || 1;
          const t = Math.min(1, Math.max(0, (dist - cum[i - 1]) / seg));
          const a = coords[i - 1];
          const b = coords[i];
          return {
            pos: [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t],
            idx: i,
            bearing: bearingBetween(a, b),
          };
        }

        function render(dist: number) {
          if (!map || !map.getSource('walked')) return;
          const p = pointAt(dist);
          const walked = coords.slice(0, p.idx);
          walked.push(p.pos);
          const rem = [p.pos].concat(coords.slice(p.idx));
          map.getSource('walked').setData(walked.length >= 2 ? lineFC(walked) : emptyFC);
          map.getSource('remaining').setData(rem.length >= 2 ? lineFC(rem) : emptyFC);
          if (!hikerRef.current) {
            hikerRef.current = new maplibregl.Marker({ element: el('ft-hiker') })
              .setLngLat(p.pos)
              .addTo(map);
          } else {
            hikerRef.current.setLngLat(p.pos);
          }
          map.jumpTo({ center: p.pos, bearing: p.bearing, pitch: map.getPitch() });
        }

        map.on('load', () => {
          if (cancelled) return;
          try {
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
            map.setTerrain({ source: 'dem', exaggeration: 1.2 });
          } catch {
            setDegraded(true);
          }

          map.addSource('remaining', { type: 'geojson', data: emptyFC });
          map.addSource('walked', { type: 'geojson', data: emptyFC });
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
          map.addLayer({
            id: 'walked',
            type: 'line',
            source: 'walked',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: { 'line-color': '#0a0a0b', 'line-width': 5, 'line-opacity': 0.95 },
          });

          if (coords.length >= 2) {
            markers.push(
              new maplibregl.Marker({ element: el('ft-ep') }).setLngLat(coords[0]).addTo(map),
            );
            markers.push(
              new maplibregl.Marker({ element: el('ft-ep end') })
                .setLngLat(coords[coords.length - 1])
                .addTo(map),
            );
          }
          for (const lm of landmarks) {
            const g = GLYPH[lm.kind || ''] || '●';
            const html =
              `<span class="gl">${g}</span><span class="lm-tx">${lm.name}` +
              (lm.eleM != null ? ` <span class="ele">${Math.round(lm.eleM)}m</span>` : '') +
              '</span>';
            markers.push(
              new maplibregl.Marker({ element: el('ft-lm', html), anchor: 'bottom' })
                .setLngLat([lm.lng, lm.lat])
                .addTo(map),
            );
          }

          report('ready');
          render(curRef.current);
        });

        const loop = (ts: number) => {
          if (cancelled) return;
          const target = targetRef.current;
          const diff = target - curRef.current;
          if (Math.abs(diff) < 0.4) curRef.current = target;
          else curRef.current += diff * 0.12;
          render(curRef.current);
          rafRef.current = requestAnimationFrame(loop);
        };
        rafRef.current = requestAnimationFrame(loop);

        map.on('error', (e: any) => {
          if (e?.sourceId) return;
        });
      } catch {
        report('error');
      }
    })();

    return () => {
      cancelled = true;
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
      if (ro) ro.disconnect();
      markers.forEach((m) => {
        try {
          m.remove();
        } catch {
          /* noop */
        }
      });
      if (hikerRef.current) {
        try {
          hikerRef.current.remove();
        } catch {
          /* noop */
        }
      }
      if (map) {
        try {
          map.remove();
        } catch {
          /* noop */
        }
      }
      mapRef.current = null;
      hikerRef.current = null;
    };
  }, [routeId, landmarks, pitch]);

  return (
    <div className="focus-map" ref={containerRef}>
      {status === 'loading' && (
        <div className="focus-map-state">
          <div className="spinner" />
          <div className="small">正在加载真 3D 地形…</div>
        </div>
      )}
      {status === 'nogpu' && (
        <div className="focus-map-state">
          <div className="big">当前设备不支持 WebGL 地图</div>
          <div className="small">已切换为无地图模式，计时与进度仍然完整可用。</div>
        </div>
      )}
      {status === 'error' && (
        <div className="focus-map-state">
          <div className="big">3D 地形加载失败</div>
          <div className="small">计时与进度不受影响。</div>
        </div>
      )}
      {degraded && status === 'ready' && (
        <div className="focus-map-badge">2D 降级 · 无地形</div>
      )}
    </div>
  );
}