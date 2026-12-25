import '../../../../domain/models/journal_models.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_studio_state.dart';

/// 成就手帐文案集中在 UI 边界映射；domain 层不持有任何用户可见文案。
String journalPassportRhythmLabel(
  AppLocalizations l10n,
  JournalAchievementRhythm rhythm,
) => switch (rhythm) {
  JournalAchievementRhythm.firstDay => l10n.journalPassportRhythmFirstDay,
  JournalAchievementRhythm.firstWeek => l10n.journalPassportRhythmFirstWeek,
  JournalAchievementRhythm.firstMonth => l10n.journalPassportRhythmFirstMonth,
  JournalAchievementRhythm.midTerm => l10n.journalPassportRhythmMidTerm,
  JournalAchievementRhythm.longTerm => l10n.journalPassportRhythmLongTerm,
};

String journalPassportUnitLabel(
  AppLocalizations l10n,
  JournalAchievementUnit unit,
) => switch (unit) {
  JournalAchievementUnit.sessions => l10n.journalPassportUnitSessions,
  JournalAchievementUnit.minutes => l10n.journalPassportUnitMinutes,
  JournalAchievementUnit.zeroDistractSessions =>
    l10n.journalPassportUnitZeroDistractSessions,
  JournalAchievementUnit.days => l10n.journalPassportUnitDays,
  JournalAchievementUnit.dawnSessions => l10n.journalPassportUnitDawnSessions,
  JournalAchievementUnit.nightSessions => l10n.journalPassportUnitNightSessions,
  JournalAchievementUnit.routes => l10n.journalPassportUnitRoutes,
  JournalAchievementUnit.kilometers => l10n.journalPassportUnitKilometers,
  JournalAchievementUnit.revisits => l10n.journalPassportUnitRevisits,
  JournalAchievementUnit.routeRuns => l10n.journalPassportUnitRouteRuns,
  JournalAchievementUnit.strokes => l10n.journalPassportUnitStrokes,
  JournalAchievementUnit.exports => l10n.journalPassportUnitExports,
  JournalAchievementUnit.journalPages => l10n.journalPassportUnitJournalPages,
  JournalAchievementUnit.photos => l10n.journalPassportUnitPhotos,
};

/// 奖励样品文案：label 用于标题，desc 用于说明。
({String label, String desc})? journalPassportRewardCopy(
  AppLocalizations l10n,
  String? rewardId,
) => switch (rewardId) {
  'st-daisy' => (
    label: l10n.journalPassportRewardDaisyLabel,
    desc: l10n.journalPassportRewardDaisyDesc,
  ),
  'st-boarding-pass' => (
    label: l10n.journalPassportRewardBoardingPassLabel,
    desc: l10n.journalPassportRewardBoardingPassDesc,
  ),
  'st-star-orbit' => (
    label: l10n.journalPassportRewardStarOrbitLabel,
    desc: l10n.journalPassportRewardStarOrbitDesc,
  ),
  'st-post-pigeon' => (
    label: l10n.journalPassportRewardPostPigeonLabel,
    desc: l10n.journalPassportRewardPostPigeonDesc,
  ),
  'st-wax-seal' => (
    label: l10n.journalPassportRewardWaxSealLabel,
    desc: l10n.journalPassportRewardWaxSealDesc,
  ),
  'cyanotype-star' => (
    label: l10n.journalPassportRewardCyanotypeLabel,
    desc: l10n.journalPassportRewardCyanotypeDesc,
  ),
  'parchment-map' => (
    label: l10n.journalPassportRewardParchmentLabel,
    desc: l10n.journalPassportRewardParchmentDesc,
  ),
  'sakura-letter' => (
    label: l10n.journalPassportRewardSakuraLabel,
    desc: l10n.journalPassportRewardSakuraDesc,
  ),
  _ => null,
};

/// 奖励 → 创作台定位目标；与旧 `_rewardTarget` 映射保持一致。
JournalRewardTarget? journalPassportRewardTarget(
  JournalAchievementDefinition definition,
) {
  final String? id = definition.rewardId;
  if (id == null) return null;
  if (definition.rewardType == JournalAchievementRewardType.paper) {
    final JournalPaperStyle? paper = JournalPaperStyle.values
        .where((JournalPaperStyle p) => p.wire == id)
        .firstOrNull;
    return paper == null ? null : JournalRewardTarget.paper(paper);
  }
  if (definition.rewardType == JournalAchievementRewardType.sticker) {
    const Map<String, JournalDoodleKind> stickerToDoodle =
        <String, JournalDoodleKind>{
          'st-daisy': JournalDoodleKind.daisy,
          'st-boarding-pass': JournalDoodleKind.boardingPass,
          'st-star-orbit': JournalDoodleKind.starOrbit,
          'st-post-pigeon': JournalDoodleKind.postPigeon,
          'st-wax-seal': JournalDoodleKind.waxSeal,
        };
    final JournalDoodleKind? doodle = stickerToDoodle[id];
    return doodle == null ? null : JournalRewardTarget.doodle(doodle);
  }
  return null;
}

/// 整数不带小数，其余保留 1 位。
String journalPassportNumber(num value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);

/// `YYYY-MM-DD`（本地时区）。
String journalPassportDate(DateTime date) {
  final DateTime local = date.toLocal();
  final String month = local.month.toString().padLeft(2, '0');
  final String day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}
