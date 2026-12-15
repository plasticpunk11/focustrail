import type { Landmark, Route } from './types';
import { emptyMix, type TerrainPreset } from './focus-protocol';

function mix(partial: Partial<Record<string, number>>) {
  const base = emptyMix();
  for (const key of Object.keys(partial)) {
    base[key as keyof typeof base] = Math.min(1, Math.max(0, partial[key] ?? 0));
  }
  return base;
}

export function buildTerrainPresets(
  route: Route,
  landmarks: Landmark[],
): TerrainPreset[] {
  const eles = route.coordinates.map((c) => c.ele ?? 0).filter((e) => e > 0);
  const avgEle = eles.length ? eles.reduce((a, b) => a + b, 0) / eles.length : 0;
  const maxEle = eles.length ? Math.max(...eles) : 0;
  const themes = (route.themes || []).join(' ');
  const hasWater =
    /湖|溪|河|瀑|泉/.test(themes) || landmarks.some((l) => l.kind === 'water');
  const hasCamp =
    /营|露营|木屋/.test(themes) || landmarks.some((l) => l.kind === 'camp');
  const hasSnow = /雪|冰川|雪山/.test(themes) || maxEle >= 3500;
  const hasForest = /森林|林|草甸|杜鹃/.test(themes) || avgEle < 2500;

  const main: TerrainPreset = hasSnow
    ? {
        id: 'ridge',
        label: '高山风雪',
        subtitle: '风雪 · 山风 · 脚步',
        mix: mix({ wind: 0.55, snowwind: 0.6, footsteps: 0.3 }),
      }
    : {
        id: 'ridgewind',
        label: '山脊长风',
        subtitle: '山风 · 林叶 · 脚步',
        mix: mix({ wind: 0.5, leaves: 0.35, footsteps: 0.35 }),
      };

  const presets: TerrainPreset[] = [main];

  if (hasWater) {
    presets.push({
      id: 'valley',
      label: '森林溪谷',
      subtitle: '溪流 · 鸟鸣 · 林叶',
      mix: mix({ stream: 0.6, leaves: 0.45, birds: 0.3, wind: 0.15 }),
    });
  }

  if (hasCamp) {
    presets.push({
      id: 'camp',
      label: '营地夜晚',
      subtitle: '营火 · 夜虫 · 山风',
      mix: mix({ campfire: 0.75, crickets: 0.4, wind: 0.2 }),
    });
  }

  if (!hasWater && !hasCamp) {
    presets.push({
      id: 'forest',
      label: '林间清晨',
      subtitle: '鸟鸣 · 林叶 · 山风',
      mix: mix({ birds: 0.35, leaves: 0.5, wind: 0.2 }),
    });
  }

  return presets;
}