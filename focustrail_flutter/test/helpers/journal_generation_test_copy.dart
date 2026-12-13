import 'package:focustrail_flutter/domain/services/journal_generation_copy.dart';

/// 与 zh ARB 一致的固定生成文案，供纯算法/画布测试断言。
const JournalGenerationCopy journalTestCopy = JournalGenerationCopy(
  highlightsTitle: '看点',
  pendingDate: '待出发',
  hike: '徒步',
  slowNote: '注意补给，慢慢走~',
  weatherSlowNote: _weatherSlowNote,
  routeDistance: _routeDistance,
  bestSeason: _bestSeason,
  totalDistance: _totalDistance,
  viaMilestones: _viaMilestones,
  milestoneSeparator: '、',
  difficultyCaption: _difficultyCaption,
  fallbackQuote: _fallbackQuote,
  fieldAtlasDayLabel: _fieldAtlasDay,
  nightEditionKicker: 'NIGHT EDITION · 夜间特刊',
  travelEssayKicker: 'TRAVEL ESSAY · 旅途随笔',
  timelineDayLabel: _timelineDay,
);

String _weatherSlowNote(String weather) => '$weather，慢慢走~';
String _routeDistance(String km, int elevation) => '$km 公里 · $elevation 米爬升';
String _bestSeason(String season) => '最佳季节：$season';
String _totalDistance(String km, int elevation) =>
    '全程 $km 公里，累计爬升 $elevation 米';
String _viaMilestones(String milestones) => '途经$milestones';
String _difficultyCaption(int difficulty, String km, int elevation) =>
    '难度 $difficulty/5 · $km 公里 · 爬升 $elevation 米。';
String _fallbackQuote(int days, String theme) => '$days 天 · $theme，值得慢慢走。';
String _fieldAtlasDay(String distance) => '行迹路线 · $distance';
String _timelineDay(String day, String date) => '第 $day 天 · $date';
