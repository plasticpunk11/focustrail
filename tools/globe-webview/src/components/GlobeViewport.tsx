import { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { HIKING_DESTINATIONS, getDestinationById } from '../globe/destinations';
import { MAJOR_ANCHORS } from '../globe/geoData';
import { buildDestinationMarker, type MarkerEntry } from '../globe/markers';
import {
  getRealEarthMaps,
  startRealMapsLoad,
  subscribeRealEarthMaps,
} from '../globe/realMaps';
import {
  VignettePostShader,
  createAtmosphereMaterial,
  createAuroraMaterial,
  createAuroraOvalGeometry,
  createCloudMaterial,
  createCosmosBackdropMaterial,
  createEarthMaterial,
  createHairlineOrbitRing,
  createInnerAtmosphereMaterial,
  createKeplerianDustBelt,
  createMeteorSystem,
  createPlanetaryRingBelt,
  createStarfield,
  type SharedEarthUniforms,
} from '../globe/shaders';
import type {
  GlobeLayers,
  GlobeStyleId,
  HoverInfo,
  LabelMode,
  LightingMode,
  MoodId,
  VisualTuning,
} from '../globe/styles';
import { GLOBE_STYLES, MOOD_PRESETS } from '../globe/styles';
import {
  disposeAllGlobeTextures,
  getGlobeTextures,
  latLonToVec3,
  pickRegionAtLatLon,
  vec3ToLatLon,
} from '../globe/textureBuilder';
import {
  createOverlayTileLayer,
  createSphericalTileLayer,
  type OverlayTileLayer,
  type SphericalTileLayer,
} from '../globe/tileLayer';
import { createVectorBorders } from '../globe/vectorBorders';
import {
  MAP_PALETTE,
  ZOOM_HANDOFF,
  camDistanceToZoomPct,
  clampMercatorLat,
  globeDistanceToMapLibreZoom,
  mapLibreZoomToGlobeDistance,
  normalizeLon,
} from '../globe/mapPalette';
import { DestinationPinCard } from './DestinationPinCard';
import type { ViewPose } from './viewPose';

export interface FlyRequest {
  id: number;
  lat: number;
  lon: number;
  dist: number;
  duration?: number;
}

export interface ZoomAction {
  id: number;
  type: 'in' | 'out' | 'north';
}

export interface GlobeViewportProps {
  styleId: GlobeStyleId;
  moodId: MoodId;
  tuning: VisualTuning;
  lightingMode: LightingMode;
  layers: GlobeLayers;
  labelMode: LabelMode;
  sunAngle: number;
  sunLat?: number;
  autoRotate: boolean;
  resetSignal: number;
  flyRequest?: FlyRequest | null;
  zoomAction?: ZoomAction | null;
  /** True while the 2D MapLibre map fully owns the screen (pauses 3D WebGL draws) */
  paused?: boolean;
  /** Render the reference semantic labels + Polaroid pin cards (off when embedded in Flutter) */
  showOverlays?: boolean;
  /** Visual opacity (0..1) controlled by the parent crossfade coordinator */
  opacity?: number;
  /** Restores exact center and distance when returning from 2D flat map */
  restorePose?: (ViewPose & { token: number }) | null;
  selectedDestinationId: string | null;
  selectedRouteId: string | null;
  externalHoveredDestinationId?: string | null;
  onSelectDestination: (id: string | null) => void;
  onUserInteract?: () => void;
  onHoverChange: (info: HoverInfo | null) => void;
  onZoomChange?: (zoomPercent: number) => void;
  onTileZoomChange?: (tileZoom: number) => void;
  onCameraPoseChange?: (pose: ViewPose) => void;
  onPreload2D?: (pose: ViewPose) => void;
  onEnter2D?: (pose: ViewPose) => void;
}

const EARTH_RADIUS = 1.0;
const DEFAULT_CAM_DISTANCE = 3.68;
const MIN_CAM_DISTANCE = 1.055;
const MAX_CAM_DISTANCE = 6.2;
const DEFAULT_LAT = 26;
const DEFAULT_LON = 74;

// Module-scope reusable math helpers (zero GC in render loop)
const _vecA = new THREE.Vector3();
const _vecB = new THREE.Vector3();
const _camDir = new THREE.Vector3();
const _sunTarget = new THREE.Vector3();
const _focusTarget = new THREE.Vector3();
const _quatA = new THREE.Quaternion();
const _quatB = new THREE.Quaternion();
const _colorA = new THREE.Color();
const _colorB = new THREE.Color();
const _colorC = new THREE.Color();
const _colorD = new THREE.Color();

// Precompute 3D anchors for semantic labels
const ANCHOR_POSITIONS = MAJOR_ANCHORS.map((anchor) => ({
  anchor,
  pos: latLonToVec3(anchor.lat, anchor.lon, EARTH_RADIUS * 1.022),
}));

// Polaroid card pointer tip anchors directly above the flush terrain anchor dot
const DEST_LABEL_POSITIONS = HIKING_DESTINATIONS.map((dest) => ({
  dest,
  pos: latLonToVec3(dest.lat, dest.lon, EARTH_RADIUS * 1.004),
}));

function easeInOutCubic(t: number): number {
  return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
}

function detectSoftwareWebGL(): boolean {
  try {
    const probe = document.createElement('canvas');
    const gl = probe.getContext('webgl2') || probe.getContext('webgl');
    if (!gl) return true;
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
    const gpu = String(gl.getParameter(param) ?? '');
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    return /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
  } catch {
    return true;
  }
}

interface FlyAnim {
  startDir: THREE.Vector3;
  endDir: THREE.Vector3;
  startDist: number;
  endDist: number;
  arcLift: number;
  elapsed: number;
  duration: number;
}

export function GlobeViewport({
  styleId,
  moodId,
  tuning,
  lightingMode,
  layers,
  labelMode,
  sunAngle,
  sunLat = 18,
  autoRotate,
  resetSignal,
  flyRequest,
  zoomAction,
  paused = false,
  showOverlays = true,
  opacity = 1,
  restorePose = null,
  selectedDestinationId,
  selectedRouteId,
  externalHoveredDestinationId = null,
  onSelectDestination,
  onUserInteract,
  onHoverChange,
  onZoomChange,
  onTileZoomChange,
  onCameraPoseChange,
  onPreload2D,
  onEnter2D,
}: GlobeViewportProps) {
  const mountRef = useRef<HTMLDivElement | null>(null);
  const anchorElsRef = useRef<(HTMLDivElement | null)[]>([]);
  const destLabelElsRef = useRef<(HTMLButtonElement | null)[]>([]);
  const [webglError, setWebglError] = useState(false);

  const isLightTheme = GLOBE_STYLES[styleId].isLightTheme;

  // Mirror React props in refs so WebGL lifecycle never tears down
  const propsRef = useRef({
    styleId,
    moodId,
    tuning,
    lightingMode,
    layers,
    labelMode,
    sunAngle,
    sunLat,
    autoRotate,
    paused,
    selectedDestinationId,
    selectedRouteId,
    externalHoveredDestinationId,
    onSelectDestination,
    onUserInteract,
    onHoverChange,
    onZoomChange,
    onTileZoomChange,
    onCameraPoseChange,
    onPreload2D,
    onEnter2D,
  });
  propsRef.current = {
    styleId,
    moodId,
    tuning,
    lightingMode,
    layers,
    labelMode,
    sunAngle,
    sunLat,
    autoRotate,
    paused,
    selectedDestinationId,
    selectedRouteId,
    externalHoveredDestinationId,
    onSelectDestination,
    onUserInteract,
    onHoverChange,
    onZoomChange,
    onTileZoomChange,
    onCameraPoseChange,
    onPreload2D,
    onEnter2D,
  };

  // Imperative fly-to queue handled seamlessly inside the render loop
  const flyRequestRef = useRef<{ lat: number; lon: number; dist: number; duration?: number } | null>(null);
  const zoomTargetDistRef = useRef<number | null>(null);
  const restorePoseRef = useRef<(ViewPose & { token: number }) | null>(null);
  const lastRestoreTokenRef = useRef<number>(-1);
  const exit2DGraceUntilRef = useRef<number>(0);

  useEffect(() => {
    if (!restorePose || restorePose.token === lastRestoreTokenRef.current) return;
    lastRestoreTokenRef.current = restorePose.token;
    flyRequestRef.current = null;
    zoomTargetDistRef.current = null;
    restorePoseRef.current = restorePose;
    exit2DGraceUntilRef.current = performance.now() + 750;
  }, [restorePose]);

  const lastResetSignalRef = useRef(resetSignal);
  useEffect(() => {
    if (resetSignal !== lastResetSignalRef.current) {
      lastResetSignalRef.current = resetSignal;
      zoomTargetDistRef.current = null;
      flyRequestRef.current = {
        lat: DEFAULT_LAT,
        lon: DEFAULT_LON,
        dist: DEFAULT_CAM_DISTANCE,
        duration: 1.25,
      };
    }
  }, [resetSignal]);

  // Listen to one-click cinematic camera preset fly requests
  const lastFlyIdRef = useRef<number>(flyRequest?.id ?? -1);
  useEffect(() => {
    if (!flyRequest || flyRequest.id === lastFlyIdRef.current) return;
    lastFlyIdRef.current = flyRequest.id;
    zoomTargetDistRef.current = null;
    flyRequestRef.current = {
      lat: flyRequest.lat,
      lon: flyRequest.lon,
      dist: flyRequest.dist,
      duration: flyRequest.duration,
    };
  }, [flyRequest]);

  // Listen to corner +/-/North quick buttons (ignored while paused in 2D mode)
  const lastZoomActionIdRef = useRef<number>(zoomAction?.id ?? -1);
  const zoomActionRef = useRef<ZoomAction | null>(null);
  useEffect(() => {
    if (!zoomAction || zoomAction.id === lastZoomActionIdRef.current) return;
    lastZoomActionIdRef.current = zoomAction.id;
    if (paused) return;
    zoomActionRef.current = zoomAction;
  }, [zoomAction, paused]);

  // Fly smoothly whenever selectedDestinationId changes (only while in 3D mode)
  const lastDestIdRef = useRef<string | null>(selectedDestinationId);
  useEffect(() => {
    if (selectedDestinationId === lastDestIdRef.current) return;
    lastDestIdRef.current = selectedDestinationId;
    if (paused) return;
    zoomTargetDistRef.current = null;
    if (!selectedDestinationId) {
      flyRequestRef.current = {
        lat: DEFAULT_LAT,
        lon: DEFAULT_LON,
        dist: DEFAULT_CAM_DISTANCE,
        duration: 1.25,
      };
      return;
    }
    const dest = getDestinationById(selectedDestinationId);
    if (dest) {
      flyRequestRef.current = {
        lat: dest.lat + dest.viewOffset[0],
        lon: dest.lon + dest.viewOffset[1],
        dist: dest.zoomDistance,
        duration: 1.45,
      };
    }
  }, [selectedDestinationId, paused]);

  // Smoothly swap base day texture & tile streaming source on style change
  const earthMatRef = useRef<THREE.ShaderMaterial | null>(null);
  const tileLayerRef = useRef<SphericalTileLayer | null>(null);
  const refOverlayRef = useRef<OverlayTileLayer | null>(null);
  const roadsOverlayRef = useRef<OverlayTileLayer | null>(null);
  const maxAnisoRef = useRef(1);

  const pickBestBaseTexture = (id: GlobeStyleId): THREE.Texture => {
    return getGlobeTextures(id, maxAnisoRef.current).dayMap;
  };

  useEffect(() => {
    if (!earthMatRef.current) return;
    earthMatRef.current.uniforms.uDayMap.value = pickBestBaseTexture(styleId);
    tileLayerRef.current?.setStyle(styleId);
  }, [styleId]);

  useEffect(() => {
    const palette = GLOBE_STYLES[styleId];
    refOverlayRef.current?.setConfig(
      palette.refOverlayUrl,
      layers.refLabels,
      palette.isLightTheme ? 0.92 : 0.95
    );
    roadsOverlayRef.current?.setConfig(
      palette.roadsOverlayUrl,
      layers.roads,
      0.92
    );
  }, [styleId, layers.refLabels, layers.roads]);

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    const isSoftwareGl = detectSoftwareWebGL();
    const prefersReducedMotion =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    const width = container.clientWidth || window.innerWidth;
    const height = container.clientHeight || window.innerHeight;

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({
        antialias: !isSoftwareGl,
        powerPreference: 'high-performance',
        alpha: false,
      });
    } catch {
      setWebglError(true);
      return;
    }

    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.06;
    const pixelRatio = isSoftwareGl ? 1 : Math.min(window.devicePixelRatio || 1, 2);
    renderer.setPixelRatio(pixelRatio);
    renderer.setSize(width, height);
    renderer.domElement.style.display = 'block';
    renderer.domElement.style.width = '100%';
    renderer.domElement.style.height = '100%';
    renderer.domElement.style.cursor = 'grab';
    container.appendChild(renderer.domElement);

    const maxAniso = renderer.capabilities.getMaxAnisotropy();
    maxAnisoRef.current = maxAniso;

    const handleContextLost = (e: Event) => {
      e.preventDefault();
      setWebglError(true);
    };
    const handleContextRestored = () => {
      setWebglError(false);
    };
    renderer.domElement.addEventListener('webglcontextlost', handleContextLost);
    renderer.domElement.addEventListener('webglcontextrestored', handleContextRestored);

    const scene = new THREE.Scene();
    const initialPalette = GLOBE_STYLES[propsRef.current.styleId];
    const initialMood = MOOD_PRESETS[propsRef.current.moodId];
    scene.background = new THREE.Color(initialMood.spaceBg);

    const camera = new THREE.PerspectiveCamera(40, width / height, 0.012, 160);
    latLonToVec3(DEFAULT_LAT, DEFAULT_LON, DEFAULT_CAM_DISTANCE, camera.position);
    camera.lookAt(0, 0, 0);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = !isSoftwareGl;
    controls.dampingFactor = 0.065;
    controls.enablePan = false;
    controls.rotateSpeed = 0.56;
    controls.zoomSpeed = 0.85;
    controls.minDistance = MIN_CAM_DISTANCE;
    controls.maxDistance = MAX_CAM_DISTANCE;
    controls.autoRotate = propsRef.current.autoRotate;
    controls.autoRotateSpeed = 0.28;

    let activeFly: FlyAnim | null = null;

    const handleControlStart = () => {
      activeFly = null;
      flyRequestRef.current = null;
      zoomTargetDistRef.current = null;
      renderer.domElement.style.cursor = 'grabbing';
      if (propsRef.current.autoRotate) {
        propsRef.current.onUserInteract?.();
      }
    };
    const handleControlEnd = () => {
      renderer.domElement.style.cursor = 'grab';
    };
    controls.addEventListener('start', handleControlStart);
    controls.addEventListener('end', handleControlEnd);

    const sunDir = latLonToVec3(propsRef.current.sunLat, propsRef.current.sunAngle, 1);

    // 1. Deep-Space Galactic Backdrop Dome (Milky Way + dark dust rifts + distant Sun corona)
    const backdropGeo = new THREE.SphereGeometry(68, 40, 28);
    const backdropMat = createCosmosBackdropMaterial(initialMood, sunDir);
    backdropMat.uniforms.uDirectOutput.value = isSoftwareGl ? 1.0 : 0.0;
    const backdropMesh = new THREE.Mesh(backdropGeo, backdropMat);
    scene.add(backdropMesh);

    // 2. 3-Tier Astronomical Blackbody Starfield (galactic band + bright Airy diffraction spikes)
    const starfield = createStarfield(4200);
    const starMat = starfield.material as THREE.ShaderMaterial;
    starMat.uniforms.uGlobalOpacity.value = initialMood.starOpacityDay;
    starMat.uniforms.uSpikeBoost.value = initialMood.starSpikeBoost;
    scene.add(starfield);

    // 2b. Subtle Occasional Deep-Space Shooting Meteors
    const meteorSystem = createMeteorSystem(4);
    scene.add(meteorSystem.group);

    // 3. Base Earth Sphere (instant local fallback -> upgrades smoothly to NASA Black Marble / SRTM relief)
    const textures = getGlobeTextures(propsRef.current.styleId, maxAniso);
    const realInit = getRealEarthMaps();
    const initDayMap = textures.dayMap;

    const earthGeo = new THREE.SphereGeometry(EARTH_RADIUS, 128, 96);
    const earthMat = createEarthMaterial(
      initialPalette,
      initialMood,
      initDayMap,
      realInit.normalMap ?? textures.normalMap,
      realInit.dataMap ?? textures.dataMap,
      realInit.night ?? textures.nightMap,
      realInit.dark ?? textures.nightMap,
      sunDir
    );
    const initTerm = propsRef.current.lightingMode === 'day' ? 0.0 : 1.0;
    const initNight = propsRef.current.lightingMode === 'night' ? 1.0 : 0.0;
    earthMat.uniforms.uDirectOutput.value = isSoftwareGl ? 1.0 : 0.0;
    earthMat.uniforms.uTerminatorEnabled.value = initTerm;
    earthMat.uniforms.uNightWeight.value = initNight;
    earthMat.uniforms.uCloudsEnabled.value = propsRef.current.layers.clouds ? 1.0 : 0.0;
    earthMat.uniforms.uAuroraEnabled.value = propsRef.current.layers.aurora ? 1.0 : 0.0;
    earthMatRef.current = earthMat;
    const earthMesh = new THREE.Mesh(earthGeo, earthMat);
    earthMesh.renderOrder = 1;
    scene.add(earthMesh);

    // 3b. Stream real open-source NASA Black Marble, dark canvas + SRTM elevation relief in background
    startRealMapsLoad(maxAniso);
    const unsubscribeRealMaps = subscribeRealEarthMaps(() => {
      const real = getRealEarthMaps();
      if (real.normalMap) earthMat.uniforms.uNormalMap.value = real.normalMap;
      if (real.dataMap) earthMat.uniforms.uDataMap.value = real.dataMap;
      if (real.night) {
        earthMat.uniforms.uNightMap.value = real.night;
        cloudMat.uniforms.uNightMap.value = real.night;
      }
      if (real.dark) earthMat.uniforms.uDarkMap.value = real.dark;
    });

    // 3c. Dynamic Multi-LOD Spherical Slippy Map Tile Layer
    const tileLayer = createSphericalTileLayer(
      EARTH_RADIUS,
      earthMat.uniforms as unknown as SharedEarthUniforms,
      maxAniso,
      propsRef.current.styleId
    );
    tileLayerRef.current = tileLayer;
    scene.add(tileLayer.group);

    // 3d. Razor-sharp 50m Natural Earth vector country borders & coastlines
    const vectorBorders = createVectorBorders(EARTH_RADIUS);
    vectorBorders.bordersMat.color.set(initialPalette.vectorBorderColor);
    vectorBorders.bordersMat.opacity = initialPalette.vectorBorderOpacity;
    vectorBorders.coastsMat.color.set(initialPalette.vectorCoastColor);
    vectorBorders.coastsMat.opacity = initialPalette.vectorCoastOpacity;
    scene.add(vectorBorders.group);

    // 3e. Official Esri Transparent Reference Boundaries/Places & Transportation/Roads Overlays
    const roadsOverlayLayer = createOverlayTileLayer(
      EARTH_RADIUS + 0.0048,
      3.2,
      maxAniso,
      3,
      12
    );
    roadsOverlayLayer.setConfig(
      initialPalette.roadsOverlayUrl,
      propsRef.current.layers.roads,
      0.92
    );
    roadsOverlayRef.current = roadsOverlayLayer;
    scene.add(roadsOverlayLayer.group);

    const refOverlayLayer = createOverlayTileLayer(
      EARTH_RADIUS + 0.0054,
      3.6,
      maxAniso,
      2,
      12
    );
    refOverlayLayer.setConfig(
      initialPalette.refOverlayUrl,
      propsRef.current.layers.refLabels,
      initialPalette.isLightTheme ? 0.92 : 0.95
    );
    refOverlayRef.current = refOverlayLayer;
    scene.add(refOverlayLayer.group);

    // 4. Dual-Deck Volumetric Cloud Layer (cumulus + wispy cirrus + golden terminator rim)
    const cloudGeo = new THREE.SphereGeometry(EARTH_RADIUS * 1.016, 96, 64);
    const cloudMat = createCloudMaterial(
      initialPalette,
      initialMood,
      sunDir,
      realInit.night ?? textures.nightMap
    );
    cloudMat.uniforms.uTerminatorEnabled.value = initTerm;
    cloudMat.uniforms.uNightWeight.value = initNight;
    cloudMat.uniforms.uLayerFade.value = propsRef.current.layers.clouds ? 1.0 : 0.0;
    const cloudMesh = new THREE.Mesh(cloudGeo, cloudMat);
    cloudMesh.renderOrder = 2;
    scene.add(cloudMesh);

    // 5a. Front-Side Inner Atmospheric Scattering Limb Veil (ISS cyan air cushion)
    const innerAtmoGeo = new THREE.SphereGeometry(EARTH_RADIUS * 1.012, 84, 60);
    const innerAtmoMat = createInnerAtmosphereMaterial(initialMood, sunDir);
    innerAtmoMat.uniforms.uTerminatorEnabled.value = initTerm;
    innerAtmoMat.uniforms.uNightWeight.value = initNight;
    const innerAtmoMesh = new THREE.Mesh(innerAtmoGeo, innerAtmoMat);
    innerAtmoMesh.renderOrder = 3;
    scene.add(innerAtmoMesh);

    // 5b. Outer Rayleigh + Mie Atmospheric Halo (BackSide additive corona)
    const atmoGeo = new THREE.SphereGeometry(EARTH_RADIUS * 1.15, 76, 52);
    const atmoMat = createAtmosphereMaterial(initialMood, sunDir);
    atmoMat.uniforms.uTerminatorEnabled.value = initTerm;
    atmoMat.uniforms.uNightWeight.value = initNight;
    const atmoMesh = new THREE.Mesh(atmoGeo, atmoMat);
    atmoMesh.renderOrder = 0;
    scene.add(atmoMesh);

    // 6. Geomagnetic-Tilted Multi-Spectrum Dipole Aurora Curtains (North + South ovals)
    const auroraTiltGroup = new THREE.Group();
    auroraTiltGroup.rotation.set(0.09, 0, 0.20); // ~11.5° real geomagnetic dipole tilt
    const auroraSpinGroup = new THREE.Group();
    auroraTiltGroup.add(auroraSpinGroup);

    const auroraConfigs = [
      { lat: 70.0, height: 0.165, wave: 0.048, seed: 0.4 },
      { lat: 66.8, height: 0.135, wave: 0.056, seed: 2.3 },
      { lat: 63.6, height: 0.105, wave: 0.042, seed: 4.1 },
      { lat: -69.5, height: 0.155, wave: 0.046, seed: 1.7 },
      { lat: -66.0, height: 0.125, wave: 0.052, seed: 3.6 },
      { lat: -63.0, height: 0.095, wave: 0.038, seed: 5.5 },
    ];
    const auroraGeos: THREE.BufferGeometry[] = [];
    const auroraMats: THREE.ShaderMaterial[] = [];

    auroraConfigs.forEach((cfg) => {
      const geo = createAuroraOvalGeometry(
        EARTH_RADIUS * 1.018,
        cfg.height,
        cfg.lat,
        cfg.wave,
        224,
        18,
        cfg.seed
      );
      const mat = createAuroraMaterial(initialMood, sunDir, cfg.seed);
      mat.uniforms.uLayerFade.value = propsRef.current.layers.aurora ? 1.0 : 0.0;
      const ribbon = new THREE.Mesh(geo, mat);
      ribbon.renderOrder = 4;
      auroraSpinGroup.add(ribbon);
      auroraGeos.push(geo);
      auroraMats.push(mat);
    });
    scene.add(auroraTiltGroup);

    // 7. Whisper-Thin Poetic Celestial Dust Ring Belt (refined, airy, never competes with Earth!)
    const orbitGroup = new THREE.Group();
    orbitGroup.rotation.set(0.26, 0.14, -0.34);

    const ringBelt = createPlanetaryRingBelt(1.24, 1.62, initialMood, sunDir, EARTH_RADIUS);
    ringBelt.renderOrder = 4;
    const ringBeltMat = ringBelt.material as THREE.ShaderMaterial;

    const dustBelt = createKeplerianDustBelt(initialMood, sunDir, 1.24, 1.66, 720, EARTH_RADIUS);
    dustBelt.renderOrder = 4;
    const dustBeltMat = dustBelt.material as THREE.ShaderMaterial;

    const guideInner = createHairlineOrbitRing(
      1.23,
      0.0030,
      initialMood.ringGuideColor,
      initialMood.ringAccentColor,
      initialMood.ringGuideOpacity,
      sunDir,
      0,
      EARTH_RADIUS
    );
    guideInner.renderOrder = 4;

    const guideOuter = createHairlineOrbitRing(
      1.66,
      0.0026,
      initialMood.ringGuideColor,
      initialMood.ringAccentColor,
      initialMood.ringGuideOpacity * 0.78,
      sunDir,
      40,
      EARTH_RADIUS
    );
    guideOuter.renderOrder = 4;

    const guideOuterTilt = createHairlineOrbitRing(
      1.80,
      0.0022,
      initialMood.ringGuideColor,
      initialMood.ringAccentColor,
      initialMood.ringGuideOpacity * 0.42,
      sunDir,
      0,
      EARTH_RADIUS
    );
    guideOuterTilt.rotation.set(0.14, -0.3, 0.16);
    guideOuterTilt.renderOrder = 4;

    orbitGroup.add(ringBelt, dustBelt, guideInner, guideOuter, guideOuterTilt);
    scene.add(orbitGroup);

    const guideMeshes = [guideInner, guideOuter, guideOuterTilt];
    const guideMats = guideMeshes.map((m) => m.material as THREE.ShaderMaterial);

    // 8. Flush Surface Anchor Dots & Geodesic Painted Route Ribbons
    const markersGroup = new THREE.Group();
    const markerEntries: MarkerEntry[] = [];
    const hitMeshes: THREE.Mesh[] = [];

    HIKING_DESTINATIONS.forEach((dest) => {
      const entry = buildDestinationMarker(dest, EARTH_RADIUS, initialPalette);
      markersGroup.add(entry.group);
      entry.routes.forEach((r) => {
        markersGroup.add(r.tube);
        markersGroup.add(r.nodes);
      });
      markerEntries.push(entry);
      hitMeshes.push(entry.hitMesh);
    });
    scene.add(markersGroup);

    // 9. Selective Post-Processing Pipeline (Hardware GPU only; crisp ACES + Selective HDR Bloom)
    let composer: EffectComposer | null = null;
    let bloomPass: UnrealBloomPass | null = null;
    let vignettePass: ShaderPass | null = null;
    if (!isSoftwareGl) {
      composer = new EffectComposer(renderer);
      composer.setPixelRatio(pixelRatio);
      composer.setSize(width, height);
      composer.addPass(new RenderPass(scene, camera));
      bloomPass = new UnrealBloomPass(
        new THREE.Vector2(Math.max(1, width >> 1), Math.max(1, height >> 1)),
        initialMood.bloomStrengthDay,
        0.58,
        initialMood.bloomThresholdDay
      );
      bloomPass.enabled = true;
      composer.addPass(bloomPass);
      vignettePass = new ShaderPass(VignettePostShader);
      vignettePass.uniforms.uDarkness.value = initialMood.vignetteDarkness;
      composer.addPass(vignettePass);
      composer.addPass(new OutputPass());
    }

    // Raycasting & click-vs-drag / double-click detection
    const raycaster = new THREE.Raycaster();
    const pointerNDC = new THREE.Vector2();
    let lastHoverCheck = 0;
    let pointerDown = false;
    let downX = 0;
    let downY = 0;
    let hoveredDestId: string | null = null;
    let lastReportedZoom = -1;
    let lastReportedTileZoom = -1;
    let curViewOffsetX = 0;

    const updateNDC = (e: PointerEvent | MouseEvent) => {
      const rect = renderer.domElement.getBoundingClientRect();
      pointerNDC.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
      pointerNDC.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;
    };

    const handlePointerDown = (e: PointerEvent) => {
      pointerDown = true;
      downX = e.clientX;
      downY = e.clientY;
      propsRef.current.onHoverChange(null);
    };

    const handlePointerUp = (e: PointerEvent) => {
      const wasDown = pointerDown;
      pointerDown = false;
      if (!wasDown) return;
      const moveDist = Math.hypot(e.clientX - downX, e.clientY - downY);
      if (moveDist > 6) return;

      updateNDC(e);
      raycaster.setFromCamera(pointerNDC, camera);
      const pinHits = raycaster.intersectObjects(hitMeshes, false);
      if (pinHits.length > 0) {
        const id = pinHits[0].object.userData.destinationId as string | undefined;
        if (id) {
          propsRef.current.onUserInteract?.();
          propsRef.current.onSelectDestination(id);
          return;
        }
      }
      const earthHits = raycaster.intersectObject(earthMesh, false);
      if (earthHits.length === 0 && propsRef.current.selectedDestinationId) {
        propsRef.current.onSelectDestination(null);
      }
    };

    // Double-click any point on Earth to glide smoothly closer and inspect it!
    const handleDoubleClick = (e: MouseEvent) => {
      updateNDC(e);
      raycaster.setFromCamera(pointerNDC, camera);
      const hits = raycaster.intersectObject(earthMesh, false);
      if (hits.length > 0) {
        const { lat, lon } = vec3ToLatLon(hits[0].point);
        const curDist = camera.position.length();
        const nextDist = Math.max(MIN_CAM_DISTANCE + 0.16, Math.min(curDist * 0.62, 2.35));
        propsRef.current.onUserInteract?.();
        flyRequestRef.current = { lat, lon, dist: nextDist, duration: 1.05 };
      }
    };

    const handlePointerLeave = () => {
      hoveredDestId = null;
      renderer.domElement.style.cursor = 'grab';
      propsRef.current.onHoverChange(null);
    };

    const handlePointerMove = (e: PointerEvent) => {
      if (pointerDown) return;
      const now = performance.now();
      if (now - lastHoverCheck < 36) return;
      lastHoverCheck = now;

      updateNDC(e);
      raycaster.setFromCamera(pointerNDC, camera);

      const pinHits = raycaster.intersectObjects(hitMeshes, false);
      if (pinHits.length > 0) {
        const id = pinHits[0].object.userData.destinationId as string | undefined;
        const dest = id ? getDestinationById(id) : null;
        if (dest) {
          hoveredDestId = dest.id;
          renderer.domElement.style.cursor = 'pointer';
          propsRef.current.onHoverChange({
            name: dest.name,
            category: 'destination',
            lat: dest.lat,
            lon: dest.lon,
            screenX: e.clientX,
            screenY: e.clientY,
            destinationId: dest.id,
          });
          return;
        }
      }

      hoveredDestId = null;
      renderer.domElement.style.cursor = 'grab';

      const hits = raycaster.intersectObject(earthMesh, false);
      if (hits.length > 0) {
        const { lat, lon } = vec3ToLatLon(hits[0].point);
        const region = pickRegionAtLatLon(lat, lon);
        propsRef.current.onHoverChange({
          name: region.name,
          category: region.category,
          lat,
          lon,
          screenX: e.clientX,
          screenY: e.clientY,
        });
      } else {
        propsRef.current.onHoverChange(null);
      }
    };

    renderer.domElement.addEventListener('pointerdown', handlePointerDown);
    renderer.domElement.addEventListener('dblclick', handleDoubleClick);
    window.addEventListener('pointerup', handlePointerUp);
    renderer.domElement.addEventListener('pointermove', handlePointerMove);
    renderer.domElement.addEventListener('pointerleave', handlePointerLeave);

    const handleResize = () => {
      if (!container) return;
      const w = container.clientWidth || window.innerWidth;
      const h = container.clientHeight || window.innerHeight;
      camera.aspect = w / h;
      if (Math.abs(curViewOffsetX) > 0.5) {
        camera.setViewOffset(w, h, curViewOffsetX, 0, w, h);
      } else {
        camera.clearViewOffset();
      }
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
      if (composer) {
        composer.setSize(w, h);
      }
      if (bloomPass) {
        bloomPass.resolution.set(Math.max(1, w >> 1), Math.max(1, h >> 1));
      }
    };
    window.addEventListener('resize', handleResize);

    // Loop & animation state
    let frameId = 0;
    let disposed = false;
    let lastTime = performance.now();
    let elapsed = 0;
    let auroraFade = propsRef.current.layers.aurora ? 1 : 0;
    let cloudFade = propsRef.current.layers.clouds ? 1 : 0;
    let orbitFade = propsRef.current.layers.orbits ? 1 : 0;
    let termFade = propsRef.current.lightingMode === 'day' ? 0 : 1;
    let nightFade = propsRef.current.lightingMode === 'night' ? 1 : 0;
    let focusWeight = 0;
    let preloaded2D = false;
    let enter2DDispatched = false;
    let lastPoseEmitMs = 0;
    const currentFocusDir = new THREE.Vector3(0, 1, 0);
    const currentSunDir = sunDir.clone();

    function updateSemanticLabels(w: number, h: number, distance: number) {
      const mode = propsRef.current.labelMode;
      const selId = propsRef.current.selectedDestinationId;
      const activeHovId = hoveredDestId ?? propsRef.current.externalHoveredDestinationId;
      const zoomNorm = THREE.MathUtils.clamp(
        (DEFAULT_CAM_DISTANCE - distance) / (DEFAULT_CAM_DISTANCE - MIN_CAM_DISTANCE),
        0,
        1
      );
      _camDir.copy(camera.position).normalize();

      const activePalette = GLOBE_STYLES[propsRef.current.styleId];
      const suppressLocalAnchors = mode === 'smart' && Boolean(activePalette.hasBakedLabels);

      for (let i = 0; i < ANCHOR_POSITIONS.length; i++) {
        const el = anchorElsRef.current[i];
        if (!el) continue;
        const { anchor, pos } = ANCHOR_POSITIONS[i];

        let targetOpacity = 0;
        if (suppressLocalAnchors) {
          targetOpacity = 0;
        } else if (mode === 'always') {
          targetOpacity =
            anchor.tier === 'city'
              ? 0.92
              : anchor.tier === 'region'
                ? 0.80
                : anchor.tier === 'ocean'
                  ? 0.62
                  : 0.88;
        } else if (mode === 'smart') {
          if (anchor.tier === 'continent') {
            targetOpacity =
              THREE.MathUtils.smoothstep(zoomNorm, 0.02, 0.24) *
              (1 - THREE.MathUtils.smoothstep(zoomNorm, 0.56, 0.82)) *
              0.84;
          } else if (anchor.tier === 'ocean') {
            targetOpacity =
              THREE.MathUtils.smoothstep(zoomNorm, 0.06, 0.28) *
              (1 - THREE.MathUtils.smoothstep(zoomNorm, 0.54, 0.80)) *
              0.62;
          } else if (anchor.tier === 'region') {
            targetOpacity = THREE.MathUtils.smoothstep(zoomNorm, 0.32, 0.62) * 0.86;
          } else {
            targetOpacity = THREE.MathUtils.smoothstep(zoomNorm, 0.38, 0.68) * 0.94;
          }
        }

        if (targetOpacity < 0.02) {
          el.style.opacity = '0';
          continue;
        }

        _vecA.copy(pos).normalize();
        const facing = _vecA.dot(_camDir);
        const horizonFade = THREE.MathUtils.smoothstep(facing, 0.24, 0.5);
        const alpha = targetOpacity * horizonFade;
        if (alpha < 0.02) {
          el.style.opacity = '0';
          continue;
        }
        _vecB.copy(pos).project(camera);
        if (_vecB.z < -1 || _vecB.z > 1) {
          el.style.opacity = '0';
          continue;
        }
        const sx = (_vecB.x * 0.5 + 0.5) * w;
        const sy = (-_vecB.y * 0.5 + 0.5) * h;
        el.style.transform = `translate3d(${sx.toFixed(1)}px, ${sy.toFixed(1)}px, 0) translate(-50%, -50%)`;
        el.style.opacity = alpha.toFixed(3);
      }

      // 2. Polaroid Photo-Card Destination Pin Markers
      for (let i = 0; i < DEST_LABEL_POSITIONS.length; i++) {
        const el = destLabelElsRef.current[i];
        if (!el) continue;
        const { dest, pos } = DEST_LABEL_POSITIONS[i];
        const isSel = selId === dest.id;
        const isHov = activeHovId === dest.id;

        if (mode === 'off' && !isSel && !isHov) {
          el.style.opacity = '0';
          el.style.pointerEvents = 'none';
          continue;
        }

        _vecA.copy(pos).normalize();
        const facing = _vecA.dot(_camDir);
        const horizonFade = THREE.MathUtils.smoothstep(facing, 0.16, 0.36);

        let baseAlpha = 1.0;
        if (selId && !isSel && !isHov) {
          baseAlpha *= 0.26;
        }
        const alpha = isHov ? Math.max(0.95, horizonFade) : baseAlpha * horizonFade;
        if (alpha < 0.05) {
          el.style.opacity = '0';
          el.style.pointerEvents = 'none';
          continue;
        }
        _vecB.copy(pos).project(camera);
        if (_vecB.z < -1 || _vecB.z > 1) {
          el.style.opacity = '0';
          el.style.pointerEvents = 'none';
          continue;
        }
        const sx = (_vecB.x * 0.5 + 0.5) * w;
        const sy = (-_vecB.y * 0.5 + 0.5) * h - (isSel ? 10 : 7);
        const scale = isSel ? 1.08 : isHov ? 1.06 : 1.0;
        el.style.transform = `translate3d(${sx.toFixed(1)}px, ${sy.toFixed(1)}px, 0) translate(-50%, -100%) scale(${scale})`;
        el.style.opacity = alpha.toFixed(3);
        el.style.zIndex = isSel ? '25' : isHov ? '22' : '10';
        el.style.pointerEvents = alpha > 0.35 ? 'auto' : 'none';
      }
    }

    function afterDraw(cb: () => void) {
      const gl = renderer.getContext() as WebGL2RenderingContext;
      if (!gl || !gl.fenceSync) {
        frameId = window.setTimeout(cb, 80);
        return;
      }
      const sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
      gl.flush();
      const poll = () => {
        if (disposed) {
          if (sync) gl.deleteSync(sync);
          return;
        }
        const state = sync && gl.getSyncParameter(sync, gl.SYNC_STATUS);
        if (state === gl.UNSIGNALED) {
          frameId = window.setTimeout(poll, 5);
        } else {
          if (sync) gl.deleteSync(sync);
          frameId = window.setTimeout(cb, 80);
        }
      };
      frameId = window.setTimeout(poll, 5);
    }

    function tick() {
      if (disposed) return;

      const now = performance.now();
      const delta = Math.min(0.05, Math.max(0.001, (now - lastTime) / 1000));
      lastTime = now;
      elapsed += delta;

      const {
        styleId: curStyle,
        moodId: curMoodId,
        tuning: curTuning,
        layers: curLayers,
        sunAngle: curSunAngle,
        sunLat: curSunLat,
        autoRotate: curAuto,
        paused: isPaused,
        selectedDestinationId: curSelDestId,
        selectedRouteId: curSelRouteId,
        externalHoveredDestinationId: curExtHovId,
      } = propsRef.current;

      // Consume restore pose even if paused right before becoming visible again
      if (restorePoseRef.current) {
        const pose = restorePoseRef.current;
        restorePoseRef.current = null;
        enter2DDispatched = false;
        const chRestore = container?.clientHeight || window.innerHeight;
        const targetDist = Math.max(
          MIN_CAM_DISTANCE + 0.04,
          Math.min(
            MAX_CAM_DISTANCE,
            mapLibreZoomToGlobeDistance(pose.zoomMl, pose.lat, chRestore, 40, EARTH_RADIUS)
          )
        );
        activeFly = null;
        zoomTargetDistRef.current = null;
        latLonToVec3(pose.lat, pose.lon, targetDist, camera.position);
        camera.up.set(0, 1, 0);
        camera.lookAt(0, 0, 0);
        controls.target.set(0, 0, 0);
        controls.update();
      }

      // When 2D MapLibre map owns the screen, pause heavy WebGL draws so GPU stays crisp & cool
      if (isPaused) {
        if (isSoftwareGl) {
          frameId = window.setTimeout(tick, 140);
        } else {
          frameId = requestAnimationFrame(tick);
        }
        return;
      }

      const palette = GLOBE_STYLES[curStyle];
      const mood = MOOD_PRESETS[curMoodId];
      const activeHovId = hoveredDestId ?? curExtHovId;

      // Consume corner zoom / north reset actions
      if (zoomActionRef.current) {
        const action = zoomActionRef.current;
        zoomActionRef.current = null;
        if (action.type === 'in') {
          activeFly = null;
          zoomTargetDistRef.current = Math.max(MIN_CAM_DISTANCE + 0.008, (zoomTargetDistRef.current ?? camera.position.length()) * 0.78);
        } else if (action.type === 'out') {
          activeFly = null;
          zoomTargetDistRef.current = Math.min(MAX_CAM_DISTANCE, (zoomTargetDistRef.current ?? camera.position.length()) * 1.28);
        } else if (action.type === 'north') {
          zoomTargetDistRef.current = null;
          const { lon } = vec3ToLatLon(camera.position);
          flyRequestRef.current = { lat: 24, lon, dist: DEFAULT_CAM_DISTANCE, duration: 1.05 };
        }
      }

      // Consume queued SLERP camera fly-to request
      if (flyRequestRef.current) {
        const req = flyRequestRef.current;
        flyRequestRef.current = null;
        const startDir = camera.position.clone().normalize();
        const endDir = latLonToVec3(req.lat, req.lon, 1);
        const angle = Math.acos(THREE.MathUtils.clamp(startDir.dot(endDir), -1, 1));
        activeFly = {
          startDir,
          endDir,
          startDist: camera.position.length(),
          endDist: req.dist,
          arcLift: Math.min(1.05, angle * 0.48),
          elapsed: 0,
          duration: req.duration ?? THREE.MathUtils.lerp(0.95, 1.65, angle / Math.PI),
        };
      }

      // Advance active SLERP spherical fly-to
      if (activeFly) {
        activeFly.elapsed += delta;
        const rawT = Math.min(1, activeFly.elapsed / activeFly.duration);
        const t = easeInOutCubic(rawT);

        _quatA.setFromUnitVectors(new THREE.Vector3(0, 0, 1), activeFly.startDir);
        _quatB.setFromUnitVectors(new THREE.Vector3(0, 0, 1), activeFly.endDir);
        _quatA.slerp(_quatB, t);
        _vecA.set(0, 0, 1).applyQuaternion(_quatA).normalize();

        const baseDist = THREE.MathUtils.lerp(activeFly.startDist, activeFly.endDist, t);
        const lift = Math.sin(rawT * Math.PI) * activeFly.arcLift;
        camera.position.copy(_vecA).multiplyScalar(Math.min(MAX_CAM_DISTANCE, baseDist + lift));
        camera.lookAt(0, 0, 0);

        if (rawT >= 1) {
          activeFly = null;
        }
      } else if (zoomTargetDistRef.current !== null) {
        // Smooth exponential zoom glide for corner +/- buttons
        const curLen = camera.position.length();
        const nextLen = THREE.MathUtils.lerp(curLen, zoomTargetDistRef.current, 1 - Math.exp(-8.5 * delta));
        camera.position.setLength(nextLen);
        if (Math.abs(nextLen - zoomTargetDistRef.current) < 0.008) {
          zoomTargetDistRef.current = null;
        }
      }

      // Smart framing offset: shift Earth rightward when left RoutePreviewCard is open on desktop
      const cw = container?.clientWidth || window.innerWidth;
      const ch = container?.clientHeight || window.innerHeight;
      const targetOffsetX = curSelDestId && cw >= 900 ? -Math.min(155, cw * 0.115) : 0;
      if (Math.abs(targetOffsetX - curViewOffsetX) > 0.35) {
        curViewOffsetX = THREE.MathUtils.lerp(curViewOffsetX, targetOffsetX, 1 - Math.exp(-7.0 * delta));
        if (Math.abs(curViewOffsetX) < 0.4 && targetOffsetX === 0) {
          curViewOffsetX = 0;
          camera.clearViewOffset();
        } else {
          camera.setViewOffset(cw, ch, curViewOffsetX, 0, cw, ch);
        }
        camera.updateProjectionMatrix();
      }

      controls.autoRotate = curAuto && !activeFly && !curSelDestId && !isSoftwareGl && !prefersReducedMotion;
      controls.update();

      const camDist = camera.position.length();
      const { lat: camLatNow, lon: camLonNow } = vec3ToLatLon(camera.position);
      const equivZoomMl = globeDistanceToMapLibreZoom(camDist, camLatNow, ch, 40, EARTH_RADIUS);
      const zoomPctRaw = camDistanceToZoomPct(camDist);
      const safeLat = clampMercatorLat(camLatNow);
      const safeLon = normalizeLon(camLonNow);

      // Report live pose sparingly so manual 2D toggle starts right where the user is looking
      if (now - lastPoseEmitMs > 33) {
        lastPoseEmitMs = now;
        propsRef.current.onCameraPoseChange?.({
          lat: safeLat,
          lon: safeLon,
          zoomMl: equivZoomMl,
        });
      }

      // Pre-warm 2D MapLibre container silently before the user hits 85%
      if (!preloaded2D && zoomPctRaw >= ZOOM_HANDOFF.preloadZoomPct) {
        preloaded2D = true;
        propsRef.current.onPreload2D?.({
          lat: safeLat,
          lon: safeLon,
          zoomMl: Math.max(ZOOM_HANDOFF.map2DMinZoom, equivZoomMl),
        });
      }

      // Trigger seamless handoff into 2D MapLibre once zoomed to 85%
      const canEnter2D = now >= exit2DGraceUntilRef.current && !activeFly;
      if (canEnter2D && !enter2DDispatched && zoomPctRaw >= ZOOM_HANDOFF.enter2DZoomPct) {
        enter2DDispatched = true;
        propsRef.current.onEnter2D?.({
          lat: safeLat,
          lon: safeLon,
          zoomMl: Math.max(ZOOM_HANDOFF.map2DMinZoom + 0.1, equivZoomMl),
        });
      } else if (zoomPctRaw < ZOOM_HANDOFF.exit2DZoomPct) {
        enter2DDispatched = false;
      }

      // Smoothly dissolve space backdrop, stars, rings, clouds, aurora & terminator from 78% -> 85%
      const spaceKeepFactor =
        1 -
        THREE.MathUtils.smoothstep(
          zoomPctRaw,
          ZOOM_HANDOFF.fadeStartZoomPct,
          ZOOM_HANDOFF.enter2DZoomPct
        );

      const zoomPct = Math.round(zoomPctRaw);
      if (Math.abs(zoomPct - lastReportedZoom) >= 1) {
        lastReportedZoom = zoomPct;
        propsRef.current.onZoomChange?.(zoomPct);
      }

      const colorK = 1 - Math.exp(-5.5 * delta);
      const layerK = 1 - Math.exp(-6.5 * delta);

      const curLighting = propsRef.current.lightingMode;
      const isNightActive = curLighting !== 'day';

      const targetOceanHex = curStyle === 'ne2' ? MAP_PALETTE.oceanNe2 : MAP_PALETTE.oceanVector;
      _colorA.set(mood.spaceBg);
      _colorB.set(targetOceanHex);
      _colorA.lerp(_colorB, 1 - spaceKeepFactor);
      (scene.background as THREE.Color).lerp(_colorA, colorK);

      // Galactic backdrop dome uniforms (softly fade toward sunlit ocean near 2D handoff)
      backdropMat.uniforms.uBg.value.lerp(_colorA, colorK);
      _colorB.set(mood.nebulaTintA).lerp(_colorA, 1 - spaceKeepFactor);
      backdropMat.uniforms.uTintA.value.lerp(_colorB, colorK);
      _colorC.set(mood.nebulaTintB).lerp(_colorA, 1 - spaceKeepFactor);
      backdropMat.uniforms.uTintB.value.lerp(_colorC, colorK);
      _colorD.set(mood.milkyWayTint).lerp(_colorA, 1 - spaceKeepFactor);
      backdropMat.uniforms.uMilkyWay.value.lerp(_colorD, colorK);
      _colorD.set(mood.milkyWayCore).lerp(_colorA, 1 - spaceKeepFactor);
      backdropMat.uniforms.uMilkyWayCore.value.lerp(_colorD, colorK);
      _colorB.set(mood.sunGlowColor);
      backdropMat.uniforms.uSunGlowColor.value.lerp(_colorB, colorK);
      backdropMat.uniforms.uSunGlowStrength.value = THREE.MathUtils.lerp(
        backdropMat.uniforms.uSunGlowStrength.value,
        mood.sunGlowStrength * spaceKeepFactor,
        colorK
      );
      backdropMat.uniforms.uSunDir.value.copy(currentSunDir);
      backdropMat.uniforms.uNightWeight.value = nightFade;

      auroraFade = THREE.MathUtils.lerp(
        auroraFade,
        curLayers.aurora ? spaceKeepFactor : 0,
        layerK
      );
      cloudFade = THREE.MathUtils.lerp(
        cloudFade,
        curLayers.clouds ? spaceKeepFactor : 0,
        layerK
      );
      orbitFade = THREE.MathUtils.lerp(
        orbitFade,
        curLayers.orbits ? spaceKeepFactor : 0,
        layerK
      );
      termFade = THREE.MathUtils.lerp(
        termFade,
        isNightActive ? spaceKeepFactor : 0,
        layerK
      );
      nightFade = THREE.MathUtils.lerp(
        nightFade,
        curLighting === 'night' ? spaceKeepFactor : 0,
        layerK
      );

      // Sun vector (live seasonal subsolar latitude in UTC mode!)
      latLonToVec3(curSunLat, curSunAngle, 1, _sunTarget);
      currentSunDir.lerp(_sunTarget, 1 - Math.exp(-9.0 * delta)).normalize();

      // Cloud parting smoothly around selected hiking destination
      const selDest = getDestinationById(curSelDestId);
      if (selDest) {
        latLonToVec3(selDest.lat, selDest.lon, 1, _focusTarget);
        currentFocusDir.lerp(_focusTarget, 1 - Math.exp(-6.0 * delta)).normalize();
        focusWeight = THREE.MathUtils.lerp(focusWeight, 1.0, layerK);
      } else {
        focusWeight = THREE.MathUtils.lerp(focusWeight, 0.0, layerK);
      }

      // Earth shader uniforms (shared directly with streamed Mercator tile patches!)
      earthMat.uniforms.uSunDir.value.copy(currentSunDir);
      earthMat.uniforms.uTime.value = elapsed;
      earthMat.uniforms.uTerminatorEnabled.value = termFade;
      earthMat.uniforms.uNightWeight.value = nightFade;
      earthMat.uniforms.uCloudsEnabled.value = cloudFade * curTuning.cloudDensity;
      earthMat.uniforms.uAuroraEnabled.value = auroraFade;
      earthMat.uniforms.uCityBoost.value = THREE.MathUtils.lerp(earthMat.uniforms.uCityBoost.value, curTuning.cityLights, layerK);
      earthMat.uniforms.uAuroraBoost.value = THREE.MathUtils.lerp(earthMat.uniforms.uAuroraBoost.value, curTuning.auroraIntensity, layerK);
      earthMat.uniforms.uExposure.value = THREE.MathUtils.lerp(earthMat.uniforms.uExposure.value, curTuning.exposure, layerK);
      earthMat.uniforms.uFocusDir.value.copy(currentFocusDir);
      earthMat.uniforms.uFocusWeight.value = focusWeight;

      _colorA.set(mood.nightOcean);
      earthMat.uniforms.uNightOcean.value.lerp(_colorA, colorK);
      _colorB.set(mood.nightLand);
      earthMat.uniforms.uNightLand.value.lerp(_colorB, colorK);
      _colorC.set(mood.cityLightCore);
      earthMat.uniforms.uCityLightCore.value.lerp(_colorC, colorK);
      _colorA.set(mood.cityLightWarm);
      earthMat.uniforms.uCityLightWarm.value.lerp(_colorA, colorK);
      earthMat.uniforms.uCityLightIntensity.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uCityLightIntensity.value,
        mood.cityLightIntensity,
        colorK
      );
      _colorB.set(mood.twilightColor);
      earthMat.uniforms.uTwilightColor.value.lerp(_colorB, colorK);
      _colorD.set(mood.twilightRose);
      earthMat.uniforms.uTwilightRose.value.lerp(_colorD, colorK);
      _colorC.set(mood.twilightWarm);
      earthMat.uniforms.uTwilightWarm.value.lerp(_colorC, colorK);
      _colorA.set(mood.atmosphereInner);
      earthMat.uniforms.uAtmoInner.value.lerp(_colorA, colorK);
      earthMat.uniforms.uAtmoStrength.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uAtmoStrength.value,
        mood.atmosphereStrength * spaceKeepFactor,
        colorK
      );
      _colorB.set(mood.auroraColorLow);
      earthMat.uniforms.uAuroraLow.value.lerp(_colorB, colorK);
      _colorC.set(mood.auroraColorHigh);
      earthMat.uniforms.uAuroraHigh.value.lerp(_colorC, colorK);
      earthMat.uniforms.uOceanShininess.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uOceanShininess.value,
        palette.oceanShininess,
        colorK
      );
      earthMat.uniforms.uReliefStrength.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uReliefStrength.value,
        palette.reliefStrength,
        colorK
      );
      earthMat.uniforms.uSunIntensity.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uSunIntensity.value,
        palette.sunIntensity,
        colorK
      );
      _colorC.set(palette.sunColor);
      earthMat.uniforms.uSunColor.value.lerp(_colorC, colorK);
      _colorA.set(palette.ambientCool);
      earthMat.uniforms.uAmbientCool.value.lerp(_colorA, colorK);
      earthMat.uniforms.uAlbedoSaturation.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uAlbedoSaturation.value,
        palette.albedoSaturation,
        colorK
      );
      earthMat.uniforms.uAlbedoContrast.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uAlbedoContrast.value,
        palette.albedoContrast,
        colorK
      );
      earthMat.uniforms.uAlbedoBrightness.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uAlbedoBrightness.value,
        palette.albedoBrightness,
        colorK
      );
      earthMat.uniforms.uAlwaysCityLights.value = THREE.MathUtils.lerp(
        earthMat.uniforms.uAlwaysCityLights.value,
        palette.alwaysShowCityLights ? 1.0 : 0.0,
        colorK
      );
      _colorA.set('#4aa8d1');
      _colorB.set('#69c2e0');
      earthMat.uniforms.uSeaDeep.value.lerp(_colorA, colorK);
      earthMat.uniforms.uSeaMid.value.lerp(_colorB, colorK);

      // Stream & fade open-source map tiles and official transparent overlays
      tileLayer.update(camera, delta, now);
      roadsOverlayLayer.update(camera, delta, now);
      refOverlayLayer.update(camera, delta, now);
      const curTileZoom = tileLayer.getCurrentZoom();
      if (curTileZoom !== lastReportedTileZoom) {
        lastReportedTileZoom = curTileZoom;
        propsRef.current.onTileZoomChange?.(curTileZoom);
      }

      // Crisp 50m vector borders
      const hasEsriBorders = curLayers.refLabels && Boolean(palette.refOverlayUrl);
      const borderScale = hasEsriBorders ? 0.36 : 1.0;
      _colorA.set(palette.vectorBorderColor);
      vectorBorders.bordersMat.color.lerp(_colorA, colorK);
      vectorBorders.bordersMat.opacity = THREE.MathUtils.lerp(
        vectorBorders.bordersMat.opacity,
        palette.vectorBorderOpacity * borderScale,
        colorK
      );
      _colorB.set(palette.vectorCoastColor);
      vectorBorders.coastsMat.color.lerp(_colorB, colorK);
      vectorBorders.coastsMat.opacity = THREE.MathUtils.lerp(
        vectorBorders.coastsMat.opacity,
        palette.vectorCoastOpacity * borderScale,
        colorK
      );

      // Dual-deck clouds uniforms
      cloudMesh.visible = cloudFade * curTuning.cloudDensity > 0.01;
      cloudMat.uniforms.uSunDir.value.copy(currentSunDir);
      cloudMat.uniforms.uTime.value = elapsed;
      cloudMat.uniforms.uLayerFade.value = cloudFade;
      cloudMat.uniforms.uCloudDensity.value = THREE.MathUtils.lerp(
        cloudMat.uniforms.uCloudDensity.value,
        curTuning.cloudDensity,
        layerK
      );
      cloudMat.uniforms.uTerminatorEnabled.value = termFade;
      cloudMat.uniforms.uNightWeight.value = nightFade;
      cloudMat.uniforms.uAuroraEnabled.value = auroraFade * curTuning.auroraIntensity;
      cloudMat.uniforms.uCityBoost.value = earthMat.uniforms.uCityBoost.value;
      _colorA.set(mood.cityLightWarm);
      cloudMat.uniforms.uCityLightWarm.value.lerp(_colorA, colorK);
      cloudMat.uniforms.uFocusDir.value.copy(currentFocusDir);
      cloudMat.uniforms.uFocusWeight.value = focusWeight;
      _colorA.set(mood.cloudDayColor);
      cloudMat.uniforms.uDayColor.value.lerp(_colorA, colorK);
      _colorC.set(mood.cloudShadowColor);
      cloudMat.uniforms.uShadowColor.value.lerp(_colorC, colorK);
      _colorB.set(mood.cloudTwilightColor);
      cloudMat.uniforms.uTwilightColor.value.lerp(_colorB, colorK);
      _colorD.set(mood.twilightRose);
      cloudMat.uniforms.uTwilightRose.value.lerp(_colorD, colorK);
      _colorA.set(mood.cloudNightColor);
      cloudMat.uniforms.uNightColor.value.lerp(_colorA, colorK);
      _colorB.set(mood.auroraColorLow);
      cloudMat.uniforms.uAuroraLow.value.lerp(_colorB, colorK);
      cloudMat.uniforms.uOpacity.value = THREE.MathUtils.lerp(
        cloudMat.uniforms.uOpacity.value,
        palette.cloudOpacity,
        colorK
      );

      // Dual-layer Atmosphere uniforms
      _colorA.set(mood.atmosphereInner);
      _colorB.set(mood.atmosphereTwilight);
      _colorC.set(mood.twilightRose);
      _colorD.set(mood.atmosphereOuter);
      innerAtmoMat.uniforms.uInnerColor.value.lerp(_colorA, colorK);
      innerAtmoMat.uniforms.uTwilightColor.value.lerp(_colorB, colorK);
      innerAtmoMat.uniforms.uTwilightRose.value.lerp(_colorC, colorK);
      innerAtmoMat.uniforms.uStrength.value = earthMat.uniforms.uAtmoStrength.value;
      innerAtmoMat.uniforms.uSunDir.value.copy(currentSunDir);
      innerAtmoMat.uniforms.uTerminatorEnabled.value = termFade;
      innerAtmoMat.uniforms.uNightWeight.value = nightFade;

      atmoMat.uniforms.uOuterColor.value.lerp(_colorD, colorK);
      atmoMat.uniforms.uInnerColor.value.lerp(_colorA, colorK);
      atmoMat.uniforms.uTwilightColor.value.lerp(_colorB, colorK);
      atmoMat.uniforms.uStrength.value = earthMat.uniforms.uAtmoStrength.value;
      atmoMat.uniforms.uSunDir.value.copy(currentSunDir);
      atmoMat.uniforms.uTerminatorEnabled.value = termFade;
      atmoMat.uniforms.uNightWeight.value = nightFade;

      // Multi-spectrum dipole aurora curtains
      auroraTiltGroup.visible = auroraFade > 0.01;
      auroraSpinGroup.rotation.y = elapsed * 0.020;
      _colorA.set(mood.auroraColorLow);
      _colorB.set(mood.auroraColorMid);
      _colorC.set(mood.auroraColorHigh);
      _colorD.set(mood.auroraColorEdge);
      for (let i = 0; i < auroraMats.length; i++) {
        const m = auroraMats[i];
        m.uniforms.uTime.value = elapsed;
        m.uniforms.uLayerFade.value = auroraFade;
        m.uniforms.uAuroraBoost.value = THREE.MathUtils.lerp(m.uniforms.uAuroraBoost.value, curTuning.auroraIntensity, layerK);
        m.uniforms.uOpacity.value = THREE.MathUtils.lerp(m.uniforms.uOpacity.value, mood.auroraOpacity, colorK);
        m.uniforms.uColorLow.value.lerp(_colorA, colorK);
        m.uniforms.uColorMid.value.lerp(_colorB, colorK);
        m.uniforms.uColorHigh.value.lerp(_colorC, colorK);
        m.uniforms.uColorEdge.value.lerp(_colorD, colorK);
        m.uniforms.uSunDir.value.copy(currentSunDir);
        m.uniforms.uTerminatorEnabled.value = termFade;
        m.uniforms.uNightWeight.value = nightFade;
      }

      // Planetary Dust Ring Belt + Keplerian Shimmer Motes + Engraved Guides
      orbitGroup.visible = orbitFade > 0.01;
      ringBeltMat.uniforms.uTime.value = elapsed;
      ringBeltMat.uniforms.uLayerFade.value = orbitFade;
      ringBeltMat.uniforms.uRingDensity.value = THREE.MathUtils.lerp(ringBeltMat.uniforms.uRingDensity.value, curTuning.ringDensity, layerK);
      ringBeltMat.uniforms.uOpacity.value = THREE.MathUtils.lerp(ringBeltMat.uniforms.uOpacity.value, mood.ringOpacity, colorK);
      _colorA.set(mood.ringInnerColor);
      _colorB.set(mood.ringOuterColor);
      _colorC.set(mood.ringAccentColor);
      _colorD.set(mood.twilightWarm);
      ringBeltMat.uniforms.uInnerColor.value.lerp(_colorA, colorK);
      ringBeltMat.uniforms.uOuterColor.value.lerp(_colorB, colorK);
      ringBeltMat.uniforms.uAccentColor.value.lerp(_colorC, colorK);
      ringBeltMat.uniforms.uTwilightWarm.value.lerp(_colorD, colorK);
      ringBeltMat.uniforms.uSunDir.value.copy(currentSunDir);
      ringBeltMat.uniforms.uTerminatorEnabled.value = termFade;
      ringBeltMat.uniforms.uNightWeight.value = nightFade;

      dustBeltMat.uniforms.uTime.value = elapsed;
      dustBeltMat.uniforms.uLayerFade.value = orbitFade;
      dustBeltMat.uniforms.uRingDensity.value = ringBeltMat.uniforms.uRingDensity.value;
      _colorA.set(mood.ringDustColor);
      dustBeltMat.uniforms.uColorDust.value.lerp(_colorA, colorK);
      dustBeltMat.uniforms.uColorAccent.value.lerp(_colorC, colorK);
      dustBeltMat.uniforms.uTwilightWarm.value.lerp(_colorD, colorK);
      dustBeltMat.uniforms.uSunDir.value.copy(currentSunDir);
      dustBeltMat.uniforms.uTerminatorEnabled.value = termFade;
      dustBeltMat.uniforms.uNightWeight.value = nightFade;

      _colorA.set(mood.ringGuideColor);
      guideMats.forEach((m, i) => {
        const scale = i === 0 ? 1.0 : i === 1 ? 0.85 : 0.45;
        m.uniforms.uTime.value = elapsed;
        m.uniforms.uLayerFade.value = orbitFade;
        m.uniforms.uRingDensity.value = ringBeltMat.uniforms.uRingDensity.value;
        m.uniforms.uOpacity.value = THREE.MathUtils.lerp(
          m.uniforms.uOpacity.value,
          mood.ringGuideOpacity * scale,
          colorK
        );
        m.uniforms.uColor.value.lerp(_colorA, colorK);
        m.uniforms.uAccent.value.lerp(_colorC, colorK);
        m.uniforms.uSunDir.value.copy(currentSunDir);
        m.uniforms.uTerminatorEnabled.value = termFade;
        m.uniforms.uNightWeight.value = nightFade;
      });

      // Update flush anchor dots & geodesic painted route ribbons (synced with dock hover!)
      _colorA.set(palette.trailPrimary);
      _colorB.set(palette.trailGlow);
      markerEntries.forEach((entry) => {
        const isSel = curSelDestId === entry.destination.id;
        const isHov = activeHovId === entry.destination.id;

        const targetScale = isSel ? 1.38 : isHov ? 1.48 : 1.0;
        const nextScale = THREE.MathUtils.lerp(entry.group.scale.x, targetScale, layerK);
        entry.group.scale.setScalar(nextScale);

        entry.ringMat.color.lerp(isHov ? _colorB : _colorA, colorK);
        entry.ringMat.opacity = isSel ? 0.98 : isHov ? 1.0 : 0.78;
        entry.dotMat.opacity = isSel || isHov ? 1.0 : 0.94;

        entry.routes.forEach((r) => {
          r.tube.visible = isSel;
          r.nodes.visible = isSel;
          if (isSel) {
            const isActiveRoute = curSelRouteId === r.route.id;
            r.mat.uniforms.uTime.value = elapsed;
            r.mat.uniforms.uColorPrimary.value.lerp(_colorA, colorK);
            r.mat.uniforms.uColorGlow.value.lerp(_colorB, colorK);
            r.mat.uniforms.uActive.value = THREE.MathUtils.lerp(
              r.mat.uniforms.uActive.value,
              isActiveRoute ? 1.0 : 0.0,
              layerK
            );
            r.mat.uniforms.uOpacity.value = THREE.MathUtils.lerp(
              r.mat.uniforms.uOpacity.value,
              isActiveRoute ? 0.98 : 0.34,
              layerK
            );
            r.nodesMat.opacity = isActiveRoute ? 0.96 : 0.42;
          }
        });
      });

      // 3-tier starfield & subtle deep-space shooting meteors (fade out smoothly near 2D handoff)
      const targetStarOpacity =
        (isNightActive ? mood.starOpacityNight : mood.starOpacityDay) * spaceKeepFactor;
      starMat.uniforms.uGlobalOpacity.value = THREE.MathUtils.lerp(
        starMat.uniforms.uGlobalOpacity.value,
        targetStarOpacity,
        colorK
      );
      starMat.uniforms.uSpikeBoost.value = THREE.MathUtils.lerp(
        starMat.uniforms.uSpikeBoost.value,
        mood.starSpikeBoost,
        colorK
      );
      starMat.uniforms.uTime.value = elapsed;
      starfield.rotation.y = elapsed * 0.0022;
      starfield.visible = starMat.uniforms.uGlobalOpacity.value > 0.005;

      meteorSystem.update(
        elapsed,
        prefersReducedMotion
          ? 0
          : mood.meteorOpacity * (isNightActive ? 1.0 : 0.35) * spaceKeepFactor
      );

      // Selective HDR Bloom tuned accurately per lighting mode & mood
      const targetBloomStrength =
        curLighting === 'night'
          ? mood.bloomStrengthNight
          : isNightActive
            ? mood.bloomStrengthFusion
            : curLayers.aurora
              ? Math.max(mood.bloomStrengthDay, 0.18)
              : mood.bloomStrengthDay;
      const targetBloomThreshold =
        curLighting === 'night'
          ? mood.bloomThresholdNight
          : isNightActive
            ? mood.bloomThresholdFusion
            : mood.bloomThresholdDay;

      if (bloomPass) {
        bloomPass.strength = THREE.MathUtils.lerp(bloomPass.strength, targetBloomStrength, colorK);
        bloomPass.threshold = THREE.MathUtils.lerp(bloomPass.threshold, targetBloomThreshold, colorK);
        bloomPass.enabled = bloomPass.strength > 0.005;
      }
      if (vignettePass) {
        vignettePass.uniforms.uDarkness.value = THREE.MathUtils.lerp(
          vignettePass.uniforms.uDarkness.value,
          mood.vignetteDarkness,
          colorK
        );
      }

      if (composer) {
        composer.render();
      } else {
        renderer.render(scene, camera);
      }

      updateSemanticLabels(cw, ch, camDist);

      if (isSoftwareGl) {
        afterDraw(tick);
      } else {
        frameId = requestAnimationFrame(tick);
      }
    }

    tick();

    return () => {
      disposed = true;
      cancelAnimationFrame(frameId);
      window.clearTimeout(frameId);

      window.removeEventListener('resize', handleResize);
      window.removeEventListener('pointerup', handlePointerUp);
      renderer.domElement.removeEventListener('pointerdown', handlePointerDown);
      renderer.domElement.removeEventListener('dblclick', handleDoubleClick);
      renderer.domElement.removeEventListener('pointermove', handlePointerMove);
      renderer.domElement.removeEventListener('pointerleave', handlePointerLeave);
      renderer.domElement.removeEventListener('webglcontextlost', handleContextLost);
      renderer.domElement.removeEventListener('webglcontextrestored', handleContextRestored);

      controls.removeEventListener('start', handleControlStart);
      controls.removeEventListener('end', handleControlEnd);
      controls.dispose();

      unsubscribeRealMaps();
      tileLayer.dispose();
      tileLayerRef.current = null;
      refOverlayLayer.dispose();
      refOverlayRef.current = null;
      roadsOverlayLayer.dispose();
      roadsOverlayRef.current = null;
      vectorBorders.dispose();
      backdropGeo.dispose();
      backdropMat.dispose();
      starfield.geometry.dispose();
      starMat.dispose();
      meteorSystem.dispose();
      earthGeo.dispose();
      earthMat.dispose();
      cloudGeo.dispose();
      cloudMat.dispose();
      innerAtmoGeo.dispose();
      innerAtmoMat.dispose();
      atmoGeo.dispose();
      atmoMat.dispose();
      auroraGeos.forEach((g) => g.dispose());
      auroraMats.forEach((m) => m.dispose());
      ringBelt.geometry.dispose();
      ringBeltMat.dispose();
      dustBelt.geometry.dispose();
      dustBeltMat.dispose();
      guideMeshes.forEach((m) => m.geometry.dispose());
      guideMats.forEach((m) => m.dispose());
      markerEntries.forEach((entry) => entry.dispose());
      disposeAllGlobeTextures();
      if (composer) {
        composer.dispose();
      }

      earthMatRef.current = null;
      renderer.dispose();
      if (renderer.domElement.parentNode === container) {
        container.removeChild(renderer.domElement);
      }
    };
  }, []);

  if (webglError) {
    return (
      <div className="absolute inset-0 flex flex-col items-center justify-center px-6 text-center bg-[#060c18] text-slate-300">
        <div className="w-24 h-24 rounded-full bg-gradient-to-br from-[#84c561] via-[#74bcd4] to-[#ebe3ba] mb-5 border border-white/15" />
        <p className="text-base font-medium text-slate-100">
          当前环境无法初始化 WebGL 3D 画布
        </p>
        <p className="text-sm mt-1.5 max-w-sm text-slate-400">
          请启用硬件加速或更换支持 WebGL2 的现代浏览器后刷新重试。
        </p>
      </div>
    );
  }

  return (
    <div
      className="absolute inset-0 overflow-hidden transition-opacity duration-[380ms] ease-[cubic-bezier(0.16,1,0.3,1)]"
      style={{
        opacity,
        pointerEvents: paused ? 'none' : 'auto',
        zIndex: paused ? 1 : 4,
      }}
      aria-hidden={paused}
    >
      {/* Isolated WebGL canvas mount */}
      <div ref={mountRef} className="absolute inset-0 w-full h-full touch-none" />

      {/* Semantic Cartographic Labels & White Polaroid Photo-Card Pins */}
      {showOverlays && (
      <div className="pointer-events-none absolute inset-0 overflow-hidden z-10">
        {MAJOR_ANCHORS.map((anchor, index) => (
          <div
            key={anchor.id}
            ref={(el) => {
              anchorElsRef.current[index] = el;
            }}
            style={{ opacity: 0, willChange: 'transform, opacity' }}
            className="absolute top-0 left-0 whitespace-nowrap select-none"
          >
            {anchor.tier === 'continent' && (
              <span className="text-[11.5px] font-medium tracking-[0.22em] text-slate-50/90 drop-shadow-[0_1px_5px_rgba(6,14,24,0.92)]">
                {anchor.name}
              </span>
            )}
            {anchor.tier === 'ocean' && (
              <span className="text-[11px] font-normal tracking-[0.26em] italic text-sky-50/80 drop-shadow-[0_1px_5px_rgba(6,18,32,0.90)]">
                {anchor.name}
              </span>
            )}
            {anchor.tier === 'region' && (
              <span className="text-[10.5px] font-medium tracking-[0.14em] text-amber-50/92 drop-shadow-[0_1px_5px_rgba(4,10,20,0.95)]">
                {anchor.name}
              </span>
            )}
            {anchor.tier === 'city' && (
              <span className="inline-flex items-center gap-1">
                <span
                  aria-hidden="true"
                  className="w-1.5 h-1.5 rounded-full shrink-0 bg-amber-200/95 shadow-[0_0_6px_rgba(255,212,130,0.9)]"
                />
                <span className="text-[10.5px] font-medium tracking-[0.04em] text-white/95 drop-shadow-[0_1px_5px_rgba(0,0,0,0.96)]">
                  {anchor.name}
                </span>
              </span>
            )}
          </div>
        ))}

        {/* Stacked White Rounded Polaroid-Style Photo-Card Pin Markers */}
        {HIKING_DESTINATIONS.map((dest, index) => (
          <DestinationPinCard
            key={dest.id}
            destination={dest}
            isSelected={selectedDestinationId === dest.id}
            isExtHovered={externalHoveredDestinationId === dest.id}
            isLightTheme={isLightTheme}
            onSelect={onSelectDestination}
            buttonRef={(el) => {
              destLabelElsRef.current[index] = el;
            }}
          />
        ))}
      </div>
      )}
    </div>
  );
}
