export type GlobeStyleId = 'ne2';

export type MoodId = 'cinematic' | 'dreamy';

export type LightingMode = 'day' | 'fusion' | 'night';

export type LabelMode = 'smart' | 'always' | 'off';

export type CameraPresetId = 'global' | 'terminator' | 'aurora' | 'nightCities' | 'ringHorizon';

export interface VisualTuning {
  cityLights: number;      // 0.4 - 1.8
  auroraIntensity: number; // 0.4 - 1.8
  ringDensity: number;     // 0.3 - 1.8
  cloudDensity: number;    // 0.0 - 1.8
  exposure: number;        // 0.8 - 1.25
}

export const DEFAULT_VISUAL_TUNING: VisualTuning = {
  cityLights: 1.0,
  auroraIntensity: 1.0,
  ringDensity: 1.0,
  cloudDensity: 1.0,
  exposure: 1.0,
};

export interface MoodPreset {
  id: MoodId;
  label: string;
  subtitle: string;
  // Deep-space cosmos & Milky Way
  spaceBg: string;
  nebulaTintA: string;
  nebulaTintB: string;
  milkyWayTint: string;
  milkyWayCore: string;
  starOpacityDay: number;
  starOpacityNight: number;
  starSpikeBoost: number;
  meteorOpacity: number;
  sunGlowColor: string;
  sunGlowStrength: number;
  // Night hemisphere & HDR city lights
  nightOcean: string;
  nightLand: string;
  cityLightCore: string;
  cityLightWarm: string;
  cityLightIntensity: number;
  // 4-band physical terminator spectrum
  twilightWarm: string;
  twilightRose: string;
  twilightColor: string;
  // Dual-layer atmosphere
  atmosphereInner: string;
  atmosphereOuter: string;
  atmosphereTwilight: string;
  atmosphereStrength: number;
  // Clouds
  cloudDayColor: string;
  cloudShadowColor: string;
  cloudTwilightColor: string;
  cloudNightColor: string;
  // Physical 3-band dipole aurora spectrum
  auroraColorEdge: string; // Lower nitrogen violet-magenta (~95km)
  auroraColorLow: string;  // Core emerald O(557.7nm) (~120km)
  auroraColorMid: string;  // Cyan-mint transition
  auroraColorHigh: string; // Upper crimson O(630nm) (~250km+)
  auroraOpacity: number;
  // Refined planetary dust ring belt
  ringInnerColor: string;
  ringOuterColor: string;
  ringDustColor: string;
  ringAccentColor: string;
  ringOpacity: number;
  ringGuideColor: string;
  ringGuideOpacity: number;
  // Post-processing
  bloomStrengthDay: number;
  bloomStrengthFusion: number;
  bloomStrengthNight: number;
  bloomThresholdDay: number;
  bloomThresholdFusion: number;
  bloomThresholdNight: number;
  vignetteDarkness: number;
}

