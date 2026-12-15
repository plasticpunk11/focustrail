
'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import 'maplibre-gl/dist/maplibre-gl.css';
import { Ico } from '@/lib/icons';
import DownloadButton from '@/components/DownloadButton';
import {
  activeFilterCount,
  loadMapMeta,
  loadMapRoutes,
  readCompletedRoutes,
  routeMatches,
  type DifficultyFilter,
  type RegionFilter,
} from '@/lib/client-data';
import type { MapMeta, MapRoute, RegionPreset } from '@/lib/types';
import { PAPER_STYLE } from '@/lib/map-style';
const GLYPH: Record<string, string> = {
  peak: '▲',
  water: '≈',
  pass: '◆',
  town: '●',
};

type Status = 'loading' | 'ready' | 'nogpu' | 'error';

const emptyFC = {
  type: 'FeatureCollection' as const,
  features: [] as unknown[],
};

function fcOf(list: MapRoute[]) {
  return {
    type: 'FeatureCollection' as const,
    features: list.map((r) => ({
      type: 'Feature' as const,
      properties: { id: r.id },
      geometry: { type: 'LineString' as const, coordinates: r.coords },
    })),
  };
}

function pointsOf(list: MapRoute[]) {
  const features: unknown[] = [];
  for (const r of list) {
    if (r.coords.length < 2) continue;
    features.push({
      type: 'Feature',
      properties: { role: 'start' },
      geometry: { type: 'Point', coordinates: r.coords[0] },
    });
    features.push({
      type: 'Feature',
      properties: { role: 'end' },
      geometry: { type: 'Point', coordinates: r.coords[r.coords.length - 1] },
    });
  }
  return { type: 'FeatureCollection' as const, features };
}

function midOf(route: MapRoute): [number, number] {
  return route.coords[Math.floor(route.coords.length / 2)] ?? route.coords[0];
}

function presetBounds(p: RegionPreset): [[number, number], [number, number]] {
  const [[south, west], [north, east]] = p.bounds;
  return [
    [west, south],
    [east, north],
  ];
}


function el(cls: string, html?: string) {
  const d = document.createElement('div');
  d.className = cls;
  if (html) d.innerHTML = html;
  return d;
}

