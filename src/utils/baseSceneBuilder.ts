import * as THREE from 'three';
import { CabinPropKey } from '../types/focustrail';

export type BaseObjectId =
  | 'desk'
  | 'cabinet'
  | 'photos'
  | 'sofa'
  | 'fireplace'
  | 'maptable'
  | 'postcardrack';

export interface InteractiveTarget {
  id: BaseObjectId;
  group: THREE.Group;
  hitMeshes: THREE.Object3D[];
  labelAnchor: THREE.Vector3;
  baseY: number;
}

export interface AnimatedParts {
  flames: THREE.Mesh[];
  fireLight: THREE.PointLight;
  lampLight: THREE.PointLight;
  character: THREE.Group;
  clouds: THREE.Group[];
  stars: THREE.Mesh[];
}

export const ROOM_BOUNDS = {
  minX: -4.55,
  maxX: 4.55,
  minY: -0.45,
  maxY: 4.65,
  minZ: -4.55,
  maxZ: 4.55,
};

function createOakPlankTexture(isNight: boolean): THREE.CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = 512;
  canvas.height = 512;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = isNight ? '#75583e' : '#dfb989';
  ctx.fillRect(0, 0, 512, 512);

  const plankH = 64;
  for (let row = 0; row < 8; row++) {
    const y = row * plankH;
    const shift = ((row * 17) % 16) - 8;
    if (isNight) {
      ctx.fillStyle = `rgb(${114 + shift}, ${86 + shift}, ${61 + shift})`;
    } else {
      ctx.fillStyle = `rgb(${224 + shift}, ${186 + shift}, ${138 + shift})`;
    }
    ctx.fillRect(0, y, 512, plankH - 2);

    ctx.strokeStyle = isNight ? 'rgba(40, 26, 15, 0.16)' : 'rgba(145, 98, 52, 0.1)';
    ctx.lineWidth = 1.4;
    for (let g = 0; g < 3; g++) {
      ctx.beginPath();
      const gy = y + 14 + g * 16;
      ctx.moveTo(0, gy);
      ctx.bezierCurveTo(170, gy + 3, 340, gy - 3, 512, gy);
      ctx.stroke();
    }

    ctx.fillStyle = isNight ? 'rgba(28, 18, 10, 0.34)' : 'rgba(140, 96, 54, 0.22)';
    ctx.fillRect(0, y + plankH - 2, 512, 2);
    const offset = ((row % 2) * 256 + 130) % 512;
    ctx.fillRect(offset, y, 2, plankH);
  }

  const tex = new THREE.CanvasTexture(canvas);
  tex.wrapS = THREE.RepeatWrapping;
  tex.wrapT = THREE.RepeatWrapping;
  tex.repeat.set(3.2, 3.2);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function createWindowSkyTexture(isNight: boolean): THREE.CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = 512;
  canvas.height = 320;
  const ctx = canvas.getContext('2d')!;

  const grad = ctx.createLinearGradient(0, 0, 0, 320);
  if (isNight) {
    grad.addColorStop(0, '#0c1428');
    grad.addColorStop(0.65, '#192a4a');
    grad.addColorStop(1, '#2a3d61');
  } else {
    grad.addColorStop(0, '#78c3ee');
    grad.addColorStop(0.6, '#bce4fa');
    grad.addColorStop(1, '#eaf7ff');
  }
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, 512, 320);

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function createRugTexture(isNight: boolean): THREE.CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 256;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = isNight ? '#344754' : '#588991';
  ctx.fillRect(0, 0, 256, 256);

  ctx.strokeStyle = isNight ? '#6e8c96' : '#cbe0df';
  ctx.lineWidth = 4;
  for (let i = 0; i < 6; i++) {
    ctx.beginPath();
    ctx.moveTo(0, i * 52);
    ctx.lineTo(80 + (i % 2) * 40, i * 44 + 28);
    ctx.lineTo(175, i * 48 - 10);
    ctx.lineTo(256, i * 44 + 18);
    ctx.stroke();
  }

  ctx.strokeStyle = isNight ? '#4d6a75' : '#e6f0ee';
  ctx.lineWidth = 8;
  ctx.strokeRect(10, 10, 236, 236);

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function createMapSurfaceTexture(): THREE.CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 192;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#f6eedc';
  ctx.fillRect(0, 0, 256, 192);

  ctx.strokeStyle = 'rgba(130, 108, 78, 0.36)';
  ctx.lineWidth = 2;
  for (let i = 0; i < 4; i++) {
    ctx.beginPath();
    ctx.ellipse(128, 96, 26 + i * 24, 18 + i * 16, 0.25, 0, Math.PI * 2);
    ctx.stroke();
  }

  ctx.strokeStyle = '#df6d4e';
  ctx.lineWidth = 4.5;
  ctx.lineCap = 'round';
  ctx.beginPath();
  ctx.moveTo(32, 150);
  ctx.lineTo(94, 114);
  ctx.lineTo(158, 86);
  ctx.lineTo(220, 42);
  ctx.stroke();

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function createPhotoCardTexture(
  skyTop: string,
  skyBottom: string,
  peakBack: string,
  peakFront: string,
  accent: string
): THREE.CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = 160;
  canvas.height = 192;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#fcf8f0';
  ctx.fillRect(0, 0, 160, 192);

  const grad = ctx.createLinearGradient(0, 12, 0, 140);
  grad.addColorStop(0, skyTop);
  grad.addColorStop(1, skyBottom);
  ctx.fillStyle = grad;
  ctx.fillRect(12, 12, 136, 128);

  ctx.fillStyle = accent;
  ctx.beginPath();
  ctx.arc(114, 42, 14, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = peakBack;
  ctx.beginPath();
  ctx.moveTo(12, 140);
  ctx.lineTo(54, 72);
  ctx.lineTo(100, 112);
  ctx.lineTo(148, 80);
  ctx.lineTo(148, 140);
  ctx.closePath();
  ctx.fill();

  ctx.fillStyle = peakFront;
  ctx.beginPath();
  ctx.moveTo(12, 140);
  ctx.lineTo(42, 102);
  ctx.lineTo(86, 124);
  ctx.lineTo(124, 92);
  ctx.lineTo(148, 140);
  ctx.closePath();
  ctx.fill();

  ctx.fillStyle = '#c8bfb0';
  ctx.fillRect(28, 158, 72, 6);
  ctx.fillRect(28, 170, 44, 5);

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function tagInteractive(
  id: BaseObjectId,
  group: THREE.Group,
  boxSize: [number, number, number],
  boxOffset: [number, number, number]
): THREE.Mesh {
  group.traverse((obj) => {
    obj.userData.interactId = id;
    if (obj instanceof THREE.Mesh) {
      obj.castShadow = true;
      obj.receiveShadow = true;
    }
  });

  const hitGeo = new THREE.BoxGeometry(boxSize[0], boxSize[1], boxSize[2]);
  const hitMat = new THREE.MeshBasicMaterial({
    transparent: true,
    opacity: 0,
    depthWrite: false,
  });
  const hitMesh = new THREE.Mesh(hitGeo, hitMat);
  hitMesh.position.set(boxOffset[0], boxOffset[1], boxOffset[2]);
  hitMesh.userData.interactId = id;
  group.add(hitMesh);
  return hitMesh;
}

function buildLowPolyPlant(
  potMat: THREE.Material,
  soilMat: THREE.Material,
  leafMainMat: THREE.Material,
  leafLightMat: THREE.Material,
  scale = 1
): THREE.Group {
  const g = new THREE.Group();
  const pot = new THREE.Mesh(new THREE.CylinderGeometry(0.24, 0.17, 0.3, 7), potMat);
  pot.position.y = 0.15;
  g.add(pot);

  const rim = new THREE.Mesh(new THREE.CylinderGeometry(0.26, 0.25, 0.06, 7), potMat);
  rim.position.y = 0.29;
  g.add(rim);

  const soil = new THREE.Mesh(new THREE.CylinderGeometry(0.21, 0.21, 0.03, 7), soilMat);
  soil.position.y = 0.31;
  g.add(soil);

  const crown = new THREE.Mesh(new THREE.ConeGeometry(0.28, 0.68, 6), leafMainMat);
  crown.position.y = 0.68;
  g.add(crown);

  const leafA = new THREE.Mesh(new THREE.IcosahedronGeometry(0.16, 0), leafLightMat);
  leafA.position.set(0.18, 0.45, 0.08);
  g.add(leafA);

  const leafB = new THREE.Mesh(new THREE.IcosahedronGeometry(0.14, 0), leafMainMat);
  leafB.position.set(-0.15, 0.42, -0.07);
  g.add(leafB);

  g.traverse((o) => {
    if (o instanceof THREE.Mesh) {
      o.castShadow = true;
      o.receiveShadow = true;
    }
  });
  g.scale.setScalar(scale);
  return g;
}

function buildExplorerCharacter(
  hatMat: THREE.Material,
  skinMat: THREE.Material,
  coatMat: THREE.Material,
  packMat: THREE.Material,
  darkMat: THREE.Material
): THREE.Group {
  const explorer = new THREE.Group();

  for (const sx of [-0.09, 0.09]) {
    const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.06, 0.2, 6), darkMat);
    leg.position.set(sx, 0.12, 0);
    explorer.add(leg);

    const boot = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.08, 0.15), hatMat);
    boot.position.set(sx, 0.04, 0.02);
    explorer.add(boot);
  }

  const torso = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.19, 0.34, 7), coatMat);
  torso.position.y = 0.38;
  explorer.add(torso);

  const pack = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.26, 0.14), packMat);
  pack.position.set(0, 0.4, -0.17);
  explorer.add(pack);

  const head = new THREE.Mesh(new THREE.IcosahedronGeometry(0.19, 1), skinMat);
  head.position.y = 0.67;
  explorer.add(head);

  for (const sx of [-0.07, 0.07]) {
    const eye = new THREE.Mesh(new THREE.SphereGeometry(0.024, 6, 6), darkMat);
    eye.position.set(sx, 0.67, 0.17);
    explorer.add(eye);
  }

  const brim = new THREE.Mesh(new THREE.CylinderGeometry(0.28, 0.31, 0.05, 8), hatMat);
  brim.position.set(0, 0.78, 0.01);
  explorer.add(brim);

  const crown = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.2, 0.14, 8), hatMat);
  crown.position.set(0, 0.86, 0);
  explorer.add(crown);

  explorer.traverse((o) => {
    if (o instanceof THREE.Mesh) {
      o.castShadow = true;
      o.receiveShadow = true;
    }
  });

  return explorer;
}