export const MOOD_PRESETS: Record<MoodId, MoodPreset> = {
  // 3A: Cinematic photorealistic NASA deep-space photography
  cinematic: {
    id: 'cinematic',
    label: '电影写实',
    subtitle: '航天摄影级大气散射与克制泛光',
    spaceBg: '#040811',
    nebulaTintA: '#0b182c',
    nebulaTintB: '#081222',
    milkyWayTint: '#1a2b44',
    milkyWayCore: '#3a3028',
    starOpacityDay: 0.48,
    starOpacityNight: 0.96,
    starSpikeBoost: 0.92,
    meteorOpacity: 0.72,
    sunGlowColor: '#fff1d4',
    sunGlowStrength: 0.65,
    nightOcean: '#02060e',
    nightLand: '#080e1a',
    cityLightCore: '#fff3d6',
    cityLightWarm: '#f09a40',
    cityLightIntensity: 0.98,
    twilightWarm: '#f29248',
    twilightRose: '#c85b74',
    twilightColor: '#2c4c9e',
    atmosphereInner: '#63d6ff',
    atmosphereOuter: '#2d7cd6',
    atmosphereTwilight: '#ea804e',
    atmosphereStrength: 0.72,
    cloudDayColor: '#ffffff',
    cloudShadowColor: '#c9d7e3',
    cloudTwilightColor: '#f59c6c',
    cloudNightColor: '#0e182a',
    auroraColorEdge: '#9e54ff',
    auroraColorLow: '#23f0ad',
    auroraColorMid: '#2dc8ff',
    auroraColorHigh: '#e04878',
    auroraOpacity: 1.12,
    ringInnerColor: '#9ab0c4',
    ringOuterColor: '#768ea6',
    ringDustColor: '#c9d7e6',
    ringAccentColor: '#e8dcc8',
    ringOpacity: 0.22,
    ringGuideColor: '#c2d3e2',
    ringGuideOpacity: 0.08,
    bloomStrengthDay: 0.08,
    bloomStrengthFusion: 0.17,
    bloomStrengthNight: 0.18,
    bloomThresholdDay: 0.96,
    bloomThresholdFusion: 0.90,
    bloomThresholdNight: 0.88,
    vignetteDarkness: 0.18,
  },
  // 3B: Dreamy ethereal celestial storybook cosmos
  dreamy: {
    id: 'dreamy',
    label: '梦幻星际',
    subtitle: '清透靛紫银河与柔美流光星尘',
    spaceBg: '#090d20',
    nebulaTintA: '#202652',
    nebulaTintB: '#2b1b42',
    milkyWayTint: '#2b4372',
    milkyWayCore: '#5c4166',
    starOpacityDay: 0.62,
    starOpacityNight: 1.0,
    starSpikeBoost: 1.15,
    meteorOpacity: 0.95,
    sunGlowColor: '#ffe6cb',
    sunGlowStrength: 0.82,
    nightOcean: '#050b1c',
    nightLand: '#10152a',
    cityLightCore: '#fff5e0',
    cityLightWarm: '#f5a858',
    cityLightIntensity: 1.12,
    twilightWarm: '#ffad6a',
    twilightRose: '#d870a6',
    twilightColor: '#4858ca',
    atmosphereInner: '#7ce8f5',
    atmosphereOuter: '#5d84ec',
    atmosphereTwilight: '#dc80b8',
    atmosphereStrength: 0.80,
    cloudDayColor: '#fffdfb',
    cloudShadowColor: '#d7e2f2',
    cloudTwilightColor: '#ffaa9c',
    cloudNightColor: '#161f3a',
    auroraColorEdge: '#c56cff',
    auroraColorLow: '#42ffd1',
    auroraColorMid: '#68c8ff',
    auroraColorHigh: '#ff6ba8',
    auroraOpacity: 1.24,
    ringInnerColor: '#9fbde0',
    ringOuterColor: '#988ec4',
    ringDustColor: '#d4e0f2',
    ringAccentColor: '#ecdbe8',
    ringOpacity: 0.28,
    ringGuideColor: '#d2daf2',
    ringGuideOpacity: 0.11,
    bloomStrengthDay: 0.12,
    bloomStrengthFusion: 0.22,
    bloomStrengthNight: 0.24,
    bloomThresholdDay: 0.92,
    bloomThresholdFusion: 0.84,
    bloomThresholdNight: 0.82,
    vignetteDarkness: 0.14,
  },
};

export const MOOD_ORDER: MoodId[] = ['cinematic', 'dreamy'];

export interface CameraPreset {
  id: CameraPresetId;
  label: string;
  shortcut: string;
  lat: number;
  lon: number;
  distance: number;
  lightingMode?: LightingMode;
  sunAngle?: number;
  sunLat?: number;
  aurora?: boolean;
  orbits?: boolean;
  clouds?: boolean;
  duration?: number;
}

export const CAMERA_PRESETS: CameraPreset[] = [
  {
    id: 'global',
    label: '全球',
    shortcut: '1',
    lat: 26,
    lon: 74,
    distance: 3.68,
    duration: 1.25,
  },
  {
    id: 'terminator',
    label: '晨昏',
    shortcut: '2',
    lat: 22,
    lon: 108,
    distance: 3.05,
    lightingMode: 'fusion',
    sunAngle: 32,
    sunLat: 16,
    aurora: true,
    clouds: true,
    duration: 1.35,
  },
  {
    id: 'aurora',
    label: '极光',
    shortcut: '3',
    lat: 68,
    lon: 18,
    distance: 2.38,
    lightingMode: 'fusion',
    sunAngle: -135,
    sunLat: -14,
    aurora: true,
    clouds: true,
    duration: 1.4,
  },
  {
    id: 'nightCities',
    label: '夜都',
    shortcut: '4',
    lat: 34,
    lon: 122,
    distance: 2.22,
    lightingMode: 'night',
    aurora: true,
    clouds: true,
    duration: 1.35,
  },
  {
    id: 'ringHorizon',
    label: '星环',
    shortcut: '5',
    lat: 14,
    lon: 58,
    distance: 4.35,
    lightingMode: 'fusion',
    sunAngle: -32,
    sunLat: 12,
    orbits: true,
    aurora: true,
    duration: 1.45,
  },
];

export interface GlobeLayers {
  aurora: boolean;
  clouds: boolean;
  orbits: boolean;
  refLabels: boolean;
  roads: boolean;
}

export type BaseMapKind = 'lightPaper';

