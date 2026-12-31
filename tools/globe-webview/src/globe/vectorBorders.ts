import * as THREE from 'three';
import { mesh as topoMesh } from 'topojson-client';
import type { GeometryCollection, Topology } from 'topojson-specification';
import type { Geometry, Position } from 'geojson';
import worldAtlas from 'world-atlas/countries-50m.json';
import { latLonToVec3 } from './textureBuilder';

const topology = worldAtlas as unknown as Topology<{
  countries: GeometryCollection;
  land: GeometryCollection;
}>;

const bordersMesh = topoMesh(
  topology,
  topology.objects.countries,
  (a, b) => a !== b
);

const coastlinesMesh = topoMesh(
  topology,
  topology.objects.countries,
  (a, b) => a === b
);

function buildLineSegmentsGeometry(geom: Geometry, radius: number): THREE.BufferGeometry {
  const verts: number[] = [];
  const a = new THREE.Vector3();
  const b = new THREE.Vector3();

  const pushLine = (ring: Position[]) => {
    for (let i = 0; i < ring.length - 1; i++) {
      const [lon1, lat1] = ring[i];
      const [lon2, lat2] = ring[i + 1];
      // Guard against antimeridian jump segments
      if (Math.abs(lon2 - lon1) > 180) continue;
      latLonToVec3(lat1, lon1, radius, a);
      latLonToVec3(lat2, lon2, radius, b);
      verts.push(a.x, a.y, a.z, b.x, b.y, b.z);
    }
  };

  if (geom.type === 'LineString') {
    pushLine(geom.coordinates);
  } else if (geom.type === 'MultiLineString') {
    for (const line of geom.coordinates) pushLine(line);
  } else if (geom.type === 'Polygon') {
    for (const ring of geom.coordinates) pushLine(ring);
  } else if (geom.type === 'MultiPolygon') {
    for (const poly of geom.coordinates) {
      for (const ring of poly) pushLine(ring);
    }
  }

  const bufferGeo = new THREE.BufferGeometry();
  bufferGeo.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
  return bufferGeo;
}

export interface VectorBordersHandle {
  group: THREE.Group;
  bordersMat: THREE.LineBasicMaterial;
  coastsMat: THREE.LineBasicMaterial;
  dispose: () => void;
}

/**
 * Crisp 50m Natural Earth vector country borders and coastlines rendered in 3D space.
 * Stays razor-sharp at every zoom level regardless of tile resolution.
 */
export function createVectorBorders(earthRadius: number): VectorBordersHandle {
  const group = new THREE.Group();

  const bordersGeo = buildLineSegmentsGeometry(
    bordersMesh as unknown as Geometry,
    earthRadius * 1.0046
  );
  const bordersMat = new THREE.LineBasicMaterial({
    color: new THREE.Color('#ffffff'),
    transparent: true,
    opacity: 0.32,
    depthWrite: false,
  });
  const bordersLines = new THREE.LineSegments(bordersGeo, bordersMat);
  bordersLines.renderOrder = 3;

  const coastsGeo = buildLineSegmentsGeometry(
    coastlinesMesh as unknown as Geometry,
    earthRadius * 1.0043
  );
  const coastsMat = new THREE.LineBasicMaterial({
    color: new THREE.Color('#dff2ff'),
    transparent: true,
    opacity: 0.14,
    depthWrite: false,
  });
  const coastsLines = new THREE.LineSegments(coastsGeo, coastsMat);
  coastsLines.renderOrder = 3;

  group.add(coastsLines, bordersLines);

  return {
    group,
    bordersMat,
    coastsMat,
    dispose: () => {
      bordersGeo.dispose();
      bordersMat.dispose();
      coastsGeo.dispose();
      coastsMat.dispose();
    },
  };
}
