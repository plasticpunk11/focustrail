import type { AchievementDef } from '../types/focustrail';

export const ACHIEVEMENTS: AchievementDef[] = [
  {
    id: 'ach-first-step',
    category: 'milestone',
    title: '踏上山路',
    description: '完成首次专注并记录前行里程',
    target: 1,
    unit: '次专注',
  },
  {
    id: 'ach-first-finish',
    category: 'route',
    title: '初次抵达',
    description: '完整走完第 1 条真实徒步路线',
    target: 1,
    unit: '条路线',
  },
  {
    id: 'ach-three-peaks',
    category: 'route',
    title: '山脊漫游者',
    description: '累计走完 3 条不同的徒步路线',
    target: 3,
    unit: '条路线',
  },
  {
    id: 'ach-ten-hours',
    category: 'cumulative',
    title: '十小时长路',
    description: '累计有效专注时长达到 10 小时',
    target: 10,
    unit: '小时',
  },
  {
    id: 'ach-hundred-km',
    category: 'cumulative',
    title: '百公里丈量',
    description: '累计以专注丈量世界超过 100 公里',
    target: 100,
    unit: 'km',
  },
  {
    id: 'ach-zero-distract',
    category: 'milestone',
    title: '止水心境',
    description: '累计完成 5 次零分心的专注旅程',
    target: 5,
    unit: '次零分心',
  },
];
