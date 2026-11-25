import React, { useEffect, useMemo, useRef, useState } from 'react';
import * as maplibregl from 'maplibre-gl';
import maplibreWorkerUrl from 'maplibre-gl/dist/maplibre-gl-worker.mjs?url';
import 'maplibre-gl/dist/maplibre-gl.css';
import { Compass, Layers, LocateFixed } from 'lucide-react';
import { TRAIL_LANDMARKS, TrailLandmark } from '../data/trailLandmarks';
import { MapStyle, Route } from '../types/focustrail';
import { buildCumulativeTrack, getPositionAtMeters, splitTrackAtMeters } from '../utils/geo';
import { TrailMap } from './TrailMap';

// Ensure MapLibre's Web Worker resolves cleanly in both Vite dev & production builds
try {
  if (typeof maplibregl.setWorkerUrl === 'function' && maplibreWorkerUrl) {
    maplibregl.setWorkerUrl(maplibreWorkerUrl);
  }
} catch {
  // Ignore if worker URL cannot be set in SSR/test environment
}

interface FocusTrailMap25DProps {
  route: Route;
  walkedMeters: number;
  theme: 'dark' | 'light';
  mapStyle: MapStyle;
  onChangeMapStyle: (style: MapStyle) => void;
  highAnim?: boolean;
  className?: string;
}

type Visual25DMode = 'fresh' | 'satellite';

const OPENFREEMAP_LIBERTY_URL = 'https://tiles.openfreemap.org/styles/liberty';

const TERRARIUM_TILES = [
  'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png',
];

const SATELLITE_STYLE: maplibregl.StyleSpecification = {
  version: 8,
  sources: {
    'esri-imagery': {
      type: 'raster',
      tiles: [
        'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
      ],
      tileSize: 256,
      maxzoom: 18,
      attribution: '&copy; Esri, Maxar, Earthstar Geographics',
    },
    'esri-labels': {
      type: 'raster',
      tiles: [
        'https://services.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
      ],
      tileSize: 256,
      maxzoom: 18,
    },
  },
  layers: [
    {
      id: 'satellite-base',
      type: 'raster',
      source: 'esri-imagery',
    },
    {
      id: 'satellite-labels',
      type: 'raster',
      source: 'esri-labels',
      paint: { 'raster-opacity': 0.9 },
    },
  ],
};

function buildFreshRasterStyle(isDark: boolean): maplibregl.StyleSpecification {
  return {
    version: 8,
    sources: {
      'gray-base': {
        type: 'raster',
        tiles: [
          isDark
            ? 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}'
            : 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
        ],
        tileSize: 256,
        maxzoom: 16,
        attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
      },
    },
    layers: [
      {
        id: 'fresh-raster-bg',
        type: 'background',
        paint: {
          'background-color': isDark ? '#111822' : '#edf2ee',
        },
      },
      {
        id: 'fresh-raster-base',
        type: 'raster',
        source: 'gray-base',
        paint: isDark
          ? {
              'raster-saturation': -0.1,
              'raster-contrast': 0.04,
            }
          : {
              'raster-saturation': -0.14,
              'raster-brightness-min': 0.05,
              'raster-contrast': -0.05,
            },
      },
    ],
  };
}

function hasWebGLSupport(): boolean {
  try {
    const canvas = document.createElement('canvas');
    return Boolean(
      canvas.getContext('webgl2') ||
        canvas.getContext('webgl') ||
        canvas.getContext('experimental-webgl')
    );
  } catch {
    return false;
  }
}

function computeForwardBearing(
  track: ReturnType<typeof buildCumulativeTrack>,
  walkedMeters: number
): number {
  const aheadMeters = Math.min(
    track.cumMeters[track.cumMeters.length - 1] || walkedMeters,
    walkedMeters + 380
  );
  const p1 = getPositionAtMeters(track, Math.max(0, walkedMeters - 80));
  const p2 = getPositionAtMeters(track, aheadMeters);
  if (Math.abs(p1.lat - p2.lat) < 1e-6 && Math.abs(p1.lng - p2.lng) < 1e-6) {
    return -18;
  }
  const toRad = (d: number) => (d * Math.PI) / 180;
  const toDeg = (r: number) => (r * 180) / Math.PI;
  const y = Math.sin(toRad(p2.lng - p1.lng)) * Math.cos(toRad(p2.lat));
  const x =
    Math.cos(toRad(p1.lat)) * Math.sin(toRad(p2.lat)) -
    Math.sin(toRad(p1.lat)) * Math.cos(toRad(p2.lat)) * Math.cos(toRad(p2.lng - p1.lng));
  return (toDeg(Math.atan2(y, x)) + 360) % 360;
}

