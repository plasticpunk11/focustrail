// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FocusTrail';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonPleaseSelect => 'Select';

  @override
  String get commonOptions => 'Options';

  @override
  String commonDangerousAction(String label) {
    return '$label (destructive action)';
  }

  @override
  String get tabHome => 'Journey';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get tabCabin => 'Base';

  @override
  String get tabArchive => 'Footprints';

  @override
  String get focusDefaultTagName => 'Focus';

  @override
  String get notificationFocusTargetTitle =>
      'FocusTrail · Focus target reached';

  @override
  String notificationFocusTargetBody(int minutes) {
    return 'You completed $minutes minutes of focus. Tap to wrap up or keep going.';
  }

  @override
  String notificationPlanReminderTitle(String title) {
    return '🌿 Time to set off · $title';
  }

  @override
  String get notificationPlanReminderTitleUntitled => '🌿 Time to set off';

  @override
  String notificationPlanReminderBody(String title, int minutes) {
    return '$title · $minutes min, tap to start focusing.';
  }

  @override
  String notificationPlanReminderBodyUntitled(int minutes) {
    return '$minutes min, tap to start focusing.';
  }

  @override
  String get commonReset => 'Reset';

  @override
  String get commonAll => 'All';

  @override
  String get exploreLoadingRoutes => 'Loading routes…';

  @override
  String get exploreSearchHint => 'Search routes, mountains, or regions...';

  @override
  String get exploreClearSearch => 'Clear search';

  @override
  String exploreSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes found',
      one: '1 route found',
      zero: 'No routes found',
    );
    return '$_temp0';
  }

  @override
  String exploreSearchAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes in this area',
      one: '1 route in this area',
      zero: 'No routes in this area',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilter => 'Filters';

  @override
  String exploreFilterWithCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get exploreNoResults =>
      'No routes match. Try adjusting your filters or search.';

  @override
  String get exploreFilterTitle => 'Filters & legend';

  @override
  String get exploreRegion => 'Region';

  @override
  String get exploreRegionAll => 'All regions';

  @override
  String get exploreRegionChina => 'Within China';

  @override
  String get exploreRegionIntl => 'International';

  @override
  String get exploreDifficulty => 'Difficulty';

  @override
  String get exploreDifficultyEasy => 'Beginner 1–2★';

  @override
  String get exploreDifficultyMid => 'Intermediate 3★';

  @override
  String get exploreDifficultyHard => 'Challenging 4–5★';

  @override
  String get exploreAccess => 'Access';

  @override
  String get explorePriceFree => 'Free routes';

  @override
  String get explorePricePaid => 'Premium / Pro';

  @override
  String get exploreLegendCompleted => 'Completed route';

  @override
  String get exploreLegendPending => 'Route to explore';

  @override
  String get exploreLegendStartFinish => '▲ Start · ✓ Reached';

  @override
  String exploreViewRoutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View $count routes',
      one: 'View 1 route',
      zero: 'View routes',
    );
    return '$_temp0';
  }

  @override
  String exploreRouteNotFound(String routeId) {
    return 'Route not found: $routeId';
  }

  @override
  String exploreFocusPaceHint(int meters) {
    return 'Each focus minute covers $meters m · Split across sessions, progress saves automatically';
  }

  @override
  String exploreBestSeason(String season) {
    return 'Best season: $season';
  }

  @override
  String get exploreTrailPreview => 'Actual trail preview';

  @override
  String get exploreTapToLocate => 'Tap a node to locate';

  @override
  String exploreMilestonesCount(int count) {
    return 'Milestones ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return 'Cover photo: $credit';
  }

  @override
  String get exploreTotalFocus => 'Total focus';

  @override
  String get exploreRealDistance => 'Distance';

  @override
  String exploreDifficultySemantics(int difficulty) {
    return 'Difficulty $difficulty of 5';
  }

  @override
  String exploreDifficultyValue(String label) {
    return 'Difficulty · $label';
  }

  @override
  String get difficultyEasy1 => 'Relaxed';

  @override
  String get difficultyEasy2 => 'Beginner';

  @override
  String get difficultyModerate => 'Moderate';

  @override
  String get difficultyHard => 'Challenging';

  @override
  String get difficultyExtreme => 'Extreme';

  @override
  String get exploreLockedMapHint =>
      'Locked routes show only the start preview';

  @override
  String get exploreGoUnlock => 'Unlock';

  @override
  String get exploreMyProgress => 'My progress';

  @override
  String exploreHikeProgressSemantics(String percent) {
    return 'Hike progress $percent%';
  }

  @override
  String exploreRemainingDistance(String distance) {
    return '$distance remaining';
  }

  @override
  String exploreTotalDistance(String km) {
    return 'Total $km km';
  }

  @override
  String exploreSessionStats(String focus, int distractions, int abandons) {
    return 'Focus $focus · $distractions distractions · $abandons abandoned';
  }

  @override
  String get exploreMilestoneStart => 'Start';

  @override
  String get exploreMilestoneFinish => 'Finish';

  @override
  String get exploreMilestoneNext => 'Next stop';

  @override
  String exploreMilestoneSemantics(String name, String distance) {
    return '$name, $distance';
  }

  @override
  String explorePreTripNotice(String notice) {
    return 'Before you go: $notice';
  }

  @override
  String get exploreUnlockPro => 'Free with Pro';

  @override
  String exploreUnlockPrice(String price) {
    return 'Unlock this route ¥$price';
  }

  @override
  String get exploreHikeAgain => 'Hike again';

  @override
  String get exploreResumeFromCheckpoint => 'Resume from checkpoint';

  @override
  String get exploreStartFromHere => 'Start here';

  @override
  String get exploreUpgradePro => 'Upgrade to Pro';

  @override
  String get explorePauseLimitNotice =>
      'Free plan can park up to 3 journeys at a time. Finish or resume one, or upgrade to Pro for unlimited parking.';

  @override
  String get homeOpenSettings => 'Open settings';

  @override
  String get homeSeasonal => 'In season now';

  @override
  String get homeSwipeMore => 'Swipe ›';

  @override
  String get homeEditorsPicks => 'Editor’s picks · World routes';

  @override
  String get homeAllMore => 'All ›';

  @override
  String get homeByMood => 'Pick by mood';

  @override
  String get homeWorldRoutes => 'World routes · Take it slow';

  @override
  String get homeTotalMileage => 'Distance walked';

  @override
  String get homeFinishedJourneys => 'Journeys finished';

  @override
  String get homeExplorableRoutes => 'Routes to explore';

  @override
  String get homeJourneyCountUnit => '';

  @override
  String get homeRouteCountUnit => '';

  @override
  String homeDifficultyShort(int difficulty) {
    return 'Difficulty $difficulty';
  }

  @override
  String get homeGoalDone =>
      'Today’s goal is done. Everything from here is a bonus.';

  @override
  String homeGoalLeftLate(int minutes) {
    return '$minutes min to go. It’s late — tomorrow works too.';
  }

  @override
  String homeGoalLeftMorning(Object minutes) {
    return '$minutes min to go. A focused morning is a good time.';
  }

  @override
  String homeGoalLeftAfternoon(Object minutes) {
    return '$minutes min to go. Head out this afternoon if you can.';
  }

  @override
  String homeGoalLeftEvening(Object minutes) {
    return '$minutes min to go. Start whenever you’re free this evening.';
  }

  @override
  String get homeTodayFocus => 'Focus today';

  @override
  String homeStreakDays(int days) {
    return '$days-day streak';
  }

  @override
  String homeGoalMinutes(int goal) {
    return '/ $goal min';
  }

  @override
  String homeScheduleSummary(int count, int done) {
    return 'Today’s schedule · $count items · $done done';
  }

  @override
  String homeNextSchedule(String title, String time) {
    return 'Next · $title · $time';
  }

  @override
  String get homeDepart => 'Start';

  @override
  String get homeViewSchedule => 'View schedule ›';

  @override
  String homeCurrentTrek(String region) {
    return 'In progress · $region';
  }

  @override
  String get homeStartJourney => 'Begin a journey';

  @override
  String get homeStartJourneySubtitle => 'Pick a world route and set out now';

  @override
  String get homePartySemantics => 'Group trek, create a party';

  @override
  String get homePartyTitle => 'Trek together';

  @override
  String get homePartySubtitle => 'Bring friends along · Up to 4 people';

  @override
  String get homePartyCreate => 'Create';

  @override
  String homeRouteMeta(String km, int difficulty) {
    return '$km km · Difficulty $difficulty';
  }

  @override
  String get homeEditorsNote => '—— Editor’s note';

  @override
  String get homeOrphanSnapshotTitle => 'Unrecoverable unfinished session';

  @override
  String homeOrphanSnapshotBody(String routeId) {
    return 'This route is no longer in the catalog ($routeId); the session cannot be restored. You can clear it and continue.';
  }

  @override
  String get homeOrphanSnapshotDiscard => 'Clear record';

  @override
  String homePendingFocusDetected(String route) {
    return 'Unfinished focus session: $route';
  }

  @override
  String homePendingFocusMinutes(int minutes) {
    return '$minutes min recorded';
  }

  @override
  String get homeDiscard => 'Discard';

  @override
  String get homeDiscardPendingSemantics => 'Discard unfinished focus session';

  @override
  String get homeResumeTimer => 'Resume timer';

  @override
  String get homeDiscardPendingTitle => 'Discard unfinished session?';

  @override
  String homeDiscardPendingMessage(Object minutes) {
    return 'The $minutes minutes recorded will not count toward your journey.';
  }

  @override
  String get homeSeason1Kicker => 'In season · Early winter';

  @override
  String get homeSeason1Title => 'See the first snowline of winter';

  @override
  String get homeSeason1Desc =>
      'Cold air moves south and the snowline quietly descends.';

  @override
  String get homeSeason2Kicker => 'In season · Late autumn';

  @override
  String get homeSeason2Title => 'Find a red leaf in the hills';

  @override
  String get homeSeason2Desc =>
      'The forest is at its richest color of the year.';

  @override
  String get homeSeason3Kicker => 'In season · Spring';

  @override
  String get homeSeason3Title => 'Watch the meadows turn green';

  @override
  String get homeSeason3Desc =>
      'As the snow retreats, meadows and cloud seas wake one by one.';

  @override
  String get homeSeason4Kicker => 'In season · Summer';

  @override
  String get homeSeason4Title => 'Wait for sunrise at the crater';

  @override
  String get homeSeason4Desc =>
      'The mountain opens in July; climb before dawn.';

  @override
  String get homeMoodCloudSea => 'Above the clouds';

  @override
  String get homeMoodPilgrimage => 'Pilgrimage paths';

  @override
  String get homeMoodSnowline => 'Snowline challenge';

  @override
  String get homeMoodDayHike => 'A day in the hills';

  @override
  String get homeQuote1 =>
      'Walk to where the water ends, sit and watch the clouds rise.';

  @override
  String get homeQuote2 =>
      'Climb to the summit; see all mountains small below.';

  @override
  String get homeQuote3 => 'The road is long; I’ll search high and low.';

  @override
  String get homeQuote4 => 'The mountain is simply there.';

  @override
  String get homeQuote5 => 'A distant heart finds its own quiet place.';

  @override
  String get homeQuote6 => 'A straw cloak in the rain — a life at ease.';

  @override
  String get homeQuote7 =>
      'Picking chrysanthemums by the eastern fence, I gaze at the southern hills.';

  @override
  String get homeQuote8 => 'The green hills meet me with grace.';

  @override
  String get homeQuote9 =>
      'A journey of a thousand miles begins with a single step.';

  @override
  String get homeQuote10 => 'Without small steps, no thousand-mile journey.';

  @override
  String get homeQuote11 => 'Slow down, and the scenery appears.';

  @override
  String get homeQuote12 =>
      'If the mountain won’t come to me, I will go to the mountain.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle =>
      'Language used for the interface and content';

  @override
  String get settingsLanguageFollowSystemHint =>
      'Matched to your device language';

  @override
  String get settingsLanguageSystem => 'Follow system';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageZhHant => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageJa => '日本語';

  @override
  String get settingsDefaultNickname => 'Wayfarer';

  @override
  String get storyComingSoon => 'Story coming soon';

  @override
  String get storyComingSoonHint =>
      'Journal and photo writing for this trail is still in preparation. It will fill in automatically with a future update.';

  @override
  String focusSessionsToday(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions today',
      one: '1 session today',
      zero: 'No sessions today',
    );
    return '$_temp0';
  }

  @override
  String get commonDone => 'Done';

  @override
  String get commonNext => 'Next';

  @override
  String get commonPrevious => 'Back';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonShare => 'Share';

  @override
  String get commonExpand => 'Expand';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String commonElevationMeters(int meters) {
    return 'Elevation $meters m';
  }

  @override
  String get focusSessionTimerHintCountdown =>
      'Set a target duration; settlement starts automatically at the finish';

  @override
  String get focusSessionTimerHintCountup =>
      'No target. Flow freely and stop whenever you like';

  @override
  String get focusSessionTimerHintPomodoro =>
      'Move and rest in a steady rhythm, round after round';

  @override
  String get focusSessionCloseDeparture => 'Close departure setup';

  @override
  String get focusSessionReady => 'Ready for the trail';

  @override
  String get focusSessionTimerMode => 'Timer mode';

  @override
  String focusSessionDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusSessionPomoPerRound(int minutes) {
    return '$minutes min / round';
  }

  @override
  String get focusSessionTimerCountdown => 'Countdown';

  @override
  String get focusSessionTimerCountup => 'Count up';

  @override
  String get focusSessionTimerPomodoro => 'Pomodoro';

  @override
  String get focusSessionCountupDescription =>
      'Counts up from 00:00, up to 240 minutes per session. No countdown alarm to break your flow; tap “End focus” anytime to settle based on actual duration.';

  @override
  String get focusSessionTagsSection => 'Focus tag';

  @override
  String get focusSessionNewTag => 'New tag';

  @override
  String get focusSessionTagPlaceholder =>
      'Enter a tag name (e.g. thesis edits)';

  @override
  String get focusSessionDeveloperOptions => 'Developer options';

  @override
  String get focusSessionDistractionMonitor => 'Distraction detection';

  @override
  String focusSessionDistractionHint(int seconds) {
    return 'Leaving the app for over $seconds seconds gently pauses the timer';
  }

  @override
  String get focusSessionDistractionOffHint =>
      'Leave detection is off; the timer will not pause automatically';

  @override
  String focusSessionRouteMeta(String distance, int difficulty, int days) {
    return '$distance km · Difficulty $difficulty · $days days suggested';
  }

  @override
  String get focusSessionInviteTitle => 'Bring friends along';

  @override
  String get focusSessionInviteSubtitle =>
      'Pick a route and invite friends to trek together';

  @override
  String get focusSessionInvite => 'Invite';

  @override
  String focusSessionPomoFocus(int minutes) {
    return 'Move $minutes min';
  }

  @override
  String focusSessionPomoBreak(int minutes) {
    return 'Rest $minutes min';
  }

  @override
  String focusSessionPomoRounds(int count) {
    return '× $count rounds';
  }

  @override
  String focusSessionPomoLongBreak(int minutes) {
    return 'Long rest $minutes min';
  }

  @override
  String get focusSessionPomoExplanation =>
      'After each moving round, the timer pauses during rest and no distance is earned.';

  @override
  String focusSessionTagSelected(String name) {
    return '$name, selected';
  }

  @override
  String focusSessionMoreTags(int count) {
    return 'More +$count';
  }

  @override
  String get focusSessionHoursMinutes => 'hours:minutes';

  @override
  String get focusSessionDemoSpeedTitle => 'Demo movement speed';

  @override
  String get focusSessionDemoSpeedDescription =>
      'At 60×, 1 second equals 1 minute, so you can quickly try milestone encounters';

  @override
  String get focusSessionDepart => 'Start';

  @override
  String get focusSessionSoundWind => 'Wind';

  @override
  String get focusSessionSoundStream => 'Stream';

  @override
  String get focusSessionSoundCampfire => 'Campfire';

  @override
  String get focusSessionSoundRain => 'Rain';

  @override
  String get focusSessionSoundBirds => 'Birds';

  @override
  String get focusSessionSoundFootsteps => 'Footsteps';

  @override
  String get focusSessionSoundLeaves => 'Leaves';

  @override
  String get focusSessionSoundSnowWind => 'Snow wind';

  @override
  String get focusSessionSoundCrickets => 'Crickets';

  @override
  String get focusSessionRouteMissing => 'This route is unavailable';

  @override
  String focusSessionMomentSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count journal notes · $count photos',
      one: '1 journal note · 1 photo',
    );
    return '$_temp0';
  }

  @override
  String focusSessionMomentAfterSession(String summary) {
    return '$summary · view after finishing';
  }

  @override
  String get focusSessionOvertime => 'In the flow, overtime';

  @override
  String focusSessionTargetMode(int minutes) {
    return 'Target $minutes min';
  }

  @override
  String get focusSessionCountupMode => 'Free count-up';

  @override
  String focusSessionPomodoroRound(int round, int cycles, String phase) {
    return 'Round $round/$cycles · $phase';
  }

  @override
  String get focusSessionPhaseFocus => 'Move';

  @override
  String get focusSessionPhaseShortBreak => 'Rest';

  @override
  String get focusSessionPhaseLongBreak => 'Long rest';

  @override
  String get focusSessionSprintFinish => 'Final push';

  @override
  String focusSessionNextStop(String name) {
    return 'Next: $name';
  }

  @override
  String focusSessionPartyTag(String tag) {
    return '$tag · together';
  }

  @override
  String get focusSessionSelf => 'Me';

  @override
  String get focusSessionTeammateFallback => 'Teammate';

  @override
  String get focusSessionMixer => 'Ambient sound mixer';

  @override
  String get focusSessionMoreOptions => 'More options';

  @override
  String focusSessionSpeedSemantics(int multiplier) {
    return 'Demo speed $multiplier×. Tap to switch';
  }

  @override
  String get focusSessionPausedTitle => 'Movement paused';

  @override
  String get focusSessionPausedHint =>
      'Take a breather. Tap resume to continue';

  @override
  String get focusSessionResume => 'Resume';

  @override
  String get focusSessionPause => 'Pause';

  @override
  String get focusSessionEnd => 'End focus';

  @override
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  ) {
    return 'This walk +$walked · $percent% complete · $remaining left';
  }

  @override
  String get focusSessionMixerTitle => 'Ambient mixer';

  @override
  String get focusSessionUnmute => 'Unmute';

  @override
  String get focusSessionMuteAll => 'Mute all';

  @override
  String focusSessionVolumeSemantics(String label) {
    return '$label volume, percentage';
  }

  @override
  String focusSessionTargetReached(int minutes) {
    return '$minutes-minute target reached!';
  }

  @override
  String get focusSessionTargetPrompt =>
      'The trail awaits your decision: camp and settle now, or keep flowing to earn more distance.';

  @override
  String get focusSessionContinueOvertime => 'Keep going';

  @override
  String get focusSessionCampAndSettle => 'Camp & settle';

  @override
  String get focusSessionEndTitle => 'Camp here for now?';

  @override
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  ) {
    return 'This session of “$tag” includes $minutes focused minutes ($elapsed total). We’ll settle $distance of distance and save your checkpoint.';
  }

  @override
  String get focusSessionContinueFocus => 'Keep focusing';

  @override
  String get focusSessionConfirmCamp => 'Confirm camp';

  @override
  String get focusSessionAbandonTitle => 'Camp early and save your progress';

  @override
  String get focusSessionAbandonMessage =>
      'Be kind to yourself. Distance walked stays at your checkpoint, ready whenever you return.';

  @override
  String get focusSessionSlideToCamp => 'Slide right to confirm camp';

  @override
  String get focusSessionCampProgressSemantics =>
      'Camp confirmation progress, percentage';

  @override
  String get focusSessionBackToFocus => 'Back to focus';

  @override
  String focusSessionPartyOnline(int count) {
    return '$count teammates online';
  }

  @override
  String focusSessionPartyWalked(String km, String goal) {
    return 'Together: $km km$goal';
  }

  @override
  String focusSessionPartyGoalRemainingMinutes(int remaining) {
    return ' · $remaining min to goal';
  }

  @override
  String focusSessionPartyGoalRemainingKm(String remaining) {
    return ' · $remaining km to goal';
  }

  @override
  String focusSessionPartyGoalMinutes(int target) {
    return 'Party goal · $target min';
  }

  @override
  String focusSessionPartyGoalDoneMinutes(int done) {
    return '$done min completed';
  }

  @override
  String focusSessionPartyGoalKm(String target) {
    return 'Party goal · $target km';
  }

  @override
  String focusSessionPartyGoalDoneKm(String done) {
    return '$done km completed';
  }

  @override
  String focusSessionMilestoneReached(String name) {
    return 'Milestone reached: “$name”';
  }

  @override
  String focusSessionEncounterUnlocked(String title) {
    return 'Encounter unlocked: $title';
  }

  @override
  String focusSessionEncounterSubtitle(String name) {
    return '$name · postcard available after finishing';
  }

  @override
  String focusSessionSettleFailed(String error) {
    return 'Settlement failed: $error';
  }

  @override
  String get focusSessionDefaultTag => 'Deep work';

  @override
  String focusSessionAwayNotice(int seconds) {
    return 'You were away for $seconds seconds. The timer has gently paused; tap resume to continue';
  }

  @override
  String get settlementDefaultTag => 'Quiet exploration';

  @override
  String get settlementOtherMoments => 'More moments from this journey';

  @override
  String get settlementStoredInBag => 'Packed away';

  @override
  String settlementEncounterPostcards(int count) {
    return 'Encounter postcards ($count)';
  }

  @override
  String get settlementEncountersCollected => 'Added to encounter book';

  @override
  String settlementTodayStats(int minutes, int days) {
    return '$minutes focused min today · $days-day streak';
  }

  @override
  String settlementPosterFailed(String error) {
    return 'Couldn’t create poster: $error';
  }

  @override
  String get settlementSaveCard => 'Save card';

  @override
  String get settlementSavedToGallery => 'Saved to photos';

  @override
  String settlementSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String settlementShareFailed(String error) {
    return 'Share failed: $error';
  }

  @override
  String settlementShareText(String route, String distance) {
    return '$route · This walk +$distance';
  }

  @override
  String get settlementArrived => 'Route complete';

  @override
  String get settlementCampRested => 'Camped today';

  @override
  String settlementCampHeader(String status, String tag) {
    return '$status · $tag';
  }

  @override
  String get settlementEffectiveFocus => 'Focus time';

  @override
  String get settlementSessionDistance => 'This walk';

  @override
  String get settlementCumulativeProgress => 'Overall progress';

  @override
  String settlementProgressSemantics(String percent) {
    return 'Overall progress $percent%';
  }

  @override
  String settlementWalkedKm(String km) {
    return 'Walked $km km';
  }

  @override
  String settlementTotalKm(String km) {
    return 'Total $km km';
  }

  @override
  String get settlementCheckpointSaved =>
      'Checkpoint saved. Continue from here next time.';

  @override
  String settlementOverflow(String distance) {
    return '$distance beyond the finish has been added to your total distance';
  }

  @override
  String settlementMilestoneUnlocked(String names) {
    return 'New milestones unlocked: $names';
  }

  @override
  String get settlementSouvenirBackSemantics => 'Route souvenir card, back';

  @override
  String get settlementSouvenirFrontSemantics =>
      'Route souvenir card. Tap to flip';

  @override
  String get settlementSouvenirDelivered => 'Your route souvenir has arrived';

  @override
  String get settlementTapToFlip => 'Tap to flip the card';

  @override
  String get settlementSouvenirBaseHint =>
      'It will appear in your Base display cabinet';

  @override
  String get settlementContinueBag => 'Pack into bag';

  @override
  String get settlementContinueSouvenir => 'Display souvenir at Base';

  @override
  String get settlementContinuePostcards =>
      'View new encounter postcards at Base';

  @override
  String get settlementBackHome => 'Back home';

  @override
  String get settlementAgain => 'Again';

  @override
  String get settlementGenerateShareCard => 'Create share card';

  @override
  String get settlementTodayPage => 'Today’s page';

  @override
  String get settlementRoutePhotos => 'Route photos';

  @override
  String get settlementSavedDiary => 'Added to Base trail journal';

  @override
  String get settlementTripData => 'Trip stats';

  @override
  String settlementMomentSemantics(String title, String place) {
    return '$title, $place';
  }

  @override
  String get archiveLoadFailed => 'Couldn’t load focus records';

  @override
  String archivePeriodRecordsTitle(String period) {
    return '$period focus records';
  }

  @override
  String archivePeriodRecordsSubtitle(
    String range,
    String duration,
    int count,
  ) {
    return '$range · $duration · $count sessions';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return 'Focus records · $date';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count focus sessions';
  }

  @override
  String get archiveEmptyStartTitle => 'Start with a focus session';

  @override
  String get archiveEmptyStartDescription =>
      'After a session, your duration trends, activity calendar, and focus hours will appear here.';

  @override
  String get archiveEmptyRangeTitle => 'No focus records in this period';

  @override
  String get archiveEmptyRangeDescription =>
      'Try another range or start a focus session.';

  @override
  String get archiveEmptyFilteredTitle => 'No records for this filter';

  @override
  String get archiveEmptyFilteredDescription =>
      'Clear the tag filter to see all records in this range.';

  @override
  String get archiveStartFocus => 'Start focusing';

  @override
  String get archiveClearTagFilter => 'Clear filter';

  @override
  String get archiveDataLabel => 'Focus data';

  @override
  String get archiveAnalysisTitle => 'Focus insights';

  @override
  String get archiveRangeDay => 'Day';

  @override
  String get archiveRangeWeek => 'Week';

  @override
  String get archiveRangeMonth => 'Month';

  @override
  String get archiveRangeYear => 'Year';

  @override
  String get archiveRangeSemantics => 'Statistics range';

  @override
  String get archiveAllTags => 'All tags';

  @override
  String get archivePeriodToday => 'Today';

  @override
  String get archivePeriodWeek => 'This week';

  @override
  String get archivePeriodMonth => 'This month';

  @override
  String get archivePeriodYear => 'This year';

  @override
  String archivePeriodFocus(String period) {
    return '$period focus';
  }

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '$days active days · $count sessions';
  }

  @override
  String get archiveMinuteUnit => ' min';

  @override
  String get archiveHourUnit => ' h';

  @override
  String get archiveKmUnit => ' km';

  @override
  String get archiveSessionCountUnit => '';

  @override
  String get archiveSessionCount => 'Sessions';

  @override
  String get archiveDailyAverage => 'Daily average';

  @override
  String get archiveDistance => 'Distance';

  @override
  String get archiveOverviewCaption => 'Focus time and distance covered';

  @override
  String get archiveViewRecords => 'View records';

  @override
  String get archiveNoPreviousComparison => 'No previous period';

  @override
  String archivePuritySemantics(String value) {
    return 'Zero-distraction rate: $value';
  }

  @override
  String get archiveNoData => 'No data';

  @override
  String get archiveZeroDistraction => 'Distraction-free';

  @override
  String get archiveHeatmapTitle => 'Activity calendar';

  @override
  String get archiveHeatmapSubtitle => 'Last 16 weeks · Each square is a day';

  @override
  String get archiveWeekdayMondayShort => 'M';

  @override
  String get archiveWeekdayTuesdayShort => 'T';

  @override
  String get archiveWeekdayWednesdayShort => 'W';

  @override
  String get archiveWeekdayThursdayShort => 'T';

  @override
  String get archiveWeekdayFridayShort => 'F';

  @override
  String get archiveWeekdaySaturdayShort => 'S';

  @override
  String get archiveWeekdaySundayShort => 'S';

  @override
  String get archiveLess => 'Less';

  @override
  String get archiveMore => 'More';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '$date: $minutes minutes focused, top tag “$tag”';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '$date: $minutes focus minutes';
  }

  @override
  String get archiveHoursTitle => 'Focus hours';

  @override
  String get archiveHoursSubtitle => 'When you focus during the day';

  @override
  String archiveHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get archivePeakWindow => 'Peak window ';

  @override
  String get archivePeakHint =>
      'Complete your first session to see time suggestions';

  @override
  String get archiveHourlyPeakEmpty => 'Not enough records yet';

  @override
  String get archiveTrendSelectHint => 'Tap a bar for period details';

  @override
  String archiveTrendDetail(String label, int minutes, int count) {
    return '$label · $minutes min · $count sessions';
  }

  @override
  String get archiveTrendTitle => 'Focus trend';

  @override
  String archiveTrendSubtitle(String range) {
    return '$range · Minutes';
  }

  @override
  String archiveTrendBarSemantics(String label, int minutes) {
    return '$label, $minutes minutes';
  }

  @override
  String archiveTrendWeek(int week) {
    return 'Week $week';
  }

  @override
  String archiveMonthShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String archiveDateMedium(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String archiveYearLabel(int year) {
    return '$year';
  }

  @override
  String get archiveTagTitle => 'Focus tags';

  @override
  String get archiveTagStudy => 'Study';

  @override
  String get archiveTagRead => 'Reading';

  @override
  String get archiveTagWrite => 'Writing';

  @override
  String get archiveTagSubtitle => 'Share of time invested';

  @override
  String get archiveTagEmpty => 'No tag records in this range';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '$minutes min · $pct%';
  }

  @override
  String get archiveCloseRecords => 'Close records';

  @override
  String get archiveRecordsEmpty => 'No focus records in this period.';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '$date · $count distractions';
  }

  @override
  String get archiveReportSubtitle => 'Journey report';

  @override
  String archiveReplayProgress(String progress, String total) {
    return 'Replay: $progress / $total km';
  }

  @override
  String get archiveReplaying => 'Replaying';

  @override
  String get archiveReplay => 'Replay route';

  @override
  String get archiveReplaySemantics => 'Replay progress';

  @override
  String get archiveTotalInvestment => 'Total focus';

  @override
  String get archiveDistractionCount => 'Distractions';

  @override
  String get archiveAbandonCount => 'Checkpoint exits';

  @override
  String archiveCountTimes(int count) {
    return '$count';
  }

  @override
  String get archiveSessionSegments => 'Focus sessions';

  @override
  String get archiveNoSegments => 'No session details';

  @override
  String get archiveReportMissing => 'This report no longer exists';

  @override
  String archiveSessionDetail(int minutes, int distractions) {
    return '$minutes focused min · $distractions distractions';
  }

  @override
  String collectionEncounterBookTitle(int owned, int total) {
    return 'Encounter postcards ($owned/$total)';
  }

  @override
  String get collectionEncounterBookSubtitle => 'Base · Postcard rack';

  @override
  String get collectionSavePostcardPng => 'Save postcard PNG';

  @override
  String get collectionPostcardFilter => 'Postcard filter';

  @override
  String get collectionFilterAll => 'All';

  @override
  String get collectionFilterWildlife => 'Wildlife';

  @override
  String get collectionFilterVista => 'Scenery';

  @override
  String get collectionFilterUnlocked => 'Unlocked';

  @override
  String get collectionNoUnlockedPostcards => 'No unlocked postcards yet';

  @override
  String get collectionEncounterEmptyHint =>
      'Reach milestones during focus sessions to collect wildlife and landscape postcards automatically.';

  @override
  String get collectionBackToPostcards => '← Back to postcards';

  @override
  String get collectionFallbackRoute => 'Trail';

  @override
  String collectionViewRoute(String route) {
    return 'View route: $route →';
  }

  @override
  String get collectionPostcardSaved => 'Postcard saved to photos';

  @override
  String get collectionGalleryPermissionDenied =>
      'Photo library access not granted';

  @override
  String collectionSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String collectionShareFailed(String error) {
    return 'Share failed: $error';
  }

  @override
  String get collectionEncounterNotMetWildlife => 'Wildlife not encountered';

  @override
  String get collectionEncounterNotMetVista => 'Vista not encountered';

  @override
  String collectionEncounterUnlockHint(String route, String milestone) {
    return 'Reach “$route · $milestone” to unlock';
  }

  @override
  String get collectionFallbackTrail => 'Trail';

  @override
  String collectionSouvenirBookTitle(int owned, int total) {
    return 'Souvenir collection ($owned/$total)';
  }

  @override
  String get collectionSouvenirBookSubtitle => 'Base · Display cabinet';

  @override
  String get collectionBackToSouvenirs => '← Back to all souvenirs';

  @override
  String collectionViewRouteNoArrow(String route) {
    return 'View route: $route';
  }

  @override
  String get collectionSouvenirLocked => 'Souvenir not earned';

  @override
  String collectionSouvenirUnlockHint(String route) {
    return 'Finish “$route” to unlock';
  }

  @override
  String get collectionAchievementTitle => 'Achievements';

  @override
  String get collectionAchievementSubtitle => 'Hearthlight · Journey marks';

  @override
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  ) {
    return '$title progress $current/$target';
  }

  @override
  String get collectionPostcardWildlife => 'Wildlife along the trail';

  @override
  String get collectionPostcardVista => 'Mountain scenery';

  @override
  String get collectionNewlyCollected => 'New this session';

  @override
  String collectionObtainedDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get storeTitle => 'Trail shop';

  @override
  String get storeSubtitle => 'Routes and membership benefits';

  @override
  String get storeRestorePurchases => 'Restore purchases';

  @override
  String get storePremiumRoutes => 'Premium route unlocks';

  @override
  String storeFreeRoutes(int count) {
    return 'Free routes ($count)';
  }

  @override
  String storeRouteDistanceFree(String distance) {
    return '$distance km · Free';
  }

  @override
  String storeRouteUnlockedToast(String route) {
    return 'Unlocked “$route”';
  }

  @override
  String get storeProActivatedToast =>
      'FocusTrail Pro enabled (Demo access activated)';

  @override
  String storeRestoreToast(int count) {
    return 'Local and store purchases restored ($count unlocked routes)';
  }

  @override
  String get storeProPassTitle => 'All-trails pass';

  @override
  String get storeProBenefitRoutes =>
      '· Unlock every premium and Pro-only route';

  @override
  String get storeProBenefitJourneys =>
      '· Pause unlimited concurrent journeys (3 on Free)';

  @override
  String get storeProBenefitReports =>
      '· Full session reports and HD share posters';

  @override
  String get storeAnnualPrice => 'Annual · First year ¥45';

  @override
  String get storeAnnualRenewal => 'Then ¥68/year';

  @override
  String get storeMonthlyPrice => 'Monthly · ¥18/month';

  @override
  String get storeCancelAnytime => 'Cancel anytime';

  @override
  String get storeProActive => 'Pro all-trails pass active ✓';

  @override
  String get storeStartTrial => 'Start 7-day free trial (Demo)';

  @override
  String get storeTrialDisclaimer =>
      '7-day free trial. Cancel up to 24 hours before renewal; no automatic charge (local Demo simulation).';

  @override
  String get storeUnlocked => 'Unlocked';

  @override
  String get storePriceTbd => 'Price TBD';

  @override
  String get storeProOnly => 'Pro only';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsHeaderKicker => 'Preferences & account';

  @override
  String get settingsLocalFirst => 'Local-first';

  @override
  String settingsAccountDemoConnected(String time) {
    return 'Demo account connected · Last synced $time';
  }

  @override
  String get settingsAccountJustNow => 'just now';

  @override
  String get settingsAccountLocalOnly =>
      'Local mode · Data stays on this device';

  @override
  String get settingsSectionFocus => 'Focus';

  @override
  String get settingsSectionSchedule => 'Schedule & reminders';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionData => 'Data & support';

  @override
  String get settingsSectionDanger => 'Danger zone';

  @override
  String get settingsDailyGoalTitle => 'Daily focus goal';

  @override
  String get settingsDailyGoalSubtitle => 'Build it at your own pace';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsGraceTitle => 'Grace period';

  @override
  String get settingsGraceSubtitle =>
      'Leaving longer than this counts as a distraction';

  @override
  String settingsGraceSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get settingsGraceOff => 'Off';

  @override
  String get settingsDistractionTitle => 'Distraction alerts';

  @override
  String get settingsDistractionSubtitle =>
      'Gently remind and record when you leave the app';

  @override
  String get settingsScreenOnTitle => 'Keep screen awake';

  @override
  String get settingsScreenOnSubtitle =>
      'Stop the screen from sleeping while the timer runs';

  @override
  String get settingsReminderTitle => 'Schedule reminders';

  @override
  String get settingsReminderPermissionDenied =>
      'Notification permission was not granted, so reminders cannot be delivered. Allow notifications in system settings.';

  @override
  String get settingsReminderSubtitle =>
      'A soft nudge at start time; muted while focusing or after you set off today';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSubtitle =>
      'Pick the look that suits your surroundings';

  @override
  String get settingsThemeLight => 'Paper light';

  @override
  String get settingsThemeDark => 'Mountain night';

  @override
  String get settingsThemeSelectedLight => 'Paper light theme selected';

  @override
  String get settingsThemeSelectedDark => 'Mountain night theme selected';

  @override
  String get settingsMapTitle => 'Map style';

  @override
  String get settingsMapSubtitle => 'OpenFreeMap Liberty standard roads';

  @override
  String get settingsMapFollowTheme => 'Follows theme';

  @override
  String get settingsAnimationTitle => 'Base animations';

  @override
  String get settingsAnimationSubtitle =>
      'Turn off to reduce motion and battery use';

  @override
  String get settingsExportTitle => 'Export settings & records';

  @override
  String get settingsExportSubtitle =>
      'Create a JSON file with your focus and journey data';

  @override
  String get settingsExportBusy => 'Exporting';

  @override
  String get settingsExportAction => 'Export';

  @override
  String get settingsExportDone => 'Exported focus and journey data (JSON)';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsRestoreTitle => 'Restore purchases';

  @override
  String get settingsRestoreSubtitle =>
      'Re-verify the routes you have unlocked';

  @override
  String get settingsRestoreBusy => 'Verifying';

  @override
  String get settingsRestoreAction => 'Sync';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verified $count unlocked routes',
      one: 'Verified 1 unlocked route',
      zero: 'No unlocked routes to verify',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get settingsReplayTitle => 'Replay the intro';

  @override
  String get settingsReplaySubtitle =>
      'Refresh the basics of focus and journeys';

  @override
  String get settingsViewAction => 'View';

  @override
  String get settingsPrivacyTitle => 'About & privacy';

  @override
  String get settingsPrivacySubtitle =>
      'See how your data is stored and handled';

  @override
  String get settingsPrivacyAction => 'Learn';

  @override
  String get settingsPrivacyToast =>
      'No location tracking. Data stays on this device unless you connect the demo cloud sync.';

  @override
  String get settingsResetDemoTitle => 'Reset demo data';

  @override
  String get settingsResetDemoSubtitle =>
      'Restore the starting samples; current changes will be overwritten';

  @override
  String get settingsResetDemoMessage =>
      'Reset to the starting samples? All current changes will be overwritten.';

  @override
  String get settingsResetDemoDone => 'Demo data reset';

  @override
  String get settingsClearAllTitle => 'Erase all data';

  @override
  String get settingsClearAllSubtitle =>
      'Delete journeys, diaries, photos and focus records';

  @override
  String get settingsClearAllMessage =>
      'Erase all journeys, diaries and photos?';

  @override
  String get settingsClearAllConfirm => 'Erase';

  @override
  String get settingsClearAllDone => 'All data erased';

  @override
  String get settingsSignOutTitle => 'Sign out of demo account';

  @override
  String get settingsSignOutMessage =>
      'Cloud sync demo stops after you sign out. Local data is untouched.';

  @override
  String get settingsSignOutConfirm => 'Sign out';

  @override
  String get settingsSignOutDone => 'Signed out of the demo account';

  @override
  String get settingsSyncConnected => 'Demo cloud sync connected';

  @override
  String get settingsSyncConnect => 'Connect';

  @override
  String get settingsSyncDisconnect => 'Disconnect';

  @override
  String get settingsDecrease => 'Decrease';

  @override
  String get settingsIncrease => 'Increase';

  @override
  String get settingsFooterTagline => 'No social feed · Zero location tracking';

  @override
  String get onboardingSlide1Kicker => 'FOCUSTRAIL · FOCUS HIKING';

  @override
  String get onboardingSlide1Title => 'Every focus session\nwalks a real trail';

  @override
  String get onboardingSlide1Body =>
      'Pick a real-world hiking route, start a session, and your hiker advances step by step along a 1:1 map trail.';

  @override
  String get onboardingSlide2Kicker => '1 minute = 100 m';

  @override
  String get onboardingSlide2Title => 'Gentle checkpoints\nno guilt penalties';

  @override
  String get onboardingSlide2Body =>
      'Leaving for up to 20 seconds costs nothing, and even quitting keeps your checkpoint. Stop and camp anytime, then set off from where you left.';

  @override
  String get onboardingSlide3Kicker => 'No sign-up · Local-first';

  @override
  String get onboardingSlide3Title => 'No account or GPS\nbring the wild home';

  @override
  String get onboardingSlide3Body =>
      'Finish a route to unlock a souvenir for your 2.5D base. Focus-end reminders are local only and never track your location.';

  @override
  String onboardingInitFailed(String error) {
    return 'Setup failed. Please try again ($error)';
  }

  @override
  String get onboardingStart => 'Start the journey';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkipSemantics => 'Skip the intro';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingRuleTitle => 'Focus conversion';

  @override
  String get onboardingRuleTier => 'Standard';

  @override
  String get onboardingRuleHint =>
      'Leaving within the 20s grace period is not a distraction · Checkpoints save automatically';

  @override
  String get onboardingNoLocationTitle => 'No location permission';

  @override
  String get onboardingNoLocationBody =>
      'Driven purely by focus time · Zero location tracking';

  @override
  String get onboardingNotifySemantics => 'Enable focus end notifications';

  @override
  String get onboardingNotifyEnabled => 'Focus-end reminders are on';

  @override
  String get onboardingNotifyAction =>
      'Enable focus end notifications (optional)';

  @override
  String get onboardingNotifyDenied =>
      'Notification permission was not granted. You can enable it later in system settings.';

  @override
  String get onboardingInitFailedRetry => 'Setup failed. Please try again.';

  @override
  String get settingsReplayConfirmTitle => 'Replay the intro?';

  @override
  String get settingsReplayConfirmMessage =>
      'You will return to the intro flow. Your existing data is not affected.';

  @override
  String get onboardingNotifyGrant => 'Allow';

  @override
  String onboardingPageSemantics(int page) {
    return 'Page $page';
  }

  @override
  String get onboardingPreparing => 'Getting ready…';

  @override
  String get commonSaveFailed => 'Could not save. Please try again.';

  @override
  String get commonDeleteFailed => 'Could not delete. Please try again.';

  @override
  String get cabinDeleteJournalTitle => 'Delete this entry?';

  @override
  String get cabinDeleteJournalMessage => 'This cannot be undone.';

  @override
  String get cabinDeletePhotoTitle => 'Delete this photo?';

  @override
  String get cabinDeletePhotoMessage => 'This cannot be undone.';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get scheduleWeekdayMon => 'Mon';

  @override
  String get scheduleWeekdayTue => 'Tue';

  @override
  String get scheduleWeekdayWed => 'Wed';

  @override
  String get scheduleWeekdayThu => 'Thu';

  @override
  String get scheduleWeekdayFri => 'Fri';

  @override
  String get scheduleWeekdaySat => 'Sat';

  @override
  String get scheduleWeekdaySun => 'Sun';

  @override
  String scheduleDateMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String scheduleHeaderDayTitle(String range, String weekday) {
    return '$range · $weekday';
  }

  @override
  String scheduleDateRangeSameMonth(DateTime start, int endDay) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString–$endDay';
  }

  @override
  String scheduleDateRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.MMMd(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString–$endString';
  }

  @override
  String scheduleWeekStripSemantics(DateTime date, String load) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $load';
  }

  @override
  String get scheduleHeaderMenuSemantics => 'View menu';

  @override
  String get scheduleHeaderMenuFilteredSemantics => 'View menu (filtered)';

  @override
  String get scheduleHeaderCreateSemantics => 'New item';

  @override
  String get scheduleModeDay => 'Day';

  @override
  String get scheduleModeThreeDay => '3 days';

  @override
  String get scheduleModeWeek => 'Week';

  @override
  String scheduleModeSemantics(String label) {
    return '$label view';
  }

  @override
  String get scheduleMenuDayView => 'Day view';

  @override
  String scheduleMenuDaysView(int count) {
    return '$count-day view';
  }

  @override
  String get scheduleMenuToday => 'Back to today';

  @override
  String get scheduleMenuPrevious => 'Previous period';

  @override
  String get scheduleMenuNext => 'Next period';

  @override
  String get scheduleMenuExpandAll => 'Expand all hours';

  @override
  String get scheduleMenuCollapseEmpty => 'Collapse idle hours';

  @override
  String get scheduleMenuFilterActive => 'Filter (on)';

  @override
  String get scheduleMenuFilterEnabled => 'On';

  @override
  String get scheduleMenuFullscreen => 'Full screen';

  @override
  String get scheduleGridTimeAxis => 'Time';

  @override
  String get scheduleGridCreate => 'New';

  @override
  String scheduleGridNow(String time) {
    return 'Now · $time';
  }

  @override
  String scheduleGridIdleHours(int hours) {
    return '$hours h free';
  }

  @override
  String get scheduleGridExpand => 'Expand';

  @override
  String scheduleGridFreeSlot(String range, String duration) {
    return '$range · $duration free';
  }

  @override
  String scheduleGridFlexibleCount(int count) {
    return 'Flexible $count';
  }

  @override
  String get scheduleGridCreateHere => 'Plan something here';

  @override
  String scheduleNowSummaryMultiRemain(int days, String total, int remain) {
    return '$days days · $total planned · $remain min left today';
  }

  @override
  String scheduleNowSummaryMulti(int days, String total) {
    return '$days days · $total planned';
  }

  @override
  String scheduleNowSummaryOngoing(String title, int remain) {
    return '$title · $remain min left';
  }

  @override
  String scheduleNowSummaryNext(String time, String title) {
    return 'Next $time $title';
  }

  @override
  String get scheduleNowDayDone => 'Today\'s schedule is over';

  @override
  String get scheduleNowNoRemainingToday => 'Nothing left today';

  @override
  String get scheduleNowNoTimed => 'No timed items today';

  @override
  String get scheduleNowStartFocusSemantics => 'Start focus';

  @override
  String get scheduleNowFocus => 'Focus';

  @override
  String get scheduleNowLegendElapsed => 'Elapsed ';

  @override
  String get scheduleNowLegendPlannedThen => ' · Planned next ';

  @override
  String get scheduleNowLegendPlanned => 'Planned ';

  @override
  String get scheduleNowLegendFree => 'Free ';

  @override
  String get scheduleBlockCompletedSuffix => ' done';

  @override
  String scheduleBlockRemaining(int minutes) {
    return '${minutes}m left';
  }

  @override
  String scheduleOvernightTime(String time) {
    return 'next day $time';
  }

  @override
  String get scheduleFlexibleLabel => 'Flexible';

  @override
  String get scheduleFlexibleTitle => 'Flexible tasks';

  @override
  String scheduleFlexibleSubtitle(DateTime date, String weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $weekday · Flexible tasks';
  }

  @override
  String scheduleFlexibleProgress(int done, int total) {
    return 'Completed $done / $total · one tap to fill today\'s gaps';
  }

  @override
  String get scheduleFlexibleEmpty => 'No flexible tasks today';

  @override
  String get scheduleFlexibleAdd => 'New flexible task';

  @override
  String get scheduleFlexibleFallbackTag => 'Task';

  @override
  String get scheduleFlexibleScheduleIntoGap => 'Fill a gap';

  @override
  String get scheduleFlexibleMoveTomorrow => 'Move to tomorrow';

  @override
  String scheduleOverlapTitle(int count) {
    return '$count items in this slot';
  }

  @override
  String scheduleOverlapSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · they show side by side in the grid';
  }

  @override
  String get scheduleOverlapAdd => 'Add another in this slot';

  @override
  String get scheduleScopeTitle => 'This is a repeating item';

  @override
  String get scheduleScopeQuestion =>
      'Which dates should this change apply to?';

  @override
  String get scheduleScopeOnce => 'Just this once';

  @override
  String scheduleScopeOnceHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Only $dateString changes; other dates stay as they are';
  }

  @override
  String get scheduleScopeThisAndFuture => 'This and future';

  @override
  String scheduleScopeThisAndFutureHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Split from $dateString; later dates change together';
  }

  @override
  String get scheduleScopeAll => 'Whole series';

  @override
  String get scheduleScopeAllHint =>
      'All dates change together; single exceptions are cleared';

  @override
  String get scheduleApplySingle => 'Just this one';

  @override
  String get scheduleApplySingleHint =>
      'Only this day changes; category and notes stay';

  @override
  String get scheduleApplyThisAndFuture => 'This and future';

  @override
  String get scheduleApplyThisAndFutureHint =>
      'Split from this day; later dates change together';

  @override
  String get scheduleApplyAll => 'Whole series';

  @override
  String get scheduleApplyAllHint =>
      'All dates change together; single exceptions are cleared';

  @override
  String get scheduleEditorTitleNew => 'New item';

  @override
  String get scheduleEditorTitleEdit => 'Edit item';

  @override
  String get scheduleEditorQuickFocus => 'Focus';

  @override
  String get scheduleEditorQuickDuplicate => 'Duplicate';

  @override
  String get scheduleEditorSeriesOnlyNotice =>
      'Category and notes belong to the whole series — switch to “Whole series” to edit them';

  @override
  String get scheduleEditorArrangeMode => 'How to arrange';

  @override
  String get scheduleEditorFixedHint => 'Pinned to a time slot on the timeline';

  @override
  String get scheduleEditorFlexibleHint =>
      'Goes to today\'s flexible list · one tap to fill a gap';

  @override
  String get scheduleEditorArrangeFixed => 'Fixed time';

  @override
  String get scheduleEditorArrangeFlexible => 'Flexible task';

  @override
  String get scheduleEditorDateSection => 'Date';

  @override
  String get scheduleEditorTimeSection => 'Time & duration';

  @override
  String scheduleEditorOverlapNotice(String names) {
    return 'Overlaps with $names; shown side by side';
  }

  @override
  String scheduleEditorOverlapName(String name) {
    return '“$name”';
  }

  @override
  String scheduleEditorOverlapCount(int count) {
    return '$count items';
  }

  @override
  String get scheduleEditorNotesSection => 'Notes';

  @override
  String get scheduleEditorNotesPlaceholder => 'Add details (optional)';

  @override
  String get scheduleEditorResetAuto => 'Restore auto status';

  @override
  String get scheduleEditorScopeSection => 'Apply to';

  @override
  String scheduleEditorQuickHint(String parts) {
    return 'Detected: $parts';
  }

  @override
  String get scheduleEditorQuickApply => 'Apply';

  @override
  String get scheduleEditorTitlePlaceholder => 'What are you planning?';

  @override
  String get scheduleEditorTitleLabel => 'Title';

  @override
  String get scheduleEditorNoTag => 'No tag';

  @override
  String get scheduleEditorMore => 'More';

  @override
  String get scheduleFooterSkip => 'Skip this one';

  @override
  String get scheduleFooterRestore => 'Restore this one';

  @override
  String get scheduleDayToday => 'Today';

  @override
  String get scheduleDayTomorrow => 'Tomorrow';

  @override
  String get scheduleDayAfterTomorrow => 'Day after tomorrow';

  @override
  String get scheduleRecurrenceNone => 'Doesn\'t repeat';

  @override
  String get scheduleRecurrenceDaily => 'Daily';

  @override
  String get scheduleRecurrenceWorkdays => 'Weekdays';

  @override
  String get scheduleRecurrenceWeekly => 'Weekly';

  @override
  String get scheduleRecurrenceMonthly => 'Monthly';

  @override
  String get scheduleRecurrenceLongTerm => 'No end date';

  @override
  String scheduleRecurrenceEnd(int month, int day) {
    return 'Ends $month/$day';
  }

  @override
  String get scheduleTimeEarlier15 => '15 min earlier';

  @override
  String get scheduleTimeLater15 => '15 min later';

  @override
  String scheduleTimeEndAt(String time) {
    return 'Ends $time';
  }

  @override
  String get scheduleDurationDecrease15 => '15 min less';

  @override
  String get scheduleDurationIncrease15 => '15 min more';

  @override
  String scheduleDurationMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String scheduleDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String scheduleDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String scheduleDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get scheduleDurationZero => '0 min';

  @override
  String get scheduleReminderAtStart => 'At start time';

  @override
  String scheduleReminderBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String get scheduleFilterTitle => 'Filter & view tools';

  @override
  String get scheduleFilterSearchPlaceholder => 'Search title or notes';

  @override
  String get scheduleFilterSearchLabel => 'Search';

  @override
  String get scheduleFilterByTag => 'Filter by category';

  @override
  String get scheduleFilterManageTags => 'Manage tags';

  @override
  String get scheduleFilterClear => 'Clear';

  @override
  String get scheduleFilterDone => 'Done';

  @override
  String get scheduleFilterCompletedThisPeriod => 'Completed this period';

  @override
  String get scheduleFilterScheduledPrefix => 'Planned ';

  @override
  String get scheduleTagManagerTitle => 'Manage tags';

  @override
  String get scheduleTagManagerSubtitle =>
      'Schedule categories and focus tags share one set; history is kept after deletion';

  @override
  String get scheduleTagManagerNameLabel => 'Name';

  @override
  String get scheduleTagManagerNamePlaceholder => 'Tag name';

  @override
  String get scheduleTagManagerAddSection => 'Add tag';

  @override
  String get scheduleTagManagerNewLabel => 'New tag';

  @override
  String get scheduleTagManagerNewPlaceholder => 'e.g. Morning walk';

  @override
  String get scheduleTagManagerAddButton => 'Add';

  @override
  String get scheduleTagManagerConfirmDelete => 'Confirm delete';

  @override
  String get scheduleUndoAction => 'Undo';

  @override
  String get scheduleUndoCompleted => 'Marked complete';

  @override
  String get scheduleUndoUncompleted => 'Completion undone';

  @override
  String get scheduleUndoSkip => 'Skipped this one';

  @override
  String get scheduleUndoRestore => 'Restored this one';

  @override
  String get scheduleUndoResetAuto => 'Auto status restored';

  @override
  String scheduleUndoResized(int minutes) {
    return 'Duration set to $minutes min';
  }

  @override
  String scheduleUndoMovedToDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Moved to $dateString';
  }

  @override
  String get scheduleUndoRescheduled => 'Rescheduled';

  @override
  String scheduleUndoChangedTime(String time) {
    return 'Moved to $time';
  }

  @override
  String scheduleUndoMovedToDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Moved to $dateString $time';
  }

  @override
  String scheduleUndoCreated(String title) {
    return 'Created “$title”';
  }

  @override
  String get scheduleUntitled => 'Focus plan';

  @override
  String get scheduleUndoSaved => 'Plan saved';

  @override
  String get scheduleUndoSavedThis => 'This occurrence saved';

  @override
  String get scheduleUndoSplitSaved => 'Split and saved';

  @override
  String get scheduleUndoDeletedThis => 'Deleted this one';

  @override
  String get scheduleUndoDeletedThisAndFuture => 'Deleted this and future';

  @override
  String get scheduleUndoDeletedSeries => 'Deleted the whole series';

  @override
  String get partyTitle => 'Party Trek';

  @override
  String partyMemberSelfName(String nickname) {
    return '$nickname (you)';
  }

  @override
  String partySizeOption(int size) {
    return '$size people';
  }

  @override
  String get partyCreateClose => 'Close room setup';

  @override
  String get partyCreateGoalSection => 'Shared goal';

  @override
  String get partyCreateGoalOptional => '(optional)';

  @override
  String get partyCreateGoalNone => 'No goal';

  @override
  String get partyCreateGoalDuration => 'Focus time';

  @override
  String get partyCreateGoalDistance => 'Distance';

  @override
  String get partyCreateGoalDurationLabel => 'Target focus time';

  @override
  String get partyCreateGoalDistanceLabel => 'Target distance';

  @override
  String partyCreateMinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String partyCreateKmValue(String km) {
    return '$km km';
  }

  @override
  String get partyCreateGoalHint =>
      'With a goal, the whole party shares one target. Without one you can still walk together — either way, everyone takes the same route.';

  @override
  String get partyCreateSizeSection => 'Party size';

  @override
  String partyCreateCapacityHint(int size, int remaining) {
    return 'Up to $size people · $remaining more to invite';
  }

  @override
  String get partyCreateNoteSameRoute => 'Everyone walks the same route';

  @override
  String get partyCreateNoteJoinLate =>
      'Join late, no penalty for falling behind';

  @override
  String get partyCreateNoteProgressOnly => 'Progress only — no camera, no mic';

  @override
  String get partyCreateSubmit => 'Create room & invite';

  @override
  String partyCreateRouteMeta(String km, int difficulty) {
    return '$km km · Difficulty $difficulty · Replayable';
  }

  @override
  String get partyCreateMissingRoute => 'This route is no longer available';

  @override
  String get partyWaitingExpired =>
      'The room timed out and was closed. You can start a new one.';

  @override
  String get partyWaitingCodeCopied => 'Invite code copied';

  @override
  String get partyWaitingShareGenerated =>
      'Sharing is coming soon. Copy the invite code for now.';

  @override
  String get partyWaitingInvalid => 'This room has expired';

  @override
  String get partyWaitingMembersSection => 'In the party';

  @override
  String partyWaitingReadyCount(int ready, int total) {
    return '$ready / $total ready';
  }

  @override
  String get partyWaitingBackToCreate => 'Back to room setup';

  @override
  String get partyWaitingShareInvite => 'Share invite';

  @override
  String get partyWaitingInviteCodeLabel => 'INVITE CODE';

  @override
  String get partyWaitingCodeHint => 'Friends enter this code to join the walk';

  @override
  String get partyWaitingCopyCode => 'Copy invite code';

  @override
  String get partyWaitingShareLink => 'Share link';

  @override
  String get partyWaitingQrSemantics => 'Invite QR code';

  @override
  String get partyWaitingScanToJoin => 'Scan to join';

  @override
  String get partyWaitingGroupHint =>
      'You can also drop the link in a group chat — first come, first in.';

  @override
  String get partyWaitingReady => 'Ready';

  @override
  String get partyWaitingNotReady => 'Not ready';

  @override
  String partyWaitingHostStatus(String status) {
    return 'Leader · $status';
  }

  @override
  String get partyWaitingInviteSemantics => 'Invite a friend';

  @override
  String get partyWaitingWaitingFriend => 'Waiting';

  @override
  String get partyWaitingTapToInvite => 'Tap to invite';

  @override
  String get partyWaitingGoalNone => 'Walk the same route together';

  @override
  String partyWaitingGoalMinutes(int minutes) {
    return 'Focus $minutes min together';
  }

  @override
  String partyWaitingGoalKm(String km) {
    return 'Walk $km km together';
  }

  @override
  String partyWaitingPlanMeta(String goal) {
    return '$goal · Replayable · Late joiners welcome';
  }

  @override
  String get partyWaitingStart => 'Let\'s go';

  @override
  String get partyWaitingInviteMore => 'Invite more friends';

  @override
  String get partyWaitingCountdownTitle => 'Starting soon';

  @override
  String partySettlePosterFailed(String error) {
    return 'Couldn\'t create the group poster: $error';
  }

  @override
  String get partySettleSaved => 'Saved to your photos';

  @override
  String partySettleSaveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String partySettleShareText(String route, String distance) {
    return '$route · Today we walked $distance together';
  }

  @override
  String partySettleShareFailed(String error) {
    return 'Couldn\'t share: $error';
  }

  @override
  String get partySettleSelfSubtitle => 'Leader · Here the whole way';

  @override
  String get partySettleTeammateFallback => 'Teammate';

  @override
  String get partySettleStatusFocusing => 'Focused all the way';

  @override
  String get partySettleStatusResting => 'Took a short break on the way';

  @override
  String get partySettleStatusArrived => 'Reached the finish';

  @override
  String get partySettleStatusOffline => 'Offline';

  @override
  String get partySettleStatusJoined =>
      'Joined late · Started from the trailhead';

  @override
  String get partySettleEnded => 'This party has ended';

  @override
  String get partySettleGoHome => 'Back to journey';

  @override
  String get partySettleStart => 'Start';

  @override
  String get partySettleFinish => 'Finish';

  @override
  String partySettleTeamWalked(String distance) {
    return 'Today, your party walked $distance';
  }

  @override
  String get partySettleHeroLabel => 'GROUP PHOTO · PARTY TREK';

  @override
  String partySettleHeroTitle(String route) {
    return '$route · The road we walked together';
  }

  @override
  String partySettleHeroMeta(DateTime date, int count, String km) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'y.MM.dd',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $count hikers · ${km}km';
  }

  @override
  String get partySettleTotalDistance => 'Party distance';

  @override
  String get partySettleAvgFocus => 'Shared focus';

  @override
  String get partySettlePartners => 'Partners';

  @override
  String get partySettleProgress => 'Party progress';

  @override
  String partySettleAvgMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String partySettlePeopleCount(int count) {
    return '$count people';
  }

  @override
  String partySettleStartLabel(String label) {
    return '$label · Start';
  }

  @override
  String partySettleProgressLabel(String label, String pct) {
    return '$label · $pct% done';
  }

  @override
  String get partySettleGeneratePoster => 'Create group poster';

  @override
  String get partySettleAgain => 'Once more';

  @override
  String get partySettleSaveToGallery => 'Save to photos';

  @override
  String get cabinBaseTierForest => 'Forest Base';

  @override
  String get cabinBaseTierRidge => 'Ridge Base';

  @override
  String get cabinBaseTierCloud => 'Cloud Base';

  @override
  String cabinBaseTitle(String nickname) {
    return '$nickname\'s Base';
  }

  @override
  String get cabinBaseSubtitle => 'CozyRoom bedroom · Base record';

  @override
  String get cabinBaseSpecLabel => 'Current base tier';

  @override
  String cabinBaseLevelTitle(int level, String tier) {
    return 'Lv.$level · $tier';
  }

  @override
  String cabinFireplaceLevel(int level) {
    return 'Fireplace Lv.$level';
  }

  @override
  String get cabinDayNightNight => 'Time of day: starry night';

  @override
  String get cabinDayNightDay => 'Time of day: daylight';

  @override
  String get cabinBedroomFixedDaylight => 'The bedroom stays in daylight';

  @override
  String get cabinOwnerLabel => 'Base owner';

  @override
  String get cabinTotalFocus => 'Total focus';

  @override
  String get cabinTotalDistance => 'Total distance';

  @override
  String get cabinRoutesCompleted => 'Routes done';

  @override
  String cabinStreakDays(int days) {
    return '$days days';
  }

  @override
  String get cabinStreakLabel => 'Focus streak';

  @override
  String get cabinIndexTitle => 'FocusTrail base index';

  @override
  String get cabinIndexJournal => 'Trail journal';

  @override
  String get cabinIndexPhotos => 'Trip photos';

  @override
  String get cabinIndexSouvenirs => 'Souvenir album';

  @override
  String get cabinIndexAchievements => 'Achievements';

  @override
  String get cabinIndexEncounters =>
      'Encounter postcards · Wildlife and views along the way';

  @override
  String get cabinIndexFootnote =>
      'FocusTrail keeps your running totals in the base record; the CozyRoom bedroom is yours to arrange';

  @override
  String get cabinBaseRecentPhotoFallback => 'Trail photo';

  @override
  String get cabinMoodCalm => 'Quiet flow';

  @override
  String get cabinMoodUpright => 'Open and fulfilled';

  @override
  String get cabinMoodSteady => 'Steady reserve';

  @override
  String get cabinMoodClear => 'Sudden clarity';

  @override
  String get cabinMoodTired => 'Weary camp';

  @override
  String get cabinWeatherClearBreeze => 'Clear breeze';

  @override
  String get cabinWeatherRidgeMist => 'Ridge mist';

  @override
  String get cabinWeatherCloudSea => 'Sea of clouds';

  @override
  String get cabinWeatherStarryCold => 'Cold starry night';

  @override
  String get cabinWeatherForestRain => 'Forest drizzle';

  @override
  String cabinJournalTitleCount(int count) {
    return 'Trail journal ($count)';
  }

  @override
  String get cabinJournalSubtitle => 'Desk · Trail journal';

  @override
  String get cabinJournalBackToRead => 'Back to reading';

  @override
  String get cabinJournalWriteNew => 'Write an entry';

  @override
  String get cabinFieldRoute => 'Route';

  @override
  String get cabinFieldTitle => 'Entry title';

  @override
  String get cabinJournalTitlePlaceholder =>
      'e.g. A quiet dusk beyond the ridge';

  @override
  String get cabinFieldMood => 'Mood';

  @override
  String get cabinFieldWeather => 'Weather';

  @override
  String get cabinFieldBody => 'Entry body';

  @override
  String get cabinJournalBodyPlaceholder =>
      'Write down the feelings, pauses and sparks of this focus journey…';

  @override
  String get cabinJournalSave => 'Close the journal and save';

  @override
  String get cabinJournalAll => 'All entries';

  @override
  String get cabinJournalEmptyTitle =>
      'No notes for this route on the desk yet';

  @override
  String get cabinJournalEmptyBody =>
      'Tap “Write an entry” at the top right to record the trails each focus takes you.';

  @override
  String get cabinJournalValidation =>
      'Please fill in both the entry title and body';

  @override
  String cabinJournalRouteLink(String route) {
    return 'Route: $route →';
  }

  @override
  String cabinJournalCardMeta(String date, String mood, String weather) {
    return '$date · $mood · $weather';
  }

  @override
  String cabinJournalDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get cabinPhotoPresetMeadow => 'Wugongshan meadow';

  @override
  String get cabinPhotoPresetValley => 'Valley in autumn';

  @override
  String get cabinPhotoPresetSnowline => 'Snowline scree';

  @override
  String get cabinPhotoPresetFir => 'Fir trees in morning mist';

  @override
  String cabinPhotoTitleCount(int count) {
    return 'Mountain album ($count)';
  }

  @override
  String get cabinPhotoSubtitle => 'Trip photos · Moments held still';

  @override
  String get cabinPhotoBackToAlbum => 'Back to album';

  @override
  String get cabinPhotoAddNew => 'Pin a new photo';

  @override
  String get cabinFieldPhotoScene => 'Choose the scene';

  @override
  String get cabinFieldLocation => 'Location';

  @override
  String get cabinPhotoLocationPlaceholder =>
      'e.g. Siguniang Mountain · Changping Valley';

  @override
  String get cabinFieldElevation => 'Elevation (m)';

  @override
  String get cabinFieldCaption => 'Caption';

  @override
  String get cabinPhotoCaptionPlaceholder =>
      'Write down the view and the moment behind this photo…';

  @override
  String get cabinPhotoSave => 'Pin to trip photos';

  @override
  String get cabinPhotoBackToList => '← Back to photo list';

  @override
  String get cabinPhotoRemove => 'Remove photo';

  @override
  String cabinPhotoElevation(int elevation) {
    return '${elevation}m';
  }

  @override
  String cabinPhotoMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String cabinPhotoElevationDate(String elevation, String date) {
    return '$elevation · $date';
  }

  @override
  String cabinPhotoRouteLink(String route) {
    return 'Route: $route →';
  }

  @override
  String get cabinPhotoEmptyTitle => 'No trip photos yet';

  @override
  String get cabinPhotoEmptyBody =>
      'Tap “Pin a new photo” at the top right to keep the mountain light you caught on the way.';

  @override
  String get cabinPhotoValidation =>
      'Please fill in both the location and the caption';

  @override
  String get cozyFurnitureTypeWardrobe => 'Wooden wardrobe';

  @override
  String get cozyFurnitureTypeDrawer => 'Three-drawer chest';

  @override
  String get cozyFurnitureTypeDeskDiary => 'Desk and diary';

  @override
  String get cozyFurnitureTypeBed => 'Cozy single bed';

  @override
  String get cozyFurnitureTypeLamp => 'Warm lamp';

  @override
  String get cozyFurnitureTypePlant => 'Monstera in a pot';

  @override
  String get cozyFurnitureTypeRug => 'Woven geometric rug';

  @override
  String get cozyRoomProfileLoadFailed => 'Couldn\'t load your bedroom data';

  @override
  String get cozyRoomFurnitureLoadFailed =>
      'Couldn\'t load your furniture data';

  @override
  String cozyRoomSelected(String name) {
    return 'Selected $name';
  }

  @override
  String get cozyFurnitureFallback => 'Furniture';

  @override
  String get cozyFeedbackWardrobe => 'Open the wardrobe to change ✨';

  @override
  String get cozyFeedbackDrawer => 'Browse the drawer keepsakes ✨';

  @override
  String get cozyFeedbackDiary => 'Open the diary ✎';

  @override
  String get cozyFeedbackBed => 'A soft, fluffy pillow~';

  @override
  String get cozyFeedbackPlant => 'So green and alive';

  @override
  String get cozyFeedbackRug => 'A warm geometric rug';

  @override
  String get cozyCharacterLineHappy => 'Feeling good today!';

  @override
  String get cozyCharacterLineOutfit => 'Let\'s pick a new outfit';

  @override
  String get cozyCharacterLineDiary => 'Remember to write a diary';

  @override
  String get cozyFeedbackActionFailed => 'Something went wrong. Try again';

  @override
  String get cozyFeedbackMoved => 'Moved';

  @override
  String get cozyFeedbackOutOfBounds =>
      'You can only move inside the room grid';

  @override
  String get cozyFeedbackOccupied =>
      'Something is already here. Pick another spot';

  @override
  String get cozyFeedbackNotFound => 'That furniture wasn\'t found';

  @override
  String get cozyFeedbackFlipped => 'Facing flipped';

  @override
  String get cozyFeedbackLayoutReset => 'Default layout restored';

  @override
  String get cozyFeedbackLampOn => 'Warm lamp is on';

  @override
  String get cozyFeedbackLampOff => 'Warm lamp is off';

  @override
  String get cozySceneLoading => 'Loading the scene…';

  @override
  String get cozySceneLoadFailed => 'Couldn\'t load scene assets';

  @override
  String cozySceneSemanticsLabel(String items) {
    return 'CozyRoom bedroom scene: $items';
  }

  @override
  String cozySceneSemanticsJoin(String leading, String last) {
    return '$leading and $last';
  }

  @override
  String get cozySceneSemanticsSeparator => ', ';

  @override
  String get cozySceneFurnitureWardrobe => 'Wooden wardrobe';

  @override
  String get cozySceneFurnitureDeskDiary => 'Desk diary';

  @override
  String get cozySceneFurnitureDrawer => 'Drawer chest';

  @override
  String get cozySceneFurnitureBed => 'Bed';

  @override
  String get cozySceneFurnitureLamp => 'Warm lamp';

  @override
  String get cozySceneFurniturePlant => 'Plant';

  @override
  String get cozySceneFurnitureRug => 'Rug';

  @override
  String get cozySceneInteractiveSemantics =>
      'CozyRoom interactive bedroom scene';

  @override
  String cozySceneFurnitureLampOn(String name) {
    return '$name, on';
  }

  @override
  String cozySceneFurnitureLampOff(String name) {
    return '$name, off';
  }

  @override
  String get cozySceneCharacter => 'Bedroom character';

  @override
  String get cozyChestEmpty =>
      'No chests to open right now. Complete a focus session to earn one.';

  @override
  String get cozyChestFailed => 'Could not open the chest. Please try again.';

  @override
  String get cozyChestOpen => 'Open chest';

  @override
  String get cozyChestTitle => 'Open the surprise chest';

  @override
  String get cozyChestSubtitle => 'A small reward for living earnestly';

  @override
  String cozyChestCoins(int coins) {
    return '+$coins coins';
  }

  @override
  String get cozyChestWallet => 'Added to your bedroom wallet';

  @override
  String get cozyChestNewCollectible => 'You also unlocked a new collectible';

  @override
  String get cozyChestClaim => 'Claim reward';

  @override
  String get cozyCollectiblesTitle => 'Bedroom collectibles';

  @override
  String get cozyCollectiblesSubtitle =>
      'Drawer keepsakes and trail souvenirs · read-only';

  @override
  String get cozyCollectiblesLoadFailed => 'Couldn\'t load collectibles';

  @override
  String get cozyCollectiblesTrail => 'Trail souvenirs';

  @override
  String get cozyCollectiblesProgressTitle => 'Collection progress';

  @override
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  ) {
    return 'Bedroom $cozyOwned/$cozyTotal · Trail $trailOwned/$trailTotal';
  }

  @override
  String get cozyCollectiblesCozyUnlockHint => 'Unlock with coins';

  @override
  String get cozyCollectiblesTrailSectionHint =>
      'Read-only keepsakes from finished routes';

  @override
  String get cozyCollectibleOwned => 'Obtained';

  @override
  String get cozyCollectibleLocked => 'Not yet';

  @override
  String cozySouvenirSemantics(String name, String state) {
    return '$name, $state, trail souvenir, read-only';
  }

  @override
  String get cozySouvenirLockedTitle => 'Souvenir not unlocked';

  @override
  String cozySouvenirUnlockHint(String route) {
    return 'Finish “$route” to unlock';
  }

  @override
  String cozySouvenirLockedBody(String route) {
    return 'Once you finish “$route”, this souvenir joins your trail souvenirs.';
  }

  @override
  String get cozyCollectibleReadOnly => 'View only';

  @override
  String cozyCollectibleSemanticsUnlocked(String name) {
    return '$name, unlocked';
  }

  @override
  String cozyCollectibleSemanticsPrice(String name, int price) {
    return '$name, $price coins to unlock';
  }

  @override
  String cozyCollectiblePrice(int price) {
    return '$price coins to unlock';
  }

  @override
  String cozyCollectibleBalance(int coins) {
    return 'Balance $coins';
  }

  @override
  String get cozyCollectibleKeep => 'Keep it';

  @override
  String cozyCollectibleUnlockFor(int price) {
    return 'Spend $price coins to unlock';
  }

  @override
  String cozyCollectibleCoinsShort(int price) {
    return 'Not enough coins ($price)';
  }

  @override
  String cozyCollectibleUnlockedToast(String name) {
    return 'Unlocked $name';
  }

  @override
  String get cozyCollectibleAlreadyUnlocked =>
      'This collectible is already unlocked';

  @override
  String get cozyCollectibleInsufficientCoins => 'Not enough coins yet';

  @override
  String get cozyCollectibleNotFound => 'That collectible wasn\'t found';

  @override
  String get cozyCollectibleUnlockFailed => 'Unlock failed. Try again';

  @override
  String get cozyBaseTitle => 'Base';

  @override
  String get cozyBaseImmersiveOpen => 'View the room full screen';

  @override
  String get cozyBaseMenuOpen => 'Open more base options';

  @override
  String get cozyBaseRoomTitle => 'My room';

  @override
  String get cozyBaseEditTitle => 'Arrange room';

  @override
  String get cozyBaseImmersiveClose => 'Exit full screen';

  @override
  String get cozyBaseBuildClose => 'Exit arranging';

  @override
  String get cozyBaseResetCamera => 'Reset view';

  @override
  String get cozyBaseSelectFurniture => 'Select a piece of furniture';

  @override
  String get cozyBaseBuildHintNone =>
      'Tap a piece of furniture to move it on the grid or flip its facing.';

  @override
  String get cozyBaseBuildHintSelected =>
      'Tap the floor grid to move the selected furniture.';

  @override
  String get cozyBaseFlip => 'Flip facing';

  @override
  String get cozyBaseOverlayUnavailable =>
      'Use this entry from the base screen in the app';

  @override
  String get cozyBaseArchiveUnavailable =>
      'Open Trails from the bottom navigation';

  @override
  String get cozyBaseExploreUnavailable =>
      'Choose Explore from the bottom navigation';

  @override
  String get cozyBaseFocusUnavailable =>
      'Return to Journey from the bottom navigation to start focusing';

  @override
  String get cozyBaseResetConfirmTitle => 'Restore the default bedroom layout?';

  @override
  String get cozyBaseResetConfirmBody =>
      'Furniture positions, facing and lamp state return to their initial values.';

  @override
  String get cozyBaseResetConfirmAction => 'Restore default';

  @override
  String get cozyWardrobeTitle => 'My wardrobe';

  @override
  String get cozyWardrobeSubtitle =>
      'Live preview · outfits sync back to your room';

  @override
  String get cozyWardrobeCategoryLabel => 'Category';

  @override
  String get cozyWardrobeCategoryHat => 'Hats';

  @override
  String get cozyWardrobeCategoryHair => 'Hair';

  @override
  String get cozyWardrobeCategoryTop => 'Tops';

  @override
  String get cozyWardrobeCategoryBottom => 'Bottoms';

  @override
  String cozyWardrobeWearing(String name) {
    return '$name, wearing';
  }

  @override
  String cozyWardrobeEquipped(String name) {
    return 'Now wearing $name';
  }

  @override
  String get cozyWardrobeUpdateFailed =>
      'Couldn\'t change the outfit. Try again';

  @override
  String get cozyWardrobeLoadFailed => 'Couldn\'t load outfits';

  @override
  String get cozyBaseRecentTitle => 'Recent finds';

  @override
  String get cozyBaseCollectionTitle => 'My collection';

  @override
  String get cozyBaseCollectionBook => 'Collection book';

  @override
  String get cozyBaseArchiveFooter => 'See Trails for the full journey record';

  @override
  String get cozyBaseRecentEmptyTitle => 'No journey content yet';

  @override
  String get cozyBaseRecentEmptyBody =>
      'Finish a focus session and diaries, photos and encounters show up here.';

  @override
  String get cozyBaseMetricSouvenir => 'Souvenirs';

  @override
  String get cozyBaseUnitSouvenir => 'pcs';

  @override
  String get cozyBaseNoteSouvenir => 'Earned by finishing routes';

  @override
  String get cozyBaseMetricEncounter => 'Encounter postcards';

  @override
  String get cozyBaseUnitEncounter => 'pcs';

  @override
  String get cozyBaseNoteEncounter => 'Scenery met along the way';

  @override
  String get cozyBaseMetricAchievement => 'Achievements';

  @override
  String get cozyBaseNoteAchievement => 'Every step echoes';

  @override
  String get cozyBaseMetricPhotoJournal => 'Photos & journals';

  @override
  String cozyBasePhotoJournalUnit(int count) {
    return 'photos · $count journals';
  }

  @override
  String get cozyBaseNotePhotoJournal => 'See everything in Trails';

  @override
  String get cozyBaseFirstTrail => 'Choose a route';

  @override
  String get cozyBaseStartFocus => 'Start today\'s focus';

  @override
  String get cozyBasePanelCollapse =>
      'Collapse the recent and collection panel';

  @override
  String get cozyBasePanelExpand => 'Expand the recent and collection panel';

  @override
  String get cozyBaseRecentDateUnknown => 'Time pending';

  @override
  String cozyBaseRecentSemantics(String kind, String title, String date) {
    return '$kind: $title, $date';
  }

  @override
  String get cozyBaseRecentFallbackRoute => 'Journey keepsake';

  @override
  String get cozyBaseLoadPartial =>
      'Some journey content didn\'t load; showing what\'s already collected.';

  @override
  String get cozyBaseRecentJournal => 'Journey journal';

  @override
  String get cozyBaseRecentPhoto => 'Trail photos';

  @override
  String get cozyMenuTitle => 'Bedroom base shortcuts';

  @override
  String get cozyMenuSubtitle =>
      'CozyRoom bedroom features and the original FocusTrail base tools both start here.';

  @override
  String get cozyMenuSectionCozy => 'My bedroom';

  @override
  String get cozyMenuWardrobeSubtitle => 'Change hair, hats and outfits';

  @override
  String get cozyMenuCollectiblesSubtitle =>
      'Browse keepsakes or unlock collectibles';

  @override
  String get cozyMenuDiarySubtitle => 'Note today\'s small joys';

  @override
  String get cozyMenuFurnitureTitle => 'Furniture list';

  @override
  String get cozyMenuFurnitureSubtitle => 'Keyboard and screen reader shortcut';

  @override
  String get cozyMenuResetTitle => 'Restore the default bedroom layout';

  @override
  String get cozyMenuResetSubtitle =>
      'Put every piece of furniture back in place';

  @override
  String get cozyMenuSectionTrail => 'FocusTrail base tools';

  @override
  String get cozyMenuJournalSubtitle => 'Written notes from your journeys';

  @override
  String get cozyMenuPhotoTitle => 'Journey photos';

  @override
  String get cozyMenuPhotoSubtitle => 'Journey photos from Trails';

  @override
  String get cozyMenuSouvenirTitle => 'Souvenir collection';

  @override
  String get cozyMenuSouvenirSubtitle => 'Keepsakes from finished routes';

  @override
  String get cozyMenuEncounterTitle => 'Encounter postcards';

  @override
  String get cozyMenuEncounterSubtitle => 'Wildlife and scenery along the way';

  @override
  String get cozyMenuAchievementTitle => 'Achievement book';

  @override
  String get cozyMenuAchievementSubtitle => 'Focus and journey achievements';

  @override
  String get cozyMenuHandbookTitle => 'Base profile';

  @override
  String get cozyMenuHandbookSubtitle =>
      'Nickname, total focus, distance and base level';

  @override
  String get cozyMenuArchiveTitle => 'Trail archive';

  @override
  String get cozyMenuArchiveSubtitle => 'Closes this menu and opens Trails';

  @override
  String get cozyMenuShowLabels => 'Show furniture labels';

  @override
  String get cozyMenuShowLabelsSubtitle => 'Show furniture names in the scene';

  @override
  String cozyMenuFurniturePosition(int x, int y) {
    return 'Position $x, $y';
  }

  @override
  String get cozyDiaryTitle => 'Life diary';

  @override
  String get cozyDiarySubtitle => 'Life notes and trail diaries · read-only';

  @override
  String get cozyDiaryTrail => 'Trail diary';

  @override
  String get cozyDiaryLoadFailed => 'Couldn\'t load diaries';

  @override
  String get cozyDiaryWriteNew => 'Write a life diary';

  @override
  String get cozyDiaryFilterAll => 'All';

  @override
  String get cozyDiaryAllRoutes => 'All routes';

  @override
  String get cozyDiaryDateUnknown => 'Date unknown';

  @override
  String get cozyDiaryReadOnlyNote =>
      'Trail diaries are read-only here; manage them on their own page.';

  @override
  String get cozyDiaryNewTitle => 'New diary';

  @override
  String get cozyDiaryEditTitle => 'Edit diary';

  @override
  String get cozyDiaryEditorSubtitle =>
      'The body can\'t be empty. An empty title becomes “Untitled note”';

  @override
  String get cozyDiaryFieldTitle => 'Title';

  @override
  String get cozyDiaryTitlePlaceholder => 'Untitled note';

  @override
  String get cozyDiaryFieldContent => 'What happened today';

  @override
  String get cozyDiaryContentPlaceholder =>
      'Write down the little things you want to keep…';

  @override
  String get cozyDiarySave => 'Save diary';

  @override
  String get cozyDiarySaveHint => 'Write the body before saving';

  @override
  String get cozyDiarySavedToast => 'Diary saved';

  @override
  String get cozyDiaryUpdatedToast => 'Diary updated';

  @override
  String get cozyDiarySaveFailedToast => 'Couldn\'t save. Try again';

  @override
  String get cozyDiaryDeleteConfirmTitle => 'Delete this diary?';

  @override
  String cozyDiaryDeleteConfirmBody(String title) {
    return '“$title” can\'t be restored once deleted.';
  }

  @override
  String get cozyDiaryDeletedToast => 'Diary deleted';

  @override
  String get cozyDiaryDeleteFailedToast => 'Couldn\'t delete. Try again';

  @override
  String get cozyDiaryEmptyTrailTitle => 'No trail diaries yet';

  @override
  String get cozyDiaryEmptyTitle => 'No diaries here yet';

  @override
  String get cozyDiaryEmptyTrailBody =>
      'Record your focus journeys on the trail diary page';

  @override
  String get cozyDiaryEmptyBody => 'Write the story of today in your room';

  @override
  String get cozyDiaryWriteShort => 'Write diary';

  @override
  String cozyDiaryCozyCardSemantics(String title, String mood) {
    return '$title, $mood, edit life diary';
  }

  @override
  String cozyDiaryTrailCardSemantics(String title, String mood) {
    return '$title, trail diary, $mood, read-only';
  }

  @override
  String cozyDiaryDeleteLabel(String title) {
    return 'Delete $title';
  }

  @override
  String get cozyDiaryMoodHappy => 'Happy';

  @override
  String get cozyDiaryMoodCalm => 'Calm';

  @override
  String get cozyDiaryMoodInspired => 'Inspired';

  @override
  String get cozyDiaryMoodJoy => 'Small joy';

  @override
  String get mapOfflineIllustration =>
      'Offline preview · Route and timer keep running';

  @override
  String get mapOfflineMode => 'Offline mode · Route and timer keep running';

  @override
  String get mapGlobalOverview => 'Global view';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String mapTeammateLabelResting(String name) {
    return '$name · Resting';
  }

  @override
  String mapTeammateLabelOffline(String name) {
    return '$name · Offline';
  }

  @override
  String mapTeammateLabelJoined(String name) {
    return '$name · Just joined';
  }

  @override
  String get mapRegionChina => 'China';

  @override
  String get mapRegionJapan => 'Japan';

  @override
  String get mapRegionNorthAmerica => 'North America';

  @override
  String get mapRegionEurope => 'Europe';

  @override
  String get mapRegionOceania => 'Oceania';

  @override
  String get mapRegionSouthAmerica => 'South America';

  @override
  String get mapRegionAfrica => 'Africa';

  @override
  String get mapRegionHimalaya => 'Himalaya';

  @override
  String get partyAvatarSemantics => 'Hiker avatar';

  @override
  String get posterPartyLabel => 'GROUP PHOTO · PARTY TREK';

  @override
  String posterPartyMeta(String date, int count, String km) {
    return '$date  ·  $count hikers  ·  ${km}km';
  }

  @override
  String posterPartyProgress(String pct) {
    return 'Party distance · Party progress $pct%';
  }

  @override
  String posterPartyFooter(String distance) {
    return 'Today, your party walked $distance';
  }

  @override
  String get posterPartyFailed => 'Couldn\'t create the group poster';

  @override
  String posterPostcardCollector(String nickname) {
    return 'Collected by $nickname';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '$month/$day/$year';
  }

  @override
  String get posterPostcardFailed => 'Couldn\'t create the postcard';

  @override
  String posterShareFocus(int minutes, String pct) {
    return 'Focused $minutes min · Route progress $pct%';
  }

  @override
  String get posterShareFailed => 'Couldn\'t create the poster';

  @override
  String posterElevationTitle(int min, int max) {
    return 'Elevation · ${min}m – ${max}m';
  }

  @override
  String posterElevationGain(int gain) {
    return '+${gain}m ascent';
  }

  @override
  String get cozyCollectibleRocketName => 'Low-poly rocket';

  @override
  String get cozyCollectibleRocketCategory => 'Desk ornament';

  @override
  String get cozyCollectibleRocketDescription =>
      'A red-and-white geometric rocket — a childhood dream kept on the drawer\'s first shelf.';

  @override
  String get cozyCollectibleCatName => 'Geometric lucky cat';

  @override
  String get cozyCollectibleCatCategory => 'Lucky charm';

  @override
  String get cozyCollectibleCatDescription =>
      'A cream-white kitten built from six triangles, quietly watching the bedroom.';

  @override
  String get cozyCollectibleVinylName => 'Clear-sky vinyl';

  @override
  String get cozyCollectibleVinylCategory => 'Musical memory';

  @override
  String get cozyCollectibleVinylDescription =>
      'The sleeve carries a 45° wave line — made for listening by the lamp at night.';

  @override
  String get cozyCollectibleCameraName => 'Vintage film camera';

  @override
  String get cozyCollectibleCameraCategory => 'Travel keepsake';

  @override
  String get cozyCollectibleCameraDescription =>
      'A coral-orange low-poly camera for the good-weather days of ordinary life.';

  @override
  String get cozyCollectibleGlobeName => 'Crystal snow globe';

  @override
  String get cozyCollectibleGlobeCategory => 'Curious trinket';

  @override
  String get cozyCollectibleGlobeDescription =>
      'A small glass globe that swirls with geometric snowflakes when you shake it.';

  @override
  String get cozyCollectibleTrophyName => 'Little sunshine cup';

  @override
  String get cozyCollectibleTrophyCategory => 'Achievement badge';

  @override
  String get cozyCollectibleTrophyDescription =>
      'For the you who logs every mood and keeps the little room tidy.';

  @override
  String get cozyCollectibleCactusName => 'Mini cactus';

  @override
  String get cozyCollectibleCactusCategory => 'Plant specimen';

  @override
  String get cozyCollectibleCactusDescription =>
      'A low-poly spiked ball in a clay pot that almost never needs watering.';

  @override
  String get cozyCollectibleCompassName => 'Brass compass';

  @override
  String get cozyCollectibleCompassCategory => 'Explorer\'s collection';

  @override
  String get cozyCollectibleCompassDescription =>
      'Wherever you go, the needle brings you back to your cozy nook.';

  @override
  String get cozyOutfitHatNone => 'No hat';

  @override
  String get cozyOutfitHatBeanieCoral => 'Coral beanie';

  @override
  String get cozyOutfitHatCapSky => 'Sky baseball cap';

  @override
  String get cozyOutfitHatCrownGold => 'Mini crown';

  @override
  String get cozyOutfitHatBeretMint => 'Mint beret';

  @override
  String get cozyOutfitHairBobBrown => 'Chestnut bob';

  @override
  String get cozyOutfitHairSunnyBlonde => 'Sunny blonde';

  @override
  String get cozyOutfitHairInkBlack => 'Ink-black crop';

  @override
  String get cozyOutfitHairBerryPink => 'Berry pink';

  @override
  String get cozyOutfitTopCoral => 'Vivid coral';

  @override
  String get cozyOutfitTopSky => 'Sky-blue hoodie';

  @override
  String get cozyOutfitTopSunny => 'Lemon cream tee';

  @override
  String get cozyOutfitTopMint => 'Fresh mint';

  @override
  String get cozyOutfitTopLavender => 'Taro purple knit';

  @override
  String get cozyOutfitBottomDenim => 'Classic denim';

  @override
  String get cozyOutfitBottomCharcoal => 'Minimal charcoal';

  @override
  String get cozyOutfitBottomKhaki => 'Warm sand khaki';

  @override
  String get cozyOutfitBottomCream => 'Cream white';

  @override
  String planReminderTitle(String tag) {
    return '🌿 Time to head out · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes min. Tap to start focusing.';
  }

  @override
  String get cozyDiaryUntitled => 'Untitled note';

  @override
  String focusMomentWhisper(String place) {
    return 'Paused at $place · snapped a photo, jotted a few lines (view after the session)';
  }
}
