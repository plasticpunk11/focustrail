import React, { useEffect, useMemo, useRef, useState } from 'react';
import * as maplibregl from 'maplibre-gl';
import maplibreWorkerUrl from 'maplibre-gl/dist/maplibre-gl-worker.mjs?url';
import 'maplibre-gl/dist/maplibre-gl.css';
import { Globe, Layers, Minus, Plus } from 'lucide-react';
import { MapStyle, Route } from '../types/focustrail';

interface ExploreGlobeProps {
  mapStyle: MapStyle;
  theme: 'dark' | 'light';
  routes: Route[];
  completedRouteIds: string[];
  selectedRouteId: string | null;
  focusTargetLatLng?: { lat: number; lng: number; zoom?: number } | null;
  focusBounds?: {
    bounds: [[number, number], [number, number]];
    maxZoom?: number;
    ts: number;
  } | null;
  onSelectRoute?: (routeId: string) => void;
  onVisibleRoutesChange?: (routeIds: string[]) => void;
  onChangeMapStyle?: (style: MapStyle) => void;
  showZoomControls?: boolean;
  onResetGlobal?: () => void;
  controlsClassName?: string;
  className?: string;
}

const LAYER_OPTIONS: { key: MapStyle; label: string }[] = [
  { key: 'auto', label: '随主题自适应' },
  { key: 'satellite', label: '高清卫星实景' },
  { key: 'topo', label: '等高线地形图' },
  { key: 'osm', label: 'OSM 标准路网' },
];

const ESRI = 'https://server.arcgisonline.com/ArcGIS/rest/services';

try {
  if (typeof maplibregl.setWorkerUrl === 'function' && maplibreWorkerUrl) {
    maplibregl.setWorkerUrl(maplibreWorkerUrl);
  }
} catch {
  // ignore in non-browser environments
}

function resolveBase(style: MapStyle, theme: 'dark' | 'light') {
  const effective = style === 'auto' ? (theme === 'dark' ? 'carto_dark' : 'carto_light') : style;
  if (effective === 'satellite') {
    return {
      tiles: [`${ESRI}/World_Imagery/MapServer/tile/{z}/{y}/{x}`],
      refTiles: [`${ESRI}/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}`],
      maxzoom: 18,
      refMaxzoom: 18,
      bg: '#0b1220',
      attribution: '&copy; Esri, Maxar, Earthstar Geographics',
    };
  }
  if (effective === 'topo') {
    return {
      tiles: [`${ESRI}/World_Topo_Map/MapServer/tile/{z}/{y}/{x}`],
      refTiles: null,
      maxzoom: 18,
      refMaxzoom: 18,
      bg: '#e8e6e0',
      attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
    };
  }
  if (effective === 'osm') {
    return {
      tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
      refTiles: null,
      maxzoom: 19,
      refMaxzoom: 19,
      bg: '#eef3ee',
      attribution: '&copy; OpenStreetMap contributors',
    };
  }
  if (effective === 'carto_light') {
    return {
      tiles: [`${ESRI}/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}`],
      refTiles: [`${ESRI}/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}`],
      maxzoom: 16,
      refMaxzoom: 16,
      bg: '#eef1f4',
      attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
    };
  }
  return {
    tiles: [`${ESRI}/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}`],
    refTiles: [`${ESRI}/Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}`],
    maxzoom: 16,
    refMaxzoom: 16,
    bg: '#0d1117',
    attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
  };
}

function toFeatureCollection(
  routes: Route[],
  completed: string[],
  selected: string | null
): GeoJSON.FeatureCollection {
  return {
    type: 'FeatureCollection',
    features: routes.map((r) => {
      const isSelected = r.id === selected;
      const isCompleted = completed.includes(r.id);
      return {
        type: 'Feature' as const,
        properties: {
          id: r.id,
          selected: isSelected ? 1 : 0,
          completed: isCompleted ? 1 : 0,
        },
        geometry: {
          type: 'LineString' as const,
          coordinates: r.coordinates.map((c) => [c.lng, c.lat]),
        },
      };
    }),
  };
}

