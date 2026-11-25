export type TabKey = 'home' | 'explore' | 'archive' | 'cabin';

export type ConvertRate = 50 | 100 | 200; // meters per focus minute

export type MapStyle = 'auto' | 'satellite' | 'topo' | 'osm' | 'carto_dark' | 'carto_light';

export type AmbientSoundChannel = 'wind' | 'stream' | 'campfire' | 'rain';

export type AmbientSoundType = 'none' | AmbientSoundChannel;

export type AmbientMixLevels = Record<AmbientSoundChannel, number>; // 0..1

export type TimerMode = 'countdown' | 'countup';

export type RoutePriceType = 'free' | 'iap' | 'pro';

export type TrekStatus = 'active' | 'paused' | 'finished';

export interface LatLngPoint {
  lat: number;
  lng: number;
  ele: number; // meters above sea level
}

export interface Milestone {
  name: string;
  km: number;
  icon: 'start' | 'village' | 'camp' | 'pass' | 'peak';
  note: string;
  isFinish?: boolean;
}

export interface Souvenir {
  id: string;
  name: string;
  subtitle: string;
  story: string;
  symbol: 'peak' | 'cloud' | 'compass' | 'shell' | 'cairn' | 'lantern' | 'ridge' | 'star' | 'alpine' | 'stone';
}

export interface Route {
  id: string;
  name: string;
  englishName: string;
  region: string;
  country: string;
  mountainRange: string;
  themes: string[];
  difficulty: 1 | 2 | 3 | 4 | 5;
  distanceKm: number;
  elevationGainM: number;
  daysSuggested: number;
  coverImage: string;
  priceType: RoutePriceType;
  priceYuan?: number;
  intro: string;
  bestSeason: string;
  disclaimer: string;
  coordinates: LatLngPoint[];
  milestones: Milestone[];
  souvenir: Souvenir;
}

export interface FocusTag {
  id: string;
  name: string;
  iconKey: 'work' | 'study' | 'book' | 'pen' | 'compass' | 'spark';
  isCustom?: boolean;
}

export type EncounterKind = 'wildlife' | 'vista';

export type WildlifeMotif =
  | 'chough'
  | 'squirrel'
  | 'falcon'
  | 'ptarmigan'
  | 'stork'
  | 'hare'
  | 'muskdeer'
  | 'monkey'
  | 'pheasant'
  | 'gazelle'
  | 'vulture'
  | 'redpanda'
  | 'snowleopard'
  | 'ibex'
  | 'marmot'
  | 'crane'
  | 'bharal'
  | 'vista';

export type CabinPropKey =
  | 'marmot_figurine'
  | 'crane_totem'
  | 'ibex_carving'
  | 'alpine_cairn'
  | 'star_lantern';

export interface TrailEncounter {
  id: string;
  routeId: string;
  milestoneIndex: number;
  milestoneName: string;
  kind: EncounterKind;
  title: string;
  subtitle: string;
  elevationM: number;
  story: string;
  motif: WildlifeMotif;
  cabinPropKey: CabinPropKey;
  palette: {
    skyTop: string;
    skyBottom: string;
    ridgeBack: string;
    ridgeFront: string;
    accent: string;
  };
}

export interface UnlockedEncounter {
  encounterId: string;
  routeId: string;
  obtainedAt: string;
  focusSecondsAtUnlock: number;
}

export interface FocusSession {
  id: string;
  trekId: string;
  routeId: string;
  startedAt: string; // ISO
  endedAt: string; // ISO
  effectiveSeconds: number;
  metersEarned: number;
  pauseSeconds: number;
  distractSeconds: number;
  distractCount: number;
  convertRate: ConvertRate;
  tagId?: string;
  timerMode?: TimerMode;
  plannedSeconds?: number;
}

export interface Trek {
  id: string;
  routeId: string;
  status: TrekStatus;
  walkedMeters: number;
  focusSecondsTotal: number;
  distractionCount: number;
  abandonCount: number;
  startedAt: string;
  updatedAt: string;
  finishedAt?: string;
  hitMilestoneIndices: number[];
}

export interface AchievementDef {
  id: string;
  category: 'route' | 'milestone' | 'cumulative';
  title: string;
  description: string;
  target: number;
  unit: string;
}

export interface UserSettings {
  theme: 'dark' | 'light';
  mapStyle: MapStyle;
  convertRate: ConvertRate;
  dailyGoalMinutes: number;
  graceSeconds: number; // 10 | 20 | 60 | 0 (disabled)
  lockScreenCountsAsDistraction: boolean;
  focusModeSync: boolean;
  dailyReminderEnabled: boolean;
  dailyReminderTime: string;
  animationQuality: 'high' | 'low';
  nickname: string;
  cloudSyncedEmail: string | null;
  lastSyncedAt: string | null;
}

export interface DepartureConfig {
  durationMinutes: number;
  timerMode: TimerMode;
  tagId: string;
  convertRate: ConvertRate;
  ambientSound: AmbientSoundType;
  ambientMix: AmbientMixLevels;
  focusModeSync: boolean;
  demoSpeedMultiplier: 1 | 60; // 1x real-time or 60x demo simulation
}

export interface PendingMoment {
  id: string;
  kind: 'journal' | 'photo';
  triggerMeters: number;
  milestoneName: string;
  elevationM: number;
  weather: string;
  briefHint: string;
  segmentIndex: number;
  triggeredAtIso: string;
}

export interface ActiveFocusSnapshot {
  routeId: string;
  config: DepartureConfig;
  sessionStartedAtIso: string;
  effectiveSeconds: number;
  pauseSeconds: number;
  distractSeconds: number;
  distractCount: number;
  savedAtMs: number;
  pendingMoments?: PendingMoment[];
}

export interface SettlementResult {
  session: FocusSession;
  route: Route;
  prevWalkedMeters: number;
  newWalkedMeters: number;
  newlyHitMilestones: Milestone[];
  newlyUnlockedEncounters: TrailEncounter[];
  newlyGeneratedJournals: JournalEntry[];
  newlyCapturedPhotos: TripPhoto[];
  justFinished: boolean;
  overflowMeters: number;
}

export interface JournalEntry {
  id: string;
  routeId: string;
  title: string;
  content: string;
  mood: string;
  weather: string;
  createdAt: string;
  locationLabel?: string;
  elevationM?: number;
  sessionId?: string;
  isAutoGenerated?: boolean;
}

export interface TripPhoto {
  id: string;
  routeId: string;
  imageUrl: string;
  caption: string;
  locationLabel: string;
  elevationM?: number;
  takenAt: string;
  sessionId?: string;
  isAutoGenerated?: boolean;
}
