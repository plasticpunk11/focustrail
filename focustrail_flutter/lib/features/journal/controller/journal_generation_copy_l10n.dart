import '../../../domain/models/enums.dart';
import '../../../domain/models/journal_models.dart';
import '../../../domain/services/journal_generation_copy.dart';
import '../../../l10n/generated/app_localizations.dart';

/// ARB → 领域生成文案。仅在生成新页面时使用；历史页读取自身快照。
JournalGenerationCopy journalGenerationCopy(AppLocalizations l10n) =>
    JournalGenerationCopy(
      highlightsTitle: l10n.journalGenHighlightsTitle,
      pendingDate: l10n.journalRoutePending,
      hike: l10n.journalGenHike,
      slowNote: l10n.journalGenSlowNote,
      weatherSlowNote: l10n.journalGenWeatherSlowNote,
      routeDistance: l10n.journalGenRouteDistance,
      bestSeason: l10n.journalGenBestSeason,
      totalDistance: l10n.journalGenTotalDistance,
      viaMilestones: l10n.journalGenViaMilestones,
      milestoneSeparator: l10n.journalGenMilestoneSeparator,
      difficultyCaption: l10n.journalGenDifficultyCaption,
      fallbackQuote: l10n.journalGenFallbackQuote,
      fieldAtlasDayLabel: l10n.journalGenFieldAtlasDay,
      nightEditionKicker: l10n.journalGenNightEdition,
      travelEssayKicker: l10n.journalGenTravelEssay,
      timelineDayLabel: l10n.journalGenTimelineDay,
    );

String journalTemplateLabel(AppLocalizations l10n, String key) => switch (key) {
  'journalTplRouteGuide' => l10n.journalTplRouteGuide,
  'journalTplFieldAtlas' => l10n.journalTplFieldAtlas,
  'journalTplEditorial' => l10n.journalTplEditorial,
  'journalTplGallery' => l10n.journalTplGallery,
  'journalTplFilm' => l10n.journalTplFilm,
  'journalTplPostcard' => l10n.journalTplPostcard,
  'journalTplPolaroid' => l10n.journalTplPolaroid,
  'journalTplQuad' => l10n.journalTplQuad,
  'journalTplTimeline' => l10n.journalTplTimeline,
  _ => key,
};

String journalTemplateDescription(AppLocalizations l10n, String key) =>
    switch (key) {
      'journalTplRouteGuideDesc' => l10n.journalTplRouteGuideDesc,
      'journalTplFieldAtlasDesc' => l10n.journalTplFieldAtlasDesc,
      'journalTplEditorialDesc' => l10n.journalTplEditorialDesc,
      'journalTplGalleryDesc' => l10n.journalTplGalleryDesc,
      'journalTplFilmDesc' => l10n.journalTplFilmDesc,
      'journalTplPostcardDesc' => l10n.journalTplPostcardDesc,
      'journalTplPolaroidDesc' => l10n.journalTplPolaroidDesc,
      'journalTplQuadDesc' => l10n.journalTplQuadDesc,
      'journalTplTimelineDesc' => l10n.journalTplTimelineDesc,
      _ => key,
    };

String journalGenreLabel(AppLocalizations l10n, JournalTemplateGenre genre) =>
    switch (genre) {
      JournalTemplateGenre.mapGuide => l10n.journalGenreMapGuide,
      JournalTemplateGenre.editorial => l10n.journalGenreEditorial,
      JournalTemplateGenre.film => l10n.journalGenreFilm,
      JournalTemplateGenre.scrapbook => l10n.journalGenreScrapbook,
    };