function applyFreshRoundedTheme(map: maplibregl.Map, isDark: boolean) {
  const style = map.getStyle();
  if (!style || !style.layers) return;

  const palette = isDark
    ? {
        bg: '#111822',
        land: '#16202b',
        green: '#1e3530',
        park: '#234039',
        ice: '#253447',
        water: '#1e4473',
        waterLine: '#25528a',
        roadMinor: '#2a3544',
        roadMajor: '#374558',
        roadCasing: '#19222e',
        building: '#263242',
        labelText: '#dce4ee',
        labelHalo: 'rgba(14, 20, 29, 0.88)',
      }
    : {
        bg: '#edf2ee',
        land: '#e7eee8',
        green: '#cce5cf',
        park: '#bfe0c5',
        ice: '#f3f8fc',
        water: '#4f91eb',
        waterLine: '#5c9cf0',
        roadMinor: '#ffffff',
        roadMajor: '#fcfaf2',
        roadCasing: '#d5dfd8',
        building: '#d5dde6',
        labelText: '#2c3a37',
        labelHalo: 'rgba(255, 255, 255, 0.92)',
      };

  for (const layer of style.layers) {
    const id = layer.id.toLowerCase();
    try {
      if (layer.type === 'background') {
        map.setPaintProperty(layer.id, 'background-color', palette.bg);
        continue;
      }

      // Hide noisy commercial POIs, house numbers, transit icons & road shields for calm focus
      if (
        id.includes('poi') ||
        id.includes('housenumber') ||
        id.includes('shield') ||
        id.includes('aeroway') ||
        id.includes('airport') ||
        id.includes('one_way')
      ) {
        map.setLayoutProperty(layer.id, 'visibility', 'none');
        continue;
      }

      if (layer.type === 'fill') {
        if (id.includes('water')) {
          map.setPaintProperty(layer.id, 'fill-color', palette.water);
        } else if (id.includes('ice') || id.includes('glacier')) {
          map.setPaintProperty(layer.id, 'fill-color', palette.ice);
        } else if (
          id.includes('park') ||
          id.includes('grass') ||
          id.includes('meadow') ||
          id.includes('garden')
        ) {
          map.setPaintProperty(layer.id, 'fill-color', palette.park);
          map.setPaintProperty(layer.id, 'fill-opacity', 0.86);
        } else if (
          id.includes('wood') ||
          id.includes('forest') ||
          id.includes('landcover') ||
          id.includes('green')
        ) {
          map.setPaintProperty(layer.id, 'fill-color', palette.green);
          map.setPaintProperty(layer.id, 'fill-opacity', 0.8);
        } else if (id.includes('building')) {
          map.setPaintProperty(layer.id, 'fill-color', palette.building);
          map.setPaintProperty(layer.id, 'fill-opacity', 0.86);
        } else if (id.includes('landuse') || id.includes('residential') || id.includes('earth')) {
          map.setPaintProperty(layer.id, 'fill-color', palette.land);
        }
      } else if (layer.type === 'fill-extrusion') {
        if (id.includes('building')) {
          map.setLayerZoomRange(layer.id, 12.5, 24);
          map.setPaintProperty(layer.id, 'fill-extrusion-color', palette.building);
          map.setPaintProperty(layer.id, 'fill-extrusion-opacity', 0.9);
        }
      } else if (layer.type === 'line') {
        if (id.includes('waterway') || id.includes('river') || id.includes('stream')) {
          map.setPaintProperty(layer.id, 'line-color', palette.waterLine);
          map.setLayoutProperty(layer.id, 'line-cap', 'round');
          map.setLayoutProperty(layer.id, 'line-join', 'round');
        } else if (
          id.includes('road') ||
          id.includes('highway') ||
          id.includes('bridge') ||
          id.includes('path') ||
          id.includes('street')
        ) {
          map.setLayoutProperty(layer.id, 'line-cap', 'round');
          map.setLayoutProperty(layer.id, 'line-join', 'round');
          if (id.includes('casing')) {
            map.setPaintProperty(layer.id, 'line-color', palette.roadCasing);
          } else if (id.includes('motorway') || id.includes('trunk') || id.includes('primary')) {
            map.setPaintProperty(layer.id, 'line-color', palette.roadMajor);
          } else {
            map.setPaintProperty(layer.id, 'line-color', palette.roadMinor);
          }
        } else if (id.includes('boundary') || id.includes('admin')) {
          map.setPaintProperty(layer.id, 'line-opacity', 0.28);
        }
      } else if (layer.type === 'symbol') {
        if (id.includes('place') || id.includes('water') || id.includes('peak') || id.includes('label')) {
          map.setPaintProperty(layer.id, 'text-color', palette.labelText);
          map.setPaintProperty(layer.id, 'text-halo-color', palette.labelHalo);
          map.setPaintProperty(layer.id, 'text-halo-width', 1.6);
        }
      }
    } catch {
      // Ignore individual layer property mismatches across style versions
    }
  }
}