export default function ExploreShell() {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<any>(null);
  const selectedRef = useRef<string | null>(null);
  const completedRef = useRef<Set<string>>(new Set());
  const routesRef = useRef<MapRoute[]>([]);
  const metaRef = useRef<MapMeta | null>(null);
  const markersRef = useRef<any[]>([]);
  const labelMarkersRef = useRef<any[]>([]);

  const [status, setStatus] = useState<Status>('loading');
  const [errMsg, setErrMsg] = useState('');
  const [routes, setRoutes] = useState<MapRoute[]>([]);
  const [meta, setMeta] = useState<MapMeta | null>(null);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [completed, setCompleted] = useState<string[]>([]);
  const [searchOpen, setSearchOpen] = useState(false);
  const [filterOpen, setFilterOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [region, setRegion] = useState<RegionFilter>('all');
  const [difficulty, setDifficulty] = useState<DifficultyFilter>('all');
  const [visibleIds, setVisibleIds] = useState<string[]>([]);
  const [activePreset, setActivePreset] = useState('global');
  const [mapIdle, setMapIdle] = useState(false);



  useEffect(() => {
    routesRef.current = routes;
  }, [routes]);
  useEffect(() => {
    metaRef.current = meta;
  }, [meta]);
  useEffect(() => {
    selectedRef.current = selectedId;
  }, [selectedId]);
  useEffect(() => {
    completedRef.current = new Set(completed);
  }, [completed]);

  useEffect(() => {
    let alive = true;
    Promise.all([loadMapRoutes(), loadMapMeta()])
      .then(([routeList, metaDoc]) => {
        if (!alive) return;
        setRoutes(routeList);
        setMeta(metaDoc);
        setVisibleIds(routeList.map((r) => r.id));
        setCompleted(readCompletedRoutes());
      })
      .catch((error) => {
        if (!alive) return;
        setStatus('error');
        setErrMsg(String(error?.message || error));
      });
    return () => {
      alive = false;
    };
  }, []);


  const refreshLines = useCallback(() => {
    const map = mapRef.current;
    if (!map || !map.getSource('routes-todo')) return;
    const list = routesRef.current;
    const sel = selectedRef.current;
    const done = completedRef.current;
    const todo = list.filter((r) => r.id !== sel && !done.has(r.id));
    const completedList = list.filter((r) => r.id !== sel && done.has(r.id));
    const selectedList = list.filter((r) => r.id === sel);
    map.getSource('routes-todo').setData(fcOf(todo));
    map.getSource('routes-done').setData(fcOf(completedList));
    map.getSource('routes-selected').setData(fcOf(selectedList));
    map.getSource('routes-selected-halo').setData(fcOf(selectedList));
    map.getSource('routes-ends').setData(pointsOf(list));
    markersRef.current.forEach((m) => {
      try {
        m.remove();
      } catch {
        /* noop */
      }
    });
    markersRef.current = [];
    const route = selectedList[0];
    if (route && route.coords.length >= 2) {
      const maplibregl = (window as any).__ftMaplibre;
      markersRef.current.push(
        new maplibregl.Marker({ element: el('ft-ep') })
          .setLngLat(route.coords[0])
          .addTo(map),
      );
      markersRef.current.push(
        new maplibregl.Marker({ element: el('ft-ep end') })
          .setLngLat(route.coords[route.coords.length - 1])
          .addTo(map),
      );
      const lmSource = metaRef.current?.landmarks ?? [];
      for (const lm of lmSource.filter((l) => l.routeId === route.id)) {
        const g = GLYPH[lm.kind || ''] || '●';
        const html =
          `<span class="gl">${g}</span><span class="lm-tx">${lm.name}` +
          (lm.eleM != null ? ` <span class="ele">${Math.round(lm.eleM)}m</span>` : '') +
          '</span>';
        markersRef.current.push(
          new maplibregl.Marker({ element: el('ft-lm', html), anchor: 'bottom' })
            .setLngLat([lm.lng, lm.lat])
            .addTo(map),
        );
      }
    }
  }, []);

  const updateVisibleAndLabels = useCallback(() => {
    const map = mapRef.current;
    if (!map) return;
    const bounds = map.getBounds();
    const inView = routesRef.current.filter((r) => {
      const [lng, lat] = midOf(r);
      return bounds.contains([lng, lat]);
    });
    setVisibleIds(inView.map((r) => r.id));
    labelMarkersRef.current.forEach((m) => {
      try {
        m.remove();
      } catch {
        /* noop */
      }
    });
    labelMarkersRef.current = [];
    const zoom = map.getZoom();
    if (zoom < 5.2 || selectedRef.current) return;
    const maplibregl = (window as any).__ftMaplibre;
    const labels = metaRef.current?.shortLabels ?? {};
    const picked = inView
      .filter((r) => labels[r.id])
      .slice(0, 10);
    for (const r of picked) {
      const node = el('ft-lm', `<span class="gl">${labels[r.id]}</span>`);
      labelMarkersRef.current.push(
        new maplibregl.Marker({ element: node, anchor: 'bottom' })
          .setLngLat(midOf(r))
          .addTo(map),
      );
    }
  }, []);

  useEffect(() => {
    if (routes.length === 0 || !meta || status !== 'loading') return;
    let cancelled = false;
    let map: any = null;
    let ro: ResizeObserver | null = null;

    (async () => {
      try {
        const maplibregl: any = await import('maplibre-gl');
        if (maplibregl.setWorkerUrl) {
          maplibregl.setWorkerUrl('/maplibre/maplibre-gl-worker.mjs');
        }
        (window as any).__ftMaplibre = maplibregl;

        const test = document.createElement('canvas');
        const gl = test.getContext('webgl2') || test.getContext('webgl');
        if (!gl) {
          setStatus('nogpu');
          setSearchOpen(true);
          return;
        }
        if (cancelled || !containerRef.current) return;

        map = new maplibregl.Map({
          container: containerRef.current,
          style: PAPER_STYLE,
          center: [78, 33],
          zoom: 3.1,
          pitch: 0,
          bearing: 0,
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
        (window as any).__ftmap = map;

        map.on('style.load', () => {
          if (cancelled) return;
          if (map.getSource('routes-hit')) return;

          map.addSource('routes-hit', { type: 'geojson', data: emptyFC });
          map.addSource('routes-todo', { type: 'geojson', data: emptyFC });
          map.addSource('routes-done', { type: 'geojson', data: emptyFC });
          map.addSource('routes-selected', { type: 'geojson', data: emptyFC });
          map.addSource('routes-ends', { type: 'geojson', data: emptyFC });

          map.addSource('routes-selected-halo', { type: 'geojson', data: emptyFC });

          map.addLayer({
            id: 'routes-hit',
            type: 'line',
            source: 'routes-hit',
            paint: { 'line-color': '#000', 'line-width': 18, 'line-opacity': 0 },
          });
          map.addLayer({
            id: 'routes-todo',
            type: 'line',
            source: 'routes-todo',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: {
              'line-color': '#3b3b44',
              'line-width': ['interpolate', ['linear'], ['zoom'], 1, 2, 4, 2.8, 7, 4.2, 10, 5.4],
              'line-opacity': 0.85,
              'line-dasharray': [1.2, 1.1],
            },
          });
          map.addLayer({
            id: 'routes-done',
            type: 'line',
            source: 'routes-done',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: {
              'line-color': '#0b0b0c',
              'line-width': ['interpolate', ['linear'], ['zoom'], 1, 2.4, 4, 3.2, 7, 4.6, 10, 5.8],
              'line-opacity': 0.92,
            },
          });
          map.addLayer({
            id: 'routes-selected-halo',
            type: 'line',
            source: 'routes-selected-halo',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: {
              'line-color': '#ffffff',
              'line-width': ['interpolate', ['linear'], ['zoom'], 1, 6, 4, 7.4, 7, 9.4, 10, 11],
              'line-opacity': 0.9,
            },
          });
          map.addLayer({
            id: 'routes-selected',
            type: 'line',
            source: 'routes-selected',
            layout: { 'line-join': 'round', 'line-cap': 'round' },
            paint: {
              'line-color': '#0b0b0c',
              'line-width': ['interpolate', ['linear'], ['zoom'], 1, 2.8, 4, 4, 7, 5.6, 10, 6.8],
              'line-opacity': 0.98,
            },
          });
          map.addLayer({
            id: 'routes-ends',
            type: 'circle',
            source: 'routes-ends',
            minzoom: 6,
            paint: {
              'circle-radius': ['match', ['get', 'role'], 'start', 2.6, 3],
              'circle-color': ['match', ['get', 'role'], 'start', '#0b0b0c', '#ffffff'],
              'circle-stroke-width': 1.4,
              'circle-stroke-color': '#0b0b0c',
            },
          });

          map.on('click', 'routes-hit', (e: any) => {
            if (!e.features?.length) return;
            const id = e.features[0].properties?.id;
            const route = routesRef.current.find((r) => r.id === id);
            if (!route) return;
            selectedRef.current = route.id;
            setSelectedId(route.id);

            map.jumpTo({ center: midOf(route), zoom: 11.4 });
            refreshLines();
            updateVisibleAndLabels();
            setSearchOpen(false);
          });
          map.on('click', (e: any) => {
            const hit = map.queryRenderedFeatures(e.point, { layers: ['routes-hit'] });
            if (hit.length === 0) {
              selectedRef.current = null;
              setSelectedId(null);

            }
          });
          map.on('mouseenter', 'routes-hit', () => {
            map.getCanvas().style.cursor = 'pointer';
          });
          map.on('mouseleave', 'routes-hit', () => {
            map.getCanvas().style.cursor = '';
          });


          map.on('moveend', updateVisibleAndLabels);
          map.on('zoomend', updateVisibleAndLabels);


          refreshLines();
          updateVisibleAndLabels();
          setStatus('ready');
        });

        const failTimer = window.setTimeout(() => {
          if (!cancelled && mapRef.current && !mapRef.current.isStyleLoaded()) {
            setStatus('error');
            setErrMsg('底图加载超时，请检查网络后重试。');
          }
        }, 15000);
        map.on('style.load', () => window.clearTimeout(failTimer));
        map.on('idle', () => setMapIdle(true));
        map.on('move', () => setMapIdle(false));
        map.on('error', (e: any) => {
          if (e?.sourceId) return;
          console.warn('[explore] map error', e?.error?.message || e);
        });
      } catch (error: any) {
        if (!cancelled) {
          setStatus('error');
          setErrMsg(String(error?.message || error));
        }
      }
    })();

    return () => {
      cancelled = true;
      if (ro) ro.disconnect();
      markersRef.current.forEach((m) => {
        try {
          m.remove();
        } catch {
          /* noop */
        }
      });
      labelMarkersRef.current.forEach((m) => {
        try {
          m.remove();
        } catch {
          /* noop */
        }
      });
      markersRef.current = [];
      labelMarkersRef.current = [];
      if (map) {
        try {
          map.remove();
        } catch {
          /* noop */
        }
      }
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [routes, meta]);

  useEffect(() => {
    refreshLines();
  }, [selectedId, completed, refreshLines]);

  function selectById(id: string, closeSearch: boolean) {
    const map = mapRef.current;
    const route = routesRef.current.find((r) => r.id === id);
    if (!route || !map) return;
    selectedRef.current = id;
    setSelectedId(id);
    map.jumpTo({ center: midOf(route), zoom: 11.4 });
    refreshLines();
    updateVisibleAndLabels();
    setSearchOpen(false);
  }

  function jumpPreset(preset: RegionPreset) {
    const map = mapRef.current;
    if (!map) return;
    setActivePreset(preset.id);
    map.fitBounds(presetBounds(preset), {
      padding: 36,
      maxZoom: preset.maxZoom ?? 8,
      duration: 680,
    });
  }

  const filtered = routes.filter((r) => routeMatches(r, query, region, difficulty));
  const searching = query.trim().length > 0;
  const results = searching
    ? filtered
    : (() => {
        const inView = filtered.filter((r) => visibleIds.includes(r.id));
        return inView.length > 0 ? inView : filtered;
      })();
  const selected = selectedId ? routes.find((r) => r.id === selectedId) : null;
  const filterCount = activeFilterCount(region, difficulty);


  if (status === 'error' && routes.length === 0) {
    return (
      <div className="map-state" style={{ position: 'fixed' }}>
        <div className="big">路线数据加载失败</div>
        <div className="small">{errMsg}</div>
        <a className="btn btn-ghost btn-sm" href="/">
          返回首页
        </a>
      </div>
    );
  }

  return (
    <div className="explore">
      <div className="explore-map" ref={containerRef} />

      {status === 'loading' && (
        <div className="map-state">
          <div className="spinner" />
          <div className="big">正在加载地图与路线…</div>
          <div className="small">首次打开需拉取境外底图瓦片，请稍候。</div>
        </div>
      )}
      {status === 'nogpu' && (
        <div className="map-state">
          <div className="big">当前设备不支持 WebGL 地图</div>
          <div className="small">
            地图已降级为路线列表模式，筛选与路线详情仍可正常使用。
          </div>
        </div>
      )}
      {status === 'error' && routes.length > 0 && (
        <div className="map-state">
          <div className="big">地图加载失败</div>
          <div className="small">{errMsg}</div>
        </div>
      )}

      {!searchOpen && (
        <div className="app-explore-bar">
          <a className="app-bar-btn" href="/" aria-label="返回官网">
            <Ico name="back" size={18} />
          </a>
          <button
            type="button"
            className="app-search-pill"
            onClick={() => {
              setQuery('');
              setSearchOpen(true);
            }}
            aria-label="打开路线搜索与列表"
          >
            <Ico name="search" size={15} />
            <span>搜索路线、山脉或地区…</span>
          </button>
          <button
            type="button"
            className="app-bar-btn"
            onClick={() => setFilterOpen(true)}
            aria-label={`筛选${filterCount > 0 ? `，已选 ${filterCount} 项` : ''}`}
          >
            <Ico name="sliders" size={17} />
            {filterCount > 0 && <i className="pip" />}
          </button>
          <DownloadButton className="app-bar-btn" />
        </div>
      )}


      {status === 'ready' && !mapIdle && (
        <div className="map-loading">
          <i className="mini-spin" />
          底图加载中…
        </div>
      )}

      {selected && status === 'ready' && (
        <a className="bubble" href={`/app/routes/${selected.id}/`}>
          <img src={`/img/routes/${selected.id}-480.webp`} alt="" loading="lazy" />
          <div className="bb">
            <span className="rg">{selected.region}</span>
            <b>{selected.name}</b>
            <span className="mt">
              {selected.distanceKm.toFixed(1)} km · 难度 {selected.difficulty}
            </span>
          </div>
        </a>
      )}

      {searchOpen && (
        <>
          <div className="panel-scrim" onClick={() => setSearchOpen(false)} />
          <section className="search-panel" aria-label="路线搜索">
            <div className="search-head">
              <div className="search-input-wrap">
                <Ico name="search" size={16} />
                <input
                  autoFocus
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                  placeholder="搜索路线、山脉或地区…"
                  aria-label="搜索路线"
                />
                {query && (
                  <button
                    type="button"
                    className="clear"
                    onClick={() => setQuery('')}
                    aria-label="清空搜索"
                  >
                    <Ico name="x" size={14} />
                  </button>
                )}
              </div>
              <button
                type="button"
                className="search-cancel"
                onClick={() => setSearchOpen(false)}
              >
                取消
              </button>
            </div>

            {meta && meta.presets.length > 0 && (
              <div className="preset-strip">
                {meta.presets.map((p) => (
                  <button
                    key={p.id}
                    type="button"
                    className={`chip ${activePreset === p.id ? 'on' : ''}`}
                    onClick={() => jumpPreset(p)}
                  >
                    {p.label}
                  </button>
                ))}
              </div>
            )}

            <div className="result-bar">
              <span className="count">
                {searching ? `找到 ${results.length} 条路线` : `此区域 ${results.length} 条路线`}
              </span>
              <button
                type="button"
                className="filter-btn"
                onClick={() => setFilterOpen(true)}
              >
                {filterCount > 0 ? `筛选 (${filterCount})` : '筛选'}
              </button>
            </div>

            <div className="result-list">
              {results.length === 0 && (
                <p className="result-empty">没有符合条件的路线，试试调整筛选或搜索词。</p>
              )}
              {results.map((r) => (
                <button
                  key={r.id}
                  type="button"
                  className="result-row"
                  onClick={() => selectById(r.id, true)}
                >
                  <span className="thumb">
                    <img src={`/img/routes/${r.id}-480.webp`} alt="" loading="lazy" />
                  </span>
                  <span className="rt">
                    <b>{r.name}</b>
                    <span className="rm">
                      {r.region} · {r.distanceKm.toFixed(1)} km · 难度 {r.difficulty}
                      {completed.includes(r.id) ? ' · 已完成' : ''}
                    </span>
                  </span>
                  <Ico name="chevronRight" size={16} className="muted" />
                </button>
              ))}
            </div>
          </section>
        </>
      )}

      {filterOpen && (
        <>
          <div
            className="panel-scrim"
            style={{ zIndex: 34 }}
            onClick={() => setFilterOpen(false)}
          />
          <div className="filter-sheet" role="dialog" aria-modal="true" aria-label="筛选与图例">
            <div className="handle" />
            <div className="filter-head">
              <h3>筛选与图例</h3>
              <button
                type="button"
                className="reset"
                onClick={() => {
                  setRegion('all');
                  setDifficulty('all');
                }}
              >
                重置
              </button>
            </div>

            <div className="filter-group">
              <div className="gl">地区</div>
              <div className="filter-options">
                {(
                  [
                    ['all', '全部地区'],
                    ['china', '中国境内'],
                    ['intl', '海外经典'],
                  ] as const
                ).map(([value, label]) => (
                  <button
                    key={value}
                    type="button"
                    className={`opt ${region === value ? 'on' : ''}`}
                    onClick={() => setRegion(value)}
                  >
                    {label}
                  </button>
                ))}
              </div>
            </div>

            <div className="filter-group">
              <div className="gl">难度等级</div>
              <div className="filter-options">
                {(
                  [
                    ['all', '全部'],
                    ['easy', '入门 1-2★'],
                    ['mid', '进阶 3★'],
                    ['hard', '挑战 4-5★'],
                  ] as const
                ).map(([value, label]) => (
                  <button
                    key={value}
                    type="button"
                    className={`opt ${difficulty === value ? 'on' : ''}`}
                    onClick={() => setDifficulty(value)}
                  >
                    {label}
                  </button>
                ))}
              </div>
            </div>

            <div className="legend-row">
              <span className="legend-item">
                <i className="legend-line" />
                已完成路线
              </span>
              <span className="legend-item">
                <i className="legend-dash" />
                待探索轨迹
              </span>
              <span>▲ 起点 · ✓ 抵达</span>
            </div>

            <button
              type="button"
              className="btn btn-primary"
              onClick={() => setFilterOpen(false)}
            >
              查看 {filtered.length} 条路线
            </button>
          </div>
        </>
      )}
    </div>
  );
}