String journalOptionLabel(AppLocalizations l10n, WireEnum value) {
  if (value is JournalPaperStyle) {
    return switch (value) {
      JournalPaperStyle.mintDots => l10n.journalPaperMintDots,
      JournalPaperStyle.creamDots => l10n.journalPaperCreamDots,
      JournalPaperStyle.kraftDots => l10n.journalPaperKraftDots,
      JournalPaperStyle.linenGrid => l10n.journalPaperLinenGrid,
      JournalPaperStyle.darkFilm => l10n.journalPaperDarkFilm,
      JournalPaperStyle.sageMatte => l10n.journalPaperSageMatte,
      JournalPaperStyle.newsprint => l10n.journalPaperNewsprint,
      JournalPaperStyle.parchmentMap => l10n.journalPaperParchmentMap,
      JournalPaperStyle.cyanotypeStar => l10n.journalPaperCyanotypeStar,
      JournalPaperStyle.sakuraLetter => l10n.journalPaperSakuraLetter,
    };
  }
  if (value is JournalFontStyle) {
    return switch (value) {
      JournalFontStyle.handwriting => l10n.journalFontHandwriting,
      JournalFontStyle.literary => l10n.journalFontLiterary,
      JournalFontStyle.playful => l10n.journalFontPlayful,
      JournalFontStyle.retro => l10n.journalFontRetro,
    };
  }
  if (value is JournalPhotoFrameStyle) {
    return switch (value) {
      JournalPhotoFrameStyle.polaroid => l10n.journalFramePolaroid,
      JournalPhotoFrameStyle.washiTape => l10n.journalFrameWashiTape,
      JournalPhotoFrameStyle.roundClip => l10n.journalFrameRoundClip,
      JournalPhotoFrameStyle.dieCut => l10n.journalFrameDieCut,
      JournalPhotoFrameStyle.filmStrip => l10n.journalFrameFilmStrip,
      JournalPhotoFrameStyle.postcard => l10n.journalFramePostcard,
      JournalPhotoFrameStyle.editorialMat => l10n.journalFrameEditorialMat,
    };
  }
  if (value is JournalTapeStyle) {
    return switch (value) {
      JournalTapeStyle.yellowDots => l10n.journalTapeYellowDots,
      JournalTapeStyle.blueStripes => l10n.journalTapeBlueStripes,
      JournalTapeStyle.sageKraft => l10n.journalTapeSageKraft,
      JournalTapeStyle.crimsonGingham => l10n.journalTapeCrimsonGingham,
    };
  }
  if (value is JournalDoodleKind) {
    return switch (value) {
      JournalDoodleKind.heart => l10n.journalDoodleHeart,
      JournalDoodleKind.star => l10n.journalDoodleStar,
      JournalDoodleKind.arrow => l10n.journalDoodleArrow,
      JournalDoodleKind.compass => l10n.journalDoodleCompass,
      JournalDoodleKind.spark => l10n.journalDoodleSpark,
      JournalDoodleKind.pin => l10n.journalDoodlePin,
      JournalDoodleKind.waxSeal => l10n.journalDoodleWaxSeal,
      JournalDoodleKind.boardingPass => l10n.journalDoodleBoardingPass,
      JournalDoodleKind.daisy => l10n.journalDoodleDaisy,
      JournalDoodleKind.postPigeon => l10n.journalDoodlePostPigeon,
      JournalDoodleKind.starOrbit => l10n.journalDoodleStarOrbit,
    };
  }
  return value.wire;
}

String journalVariantLabel(AppLocalizations l10n, String key) => switch (key) {
  'journalVarMintJournal' => l10n.journalVarMintJournal,
  'journalVarKraftRetro' => l10n.journalVarKraftRetro,
  'journalVarSageGuide' => l10n.journalVarSageGuide,
  'journalVarSageAtlas' => l10n.journalVarSageAtlas,
  'journalVarCreamMirror' => l10n.journalVarCreamMirror,
  'journalVarNewsNotes' => l10n.journalVarNewsNotes,
  'journalVarNewsDay' => l10n.journalVarNewsDay,
  'journalVarDarkIssue' => l10n.journalVarDarkIssue,
  'journalVarLinenGrid' => l10n.journalVarLinenGrid,
  'journalVarWhiteGallery' => l10n.journalVarWhiteGallery,
  'journalVarDarkGallery' => l10n.journalVarDarkGallery,
  'journalVarNewsInstant' => l10n.journalVarNewsInstant,
  'journalVarDarkRoom' => l10n.journalVarDarkRoom,
  'journalVarKraftProof' => l10n.journalVarKraftProof,
  'journalVarWhitePrint' => l10n.journalVarWhitePrint,
  'journalVarKraftAir' => l10n.journalVarKraftAir,
  'journalVarCreamMail' => l10n.journalVarCreamMail,
  'journalVarMintBreeze' => l10n.journalVarMintBreeze,
  'journalVarCreamCollage' => l10n.journalVarCreamCollage,
  'journalVarMintMirror' => l10n.journalVarMintMirror,
  'journalVarKraftMail' => l10n.journalVarKraftMail,
  'journalVarCreamQuad' => l10n.journalVarCreamQuad,
  'journalVarDarkWall' => l10n.journalVarDarkWall,
  'journalVarSageMix' => l10n.journalVarSageMix,
  'journalVarMintSchedule' => l10n.journalVarMintSchedule,
  'journalVarCreamSymmetry' => l10n.journalVarCreamSymmetry,
  'journalVarNewsDocumentary' => l10n.journalVarNewsDocumentary,
  _ => key,
};