export interface TileSourceConfig {
  /** URL template supporting {z}, {x}, {y} placeholders */
  urlTemplate: string;
  /** Rendering pipeline for this tile source */
  kind?: 'raster' | 'openfreemap-vector';
  /** Minimum slippy zoom loaded onto the sphere for the primary layer */
  minZoom: number;
  /** Maximum slippy zoom fetched when zoomed close */
  maxZoom: number;
  /** Optional zoom offset adjustment (+1 requests crisper tiles earlier) */
  zoomBias: number;
  /** Source homepage / documentation URL for attribution */
  sourceUrl: string;
  /** Short attribution label */
  attribution: string;
  /** Optional request timeout in ms (helpful for on-demand renderers) */
  timeoutMs?: number;
  /** Optional low-zoom fallback raster tile source (bridges z=2..5 before primary z>=6) */
  fallbackUrlTemplate?: string;
  fallbackMinZoom?: number;
  fallbackMaxZoom?: number;
  /** When true, keep the fallback layer visible beneath primary tiles that have transparent areas */
  isOverlayOnFallback?: boolean;
}

export interface StylePalette {
  id: GlobeStyleId;
  label: string;
  subtitle: string;
  isLightTheme: boolean;
  swatchPrimary: string;
  swatchSecondary: string;
  // Base map fallback while streaming tiles (also covers poles > 85.05°)
  baseMap: BaseMapKind;
  tileSource: TileSourceConfig;
  /** Optional official Esri transparent PNG32 boundaries & place-labels overlay */
  refOverlayUrl?: string;
  /** Optional official Esri transparent PNG32 transportation/road network overlay */
  roadsOverlayUrl?: string;
  /** True when the raster basemap already has permanent labels baked into its pixels */
  hasBakedLabels?: boolean;
  // Color grade multiplier for crisp, non-washed-out presentation
  albedoSaturation: number;
  albedoContrast: number;
  albedoBrightness: number;
  // Backdrop & cosmos
  background: string;
  nebulaTintA: string;
  nebulaTintB: string;
  milkyWayTint: string;
  starOpacity: number;
  // Fallback watercolor ocean/biome palette (used by procedural fallback & watercolor base)
  oceanAbyss: string;
  oceanDeep: string;
  oceanMid: string;
  oceanShallow: string;
  oceanShelf: string;
  biomeRainforest: string;
  biomeTemperate: string;
  biomeBoreal: string;
  biomeSavanna: string;
  biomeDesert: string;
  biomeCanyon: string;
  biomeTundra: string;
  biomeAlpine: string;
  biomeSnow: string;
  biomeIce: string;
  coastFoamAlpha: number;
  coastInkColor: string;
  borderColor: string;
  graticuleColor: string;
  // Crisp 3D vector border overlay (drawn directly from Natural Earth 50m)
  vectorBorderColor: string;
  vectorBorderOpacity: number;
  vectorCoastColor: string;
  vectorCoastOpacity: number;
  // Night & twilight illumination
  nightOcean: string;
  nightLand: string;
  cityLightCore: string;
  cityLightWarm: string;
  cityLightIntensity: number;
  /** When true, always gently blend NASA Black Marble lights over dark basemap */
  alwaysShowCityLights: boolean;
  twilightColor: string;
  twilightWarm: string;
  // Atmosphere & clouds
  atmosphereInner: string;
  atmosphereOuter: string;
  atmosphereTwilight: string;
  atmosphereStrength: number;
  cloudDayColor: string;
  cloudShadowColor: string;
  cloudTwilightColor: string;
  cloudOpacity: number;
  // Aurora physical emission spectrum
  auroraColorLow: string;
  auroraColorMid: string;
  auroraColorHigh: string;
  auroraOpacity: number;
  // Whisper-thin orbital hairlines
  orbitColor: string;
  orbitAccent: string;
  orbitOpacity: number;
  // Surface lighting tuning
  oceanShininess: number;
  reliefStrength: number;
  sunIntensity: number;
  sunColor: string;
  ambientCool: string;
  // Trail / accent colors
  trailPrimary: string;
  trailGlow: string;
  // Post-processing
  bloomStrength: number;
  bloomThreshold: number;
  vignetteDarkness: number;
  // Defaults when switching into this preset
  defaultSunAngle: number;
  defaultTerminator: boolean;
  defaultAurora: boolean;
}

const SHARED_FALLBACK_WATERCOLOR = {
  oceanAbyss: '#5fa8c4',
  oceanDeep: '#6ab4cf',
  oceanMid: '#7ec4db',
  oceanShallow: '#a2d9e6',
  oceanShelf: '#eef7f7',
  biomeRainforest: '#4fa346',
  biomeTemperate: '#7ec05b',
  biomeBoreal: '#539949',
  biomeSavanna: '#bedb86',
  biomeDesert: '#e8dfb4',
  biomeCanyon: '#b8a17c',
  biomeTundra: '#b5cfa9',
  biomeAlpine: '#a99479',
  biomeSnow: '#f4f7f7',
  biomeIce: '#ebf2f5',
};

