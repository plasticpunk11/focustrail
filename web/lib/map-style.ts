import type { StyleSpecification } from 'maplibre-gl';
import planetTiles from './data/planet-tiles.json';

const PLANET = planetTiles as {
  tiles: string[];
  minzoom: number;
  maxzoom: number;
};

export const PAPER_STYLE: StyleSpecification = {
  version: 8,
  name: 'FocusTrail Paper',
  sources: {
    ofm: {
      type: 'vector',
      tiles: PLANET.tiles,
      minzoom: PLANET.minzoom,
      maxzoom: PLANET.maxzoom,
      attribution:
        '<a href="https://openfreemap.org" target="_blank" rel="noreferrer">OpenFreeMap</a> · <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noreferrer">© OpenStreetMap</a>',
    },
  },
  layers: [
    {
      id: 'bg',
      type: 'background',
      paint: { 'background-color': '#f0efeb' },
    },
    {
      id: 'landcover',
      type: 'fill',
      source: 'ofm',
      'source-layer': 'landcover',
      paint: {
        'fill-color': [
          'match',
          ['get', 'class'],
          'wood',
          '#e2e6df',
          'grass',
          '#e8e9e1',
          'farmland',
          '#efeee7',
          'sand',
          '#efe9dd',
          'ice',
          '#f2f1ec',
          '#ebeae4',
        ],
        'fill-opacity': 0.9,
      },
    },
    {
      id: 'landuse',
      type: 'fill',
      source: 'ofm',
      'source-layer': 'landuse',
      minzoom: 6,
      paint: { 'fill-color': '#eeece6', 'fill-opacity': 0.55 },
    },
    {
      id: 'park',
      type: 'fill',
      source: 'ofm',
      'source-layer': 'park',
      minzoom: 6,
      paint: { 'fill-color': '#e6eae1', 'fill-opacity': 0.7 },
    },
    {
      id: 'water',
      type: 'fill',
      source: 'ofm',
      'source-layer': 'water',
      paint: { 'fill-color': '#dbe4e9' },
    },
    {
      id: 'waterway',
      type: 'line',
      source: 'ofm',
      'source-layer': 'waterway',
      minzoom: 8,
      paint: {
        'line-color': '#dbe4e9',
        'line-width': ['interpolate', ['linear'], ['zoom'], 8, 0.5, 14, 1.6],
      },
    },
    {
      id: 'road-minor',
      type: 'line',
      source: 'ofm',
      'source-layer': 'transportation',
      minzoom: 11.5,
      filter: [
        'match',
        ['get', 'class'],
        ['minor', 'service', 'track', 'path', 'footway', 'cycleway', 'pedestrian'],
        true,
        false,
      ],
      layout: { 'line-join': 'round', 'line-cap': 'round' },
      paint: {
        'line-color': '#e3dfd7',
        'line-width': ['interpolate', ['linear'], ['zoom'], 11.5, 0.4, 14, 1.2],
      },
    },
    {
      id: 'road-major',
      type: 'line',
      source: 'ofm',
      'source-layer': 'transportation',
      minzoom: 4,
      filter: [
        'match',
        ['get', 'class'],
        ['motorway', 'trunk', 'primary', 'secondary', 'tertiary'],
        true,
        false,
      ],
      layout: { 'line-join': 'round', 'line-cap': 'round' },
      paint: {
        'line-color': '#d9d4c9',
        'line-width': ['interpolate', ['linear'], ['zoom'], 4, 0.4, 9, 1, 14, 2],
      },
    },
    {
      id: 'rail',
      type: 'line',
      source: 'ofm',
      'source-layer': 'transportation',
      minzoom: 7,
      filter: ['match', ['get', 'class'], ['rail', 'transit'], true, false],
      paint: {
        'line-color': '#dcd8d0',
        'line-width': 0.8,
        'line-dasharray': [3, 2],
      },
    },
    {
      id: 'boundary',
      type: 'line',
      source: 'ofm',
      'source-layer': 'boundary',
      minzoom: 2,
      filter: ['match', ['get', 'admin_level'], [2, 4], true, false],
      paint: {
        'line-color': '#d7d4cc',
        'line-width': ['interpolate', ['linear'], ['zoom'], 2, 0.5, 8, 0.9],
        'line-dasharray': [2, 1.4],
      },
    },
    {
      id: 'building',
      type: 'fill',
      source: 'ofm',
      'source-layer': 'building',
      minzoom: 14,
      paint: { 'fill-color': '#e8e6e0', 'fill-opacity': 0.9 },
    },
  ],
};

export const PAPER_BG = '#f0efeb';