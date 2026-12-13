/// 生成手账时使用的本地化文案。
///
/// 领域层不依赖 Flutter/ARB：UI 边界根据当前语言构造本对象，测试可传入固定
/// 文案。所有自动生成内容在生成后仍会完整写入 [TripData] 快照，之后切换语言
/// 不会改写已保存的页面。
class JournalGenerationCopy {
  const JournalGenerationCopy({
    required this.highlightsTitle,
    required this.pendingDate,
    required this.hike,
    required this.slowNote,
    required this.weatherSlowNote,
    required this.routeDistance,
    required this.bestSeason,
    required this.totalDistance,
    required this.viaMilestones,
    required this.milestoneSeparator,
    required this.difficultyCaption,
    required this.fallbackQuote,
    required this.fieldAtlasDayLabel,
    required this.nightEditionKicker,
    required this.travelEssayKicker,
    required this.timelineDayLabel,
  });

  final String highlightsTitle;
  final String pendingDate;
  final String hike;
  final String slowNote;
  final String Function(String weather) weatherSlowNote;

  /// 例：`13.5 公里 · 1800 米爬升`。
  final String Function(String km, int elevation) routeDistance;
  final String Function(String season) bestSeason;
  final String Function(String km, int elevation) totalDistance;
  final String Function(String milestones) viaMilestones;
  final String milestoneSeparator;
  final String Function(int difficulty, String km, int elevation)
  difficultyCaption;
  final String Function(int days, String theme) fallbackQuote;
  final String Function(String distance) fieldAtlasDayLabel;
  final String nightEditionKicker;
  final String travelEssayKicker;
  final String Function(String dayNumber, String dateLabel) timelineDayLabel;
}