function toStartPoints(
  routes: Route[],
  completed: string[],
  selected: string | null
): GeoJSON.FeatureCollection {
  return {
    type: 'FeatureCollection',
    features: routes.map((r) => {
      const isSelected = r.id === selected;
      const isCompleted = completed.includes(r.id);
      const p = r.coordinates[0];
      return {
        type: 'Feature' as const,
        properties: {
          id: r.id,
          selected: isSelected ? 1 : 0,
          completed: isCompleted ? 1 : 0,
        },
        geometry: { type: 'Point' as const, coordinates: [p.lng, p.lat] },
      };
    }),
  };
}

export const ExploreGlobe: React.FC<ExploreGlobeProps> = ({
  mapStyle,
  theme,
  routes,
  completedRouteIds,
  selectedRouteId,
  focusTargetLatLng = null,
  focusBounds = null,
  onSelectRoute,
  onVisibleRoutesChange,
  onChangeMapStyle,
  showZoomControls = false,
  onResetGlobal,
  controlsClassName,
  className,
}) => {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<maplibregl.Map | null>(null);
  const [ready, setReady] = useState(false);
  const [showLayerMenu, setShowLayerMenu] = useState(false);
  const routesRef = useRef(routes);
  routesRef.current = routes;
  const selectRef = useRef(onSelectRoute);
  selectRef.current = onSelectRoute;
  const visibleRef = useRef(onVisibleRoutesChange);
  visibleRef.current = onVisibleRoutesChange;

  const isDark = resolveBase(mapStyle, theme).bg === '#0d1117' || mapStyle === 'satellite';

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;
    const base = resolveBase(mapStyle, theme);
    const refTiles = base.refTiles ?? [
      `${ESRI}/Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}`,
    ];

    const map = new maplibregl.Map({
      container: containerRef.current,
      style: {
        version: 8,
        sources: {
          base: {
            type: 'raster',
            tiles: base.tiles,
            tileSize: 256,
            maxzoom: base.maxzoom,
            attribution: base.attribution,
          },
          ref: {
            type: 'raster',
            tiles: refTiles,
            tileSize: 256,
            maxzoom: base.refMaxzoom ?? 16,
          },
        },
        layers: [
          {
            id: 'background',
            type: 'background',
            paint: { 'background-color': base.bg },
          },
          { id: 'base', type: 'raster', source: 'base' },
          {
            id: 'ref',
            type: 'raster',
            source: 'ref',
            paint: { 'raster-opacity': 0.92 },
            layout: { visibility: base.refTiles ? 'visible' : 'none' },
          },
        ],
      },
      center: [80, 30],
      zoom: 1.9,
      minZoom: 0.6,
      maxZoom: 16,
      attributionControl: { compact: true },
    });

    map.on('load', () => {
      // 原生球体投影：滚动/拖拽是旋转地球，不会在上下露出空白
      try {
        map.setProjection({ type: 'globe' });
      } catch {
        // 低版本 MapLibre 无 globe 时保持 mercator
      }

      map.addSource('routes', {
        type: 'geojson',
        data: toFeatureCollection(
          routesRef.current,
          completedRouteIds,
          selectedRouteId
        ),
      });
      map.addSource('route-starts', {
        type: 'geojson',
        data: toStartPoints(routesRef.current, completedRouteIds, selectedRouteId),
      });
      map.addLayer({
        id: 'route-casing',
        type: 'line',
        source: 'routes',
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': 'rgba(0,0,0,0.45)',
          'line-width': ['interpolate', ['linear'], ['zoom'], 1, 10, 4, 7, 8, 6],
        },
      });
      map.addLayer({
        id: 'route-normal',
        type: 'line',
        source: 'routes',
        filter: ['all', ['!=', ['get', 'selected'], 1], ['!=', ['get', 'completed'], 1]],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': isDark ? '#f8fafc' : '#111827',
          'line-width': ['interpolate', ['linear'], ['zoom'], 1, 6, 4, 3.5, 8, 2.6],
        },
      });
      map.addLayer({
        id: 'route-completed',
        type: 'line',
        source: 'routes',
        filter: ['==', ['get', 'completed'], 1],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': '#fbbf24',
          'line-width': ['interpolate', ['linear'], ['zoom'], 1, 7, 4, 4.5, 8, 3.4],
        },
      });
      map.addLayer({
        id: 'route-selected',
        type: 'line',
        source: 'routes',
        filter: ['==', ['get', 'selected'], 1],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': '#fde047',
          'line-width': ['interpolate', ['linear'], ['zoom'], 1, 8, 4, 5.5, 8, 4.4],
        },
      });

      map.addLayer({
        id: 'route-start-dots',
        type: 'circle',
        source: 'route-starts',
        paint: {
          'circle-radius': ['interpolate', ['linear'], ['zoom'], 1, 4, 4, 3.5, 8, 4],
          'circle-color': [
            'case',
            ['==', ['get', 'selected'], 1],
            '#fde047',
            ['==', ['get', 'completed'], 1],
            '#fbbf24',
            isDark ? '#f8fafc' : '#111827',
          ],
          'circle-stroke-width': 1.5,
          'circle-stroke-color': 'rgba(0,0,0,0.55)',
        },
      });

      for (const layerId of ['route-normal', 'route-completed', 'route-selected', 'route-start-dots']) {
        map.on(
          'click',
          layerId,
          (e: maplibregl.MapMouseEvent & { features?: maplibregl.MapGeoJSONFeature[] }) => {
            const id = e.features?.[0]?.properties?.id;
            if (id) selectRef.current?.(String(id));
          }
        );
      }
      for (const layerId of ['route-normal', 'route-completed', 'route-selected', 'route-start-dots']) {
        map.on('mouseenter', layerId, () => {
          map.getCanvas().style.cursor = 'pointer';
        });
        map.on('mouseleave', layerId, () => {
          map.getCanvas().style.cursor = '';
        });
      }

      const reportVisible = () => {
        const bounds = map.getBounds();
        const ids = routesRef.current
          .filter((r) =>
            r.coordinates.some((c) =>
              bounds.contains([c.lng, c.lat])
            )
          )
          .map((r) => r.id);
        visibleRef.current?.(ids);
      };
      map.on('moveend', reportVisible);
      reportVisible();
      setReady(true);
    });

    mapRef.current = map;

    const ro = new ResizeObserver(() => map.resize());
    if (containerRef.current) ro.observe(containerRef.current);

    return () => {
      ro.disconnect();
      map.remove();
      mapRef.current = null;
      setReady(false);
    };
    // 只初始化一次
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 底图切换
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready) return;
    const base = resolveBase(mapStyle, theme);
    const src = map.getSource('base') as maplibregl.RasterTileSource | undefined;
    if (src?.setTiles) src.setTiles(base.tiles);
    const refSrc = map.getSource('ref') as maplibregl.RasterTileSource | undefined;
    if (refSrc?.setTiles && base.refTiles) refSrc.setTiles(base.refTiles);
    if (map.getLayer('ref')) {
      map.setLayoutProperty('ref', 'visibility', base.refTiles ? 'visible' : 'none');
    }
    if (map.getLayer('background')) {
      map.setPaintProperty('background', 'background-color', base.bg);
    }
    if (map.getLayer('base')) {
      map.setLayoutProperty('base', 'visibility', 'visible');
    }
  }, [mapStyle, theme, ready]);

  // 路线/选中状态更新
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready) return;
    const src = map.getSource('routes') as maplibregl.GeoJSONSource | undefined;
    src?.setData(
      toFeatureCollection(
        routes,
        completedRouteIds,
        selectedRouteId
      ) as any
    );
    const startsSrc = map.getSource('route-starts') as maplibregl.GeoJSONSource | undefined;
    startsSrc?.setData(
      toStartPoints(routes, completedRouteIds, selectedRouteId) as any
    );
  }, [routes, completedRouteIds, selectedRouteId, ready, isDark]);

  // 外部定位
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready || !focusTargetLatLng) return;
    map.flyTo({
      center: [focusTargetLatLng.lng, focusTargetLatLng.lat],
      zoom: focusTargetLatLng.zoom ?? 11,
      duration: 900,
    });
  }, [focusTargetLatLng, ready]);

  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready || !focusBounds) return;
    map.fitBounds(focusBounds.bounds, {
      padding: 40,
      maxZoom: focusBounds.maxZoom ?? 10,
      duration: 900,
    });
  }, [focusBounds, ready]);

  const activeLabel =
    LAYER_OPTIONS.find((o) => o.key === mapStyle)?.label ?? LAYER_OPTIONS[0].label;

  const zoomBy = (delta: number) => {
    const map = mapRef.current;
    if (!map) return;
    map.easeTo({ zoom: map.getZoom() + delta, duration: 300 });
  };

  const resetGlobal = () => {
    onResetGlobal?.();
    mapRef.current?.flyTo({ center: [80, 30], zoom: 1.9, duration: 900 });
  };

  return (
    <div className={`relative w-full h-full overflow-hidden ${className ?? ''}`}>
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 z-0"
        style={{
          background:
            'radial-gradient(circle at 50% 45%, #0d1b2e 0%, #081120 55%, #050a12 100%)',
        }}
      />
      <div className="absolute inset-0 z-[1]">
        <div ref={containerRef} className="w-full h-full" />
      </div>

      {(onChangeMapStyle || showZoomControls) && (
        <div className={`absolute z-20 flex flex-col items-end gap-1.5 ${controlsClassName ?? ''}`}>
          {onChangeMapStyle && (
            <div className="relative">
              <button
                type="button"
                onClick={() => setShowLayerMenu((v) => !v)}
                aria-label="切换地图图层"
                className="min-h-[38px] px-2.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md text-[11px] font-medium text-[var(--ink-primary)] shadow-md flex items-center gap-1.5 whitespace-nowrap active:scale-95 transition-transform"
              >
                <Layers className="w-3.5 h-3.5" />
                <span>{activeLabel}</span>
              </button>
              {showLayerMenu && (
                <div className="absolute right-0 mt-1.5 w-40 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/96 backdrop-blur-xl shadow-2xl overflow-hidden">
                  {LAYER_OPTIONS.map((opt) => (
                    <button
                      key={opt.key}
                      type="button"
                      onClick={() => {
                        onChangeMapStyle(opt.key);
                        setShowLayerMenu(false);
                      }}
                      className={`w-full text-left px-3 py-2 text-[11px] ${
                        opt.key === mapStyle
                          ? 'text-[var(--ink-primary)] bg-[var(--bg-elevated)]'
                          : 'text-[var(--ink-secondary)]'
                      }`}
                    >
                      {opt.label}
                    </button>
                  ))}
                </div>
              )}
            </div>
          )}

          {showZoomControls && (
            <div className="flex flex-col rounded-xl overflow-hidden border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md shadow-md">
              <button
                type="button"
                onClick={() => zoomBy(1)}
                aria-label="放大地图"
                className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)]"
              >
                <Plus className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => zoomBy(-1)}
                aria-label="缩小地图"
                className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)]"
              >
                <Minus className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={resetGlobal}
                aria-label="全球全览"
                title="回到全球全览"
                className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)]"
              >
                <Globe className="w-4 h-4" />
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export function hasGlobeSupport(): boolean {
  try {
    const canvas = document.createElement('canvas');
    return Boolean(canvas.getContext('webgl2') || canvas.getContext('webgl'));
  } catch {
    return false;
  }
}