function createLandmarkElement(lm: TrailLandmark, isDark: boolean): HTMLDivElement {
  const el = document.createElement('div');
  const symbol =
    lm.kind === 'peak' ? '▲' : lm.kind === 'water' ? '≈' : lm.kind === 'pass' ? '◆' : '●';
  const accentColor =
    lm.kind === 'peak'
      ? '#f59e0b'
      : lm.kind === 'water'
      ? '#38bdf8'
      : lm.kind === 'pass'
      ? '#fb923c'
      : '#34d399';

  el.style.cssText = `
    display:inline-flex;align-items:center;gap:5px;
    padding:4px 9px;border-radius:12px;
    background:${isDark ? 'rgba(18, 24, 34, 0.86)' : 'rgba(255, 255, 255, 0.92)'};
    color:${isDark ? '#f1f5f9' : '#18211f'};
    border:1px solid ${isDark ? 'rgba(255,255,255,0.16)' : 'rgba(24,33,31,0.1)'};
    box-shadow:0 4px 14px rgba(0,0,0,${isDark ? '0.38' : '0.12'});
    backdrop-filter:blur(8px);
    font-size:10.5px;line-height:1.2;white-space:nowrap;
    pointer-events:none;
  `;
  el.innerHTML = `
    <span style="color:${accentColor};font-size:9px;">${symbol}</span>
    <span style="font-weight:600;">${lm.name}</span>
    ${lm.eleM ? `<span style="opacity:0.65;font-variant-numeric:tabular-nums;">${lm.eleM}m</span>` : ''}
  `;
  return el;
}

function createMilestoneElement(
  name: string,
  km: number,
  reached: boolean,
  isDark: boolean,
  primaryAccent: string
): HTMLDivElement {
  const el = document.createElement('div');
  el.style.cssText = `
    display:flex;flex-direction:column;align-items:center;gap:3px;
    pointer-events:none;transform:translateY(-6px);
  `;
  el.innerHTML = `
    <div style="
      padding:2.5px 7px;border-radius:9px;
      background:${reached ? primaryAccent : isDark ? 'rgba(18,24,34,0.88)' : 'rgba(255,255,255,0.92)'};
      color:${reached ? '#ffffff' : isDark ? '#e2e8f0' : '#1e293b'};
      border:1px solid ${reached ? 'transparent' : isDark ? 'rgba(255,255,255,0.16)' : 'rgba(15,23,42,0.12)'};
      font-size:10px;font-weight:600;white-space:nowrap;
      box-shadow:0 3px 10px rgba(0,0,0,0.2);
    ">${name} · ${km}km</div>
    <div style="
      width:9px;height:9px;border-radius:9999px;
      background:${reached ? primaryAccent : isDark ? '#111822' : '#ffffff'};
      border:2px solid ${primaryAccent};
      box-shadow:0 2px 6px rgba(0,0,0,0.3);
    "></div>
  `;
  return el;
}

