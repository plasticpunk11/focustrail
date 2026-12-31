import { useCallback, useEffect, useRef, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { GlobeViewport, type FlyRequest } from './components/GlobeViewport';
import type { ViewPose } from './components/viewPose';
import { getDestinationById } from './globe/destinations';
import { mapLibreZoomToGlobeDistance } from './globe/mapPalette';
import {
  DEFAULT_VISUAL_TUNING,
  type GlobeLayers,
  type LightingMode,
  type MoodId,
  type VisualTuning,
} from './globe/styles';
import './index.css';

const SOURCE = 'focustrail-globe-webview';

const PREFS: {
  styleId: 'ne2';
  moodId: MoodId;
  tuning: VisualTuning;
  lightingMode: LightingMode;
  layers: GlobeLayers;
  labelMode: 'smart';
  sunAngle: number;
  sunLat: number;
} = {
  styleId: 'ne2',
  moodId: 'cinematic',
  tuning: { ...DEFAULT_VISUAL_TUNING },
  lightingMode: 'fusion',
  layers: {
    aurora: true,
    clouds: true,
    orbits: true,
    refLabels: true,
    roads: false,
  },
  labelMode: 'smart',
  sunAngle: 34,
  sunLat: 16,
};

function postToParent(message: Record<string, unknown>): void {
  try {
    window.parent?.postMessage(JSON.stringify({ source: SOURCE, ...message }), '*');
  } catch {
    // 父窗口不可达时静默（单独打开 embed.html 预览也不应报错）。
  }
}

function isFiniteNumber(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value);
}

function GlobeEmbed() {
  const [autoRotate, setAutoRotate] = useState(true);
  const [paused, setPaused] = useState(false);
  const [flyRequest, setFlyRequest] = useState<FlyRequest | null>(null);
  const [restorePose, setRestorePose] = useState<(ViewPose & { token: number }) | null>(null);
  const [selectedDestinationId, setSelectedDestinationId] = useState<string | null>(null);
  const [selectedRouteId, setSelectedRouteId] = useState<string | null>(null);
  const readyRef = useRef(false);
  const awaitingInitialPoseRef = useRef(true);
  const restoreTokenRef = useRef(0);
  const flyIdRef = useRef(0);

  useEffect(() => {
    const onMessage = (event: MessageEvent) => {
      let data: unknown = event.data;
      if (typeof data === 'string') {
        try {
          data = JSON.parse(data);
        } catch {
          return;
        }
      }
      if (!data || typeof data !== 'object') return;
      const message = data as Record<string, unknown>;
      if (message.source !== SOURCE) return;
      switch (message.type) {
        case 'pause':
          setPaused(Boolean(message.paused));
          break;
        case 'autoRotate':
          setAutoRotate(Boolean(message.value));
          break;
        case 'reset':
          if (
            isFiniteNumber(message.lat) &&
            isFiniteNumber(message.lon) &&
            isFiniteNumber(message.zoomMl)
          ) {
            const dist = Math.max(
              1.11,
              Math.min(
                6.2,
                mapLibreZoomToGlobeDistance(
                  message.zoomMl,
                  message.lat,
                  window.innerHeight || 900,
                  40,
                  1.0
                )
              )
            );
            flyIdRef.current += 1;
            setFlyRequest({
              id: flyIdRef.current,
              lat: message.lat,
              lon: message.lon,
              dist,
              duration: 1.25,
            });
          }
          break;
        case 'restore':
          if (
            isFiniteNumber(message.lat) &&
            isFiniteNumber(message.lon) &&
            isFiniteNumber(message.zoomMl)
          ) {
            awaitingInitialPoseRef.current = false;
            restoreTokenRef.current += 1;
            setRestorePose({
              lat: message.lat,
              lon: message.lon,
              zoomMl: message.zoomMl,
              token: restoreTokenRef.current,
            });
          }
          break;
        default:
          break;
      }
    };
    window.addEventListener('message', onMessage);
    return () => window.removeEventListener('message', onMessage);
  }, []);

  const handlePoseChange = useCallback((pose: ViewPose) => {
    if (!readyRef.current) {
      readyRef.current = true;
      postToParent({ type: 'ready' });
      // 等父窗口下发首次 restore（适配 Flutter 视口的初始距离）后再回传位姿，
      // 避免参考默认 3.68 提前触发壳层的自动旋转暂停 / 2D 预热。
      window.setTimeout(() => {
        awaitingInitialPoseRef.current = false;
      }, 1500);
    }
    if (awaitingInitialPoseRef.current) return;
    postToParent({ type: 'pose', lat: pose.lat, lon: pose.lon, zoomMl: pose.zoomMl });
  }, []);

  const handlePreload2D = useCallback((pose: ViewPose) => {
    postToParent({ type: 'preload2d', lat: pose.lat, lon: pose.lon, zoomMl: pose.zoomMl });
  }, []);

  const handleEnter2D = useCallback((pose: ViewPose) => {
    postToParent({ type: 'enter2d', lat: pose.lat, lon: pose.lon, zoomMl: pose.zoomMl });
  }, []);

  const handleUserInteract = useCallback(() => {
    setAutoRotate(false);
    postToParent({ type: 'userInteract' });
  }, []);

  const handleSelectDestination = useCallback((id: string | null) => {
    setSelectedDestinationId(id);
    if (id) {
      const dest = getDestinationById(id);
      setSelectedRouteId(dest?.routes[0]?.id ?? null);
      setAutoRotate(false);
      postToParent({ type: 'userInteract' });
    } else {
      setSelectedRouteId(null);
    }
  }, []);

  const handleHoverChange = useCallback(() => {}, []);

  return (
    <GlobeViewport
      styleId={PREFS.styleId}
      moodId={PREFS.moodId}
      tuning={PREFS.tuning}
      lightingMode={PREFS.lightingMode}
      layers={PREFS.layers}
      labelMode={PREFS.labelMode}
      sunAngle={PREFS.sunAngle}
      sunLat={PREFS.sunLat}
      autoRotate={autoRotate}
      resetSignal={0}
      flyRequest={flyRequest}
      paused={paused}
      showOverlays={false}
      restorePose={restorePose}
      selectedDestinationId={selectedDestinationId}
      selectedRouteId={selectedRouteId}
      onSelectDestination={handleSelectDestination}
      onUserInteract={handleUserInteract}
      onHoverChange={handleHoverChange}
      onCameraPoseChange={handlePoseChange}
      onPreload2D={handlePreload2D}
      onEnter2D={handleEnter2D}
    />
  );
}

createRoot(document.getElementById('root')!).render(<GlobeEmbed />);