export const GLOBE_STYLES: Record<GlobeStyleId, StylePalette> = {
  // 1. Default: Natural Earth II (CC0 public domain, yellow deserts, lush green vegetation, zero labels)
  ne2: {
    id: 'ne2',
    label: '自然彩绘',
    subtitle: 'Natural Earth II · CC0 无字',
    isLightTheme: false,
    swatchPrimary: '#ebd89f',
    swatchSecondary: '#73c46b',
    baseMap: 'lightPaper',
    tileSource: {
      urlTemplate:
        'https://klokantech.github.io/naturalearthtiles/tiles/natural_earth_2_shaded_relief.raster/{z}/{x}/{y}.png',
      minZoom: 2,
      maxZoom: 6,
      zoomBias: 0,
      sourceUrl: 'https://www.naturalearthdata.com/downloads/10m-raster-data/10m-natural-earth-2/',
      attribution: 'Natural Earth II (CC0)',
    },
    refOverlayUrl:
      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
    roadsOverlayUrl:
      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
    albedoSaturation: 1.15,
    albedoContrast: 1.05,
    albedoBrightness: 0.91,
    background: '#050b16',
    nebulaTintA: '#0d1d33',
    nebulaTintB: '#081426',
    milkyWayTint: '#1a2f4b',
    starOpacity: 0.48,
    ...SHARED_FALLBACK_WATERCOLOR,
    coastFoamAlpha: 0.50,
    coastInkColor: 'rgba(130, 165, 130, 0.0)',
    borderColor: 'rgba(255, 255, 255, 0.0)',
    graticuleColor: 'rgba(255, 255, 255, 0.0)',
    vectorBorderColor: '#fffdf4',
    vectorBorderOpacity: 0.34,
    vectorCoastColor: '#eefafc',
    vectorCoastOpacity: 0.24,
    nightOcean: '#030812',
    nightLand: '#0d1522',
    cityLightCore: '#fff6dc',
    cityLightWarm: '#ffad47',
    cityLightIntensity: 1.85,
    alwaysShowCityLights: false,
    twilightColor: '#3658a8',
    twilightWarm: '#f4a261',
    atmosphereInner: '#63d6ff',
    atmosphereOuter: '#2d7cd6',
    atmosphereTwilight: '#e88b61',
    atmosphereStrength: 0.72,
    cloudDayColor: '#ffffff',
    cloudShadowColor: '#c9d7e3',
    cloudTwilightColor: '#f5a97f',
    cloudOpacity: 0.25,
    auroraColorLow: '#23f0ad',
    auroraColorMid: '#2dc8ff',
    auroraColorHigh: '#e04878',
    auroraOpacity: 1.12,
    orbitColor: '#d4e6f2',
    orbitAccent: '#f5ebd1',
    orbitOpacity: 0.16,
    oceanShininess: 0.26,
    reliefStrength: 0.52,
    sunIntensity: 1.06,
    sunColor: '#fffbf0',
    ambientCool: '#a8cbe0',
    trailPrimary: '#f28b30',
    trailGlow: '#ffcf73',
    bloomStrength: 0.10,
    bloomThreshold: 0.94,
    vignetteDarkness: 0.18,
    defaultSunAngle: 68,
    defaultTerminator: false,
    defaultAurora: false,
  },
};

export const STYLE_ORDER: GlobeStyleId[] = ['ne2'];

export interface GeoAnchor {
  id: string;
  name: string;
  sublabel?: string;
  lat: number;
  lon: number;
  tier: 'continent' | 'ocean' | 'region' | 'city';
}

export interface HoverInfo {
  name: string;
  category: 'country' | 'ocean' | 'destination';
  lat: number;
  lon: number;
  screenX: number;
  screenY: number;
  destinationId?: string;
}

export interface HikingRoute {
  id: string;
  name: string;
  distanceKm: number;
  elevationGainM: number;
  difficulty: '轻松' | '适中' | '挑战' | '高难';
  summary: string;
  waypoints: Array<[number, number, number]>;
  profile: number[];
}

export interface HikingDestination {
  id: string;
  name: string;
  shortName: string;
  region: string;
  country: string;
  lat: number;
  lon: number;
  elevationM: number;
  terrain: string;
  isPolarAurora?: boolean;
  poeticNote: string;
  imageUrl?: string;
  zoomDistance: number;
  viewOffset: [number, number];
  routes: HikingRoute[];
}