function buildWildlifePropGroup(
  propKey: CabinPropKey,
  woodMainMat: THREE.Material,
  woodLightMat: THREE.Material,
  woodDarkMat: THREE.Material,
  stoneMat: THREE.Material,
  brassMat: THREE.Material,
  coralMat: THREE.Material,
  yellowMat: THREE.Material,
  creamMat: THREE.Material,
  darkInkMat: THREE.Material
): THREE.Group {
  const g = new THREE.Group();

  if (propKey === 'marmot_figurine') {
    // Low-poly carved wood marmot / rock squirrel sitting upright
    const plinth = new THREE.Mesh(new THREE.CylinderGeometry(0.14, 0.16, 0.04, 8), woodDarkMat);
    plinth.position.y = 0.02;
    g.add(plinth);
    const body = new THREE.Mesh(new THREE.IcosahedronGeometry(0.11, 0), woodMainMat);
    body.scale.set(0.95, 1.3, 0.95);
    body.position.y = 0.16;
    g.add(body);
    const belly = new THREE.Mesh(new THREE.IcosahedronGeometry(0.08, 0), woodLightMat);
    belly.position.set(0, 0.15, 0.05);
    g.add(belly);
    const head = new THREE.Mesh(new THREE.IcosahedronGeometry(0.08, 0), woodMainMat);
    head.position.set(0, 0.3, 0.02);
    g.add(head);
    for (const sx of [-0.045, 0.045]) {
      const ear = new THREE.Mesh(new THREE.ConeGeometry(0.024, 0.045, 5), woodDarkMat);
      ear.position.set(sx, 0.38, 0.01);
      g.add(ear);
    }
    const tail = new THREE.Mesh(new THREE.ConeGeometry(0.05, 0.16, 6), woodLightMat);
    tail.rotation.x = -0.65;
    tail.position.set(0, 0.14, -0.1);
    g.add(tail);
  } else if (propKey === 'crane_totem') {
    // Slender low-poly alpine bird / black-necked crane totem
    const base = new THREE.Mesh(new THREE.CylinderGeometry(0.13, 0.15, 0.04, 8), woodDarkMat);
    base.position.y = 0.02;
    g.add(base);
    const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.018, 0.022, 0.18, 5), brassMat);
    leg.position.y = 0.13;
    g.add(leg);
    const torso = new THREE.Mesh(new THREE.IcosahedronGeometry(0.1, 0), creamMat);
    torso.scale.set(0.85, 0.78, 1.35);
    torso.position.set(0, 0.24, 0);
    g.add(torso);
    const neck = new THREE.Mesh(new THREE.CylinderGeometry(0.025, 0.032, 0.16, 6), darkInkMat);
    neck.rotation.x = 0.28;
    neck.position.set(0, 0.34, 0.08);
    g.add(neck);
    const crest = new THREE.Mesh(new THREE.SphereGeometry(0.032, 6, 6), coralMat);
    crest.position.set(0, 0.42, 0.11);
    g.add(crest);
    const beak = new THREE.Mesh(new THREE.ConeGeometry(0.016, 0.09, 4), yellowMat);
    beak.rotation.x = Math.PI / 2;
    beak.position.set(0, 0.4, 0.17);
    g.add(beak);
  } else if (propKey === 'ibex_carving') {
    // Horned alpine ibex sculpture on plinth
    const plinth = new THREE.Mesh(new THREE.BoxGeometry(0.28, 0.05, 0.18), woodDarkMat);
    plinth.position.y = 0.025;
    g.add(plinth);
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.11, 0.1), woodMainMat);
    body.position.y = 0.17;
    g.add(body);
    for (const lx of [-0.07, 0.07]) {
      for (const lz of [-0.035, 0.035]) {
        const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.016, 0.014, 0.1, 5), woodDarkMat);
        leg.position.set(lx, 0.09, lz);
        g.add(leg);
      }
    }
    const head = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.09, 0.08), woodLightMat);
    head.position.set(0.11, 0.26, 0);
    g.add(head);
    for (const hz of [-0.028, 0.028]) {
      const horn = new THREE.Mesh(new THREE.ConeGeometry(0.018, 0.15, 5), darkInkMat);
      horn.rotation.z = 0.72;
      horn.position.set(0.06, 0.35, hz);
      g.add(horn);
    }
  } else if (propKey === 'alpine_cairn') {
    // Stacked summit stone cairn with tiny yellow marker flag
    const stones: [number, number, number][] = [
      [0.2, 0.08, 0.04],
      [0.15, 0.07, 0.115],
      [0.11, 0.06, 0.18],
      [0.075, 0.05, 0.235],
    ];
    stones.forEach(([r, h, y], idx) => {
      const rock = new THREE.Mesh(
        new THREE.CylinderGeometry(r * 0.85, r, h, 7),
        idx % 2 === 0 ? stoneMat : woodLightMat
      );
      rock.position.y = y;
      rock.rotation.y = idx * 0.5;
      g.add(rock);
    });
    const pole = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.01, 0.18, 5), darkInkMat);
    pole.position.set(0, 0.34, 0);
    g.add(pole);
    const flag = new THREE.Mesh(new THREE.ConeGeometry(0.045, 0.09, 3), coralMat);
    flag.rotation.z = -Math.PI / 2;
    flag.position.set(0.045, 0.4, 0);
    g.add(flag);
  } else {
    // star_lantern: warm brass & glowing amber star trail lantern
    const base = new THREE.Mesh(new THREE.CylinderGeometry(0.13, 0.15, 0.04, 8), darkInkMat);
    base.position.y = 0.02;
    g.add(base);
    const glass = new THREE.Mesh(new THREE.CylinderGeometry(0.095, 0.095, 0.2, 6), yellowMat);
    glass.position.y = 0.14;
    g.add(glass);
    for (let i = 0; i < 4; i++) {
      const ang = (i * Math.PI) / 2;
      const strut = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.01, 0.22, 4), brassMat);
      strut.position.set(Math.cos(ang) * 0.1, 0.14, Math.sin(ang) * 0.1);
      g.add(strut);
    }
    const cap = new THREE.Mesh(new THREE.ConeGeometry(0.13, 0.09, 6), brassMat);
    cap.position.y = 0.285;
    g.add(cap);
    const finial = new THREE.Mesh(new THREE.OctahedronGeometry(0.032, 0), brassMat);
    finial.position.y = 0.35;
    g.add(finial);
  }

  g.traverse((o) => {
    if (o instanceof THREE.Mesh) {
      o.castShadow = true;
      o.receiveShadow = true;
    }
  });
  return g;
}

