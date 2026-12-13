import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 成就文案映射集中在 UI 边界，domain 只保留稳定 ID。
extension JournalAchievementL10n on JournalAchievementDefinition {
  String title(AppLocalizations l10n) => switch (id) {
    'ach-first-step' => l10n.journalAchFirstStepTitle,
    'ach-ten-hours' => l10n.journalAchTenHoursTitle,
    'ach-zero-distract' => l10n.journalAchZeroDistractTitle,
    'ach-fifty-minutes' => l10n.journalAchFiftyMinutesTitle,
    'ach-ninety-zen' => l10n.journalAchNinetyZenTitle,
    'ach-day-four-hours' => l10n.journalAchDayFourHoursTitle,
    'ach-fifty-sessions' => l10n.journalAchFiftySessionsTitle,
    'ach-three-day-streak' => l10n.journalAchThreeDayStreakTitle,
    'ach-seven-day-streak' => l10n.journalAchSevenDayStreakTitle,
    'ach-five-days-week' => l10n.journalAchFiveDaysWeekTitle,
    'ach-dawn-focus' => l10n.journalAchDawnFocusTitle,
    'ach-night-focus' => l10n.journalAchNightFocusTitle,
    'ach-first-finish' => l10n.journalAchFirstFinishTitle,
    'ach-three-peaks' => l10n.journalAchThreePeaksTitle,
    'ach-hundred-km' => l10n.journalAchHundredKmTitle,
    'ach-route-revisit' => l10n.journalAchRouteRevisitTitle,
    'ach-route-single-run' => l10n.journalAchRouteSingleRunTitle,
    'ach-five-routes' => l10n.journalAchFiveRoutesTitle,
    'ach-thousand-km' => l10n.journalAchThousandKmTitle,
    'ach-ten-encounters' => l10n.journalAchTenStrokesTitle,
    'ach-five-souvenirs' => l10n.journalAchThreeExportsTitle,
    'ach-first-journal' => l10n.journalAchFirstJournalTitle,
    'ach-ten-journals' => l10n.journalAchTenJournalsTitle,
    'ach-ten-photos' => l10n.journalAchTenPhotosTitle,
    _ => code,
  };

  String description(AppLocalizations l10n) => switch (id) {
    'ach-first-step' => l10n.journalAchFirstStepDesc,
    'ach-ten-hours' => l10n.journalAchTenHoursDesc,
    'ach-zero-distract' => l10n.journalAchZeroDistractDesc,
    'ach-fifty-minutes' => l10n.journalAchFiftyMinutesDesc,
    'ach-ninety-zen' => l10n.journalAchNinetyZenDesc,
    'ach-day-four-hours' => l10n.journalAchDayFourHoursDesc,
    'ach-fifty-sessions' => l10n.journalAchFiftySessionsDesc,
    'ach-three-day-streak' => l10n.journalAchThreeDayStreakDesc,
    'ach-seven-day-streak' => l10n.journalAchSevenDayStreakDesc,
    'ach-five-days-week' => l10n.journalAchFiveDaysWeekDesc,
    'ach-dawn-focus' => l10n.journalAchDawnFocusDesc,
    'ach-night-focus' => l10n.journalAchNightFocusDesc,
    'ach-first-finish' => l10n.journalAchFirstFinishDesc,
    'ach-three-peaks' => l10n.journalAchThreePeaksDesc,
    'ach-hundred-km' => l10n.journalAchHundredKmDesc,
    'ach-route-revisit' => l10n.journalAchRouteRevisitDesc,
    'ach-route-single-run' => l10n.journalAchRouteSingleRunDesc,
    'ach-five-routes' => l10n.journalAchFiveRoutesDesc,
    'ach-thousand-km' => l10n.journalAchThousandKmDesc,
    'ach-ten-encounters' => l10n.journalAchTenStrokesDesc,
    'ach-five-souvenirs' => l10n.journalAchThreeExportsDesc,
    'ach-first-journal' => l10n.journalAchFirstJournalDesc,
    'ach-ten-journals' => l10n.journalAchTenJournalsDesc,
    'ach-ten-photos' => l10n.journalAchTenPhotosDesc,
    _ => '',
  };
}

String journalAchievementDomainLabel(
  AppLocalizations l10n,
  JournalAchievementDomain domain,
) => switch (domain) {
  JournalAchievementDomain.focus => l10n.journalAchDomainFocus,
  JournalAchievementDomain.rhythm => l10n.journalAchDomainRhythm,
  JournalAchievementDomain.route => l10n.journalAchDomainRoute,
  JournalAchievementDomain.collection => l10n.journalAchDomainCollection,
};

String journalTravelerRankTitle(AppLocalizations l10n, String key) =>
    switch (key) {
      'journalTravelerRankTrail01' => l10n.journalTravelerRankTrail01,
      'journalTravelerRankVoyager06' => l10n.journalTravelerRankVoyager06,
      'journalTravelerRankRanger12' => l10n.journalTravelerRankRanger12,
      _ => l10n.journalTravelerRankSummit24,
    };
