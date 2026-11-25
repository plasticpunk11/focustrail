import React, { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import {
  AnimatedParts,
  BaseObjectId,
  buildBaseDiorama,
  ROOM_BOUNDS,
} from '../utils/baseSceneBuilder';
import { CabinPropKey } from '../types/focustrail';

interface BaseDiorama3DProps {
  isNight: boolean;
  highAnim: boolean;
  souvenirCount: number;
  completedCount: number;
  fireLevel: number;
  journalCount: number;
  photoCount: number;
  encounterCount: number;
  unlockedPropKeys: CabinPropKey[];
  showLabels: boolean;
  onSelectObject: (id: BaseObjectId) => void;
}

const OBJECT_LABELS: Record<
  BaseObjectId,
  { title: string; badgeKey?: 'journal' | 'souvenir' | 'photo' | 'footprint' | 'encounter' }
> = {
  desk: { title: '书桌 · 日记本', badgeKey: 'journal' },
  cabinet: { title: '陈列柜 · 收集品', badgeKey: 'souvenir' },
  photos: { title: '照片墙 · 影集', badgeKey: 'photo' },
  sofa: { title: '沙发 · 基地手账' },
  fireplace: { title: '壁炉 · 成就' },
  maptable: { title: '地图桌 · 足迹', badgeKey: 'footprint' },
  postcardrack: { title: '明信片架 · 奇遇', badgeKey: 'encounter' },
};

const ALL_IDS: BaseObjectId[] = [
  'desk',
  'cabinet',
  'photos',
  'sofa',
  'fireplace',
  'maptable',
  'postcardrack',
];

const _projVec = new THREE.Vector3();
const _viewVec = new THREE.Vector3();
const FIXED_TARGET = new THREE.Vector3(0, 1.35, 0);
const FIXED_CAM_DIR = new THREE.Vector3(1, 0.86, 1).normalize();

const ROOM_CORNERS = [
  new THREE.Vector3(ROOM_BOUNDS.minX, ROOM_BOUNDS.minY, ROOM_BOUNDS.minZ),
  new THREE.Vector3(ROOM_BOUNDS.maxX, ROOM_BOUNDS.minY, ROOM_BOUNDS.minZ),
  new THREE.Vector3(ROOM_BOUNDS.minX, ROOM_BOUNDS.maxY, ROOM_BOUNDS.minZ),
  new THREE.Vector3(ROOM_BOUNDS.maxX, ROOM_BOUNDS.maxY, ROOM_BOUNDS.minZ),
  new THREE.Vector3(ROOM_BOUNDS.minX, ROOM_BOUNDS.minY, ROOM_BOUNDS.maxZ),
  new THREE.Vector3(ROOM_BOUNDS.maxX, ROOM_BOUNDS.minY, ROOM_BOUNDS.maxZ),
  new THREE.Vector3(ROOM_BOUNDS.minX, ROOM_BOUNDS.maxY, ROOM_BOUNDS.maxZ),
  new THREE.Vector3(ROOM_BOUNDS.maxX, ROOM_BOUNDS.maxY, ROOM_BOUNDS.maxZ),
];

function fitFixedIsometricCamera(
  camera: THREE.OrthographicCamera,
  width: number,
  height: number
) {
  const aspect = Math.max(0.35, width / Math.max(1, height));
  camera.position.copy(FIXED_TARGET).addScaledVector(FIXED_CAM_DIR, 24);
  camera.lookAt(FIXED_TARGET);
  camera.updateMatrixWorld(true);

  let maxAbsX = 0;
  let minY = Infinity;
  let maxY = -Infinity;

  for (const corner of ROOM_CORNERS) {
    _viewVec.copy(corner).applyMatrix4(camera.matrixWorldInverse);
    maxAbsX = Math.max(maxAbsX, Math.abs(_viewVec.x));
    minY = Math.min(minY, _viewVec.y);
    maxY = Math.max(maxY, _viewVec.y);
  }

  // Fit width to 94% of container and vertical span cleanly between top bar & bottom dock
  const halfWFromX = maxAbsX / 0.94;
  const halfHFromX = halfWFromX / aspect;
  const spanY = maxY - minY;
  const halfHFromY = spanY / 1.46;

  const halfH = Math.max(halfHFromX, halfHFromY);
  const halfW = halfH * aspect;

  // Center room slightly upward so bottom dock + BottomNav sit comfortably underneath
  const centerY = (minY + maxY) * 0.5 - halfH * 0.06;

  camera.left = -halfW;
  camera.right = halfW;
  camera.top = centerY + halfH;
  camera.bottom = centerY - halfH;
  camera.updateProjectionMatrix();
}

function detectSoftwareGl(): boolean {
  try {
    const canvas = document.createElement('canvas');
    const gl = canvas.getContext('webgl2') || canvas.getContext('webgl');
    if (!gl) return true;
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
    const gpu = String(gl.getParameter(param) || '');
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    return /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
  } catch {
    return true;
  }
}

export const BaseDiorama3D: React.FC<BaseDiorama3DProps> = ({
  isNight,
  highAnim,
  souvenirCount,
  completedCount,
  fireLevel,
  journalCount,
  photoCount,
  encounterCount,
  unlockedPropKeys,
  showLabels,
  onSelectObject,
}) => {
  const mountRef = useRef<HTMLDivElement | null>(null);
  const labelElsRef = useRef<Record<BaseObjectId, HTMLButtonElement | null>>({
    desk: null,
    cabinet: null,
    photos: null,
    sofa: null,
    fireplace: null,
    maptable: null,
    postcardrack: null,
  });
  const propKeysSignature = unlockedPropKeys.join(',');

  const onSelectRef = useRef(onSelectObject);
  onSelectRef.current = onSelectObject;
  const highAnimRef = useRef(highAnim);
  highAnimRef.current = highAnim;

  const [hoveredId, setHoveredId] = useState<BaseObjectId | null>(null);
  const hoveredIdRef = useRef<BaseObjectId | null>(null);
  const [contextLost, setContextLost] = useState(false);

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    const isSoftwareGl = detectSoftwareGl();
    const prefersReducedMotion =
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    let width = container.clientWidth || 390;
    let height = container.clientHeight || 720;

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({
        antialias: !isSoftwareGl,
        powerPreference: 'high-performance',
        alpha: false,
      });
    } catch {
      setContextLost(true);
      return;
    }

    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = isNight ? 1.02 : 1.08;
    renderer.setPixelRatio(isSoftwareGl ? 1 : Math.min(window.devicePixelRatio, 2));
    renderer.setSize(width, height);
    renderer.shadowMap.enabled = !isSoftwareGl;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    container.appendChild(renderer.domElement);

    const handleContextLost = (e: Event) => {
      e.preventDefault();
      setContextLost(true);
    };
    const handleContextRestored = () => {
      setContextLost(false);
    };
    renderer.domElement.addEventListener('webglcontextlost', handleContextLost);
    renderer.domElement.addEventListener('webglcontextrestored', handleContextRestored);

    const scene = new THREE.Scene();
    const bgHex = isNight ? 0x131722 : 0xf2ece0;
    scene.background = new THREE.Color(bgHex);
    scene.fog = new THREE.FogExp2(bgHex, 0.007);

    const pmremGenerator = new THREE.PMREMGenerator(renderer);
    const roomEnv = new RoomEnvironment();
    const envTarget = pmremGenerator.fromScene(roomEnv, 0.04);
    scene.environment = envTarget.texture;
    roomEnv.dispose();
    pmremGenerator.dispose();

    // Fixed Symmetric 2.5D Isometric Corner Camera (image_a089396a.png perspective)
    const camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0.1, 80);
    fitFixedIsometricCamera(camera, width, height);

    // Real-time Day vs Night Lighting
    const hemi = new THREE.HemisphereLight(
      isNight ? 0x8ea7db : 0xfffaf0,
      isNight ? 0x2f251b : 0xd4be9b,
      isNight ? 0.68 : 1.24
    );
    scene.add(hemi);

    const keyLight = new THREE.DirectionalLight(
      isNight ? 0x9bb5eb : 0xfff1d0,
      isNight ? 0.72 : 1.95
    );
    keyLight.position.set(11, 16, -6);
    keyLight.castShadow = !isSoftwareGl;
    keyLight.shadow.mapSize.set(1024, 1024);
    keyLight.shadow.camera.near = 1;
    keyLight.shadow.camera.far = 40;
    const d = 8.5;
    keyLight.shadow.camera.left = -d;
    keyLight.shadow.camera.right = d;
    keyLight.shadow.camera.top = d;
    keyLight.shadow.camera.bottom = -d;
    keyLight.shadow.bias = -0.0005;
    keyLight.shadow.normalBias = 0.02;
    scene.add(keyLight);

    const rimLight = new THREE.DirectionalLight(isNight ? 0x5c6e99 : 0xffe6bd, 0.45);
    rimLight.position.set(-9, 8, 9);
    scene.add(rimLight);

    // Build Spacious Isometric Room
    const maxAnisotropy = renderer.capabilities.getMaxAnisotropy();
    const { root, targets, animated, disposables } = buildBaseDiorama({
      isNight,
      souvenirCount,
      completedCount,
      fireLevel,
      encounterCount,
      unlockedPropKeys,
      maxAnisotropy,
    });
    scene.add(root);

    if (!isSoftwareGl) {
      renderer.compile(scene, camera);
    }

    // Crisp Fixed-Camera Raycasting
    const raycaster = new THREE.Raycaster();
    const pointer = new THREE.Vector2();
    const allHitMeshes = targets.flatMap((t) => t.hitMeshes);
    let pointerDownPos: { x: number; y: number } | null = null;
    let lastMoveCheck = 0;

    const updatePointer = (clientX: number, clientY: number) => {
      const rect = renderer.domElement.getBoundingClientRect();
      pointer.x = ((clientX - rect.left) / rect.width) * 2 - 1;
      pointer.y = -((clientY - rect.top) / rect.height) * 2 + 1;
    };

    const pickObject = (): BaseObjectId | null => {
      raycaster.setFromCamera(pointer, camera);
      const hits = raycaster.intersectObjects(allHitMeshes, true);
      for (const hit of hits) {
        const id = hit.object.userData.interactId as BaseObjectId | undefined;
        if (id) return id;
      }
      return null;
    };

    const onPointerDown = (e: PointerEvent) => {
      pointerDownPos = { x: e.clientX, y: e.clientY };
    };

    const onPointerUp = (e: PointerEvent) => {
      if (!pointerDownPos) return;
      const dist = Math.hypot(e.clientX - pointerDownPos.x, e.clientY - pointerDownPos.y);
      pointerDownPos = null;
      if (dist > 14) return;
      updatePointer(e.clientX, e.clientY);
      const picked = pickObject();
      if (picked) {
        onSelectRef.current(picked);
      }
    };

    const onPointerMove = (e: PointerEvent) => {
      const now = performance.now();
      if (now - lastMoveCheck < 45) return;
      lastMoveCheck = now;
      updatePointer(e.clientX, e.clientY);
      const hitId = pickObject();
      if (hitId !== hoveredIdRef.current) {
        hoveredIdRef.current = hitId;
        setHoveredId(hitId);
        renderer.domElement.style.cursor = hitId ? 'pointer' : 'default';
      }
    };

    renderer.domElement.addEventListener('pointerdown', onPointerDown);
    renderer.domElement.addEventListener('pointerup', onPointerUp);
    renderer.domElement.addEventListener('pointermove', onPointerMove);

    const updateSize = () => {
      width = container.clientWidth || 390;
      height = container.clientHeight || 720;
      fitFixedIsometricCamera(camera, width, height);
      renderer.setSize(width, height);
    };
    const ro = new ResizeObserver(updateSize);
    ro.observe(container);

    const clock = new THREE.Clock();
    let frameId = 0;
    let disposed = false;

    const projectLabels = () => {
      for (const target of targets) {
        const el = labelElsRef.current[target.id];
        if (!el) continue;
        _projVec.copy(target.labelAnchor).project(camera);
        const x = ((_projVec.x + 1) / 2) * width;
        const y = ((-_projVec.y + 1) / 2) * height;
        el.style.transform = `translate3d(${x.toFixed(1)}px, ${y.toFixed(1)}px, 0) translate(-50%, -50%)`;
      }
    };

    function afterDraw(cb: () => void) {
      const gl = renderer.getContext() as WebGL2RenderingContext;
      if (typeof gl.fenceSync !== 'function') {
        frameId = window.setTimeout(cb, 80);
        return;
      }
      const sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
      gl.flush();
      const poll = () => {
        if (disposed) return;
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

    const animateAnimatedParts = (anim: AnimatedParts, elapsed: number, delta: number) => {
      const shouldAnimate = highAnimRef.current && !prefersReducedMotion;
      if (shouldAnimate) {
        anim.flames.forEach((flame, idx) => {
          const s = 1 + Math.sin(elapsed * (5.2 + idx * 1.9)) * 0.08;
          flame.scale.set(1 - (s - 1) * 0.4, s, 1 - (s - 1) * 0.4);
        });
        anim.fireLight.intensity =
          (isNight ? 3.8 : 1.15) + Math.sin(elapsed * 6.4) * (isNight ? 0.35 : 0.12);

        anim.character.position.y = 0.06 + Math.sin(elapsed * 2.1) * 0.02;
        anim.character.rotation.y = 0.48 + Math.sin(elapsed * 0.85) * 0.08;

        anim.clouds.forEach((cloud, idx) => {
          cloud.position.x = (idx === 0 ? -1.75 : -0.45) + Math.sin(elapsed * 0.25 + idx) * 0.22;
        });

        anim.stars.forEach((star, idx) => {
          const twinkle = 0.8 + Math.sin(elapsed * 2.4 + idx * 1.5) * 0.28;
          star.scale.setScalar(twinkle);
        });
      }

      for (const target of targets) {
        const goalY = hoveredIdRef.current === target.id ? target.baseY + 0.12 : target.baseY;
        target.group.position.y = THREE.MathUtils.damp(
          target.group.position.y,
          goalY,
          12,
          Math.max(delta, 0.016)
        );
      }
    };

    const tick = () => {
      if (disposed) return;
      const delta = clock.getDelta();
      const elapsed = clock.getElapsedTime();
      animateAnimatedParts(animated, elapsed, delta);
      renderer.render(scene, camera);
      projectLabels();

      if (isSoftwareGl) {
        afterDraw(tick);
      } else {
        frameId = requestAnimationFrame(tick);
      }
    };

    tick();

    return () => {
      disposed = true;
      cancelAnimationFrame(frameId);
      clearTimeout(frameId);
      ro.disconnect();
      renderer.domElement.removeEventListener('pointerdown', onPointerDown);
      renderer.domElement.removeEventListener('pointerup', onPointerUp);
      renderer.domElement.removeEventListener('pointermove', onPointerMove);
      renderer.domElement.removeEventListener('webglcontextlost', handleContextLost);
      renderer.domElement.removeEventListener('webglcontextrestored', handleContextRestored);

      envTarget.dispose();
      disposables.forEach((d) => d.dispose());
      scene.traverse((obj) => {
        if (obj instanceof THREE.Mesh) {
          obj.geometry.dispose();
          if (Array.isArray(obj.material)) {
            obj.material.forEach((m) => m.dispose());
          } else {
            obj.material.dispose();
          }
        }
      });
      renderer.dispose();
      if (renderer.domElement.parentNode === container) {
        container.removeChild(renderer.domElement);
      }
    };
  }, [isNight, souvenirCount, completedCount, fireLevel, encounterCount, propKeysSignature]);

  const getBadgeText = (id: BaseObjectId): string | null => {
    const key = OBJECT_LABELS[id].badgeKey;
    if (key === 'journal') return `${journalCount}`;
    if (key === 'souvenir') return `${souvenirCount}`;
    if (key === 'photo') return `${photoCount}`;
    if (key === 'footprint') return `${completedCount}`;
    if (key === 'encounter') return `${encounterCount}`;
    return null;
  };

  return (
    <div
      className={`relative w-full h-full overflow-hidden select-none ${
        isNight ? 'bg-[#131722]' : 'bg-[#f2ece0]'
      }`}
    >
      <div ref={mountRef} className="w-full h-full" />

      {!contextLost && showLabels && (
        <div className="pointer-events-none absolute inset-0 z-10 overflow-hidden">
          {ALL_IDS.map((id) => {
            const meta = OBJECT_LABELS[id];
            const badge = getBadgeText(id);
            const isHovered = hoveredId === id;
            return (
              <button
                key={id}
                ref={(el) => {
                  labelElsRef.current[id] = el;
                }}
                type="button"
                onClick={() => onSelectObject(id)}
                style={{ left: 0, top: 0 }}
                className={`pointer-events-auto absolute flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl border text-[11px] font-medium whitespace-nowrap shadow-md transition-colors duration-150 min-h-[34px] ${
                  isHovered
                    ? isNight
                      ? 'bg-[#f5f5f3] text-[#111112] border-[#f5f5f3]'
                      : 'bg-[#181715] text-[#f8f6f0] border-[#181715]'
                    : isNight
                    ? 'bg-[#181c28]/92 text-[#f5f5f3] border-white/15 hover:bg-[#232838]'
                    : 'bg-[#fcfaf5]/94 text-[#23211e] border-[#23211e]/15 hover:bg-white'
                }`}
              >
                <span>{meta.title}</span>
                {badge !== null && (
                  <span className="font-mono-tabular opacity-70">{badge}</span>
                )}
              </button>
            );
          })}
        </div>
      )}

      {contextLost && (
        <div className="absolute inset-0 z-20 flex flex-col items-center justify-center p-6 text-center space-y-4">
          <p className="font-serif-editorial text-lg font-semibold">基地场景暂停渲染</p>
          <p className="text-xs text-[var(--ink-muted)] max-w-[26ch]">
            当前设备暂未恢复 WebGL 上下文，你仍可通过下方物件快捷按钮访问日记、收集品与影集。
          </p>
        </div>
      )}
    </div>
  );
};
