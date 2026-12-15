export type Coord = { lat: number; lng: number; ele?: number };

export type MilestoneIcon = 'start' | 'village' | 'camp' | 'pass' | 'peak';

export type Milestone = {
  name: string;
  km: number;
  icon?: MilestoneIcon;
  note?: string;
  isFinish?: boolean;
};

export type Souvenir = {
  id: string;
  name: string;
  subtitle?: string;
  story?: string;
  symbol?: string;
};

export type Route = {
  id: string;
  name: string;
  englishName: string;
  region: string;
  country: string;
  mountainRange?: string;
  themes: string[];
  difficulty: number;
  distanceKm: number;
  elevationGainM?: number;
  daysSuggested?: number;
  coverImage: string;
  priceType?: 'free' | 'pro' | 'paid';
  intro: string;
  bestSeason?: string;
  disclaimer?: string;
  coordinates: Coord[];
  milestones: Milestone[];
  souvenir?: Souvenir;
};

export type Landmark = {
  id: string;
  routeId: string;
  name: string;
  subtitle?: string;
  kind?: string;
  lat: number;
  lng: number;
  eleM?: number;
};

export type RegionPreset = {
  id: string;
  label: string;
  bounds: [[number, number], [number, number]];
  maxZoom?: number;
};

export type MapRoute = {
  id: string;
  name: string;
  englishName: string;
  region: string;
  country: string;
  themes: string[];
  difficulty: number;
  distanceKm: number;
  coords: [number, number][];
};

export type MapMeta = {
  routeCount: number;
  presets: RegionPreset[];
  shortLabels: Record<string, string>;
  landmarks: Landmark[];
};

export type CoverCredit = {
  author: string;
  license: string;
  source: string;
  sourceUrl?: string;
};