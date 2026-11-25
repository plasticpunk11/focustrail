import React, { useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import { Globe, Layers, LocateFixed, Minus, Plus } from 'lucide-react';
import { ROUTE_SHORT_PLACE_LABELS, TRAIL_LANDMARKS, TrailLandmark } from '../data/trailLandmarks';
import { MapStyle, Route } from '../types/focustrail';
import { buildCumulativeTrack, getPositionAtMeters, splitTrackAtMeters } from '../utils/geo';

interface TrailMapProps {
  mode: 'explore' | 'preview' | 'focus' | 'footprint' | 'replay';
  mapStyle: MapStyle;
  theme: 'dark' | 'light';
  routes?: Route[];
  route?: Route;
  walkedMeters?: number;
  completedRouteIds?: string[];
  selectedRouteId?: string | null;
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

const GLOBAL_BOUNDS: L.LatLngBoundsExpression = [
  [21.0, -10.5],
  [48.5, 141.0],
];

// 探索页「星球模式」：缩到最小级别时呈现悬浮太空中的地球观感
const PLANET_ZOOM_MAX = 1.5;

const LAYER_OPTIONS: { key: MapStyle; label: string; desc: string }[] = [
  { key: 'auto', label: '随主题', desc: '深浅自适应世界地图' },
  { key: 'satellite', label: '卫星实景', desc: '高清航拍 + 全球地名' },
  { key: 'topo', label: '等高线地形', desc: '山脊起伏与地貌图' },
  { key: 'osm', label: '标准路网', desc: 'OpenStreetMap 详图' },
];

interface TileLayerSpec {
  url: string;
  attribution: string;
  subdomains?: string;
  maxZoom: number;
  maxNativeZoom?: number;
  opacity?: number;
}

function resolveEffectiveStyle(style: MapStyle, theme: 'dark' | 'light'): Exclude<MapStyle, 'auto'> {
  if (style === 'auto') {
    return theme === 'dark' ? 'carto_dark' : 'carto_light';
  }
  return style;
}

function getTileSpecs(effectiveStyle: Exclude<MapStyle, 'auto'>): TileLayerSpec[] {
  if (effectiveStyle === 'satellite') {
    return [
      {
        url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
        attribution: '&copy; Esri, Maxar, Earthstar Geographics',
        maxZoom: 18,
      },
      {
        url: 'https://services.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
        attribution: '&copy; Esri',
        maxZoom: 18,
        opacity: 0.92,
      },
    ];
  }
  if (effectiveStyle === 'topo') {
    return [
      {
        url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Topo_Map/MapServer/tile/{z}/{y}/{x}',
        attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap',
        maxZoom: 18,
      },
    ];
  }
  if (effectiveStyle === 'osm') {
    return [
      {
        url: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
        attribution: '&copy; OpenStreetMap contributors',
        subdomains: 'abc',
        maxZoom: 19,
      },
    ];
  }
  // 随主题：CARTO 已要求 API key，改用 Esri Gray Canvas（公开、免 key）
  if (effectiveStyle === 'carto_light') {
    return [
      {
        url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
        attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
        maxZoom: 18,
        maxNativeZoom: 16,
      },
      {
        url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
        attribution: '&copy; Esri',
        maxZoom: 18,
        maxNativeZoom: 16,
        opacity: 0.95,
      },
    ];
  }
  return [
    {
      url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}',
      attribution: '&copy; Esri, HERE, Garmin, OpenStreetMap contributors',
      maxZoom: 18,
      maxNativeZoom: 16,
    },
    {
      url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
      attribution: '&copy; Esri',
      maxZoom: 18,
      maxNativeZoom: 16,
      opacity: 0.95,
    },
  ];
}

function createMilestoneIcon(reached: boolean, strokePrimary: string, isDarkSurface: boolean) {
  return L.divIcon({
    html: `
      <div style="
        display:flex;align-items:center;justify-content:center;
        width:12px;height:12px;
        pointer-events:auto;
      ">
        <div style="
          width:10px;height:10px;border-radius:9999px;
          background:${reached ? strokePrimary : isDarkSurface ? '#131315' : '#ffffff'};
          border:2px solid ${strokePrimary};
          box-shadow:0 1px 4px rgba(0,0,0,0.45);
        "></div>
      </div>
    `,
    className: '',
    iconSize: [12, 12],
    iconAnchor: [6, 6],
  });
}

function createLandmarkMarkerHtml(lm: TrailLandmark, isDarkSurface: boolean): string {
  const symbol =
    lm.kind === 'peak' ? '▲' : lm.kind === 'water' ? '≈' : lm.kind === 'pass' ? '◆' : '●';
  const badgeBg = isDarkSurface ? 'rgba(18, 20, 26, 0.86)' : 'rgba(255, 253, 248, 0.92)';
  const badgeText = isDarkSurface ? '#f5f5f3' : '#18181b';
  const badgeBorder = isDarkSurface ? 'rgba(255,255,255,0.2)' : 'rgba(24,24,27,0.18)';
  const accentColor =
    lm.kind === 'peak'
      ? '#f59e0b'
      : lm.kind === 'water'
      ? '#38bdf8'
      : lm.kind === 'pass'
      ? '#fb923c'
      : '#34d399';

  return `
    <div style="
      display:inline-flex;align-items:center;gap:4px;
      padding:2px 6px;border-radius:8px;
      background:${badgeBg};color:${badgeText};
      border:1px solid ${badgeBorder};
      box-shadow:0 2px 8px rgba(0,0,0,0.28);
      font-size:10px;line-height:1.2;white-space:nowrap;
      transform:translate(-50%, -100%);
      pointer-events:none;
    ">
      <span style="color:${accentColor};font-size:9px;">${symbol}</span>
      <span style="font-weight:600;">${lm.name}</span>
      ${lm.eleM ? `<span style="opacity:0.7;font-variant-numeric:tabular-nums;">${lm.eleM}m</span>` : ''}
    </div>
  `;
}

export const TrailMap: React.FC<TrailMapProps> = ({
  mode,
  mapStyle,
  theme,
  routes = [],
  route,
  walkedMeters = 0,
  completedRouteIds = [],
  selectedRouteId = null,
  focusTargetLatLng = null,
  focusBounds = null,
  onSelectRoute,
  onVisibleRoutesChange,
  onChangeMapStyle,
  showZoomControls = false,
  onResetGlobal,
  controlsClassName = 'top-3 right-3',
  className = '',
}) => {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<L.Map | null>(null);
  const tileLayersRef = useRef<L.TileLayer[]>([]);
  const overlayGroupRef = useRef<L.LayerGroup | null>(null);
  const labelGroupRef = useRef<L.LayerGroup | null>(null);

  const remainingLineRef = useRef<L.Polyline | null>(null);
  const walkedLineRef = useRef<L.Polyline | null>(null);
  const hikerMarkerRef = useRef<L.Marker | null>(null);
  const milestoneMarkersRef = useRef<{ marker: L.Marker; km: number; reached: boolean }[]>([]);
  const walkedMetersRef = useRef(walkedMeters);
  walkedMetersRef.current = walkedMeters;

  const onSelectRouteRef = useRef(onSelectRoute);
  onSelectRouteRef.current = onSelectRoute;
  const onVisibleRoutesChangeRef = useRef(onVisibleRoutesChange);
  onVisibleRoutesChangeRef.current = onVisibleRoutesChange;
  const routesRef = useRef(routes);
  routesRef.current = routes;

  const [autoFollow, setAutoFollow] = useState(true);
  const autoFollowRef = useRef(autoFollow);
  autoFollowRef.current = autoFollow;
  const [tileError, setTileError] = useState(false);
  const tileFailCountRef = useRef(0);
  const [showLayerMenu, setShowLayerMenu] = useState(false);
  const [currentZoom, setCurrentZoom] = useState<number>(mode === 'explore' ? 3 : 11);
  const [mapResizeTick, setMapResizeTick] = useState(0);

  const isPlanet = mode === 'explore' && currentZoom <= PLANET_ZOOM_MAX;

  const effectiveStyle = resolveEffectiveStyle(mapStyle, theme);
  const isDarkSurface = effectiveStyle === 'carto_dark' || effectiveStyle === 'satellite';

  const strokePrimary =
    effectiveStyle === 'satellite'
      ? '#fde047'
      : isDarkSurface
      ? '#F5F5F3'
      : '#18181b';
  const strokeCasing =
    effectiveStyle === 'satellite' || isDarkSurface
      ? 'rgba(10, 12, 16, 0.72)'
      : 'rgba(255, 255, 255, 0.82)';
  const strokeMuted =
    effectiveStyle === 'satellite'
      ? 'rgba(255, 255, 255, 0.65)'
      : isDarkSurface
      ? 'rgba(245, 245, 243, 0.42)'
      : 'rgba(24, 24, 27, 0.36)';

  // Initialize Leaflet map once
  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    const map = L.map(containerRef.current, {
      zoomControl: false,
      attributionControl: true,
      preferCanvas: true,
      // 探索模式允许缩到更小，触发「星球模式」的太空全景观感
      minZoom: mode === 'explore' ? 1 : 2,
      maxZoom: 18,
      worldCopyJump: true,
    });

    if (mode === 'explore') {
      map.fitBounds(GLOBAL_BOUNDS, { padding: [28, 28], maxZoom: 4 });
    } else if (mode === 'footprint') {
      map.fitBounds(GLOBAL_BOUNDS, { padding: [16, 16], maxZoom: 3 });
    } else if (route && route.coordinates.length > 0) {
      const bounds = L.latLngBounds(route.coordinates.map((c) => [c.lat, c.lng]));
      map.fitBounds(bounds, { padding: [36, 36], maxZoom: 13 });
    }

    const overlayGroup = L.layerGroup().addTo(map);
    const labelGroup = L.layerGroup().addTo(map);
    overlayGroupRef.current = overlayGroup;
    labelGroupRef.current = labelGroup;
    mapRef.current = map;
    setCurrentZoom(map.getZoom());

    if (mode === 'focus') {
      map.on('dragstart', () => {
        setAutoFollow(false);
      });
    }

    const handleZoom = () => {
      setCurrentZoom(map.getZoom());
    };
    map.on('zoomend', handleZoom);

    let emitTimer: number | null = null;
    if (mode === 'explore') {
      const emitVisible = () => {
        const cb = onVisibleRoutesChangeRef.current;
        if (!cb) return;
        const b = map.getBounds();
        const visible = routesRef.current
          .filter((r) => r.coordinates.some((c) => b.contains([c.lat, c.lng])))
          .map((r) => r.id);
        cb(visible);
      };
      map.on('moveend zoomend', emitVisible);
      emitTimer = window.setTimeout(emitVisible, 160);
    }

    return () => {
      if (emitTimer !== null) clearTimeout(emitTimer);
      map.off('zoomend', handleZoom);
      map.remove();
      mapRef.current = null;
      overlayGroupRef.current = null;
      labelGroupRef.current = null;
      tileLayersRef.current = [];
      remainingLineRef.current = null;
      walkedLineRef.current = null;
      hikerMarkerRef.current = null;
      milestoneMarkersRef.current = [];
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Re-attach resize observer so Leaflet stays crisp inside animated sheets/tabs
  useEffect(() => {
    const map = mapRef.current;
    const el = containerRef.current;
    if (!map || !el) return;
    const ro = new ResizeObserver(() => {
      map.invalidateSize();
    });
    ro.observe(el);
    return () => ro.disconnect();
  }, []);

  // Update tile source(s) when effectiveStyle changes
  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;

    tileLayersRef.current.forEach((layer) => {
      if (map.hasLayer(layer)) map.removeLayer(layer);
    });
    tileLayersRef.current = [];
    tileFailCountRef.current = 0;
    setTileError(false);

    const specs = getTileSpecs(effectiveStyle);
    specs.forEach((spec, idx) => {
      const options: L.TileLayerOptions = {
        attribution: spec.attribution,
        maxZoom: spec.maxZoom,
        opacity: spec.opacity ?? 1,
      };
      if (spec.subdomains) {
        options.subdomains = spec.subdomains;
      }
      if (spec.maxNativeZoom) {
        options.maxNativeZoom = spec.maxNativeZoom;
      }
      const layer = L.tileLayer(spec.url, options);
      if (idx === 0) {
        layer.on('tileerror', () => {
          tileFailCountRef.current += 1;
          if (tileFailCountRef.current >= 4) {
            setTileError(true);
          }
        });
        layer.on('tileload', () => {
          tileFailCountRef.current = 0;
          setTileError(false);
        });
      }
      layer.addTo(map);
      tileLayersRef.current.push(layer);
    });
  }, [effectiveStyle]);

  // Pan to milestone or target coordinates when triggered externally
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !focusTargetLatLng) return;
    map.flyTo([focusTargetLatLng.lat, focusTargetLatLng.lng], focusTargetLatLng.zoom ?? 12, {
      duration: 0.75,
    });
  }, [focusTargetLatLng]);

  // Fly to preset continent/region bounds when triggered externally
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !focusBounds) return;
    map.flyToBounds(focusBounds.bounds, {
      padding: [28, 28],
      maxZoom: focusBounds.maxZoom ?? 10,
      duration: 0.75,
    });
  }, [focusBounds]);

  const singleTrack = useMemo(
    () => (route ? buildCumulativeTrack(route.coordinates, route.distanceKm) : null),
    [route]
  );

  // Build route polylines & start/hiker pins
  useEffect(() => {
    const map = mapRef.current;
    const group = overlayGroupRef.current;
    if (!map || !group) return;
    group.clearLayers();
    remainingLineRef.current = null;
    walkedLineRef.current = null;
    hikerMarkerRef.current = null;
    milestoneMarkersRef.current = [];

    if (mode === 'explore' || mode === 'footprint') {
      routes.forEach((r) => {
        const isCompleted = completedRouteIds.includes(r.id);
        const isSelected = selectedRouteId === r.id;
        const latLngs: [number, number][] = r.coordinates.map((c) => [c.lat, c.lng]);

        // Outer halo casing for high legibility over satellite & topo relief
        L.polyline(latLngs, {
          color: strokeCasing,
          weight: isSelected ? 7.5 : isCompleted ? 6 : 4.5,
          lineCap: 'round',
          opacity: 0.85,
        }).addTo(group);

        const poly = L.polyline(latLngs, {
          color: isSelected || isCompleted ? strokePrimary : strokeMuted,
          weight: isSelected ? 4 : isCompleted ? 3 : 2.2,
          dashArray: isCompleted || isSelected ? undefined : '5 4',
          lineCap: 'round',
        }).addTo(group);

        const start = r.coordinates[0];
        const pinSize = isSelected ? 26 : 20;
        const pinHtml = `
          <div style="
            display:flex;align-items:center;justify-content:center;
            width:${pinSize}px;height:${pinSize}px;
            border-radius:9999px;
            background:${isSelected || isCompleted ? strokePrimary : isDarkSurface ? '#18181b' : '#ffffff'};
            color:${isSelected || isCompleted ? (isDarkSurface ? '#0a0a0b' : '#ffffff') : strokePrimary};
            border:2px solid ${strokePrimary};
            box-shadow:0 2px 10px rgba(0,0,0,0.42);
            font-size:10px;font-weight:700;
            transition:transform 0.2s ease;
          ">
            ${isCompleted ? '✓' : '▲'}
          </div>
        `;
        const marker = L.marker([start.lat, start.lng], {
          icon: L.divIcon({
            html: pinHtml,
            className: '',
            iconSize: [pinSize, pinSize],
            iconAnchor: [pinSize / 2, pinSize / 2],
          }),
          zIndexOffset: isSelected ? 400 : 100,
        }).addTo(group);

        poly.on('click', () => onSelectRouteRef.current?.(r.id));
        marker.on('click', () => onSelectRouteRef.current?.(r.id));
      });
    } else if (route && singleTrack) {
      const currentWalked = walkedMetersRef.current;
      const { walked, remaining } = splitTrackAtMeters(singleTrack, currentWalked);

      // Subtle casing under single route tracks
      L.polyline(
        route.coordinates.map((c): [number, number] => [c.lat, c.lng]),
        {
          color: strokeCasing,
          weight: 7,
          lineCap: 'round',
          opacity: 0.75,
        }
      ).addTo(group);

      remainingLineRef.current = L.polyline(remaining, {
        color: strokeMuted,
        weight: 3,
        dashArray: '5 6',
        lineCap: 'round',
      }).addTo(group);

      walkedLineRef.current = L.polyline(walked, {
        color: strokePrimary,
        weight: 4,
        lineCap: 'round',
      }).addTo(group);

      milestoneMarkersRef.current = route.milestones.map((m) => {
        const mPos = getPositionAtMeters(singleTrack, m.km * 1000);
        const reached = currentWalked >= m.km * 1000 - 1;
        const marker = L.marker([mPos.lat, mPos.lng], {
          icon: createMilestoneIcon(reached, strokePrimary, isDarkSurface),
        })
          .bindTooltip(`${m.name} (${m.km}km)`, {
            direction: 'top',
            opacity: 0.94,
            className: 'trail-map-tooltip',
          })
          .addTo(group);
        return { marker, km: m.km, reached };
      });

      const curPos = getPositionAtMeters(singleTrack, currentWalked);
      const hikerIcon = L.divIcon({
        html: `
          <div style="position:relative;width:28px;height:28px;display:flex;align-items:center;justify-content:center;">
            <span class="hiker-pulse-ring" style="
              position:absolute;inset:0;border-radius:9999px;
              border:2px solid ${strokePrimary};
            "></span>
            <span style="
              width:14px;height:14px;border-radius:9999px;
              background:${strokePrimary};
              border:2.5px solid ${isDarkSurface ? '#0a0a0b' : '#ffffff'};
              box-shadow:0 2px 8px rgba(0,0,0,0.45);
            "></span>
          </div>
        `,
        className: '',
        iconSize: [28, 28],
        iconAnchor: [14, 14],
      });

      hikerMarkerRef.current = L.marker([curPos.lat, curPos.lng], {
        icon: hikerIcon,
        zIndexOffset: 500,
      }).addTo(group);
    }
  }, [
    mode,
    routes,
    route,
    singleTrack,
    completedRouteIds,
    selectedRouteId,
    isDarkSurface,
    strokePrimary,
    strokeCasing,
    strokeMuted,
  ]);

  // Render real-world trailhead place labels & surrounding terrain landmarks based on zoom
  useEffect(() => {
    const labelGroup = labelGroupRef.current;
    if (!labelGroup) return;
    labelGroup.clearLayers();

    if (mode === 'footprint') {
      // Show subtle labels only for completed routes on the global footprint overview
      routes
        .filter((r) => completedRouteIds.includes(r.id))
        .forEach((r) => {
          const start = r.coordinates[0];
          const shortName = ROUTE_SHORT_PLACE_LABELS[r.id] ?? r.name;
          const marker = L.marker([start.lat, start.lng], {
            interactive: false,
            icon: L.divIcon({
              html: `
                <div style="
                  padding:2px 6px;border-radius:8px;
                  background:${isDarkSurface ? 'rgba(15,16,20,0.82)' : 'rgba(255,255,255,0.9)'};
                  color:${isDarkSurface ? '#f5f5f3' : '#18181b'};
                  border:1px solid ${isDarkSurface ? 'rgba(255,255,255,0.18)' : 'rgba(24,24,27,0.14)'};
                  font-size:10px;font-weight:600;white-space:nowrap;
                  transform:translate(10px, -50%);
                  box-shadow:0 2px 8px rgba(0,0,0,0.22);
                ">${shortName}</div>
              `,
              className: '',
              iconSize: [0, 0],
            }),
          });
          marker.addTo(labelGroup);
        });
      return;
    }

    if (mode === 'explore') {
      // At overview zoom (< 8), show clickable real-world place labels beside trailheads
      // 星球模式下隐藏文字标签，让小小的地球保持干净，仅保留路线光点
      if (currentZoom < 8 && !isPlanet) {
        routes.forEach((r) => {
          const start = r.coordinates[0];
          const isSelected = selectedRouteId === r.id;
          const shortLabel = ROUTE_SHORT_PLACE_LABELS[r.id] ?? `${r.name} · ${r.region}`;
          const bg = isSelected
            ? strokePrimary
            : isDarkSurface
            ? 'rgba(15, 16, 20, 0.82)'
            : 'rgba(255, 255, 255, 0.92)';
          const fg = isSelected
            ? isDarkSurface
              ? '#0a0a0b'
              : '#ffffff'
            : isDarkSurface
            ? '#f5f5f3'
            : '#18181b';
          const border = isSelected
            ? strokePrimary
            : isDarkSurface
            ? 'rgba(255,255,255,0.18)'
            : 'rgba(24,24,27,0.16)';

          const lblMarker = L.marker([start.lat, start.lng], {
            zIndexOffset: isSelected ? 450 : 120,
            icon: L.divIcon({
              html: `
                <div style="
                  padding:2px 7px;border-radius:8px;
                  background:${bg};color:${fg};
                  border:1px solid ${border};
                  font-size:10px;font-weight:600;white-space:nowrap;
                  transform:translate(12px, -50%);
                  box-shadow:0 2px 8px rgba(0,0,0,0.26);
                  cursor:pointer;
                ">${shortLabel}</div>
              `,
              className: '',
              iconSize: [0, 0],
            }),
          }).addTo(labelGroup);
          lblMarker.on('click', () => onSelectRouteRef.current?.(r.id));
        });
      }

      // When zoomed in (>= 8), reveal surrounding geographic peaks, valleys, passes & lakes
      if (currentZoom >= 8) {
        const activeRouteIds = new Set(routes.map((r) => r.id));
        TRAIL_LANDMARKS.filter((lm) => activeRouteIds.has(lm.routeId)).forEach((lm) => {
          L.marker([lm.lat, lm.lng], {
            interactive: false,
            zIndexOffset: 220,
            icon: L.divIcon({
              html: createLandmarkMarkerHtml(lm, isDarkSurface),
              className: '',
              iconSize: [0, 0],
            }),
          }).addTo(labelGroup);
        });
      }
      return;
    }

    // Single-route modes: preview / focus / replay -> show surrounding terrain landmarks + start/end place labels
    if (route) {
      TRAIL_LANDMARKS.filter((lm) => lm.routeId === route.id).forEach((lm) => {
        L.marker([lm.lat, lm.lng], {
          interactive: false,
          zIndexOffset: 180,
          icon: L.divIcon({
            html: createLandmarkMarkerHtml(lm, isDarkSurface),
            className: '',
            iconSize: [0, 0],
          }),
        }).addTo(labelGroup);
      });
    }
  }, [
    mode,
    routes,
    route,
    completedRouteIds,
    selectedRouteId,
    currentZoom,
    isPlanet,
    isDarkSurface,
    strokePrimary,
  ]);

  // Update walked progress in-place without clearing/rebuilding Leaflet layers
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !singleTrack) return;
    if (mode === 'explore' || mode === 'footprint') return;

    const { walked, remaining } = splitTrackAtMeters(singleTrack, walkedMeters);
    remainingLineRef.current?.setLatLngs(remaining);
    walkedLineRef.current?.setLatLngs(walked);

    milestoneMarkersRef.current.forEach((entry) => {
      const nowReached = walkedMeters >= entry.km * 1000 - 1;
      if (nowReached !== entry.reached) {
        entry.reached = nowReached;
        entry.marker.setIcon(createMilestoneIcon(nowReached, strokePrimary, isDarkSurface));
      }
    });

    const curPos = getPositionAtMeters(singleTrack, walkedMeters);
    hikerMarkerRef.current?.setLatLng([curPos.lat, curPos.lng]);

    if ((mode === 'focus' || mode === 'replay') && autoFollowRef.current) {
      map.panTo([curPos.lat, curPos.lng], {
        animate: mode === 'focus',
        duration: 0.2,
      });
    }
  }, [mode, singleTrack, walkedMeters, strokePrimary, isDarkSurface]);

  // 10-second auto-follow recovery in focus mode
  useEffect(() => {
    if (mode !== 'focus' || autoFollow) return;
    const t = setTimeout(() => setAutoFollow(true), 10000);
    return () => clearTimeout(t);
  }, [mode, autoFollow]);

  const handleRecenter = () => {
    const map = mapRef.current;
    if (!map) return;
    if (mode === 'focus' && singleTrack) {
      setAutoFollow(true);
      const pos = getPositionAtMeters(singleTrack, walkedMeters);
      map.flyTo([pos.lat, pos.lng], Math.max(map.getZoom(), 13), { duration: 0.5 });
    } else if (route && route.coordinates.length > 0) {
      const bounds = L.latLngBounds(route.coordinates.map((c) => [c.lat, c.lng]));
      map.fitBounds(bounds, { padding: [36, 36] });
    }
  };

  const handleZoomIn = () => {
    mapRef.current?.zoomIn();
  };

  const handleZoomOut = () => {
    mapRef.current?.zoomOut();
  };

  const handleGlobalOverview = () => {
    onResetGlobal?.();
    mapRef.current?.flyToBounds(GLOBAL_BOUNDS, {
      padding: [28, 28],
      maxZoom: 4,
      duration: 0.75,
    });
  };

  const activeLayerMeta =
    LAYER_OPTIONS.find((opt) => opt.key === mapStyle) ?? LAYER_OPTIONS[0];

  return (
    <div className={`relative w-full h-full overflow-hidden ${className}`}>
      <div ref={containerRef} className="w-full h-full z-[1]" />

      {/* Subtle architectural topo fallback watermark if offline / tiles fail */}
      {tileError && (
        <div className="pointer-events-none absolute top-3 left-3 z-20 px-2.5 py-1 rounded-lg bg-[var(--bg-surface)]/85 border border-[var(--hairline)] text-[10px] text-[var(--ink-muted)]">
          地图离线模式 · 轨迹与计时正常运行
        </div>
      )}

      {/* Map Toolbar (Layer Switcher + Optional Zoom/Global Overview) */}
      {(onChangeMapStyle || showZoomControls) && (
        <div className={`absolute z-20 flex flex-col items-end gap-1.5 ${controlsClassName}`}>
          {onChangeMapStyle && (
            <div className="relative">
              <button
                type="button"
                onClick={() => setShowLayerMenu((v) => !v)}
                aria-label="切换地图图层"
                className="min-h-[38px] px-2.5 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md text-[11px] font-medium text-[var(--ink-primary)] shadow-md flex items-center gap-1.5 whitespace-nowrap active:scale-95 transition-transform"
              >
                <Layers className="w-3.5 h-3.5 shrink-0" />
                <span>{activeLayerMeta.label}</span>
              </button>

              {showLayerMenu && (
                <div className="absolute right-0 mt-1.5 w-44 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]/95 backdrop-blur-xl p-1.5 shadow-2xl space-y-0.5 z-30">
                  {LAYER_OPTIONS.map((opt) => {
                    const isCurrent =
                      mapStyle === opt.key ||
                      (opt.key === 'auto' &&
                        (mapStyle === 'carto_dark' || mapStyle === 'carto_light'));
                    return (
                      <button
                        key={opt.key}
                        type="button"
                        onClick={() => {
                          onChangeMapStyle(opt.key);
                          setShowLayerMenu(false);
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
          )}

          {showZoomControls && (
            <div className="flex flex-col rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)]/90 backdrop-blur-md shadow-md overflow-hidden divide-y divide-[var(--hairline)]">
              <button
                type="button"
                onClick={handleZoomIn}
                aria-label="放大地图"
                className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)] active:scale-95 transition-transform"
              >
                <Plus className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={handleZoomOut}
                aria-label="缩小地图"
                className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)] active:scale-95 transition-transform"
              >
                <Minus className="w-4 h-4" />
              </button>
              {mode === 'explore' && (
                <button
                  type="button"
                  onClick={handleGlobalOverview}
                  aria-label="全球全览"
                  title="回到全球全览"
                  className="w-9 h-9 flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)] active:scale-95 transition-transform"
                >
                  <Globe className="w-4 h-4" />
                </button>
              )}
            </div>
          )}
        </div>
      )}

      {mode === 'focus' && !autoFollow && (
        <button
          type="button"
          onClick={handleRecenter}
          className="absolute bottom-4 right-4 z-20 flex items-center gap-1.5 px-3 py-2 rounded-full bg-[var(--bg-surface)]/90 border border-[var(--hairline)] text-xs font-medium text-[var(--ink-primary)] shadow-lg backdrop-blur-md active:scale-95 transition-transform"
        >
          <LocateFixed className="w-3.5 h-3.5" />
          <span>回跟随</span>
        </button>
      )}
    </div>
  );
};