export function buildBaseDiorama(params: {
  isNight: boolean;
  souvenirCount: number;
  completedCount: number;
  fireLevel: number;
  encounterCount: number;
  unlockedPropKeys: CabinPropKey[];
  maxAnisotropy: number;
}): {
  root: THREE.Group;
  targets: InteractiveTarget[];
  animated: AnimatedParts;
  disposables: THREE.Texture[];
} {
  const {
    isNight,
    souvenirCount,
    completedCount,
    fireLevel,
    encounterCount,
    unlockedPropKeys,
    maxAnisotropy,
  } = params;
  const root = new THREE.Group();
  const targets: InteractiveTarget[] = [];
  const disposables: THREE.Texture[] = [];

  // Warm Low-Poly Palette adapting gracefully to real local Day vs Night
  const wallMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x2b3242 : 0xf4ecdd,
    roughness: 0.9,
    metalness: 0.02,
  });
  const wallTrimMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x3b4459 : 0xe5d7be,
    roughness: 0.86,
  });
  const plinthMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x1c212d : 0xd9c6a7,
    roughness: 0.88,
  });
  const woodMainMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x875f3f : 0xce9056,
    roughness: 0.72,
    flatShading: true,
  });
  const woodLightMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0xa57852 : 0xe5b47e,
    roughness: 0.74,
    flatShading: true,
  });
  const woodDarkMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x523826 : 0x8f5b34,
    roughness: 0.78,
    flatShading: true,
  });
  const coralMat = new THREE.MeshStandardMaterial({
    color: 0xe07458,
    roughness: 0.72,
    flatShading: true,
  });
  const tealMat = new THREE.MeshStandardMaterial({
    color: 0x4ca3b2,
    roughness: 0.68,
    flatShading: true,
  });
  const sageMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x5a7a42 : 0x7d9e54,
    roughness: 0.8,
    flatShading: true,
  });
  const sageLightMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x759654 : 0xa1bd66,
    roughness: 0.78,
    flatShading: true,
  });
  const creamFabricMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0xd2d7e2 : 0xfaf3e5,
    roughness: 0.86,
  });
  const yellowMat = new THREE.MeshStandardMaterial({
    color: 0xf4c443,
    roughness: 0.56,
    flatShading: true,
  });
  const stoneMat = new THREE.MeshStandardMaterial({
    color: isNight ? 0x5d667a : 0xc8c0b4,
    roughness: 0.9,
    flatShading: true,
  });
  const darkInkMat = new THREE.MeshStandardMaterial({
    color: 0x262932,
    roughness: 0.7,
    flatShading: true,
  });
  const brassMat = new THREE.MeshStandardMaterial({
    color: 0xd9a84e,
    roughness: 0.35,
    metalness: 0.65,
  });

  // --------------------------------------------------------------------------
  // 1. Spacious Isometric Corner Room (8.4 x 8.4) with Large Picture Window
  // --------------------------------------------------------------------------
  const half = 4.2; // room spans -4.2 .. +4.2 in X and Z (8.4 x 8.4 spacious floor)
  const roomSize = half * 2;
  const wallH = 4.45;
  const wallT = 0.24;

  const floorTex = createOakPlankTexture(isNight);
  floorTex.anisotropy = Math.min(8, maxAnisotropy);
  disposables.push(floorTex);

  const baseSlab = new THREE.Mesh(
    new THREE.BoxGeometry(roomSize + wallT + 0.14, 0.38, roomSize + wallT + 0.14),
    plinthMat
  );
  baseSlab.position.set(-wallT / 2, -0.2, -wallT / 2);
  baseSlab.receiveShadow = true;
  root.add(baseSlab);

  const floorMesh = new THREE.Mesh(
    new THREE.BoxGeometry(roomSize, 0.08, roomSize),
    new THREE.MeshStandardMaterial({ map: floorTex, roughness: 0.76 })
  );
  floorMesh.position.set(0, 0, 0);
  floorMesh.receiveShadow = true;
  root.add(floorMesh);

  // Back-Left Wall (x = -4.2, facing +X)
  const leftWall = new THREE.Mesh(new THREE.BoxGeometry(wallT, wallH, roomSize + wallT), wallMat);
  leftWall.position.set(-half - wallT / 2, wallH / 2, -wallT / 2);
  leftWall.receiveShadow = true;
  leftWall.castShadow = true;
  root.add(leftWall);

  const leftTopCap = new THREE.Mesh(
    new THREE.BoxGeometry(wallT + 0.06, 0.12, roomSize + wallT + 0.06),
    wallTrimMat
  );
  leftTopCap.position.set(-half - wallT / 2, wallH + 0.04, -wallT / 2);
  root.add(leftTopCap);

  const leftBaseboard = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.18, roomSize), wallTrimMat);
  leftBaseboard.position.set(-half + 0.025, 0.12, 0);
  root.add(leftBaseboard);

  // Back-Right Wall (z = -4.2, facing +Z) with LARGE Panoramic Window Opening!
  // Window opening spans x: -2.5 .. +1.9 (width = 4.4!), y: 1.05 .. 3.72 (height = 2.67!)
  const winMinX = -2.5;
  const winMaxX = 1.9;
  const winW = winMaxX - winMinX; // 4.4
  const winCenterX = (winMinX + winMaxX) * 0.5; // -0.3
  const winBottomY = 1.05;
  const winTopY = 3.72;
  const winH = winTopY - winBottomY; // 2.67
  const winCenterY = (winBottomY + winTopY) * 0.5;

  // Lower wall under large window
  const rightWallBottom = new THREE.Mesh(
    new THREE.BoxGeometry(roomSize, winBottomY, wallT),
    wallMat
  );
  rightWallBottom.position.set(0, winBottomY / 2, -half - wallT / 2);
  rightWallBottom.receiveShadow = true;
  root.add(rightWallBottom);

  // Upper lintel above large window
  const rightWallTop = new THREE.Mesh(
    new THREE.BoxGeometry(roomSize, wallH - winTopY, wallT),
    wallMat
  );
  rightWallTop.position.set(0, winTopY + (wallH - winTopY) / 2, -half - wallT / 2);
  rightWallTop.receiveShadow = true;
  root.add(rightWallTop);

  // Left pillar beside window (x: -4.2 .. -2.5)
  const winPillarLeftW = winMinX - -half;
  const winPillarLeft = new THREE.Mesh(
    new THREE.BoxGeometry(winPillarLeftW, winH, wallT),
    wallMat
  );
  winPillarLeft.position.set(-half + winPillarLeftW / 2, winCenterY, -half - wallT / 2);
  winPillarLeft.receiveShadow = true;
  root.add(winPillarLeft);

  // Right pillar beside window (x: +1.9 .. +4.2)
  const winPillarRightW = half - winMaxX;
  const winPillarRight = new THREE.Mesh(
    new THREE.BoxGeometry(winPillarRightW, winH, wallT),
    wallMat
  );
  winPillarRight.position.set(winMaxX + winPillarRightW / 2, winCenterY, -half - wallT / 2);
  winPillarRight.receiveShadow = true;
  root.add(winPillarRight);

  const rightTopCap = new THREE.Mesh(
    new THREE.BoxGeometry(roomSize + 0.06, 0.12, wallT + 0.06),
    wallTrimMat
  );
  rightTopCap.position.set(0, wallH + 0.04, -half - wallT / 2);
  root.add(rightTopCap);

  const rightBaseboard = new THREE.Mesh(new THREE.BoxGeometry(roomSize, 0.18, 0.05), wallTrimMat);
  rightBaseboard.position.set(0, 0.12, -half + 0.025);
  root.add(rightBaseboard);

  // Window Wooden Frame, Wide Sill, Mullions & Curtains
  const windowSill = new THREE.Mesh(new THREE.BoxGeometry(winW + 0.34, 0.12, 0.44), woodLightMat);
  windowSill.position.set(winCenterX, winBottomY + 0.02, -half + 0.04);
  windowSill.castShadow = true;
  windowSill.receiveShadow = true;
  root.add(windowSill);

  // Frame rails
  const frameTop = new THREE.Mesh(new THREE.BoxGeometry(winW + 0.1, 0.1, 0.18), woodMainMat);
  frameTop.position.set(winCenterX, winTopY - 0.03, -half - 0.08);
  root.add(frameTop);

  for (const fx of [winMinX + 0.04, winCenterX, winMaxX - 0.04]) {
    const mullion = new THREE.Mesh(new THREE.BoxGeometry(0.09, winH, 0.16), woodMainMat);
    mullion.position.set(fx, winCenterY, -half - 0.08);
    root.add(mullion);
  }
  const midTransom = new THREE.Mesh(new THREE.BoxGeometry(winW, 0.07, 0.14), woodMainMat);
  midTransom.position.set(winCenterX, winTopY - 0.72, -half - 0.08);
  root.add(midTransom);

  // Teal curtains flanking the large window
  for (const cx of [winMinX - 0.16, winMaxX + 0.16]) {
    const curtain = new THREE.Mesh(new THREE.BoxGeometry(0.42, winH + 0.25, 0.14), tealMat);
    curtain.position.set(cx, winCenterY + 0.08, -half + 0.09);
    curtain.castShadow = true;
    root.add(curtain);
  }

  // Soft sunlight / moonlight sheen on the oak floor below the large window
  const lightPatch = new THREE.Mesh(
    new THREE.PlaneGeometry(3.8, 3.0),
    new THREE.MeshBasicMaterial({
      color: isNight ? 0x6f94d8 : 0xfff1c9,
      transparent: true,
      opacity: isNight ? 0.1 : 0.22,
      depthWrite: false,
    })
  );
  lightPatch.rotation.x = -Math.PI / 2;
  lightPatch.position.set(winCenterX + 0.1, 0.048, -2.0);
  root.add(lightPatch);

  // Recessed Exterior Sky Alcove hidden strictly behind the Back-Right Wall silhouette
  // (x stays inside [-3.9, +2.0], y inside [0.35, 4.35] so nothing protrudes past the cutaway wall)
  const skyTex = createWindowSkyTexture(isNight);
  disposables.push(skyTex);
  const boxDepth = 0.72;
  const skyZ = -half - wallT - boxDepth;

  const skyBackPlane = new THREE.Mesh(
    new THREE.PlaneGeometry(5.8, 3.9),
    new THREE.MeshBasicMaterial({ map: skyTex })
  );
  skyBackPlane.position.set(-0.9, 2.32, skyZ);
  root.add(skyBackPlane);

  // Subtle dark outer backshell so the recessed box looks clean from every angle
  const outerBoxFrame = new THREE.Mesh(
    new THREE.BoxGeometry(5.9, 4.0, 0.06),
    wallTrimMat
  );
  outerBoxFrame.position.set(-0.9, 2.32, skyZ - 0.04);
  root.add(outerBoxFrame);

  // Real-time Day (Sun + Clouds + Sunlit Mountains) vs Night (Moon + Twinkling Stars + Moonlit Peaks)
  const stars: THREE.Mesh[] = [];
  const clouds: THREE.Group[] = [];

  // Offset celestial & peaks slightly -X/-Y to center naturally along isometric sightline (-1, -0.86, -1)
  const celestial = new THREE.Mesh(
    new THREE.CircleGeometry(0.32, 16),
    new THREE.MeshBasicMaterial({ color: isNight ? 0xf7ebc0 : 0xffe27a })
  );
  celestial.position.set(0.45, 2.68, skyZ + 0.04);
  root.add(celestial);

  if (isNight) {
    const starPositions: [number, number][] = [
      [-2.35, 2.7],
      [-1.7, 2.35],
      [-1.1, 2.82],
      [-0.45, 2.52],
      [-2.0, 1.95],
      [0.95, 2.25],
    ];
    const starGeo = new THREE.OctahedronGeometry(0.045, 0);
    starPositions.forEach(([sx, sy]) => {
      const star = new THREE.Mesh(
        starGeo,
        new THREE.MeshBasicMaterial({ color: 0xfff5d4 })
      );
      star.position.set(sx, sy, skyZ + 0.05);
      root.add(star);
      stars.push(star);
    });
  } else {
    const cloudMat = new THREE.MeshStandardMaterial({
      color: 0xffffff,
      roughness: 0.85,
      flatShading: true,
    });
    for (const cx of [-1.75, -0.45]) {
      const cg = new THREE.Group();
      const b1 = new THREE.Mesh(new THREE.IcosahedronGeometry(0.22, 0), cloudMat);
      const b2 = new THREE.Mesh(new THREE.IcosahedronGeometry(0.16, 0), cloudMat);
      b2.position.set(0.2, -0.03, 0);
      const b3 = new THREE.Mesh(new THREE.IcosahedronGeometry(0.15, 0), cloudMat);
      b3.position.set(-0.19, -0.04, 0);
      cg.add(b1, b2, b3);
      cg.scale.z = 0.35;
      cg.position.set(cx, cx < -1.0 ? 2.45 : 2.75, skyZ + 0.22);
      root.add(cg);
      clouds.push(cg);
    }
  }

  // Stylized low-poly mountain ridges visible across the whole panoramic window
  const ridgeDefs = [
    { x: -2.1, y: 1.25, z: skyZ + 0.2, r: 1.05, h: 1.55, color: isNight ? 0x2a3b5c : 0x86aab8 },
    { x: -0.9, y: 1.38, z: skyZ + 0.16, r: 1.25, h: 1.95, color: isNight ? 0x22304d : 0x6c92a4 },
    { x: 0.45, y: 1.28, z: skyZ + 0.22, r: 1.1, h: 1.6, color: isNight ? 0x314568 : 0x9ab8c4 },
    { x: -1.45, y: 1.05, z: skyZ + 0.36, r: 0.85, h: 1.12, color: isNight ? 0x2d4842 : 0x7fa35c },
    { x: -0.1, y: 1.02, z: skyZ + 0.38, r: 0.9, h: 1.08, color: isNight ? 0x253d38 : 0x95b66a },
  ];
  ridgeDefs.forEach((p) => {
    const peak = new THREE.Mesh(
      new THREE.ConeGeometry(p.r, p.h, 5),
      new THREE.MeshStandardMaterial({ color: p.color, roughness: 0.9, flatShading: true })
    );
    peak.scale.z = 0.32;
    peak.position.set(p.x, p.y, p.z);
    root.add(peak);
  });

  // Two cute potted plants resting on the wide window sill
  const sillPlantA = buildLowPolyPlant(coralMat, woodDarkMat, sageMat, sageLightMat, 0.75);
  sillPlantA.position.set(winMinX + 0.45, winBottomY + 0.08, -half + 0.06);
  root.add(sillPlantA);

  const sillPlantB = buildLowPolyPlant(tealMat, woodDarkMat, sageMat, sageLightMat, 0.68);
  sillPlantB.position.set(winMaxX - 0.45, winBottomY + 0.08, -half + 0.06);
  root.add(sillPlantB);

  // Spacious Center Woven Rug
  const rugTex = createRugTexture(isNight);
  rugTex.anisotropy = Math.min(8, maxAnisotropy);
  disposables.push(rugTex);
  const rug = new THREE.Mesh(
    new THREE.BoxGeometry(3.5, 0.03, 3.2),
    new THREE.MeshStandardMaterial({ map: rugTex, roughness: 0.92 })
  );
  rug.position.set(0.55, 0.05, 0.95);
  rug.receiveShadow = true;
  root.add(rug);

  // Lush corner floor plants giving spacious cozy warmth
  const cornerPlantLeft = buildLowPolyPlant(coralMat, woodDarkMat, sageMat, sageLightMat, 1.35);
  cornerPlantLeft.position.set(-3.45, 0.04, 3.45);
  root.add(cornerPlantLeft);

  const cornerPlantRight = buildLowPolyPlant(tealMat, woodDarkMat, sageMat, sageLightMat, 1.25);
  cornerPlantRight.position.set(3.45, 0.04, 2.95);
  root.add(cornerPlantRight);

  // --------------------------------------------------------------------------
  // 2. Interactive Object 1: DISPLAY CABINET ('cabinet') -> 纪念品收藏册
  //    Placed near top-left corner along Back-Left Wall, facing +X toward camera
  // --------------------------------------------------------------------------
  const cabGroup = new THREE.Group();
  const cabY = 0.04;

  const cabBody = new THREE.Mesh(new THREE.BoxGeometry(0.92, 2.35, 1.85), woodMainMat);
  cabBody.position.set(0, 1.24, 0);
  cabGroup.add(cabBody);

  const cabBackRecess = new THREE.Mesh(new THREE.BoxGeometry(0.14, 1.85, 1.56), woodDarkMat);
  cabBackRecess.position.set(0.41, 1.3, 0);
  cabGroup.add(cabBackRecess);

  for (const sy of [0.74, 1.26, 1.78]) {
    const shelf = new THREE.Mesh(new THREE.BoxGeometry(0.68, 0.06, 1.62), woodLightMat);
    shelf.position.set(0.16, sy, 0);
    cabGroup.add(shelf);
  }

  for (const sz of [-0.74, 0.74]) {
    const foot = new THREE.Mesh(new THREE.BoxGeometry(0.76, 0.14, 0.16), woodDarkMat);
    foot.position.set(0, 0.07, sz);
    cabGroup.add(foot);
  }

  // Unlocked Collectibles sitting visibly on the open shelves
  const itemSlots: [number, number, THREE.Material, 'octa' | 'cone' | 'box' | 'sphere'][] = [
    [1.94, -0.46, yellowMat, 'octa'],
    [1.94, 0.0, tealMat, 'cone'],
    [1.94, 0.46, coralMat, 'sphere'],
    [1.42, -0.4, sageLightMat, 'cone'],
    [1.42, 0.18, brassMat, 'octa'],
    [0.9, -0.38, coralMat, 'box'],
    [0.9, 0.3, tealMat, 'octa'],
  ];

  const showItems = Math.min(itemSlots.length, Math.max(2, souvenirCount + 1));
  for (let i = 0; i < showItems; i++) {
    const [iy, iz, mat, shape] = itemSlots[i];
    let geo: THREE.BufferGeometry;
    if (shape === 'octa') geo = new THREE.OctahedronGeometry(0.12, 0);
    else if (shape === 'cone') geo = new THREE.ConeGeometry(0.11, 0.24, 6);
    else if (shape === 'sphere') geo = new THREE.IcosahedronGeometry(0.11, 0);
    else geo = new THREE.BoxGeometry(0.18, 0.18, 0.18);
    const trinket = new THREE.Mesh(geo, mat);
    trinket.position.set(0.32, iy, iz);
    cabGroup.add(trinket);
  }

  const cabPlant = buildLowPolyPlant(yellowMat, woodDarkMat, sageMat, sageLightMat, 0.78);
  cabPlant.position.set(0.05, 2.42, -0.45);
  cabGroup.add(cabPlant);

  cabGroup.position.set(-3.66, cabY, -2.75);
  root.add(cabGroup);

  const cabHit = tagInteractive('cabinet', cabGroup, [1.45, 2.75, 2.2], [0.1, 1.35, 0]);
  targets.push({
    id: 'cabinet',
    group: cabGroup,
    hitMeshes: [cabHit],
    labelAnchor: new THREE.Vector3(-3.35, 2.95, -2.75),
    baseY: cabY,
  });

  // --------------------------------------------------------------------------
  // 3. Interactive Object 2: PHOTO WALL ('photos') -> 山野影集
  //    Mounted prominently on upper Back-Left Wall, facing +X toward camera
  // --------------------------------------------------------------------------
  const photoWallGroup = new THREE.Group();
  const photoFrames = [
    { z: -0.95, y: 2.88, tilt: 0.02, skyT: '#87c5df', skyB: '#e9f2f7', pb: '#5b8291', pf: '#7ea359', acc: '#f7ca54' },
    { z: 0.15, y: 3.12, tilt: -0.02, skyT: '#f2a57c', skyB: '#f8e3c5', pb: '#9b6457', pf: '#5c4948', acc: '#fff2b2' },
    { z: 1.25, y: 2.86, tilt: 0.03, skyT: '#79a896', skyB: '#ddece4', pb: '#4b6e62', pf: '#2e473f', acc: '#f4c443' },
    { z: 2.35, y: 3.05, tilt: -0.02, skyT: '#5a78a8', skyB: '#bfd3ea', pb: '#3e5478', pf: '#e8eef5', acc: '#ffe58f' },
  ];

  photoFrames.forEach((pf) => {
    const tex = createPhotoCardTexture(pf.skyT, pf.skyB, pf.pb, pf.pf, pf.acc);
    tex.anisotropy = Math.min(4, maxAnisotropy);
    disposables.push(tex);

    const frame = new THREE.Group();
    const backing = new THREE.Mesh(new THREE.BoxGeometry(0.06, 0.94, 0.78), woodDarkMat);
    frame.add(backing);

    const printMesh = new THREE.Mesh(
      new THREE.PlaneGeometry(0.66, 0.82),
      new THREE.MeshBasicMaterial({ map: tex })
    );
    printMesh.rotation.y = Math.PI / 2;
    printMesh.position.x = 0.036;
    frame.add(printMesh);

    frame.position.set(-4.12, pf.y, pf.z);
    frame.rotation.x = pf.tilt;
    photoWallGroup.add(frame);
  });

  const photoLedge = new THREE.Mesh(new THREE.BoxGeometry(0.28, 0.08, 4.2), woodLightMat);
  photoLedge.position.set(-4.04, 2.22, 0.7);
  photoWallGroup.add(photoLedge);

  root.add(photoWallGroup);
  const photoHit = tagInteractive('photos', photoWallGroup, [0.7, 1.85, 4.4], [-3.95, 2.9, 0.7]);
  targets.push({
    id: 'photos',
    group: photoWallGroup,
    hitMeshes: [photoHit],
    labelAnchor: new THREE.Vector3(-3.85, 3.72, 0.7),
    baseY: 0,
  });

  // --------------------------------------------------------------------------
  // 4. Interactive Object 3: DESK ('desk') -> 山行日记
  //    Along Back-Left Wall below photo wall (z = 0.95), facing +X toward camera
  // --------------------------------------------------------------------------
  const deskGroup = new THREE.Group();
  const deskY = 0.04;

  const deskTop = new THREE.Mesh(new THREE.BoxGeometry(1.32, 0.1, 2.65), woodLightMat);
  deskTop.position.set(0, 0.96, 0);
  deskGroup.add(deskTop);

  const drawerUnit = new THREE.Mesh(new THREE.BoxGeometry(1.18, 0.9, 0.68), tealMat);
  drawerUnit.position.set(0, 0.45, 0.9);
  deskGroup.add(drawerUnit);

  for (const lz of [-1.18, -0.45]) {
    for (const lx of [-0.54, 0.54]) {
      const dLeg = new THREE.Mesh(new THREE.BoxGeometry(0.09, 0.92, 0.09), woodDarkMat);
      dLeg.position.set(lx, 0.46, lz);
      deskGroup.add(dLeg);
    }
  }

  // Open Journal Notebook on the desktop (facing +X!)
  const notebookGroup = new THREE.Group();
  const nbCover = new THREE.Mesh(new THREE.BoxGeometry(0.62, 0.04, 0.8), coralMat);
  notebookGroup.add(nbCover);
  const pageA = new THREE.Mesh(new THREE.BoxGeometry(0.54, 0.045, 0.34), creamFabricMat);
  pageA.position.set(0, 0.025, -0.19);
  notebookGroup.add(pageA);
  const pageB = new THREE.Mesh(new THREE.BoxGeometry(0.54, 0.045, 0.34), creamFabricMat);
  pageB.position.set(0, 0.025, 0.19);
  notebookGroup.add(pageB);
  const pen = new THREE.Mesh(new THREE.CylinderGeometry(0.022, 0.022, 0.38, 6), brassMat);
  pen.rotation.z = Math.PI / 2;
  pen.rotation.y = 0.38;
  pen.position.set(0.06, 0.06, 0.16);
  notebookGroup.add(pen);

  notebookGroup.position.set(0.1, 1.03, -0.15);
  notebookGroup.rotation.y = -0.1;
  deskGroup.add(notebookGroup);

  // Stacked books & mug
  const deskBookA = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.1, 0.32), yellowMat);
  deskBookA.position.set(-0.28, 1.06, 0.82);
  deskGroup.add(deskBookA);
  const deskBookB = new THREE.Mesh(new THREE.BoxGeometry(0.36, 0.09, 0.28), sageMat);
  deskBookB.position.set(-0.28, 1.15, 0.82);
  deskBookB.rotation.y = 0.18;
  deskGroup.add(deskBookB);

  const mug = new THREE.Mesh(new THREE.CylinderGeometry(0.085, 0.075, 0.16, 8), creamFabricMat);
  mug.position.set(0.34, 1.09, 0.48);
  deskGroup.add(mug);

  // Warm Desk Lamp
  const lampBase = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.17, 0.05, 8), darkInkMat);
  lampBase.position.set(-0.28, 1.03, -0.92);
  deskGroup.add(lampBase);
  const lampStem = new THREE.Mesh(new THREE.CylinderGeometry(0.025, 0.025, 0.5, 6), brassMat);
  lampStem.position.set(-0.24, 1.27, -0.92);
  lampStem.rotation.z = -0.22;
  deskGroup.add(lampStem);
  const lampShade = new THREE.Mesh(new THREE.ConeGeometry(0.24, 0.26, 7), yellowMat);
  lampShade.position.set(-0.1, 1.5, -0.92);
  lampShade.rotation.z = -0.45;
  deskGroup.add(lampShade);

  const lampLight = new THREE.PointLight(0xffd284, isNight ? 3.2 : 0.65, 6.5, 1.6);
  lampLight.position.set(0.05, 1.4, -0.82);
  deskGroup.add(lampLight);

  // Desk chair positioned cleanly on +X side of desk
  const chair = new THREE.Group();
  const cSeat = new THREE.Mesh(new THREE.BoxGeometry(0.62, 0.09, 0.62), coralMat);
  cSeat.position.y = 0.54;
  chair.add(cSeat);
  const cBack = new THREE.Mesh(new THREE.BoxGeometry(0.09, 0.52, 0.58), coralMat);
  cBack.position.set(0.26, 0.82, 0);
  chair.add(cBack);
  for (const cx of [-0.22, 0.22]) {
    for (const cz of [-0.22, 0.22]) {
      const cLeg = new THREE.Mesh(new THREE.CylinderGeometry(0.032, 0.026, 0.52, 6), woodDarkMat);
      cLeg.position.set(cx, 0.26, cz);
      chair.add(cLeg);
    }
  }
  chair.position.set(0.86, 0, -0.1);
  chair.rotation.y = 0.24;
  deskGroup.add(chair);

  deskGroup.position.set(-3.36, deskY, 1.05);
  root.add(deskGroup);

  const deskHit = tagInteractive('desk', deskGroup, [2.1, 1.85, 2.8], [0.22, 0.9, 0]);
  targets.push({
    id: 'desk',
    group: deskGroup,
    hitMeshes: [deskHit],
    labelAnchor: new THREE.Vector3(-3.05, 1.72, 1.25),
    baseY: deskY,
  });

  // --------------------------------------------------------------------------
  // 5. Interactive Object 4: SOFA ('sofa') -> 基地手账
  //    Spacious lounge sofa under the big Back-Right Window, facing +Z
  // --------------------------------------------------------------------------
  const sofaGroup = new THREE.Group();
  const sofaY = 0.04;

  const sofaBase = new THREE.Mesh(new THREE.BoxGeometry(2.85, 0.26, 1.25), woodMainMat);
  sofaBase.position.y = 0.25;
  sofaGroup.add(sofaBase);

  for (const sx of [-1.25, 1.25]) {
    for (const sz of [-0.48, 0.48]) {
      const sLeg = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.045, 0.16, 6), woodDarkMat);
      sLeg.position.set(sx, 0.08, sz);
      sofaGroup.add(sLeg);
    }
  }

  const backrest = new THREE.Mesh(new THREE.BoxGeometry(2.85, 0.68, 0.26), woodMainMat);
  backrest.position.set(0, 0.64, -0.49);
  sofaGroup.add(backrest);

  for (const sx of [-1.32, 1.32]) {
    const arm = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.44, 1.25), woodMainMat);
    arm.position.set(sx, 0.52, 0);
    sofaGroup.add(arm);
  }

  for (const cx of [-0.78, 0, 0.78]) {
    const seat = new THREE.Mesh(new THREE.BoxGeometry(0.76, 0.2, 0.96), creamFabricMat);
    seat.position.set(cx, 0.47, 0.08);
    sofaGroup.add(seat);

    const backCush = new THREE.Mesh(new THREE.BoxGeometry(0.74, 0.46, 0.2), sageLightMat);
    backCush.position.set(cx, 0.72, -0.26);
    backCush.rotation.x = 0.14;
    sofaGroup.add(backCush);
  }

  const throwBlanket = new THREE.Mesh(new THREE.BoxGeometry(0.68, 0.1, 0.76), coralMat);
  throwBlanket.position.set(-0.82, 0.59, 0.18);
  sofaGroup.add(throwBlanket);

  const yellowPillow = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.32, 0.18), yellowMat);
  yellowPillow.position.set(0.92, 0.69, -0.14);
  yellowPillow.rotation.set(0.15, -0.35, 0.15);
  sofaGroup.add(yellowPillow);

  sofaGroup.position.set(-0.3, sofaY, -3.25);
  root.add(sofaGroup);

  const sofaHit = tagInteractive('sofa', sofaGroup, [3.05, 1.2, 1.55], [0, 0.6, 0]);
  targets.push({
    id: 'sofa',
    group: sofaGroup,
    hitMeshes: [sofaHit],
    labelAnchor: new THREE.Vector3(-0.3, 1.35, -3.15),
    baseY: sofaY,
  });

  // --------------------------------------------------------------------------
  // 6. Interactive Object 5: FIREPLACE ('fireplace') -> 成就图鉴
  //    Cozy stone & brick hearth at right end of Back-Right Wall, facing +Z
  // --------------------------------------------------------------------------
  const fireGroup = new THREE.Group();
  const fireY = 0.04;

  const hearthSlab = new THREE.Mesh(new THREE.BoxGeometry(1.68, 0.16, 1.15), stoneMat);
  hearthSlab.position.y = 0.08;
  fireGroup.add(hearthSlab);

  for (const sx of [-0.56, 0.56]) {
    const pillar = new THREE.Mesh(new THREE.BoxGeometry(0.32, 1.08, 0.82), stoneMat);
    pillar.position.set(sx, 0.66, -0.06);
    fireGroup.add(pillar);
  }
  const backBox = new THREE.Mesh(new THREE.BoxGeometry(1.4, 1.08, 0.26), stoneMat);
  backBox.position.set(0, 0.66, -0.35);
  fireGroup.add(backBox);

  const mantel = new THREE.Mesh(new THREE.BoxGeometry(1.7, 0.18, 0.94), woodMainMat);
  mantel.position.set(0, 1.28, -0.04);
  fireGroup.add(mantel);

  const hood = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.68, 1.15, 4), stoneMat);
  hood.rotation.y = Math.PI / 4;
  hood.position.set(0, 1.92, -0.15);
  fireGroup.add(hood);

  const fluePipe = new THREE.Mesh(new THREE.BoxGeometry(0.42, 1.95, 0.42), stoneMat);
  fluePipe.position.set(0, 3.35, -0.15);
  fireGroup.add(fluePipe);

  for (const lx of [-0.16, 0.16]) {
    const log = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.09, 0.54, 6), woodDarkMat);
    log.rotation.z = Math.PI / 2;
    log.rotation.y = lx > 0 ? 0.25 : -0.25;
    log.position.set(0, 0.25, lx * 0.45);
    fireGroup.add(log);
  }

  const flames: THREE.Mesh[] = [];
  const flameOuter = new THREE.Mesh(
    new THREE.ConeGeometry(0.25 * (0.9 + fireLevel * 0.1), 0.58, 5),
    new THREE.MeshBasicMaterial({ color: 0xff7824 })
  );
  flameOuter.position.set(0, 0.5, 0.05);
  fireGroup.add(flameOuter);
  flames.push(flameOuter);

  const flameInner = new THREE.Mesh(
    new THREE.ConeGeometry(0.14, 0.36, 5),
    new THREE.MeshBasicMaterial({ color: 0xffe46b })
  );
  flameInner.position.set(0.03, 0.44, 0.09);
  fireGroup.add(flameInner);
  flames.push(flameInner);

  const trophy = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.065, 0.26, 6), brassMat);
  trophy.position.set(-0.34, 1.49, 0.05);
  fireGroup.add(trophy);

  const fireLight = new THREE.PointLight(0xff8e3c, isNight ? 3.8 : 1.15, 8.5, 1.5);
  fireLight.position.set(0, 0.72, 0.78);
  fireGroup.add(fireLight);

  fireGroup.position.set(3.05, fireY, -3.5);
  fireGroup.rotation.y = -0.12;
  root.add(fireGroup);

  const fireHit = tagInteractive('fireplace', fireGroup, [1.95, 2.8, 1.45], [0, 1.35, 0]);
  targets.push({
    id: 'fireplace',
    group: fireGroup,
    hitMeshes: [fireHit],
    labelAnchor: new THREE.Vector3(3.05, 2.65, -3.4),
    baseY: fireY,
  });

  // --------------------------------------------------------------------------
  // 7. Interactive Object 6: MAP TABLE ('maptable') -> 世界足迹
  //    Centered comfortably on the spacious rug with ample breathing room
  // --------------------------------------------------------------------------
  const mapGroup = new THREE.Group();
  const mapY = 0.06;

  const mapTop = new THREE.Mesh(new THREE.BoxGeometry(1.72, 0.11, 1.24), woodLightMat);
  mapTop.position.y = 0.62;
  mapGroup.add(mapTop);

  for (const mx of [-0.7, 0.7]) {
    for (const mz of [-0.48, 0.48]) {
      const mLeg = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.045, 0.6, 6), woodDarkMat);
      mLeg.position.set(mx, 0.3, mz);
      mapGroup.add(mLeg);
    }
  }

  const mapTex = createMapSurfaceTexture();
  mapTex.anisotropy = Math.min(4, maxAnisotropy);
  disposables.push(mapTex);
  const mapSheet = new THREE.Mesh(
    new THREE.BoxGeometry(1.36, 0.03, 0.94),
    new THREE.MeshBasicMaterial({ map: mapTex })
  );
  mapSheet.position.set(0, 0.69, 0);
  mapGroup.add(mapSheet);

  const flagCount = Math.min(5, Math.max(2, completedCount + 1));
  for (let f = 0; f < flagCount; f++) {
    const fx = -0.44 + f * 0.22;
    const fz = (f % 2 === 0 ? 1 : -1) * 0.16;
    const pole = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.014, 0.26, 5), darkInkMat);
    pole.position.set(fx, 0.82, fz);
    mapGroup.add(pole);
    const flag = new THREE.Mesh(new THREE.ConeGeometry(0.065, 0.13, 3), coralMat);
    flag.rotation.z = -Math.PI / 2;
    flag.position.set(fx + 0.06, 0.9, fz);
    mapGroup.add(flag);
  }

  const compass = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.09, 0.04, 8), brassMat);
  compass.position.set(0.52, 0.7, 0.34);
  mapGroup.add(compass);

  mapGroup.position.set(0.75, mapY, 1.35);
  root.add(mapGroup);

  const mapHit = tagInteractive('maptable', mapGroup, [2.05, 1.15, 1.55], [0, 0.52, 0]);
  targets.push({
    id: 'maptable',
    group: mapGroup,
    hitMeshes: [mapHit],
    labelAnchor: new THREE.Vector3(0.75, 1.25, 1.35),
    baseY: mapY,
  });

  // --------------------------------------------------------------------------
  // 8. Interactive Object 7: POSTCARD RACK ('postcardrack') -> 奇遇明信片册
  //    Standing wooden display easel on the right edge of the oak floor
  // --------------------------------------------------------------------------
  const rackGroup = new THREE.Group();
  const rackY = 0.04;

  const rackBase = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.08, 1.38), woodDarkMat);
  rackBase.position.y = 0.04;
  rackGroup.add(rackBase);

  for (const rz of [-0.56, 0.56]) {
    const post = new THREE.Mesh(new THREE.BoxGeometry(0.08, 1.48, 0.08), woodMainMat);
    post.position.set(0.06, 0.78, rz);
    rackGroup.add(post);
  }

  for (const sy of [0.58, 1.08, 1.48]) {
    const rail = new THREE.Mesh(new THREE.BoxGeometry(0.14, 0.05, 1.24), woodLightMat);
    rail.position.set(0.01, sy, 0);
    rackGroup.add(rail);
  }

  const rackPalettes = [
    { skyT: '#567890', skyB: '#d8e3e7', pb: '#677e71', pf: '#3e5347', acc: '#d97b59' },
    { skyT: '#597a8f', skyB: '#dce7ed', pb: '#5a6e7a', pf: '#2e3c45', acc: '#8dc4d9' },
    { skyT: '#324863', skyB: '#f2c894', pb: '#556578', pf: '#2b3440', acc: '#ffd98a' },
    { skyT: '#244b6e', skyB: '#cbe3eb', pb: '#46748a', pf: '#204252', acc: '#f07154' },
  ];
  const cardPositions: [number, number][] = [
    [1.28, -0.32],
    [1.28, 0.32],
    [0.78, -0.32],
    [0.78, 0.32],
  ];
  const visibleCards = Math.min(cardPositions.length, Math.max(1, encounterCount));
  for (let i = 0; i < visibleCards; i++) {
    const pal = rackPalettes[i % rackPalettes.length];
    const tex = createPhotoCardTexture(pal.skyT, pal.skyB, pal.pb, pal.pf, pal.acc);
    tex.anisotropy = Math.min(4, maxAnisotropy);
    disposables.push(tex);

    const card = new THREE.Mesh(
      new THREE.BoxGeometry(0.03, 0.38, 0.44),
      new THREE.MeshBasicMaterial({ map: tex })
    );
    card.position.set(-0.04, cardPositions[i][0], cardPositions[i][1]);
    card.rotation.z = -0.14;
    rackGroup.add(card);
  }

  rackGroup.position.set(3.22, rackY, 0.35);
  rackGroup.rotation.y = -0.35;
  root.add(rackGroup);

  const rackHit = tagInteractive('postcardrack', rackGroup, [0.9, 1.75, 1.55], [0, 0.85, 0]);
  targets.push({
    id: 'postcardrack',
    group: rackGroup,
    hitMeshes: [rackHit],
    labelAnchor: new THREE.Vector3(3.2, 1.95, 0.35),
    baseY: rackY,
  });

  // --------------------------------------------------------------------------
  // 9. Unlocked Milestone Wildlife & Specimen Props in Cabin
  // --------------------------------------------------------------------------
  const propSet = new Set<CabinPropKey>(unlockedPropKeys);
  const propPlacements: Record<CabinPropKey, { pos: [number, number, number]; rotY: number }> = {
    marmot_figurine: { pos: [-1.2, winBottomY + 0.08, -half + 0.05], rotY: 0.25 },
    crane_totem: { pos: [0.6, winBottomY + 0.08, -half + 0.05], rotY: -0.3 },
    star_lantern: { pos: [winCenterX, winBottomY + 0.08, -half + 0.05], rotY: 0.1 },
    ibex_carving: { pos: [3.34, 1.41, -3.44], rotY: -0.35 },
    alpine_cairn: { pos: [2.02, 0.04, 1.98], rotY: 0.4 },
  };

  propSet.forEach((key) => {
    const placement = propPlacements[key];
    if (!placement) return;
    const propGroup = buildWildlifePropGroup(
      key,
      woodMainMat,
      woodLightMat,
      woodDarkMat,
      stoneMat,
      brassMat,
      coralMat,
      yellowMat,
      creamFabricMat,
      darkInkMat
    );
    propGroup.position.set(...placement.pos);
    propGroup.rotation.y = placement.rotY;
    root.add(propGroup);
  });

  // --------------------------------------------------------------------------
  // 10. Miniature Explorer Character standing in the spacious room
  // --------------------------------------------------------------------------
  const skinMat = new THREE.MeshStandardMaterial({ color: 0x9c623b, roughness: 0.75 });
  const character = buildExplorerCharacter(yellowMat, skinMat, yellowMat, coralMat, darkInkMat);
  character.position.set(1.95, 0.06, -0.65);
  character.rotation.y = 0.48;
  root.add(character);

  return {
    root,
    targets,
    animated: {
      flames,
      fireLight,
      lampLight,
      character,
      clouds,
      stars,
    },
    disposables,
  };
}
