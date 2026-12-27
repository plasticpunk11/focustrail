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
  String get tabJournal => 'Journal';

  @override
  String get journalHubTitle => 'Travelogue';

  @override
  String journalSectionPages(int count) {
    return 'Pages ($count)';
  }

  @override
  String get journalSectionAchievements => 'Achievements';

  @override
  String get journalCreate => 'Create';

  @override
  String get journalContinueDraft => 'Continue draft';

  @override
  String get journalNewPage => 'New page';

  @override
  String get journalEditPage => 'Edit page';

  @override
  String get journalDeletePage => 'Delete page';

  @override
  String get journalDeletePageTitle => 'Delete this journal page?';

  @override
  String get journalDeletePageMessage =>
      'This cannot be undone. Earned achievements and creative totals will be kept.';

  @override
  String get journalSaving => 'Saving';

  @override
  String get journalSave => 'Save';

  @override
  String get journalSaved => 'Added to your master book';

  @override
  String get journalSaveFailed => 'Could not save. Try again.';

  @override
  String get journalDraftSaveFailed =>
      'Could not save the draft. Check available storage.';

  @override
  String get journalDiscardTitle => 'Discard unsaved changes?';

  @override
  String get journalDiscardMessage =>
      'You can save to your master book before leaving. The auto-saved draft remains until your next save.';

  @override
  String get journalDiscard => 'Discard';

  @override
  String get journalContinueEditing => 'Keep editing';

  @override
  String get journalUndo => 'Undo';

  @override
  String get journalRedo => 'Redo';

  @override
  String get journalNoPages => 'No saved pages yet';

  @override
  String journalPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get journalPreviousPage => 'Previous page';

  @override
  String get journalNextPage => 'Next page';

  @override
  String get journalToolTrip => 'Trip';

  @override
  String get journalToolTemplate => 'Layout';

  @override
  String get journalToolSticker => 'Stickers';

  @override
  String get journalToolFrame => 'Frame';

  @override
  String get journalToolBrush => 'Brush';

  @override
  String get journalToolStyle => 'Style';

  @override
  String get journalSelectRoute => 'Choose a route';

  @override
  String get journalRoutePending => 'Not started';

  @override
  String get journalRemix => 'Shuffle';

  @override
  String get journalSameLayoutCycle => 'Restyle layout';

  @override
  String journalStyleVariantCount(int current) {
    return 'Style $current/3';
  }

  @override
  String get journalGenreMapGuide => 'Map guide';

  @override
  String get journalGenreEditorial => 'Editorial';

  @override
  String get journalGenreFilm => 'Film';

  @override
  String get journalGenreScrapbook => 'Scrapbook';

  @override
  String journalPhotoCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get journalHasMapBadge => 'Map';

  @override
  String get journalPaper => 'Paper';

  @override
  String get journalFrame => 'Frame';

  @override
  String get journalRotateLeft => 'Rotate left';

  @override
  String get journalRotateRight => 'Rotate right';

  @override
  String get journalLayerUp => 'Bring forward';

  @override
  String get journalLayerDown => 'Send backward';

  @override
  String get journalDeleteElement => 'Delete element';

  @override
  String get journalEditText => 'Edit text';

  @override
  String get journalTextTitle => 'Title';

  @override
  String get journalTextSubtitle => 'Subtitle';

  @override
  String get journalTextBody => 'Body';

  @override
  String get journalTextCaption => 'Text';

  @override
  String get journalTextMeta => 'Small text / date and place';

  @override
  String get journalHeading => 'Heading';

  @override
  String get journalOk => 'Done';

  @override
  String get journalBrushPen => 'Pen';

  @override
  String get journalBrushHighlighter => 'Highlighter';

  @override
  String get journalBrushUndo => 'Undo stroke';

  @override
  String get journalBrushClear => 'Clear strokes';

  @override
  String get journalPhotos => 'Route photos';

  @override
  String get journalRouteImageHint =>
      'Route reference images, not photos from this trip';

  @override
  String get journalReplacePhoto => 'Replace photo';

  @override
  String get journalAddPhoto => 'Add photo';

  @override
  String get journalLockedReward => 'Unlock by claiming its achievement';

  @override
  String journalLockedRewardCondition(String title, String condition) {
    return 'Claim “$title” to unlock: $condition';
  }

  @override
  String get journalLoadingRoutes => 'Loading routes…';

  @override
  String get journalLoadFailed => 'Could not load journal';

  @override
  String journalCorruptedPages(int count) {
    return '$count damaged page(s) were skipped';
  }

  @override
  String get journalAchDomainFocus => 'Focus depth';

  @override
  String get journalAchDomainRhythm => 'Rhythm';

  @override
  String get journalAchDomainRoute => 'Routes';

  @override
  String get journalAchDomainCollection => 'Collection & journal';

  @override
  String get journalAchClaim => 'Claim';

  @override
  String get journalAchClaimed => 'Claimed';

  @override
  String get journalAchGoUse => 'Use reward';

  @override
  String journalAchProgress(String current, int target) {
    return '$current / $target';
  }

  @override
  String get journalTravelerRankTrail01 => 'First Trail Traveler';

  @override
  String get journalTravelerRankVoyager06 => 'Mountain Path Wanderer';

  @override
  String get journalTravelerRankRanger12 => 'Forest Ranger';

  @override
  String get journalTravelerRankSummit24 => 'Mountain & Sea Traveler';

  @override
  String get journalAchFirstStepTitle => 'First Step';

  @override
  String get journalAchFirstStepDesc => 'Complete your first focus session.';

  @override
  String get journalAchTenHoursTitle => 'Ten Hours on the Trail';

  @override
  String get journalAchTenHoursDesc =>
      'Accumulate 600 effective focus minutes.';

  @override
  String get journalAchZeroDistractTitle => 'Still Water';

  @override
  String get journalAchZeroDistractDesc =>
      'Complete 5 distraction-free sessions.';

  @override
  String get journalAchFiftyMinutesTitle => 'In One Breath';

  @override
  String get journalAchFiftyMinutesDesc =>
      'Reach 50 effective minutes in one session.';

  @override
  String get journalAchNinetyZenTitle => 'Deep Forest';

  @override
  String get journalAchNinetyZenDesc =>
      'Stay distraction-free for at least 90 minutes in one session.';

  @override
  String get journalAchDayFourHoursTitle => 'A Day in the Mountains';

  @override
  String get journalAchDayFourHoursDesc =>
      'Accumulate 240 effective minutes in one local day.';

  @override
  String get journalAchFiftySessionsTitle => 'Keep Walking';

  @override
  String get journalAchFiftySessionsDesc => 'Complete 50 focus sessions.';

  @override
  String get journalAchThreeDayStreakTitle => 'Three Days';

  @override
  String get journalAchThreeDayStreakDesc =>
      'Reach a historical longest streak of 3 active days.';

  @override
  String get journalAchSevenDayStreakTitle => 'Seven Days on the Trail';

  @override
  String get journalAchSevenDayStreakDesc =>
      'Reach a historical longest streak of 7 active days.';

  @override
  String get journalAchFiveDaysWeekTitle => 'Five in a Week';

  @override
  String get journalAchFiveDaysWeekDesc =>
      'Be active on 5 days within any 7-day window.';

  @override
  String get journalAchDawnFocusTitle => 'Dawn Departure';

  @override
  String get journalAchDawnFocusDesc =>
      'Complete a session between 05:00 and 08:00.';

  @override
  String get journalAchNightFocusTitle => 'Night Journey';

  @override
  String get journalAchNightFocusDesc =>
      'Complete a session between 22:00 and 02:00.';

  @override
  String get journalAchFirstFinishTitle => 'First Arrival';

  @override
  String get journalAchFirstFinishDesc =>
      'Finish your first real hiking route.';

  @override
  String get journalAchThreePeaksTitle => 'Ridge Wanderer';

  @override
  String get journalAchThreePeaksDesc =>
      'Finish 3 routes or save pages for 3 routes.';

  @override
  String get journalAchHundredKmTitle => 'A Hundred Kilometers';

  @override
  String get journalAchHundredKmDesc => 'Accumulate 100 km of trekking.';

  @override
  String get journalAchRouteRevisitTitle => 'Old Paths, New Meetings';

  @override
  String get journalAchRouteRevisitDesc => 'Finish the same route 5 times.';

  @override
  String get journalAchRouteSingleRunTitle => 'All at Once';

  @override
  String get journalAchRouteSingleRunDesc =>
      'Cover a route\'s full distance in one focus session.';

  @override
  String get journalAchFiveRoutesTitle => 'Five Paths';

  @override
  String get journalAchFiveRoutesDesc => 'Finish 5 different routes.';

  @override
  String get journalAchThousandKmTitle => 'A Thousand Li';

  @override
  String get journalAchThousandKmDesc => 'Accumulate 1000 km of trekking.';

  @override
  String get journalAchTenStrokesTitle => 'Traces of Ink';

  @override
  String get journalAchTenStrokesDesc => 'Draw 10 brush strokes in the studio.';

  @override
  String get journalAchThreeExportsTitle => 'Pages Sent Afar';

  @override
  String get journalAchThreeExportsDesc =>
      'Successfully export journal images 3 times.';

  @override
  String get journalAchFirstJournalTitle => 'First Words';

  @override
  String get journalAchFirstJournalDesc => 'Save your first journal page.';

  @override
  String get journalAchTenJournalsTitle => 'Mountain Diary';

  @override
  String get journalAchTenJournalsDesc => 'Save 10 journal pages.';

  @override
  String get journalAchTenPhotosTitle => 'Light and Shadow';

  @override
  String get journalAchTenPhotosDesc => 'Include 10 photos across saved pages.';

  @override
  String get journalExportBook => 'Export book as long image';

  @override
  String get journalExportSuccess => 'Journal image saved';

  @override
  String get journalExportFailed => 'Export failed. Try again.';

  @override
  String get journalExporting => 'Exporting…';

  @override
  String get journalBookExportTitle => 'Wandernote Master Book';

  @override
  String journalBookExportSubtitle(int count) {
    return '$count travel pages';
  }

  @override
  String get journalGenHighlightsTitle => 'Highlights';

  @override
  String get journalGenHike => 'Hike';

  @override
  String get journalGenSlowNote => 'Pack supplies and take it slow~';

  @override
  String journalGenWeatherSlowNote(String weather) {
    return '$weather, take it slow~';
  }

  @override
  String journalGenRouteDistance(String km, int elevation) {
    return '$km km · $elevation m ascent';
  }

  @override
  String journalGenBestSeason(String season) {
    return 'Best season: $season';
  }

  @override
  String journalGenTotalDistance(String km, int elevation) {
    return '$km km total · $elevation m elevation gain';
  }

  @override
  String journalGenViaMilestones(String milestones) {
    return 'Via $milestones';
  }

  @override
  String get journalGenMilestoneSeparator => ', ';

  @override
  String journalGenDifficultyCaption(int difficulty, String km, int elevation) {
    return 'Difficulty $difficulty/5 · $km km · $elevation m ascent.';
  }

  @override
  String journalGenFallbackQuote(int days, String theme) {
    return '$days days · $theme, worth taking the slow road.';
  }

  @override
  String journalGenFieldAtlasDay(String distance) {
    return 'Trail route · $distance';
  }

  @override
  String get journalGenNightEdition => 'NIGHT EDITION · Night Issue';

  @override
  String get journalGenTravelEssay => 'TRAVEL ESSAY · Field Notes';

  @override
  String journalGenTimelineDay(String day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get journalTplRouteGuide => 'Route Guide';

  @override
  String get journalTplRouteGuideDesc => 'Route map + two photos + highlights';

  @override
  String get journalTplFieldAtlas => 'Field Sketchbook';

  @override
  String get journalTplFieldAtlasDesc =>
      'Large map + one photo + daily schedule';

  @override
  String get journalTplEditorial => 'Editorial Two-Column';

  @override
  String get journalTplEditorialDesc =>
      'Large format + long essay · no stickers';

  @override
  String get journalTplGallery => 'Minimal Triptych';

  @override
  String get journalTplGalleryDesc =>
      'Three-photo whitespace grid · concise captions';

  @override
  String get journalTplFilm => '35mm Darkroom Film';

  @override
  String get journalTplFilmDesc =>
      'Dark negatives + three-frame filmstrip + ticket stub';

  @override
  String get journalTplPostcard => 'Airmail Postcard';

  @override
  String get journalTplPostcardDesc => 'Stamped postcard + kraft-paper note';

  @override
  String get journalTplPolaroid => 'Polaroid Collage';

  @override
  String get journalTplPolaroidDesc =>
      'Three tilted photos + sticky notes + little stars';

  @override
  String get journalTplQuad => 'Four-Frame Photo Wall';

  @override
  String get journalTplQuadDesc => 'Four mixed frames + ticket + doodles';

  @override
  String get journalTplTimeline => 'Slow Days Timeline';

  @override
  String get journalTplTimelineDesc =>
      'Timeline + two photos + handwritten notes';

  @override
  String get journalMix1p => '1 Photo · Long-Form Pictorial';

  @override
  String get journalMix1pDesc => 'One hero photo with a long essay';

  @override
  String get journalMix2p => '2 Photos · Route Guide';

  @override
  String get journalMix2pDesc =>
      'Illustrated map with two photos and highlights';

  @override
  String get journalMix3p => '3 Photos · Light Notes';

  @override
  String get journalMix3pDesc => 'Three-photo collage with notes and tickets';

  @override
  String get journalMix4p => '4 Photos · Four-Frame Wall';

  @override
  String get journalMix4pDesc =>
      'Four moments from the journey with concise captions';

  @override
  String get journalVarMintJournal => 'Mint Journal';

  @override
  String get journalVarKraftRetro => 'Kraft Retro';

  @override
  String get journalVarSageGuide => 'Sage Guide';

  @override
  String get journalVarSageAtlas => 'Sage Atlas';

  @override
  String get journalVarCreamMirror => 'Cream Mirror';

  @override
  String get journalVarNewsNotes => 'Newspaper Notes';

  @override
  String get journalVarNewsDay => 'Newspaper Daylight';

  @override
  String get journalVarDarkIssue => 'Dark Issue';

  @override
  String get journalVarLinenGrid => 'Linen Grid';

  @override
  String get journalVarWhiteGallery => 'White Gallery';

  @override
  String get journalVarDarkGallery => 'Dark Gallery';

  @override
  String get journalVarNewsInstant => 'Warm Polaroid';

  @override
  String get journalVarDarkRoom => 'Darkroom Black';

  @override
  String get journalVarKraftProof => 'Kraft Proof';

  @override
  String get journalVarWhitePrint => 'White Print';

  @override
  String get journalVarKraftAir => 'Kraft Airmail';

  @override
  String get journalVarCreamMail => 'Cream Letter';

  @override
  String get journalVarMintBreeze => 'Mint Breeze';

  @override
  String get journalVarCreamCollage => 'Cream Collage';

  @override
  String get journalVarMintMirror => 'Mint Mirror';

  @override
  String get journalVarKraftMail => 'Kraft Letter';

  @override
  String get journalVarCreamQuad => 'Cream Four-Frame';

  @override
  String get journalVarDarkWall => 'Darkroom Film Wall';

  @override
  String get journalVarSageMix => 'Sage Mix';

  @override
  String get journalVarMintSchedule => 'Mint Schedule';

  @override
  String get journalVarCreamSymmetry => 'Cream Symmetry';

  @override
  String get journalVarNewsDocumentary => 'Documentary Newsprint';

  @override
  String get journalPaperMintDots => 'Mint Dots';

  @override
  String get journalPaperCreamDots => 'Cream Dots';

  @override
  String get journalPaperKraftDots => 'Kraft Dots';

  @override
  String get journalPaperLinenGrid => 'Linen Grid';

  @override
  String get journalPaperDarkFilm => 'Darkroom Black';

  @override
  String get journalPaperSageMatte => 'Sage';

  @override
  String get journalPaperNewsprint => 'Newsprint';

  @override
  String get journalPaperParchmentMap => 'Parchment Map';

  @override
  String get journalPaperCyanotypeStar => 'Cyanotype Starry Night';

  @override
  String get journalPaperSakuraLetter => 'Sakura Letter Paper';

  @override
  String get journalFontHandwriting => 'Handwritten';

  @override
  String get journalFontLiterary => 'Literary';

  @override
  String get journalFontPlayful => 'Playful';

  @override
  String get journalFontRetro => 'Retro';

  @override
  String get journalFramePolaroid => 'Polaroid';

  @override
  String get journalFrameWashiTape => 'Washi Tape';

  @override
  String get journalFrameRoundClip => 'Circle Crop';

  @override
  String get journalFrameDieCut => 'Die-Cut White Border';

  @override
  String get journalFrameFilmStrip => 'Filmstrip';

  @override
  String get journalFramePostcard => 'Airmail Postcard';

  @override
  String get journalFrameEditorialMat => 'Editorial Mat';

  @override
  String get journalTapeYellowDots => 'Yellow Dots';

  @override
  String get journalTapeBlueStripes => 'Blue Stripes';

  @override
  String get journalTapeSageKraft => 'Sage';

  @override
  String get journalTapeCrimsonGingham => 'Red Gingham';

  @override
  String get journalDoodleHeart => 'Heart';

  @override
  String get journalDoodleStar => 'Star';

  @override
  String get journalDoodleArrow => 'Arrow';

  @override
  String get journalDoodleCompass => 'Compass';

  @override
  String get journalDoodleSpark => 'Sparkle';

  @override
  String get journalDoodlePin => 'Location Pin';

  @override
  String get journalDoodleWaxSeal => 'Wax Seal';

  @override
  String get journalDoodleBoardingPass => 'Boarding Pass';

  @override
  String get journalDoodleDaisy => 'Daisy';

  @override
  String get journalDoodlePostPigeon => 'Carrier Pigeon';

  @override
  String get journalDoodleStarOrbit => 'Star Orbit';

  @override
  String get journalExportPng => 'Export current page';

  @override
  String get journalBrushWidthFine => 'Fine';

  @override
  String get journalBrushWidthMedium => 'Medium';

  @override
  String get journalBrushWidthBold => 'Bold';

  @override
  String get tabArchive => 'Footprints';

  @override
  String get focusDefaultTagName => 'Focus';

  @override
  String notificationFocusTargetBody(int minutes) {
    return 'You completed $minutes minutes of focus. Tap to wrap up or keep going.';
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
  String explorePaceMain(int meters) {
    return 'Focus 1 minute, advance $meters m';
  }

  @override
  String get explorePaceSub =>
      'Split across sessions · progress saves automatically';

  @override
  String exploreBestSeason(String season) {
    return 'Best season: $season';
  }

  @override
  String get exploreTrailPreview => 'Route track';

  @override
  String exploreMilestonesCount(int count) {
    return 'Milestones ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return 'Cover photo: $credit';
  }

  @override
  String exploreFocusCost(String duration) {
    return '$duration of focus';
  }

  @override
  String exploreGainAndMax(int max) {
    return 'Total ascent · max $max m';
  }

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
  String get exploreGoUnlock => 'Unlock route';

  @override
  String get exploreYouAreHere => 'You are here';

  @override
  String exploreProfileSemantics(String walked, String total, int max) {
    return 'Elevation profile, walked $walked of $total, highest $max m';
  }

  @override
  String get exploreYourJourney => 'Your journey';

  @override
  String exploreNextStopFocus(String name, String duration) {
    return 'Next: $name · $duration of focus to go';
  }

  @override
  String exploreFocusRemaining(String duration) {
    return '$duration of focus to go';
  }

  @override
  String get exploreFinished => 'Completed';

  @override
  String exploreFinishedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Completed · $dateString';
  }

  @override
  String get exploreFocusTotalLabel => 'Total focus';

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
  String exploreAltitudeRisk(int ele) {
    return 'Highest point $ele m — risk of altitude sickness; allow time to acclimatize on real hikes.';
  }

  @override
  String get exploreUnlockPro => 'Free with Pro';

  @override
  String exploreUnlockPrice(String price) {
    return 'Unlock this route ¥$price';
  }

  @override
  String get exploreHikeAgain => 'Walk this route again';

  @override
  String exploreResumeFromCheckpoint(String distance) {
    return 'Resume · $distance walked';
  }

  @override
  String get exploreStartFromHere => 'Start this trek';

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
  String get settlementContinueSouvenir => 'Open the travelogue';

  @override
  String get settlementBackHome => 'Back home';

  @override
  String get settlementAgain => 'Again';

  @override
  String get settlementGenerateShareCard => 'Create share card';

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
    return '$duration · $count sessions';
  }

  @override
  String get archiveEmptyStartTitle => 'Start with your first session';

  @override
  String get archiveEmptyStartDescription =>
      'Once you finish a session, your trends, rhythm and consistency appear here.';

  @override
  String get archiveEmptyRangeDescription =>
      'Choose another period, or start focusing.';

  @override
  String get archiveStartFocus => 'Start focusing';

  @override
  String get archiveClearTagFilter => 'Clear filter';

  @override
  String get archiveRangeDay => 'Day';

  @override
  String get archiveRangeWeek => 'Week';

  @override
  String get archiveRangeMonth => 'Month';

  @override
  String archivePeriodFocus(String period) {
    return '$period focus';
  }

  @override
  String get archiveTodayFocus => 'Today\'s focus';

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
  String get archiveNoPreviousComparison => 'No previous comparison';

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
  String archiveHoursSubtitle(int count) {
    return 'By start time · Based on $count sessions, for reflection only';
  }

  @override
  String archiveHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get archiveTrendTitle => 'Focus rhythm';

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
  String get archiveTagTitle => 'Where time went';

  @override
  String get archiveTagStudy => 'Study';

  @override
  String get archiveTagRead => 'Reading';

  @override
  String get archiveTagWrite => 'Writing';

  @override
  String get archiveTagSubtitle => 'Tap a tag to filter';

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
  String archiveBackToCurrent(String period) {
    return 'Back to $period';
  }

  @override
  String get archiveBackToThisWeek => 'Back to this week';

  @override
  String get archiveCurrentToday => 'today';

  @override
  String get archiveCurrentWeek => 'this week';

  @override
  String get archiveCurrentMonth => 'this month';

  @override
  String get archivePeriodSemantics => 'Browsing granularity';

  @override
  String get archiveCustomPeriodTab => 'Custom';

  @override
  String archivePeriodDot(String period, String range) {
    return '$period · $range';
  }

  @override
  String get archivePreviousPeriod => 'Previous period';

  @override
  String get archiveNextPeriod => 'Next period';

  @override
  String get archiveOpenDatePicker => 'Choose date range';

  @override
  String get archiveWeekdayMondayFull => 'Mon';

  @override
  String get archiveWeekdayTuesdayFull => 'Tue';

  @override
  String get archiveWeekdayWednesdayFull => 'Wed';

  @override
  String get archiveWeekdayThursdayFull => 'Thu';

  @override
  String get archiveWeekdayFridayFull => 'Fri';

  @override
  String get archiveWeekdaySaturdayFull => 'Sat';

  @override
  String get archiveWeekdaySundayFull => 'Sun';

  @override
  String archiveYearMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String archiveFullDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String archiveDayOnly(int day) {
    return '$day';
  }

  @override
  String archiveDayRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String archiveShortMonthDay(int month, int day) {
    return '$month/$day';
  }

  @override
  String archiveCustomRangeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get archivePickerDayTitle => 'Select a date';

  @override
  String get archivePickerWeekTitle => 'Select a week';

  @override
  String get archivePickerMonthTitle => 'Select a month';

  @override
  String get archivePickerRangeTitle => 'Select a date range';

  @override
  String get archivePickerPrevMonth => 'Previous month';

  @override
  String get archivePickerNextMonth => 'Next month';

  @override
  String get archivePickerPrevYear => 'Previous year';

  @override
  String get archivePickerNextYear => 'Next year';

  @override
  String get archivePickerToday => 'Today';

  @override
  String get archivePickerThisWeek => 'This week';

  @override
  String get archivePickerThisMonth => 'This month';

  @override
  String get archivePickerLast7Days => 'Last 7 days';

  @override
  String get archivePickerLast30Days => 'Last 30 days';

  @override
  String get archivePickerReselect => 'Reset';

  @override
  String get archivePickerMaxDaysHint => 'Select up to 366 days';

  @override
  String get archivePickerMinDaysHint => 'For a single day, use the Day view';

  @override
  String archivePickerConfirmDays(int count) {
    return 'View $count days';
  }

  @override
  String archivePickerDaySemantics(String date, String weekday) {
    return '$date, $weekday';
  }

  @override
  String archivePickerWeekRangeSemantics(String range) {
    return 'Select the week of $range';
  }

  @override
  String archivePickerDisabledSemantics(String date) {
    return '$date unavailable';
  }

  @override
  String archivePickerSelectedStartSemantics(String date) {
    return 'Start date $date';
  }

  @override
  String archivePickerSelectedEndSemantics(String date) {
    return 'End date $date';
  }

  @override
  String archivePickerInRangeSemantics(String date) {
    return 'Date in range $date';
  }

  @override
  String archiveComparePrefix(String previous) {
    return 'vs. $previous';
  }

  @override
  String archiveCompareSame(String previous) {
    return 'Same as $previous';
  }

  @override
  String get archivePreviousYesterdaySameTime => 'yesterday at this time';

  @override
  String get archivePreviousDay => 'the previous day';

  @override
  String get archivePreviousWeekSameTime => 'last week at this time';

  @override
  String get archivePreviousWeek => 'the previous week';

  @override
  String get archivePreviousMonthSameTime => 'last month at this time';

  @override
  String get archivePreviousMonth => 'the previous month';

  @override
  String archivePreviousDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count previous days',
      one: '1 previous day',
    );
    return '$_temp0';
  }

  @override
  String archiveHeroInsight(String label, String window) {
    return 'Most focused on $label, usually starting between $window';
  }

  @override
  String archiveHeroInsightToday(String range, String window) {
    return 'Today $range was most focused, usually starting between $window';
  }

  @override
  String archiveHeroInsightNoWindow(String label) {
    return 'Most focused on $label';
  }

  @override
  String archiveHeroInsightEmptyWindow(String window) {
    return 'Usually starting between $window';
  }

  @override
  String archiveViewTheseRecords(int count) {
    return 'View $count sessions';
  }

  @override
  String get archiveHeroZeroDistraction => 'Distraction-free';

  @override
  String archiveHeroRatio(int clean, int total) {
    return '$clean / $total sessions';
  }

  @override
  String archiveTrendMetaPeak(String label, int minutes) {
    return 'Peak: $label · $minutes min';
  }

  @override
  String archiveTrendMetaPeakWeek(String label, int minutes) {
    return '$label is this week\'s peak · $minutes min';
  }

  @override
  String archiveTrendMetaPeakMonth(String label, int minutes) {
    return '$label is this month\'s peak · $minutes min';
  }

  @override
  String archiveTrendMetaSelected(String label, int minutes, int count) {
    return '$label · $minutes min · $count sessions';
  }

  @override
  String archiveTagFilteredSubtitle(String tag) {
    return 'Filtered to “$tag” · Tap again to clear';
  }

  @override
  String archiveFilterBanner(String tag) {
    return 'Only “$tag”';
  }

  @override
  String archiveHoursEnough(String window) {
    return 'Usually starts between $window';
  }

  @override
  String get archiveHoursNotEnough =>
      'Not enough records yet to summarize a rhythm';

  @override
  String get archiveHeatmapSectionTitle => 'Long-term consistency';

  @override
  String get archiveHeatmapSectionSubtitle => 'Up to the selected period';

  @override
  String archiveHeatmapSubtitleUntil(String date) {
    return '16 weeks up to $date · Each square is a day';
  }

  @override
  String archiveHeatmapFilteredPrefix(String tag) {
    return 'Only “$tag” · ';
  }

  @override
  String get archiveHeatmapDetailNoRecords => 'No focus sessions on this day';

  @override
  String archiveHeatmapDetail(String date, int minutes, int count) {
    return '$date · $minutes min · $count sessions';
  }

  @override
  String get archiveHeatmapViewDayRecords => 'View records';

  @override
  String archiveHeatCellDisabledSemantics(String date) {
    return '$date unavailable';
  }

  @override
  String get archiveFirstRunValue1 => 'See where your focus time goes';

  @override
  String get archiveFirstRunValue2 => 'Revisit any day, week or month';

  @override
  String get archiveFirstRunValue3 => 'Track long-term consistency';

  @override
  String archiveEmptyRangeTitle(String period) {
    return 'No focus sessions in $period';
  }

  @override
  String get archiveEmptyCustomTitle =>
      'No focus sessions in the selected range';

  @override
  String archiveEmptyFilteredTitle(String tag) {
    return 'No “$tag” sessions in this range';
  }

  @override
  String get archiveViewLatestRecords => 'View latest records';

  @override
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  ) {
    return '$date ($weekday) · $duration · $count sessions';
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
  String get storeTitle => 'Trail shop';

  @override
  String get storeFreeModeTitle => 'All routes are free';

  @override
  String get storeFreeModeBody =>
      'This version has no in-app purchases. All routes and Pro features are free to use.';

  @override
  String get storeFreeModeBadge => 'FREE';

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
  String get settingsClearAllMessage => 'Erase all journey data?';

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
  String get onboardingCoverTitle =>
      'A little less noise,\none more step into the wild.';

  @override
  String get onboardingCoverBody =>
      'A journal that walks with you. Every focus session becomes a page on the trail.';

  @override
  String get onboardingCoverFootnote => 'No sign-up · No location tracking';

  @override
  String get onboardingCoverVolume => 'Volume one';

  @override
  String get onboardingCoverCta => 'Open the first page';

  @override
  String get onboardingRouteKicker => 'Route';

  @override
  String get onboardingRouteTitle => 'Start with a\nreal trail';

  @override
  String get onboardingRouteBody =>
      'Wugong Mountain, Mount Fuji, the TMB — these routes come from real tracks, not virtual scenery.';

  @override
  String get onboardingRouteChip => 'Real track';

  @override
  String get onboardingRouteMistName => 'Wugong Mountain';

  @override
  String get onboardingRouteMistMeta => 'Longshan Village · Jiangxi';

  @override
  String get onboardingRouteFujiName => 'Mount Fuji';

  @override
  String get onboardingRouteFujiMeta => 'Yoshida Trail · Japan';

  @override
  String get onboardingRouteTmbName => 'Tour du Mont Blanc';

  @override
  String get onboardingRouteTmbMeta => 'TMB · France';

  @override
  String get onboardingConvertKicker => 'Conversion';

  @override
  String get onboardingConvertTitle => 'One minute,\none hundred meters';

  @override
  String get onboardingConvertBody =>
      'While you focus, the hiker follows a real route. Twenty-five minutes is 2.50 km.';

  @override
  String get onboardingConvertClockLabel => 'Focus time';

  @override
  String get onboardingConvertDistanceLabel => 'Distance';

  @override
  String get onboardingConvertNote => '1 minute = 100 m · Earth turns 0.25°';

  @override
  String get onboardingGraceKicker => 'Grace';

  @override
  String get onboardingGraceTitle => 'Step away,\nkeep the progress';

  @override
  String get onboardingGraceBody =>
      'Switching out within 20 seconds is not a distraction, and stopping midway saves your checkpoint.';

  @override
  String get onboardingGraceLive => 'Focusing';

  @override
  String get onboardingGraceRoute => 'Wugong · Fayunjie';

  @override
  String onboardingGraceAway(int seconds) {
    return 'Away ${seconds}s';
  }

  @override
  String onboardingGraceProgress(int percent) {
    return '$percent% done';
  }

  @override
  String onboardingGraceRemaining(String distance) {
    return '$distance km left';
  }

  @override
  String get onboardingCollectKicker => 'Keepsakes';

  @override
  String get onboardingCollectTitle => 'The road you walk\nstays with you';

  @override
  String get onboardingCollectBody =>
      'Photos, encounters and keepsakes are filed into this volume for you.';

  @override
  String get onboardingCollectCaption => 'Sunrise · Fayunjie';

  @override
  String get onboardingCollectTagPhoto => 'Photo';

  @override
  String get onboardingCollectTagEncounter => 'Encounter';

  @override
  String get onboardingCollectTagKeepsake => 'Keepsake';

  @override
  String get onboardingCollectStamp => 'Souvenir';

  @override
  String get onboardingPrivacyKicker => 'Privacy';

  @override
  String get onboardingPrivacyTitle =>
      'We record the distance,\nnot your location';

  @override
  String get onboardingPrivacyBody =>
      'No location permission and no account. Every record stays on this device.';

  @override
  String get onboardingPrivacyStart => 'Start';

  @override
  String get onboardingPrivacyEnd => 'Finish';

  @override
  String get onboardingPrivacyPoint1Title => 'Zero location';

  @override
  String get onboardingPrivacyPoint1Body =>
      'No GPS permission; progress comes from focus time alone';

  @override
  String get onboardingPrivacyPoint2Title => 'No account';

  @override
  String get onboardingPrivacyPoint2Body =>
      'Open and walk — no sign-up, no login';

  @override
  String get onboardingPrivacyPoint3Title => 'On this device';

  @override
  String get onboardingPrivacyPoint3Body =>
      'Records stay here and are never uploaded';

  @override
  String get onboardingBeginKicker => 'Begin';

  @override
  String get onboardingBeginTitle => 'Your first journey\nstarts here';

  @override
  String get onboardingBeginBody =>
      'We have turned to the first page. All that is left is your first step.';

  @override
  String get onboardingBeginFootnote =>
      'Replay anytime from Settings · Replay intro';

  @override
  String onboardingBeginEntry(String distance) {
    return 'Today I walked $distance km.';
  }

  @override
  String get onboardingBeginSign => 'Volume one · Page 1';

  @override
  String get onboardingBeginStamp => 'Volume one';

  @override
  String get onboardingBeginNotifyTitle => 'Remind me when focus ends';

  @override
  String get onboardingBeginNotifyBody =>
      'Local reminders only. Turn off anytime.';

  @override
  String get onboardingBeginCta => 'Start the first journey';

  @override
  String get onboardingBackSemantics => 'Back to the previous page';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkipSemantics => 'Skip the intro';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNotifySemantics => 'Enable focus end notifications';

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
  String onboardingPageSemantics(int page) {
    return 'Page $page';
  }

  @override
  String get onboardingPreparing => 'Getting ready…';

  @override
  String get commonSaveFailed => 'Could not save. Please try again.';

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
  String get partyWaitingCodeCopied => 'Invite code copied';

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
  String posterDateYmd(int year, int month, int day) {
    return '$month/$day/$year';
  }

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
  String planReminderTitle(String tag) {
    return '🌿 Time to head out · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes min. Tap to start focusing.';
  }

  @override
  String focusMomentWhisper(String place) {
    return 'Paused at $place · snapped a photo, jotted a few lines (view after the session)';
  }

  @override
  String get galleryPermissionDenied => 'Photo library access was not granted';

  @override
  String get partyRobotAlan => 'Alan';

  @override
  String get partyRobotXiaoye => 'Xiaoye';

  @override
  String get partyRobotAche => 'Ache';

  @override
  String get partyWaitingShareReady => 'Share link ready';

  @override
  String get motionOverlayRouteDetail => 'Route details';

  @override
  String get motionOverlayDeparture => 'Departure setup';

  @override
  String get motionOverlayFocusSession => 'Focusing';

  @override
  String get motionOverlayPartyWaiting => 'Waiting room';

  @override
  String get motionOverlaySettlement => 'Session summary';

  @override
  String get motionOverlayPartySettle => 'Party summary';

  @override
  String get exploreGlobeLightingLabel => 'Day / night mode';

  @override
  String get exploreGlobeLightingDay => 'Day';

  @override
  String get exploreGlobeLightingFusion => 'Blend';

  @override
  String get exploreGlobeLightingNight => 'Night';

  @override
  String get exploreGlobeBackToGlobal => 'Back to globe';

  @override
  String get exploreGlobeLabelAsia => 'ASIA';

  @override
  String get exploreGlobeLabelEurope => 'EUROPE';

  @override
  String get exploreGlobeLabelAfrica => 'AFRICA';

  @override
  String get exploreGlobeLabelNorthAmerica => 'NORTH AMERICA';

  @override
  String get exploreGlobeLabelSouthAmerica => 'SOUTH AMERICA';

  @override
  String get exploreGlobeLabelOceania => 'OCEANIA';

  @override
  String get exploreGlobeLabelAntarctica => 'ANTARCTICA';

  @override
  String get exploreGlobeLabelPacific => 'PACIFIC';

  @override
  String get exploreGlobeLabelAtlantic => 'ATLANTIC';

  @override
  String get exploreGlobeLabelIndian => 'INDIAN OCEAN';

  @override
  String get archiveDevMockTitle => 'Mock data';

  @override
  String get archiveDevMockHint => 'Debug only · never written to the database';

  @override
  String archiveDevMockActive(int count) {
    return '$count mock sessions loaded';
  }

  @override
  String get archiveDevMockFill => 'Fill mock data';

  @override
  String get archiveDevMockClear => 'Clear all';

  @override
  String get journalPassportCoverTitle => 'Mountain Trail Sticker Book';

  @override
  String journalPassportCoverSubtitle(String rank, int claimed, int total) {
    return '$rank · $claimed / $total lit';
  }

  @override
  String get journalPassportStatsTitle => 'Trail Footprints';

  @override
  String journalPassportStatsLine(String hours, String km, int journals) {
    return 'Focus ${hours}h · Hiked $km km · $journals journal pages';
  }

  @override
  String journalPassportClaimableReminder(int count) {
    return '$count trail stickers are ready to reveal';
  }

  @override
  String get journalPassportGoReveal => 'Reveal';

  @override
  String journalPassportDirectoryTitle(int total) {
    return '$total-sticker page index';
  }

  @override
  String get journalPassportDirectoryHint => 'Tap a row to open its page';

  @override
  String get journalPassportDirectoryUnlockTag => '· Ready';

  @override
  String get journalPassportFooterMotto =>
      'Record the path you walked, not a test of yourself';

  @override
  String get journalPassportCoverLabel => 'Cover';

  @override
  String journalPassportCoverPageCounter(String total, String label) {
    return '01 / $total · $label';
  }

  @override
  String get journalPassportChapter1Code => 'DOMAIN A · 01';

  @override
  String get journalPassportChapter1Short => 'Focus Depth';

  @override
  String get journalPassportChapter1Title => 'Setting Out';

  @override
  String get journalPassportChapter1Note =>
      'Focus itself is the journey — take your time.';

  @override
  String get journalPassportChapter2Code => 'DOMAIN A & B';

  @override
  String get journalPassportChapter2Short => 'First Forest Steps';

  @override
  String get journalPassportChapter2Title => 'Forest & Footsteps';

  @override
  String get journalPassportChapter2Note =>
      'Through the forest light, every step counts.';

  @override
  String get journalPassportChapter3Code => 'DOMAIN B · 02';

  @override
  String get journalPassportChapter3Short => 'Dawn & Dusk';

  @override
  String get journalPassportChapter3Title => 'Dawn, Dusk & Rhythm';

  @override
  String get journalPassportChapter3Note =>
      'Keep a relaxed, lasting rhythm — there is no rush.';

  @override
  String get journalPassportChapter4Code => 'DOMAIN C · 03';

  @override
  String get journalPassportChapter4Short => 'Route Explorer';

  @override
  String get journalPassportChapter4Title => 'Ridges & Miles';

  @override
  String get journalPassportChapter4Note =>
      'Cross the ridge; every path has an echo.';

  @override
  String get journalPassportChapter5Code => 'DOMAIN C & D';

  @override
  String get journalPassportChapter5Short => 'Far & Found';

  @override
  String get journalPassportChapter5Title => 'Faraway Encounters';

  @override
  String get journalPassportChapter5Note =>
      'Notes found on the trail — mark each unexpected delight.';

  @override
  String get journalPassportChapter6Code => 'DOMAIN D · 04';

  @override
  String get journalPassportChapter6Short => 'Keepsakes';

  @override
  String get journalPassportChapter6Title => 'Pack & Gatherings';

  @override
  String get journalPassportChapter6Note =>
      'Gently tuck the trails and light into these pages.';

  @override
  String get journalPassportTapToUnlock => 'Tap to reveal';

  @override
  String journalPassportPageCounter(String page, String total) {
    return '$page / $total';
  }

  @override
  String get journalPassportActionCover => 'Page index';

  @override
  String journalPassportActionPending(int count) {
    return 'Ready ($count)';
  }

  @override
  String get journalPassportActionStudio => 'Open studio';

  @override
  String get journalPassportActionSavePage => 'Save page';

  @override
  String get journalPassportActionSaving => 'Saving';

  @override
  String get journalPassportDetailLockedHint =>
      'Reach the goal to reveal the color sticker';

  @override
  String get journalPassportDetailHint =>
      'Move over the sticker to feel the 3D parallax and foil shine';

  @override
  String journalPassportDetailProgress(
    String current,
    int target,
    String unit,
  ) {
    return 'Progress: $current / $target $unit';
  }

  @override
  String journalPassportClaimedOn(String date) {
    return 'Claimed on $date';
  }

  @override
  String journalPassportRewardTitle(String label) {
    return 'Bonus: $label';
  }

  @override
  String get journalPassportClaimReveal => 'Reveal & collect';

  @override
  String get journalPassportGoJournal => 'Write a journal page';

  @override
  String get journalPassportUseReward => 'Use in studio';

  @override
  String get journalPassportExportSticker => 'Export sticker PNG';

  @override
  String journalPassportStickerExported(String title) {
    return 'Exported transparent sticker \"$title.png\"';
  }

  @override
  String get journalPassportCloseDetail => 'Close details';

  @override
  String get journalPassportRewardPaper => 'Paper';

  @override
  String get journalPassportRewardSticker => 'Sticker';

  @override
  String journalPassportClaimSuccess(String title) {
    return 'Revealed and collected \"$title\"';
  }

  @override
  String get journalPassportRhythmFirstDay => 'Day 1';

  @override
  String get journalPassportRhythmFirstWeek => 'Week 1';

  @override
  String get journalPassportRhythmFirstMonth => 'Month 1';

  @override
  String get journalPassportRhythmMidTerm => 'Mid-term';

  @override
  String get journalPassportRhythmLongTerm => 'Long term';

  @override
  String get journalPassportUnitSessions => 'sessions';

  @override
  String get journalPassportUnitMinutes => 'min';

  @override
  String get journalPassportUnitZeroDistractSessions =>
      'distraction-free sessions';

  @override
  String get journalPassportUnitDays => 'days';

  @override
  String get journalPassportUnitDawnSessions => 'dawn sessions';

  @override
  String get journalPassportUnitNightSessions => 'night sessions';

  @override
  String get journalPassportUnitRoutes => 'routes';

  @override
  String get journalPassportUnitKilometers => 'km';

  @override
  String get journalPassportUnitRevisits => 'repeats';

  @override
  String get journalPassportUnitRouteRuns => 'runs';

  @override
  String get journalPassportUnitStrokes => 'strokes';

  @override
  String get journalPassportUnitExports => 'exports';

  @override
  String get journalPassportUnitJournalPages => 'pages';

  @override
  String get journalPassportUnitPhotos => 'photos';

  @override
  String get journalPassportRewardDaisyLabel => 'Hand-drawn Daisy Sticker';

  @override
  String get journalPassportRewardDaisyDesc =>
      'A bright daisy sticker with a warm yellow center, usable in the studio';

  @override
  String get journalPassportRewardCyanotypeLabel => 'Starry Cyanotype Paper';

  @override
  String get journalPassportRewardCyanotypeDesc =>
      'Deep Prussian blue with starlight dots and gold-ink lettering';

  @override
  String get journalPassportRewardBoardingPassLabel =>
      'Boarding Pass Stub Sticker';

  @override
  String get journalPassportRewardBoardingPassDesc =>
      'A classic torn flight stub that adds a sense of journey';

  @override
  String get journalPassportRewardParchmentLabel => 'Parchment Chart Paper';

  @override
  String get journalPassportRewardParchmentDesc =>
      'Limited paper with a lat-long grid and parchment texture';

  @override
  String get journalPassportRewardStarOrbitLabel => 'Golden Star Orbit Sticker';

  @override
  String get journalPassportRewardStarOrbitDesc =>
      'A starry orbit badge with red star points to finish your pages';

  @override
  String get journalPassportRewardPostPigeonLabel =>
      'Vintage Postmark Pigeon Sticker';

  @override
  String get journalPassportRewardPostPigeonDesc =>
      'A forest-green line-art pigeon carrying an airmail envelope';

  @override
  String get journalPassportRewardWaxSealLabel => 'Wax Seal Sticker';

  @override
  String get journalPassportRewardWaxSealDesc =>
      'A vermilion vintage wax seal for the corner of your page';

  @override
  String get journalPassportRewardSakuraLabel => 'Sakura Letter Paper';

  @override
  String get journalPassportRewardSakuraDesc =>
      'Soft ruled letter paper for spring sakura and light travel notes';

  @override
  String get journalPassportFilterAria => 'Sticker status filter';

  @override
  String journalPassportFilterAll(int count) {
    return 'All $count';
  }

  @override
  String journalPassportFilterClaimable(int count) {
    return 'To reveal $count';
  }

  @override
  String journalPassportFilterClaimed(int count) {
    return 'Collected $count';
  }

  @override
  String journalPassportFilterLocked(int count) {
    return 'Locked $count';
  }

  @override
  String get journalPassportEmptyFilter => 'No stickers in this filter';

  @override
  String get journalPassportShowAll => 'Show all';

  @override
  String get journalPassportTapToReveal => 'Tap to reveal';

  @override
  String get journalPassportCollected => 'Collected';

  @override
  String journalPassportStatsCompact(String hours, String km, int journals) {
    return '${hours}h · ${km}km · $journals pages';
  }

  @override
  String get journalPassportPreviousPage => 'Previous page';

  @override
  String get journalPassportNextPage => 'Next page';

  @override
  String mapPinCount(int count) {
    return '$count routes';
  }

  @override
  String mapPinDistance(String km) {
    return '$km km';
  }

  @override
  String mapPinSemantics(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes',
      one: '1 route',
    );
    return 'View $_temp0 in $name';
  }

  @override
  String get mapAttributionLabel => 'Map data sources';

  @override
  String get roamEntryTitle => 'Roam mode';

  @override
  String get roamPlacesSection => 'Roam places';

  @override
  String roamPlaceCount(int count) {
    return '$count places';
  }

  @override
  String get roamStart => 'Start roaming';

  @override
  String roamDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get roamNoDestinationHint => 'No destination · Wander real streets';

  @override
  String roamPlaceBestTime(String time) {
    return 'Best time: $time';
  }

  @override
  String roamPlaceDurationRange(int min, int max) {
    return 'About $min–$max min';
  }

  @override
  String roamTargetDistance(String km) {
    return 'Target distance about $km km';
  }

  @override
  String get roamTimerHintCountdown => 'Set 5–90 minutes; ends when time is up';

  @override
  String get roamTimerHintCountup => 'Counts up, capped at 90 minutes';

  @override
  String get roamTimerHintPomodoro =>
      'Focus 10–60 minutes with pomodoro breaks';

  @override
  String get roamCountupCap => 'Count up · 90 min cap';

  @override
  String get roamDepartureTitle => 'Roam departure setup';

  @override
  String get roamPlaceSheetClose => 'Close place card';

  @override
  String get roamPlaceDurationLabel => 'Roam duration';

  @override
  String get roamPlaceTagsLabel => 'Tags';

  @override
  String roamPlaceCardSemantics(String name, String region) {
    return 'Roam place $name, $region';
  }

  @override
  String get roamReady => 'Ready to roam';

  @override
  String get roamFocusTitle => 'Roaming';

  @override
  String get roamSessionPlaceholderTitle => 'Roam session ready';

  @override
  String get roamSessionPlaceholderBody =>
      'The roam focus screen arrives in the next batch; the route and encounters are ready.';

  @override
  String get roamSessionClose => 'Close roam session';

  @override
  String roamSessionEncounters(int count) {
    return '$count places to pass by';
  }

  @override
  String get roamGraphLoadFailed => 'Could not load roam data';

  @override
  String get roamRouteMissing => 'Roam place not found';

  @override
  String get roamPoiCategoryCafe => 'Café';

  @override
  String get roamPoiCategoryBakery => 'Bakery';

  @override
  String get roamPoiCategoryBookshop => 'Bookshop';

  @override
  String get roamPoiCategorySight => 'Sight';

  @override
  String get roamPoiCategoryHeritage => 'Heritage';

  @override
  String get roamPoiCategoryMuseum => 'Museum';

  @override
  String get roamPoiCategoryPark => 'Park';

  @override
  String get roamPoiCategoryFood => 'Eatery';

  @override
  String get roamPoiCategoryBar => 'Bar';

  @override
  String get roamPoiCategorySweets => 'Sweets';

  @override
  String get roamPoiCategoryShop => 'Shop';

  @override
  String get roamPoiCategoryCulture => 'Theatre';

  @override
  String get roamPlaceParisName => 'Paris';

  @override
  String get roamPlaceParisEnglishName => 'Paris';

  @override
  String get roamPlaceParisRegion => 'Le Marais · Left Bank';

  @override
  String get roamPlaceParisBlurb =>
      'Wander the lanes of Le Marais and the banks of the Seine; cafés, old bookshops, and river breezes find you on their own.';

  @override
  String get roamPlaceParisTags => 'Cafés · Bookshops · Riverbank';

  @override
  String get roamPlaceParisBestTime => 'Early morning or dusk';

  @override
  String get roamPlaceKyotoName => 'Kyoto';

  @override
  String get roamPlaceKyotoEnglishName => 'Kyoto';

  @override
  String get roamPlaceKyotoRegion => 'Gion · Higashiyama';

  @override
  String get roamPlaceKyotoBlurb =>
      'Turn from Gion\'s stone lanes into Higashiyama\'s alleys, where teahouses, temples, and old bookshops hide around every corner.';

  @override
  String get roamPlaceKyotoTags => 'Old streets · Teahouses · Temples';

  @override
  String get roamPlaceKyotoBestTime => 'Early morning or dusk';

  @override
  String get roamPlaceGulangyuName => 'Gulangyu';

  @override
  String get roamPlaceGulangyuEnglishName => 'Gulangyu';

  @override
  String get roamPlaceGulangyuRegion => 'Xiamen · Gulangyu';

  @override
  String get roamPlaceGulangyuBlurb =>
      'On a car-free island, follow the lanes past old villas and the seafront; bookshops, cafés, and piano notes keep you company.';

  @override
  String get roamPlaceGulangyuTags => 'Island · Old villas · Cafés';

  @override
  String get roamPlaceGulangyuBestTime => 'Morning or dusk';

  @override
  String roamWalkedKm(String distance) {
    return 'Walked $distance';
  }

  @override
  String get roamPaused => 'Roam paused';

  @override
  String get roamPausedHint =>
      'Timer and footsteps are on hold. Tap resume to keep walking.';

  @override
  String get roamEndConfirmTitle => 'End this roam?';

  @override
  String roamEndConfirmMessage(int minutes, String distance) {
    return 'You\'ve roamed $minutes min · $distance. This roam will be saved when you end.';
  }

  @override
  String get roamContinue => 'Keep roaming';

  @override
  String get roamEndConfirm => 'End roam';

  @override
  String roamTargetReached(int minutes) {
    return 'Roamed for $minutes min';
  }

  @override
  String get roamTargetPrompt =>
      'Time\'s up. Keep walking a little longer, or end here?';

  @override
  String get roamWeatherFallback => 'A soft breeze at the corner';

  @override
  String get roamSettleTitle => 'Roam complete';

  @override
  String roamSettleSubtitle(String place) {
    return '$place · A little walk with no destination';
  }

  @override
  String roamSettleDuration(int minutes) {
    return 'Focused $minutes min';
  }

  @override
  String roamSettleEncounters(int count) {
    return 'Passed $count places';
  }

  @override
  String get roamSettleBackHome => 'Back to home';

  @override
  String encounterToastTitle(String name) {
    return 'Passed by · $name';
  }

  @override
  String encounterToastSubtitle(String line) {
    return '$line';
  }

  @override
  String get roamShortCafe => 'The smell of coffee drifts out';

  @override
  String get roamShortBakery => 'Fresh bread just out of the oven';

  @override
  String get roamShortBookshop => 'Old books in the window';

  @override
  String get roamShortSight => 'A view worth pausing for';

  @override
  String get roamShortHeritage =>
      'An old building stands quietly at the corner';

  @override
  String get roamShortMuseum => 'The museum portico is quiet';

  @override
  String get roamShortPark => 'A little light through the leaves';

  @override
  String get roamShortFood => 'Home cooking drifts from a small eatery';

  @override
  String get roamShortBar => 'A small bar\'s lights are on';

  @override
  String get roamShortSweets => 'Pastries look tempting in the window';

  @override
  String get roamShortShop => 'Little things outside a small shop';

  @override
  String get roamShortCulture => 'Posters outside the theatre';

  @override
  String roamJournalTitle(String place) {
    return '$place · A little aimless wander';
  }

  @override
  String roamJournalOpening(String timeOfDay, String place) {
    return 'No destination, no road to rush. $timeOfDay, set out from $place and follow the lanes at an easy pace.';
  }

  @override
  String roamJournalClosing1(String place) {
    return 'When you stop rushing, $place hands its small details back to you.';
  }

  @override
  String roamJournalClosing2(String timeOfDay) {
    return 'Somewhere along the way, the $timeOfDay breeze slowed down with you.';
  }

  @override
  String roamJournalClosing3(String weather) {
    return 'Next time, I\'d like to walk this way again in the $weather.';
  }

  @override
  String get roamJournalClosing4 =>
      'Without a destination, even the corners feel gentle.';

  @override
  String get roamJournalNoEncounters =>
      'Nothing in particular to note this time — just a slow walk.';

  @override
  String get roamJournalHighlightsTitle => 'Passed by';

  @override
  String roamJournalRouteDistance(String km) {
    return 'Wandered $km km';
  }

  @override
  String roamJournalTotalDistance(String km, int count) {
    return 'Wandered $km km · $count places passed';
  }

  @override
  String roamJournalTicketTitle(String region) {
    return '$region · Roam';
  }

  @override
  String get roamJournalTimeMorning => 'In the early morning';

  @override
  String get roamJournalTimeAfternoon => 'In the afternoon';

  @override
  String get roamJournalTimeEvening => 'At dusk';

  @override
  String get roamJournalTimeNight => 'At night';

  @override
  String get roamJournalWeatherDefault => 'a light breeze';

  @override
  String roamJournalEncounterCafe(String name) {
    return 'Passed 「$name」, coffee drifting through the doorway — I couldn\'t help stopping for a cup.|Passed 「$name」, stepped in for a hot coffee and watched the street from the window.|Passed 「$name」, the smell of roasted beans followed me down the lane.';
  }

  @override
  String roamJournalEncounterBakery(String name) {
    return 'Passed 「$name」, the scent of fresh bread made me slow down.|Passed 「$name」, bought a croissant and ate it on the way.|Passed 「$name」, the loaves in the window were still warm.';
  }

  @override
  String roamJournalEncounterBookshop(String name) {
    return 'Passed 「$name」, flipped through a few pages at the door and noted a title for next time.|Passed 「$name」, the smell of old paper made me slow my steps.|Passed 「$name」, wandered in for a look and came out into softer light.';
  }

  @override
  String roamJournalEncounterSight(String name) {
    return 'Passed 「$name」, stood for a while and tucked the view away.|Passed 「$name」, the wind lifted my hem and I looked twice.|Passed 「$name」, the light was just right and even my breathing slowed.';
  }

  @override
  String roamJournalEncounterHeritage(String name) {
    return 'Passed 「$name」, looked up at the old eaves.|Passed 「$name」, the light and shadow on the wall made me pause.|Passed 「$name」, wondered what this place looked like long ago.';
  }

  @override
  String roamJournalEncounterMuseum(String name) {
    return 'Passed 「$name」, checked the exhibition board and noted one for next time.|Passed 「$name」, the stone steps and portico felt quiet.|Passed 「$name」, sat on the steps for a moment.';
  }

  @override
  String roamJournalEncounterPark(String name) {
    return 'Passed 「$name」, tree shadows fell across the path and my steps went light.|Passed 「$name」, rested on a bench for a while.|Passed 「$name」, the breeze carried the smell of leaves.';
  }

  @override
  String roamJournalEncounterFood(String name) {
    return 'Passed 「$name」, the smell of cooking drifted out the window.|Passed 「$name」, a chalkboard by the door listed today\'s dishes.|Passed 「$name」, I couldn\'t help slowing down.';
  }

  @override
  String roamJournalEncounterBar(String name) {
    return 'Passed 「$name」, the lights by the door were already on.|Passed 「$name」, heard soft laughter from inside.|Passed 「$name」, noted a time to come back.';
  }

  @override
  String roamJournalEncounterSweets(String name) {
    return 'Passed 「$name」, the pastries in the window made me stop.|Passed 「$name」, bought a small cake and let the sweetness linger.|Passed 「$name」, the air smelled of cream.';
  }

  @override
  String roamJournalEncounterShop(String name) {
    return 'Passed 「$name」, the little things in the window held my gaze.|Passed 「$name」, pushed the door open and browsed a while.|Passed 「$name」, a wind chime rang by the door.';
  }

  @override
  String roamJournalEncounterCulture(String name) {
    return 'Passed 「$name」, a poster by the door announced tonight\'s show.|Passed 「$name」, imagined the curtain going up.|Passed 「$name」, stood on the steps for a moment.';
  }

  @override
  String roamSettlementTitle(String place) {
    return '$place · Roam summary';
  }

  @override
  String get roamSettlementSubtitle => 'Roam summary';

  @override
  String get roamSettlementEncounters => 'Passed by';

  @override
  String roamSettlementEncounterCount(int count) {
    return '$count places passed';
  }

  @override
  String get roamSettlementAgain => 'Roam again';

  @override
  String get roamSettlementViewJournal => 'View journal';

  @override
  String get roamSettlementBackHome => 'Back home';

  @override
  String get roamSettlementWalked => 'Wandered';

  @override
  String get roamSettlementFocus => 'Focus time';

  @override
  String get roamSettlementNoEncounters =>
      'Nothing in particular to note this time — just a slow walk.';

  @override
  String get roamSettlementJournalPreviewTitle => 'Roam journal';

  @override
  String roamSettlementShareText(String place, int count) {
    return 'I wandered around $place with no destination and passed $count places.';
  }

  @override
  String roamSettlementPosterTitle(String place) {
    return 'Roaming $place';
  }

  @override
  String get roamSettlementPosterMeta => 'No destination · Real streets';

  @override
  String roamSettlementPosterWalked(String km) {
    return 'Wandered $km km';
  }

  @override
  String roamSettlementPosterEncounters(int count) {
    return '$count places passed';
  }

  @override
  String roamSettlementPosterFocus(int minutes) {
    return '$minutes min focus';
  }

  @override
  String get journeyWhisperTitle => 'On the road';

  @override
  String get journeyWhisperSummaryTitle => 'This stretch';

  @override
  String get journeyWhisperSummaryEmpty =>
      'No feelings collected on this stretch yet.';

  @override
  String get exploreWorldNowTitle => 'World right now';

  @override
  String get exploreWorldNowExpand => 'Expand';

  @override
  String get exploreWorldNowCollapse => 'Collapse';

  @override
  String get exploreWorldNowEmpty => 'The world is turning quietly.';

  @override
  String get worldNowSeasonTag => 'Seasonal';

  @override
  String get worldNowLocalTime => 'Local time';

  @override
  String get worldNowSourcePrefix => 'Source: ';

  @override
  String get postcardEntry => 'World postcard';

  @override
  String get postcardBackTitle => 'A note to the you who arrives';

  @override
  String get postcardBackHint => 'Pick a line, or write your own.';

  @override
  String get postcardBackPlaceholder => 'Write a line to yourself right now…';

  @override
  String get postcardBackEmpty => 'It is okay to leave it blank';

  @override
  String get postcardBackShuffle => 'Shuffle';

  @override
  String get postcardSave => 'Save postcard';

  @override
  String get postcardShare => 'Share';

  @override
  String get postcardClose => 'Close';

  @override
  String get postcardNotYet =>
      'The world postcard for this route will appear on your next arrival.';

  @override
  String get postcardAlready =>
      'No new world postcard this time. Keep walking — the next one is on its way.';

  @override
  String get postcardSeasonNote => 'Seasonal · not live';

  @override
  String get postcardStampValue => '0.25°';

  @override
  String get postcardStampAlt => '1 MIN = 100 M';

  @override
  String get postcardBackLabel => 'Note on the back';

  @override
  String get postcardWorldNowLabel => 'World right now';

  @override
  String get postcardSwitchToShare => 'Share card';

  @override
  String get postcardSwitchToWorld => 'World postcard';

  @override
  String get aspirationsTitle => 'Wishes';

  @override
  String get aspirationsSubtitle => 'Places to go · things to do';

  @override
  String get aspirationsAdd => 'Add a wish';

  @override
  String get aspirationsEmpty =>
      'No wishes yet. Write down a place you want to go, or something you want to do.';

  @override
  String get aspirationKindPlace => 'Place to go';

  @override
  String get aspirationKindEvent => 'Thing to do';

  @override
  String get aspirationPlaceLabel => 'Place';

  @override
  String get aspirationPlaceCustom => 'Custom name';

  @override
  String get aspirationPlaceCustomHint =>
      'e.g. the old tree by grandma’s house';

  @override
  String get aspirationEventTitleLabel => 'What do you want to do?';

  @override
  String get aspirationEventTitleHint => 'e.g. finish a half marathon';

  @override
  String get aspirationTargetDateLabel => 'Target date (optional)';

  @override
  String get aspirationTargetDateHint => 'YYYY-MM-DD';

  @override
  String get aspirationTargetKmLabel => 'Target distance km (optional)';

  @override
  String get aspirationTargetFocusLabel => 'Target focus minutes (optional)';

  @override
  String get aspirationNoteLabel => 'Note (optional)';

  @override
  String get aspirationNoteHint => 'Why this place / this thing';

  @override
  String get aspirationSave => 'Save wish';

  @override
  String get aspirationEdit => 'Edit';

  @override
  String get aspirationDelete => 'Delete';

  @override
  String get aspirationDeleteTitle => 'Delete this wish?';

  @override
  String get aspirationDeleteMessage =>
      'Any future letter attached to it will be deleted too.';

  @override
  String get aspirationMarkAchieved => 'Done it';

  @override
  String get aspirationMarkArrived => 'Arrived';

  @override
  String aspirationAchievedPlace(String date) {
    return 'Arrived · $date';
  }

  @override
  String aspirationAchievedEvent(String date) {
    return 'Done · $date';
  }

  @override
  String aspirationDaysPlace(int days, String km) {
    return '$days days until you see it · $km km walked for it';
  }

  @override
  String aspirationDaysEvent(String title, int days, String hours) {
    return '$days days until $title · $hours focused for it';
  }

  @override
  String aspirationNoDateKm(String km) {
    return '$km km walked for it';
  }

  @override
  String aspirationNoDateFocus(String hours) {
    return '$hours focused for it';
  }

  @override
  String aspirationDaysOnly(int days) {
    return '$days days to go';
  }

  @override
  String get aspirationHomeTitle => 'Wishes';

  @override
  String get aspirationHomeEmpty =>
      'Write down a place to go, or something to do';

  @override
  String get aspirationHomeOpen => 'Open wishes';

  @override
  String get aspirationFutureLetterLabel =>
      'A note to your future self (optional)';

  @override
  String get aspirationFutureLetterHint =>
      'What do you want to tell yourself when you get there?';

  @override
  String get aspirationFutureLetterSealed =>
      'Sealed. It opens when you get there.';

  @override
  String get aspirationFutureLetterEcho => 'This is what you wrote back then';

  @override
  String get aspirationFutureLetterOpen => 'Open this letter';

  @override
  String get aspirationFutureLetterDelete => 'Delete this letter';

  @override
  String get aspirationFutureLetterDeleteTitle => 'Delete this letter?';

  @override
  String get aspirationFutureLetterDeleteMessage => 'This cannot be undone.';

  @override
  String get aspirationFutureLetterSaved =>
      'Letter sealed. Open it when you get there.';

  @override
  String get aspirationSaved => 'Wish saved';

  @override
  String get aspirationAchievedToast => 'One more thing done';

  @override
  String get aspirationArrivedToast => 'You arrived';

  @override
  String get futureLettersTitle => 'Letters to your future self';

  @override
  String get futureLettersEmpty => 'No letters to the future yet.';

  @override
  String futureLetterLockedUntil(String date) {
    return 'Unlocks $date';
  }

  @override
  String get futureLetterLocked => 'Not time to open yet';

  @override
  String get futureLetterOpen => 'Open';

  @override
  String get futureLetterOpened => 'Read';

  @override
  String get futureLetterWriteTitle => 'A letter to the you who made it';

  @override
  String get futureLetterWriteHint =>
      'What do you want to tell yourself when you get there?';

  @override
  String get futureLetterWriteSave => 'Seal this letter';

  @override
  String get futureLetterWriteSaved => 'Letter sealed';

  @override
  String get futureLetterWriteEntry => 'Write a line to your future self';

  @override
  String get futureLetterWriteEntrySubtitle =>
      'Sealed letters cannot be edited; open it when you get there';

  @override
  String get futureLetterWriteAction => 'Write one';

  @override
  String get futureLetterRouteLinked => 'For the you who finishes this route';

  @override
  String get futureLetterDelete => 'Delete';

  @override
  String get futureLetterDeleteTitle => 'Delete this letter?';

  @override
  String get futureLetterDeleteMessage => 'This cannot be undone.';

  @override
  String get futureLetterDeliverAtLabel => 'Unlock date (optional)';

  @override
  String get futureLetterDeliverAtHint => 'YYYY-MM-DD';

  @override
  String get futureLetterBodyLabel => 'Letter';

  @override
  String get futureLetterBodyHint => 'Write to the you who made it…';

  @override
  String get futureLetterBodyRequired => 'Write something before sealing';

  @override
  String get futureLetterTooLong => 'Up to 200 characters';

  @override
  String get futureLetterOpenedToast => 'This is what you wrote back then';

  @override
  String get worldMailboxTitle => 'World Mailbox';

  @override
  String worldMailboxSubtitle(int count) {
    return '$count postcards';
  }

  @override
  String get worldMailboxEmpty =>
      'No world postcards yet. Finish a route and the first one will arrive.';

  @override
  String get worldMailboxFirstBadge => 'First received';

  @override
  String get worldMailboxFilterAll => 'All';

  @override
  String get worldMailboxFilterPlace => 'Place';

  @override
  String get worldMailboxFilterSeason => 'Season';

  @override
  String get worldMailboxSeasonSpring => 'Spring';

  @override
  String get worldMailboxSeasonSummer => 'Summer';

  @override
  String get worldMailboxSeasonAutumn => 'Autumn';

  @override
  String get worldMailboxSeasonWinter => 'Winter';

  @override
  String get worldMailboxLandscape => 'Landscape 3:2';

  @override
  String get worldMailboxPortrait => 'Portrait 3:4';

  @override
  String get worldMailboxDelete => 'Delete postcard';

  @override
  String get worldMailboxDeleteTitle => 'Delete this postcard?';

  @override
  String get worldMailboxDeleteMessage => 'This cannot be undone.';

  @override
  String get worldMailboxSaved => 'Postcard saved';

  @override
  String get worldMailboxNoteSaved => 'Note saved';

  @override
  String get worldMailboxBack => 'Back to World Mailbox';

  @override
  String get worldMailboxDetailTitle => 'World postcard';

  @override
  String worldMailboxShareText(String place) {
    return 'I received a world postcard from $place on FocusTrail.';
  }

  @override
  String get worldMailboxAchievementFirst => 'First world postcard received';

  @override
  String get worldMailboxAchievementSeasons => 'All four seasons';

  @override
  String worldMailboxAchievementSeasonsProgress(int count) {
    return '$count/4 seasons collected';
  }

  @override
  String get worldMailboxEntry => 'World Mailbox';

  @override
  String get settlementJourneyWhispersTitle => 'This stretch';

  @override
  String get settlementJourneyWhispersEmpty =>
      'No feelings collected on this stretch yet.';

  @override
  String get settlementFutureLetterTitle => 'A letter to the you who made it';

  @override
  String get settlementFutureLetterEcho => 'This is what you wrote back then';

  @override
  String get worldNowMonthlyTitle => 'World Almanac';

  @override
  String worldNowMonthlySubtitle(int month) {
    return 'Month $month · seasonal';
  }

  @override
  String get worldNowMonthlyEmpty => 'The world is quiet this month.';

  @override
  String get journeyReportWorldEchoTitle =>
      'What happened in the world meanwhile';

  @override
  String get journeyReportWorldEchoEmpty => 'The world was quiet meanwhile.';

  @override
  String get postcardPickWhisper => 'Pick a feeling from the road';

  @override
  String get postcardWhisperNone => 'None';

  @override
  String get onboardingThreePanelDesk => 'Desk';

  @override
  String get onboardingThreePanelWindow => 'Window';

  @override
  String get onboardingThreePanelEarth => 'Earth';
}
