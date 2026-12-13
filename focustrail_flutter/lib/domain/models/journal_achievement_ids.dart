/// 旅记护照的 24 个稳定成就 ID。领取记录只接受此集合中的值。
const List<String> kJournalAchievementIds = <String>[
  'ach-first-step',
  'ach-ten-hours',
  'ach-zero-distract',
  'ach-fifty-minutes',
  'ach-ninety-zen',
  'ach-day-four-hours',
  'ach-fifty-sessions',
  'ach-three-day-streak',
  'ach-seven-day-streak',
  'ach-five-days-week',
  'ach-dawn-focus',
  'ach-night-focus',
  'ach-first-finish',
  'ach-three-peaks',
  'ach-hundred-km',
  'ach-route-revisit',
  'ach-route-single-run',
  'ach-five-routes',
  'ach-thousand-km',
  'ach-ten-encounters',
  'ach-five-souvenirs',
  'ach-first-journal',
  'ach-ten-journals',
  'ach-ten-photos',
];

const Set<String> kJournalAchievementIdSet = <String>{
  ...kJournalAchievementIds,
};

/// NO.20/NO.21 的语义已改为创作行为，但保留稳定 ID，避免已产生的领取记录失效。
const String kJournalStrokesAchievementId = 'ach-ten-encounters';
const String kJournalExportsAchievementId = 'ach-five-souvenirs';