function createHikerElement(primaryAccent: string, isDark: boolean): HTMLDivElement {
  const el = document.createElement('div');
  el.style.cssText = `
    position:relative;width:34px;height:34px;
    display:flex;align-items:center;justify-content:center;
    pointer-events:none;
  `;
  el.innerHTML = `
    <span class="hiker-pulse-ring" style="
      position:absolute;inset:2px;border-radius:9999px;
      border:2.5px solid ${primaryAccent};
      background:${primaryAccent}22;
    "></span>
    <span style="
      width:15px;height:15px;border-radius:9999px;
      background:${primaryAccent};
      border:3px solid ${isDark ? '#0f172a' : '#ffffff'};
      box-shadow:0 3px 12px rgba(0,0,0,0.4);
    "></span>
  `;
  return el;
}

export const FocusTrailMap25D: React.FC<FocusTrailMap25DProps> = ({
  route,
  walkedMeters,
  theme,
  mapStyle,
  onChangeMapStyle,
  highAnim = true,
  className = '',
}) => {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<maplibregl.Map | null>(null);
  const styleReadyRef = useRef(false);

  const hikerMarkerRef = useRef<maplibregl.Marker | null>(null);
  const landmarkMarkersRef = useRef<maplibregl.Marker[]>([]);
  const milestoneMarkersRef = useRef<
    { marker: maplibregl.Marker; km: number; name: string; reached: boolean }[]
  >([]);

  const [useFallback, setUseFallback] = useState(() => !hasWebGLSupport());
  const [visualMode, setVisualMode] = useState<Visual25DMode>(
    mapStyle === 'satellite' ? 'satellite' : 'fresh'
  );
  const [isTilted25D, setIsTilted25D] = useState(true);
  const [autoFollow, setAutoFollow] = useState(true);
  const [showLayerMenu, setShowLayerMenu] = useState(false);

  const autoFollowRef = useRef(autoFollow);
  autoFollowRef.current = autoFollow;
  const isTiltedRef = useRef(isTilted25D);
  isTiltedRef.current = isTilted25D;
  const walkedMetersRef = useRef(walkedMeters);
  walkedMetersRef.current = walkedMeters;
  const lastCamMoveRef = useRef<number>(0);

  const isDark = theme === 'dark';
  const primaryAccent =
    visualMode === 'satellite' ? '#38bdf8' : isDark ? '#38bdf8' : '#0ea5e9';
  const haloAccent =
    visualMode === 'satellite'
      ? 'rgba(14, 165, 233, 0.35)'
      : isDark
      ? 'rgba(56, 189, 248, 0.28)'
      : 'rgba(14, 165, 233, 0.26)';
  const remainingColor =
    visualMode === 'satellite'
      ? 'rgba(255, 255, 255, 0.58)'
      : isDark
      ? 'rgba(203, 213, 225, 0.35)'
      : 'rgba(30, 41, 59, 0.28)';

  const track = useMemo(
    () => buildCumulativeTrack(route.coordinates, route.distanceKm),
    [route]
  );

  // Sync satellite mode if global mapStyle switches externally
  useEffect(() => {
    if (mapStyle === 'satellite') setVisualMode('satellite');
  }, [mapStyle]);

  // Helper to update route GeoJSON & markers in-place
  const syncRouteGeometry = (map: maplibregl.Map, meters: number) => {
    if (!styleReadyRef.current) return;
    const { walked, remaining } = splitTrackAtMeters(track, meters);

    const walkedLngLat = walked.map(([lat, lng]) => [lng, lat]);
    const remainingLngLat = remaining.map(([lat, lng]) => [lng, lat]);
    const fullLngLat = route.coordinates.map((c) => [c.lng, c.lat]);

    const walkedSrc = map.getSource('trail-walked') as maplibregl.GeoJSONSource | undefined;
    const remainingSrc = map.getSource('trail-remaining') as maplibregl.GeoJSONSource | undefined;
    const fullSrc = map.getSource('trail-full') as maplibregl.GeoJSONSource | undefined;

    fullSrc?.setData({
      type: 'Feature',
      properties: {},
      geometry: { type: 'LineString', coordinates: fullLngLat },
    });
    remainingSrc?.setData({
      type: 'Feature',
      properties: {},
      geometry: { type: 'LineString', coordinates: remainingLngLat },
    });
    walkedSrc?.setData({
      type: 'Feature',
      properties: {},
      geometry: { type: 'LineString', coordinates: walkedLngLat },
    });

    const curPos = getPositionAtMeters(track, meters);
    hikerMarkerRef.current?.setLngLat([curPos.lng, curPos.lat]);

    milestoneMarkersRef.current.forEach((entry) => {
      const nowReached = meters >= entry.km * 1000 - 1;
      if (nowReached !== entry.reached) {
        entry.reached = nowReached;
        const el = entry.marker.getElement();
        const fresh = createMilestoneElement(
          entry.name,
          entry.km,
          nowReached,
          isDark,
          primaryAccent
        );
        el.innerHTML = fresh.innerHTML;
      }
    });
  };

  // Initialize MapLibre 2.5D map
  useEffect(() => {
    if (useFallback || !containerRef.current) return;

    let cancelled = false;
    const abortController = new AbortController();
    let map: maplibregl.Map | null = null;
    let ro: ResizeObserver | null = null;
    let styleTimeoutId: number | null = null;

    const initMap = async () => {
      let resolvedStyle: maplibregl.StyleSpecification;

      if (visualMode === 'satellite') {
        resolvedStyle = SATELLITE_STYLE;
      } else {
        // Attempt OpenFreeMap crisp 3D vector style with fast timeout;
        // gracefully fall back to stylized 2.5D CARTO raster inside MapLibre (still tilted 3D!)
        try {
          const timeout = window.setTimeout(() => abortController.abort(), 4500);
          const res = await fetch(OPENFREEMAP_LIBERTY_URL, {
            signal: abortController.signal,
          });
          window.clearTimeout(timeout);
          if (!res.ok) throw new Error(`HTTP ${res.status}`);
          const json = (await res.json()) as maplibregl.StyleSpecification;
          if (!json || !Array.isArray(json.layers)) throw new Error('Invalid style');
          resolvedStyle = json;
        } catch {
          resolvedStyle = buildFreshRasterStyle(isDark);
        }
      }

      if (cancelled || !containerRef.current) return;

      const curPos = getPositionAtMeters(track, walkedMetersRef.current);
      const initialBearing = computeForwardBearing(track, walkedMetersRef.current);

      try {
        map = new maplibregl.Map({
          container: containerRef.current,
          style: resolvedStyle,
          center: [curPos.lng, curPos.lat],
          zoom: 13.8,
          pitch: isTiltedRef.current ? 62 : 0,
          bearing: isTiltedRef.current ? initialBearing : 0,
          maxPitch: 72,
          minZoom: 8,
          maxZoom: 16.5,
          attributionControl: false,
        });
      } catch {
        if (!cancelled) setUseFallback(true);
        return;
      }

      mapRef.current = map;
      map.addControl(new maplibregl.AttributionControl({ compact: true }), 'bottom-right');

      let vectorSwitchedToRaster = false;
      let vectorErrorCount = 0;

      // If vector tiles fail on restricted networks after style JSON loads, swap to CARTO 2.5D raster in-place
      map.on('error', (ev) => {
        if (cancelled || !map) return;
        const sourceId = (ev as { sourceId?: string }).sourceId;
        if (
          visualMode === 'fresh' &&
          !vectorSwitchedToRaster &&
          (sourceId === 'openmaptiles' || sourceId === 'ne2_shaded' || !styleReadyRef.current)
        ) {
          vectorErrorCount += 1;
          if (vectorErrorCount >= 3) {
            vectorSwitchedToRaster = true;
            styleReadyRef.current = false;
            map.setStyle(buildFreshRasterStyle(isDark));
          }
        }
      });

      if (visualMode === 'fresh') {
        styleTimeoutId = window.setTimeout(() => {
          if (!cancelled && map && !styleReadyRef.current && !vectorSwitchedToRaster) {
            vectorSwitchedToRaster = true;
            map.setStyle(buildFreshRasterStyle(isDark));
          }
        }, 7000);
      }

      const pauseFollow = () => setAutoFollow(false);
      map.on('dragstart', pauseFollow);
      map.on('rotatestart', pauseFollow);
      map.on('pitchstart', pauseFollow);

      map.on('style.load', () => {
        if (cancelled || !map) return;
        if (styleTimeoutId !== null) {
          window.clearTimeout(styleTimeoutId);
          styleTimeoutId = null;
        }
        styleReadyRef.current = true;

        // Re-assert 2.5D tilted perspective camera in case a dynamic setStyle reset pitch
        if (isTiltedRef.current) {
          const livePos = getPositionAtMeters(track, walkedMetersRef.current);
          map.jumpTo({
            center: [livePos.lng, livePos.lat],
            pitch: 62,
            bearing: computeForwardBearing(track, walkedMetersRef.current),
          });
        }

        if (visualMode === 'fresh') {
          applyFreshRoundedTheme(map, isDark);
        }

        // Add 3D Terrarium DEM elevation source + terrain relief
        try {
          if (!map.getSource('terrarium-dem')) {
            map.addSource('terrarium-dem', {
              type: 'raster-dem',
              tiles: TERRARIUM_TILES,
              tileSize: 256,
              maxzoom: 15,
              encoding: 'terrarium',
            });
          }
          map.setTerrain({ source: 'terrarium-dem', exaggeration: 1.7 });

          if (visualMode === 'fresh' && !map.getLayer('fresh-hillshade')) {
            const beforeLayer =
              map.getStyle().layers?.find(
                (l: { type?: string }) => l.type === 'line' || l.type === 'symbol'
              )?.id ?? undefined;
            map.addLayer(
              {
                id: 'fresh-hillshade',
                type: 'hillshade',
                source: 'terrarium-dem',
                paint: {
                  'hillshade-exaggeration': isDark ? 0.45 : 0.36,
                  'hillshade-shadow-color': isDark ? '#0b121c' : '#8da399',
                  'hillshade-highlight-color': isDark ? '#2e4159' : '#ffffff',
                  'hillshade-accent-color': isDark ? '#1a2738' : '#b7cbbd',
                },
              },
              beforeLayer
            );
          }
        } catch {
          // Keep 2.5D perspective even if DEM shaders are unavailable
        }

        // Soft atmospheric sky & horizon fog
        try {
          map.setSky(
            isDark
              ? {
                  'sky-color': '#0d1522',
                  'horizon-color': '#182436',
                  'fog-color': '#131c29',
                  'fog-ground-blend': 0.52,
                  'horizon-fog-blend': 0.78,
                  'sky-horizon-blend': 0.65,
                }
              : {
                  'sky-color': '#cfe6fb',
                  'horizon-color': '#edf4f0',
                  'fog-color': '#edf4f0',
                  'fog-ground-blend': 0.46,
                  'horizon-fog-blend': 0.72,
                  'sky-horizon-blend': 0.65,
                }
          );
        } catch {
          // Ignore if sky shader unsupported in software GL
        }

        // Trail GeoJSON Sources & Rounded Glowing Layers
        const emptyLine: GeoJSON.Feature<GeoJSON.LineString> = {
          type: 'Feature',
          properties: {},
          geometry: { type: 'LineString', coordinates: [] },
        };

        if (!map.getSource('trail-full')) {
          map.addSource('trail-full', { type: 'geojson', data: emptyLine });
        }
        if (!map.getSource('trail-remaining')) {
          map.addSource('trail-remaining', { type: 'geojson', data: emptyLine });
        }
        if (!map.getSource('trail-walked')) {
          map.addSource('trail-walked', { type: 'geojson', data: emptyLine });
        }

        if (!map.getLayer('trail-halo')) {
          map.addLayer({
            id: 'trail-halo',
            type: 'line',
            source: 'trail-full',
            layout: { 'line-cap': 'round', 'line-join': 'round' },
            paint: {
              'line-color': haloAccent,
              'line-width': 12,
              'line-blur': 3,
            },
          });
        }

        if (!map.getLayer('trail-remaining-line')) {
          map.addLayer({
            id: 'trail-remaining-line',
            type: 'line',
            source: 'trail-remaining',
            layout: { 'line-cap': 'round', 'line-join': 'round' },
            paint: {
              'line-color': remainingColor,
              'line-width': 3.5,
              'line-dasharray': [2, 2.2],
            },
          });
        }

        if (!map.getLayer('trail-walked-casing')) {
          map.addLayer({
            id: 'trail-walked-casing',
            type: 'line',
            source: 'trail-walked',
            layout: { 'line-cap': 'round', 'line-join': 'round' },
            paint: {
              'line-color': isDark ? '#0f172a' : '#ffffff',
              'line-width': 8.5,
              'line-opacity': 0.9,
            },
          });
        }

        if (!map.getLayer('trail-walked-line')) {
          map.addLayer({
            id: 'trail-walked-line',
            type: 'line',
            source: 'trail-walked',
            layout: { 'line-cap': 'round', 'line-join': 'round' },
            paint: {
              'line-color': primaryAccent,
              'line-width': 5,
            },
          });
        }

        // Clear old markers
        landmarkMarkersRef.current.forEach((m) => m.remove());
        milestoneMarkersRef.current.forEach((m) => m.marker.remove());
        hikerMarkerRef.current?.remove();

        // Add surrounding terrain landmarks
        landmarkMarkersRef.current = TRAIL_LANDMARKS.filter(
          (lm) => lm.routeId === route.id
        ).map((lm) =>
          new maplibregl.Marker({
            element: createLandmarkElement(lm, isDark),
            anchor: 'bottom',
          })
            .setLngLat([lm.lng, lm.lat])
            .addTo(map!)
        );

        // Add route milestone nodes
        milestoneMarkersRef.current = route.milestones.map((m) => {
          const mPos = getPositionAtMeters(track, m.km * 1000);
          const reached = walkedMetersRef.current >= m.km * 1000 - 1;
          const marker = new maplibregl.Marker({
            element: createMilestoneElement(m.name, m.km, reached, isDark, primaryAccent),
            anchor: 'bottom',
          })
            .setLngLat([mPos.lng, mPos.lat])
            .addTo(map!);
          return { marker, km: m.km, name: m.name, reached };
        });

        // Add glowing hiker beacon
        const livePos = getPositionAtMeters(track, walkedMetersRef.current);
        hikerMarkerRef.current = new maplibregl.Marker({
          element: createHikerElement(primaryAccent, isDark),
          anchor: 'center',
        })
          .setLngLat([livePos.lng, livePos.lat])
          .addTo(map);

        syncRouteGeometry(map, walkedMetersRef.current);
      });

      ro = new ResizeObserver(() => {
        map?.resize();
      });
      if (containerRef.current) {
        ro.observe(containerRef.current);
      }
    };

    initMap();

    return () => {
      cancelled = true;
      abortController.abort();
      if (styleTimeoutId !== null) window.clearTimeout(styleTimeoutId);
      ro?.disconnect();
      styleReadyRef.current = false;
      landmarkMarkersRef.current.forEach((m) => m.remove());
      milestoneMarkersRef.current.forEach((m) => m.marker.remove());
      hikerMarkerRef.current?.remove();
      map?.remove();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [useFallback, route.id, visualMode, isDark]);

  // Smoothly update walked line, hiker marker & tilted camera as progress advances
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !styleReadyRef.current || useFallback) return;

    syncRouteGeometry(map, walkedMeters);

    if (autoFollowRef.current) {
      const now = performance.now();
      if (now - lastCamMoveRef.current >= 220) {
        lastCamMoveRef.current = now;
        const curPos = getPositionAtMeters(track, walkedMeters);
        const targetBearing = isTiltedRef.current
          ? computeForwardBearing(track, walkedMeters)
          : 0;
        const prefersReduced =
          typeof window !== 'undefined' &&
          window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        const duration = !highAnim || prefersReduced ? 0 : 420;
        map.easeTo({
          center: [curPos.lng, curPos.lat],
          bearing: targetBearing,
          pitch: isTiltedRef.current ? 62 : 0,
          duration,
          essential: true,
        });
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [walkedMeters, track, useFallback, highAnim]);

  // 10s auto-follow recovery after manual camera pan/orbit
  useEffect(() => {
    if (autoFollow) return;
    const t = window.setTimeout(() => setAutoFollow(true), 10000);
    return () => clearTimeout(t);
  }, [autoFollow]);

  const handleToggleTilt = () => {
    const next = !isTilted25D;
    setIsTilted25D(next);
    const map = mapRef.current;
    if (!map) return;
    const curPos = getPositionAtMeters(track, walkedMeters);
    map.easeTo({
      center: [curPos.lng, curPos.lat],
      pitch: next ? 62 : 0,
      bearing: next ? computeForwardBearing(track, walkedMeters) : 0,
      zoom: next ? 13.8 : 12.2,
      duration: 600,
    });
  };

  const handleRecenter = () => {
    setAutoFollow(true);
    const map = mapRef.current;
    if (!map) return;
    const curPos = getPositionAtMeters(track, walkedMeters);
    map.easeTo({
      center: [curPos.lng, curPos.lat],
      pitch: isTilted25D ? 62 : 0,
      bearing: isTilted25D ? computeForwardBearing(track, walkedMeters) : 0,
      zoom: Math.max(map.getZoom(), 13.8),
      duration: 550,
    });
  };

  if (useFallback) {
    return (
      <TrailMap
        mode="focus"
        mapStyle={mapStyle}
        theme={theme}
        route={route}
        walkedMeters={walkedMeters}
        onChangeMapStyle={onChangeMapStyle}
        controlsClassName="top-3 right-3"
        className={className}
      />
    );
  }

  return (
    <div className={`relative w-full h-full overflow-hidden ${className}`}>
      <div ref={containerRef} className="w-full h-full z-0" />

      {/* Top-Right Compact Controls: 2.5D Tilt Toggle + Style Switcher */}
      <div className="absolute top-3 right-3 z-20 flex items-center gap-1.5">
        <button
          type="button"
          onClick={handleToggleTilt}
          aria-label="切换 2.5D 倾斜或俯视"
          className="min-h-[38px] px-2.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md text-[11px] font-medium text-[var(--ink-primary)] shadow-md flex items-center gap-1.5 whitespace-nowrap active:scale-95 transition-transform"
        >
          <Compass className="w-3.5 h-3.5 shrink-0" />
          <span>{isTilted25D ? '2.5D' : '俯视'}</span>
        </button>

        <div className="relative">
          <button
            type="button"
            onClick={() => setShowLayerMenu((v) => !v)}
            aria-label="切换 2.5D 地图风格"
            className="min-h-[38px] px-2.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md text-[11px] font-medium text-[var(--ink-primary)] shadow-md flex items-center gap-1.5 whitespace-nowrap active:scale-95 transition-transform"
          >
            <Layers className="w-3.5 h-3.5 shrink-0" />
            <span>{visualMode === 'fresh' ? '清新 2.5D' : '卫星 3D'}</span>
          </button>

          {showLayerMenu && (
            <div className="absolute right-0 mt-1.5 w-44 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]/95 backdrop-blur-xl p-1.5 shadow-2xl space-y-0.5 z-30">
              {[
                {
                  key: 'fresh' as Visual25DMode,
                  label: '清新 2.5D',
                  desc: '圆润地形与柔和林水色块',
                },
                {
                  key: 'satellite' as Visual25DMode,
                  label: '卫星实景 3D',
                  desc: '高空航拍叠加真实海拔起伏',
                },
              ].map((opt) => {
                const isCurrent = visualMode === opt.key;
                return (
                  <button
                    key={opt.key}
                    type="button"
                    onClick={() => {
                      setVisualMode(opt.key);
                      setShowLayerMenu(false);
                      onChangeMapStyle(opt.key === 'satellite' ? 'satellite' : 'auto');
                    }}
                    className={`w-full text-left px-2.5 py-2 rounded-xl transition-colors ${
                      isCurrent
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                        : 'hover:bg-[var(--bg-elevated)] text-[var(--ink-primary)]'
                    }`}
                  >
                    <p className="text-xs font-medium leading-tight">{opt.label}</p>
                    <p
                      className={`text-[10px] mt-0.5 leading-tight ${
                        isCurrent ? 'opacity-75' : 'text-[var(--ink-muted)]'
                      }`}
                    >
                      {opt.desc}
                    </p>
                  </button>
                );
              })}
            </div>
          )}
        </div>
      </div>

      {/* Re-center Camera Button when manually panned */}
      {!autoFollow && (
        <button
          type="button"
          onClick={handleRecenter}
          className="absolute bottom-4 right-3 z-20 min-h-[38px] flex items-center gap-1.5 px-3 rounded-full bg-[var(--bg-surface)]/92 border border-[var(--hairline)] text-xs font-medium text-[var(--ink-primary)] shadow-lg backdrop-blur-md active:scale-95 transition-transform"
        >
          <LocateFixed className="w-3.5 h-3.5" />
          <span>回跟随</span>
        </button>
      )}
    </div>
  );
};
