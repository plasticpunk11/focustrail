import * as THREE from 'three';
import { createTrailRibbonMaterial } from './shaders';
import type { HikingDestination, HikingRoute, StylePalette } from './styles';
import { latLonToVec3 } from './textureBuilder';

export interface MarkerEntry {
  destination: HikingDestination;
  group: THREE.Group;
  hitMesh: THREE.Mesh;
  dotMat: THREE.MeshBasicMaterial;
  ringMat: THREE.MeshBasicMaterial;
  routes: Array<{
    route: HikingRoute;
    tube: THREE.Mesh;
    mat: THREE.ShaderMaterial;
    nodes: THREE.Object3D;
    nodesMat: THREE.MeshBasicMaterial;
  }>;
  dispose: () => void;
}

const UP = new THREE.Vector3(0, 1, 0);

// Clean minimal flush anchor dot directly on the sphere surface (zero protruding 3D clutter per Choice 2C!)
// Anchors visually right beneath the rounded white Polaroid photo card's pointer tip (Choice 3A!).
export function buildDestinationMarker(
  destination: HikingDestination,
  earthRadius: number,
  palette: StylePalette
): MarkerEntry {
  const group = new THREE.Group();
  const surfacePos = latLonToVec3(destination.lat, destination.lon, earthRadius * 1.0064);
  const normal = surfacePos.clone().normalize();
  group.position.copy(surfacePos);
  group.quaternion.setFromUnitVectors(UP, normal);

  // Tiny painted white/coral anchor dot flush with terrain
  const dotGeo = new THREE.CircleGeometry(0.0082, 24);
  dotGeo.rotateX(-Math.PI / 2);
  const dotMat = new THREE.MeshBasicMaterial({
    color: new THREE.Color('#ffffff'),
    transparent: true,
    opacity: 0.96,
    side: THREE.DoubleSide,
    depthWrite: false,
  });
  const dot = new THREE.Mesh(dotGeo, dotMat);
  dot.position.y = 0.0012;
  dot.renderOrder = 6;
  group.add(dot);

  // Crisp subtle colored outer ring (expands gently when hovered or selected)
  const ringGeo = new THREE.RingGeometry(0.0095, 0.0155, 28);
  ringGeo.rotateX(-Math.PI / 2);
  const ringMat = new THREE.MeshBasicMaterial({
    color: new THREE.Color(palette.trailPrimary),
    transparent: true,
    opacity: 0.85,
    side: THREE.DoubleSide,
    depthWrite: false,
  });
  const ring = new THREE.Mesh(ringGeo, ringMat);
  ring.position.y = 0.001;
  ring.renderOrder = 5;
  group.add(ring);

  // Generous invisible raycast proxy for effortless globe clicking
  const hitGeo = new THREE.SphereGeometry(0.042, 10, 8);
  const hitMat = new THREE.MeshBasicMaterial({ visible: false });
  const hitMesh = new THREE.Mesh(hitGeo, hitMat);
  hitMesh.userData = { destinationId: destination.id };
  group.add(hitMesh);

  // Geodesic smooth painted trail ribbons for each route
  const routes: MarkerEntry['routes'] = [];
  const routeGeos: THREE.BufferGeometry[] = [];
  const nodeGeos: THREE.BufferGeometry[] = [];

  destination.routes.forEach((route, idx) => {
    const pts: THREE.Vector3[] = [];
    for (let i = 0; i < route.waypoints.length; i++) {
      const [lat, lon, hBoost] = route.waypoints[i];
      const r = earthRadius * (1.0078 + hBoost * 0.0095);
      pts.push(latLonToVec3(lat, lon, r));
    }
    const curve = new THREE.CatmullRomCurve3(pts, false, 'centripetal', 0.5);
    const tubeGeo = new THREE.TubeGeometry(curve, 96, 0.0042, 8, false);
    const mat = createTrailRibbonMaterial(palette, idx === 0);
    const tube = new THREE.Mesh(tubeGeo, mat);
    tube.renderOrder = 6;
    tube.visible = false;
    routeGeos.push(tubeGeo);

    const startPt = pts[0];
    const endPt = pts[pts.length - 1];
    const nodesMat = new THREE.MeshBasicMaterial({
      color: new THREE.Color('#ffffff'),
      transparent: true,
      opacity: 0.96,
      depthWrite: false,
    });
    const nodeGroup = new THREE.Group();
    const startGeo = new THREE.SphereGeometry(0.0052, 10, 8);
    const startMesh = new THREE.Mesh(startGeo, nodesMat);
    startMesh.position.copy(startPt);
    startMesh.renderOrder = 7;

    const endGeo = new THREE.SphereGeometry(0.0074, 12, 10);
    const endMesh = new THREE.Mesh(endGeo, nodesMat);
    endMesh.position.copy(endPt);
    endMesh.renderOrder = 7;

    nodeGroup.add(startMesh, endMesh);
    nodeGroup.visible = false;
    nodeGeos.push(startGeo, endGeo);

    routes.push({
      route,
      tube,
      mat,
      nodes: nodeGroup,
      nodesMat,
    });
  });

  return {
    destination,
    group,
    hitMesh,
    dotMat,
    ringMat,
    routes,
    dispose: () => {
      dotGeo.dispose();
      dotMat.dispose();
      ringGeo.dispose();
      ringMat.dispose();
      hitGeo.dispose();
      hitMat.dispose();
      routeGeos.forEach((g) => g.dispose());
      nodeGeos.forEach((g) => g.dispose());
      routes.forEach((r) => {
        r.mat.dispose();
        r.nodesMat.dispose();
      });
    },
  };
}
