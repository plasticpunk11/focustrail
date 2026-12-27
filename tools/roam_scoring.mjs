// 漫游评分版本与道路类别权重（与 Dart 端 RoamWalkGenerator 保持一致）。
export const ROAM_SCORING_VERSION = 'roam-scoring-v1';
export const ROAM_ALGORITHM_VERSION = 'roam-walk-v1';

export const ROAD_CLASS_WEIGHT = {
  footway: 1.0,
  pedestrian: 1.0,
  living_street: 0.95,
  path: 0.85,
  residential: 0.8,
  steps: 0.6,
  service: 0.55,
  unclassified: 0.7,
};

export const ROAD_CLASS_SCENIC = {
  footway: 1.0,
  pedestrian: 1.2,
  living_street: 1.0,
  path: 0.9,
  residential: 0.6,
  steps: 0.5,
  service: 0.4,
  unclassified: 0.5,
};

export const ALLOWED_HIGHWAYS = Object.keys(ROAD_CLASS_WEIGHT);

export const POI_CATEGORY_BY_TAG = {
  cafe: 'cafe',
  coffee: 'cafe',
  restaurant: 'food',
  fast_food: 'food',
  food_court: 'food',
  bakery: 'bakery',
  bar: 'bar',
  pub: 'bar',
  ice_cream: 'sweets',
  pastry: 'sweets',
  confectionery: 'sweets',
  books: 'bookshop',
  library: 'bookshop',
  museum: 'museum',
  gallery: 'culture',
  artwork: 'culture',
  theatre: 'culture',
  place_of_worship: 'heritage',
  temple: 'heritage',
  shrine: 'heritage',
  park: 'park',
  garden: 'park',
  viewpoint: 'sight',
  attraction: 'sight',
  monument: 'heritage',
  memorial: 'heritage',
  fountain: 'sight',
  bridge: 'sight',
  marketplace: 'shop',
  market: 'shop',
};

export function poiCategoryFromTags(tags = {}) {
  const candidates = [
    tags.amenity,
    tags.shop,
    tags.tourism,
    tags.leisure,
    tags.historic,
    tags.natural,
    tags.man_made,
  ].filter(Boolean);
  for (const value of candidates) {
    const category = POI_CATEGORY_BY_TAG[value];
    if (category) return category;
  }
  return null;
}

export function roadClassWeight(roadClass) {
  return ROAD_CLASS_WEIGHT[roadClass] ?? 0.5;
}

export function roadClassScenic(roadClass) {
  return ROAD_CLASS_SCENIC[roadClass] ?? 0.5;
}
