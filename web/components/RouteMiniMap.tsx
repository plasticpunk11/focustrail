'use client';

import { useEffect, useRef, useState } from 'react';
import 'maplibre-gl/dist/maplibre-gl.css';
import { PAPER_STYLE } from '@/lib/map-style';
import type { Landmark, MapRoute } from '@/lib/types';

const GLYPH: Record<string, string> = {
  peak: '▲',
  water: '≈',
  pass: '◆',
  town: '●',
};

export type MiniFocus = { lat: number; lng: number; nonce: number };

function el(cls: string, html?: string) {
  const d = document.createElement('div');
  d.className = cls;
  if (html) d.innerHTML = html;
  return d;
}

type Status = 'loading' | 'ready' | 'nogpu' | 'error';

export default function RouteMiniMap({
  routeId,
  landmarks,
  focus,
}: {
  routeId: string;
  landmarks: Landmark[];
  focus?: MiniFocus | null;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<any>(null);
  const landmarksRef = useRef(landmarks);
  landmarksRef.current = landmarks;
  const [status, setStatus] = useState<Status>('loading');
  const [ready, setReady] = useState(false);

  useEffect(() => {
    let cancelled = false;
    let map: any = null;
    let ro: ResizeObserver | null = null;
    const markers: any[] = [];

    (async () => {
      try {
        const maplibregl: any = await import('maplibre-gl');
        if (maplibregl.setWorkerUrl) {
          maplibregl.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs');
        }
        const all: MapRoute[] = await fetch('/data/routes-map.json').then((r) => r.json());
        const route = all.find((r) => r.id === routeId);
        if (cancelled || !containerRef.current || !route) return;

        const test = document.createElement('canvas');
        const gl = test.getContext('webgl2') || test.getContext('webgl');
        if (!gl) {
          setStatus('nogpu');
          return;
        }

        map = new maplibregl.Map({
          container: containerRef.current,
          style: PAPER_STYLE,
          center: route.coords[Math.floor(route.coords.length / 2)],
          zoom: 10,
          pitch: 0,
          bearing: 0,
          dragRotate: false,
          pitchWithRotate: false,
          attributionControl: true,
        });
        mapRef.current = map;
        ro = new ResizeObserver(() => {
          try {
            map.resize();
          } catch {
            /* noop */
          }
        });
        ro.observe(containerRef.current);

        map.on('load', () => {
          if (cancelled) return;
          map.addSource('preview', {
            type: 'geojson',
            data: {
              type: 'Feature',
              properties: {},
              geometry: { type: 'LineString', coordinates: route.coords },
            },
          });
          map.addSource('preview-halo', {
            type: 'geojson',
            data: {
              type: 'Feature',
              properties: {},
              geometry: { type: 'LineString', coordinates: route.coords },
            },
          });
          map.addLayer({
            id: 'preview-halo',
            type: 'line',
            source: 'preview-halo',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: { 'line-color': '#ffffff', 'line-width': 7, 'line-opacity': 0.9 },
          });
          map.addLayer({
            id: 'preview',
            type: 'line',
            source: 'preview',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: { 'line-color': '#0b0b0c', 'line-width': 3.4, 'line-opacity': 0.96 },
          });
          markers.push(
            new maplibregl.Marker({ element: el('ft-ep') })
              .setLngLat(route.coords[0])
              .addTo(map),
          );
          markers.push(
            new maplibregl.Marker({ element: el('ft-ep end') })
              .setLngLat(route.coords[route.coords.length - 1])
              .addTo(map),
          );
          for (const lm of landmarksRef.current) {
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
          let minLng = 180;
          let minLat = 90;
          let maxLng = -180;
          let maxLat = -90;
          for (const [lng, lat] of route.coords) {
            minLng = Math.min(minLng, lng);
            maxLng = Math.max(maxLng, lng);
            minLat = Math.min(minLat, lat);
            maxLat = Math.max(maxLat, lat);
          }
          map.fitBounds(
            [
              [minLng, minLat],
              [maxLng, maxLat],
            ],
            { padding: 70, maxZoom: 12.5, duration: 0 },
          );
          setReady(true);
          setStatus('ready');
        });
        map.on('error', () => {
          /* attribution/source noise */
        });
      } catch {
        if (!cancelled) setStatus('error');
      }
    })();

    return () => {
      cancelled = true;
      if (ro) ro.disconnect();
      mapRef.current = null;
      setReady(false);
      markers.forEach((m) => {
        try {
          m.remove();
        } catch {
          /* noop */
        }
      });
      if (map) {
        try {
          map.remove();
        } catch {
          /* noop */
        }
      }
    };
  }, [routeId]);

  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready || !focus) return;
    map.easeTo({
      center: [focus.lng, focus.lat],
      zoom: 13,
      duration: 620,
      essential: true,
    });
  }, [focus, ready]);

  return (
    <div className="trackmap" id="route-trackmap">
      <div className="trackmap-map" ref={containerRef} />
      {status === 'loading' && (
        <div className="map-state" style={{ background: '#f0efeb' }}>
          <div className="spinner" />
          <div className="small">正在加载轨迹…</div>
        </div>
      )}
      {status === 'nogpu' && (
        <div className="map-state" style={{ background: '#f0efeb' }}>
          <div className="big">轨迹预览需要 WebGL</div>
          <div className="small">当前设备不可用，下方里程碑仍可查看路线节点。</div>
        </div>
      )}
      {status === 'error' && (
        <div className="map-state" style={{ background: '#f0efeb' }}>
          <div className="big">轨迹加载失败</div>
          <div className="small">请检查网络后重试。</div>
        </div>
      )}
    </div>
  );
}