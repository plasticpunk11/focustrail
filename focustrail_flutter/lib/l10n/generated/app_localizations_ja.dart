// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'FocusTrail';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonConfirm => '決定';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonBack => '戻る';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonLoading => '読み込み中';

  @override
  String get commonOptions => 'オプション';

  @override
  String commonDangerousAction(String label) {
    return '$label（危険な操作）';
  }

  @override
  String get tabHome => '旅';

  @override
  String get tabExplore => '探索';

  @override
  String get tabSchedule => '予定';

  @override
  String get tabJournal => '旅ノート';

  @override
  String get journalHubTitle => '旅の記録';

  @override
  String journalSectionPages(int count) {
    return 'ページ ($count)';
  }

  @override
  String get journalSectionAchievements => '実績';

  @override
  String get journalCreate => '作る';

  @override
  String get journalContinueDraft => '下書きを続ける';

  @override
  String get journalNewPage => '新しいページ';

  @override
  String get journalEditPage => 'このページを編集';

  @override
  String get journalDeletePage => 'ページを削除';

  @override
  String get journalDeletePageTitle => 'このページを削除しますか？';

  @override
  String get journalDeletePageMessage => '元に戻せません。獲得済みの実績と制作累計は保持されます。';

  @override
  String get journalSaving => '保存中';

  @override
  String get journalSave => '保存';

  @override
  String get journalSaved => '手帳に収録しました';

  @override
  String get journalSaveFailed => '保存できませんでした。再試行してください。';

  @override
  String get journalDraftSaveFailed => '下書きを保存できません。空き容量を確認してください。';

  @override
  String get journalDiscardTitle => '未保存の変更を破棄しますか？';

  @override
  String get journalDiscardMessage => '終了前に手帳へ保存できます。破棄しても自動下書きは次の保存まで残ります。';

  @override
  String get journalDiscard => '破棄';

  @override
  String get journalContinueEditing => '編集を続ける';

  @override
  String get journalUndo => '元に戻す';

  @override
  String get journalRedo => 'やり直す';

  @override
  String get journalNoPages => '保存済みのページはありません';

  @override
  String journalPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get journalPreviousPage => '前のページ';

  @override
  String get journalNextPage => '次のページ';

  @override
  String get journalToolTrip => '旅';

  @override
  String get journalToolTemplate => '版式';

  @override
  String get journalToolSticker => 'シール';

  @override
  String get journalToolFrame => '額縁';

  @override
  String get journalToolBrush => 'ペン';

  @override
  String get journalToolStyle => 'スタイル';

  @override
  String get journalSelectRoute => 'ルートを選択';

  @override
  String get journalRoutePending => '未出発';

  @override
  String get journalRemix => 'シャッフル';

  @override
  String get journalSameLayoutCycle => '同じ版で着せ替え';

  @override
  String journalStyleVariantCount(int current) {
    return 'スタイル $current/3';
  }

  @override
  String get journalGenreMapGuide => 'マップガイド';

  @override
  String get journalGenreEditorial => '雑誌ミニマル';

  @override
  String get journalGenreFilm => 'フィルム';

  @override
  String get journalGenreScrapbook => 'スクラップ';

  @override
  String journalPhotoCountUnit(int count) {
    return '$count枚';
  }

  @override
  String get journalHasMapBadge => 'マップ';

  @override
  String get journalPaper => '紙';

  @override
  String get journalFrame => '額縁';

  @override
  String get journalRotateLeft => '左へ回転';

  @override
  String get journalRotateRight => '右へ回転';

  @override
  String get journalLayerUp => '前面へ';

  @override
  String get journalLayerDown => '背面へ';

  @override
  String get journalDeleteElement => '要素を削除';

  @override
  String get journalEditText => '文字を編集';

  @override
  String get journalTextTitle => 'タイトル';

  @override
  String get journalTextSubtitle => 'サブタイトル';

  @override
  String get journalTextBody => '本文';

  @override
  String get journalTextCaption => '文字';

  @override
  String get journalTextMeta => '小さな文字 / 日時と場所';

  @override
  String get journalHeading => '見出し';

  @override
  String get journalOk => '完了';

  @override
  String get journalBrushPen => 'ペン';

  @override
  String get journalBrushHighlighter => '蛍光ペン';

  @override
  String get journalBrushUndo => '線を元に戻す';

  @override
  String get journalBrushClear => '線を消去';

  @override
  String get journalPhotos => 'ルート写真';

  @override
  String get journalRouteImageHint => 'ルート資料の画像で、今回の実際の写真ではありません';

  @override
  String get journalReplacePhoto => '写真を変更';

  @override
  String get journalAddPhoto => '写真を追加';

  @override
  String get journalLockedReward => '実績を受け取ると解放';

  @override
  String journalLockedRewardCondition(String title, String condition) {
    return '「$title」を受け取ると解放：$condition';
  }

  @override
  String get journalLoadingRoutes => 'ルートを読み込み中…';

  @override
  String get journalLoadFailed => '旅記を読み込めません';

  @override
  String journalCorruptedPages(int count) {
    return '破損した $count ページをスキップしました';
  }

  @override
  String get journalAchDomainFocus => '集中の深さ';

  @override
  String get journalAchDomainRhythm => 'リズム';

  @override
  String get journalAchDomainRoute => 'ルートと探索';

  @override
  String get journalAchDomainCollection => 'コレクションと手帳';

  @override
  String get journalAchClaim => '受け取る';

  @override
  String get journalAchClaimed => '収録済み';

  @override
  String get journalAchGoUse => '使う';

  @override
  String journalAchProgress(String current, int target) {
    return '$current / $target';
  }

  @override
  String get journalTravelerRankTrail01 => '山道の旅人';

  @override
  String get journalTravelerRankVoyager06 => '山径の旅人';

  @override
  String get journalTravelerRankRanger12 => '深林の歩き手';

  @override
  String get journalTravelerRankSummit24 => '山と海の旅人';

  @override
  String get journalAchFirstStepTitle => '最初の一歩';

  @override
  String get journalAchFirstStepDesc => '最初の集中を完了する';

  @override
  String get journalAchTenHoursTitle => '十時間の山道';

  @override
  String get journalAchTenHoursDesc => '有効集中時間を累計 600 分にする';

  @override
  String get journalAchZeroDistractTitle => '静水の心';

  @override
  String get journalAchZeroDistractDesc => '分心ゼロの集中を 5 回完了する';

  @override
  String get journalAchFiftyMinutesTitle => '一気呵成';

  @override
  String get journalAchFiftyMinutesDesc => '1 回の集中で 50 分に到達する';

  @override
  String get journalAchNinetyZenTitle => '深林独行';

  @override
  String get journalAchNinetyZenDesc => '同じ集中で 90 分以上、かつ分心ゼロ';

  @override
  String get journalAchDayFourHoursTitle => '山中の一日';

  @override
  String get journalAchDayFourHoursDesc => '1 日の有効集中が 240 分に到達する';

  @override
  String get journalAchFiftySessionsTitle => '歩みを止めず';

  @override
  String get journalAchFiftySessionsDesc => '集中セッションを 50 回完了する';

  @override
  String get journalAchThreeDayStreakTitle => '三日の息づかい';

  @override
  String get journalAchThreeDayStreakDesc => '最長連続 3 日の集中記録を達成する';

  @override
  String get journalAchSevenDayStreakTitle => '七日の山行';

  @override
  String get journalAchSevenDayStreakDesc => '最長連続 7 日の集中記録を達成する';

  @override
  String get journalAchFiveDaysWeekTitle => '一週間に五程';

  @override
  String get journalAchFiveDaysWeekDesc => '任意の 7 日間で 5 日集中する';

  @override
  String get journalAchDawnFocusTitle => '晨光の出発';

  @override
  String get journalAchDawnFocusDesc => '05:00〜08:00 に集中を完了する';

  @override
  String get journalAchNightFocusTitle => '星夜の帰路';

  @override
  String get journalAchNightFocusDesc => '22:00〜02:00 に集中を完了する';

  @override
  String get journalAchFirstFinishTitle => '最初の到着';

  @override
  String get journalAchFirstFinishDesc => '最初の実ルートを完走する';

  @override
  String get journalAchThreePeaksTitle => '尾根の漫游者';

  @override
  String get journalAchThreePeaksDesc => '3 ルート完走、または 3 ルートの手帳を保存';

  @override
  String get journalAchHundredKmTitle => '百キロの丈量';

  @override
  String get journalAchHundredKmDesc => '累計徒步距離が 100 km に到達する';

  @override
  String get journalAchRouteRevisitTitle => '故道との再会';

  @override
  String get journalAchRouteRevisitDesc => '同じルートを 5 回完走する';

  @override
  String get journalAchRouteSingleRunTitle => '一気に走完';

  @override
  String get journalAchRouteSingleRunDesc => '1 回の集中でルート全距離を進む';

  @override
  String get journalAchFiveRoutesTitle => '五つの径';

  @override
  String get journalAchFiveRoutesDesc => '異なる 5 ルートを完走する';

  @override
  String get journalAchThousandKmTitle => '千里の道';

  @override
  String get journalAchThousandKmDesc => '累計徒步距離が 1000 km に到達する';

  @override
  String get journalAchTenStrokesTitle => '筆の痕';

  @override
  String get journalAchTenStrokesDesc => '制作台で筆跡を累計 10 本残す';

  @override
  String get journalAchThreeExportsTitle => '山頁を送る';

  @override
  String get journalAchThreeExportsDesc => '手帳画像の書き出しに 3 回成功する';

  @override
  String get journalAchFirstJournalTitle => '最初の言葉';

  @override
  String get journalAchFirstJournalDesc => '最初の手帳ページを保存する';

  @override
  String get journalAchTenJournalsTitle => '山の日記';

  @override
  String get journalAchTenJournalsDesc => '手帳ページを 10 枚保存する';

  @override
  String get journalAchTenPhotosTitle => '光と影';

  @override
  String get journalAchTenPhotosDesc => '保存済みページに写真を 10 枚収録する';

  @override
  String get journalExportBook => '本全体を長画像で書き出す';

  @override
  String get journalExportSuccess => '手帳画像を保存しました';

  @override
  String get journalExportFailed => '書き出しに失敗しました。再試行してください。';

  @override
  String get journalExporting => '書き出し中…';

  @override
  String get journalBookExportTitle => '拾光旅行総手帳';

  @override
  String journalBookExportSubtitle(int count) {
    return '$count ページの旅の記録';
  }

  @override
  String get journalGenHighlightsTitle => '見どころ';

  @override
  String get journalGenHike => 'ハイキング';

  @override
  String get journalGenSlowNote => '補給を忘れず、ゆっくり歩こう〜';

  @override
  String journalGenWeatherSlowNote(String weather) {
    return '$weather、ゆっくり歩こう〜';
  }

  @override
  String journalGenRouteDistance(String km, int elevation) {
    return '$km km · 登り $elevation m';
  }

  @override
  String journalGenBestSeason(String season) {
    return 'ベストシーズン：$season';
  }

  @override
  String journalGenTotalDistance(String km, int elevation) {
    return '全長 $km km、累計登り $elevation m';
  }

  @override
  String journalGenViaMilestones(String milestones) {
    return '$milestonesを経由';
  }

  @override
  String get journalGenMilestoneSeparator => '、';

  @override
  String journalGenDifficultyCaption(int difficulty, String km, int elevation) {
    return '難易度 $difficulty/5 · $km km · 登り $elevation m。';
  }

  @override
  String journalGenFallbackQuote(int days, String theme) {
    return '$days 日間 · $theme、ゆっくり歩く価値あり。';
  }

  @override
  String journalGenFieldAtlasDay(String distance) {
    return '軌跡ルート · $distance';
  }

  @override
  String get journalGenNightEdition => 'NIGHT EDITION · 夜の特刊';

  @override
  String get journalGenTravelEssay => 'TRAVEL ESSAY · 旅のエッセイ';

  @override
  String journalGenTimelineDay(String day, String date) {
    return '$day 日目 · $date';
  }

  @override
  String get journalTplRouteGuide => 'ルートガイド';

  @override
  String get journalTplRouteGuideDesc => 'ルートマップ＋写真2枚＋見どころ';

  @override
  String get journalTplFieldAtlas => 'フィールド手描き図鑑';

  @override
  String get journalTplFieldAtlasDesc => '大きな地図＋写真1枚＋タイムスケジュール';

  @override
  String get journalTplEditorial => '雑誌風2カラム';

  @override
  String get journalTplEditorialDesc => '大型ビジュアル＋長文エッセイ · シールなし';

  @override
  String get journalTplGallery => 'ミニマル三連ギャラリー';

  @override
  String get journalTplGalleryDesc => '余白のある3枚グリッド · 短いコピー';

  @override
  String get journalTplFilm => '暗室35mmフィルム';

  @override
  String get journalTplFilmDesc => 'ダークなネガ＋3コマフィルム＋半券';

  @override
  String get journalTplPostcard => '航空便ポストカード';

  @override
  String get journalTplPostcardDesc => '切手付きポストカード＋クラフト紙の一筆箋';

  @override
  String get journalTplPolaroid => 'ポラロイドコラージュ';

  @override
  String get journalTplPolaroidDesc => '傾けた3枚＋付箋＋小さな星';

  @override
  String get journalTplQuad => '4コマ写真ウォール';

  @override
  String get journalTplQuadDesc => '4枚のミックスフレーム＋切符＋落書き';

  @override
  String get journalTplTimeline => 'スロータイム手帳';

  @override
  String get journalTplTimelineDesc => 'タイムライン＋写真2枚＋手書きメモ';

  @override
  String get journalMix1p => '1枚・長文エッセイ';

  @override
  String get journalMix1pDesc => 'メイン写真1枚と長文エッセイ';

  @override
  String get journalMix2p => '2枚・ルートガイド';

  @override
  String get journalMix2pDesc => '手描きマップと写真2枚、見どころ';

  @override
  String get journalMix3p => '3枚・ライトな付箋風';

  @override
  String get journalMix3pDesc => '写真3枚のコラージュに付箋と切符';

  @override
  String get journalMix4p => '4枚・4コマ写真ウォール';

  @override
  String get journalMix4pDesc => '旅の一瞬4枚と簡潔なフレーズ';

  @override
  String get journalVarMintJournal => 'ミント手帳';

  @override
  String get journalVarKraftRetro => 'クラフトレトロ';

  @override
  String get journalVarSageGuide => 'セージガイド';

  @override
  String get journalVarSageAtlas => 'セージ図鑑';

  @override
  String get journalVarCreamMirror => 'クリームミラー';

  @override
  String get journalVarNewsNotes => '新聞手記';

  @override
  String get journalVarNewsDay => '新聞の昼';

  @override
  String get journalVarDarkIssue => 'ダーク特刊';

  @override
  String get journalVarLinenGrid => '生成りの方眼';

  @override
  String get journalVarWhiteGallery => 'ホワイトギャラリー';

  @override
  String get journalVarDarkGallery => 'ダークギャラリー';

  @override
  String get journalVarNewsInstant => 'クラフトポラロイド';

  @override
  String get journalVarDarkRoom => '暗室ブラック';

  @override
  String get journalVarKraftProof => 'クラフト校正刷り';

  @override
  String get journalVarWhitePrint => 'ホワイトプリント';

  @override
  String get journalVarKraftAir => 'クラフト航空便';

  @override
  String get journalVarCreamMail => 'クリームの便り';

  @override
  String get journalVarMintBreeze => 'ミントブリーズ';

  @override
  String get journalVarCreamCollage => 'クリームコラージュ';

  @override
  String get journalVarMintMirror => 'ミントミラー';

  @override
  String get journalVarKraftMail => 'クラフトの便り';

  @override
  String get journalVarCreamQuad => 'クリーム4コマ';

  @override
  String get journalVarDarkWall => '暗室フィルムウォール';

  @override
  String get journalVarSageMix => 'セージミックス';

  @override
  String get journalVarMintSchedule => 'ミントスケジュール';

  @override
  String get journalVarCreamSymmetry => 'クリームシンメトリー';

  @override
  String get journalVarNewsDocumentary => '新聞ドキュメンタリー';

  @override
  String get journalPaperMintDots => 'ミントドット';

  @override
  String get journalPaperCreamDots => 'クリームドット';

  @override
  String get journalPaperKraftDots => 'クラフトドット';

  @override
  String get journalPaperLinenGrid => 'リネン方眼';

  @override
  String get journalPaperDarkFilm => '暗室ブラック';

  @override
  String get journalPaperSageMatte => 'セージ';

  @override
  String get journalPaperNewsprint => '古新聞';

  @override
  String get journalPaperParchmentMap => '羊皮紙マップ';

  @override
  String get journalPaperCyanotypeStar => 'シアノタイプ星夜';

  @override
  String get journalPaperSakuraLetter => '桜の便箋';

  @override
  String get journalFontHandwriting => '手書き';

  @override
  String get journalFontLiterary => '文学';

  @override
  String get journalFontPlayful => '遊び心';

  @override
  String get journalFontRetro => 'レトロ';

  @override
  String get journalFramePolaroid => 'ポラロイド';

  @override
  String get journalFrameWashiTape => '和紙テープ';

  @override
  String get journalFrameRoundClip => '円形トリミング';

  @override
  String get journalFrameDieCut => 'ダイカット白縁';

  @override
  String get journalFrameFilmStrip => '映画フィルム';

  @override
  String get journalFramePostcard => '航空便ポストカード';

  @override
  String get journalFrameEditorialMat => '雑誌風マット';

  @override
  String get journalTapeYellowDots => 'イエロードット';

  @override
  String get journalTapeBlueStripes => 'ブルーストライプ';

  @override
  String get journalTapeSageKraft => 'セージ';

  @override
  String get journalTapeCrimsonGingham => 'レッドギンガム';

  @override
  String get journalDoodleHeart => 'ハート';

  @override
  String get journalDoodleStar => '星';

  @override
  String get journalDoodleArrow => '矢印';

  @override
  String get journalDoodleCompass => 'コンパス';

  @override
  String get journalDoodleSpark => 'きらめき';

  @override
  String get journalDoodlePin => 'ピン';

  @override
  String get journalDoodleWaxSeal => 'シーリングスタンプ';

  @override
  String get journalDoodleBoardingPass => '搭乗券';

  @override
  String get journalDoodleDaisy => 'デイジー';

  @override
  String get journalDoodlePostPigeon => '伝書鳩';

  @override
  String get journalDoodleStarOrbit => '星の軌道';

  @override
  String get journalExportPng => '現在のページを書き出す';

  @override
  String get journalBrushWidthFine => '細';

  @override
  String get journalBrushWidthMedium => '中';

  @override
  String get journalBrushWidthBold => '太';

  @override
  String get tabArchive => '軌跡';

  @override
  String get focusDefaultTagName => '集中';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '$minutes 分間集中しました。タップして振り返るか、そのまま進みましょう。';
  }

  @override
  String get commonReset => 'リセット';

  @override
  String get commonAll => 'すべて';

  @override
  String get exploreLoadingRoutes => 'ルートを読み込み中…';

  @override
  String get exploreSearchHint => 'ルート、山、地域を検索...';

  @override
  String get exploreClearSearch => '検索をクリア';

  @override
  String exploreSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のルートが見つかりました',
    );
    return '$_temp0';
  }

  @override
  String exploreSearchAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このエリアに $count 件のルート',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilter => '絞り込み';

  @override
  String exploreFilterWithCount(int count) {
    return '絞り込み ($count)';
  }

  @override
  String get exploreNoResults => '条件に合うルートがありません。絞り込みや検索語を調整してください。';

  @override
  String get exploreFilterTitle => '絞り込みと凡例';

  @override
  String get exploreRegion => '地域';

  @override
  String get exploreRegionAll => 'すべての地域';

  @override
  String get exploreRegionChina => '中国国内';

  @override
  String get exploreRegionIntl => '海外の定番';

  @override
  String get exploreDifficulty => '難易度';

  @override
  String get exploreDifficultyEasy => '入門 1-2★';

  @override
  String get exploreDifficultyMid => '中級 3★';

  @override
  String get exploreDifficultyHard => '挑戦 4-5★';

  @override
  String get exploreAccess => '解放方法';

  @override
  String get explorePriceFree => '無料ルート';

  @override
  String get explorePricePaid => 'プレミアム / Pro';

  @override
  String get exploreLegendCompleted => '完了済みルート';

  @override
  String get exploreLegendPending => '未踏のルート';

  @override
  String get exploreLegendStartFinish => '▲ 起点 · ✓ 到達';

  @override
  String exploreViewRoutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のルートを見る',
    );
    return '$_temp0';
  }

  @override
  String exploreRouteNotFound(String routeId) {
    return 'ルートが見つかりません：$routeId';
  }

  @override
  String explorePaceMain(int meters) {
    return '集中 1 分で $meters m 前進';
  }

  @override
  String get explorePaceSub => '分割して何度でも · 進捗は自動保存';

  @override
  String exploreBestSeason(String season) {
    return 'ベストシーズン：$season';
  }

  @override
  String get exploreTrailPreview => 'ルート軌跡';

  @override
  String exploreMilestonesCount(int count) {
    return '沿道のマイルストーン ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '表紙写真：$credit';
  }

  @override
  String exploreFocusCost(String duration) {
    return '必要集中 $duration';
  }

  @override
  String exploreGainAndMax(int max) {
    return '累積標高 · 最高 $max m';
  }

  @override
  String exploreDifficultySemantics(int difficulty) {
    return '難易度 $difficulty / 5';
  }

  @override
  String exploreDifficultyValue(String label) {
    return '難易度 · $label';
  }

  @override
  String get difficultyEasy1 => 'のんびり';

  @override
  String get difficultyEasy2 => '入門';

  @override
  String get difficultyModerate => 'ほどよい';

  @override
  String get difficultyHard => '挑戦';

  @override
  String get difficultyExtreme => '極限';

  @override
  String get exploreLockedMapHint => '未解放のルートは起点のプレビューのみ表示';

  @override
  String get exploreGoUnlock => 'ルートをアンロック';

  @override
  String get exploreYouAreHere => '現在地';

  @override
  String exploreProfileSemantics(String walked, String total, int max) {
    return '標高プロフィール、$walked / $total 歩行、最高 $max m';
  }

  @override
  String get exploreYourJourney => 'あなたの旅';

  @override
  String exploreNextStopFocus(String name, String duration) {
    return '次の地点 $name · あと $duration の集中';
  }

  @override
  String exploreFocusRemaining(String duration) {
    return 'あと $duration の集中';
  }

  @override
  String get exploreFinished => '完歩';

  @override
  String exploreFinishedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '完歩 · $dateString';
  }

  @override
  String get exploreFocusTotalLabel => '累計集中';

  @override
  String exploreHikeProgressSemantics(String percent) {
    return 'ハイク進捗 $percent%';
  }

  @override
  String exploreRemainingDistance(String distance) {
    return '残り $distance';
  }

  @override
  String exploreTotalDistance(String km) {
    return '全長 $km km';
  }

  @override
  String exploreSessionStats(String focus, int distractions, int abandons) {
    return '累計集中 $focus · 気散り $distractions 回 · 中断 $abandons 回';
  }

  @override
  String get exploreMilestoneStart => '起点';

  @override
  String get exploreMilestoneFinish => '終点';

  @override
  String get exploreMilestoneNext => '次の地点';

  @override
  String exploreMilestoneSemantics(String name, String distance) {
    return '$name、$distance';
  }

  @override
  String explorePreTripNotice(String notice) {
    return '出発前の注意：$notice';
  }

  @override
  String exploreAltitudeRisk(int ele) {
    return '最高点 $ele m — 高山病のリスクがあります。実際の登山では高度順応の時間を確保してください。';
  }

  @override
  String get exploreUnlockPro => 'Pro 会員なら無料で解放';

  @override
  String exploreUnlockPrice(String price) {
    return 'このルートを解放 ¥$price';
  }

  @override
  String get exploreHikeAgain => 'このルートをもう一度歩く';

  @override
  String exploreResumeFromCheckpoint(String distance) {
    return '続きから歩く · $distance 済み';
  }

  @override
  String get exploreStartFromHere => 'このトレックを開始';

  @override
  String get exploreUpgradePro => 'Pro にアップグレード';

  @override
  String get explorePauseLimitNotice =>
      '無料版で同時に保留できるルートは 3 件までです。完了または再開するか、Pro にアップグレードすると無制限に保留できます。';

  @override
  String get homeOpenSettings => '設定を開く';

  @override
  String get homeSeasonal => '今の季節の特集';

  @override
  String get homeSwipeMore => '横にスワイプ ›';

  @override
  String get homeEditorsPicks => '編集部セレクト · 世界のルート';

  @override
  String get homeAllMore => 'すべて ›';

  @override
  String get homeByMood => '気分から選ぶ';

  @override
  String get homeWorldRoutes => '世界のルート · ゆっくり歩く';

  @override
  String get homeTotalMileage => '累計歩行距離';

  @override
  String get homeFinishedJourneys => '完了した旅';

  @override
  String get homeExplorableRoutes => '探索できるルート';

  @override
  String get homeJourneyCountUnit => '件';

  @override
  String get homeRouteCountUnit => '件';

  @override
  String homeDifficultyShort(int difficulty) {
    return '難易度 $difficulty';
  }

  @override
  String get homeGoalDone => '今日の目標は達成しました。ここから先はすべておまけです。';

  @override
  String homeGoalLeftLate(int minutes) {
    return 'あと $minutes 分。夜も深いので、明日に回しても大丈夫。';
  }

  @override
  String homeGoalLeftMorning(Object minutes) {
    return 'あと $minutes 分。午前中は集中にぴったりです。';
  }

  @override
  String homeGoalLeftAfternoon(Object minutes) {
    return 'あと $minutes 分。午後、時間があれば出発しましょう。';
  }

  @override
  String homeGoalLeftEvening(Object minutes) {
    return 'あと $minutes 分。夜、時間ができたらいつでも出発できます。';
  }

  @override
  String get homeTodayFocus => '今日の集中';

  @override
  String homeStreakDays(int days) {
    return '$days 日連続';
  }

  @override
  String homeGoalMinutes(int goal) {
    return '/ $goal 分';
  }

  @override
  String homeScheduleSummary(int count, int done) {
    return '今日の予定 · $count 件 · 完了 $done 件';
  }

  @override
  String get homeViewSchedule => '予定を見る ›';

  @override
  String homeCurrentTrek(String region) {
    return '進行中 · $region';
  }

  @override
  String get homeStartJourney => '旅を始める';

  @override
  String get homeStartJourneySubtitle => '世界のルートを選んで、今すぐ出発';

  @override
  String get homePartySemantics => '仲間とハイク、グループを作成';

  @override
  String get homePartyTitle => '仲間と歩く';

  @override
  String get homePartySubtitle => '友達を誘って一緒に歩こう · 最大 4 人';

  @override
  String get homePartyCreate => '作成';

  @override
  String homeRouteMeta(String km, int difficulty) {
    return '$km km · 難易度 $difficulty';
  }

  @override
  String get homeEditorsNote => '—— 編集部のひとこと';

  @override
  String homePendingFocusDetected(String route) {
    return '未確定の集中セッション：$route';
  }

  @override
  String homePendingFocusMinutes(int minutes) {
    return '$minutes 分記録済み';
  }

  @override
  String get homeDiscard => '破棄';

  @override
  String get homeDiscardPendingSemantics => '未確定の集中セッションを破棄';

  @override
  String get homeResumeTimer => 'タイマーを再開';

  @override
  String get homeDiscardPendingTitle => '未確定の集中を破棄しますか？';

  @override
  String homeDiscardPendingMessage(Object minutes) {
    return '記録済みの $minutes 分は旅に反映されません。';
  }

  @override
  String get homeSeason1Kicker => '季節の特集 · 立冬';

  @override
  String get homeSeason1Title => '今年最初の雪線を見に行こう';

  @override
  String get homeSeason1Desc => '寒気が南下し、雪線はそっと下がり始めています。';

  @override
  String get homeSeason2Kicker => '季節の特集 · 深秋';

  @override
  String get homeSeason2Title => '山で紅葉を一枚拾う';

  @override
  String get homeSeason2Desc => '山々が色づき、一年で最も濃い秋を迎えています。';

  @override
  String get homeSeason3Kicker => '季節の特集 · 春';

  @override
  String get homeSeason3Title => '草甸が芽吹く山へ';

  @override
  String get homeSeason3Desc => '雪線が退き、草甸と雲海が順に目を覚まします。';

  @override
  String get homeSeason4Kicker => '季節の特集 · 夏';

  @override
  String get homeSeason4Title => '火口で日の出を待つ';

  @override
  String get homeSeason4Desc => '七月に開山。夜明け前に剣峰へ。';

  @override
  String get homeMoodCloudSea => '雲海の上';

  @override
  String get homeMoodPilgrimage => '巡礼の長路';

  @override
  String get homeMoodSnowline => '雪線チャレンジ';

  @override
  String get homeMoodDayHike => '日帰りの山';

  @override
  String get homeQuote1 => '水の尽きる所まで行き、座って雲の湧くのを見る。';

  @override
  String get homeQuote2 => '絶頂に登り、眼下の山々を小さく見る。';

  @override
  String get homeQuote3 => '道は遠く長い。私は上下に求め続ける。';

  @override
  String get homeQuote4 => '山はただそこにある。';

  @override
  String get homeQuote5 => '心が遠く離れれば、地は自ずと偏る。';

  @override
  String get homeQuote6 => '一蓑の雨、平生を任せて。';

  @override
  String get homeQuote7 => '東籬に菊を採り、悠然と南山を見る。';

  @override
  String get homeQuote8 => '青山はわがために妩媚なり。';

  @override
  String get homeQuote9 => '千里の行も足下より始まる。';

  @override
  String get homeQuote10 => '跬歩を積まざれば、千里に至らず。';

  @override
  String get homeQuote11 => 'ゆっくり歩いてこそ、景色が見える。';

  @override
  String get homeQuote12 => '山が私のもとへ来なければ、私が山へ向かう。';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSubtitle => '画面と内容に使う言語';

  @override
  String get settingsLanguageFollowSystemHint => '端末の言語に合わせます';

  @override
  String get settingsLanguageSystem => 'システムに従う';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageZhHant => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageJa => '日本語';

  @override
  String get settingsDefaultNickname => '山の旅人';

  @override
  String get commonDone => '完了';

  @override
  String get commonNext => '次へ';

  @override
  String get commonPrevious => '戻る';

  @override
  String get commonAdd => '追加';

  @override
  String get commonGotIt => '了解';

  @override
  String get commonShare => '共有';

  @override
  String get commonCollapse => '閉じる';

  @override
  String commonElevationMeters(int meters) {
    return '標高 $meters m';
  }

  @override
  String get focusSessionTimerHintCountdown => '目標時間を設定し、終了時に自動で精算します';

  @override
  String get focusSessionTimerHintCountup => '目標なし。自由に集中し、いつでも終了できます';

  @override
  String get focusSessionTimerHintPomodoro => '歩く時間と休む時間を決めたリズムで繰り返します';

  @override
  String get focusSessionCloseDeparture => '出発設定を閉じる';

  @override
  String get focusSessionReady => '山路へ出発します';

  @override
  String get focusSessionTimerMode => 'タイマーモード';

  @override
  String focusSessionDurationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String focusSessionPomoPerRound(int minutes) {
    return '$minutes 分 / ラウンド';
  }

  @override
  String get focusSessionTimerCountdown => 'カウントダウン';

  @override
  String get focusSessionTimerCountup => 'カウントアップ';

  @override
  String get focusSessionTimerPomodoro => 'ポモドーロ';

  @override
  String get focusSessionCountupDescription =>
      '00:00 から上向きに計測します（1 回最大 240 分）。カウントダウンのアラームで集中を妨げず、「集中を終了」をタップすると実際の時間で距離を精算します。';

  @override
  String get focusSessionTagsSection => '集中タグ';

  @override
  String get focusSessionNewTag => '新しいタグ';

  @override
  String get focusSessionTagPlaceholder => 'タグ名を入力（例：論文修正）';

  @override
  String get focusSessionDeveloperOptions => '開発者オプション';

  @override
  String get focusSessionDistractionMonitor => '集中妨害の検出';

  @override
  String focusSessionDistractionHint(int seconds) {
    return '$seconds 秒以上アプリを離れると、タイマーを穏やかに一時停止します';
  }

  @override
  String get focusSessionDistractionOffHint => '離脱検出はオフです。タイマーは自動停止しません';

  @override
  String focusSessionRouteMeta(String distance, int difficulty, int days) {
    return '$distance km · 難易度 $difficulty · 目安 $days 日';
  }

  @override
  String get focusSessionInviteTitle => '友達を誘って一緒に';

  @override
  String get focusSessionInviteSubtitle => 'ルートを選んだら、友達を誘って一緒に歩こう';

  @override
  String get focusSessionInvite => '招待';

  @override
  String focusSessionPomoFocus(int minutes) {
    return '歩行 $minutes 分';
  }

  @override
  String focusSessionPomoBreak(int minutes) {
    return '休憩 $minutes 分';
  }

  @override
  String focusSessionPomoRounds(int count) {
    return '× $count ラウンド';
  }

  @override
  String focusSessionPomoLongBreak(int minutes) {
    return '長めの休憩 $minutes 分';
  }

  @override
  String get focusSessionPomoExplanation =>
      '1 ラウンド歩くと自動で休憩に入ります。休憩中はタイマーが止まり、歩行距離も加算されません。';

  @override
  String focusSessionTagSelected(String name) {
    return '$name、選択中';
  }

  @override
  String focusSessionMoreTags(int count) {
    return 'さらに +$count';
  }

  @override
  String get focusSessionHoursMinutes => '時間:分';

  @override
  String get focusSessionDemoSpeedTitle => 'デモ移動速度';

  @override
  String get focusSessionDemoSpeedDescription =>
      '60× では 1 秒が 1 分に相当し、マイルストーンや遭遇をすばやく試せます';

  @override
  String get focusSessionDepart => '出発';

  @override
  String get focusSessionSoundWind => '山風';

  @override
  String get focusSessionSoundStream => 'せせらぎ';

  @override
  String get focusSessionSoundCampfire => '焚き火';

  @override
  String get focusSessionSoundRain => '小雨';

  @override
  String get focusSessionSoundBirds => '鳥の声';

  @override
  String get focusSessionSoundFootsteps => '足音';

  @override
  String get focusSessionSoundLeaves => '木の葉';

  @override
  String get focusSessionSoundSnowWind => '吹雪';

  @override
  String get focusSessionSoundCrickets => '夜の虫';

  @override
  String get focusSessionRouteMissing => 'ルートが見つからないか、公開されていません';

  @override
  String get focusSessionOvertime => '集中フロー延長中';

  @override
  String focusSessionTargetMode(int minutes) {
    return '目標 $minutes 分';
  }

  @override
  String get focusSessionCountupMode => 'フリー計測';

  @override
  String focusSessionPomodoroRound(int round, int cycles, String phase) {
    return '第 $round/$cycles ラウンド · $phase';
  }

  @override
  String get focusSessionPhaseFocus => '歩行';

  @override
  String get focusSessionPhaseShortBreak => '休憩';

  @override
  String get focusSessionPhaseLongBreak => '長めの休憩';

  @override
  String get focusSessionSprintFinish => 'ゴールへラストスパート';

  @override
  String focusSessionNextStop(String name) {
    return '次の地点：$name';
  }

  @override
  String focusSessionPartyTag(String tag) {
    return '$tag · 仲間と同行';
  }

  @override
  String get focusSessionSelf => '自分';

  @override
  String get focusSessionTeammateFallback => '仲間';

  @override
  String get focusSessionMixer => '環境音ミキサー';

  @override
  String get focusSessionMoreOptions => 'その他のオプション';

  @override
  String focusSessionSpeedSemantics(int multiplier) {
    return 'デモ速度 $multiplier×、タップで切り替え';
  }

  @override
  String get focusSessionPausedTitle => '移動を一時停止中';

  @override
  String get focusSessionPausedHint => 'その場で休憩中です。再開ボタンで続けられます';

  @override
  String get focusSessionResume => '再開';

  @override
  String get focusSessionPause => '一時停止';

  @override
  String get focusSessionEnd => '集中を終了';

  @override
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  ) {
    return '今回 +$walked · 進捗 $percent% · 残り $remaining';
  }

  @override
  String get focusSessionMixerTitle => '環境音ミキサー';

  @override
  String get focusSessionUnmute => 'ミュート解除';

  @override
  String get focusSessionMuteAll => 'すべてミュート';

  @override
  String focusSessionVolumeSemantics(String label) {
    return '$labelの音量、パーセント';
  }

  @override
  String focusSessionTargetReached(int minutes) {
    return '$minutes 分の目標を達成しました！';
  }

  @override
  String get focusSessionTargetPrompt =>
      '山の道があなたの決定を待っています。ここで宿営して精算するか、集中を続けて距離を伸ばしましょう。';

  @override
  String get focusSessionContinueOvertime => '集中を続ける';

  @override
  String get focusSessionCampAndSettle => '宿営して精算';

  @override
  String get focusSessionEndTitle => 'ここで宿営しますか？';

  @override
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  ) {
    return '今回の「$tag」の有効集中は $minutes 分（累計 $elapsed）です。$distance の行程を精算し、チェックポイントを保存します。';
  }

  @override
  String get focusSessionContinueFocus => '集中を続ける';

  @override
  String get focusSessionConfirmCamp => '宿営を確認';

  @override
  String get focusSessionAbandonTitle => '早めに宿営して進捗を保存';

  @override
  String get focusSessionAbandonMessage =>
      '自分を責めなくて大丈夫。歩いた距離はチェックポイントに残り、いつでも続きから再開できます。';

  @override
  String get focusSessionSlideToCamp => '右にスライドして宿営を確認';

  @override
  String get focusSessionCampProgressSemantics => '宿営確認の進捗、パーセント';

  @override
  String get focusSessionBackToFocus => '集中に戻る';

  @override
  String focusSessionPartyOnline(int count) {
    return 'オンラインの仲間 $count 人';
  }

  @override
  String focusSessionPartyWalked(String km, String goal) {
    return 'チーム合計 $km km$goal';
  }

  @override
  String focusSessionPartyGoalRemainingMinutes(int remaining) {
    return ' · 目標まであと $remaining 分';
  }

  @override
  String focusSessionPartyGoalRemainingKm(String remaining) {
    return ' · 目標まであと $remaining km';
  }

  @override
  String focusSessionPartyGoalMinutes(int target) {
    return 'チーム目標 · $target 分';
  }

  @override
  String focusSessionPartyGoalDoneMinutes(int done) {
    return '$done 分達成';
  }

  @override
  String focusSessionPartyGoalKm(String target) {
    return 'チーム目標 · $target km';
  }

  @override
  String focusSessionPartyGoalDoneKm(String done) {
    return '$done km達成';
  }

  @override
  String focusSessionMilestoneReached(String name) {
    return 'マイルストーン「$name」に到着';
  }

  @override
  String focusSessionSettleFailed(String error) {
    return '精算に失敗しました：$error';
  }

  @override
  String get focusSessionDefaultTag => '深い集中';

  @override
  String focusSessionAwayNotice(int seconds) {
    return 'ページを $seconds 秒離れたため、穏やかに一時停止しました。再開をタップして続けてください';
  }

  @override
  String get settlementDefaultTag => '静かな探索';

  @override
  String settlementTodayStats(int minutes, int days) {
    return '今日の累計集中 $minutes 分 · 連続 $days 日';
  }

  @override
  String settlementPosterFailed(String error) {
    return 'ポスターの生成に失敗しました：$error';
  }

  @override
  String get settlementSaveCard => 'カードを保存';

  @override
  String get settlementSavedToGallery => '写真アルバムに保存しました';

  @override
  String settlementSaveFailed(String error) {
    return '保存に失敗しました：$error';
  }

  @override
  String settlementShareFailed(String error) {
    return '共有に失敗しました：$error';
  }

  @override
  String settlementShareText(String route, String distance) {
    return '$route · 今回の歩行 +$distance';
  }

  @override
  String get settlementArrived => 'ルートの終点に到着';

  @override
  String get settlementCampRested => '今日は宿営して休憩';

  @override
  String settlementCampHeader(String status, String tag) {
    return '$status · $tag';
  }

  @override
  String get settlementEffectiveFocus => '有効集中時間';

  @override
  String get settlementSessionDistance => '今回の歩行';

  @override
  String get settlementCumulativeProgress => '累計進捗';

  @override
  String settlementProgressSemantics(String percent) {
    return '累計進捗 $percent%';
  }

  @override
  String settlementWalkedKm(String km) {
    return '歩行済み $km km';
  }

  @override
  String settlementTotalKm(String km) {
    return '全長 $km km';
  }

  @override
  String get settlementCheckpointSaved => 'チェックポイントを保存しました。次回は現在地から続けられます。';

  @override
  String settlementOverflow(String distance) {
    return 'ゴールを超えた $distance も累計総距離に加算されました';
  }

  @override
  String settlementMilestoneUnlocked(String names) {
    return '新しいマイルストーンを解放：$names';
  }

  @override
  String get settlementContinueSouvenir => '旅の記録を見る';

  @override
  String get settlementBackHome => 'ホームに戻る';

  @override
  String get settlementAgain => 'もう一度';

  @override
  String get settlementGenerateShareCard => '共有カードを作る';

  @override
  String get archiveLoadFailed => '集中記録を読み込めませんでした';

  @override
  String archivePeriodRecordsTitle(String period) {
    return '$periodの集中記録';
  }

  @override
  String archivePeriodRecordsSubtitle(
    String range,
    String duration,
    int count,
  ) {
    return '$range · $duration · $count 回';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '$dateの集中記録';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count 回';
  }

  @override
  String get archiveEmptyStartTitle => '最初の集中から始めましょう';

  @override
  String get archiveEmptyStartDescription => '集中を終えると、推移・リズム・継続がここに記録されます。';

  @override
  String get archiveEmptyRangeDescription => '別の期間を選ぶか、集中を始めましょう。';

  @override
  String get archiveStartFocus => '集中を始める';

  @override
  String get archiveClearTagFilter => '絞り込みを解除';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '週';

  @override
  String get archiveRangeMonth => '月';

  @override
  String archivePeriodFocus(String period) {
    return '$periodの集中';
  }

  @override
  String get archiveTodayFocus => '今日の集中';

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '活動 $days 日 · 集中 $count 回';
  }

  @override
  String get archiveMinuteUnit => ' 分';

  @override
  String get archiveHourUnit => ' 時間';

  @override
  String get archiveKmUnit => ' km';

  @override
  String get archiveSessionCountUnit => ' 回';

  @override
  String get archiveSessionCount => '集中回数';

  @override
  String get archiveDailyAverage => '活動日平均';

  @override
  String get archiveDistance => '移動距離';

  @override
  String get archiveNoPreviousComparison => '比較データなし';

  @override
  String archivePuritySemantics(String value) {
    return '気散りなし率 $value';
  }

  @override
  String get archiveNoData => 'データなし';

  @override
  String get archiveZeroDistraction => '気散りなし';

  @override
  String get archiveHeatmapTitle => '継続カレンダー';

  @override
  String get archiveHeatmapSubtitle => '過去 16 週 · 各マスが 1 日';

  @override
  String get archiveLess => '少';

  @override
  String get archiveMore => '多';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '$date：集中 $minutes 分、主なタグ「$tag」';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '$date 集中 $minutes 分';
  }

  @override
  String get archiveHoursTitle => '集中時間帯';

  @override
  String archiveHoursSubtitle(int count) {
    return '開始時刻別 · $count 回の記録に基づく参考値';
  }

  @override
  String archiveHourLabel(int hour) {
    return '$hour時';
  }

  @override
  String get archiveTrendTitle => '集中のリズム';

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
    return '$year年';
  }

  @override
  String get archiveTagTitle => '時間の使い道';

  @override
  String get archiveTagStudy => '学業・試験';

  @override
  String get archiveTagRead => '読書・学習';

  @override
  String get archiveTagWrite => '文章・創作';

  @override
  String get archiveTagSubtitle => 'タグをタップして絞り込む';

  @override
  String get archiveTagEmpty => 'この期間にタグ記録はありません';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '$minutes 分 · $pct%';
  }

  @override
  String get archiveCloseRecords => '記録を閉じる';

  @override
  String get archiveRecordsEmpty => 'この期間には集中記録がありません。';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '$date · 気散り $count 回';
  }

  @override
  String archiveBackToCurrent(String period) {
    return '$periodに戻る';
  }

  @override
  String get archiveBackToThisWeek => '今週に戻る';

  @override
  String get archiveCurrentToday => '今日';

  @override
  String get archiveCurrentWeek => '今週';

  @override
  String get archiveCurrentMonth => '今月';

  @override
  String get archivePeriodSemantics => '表示期間';

  @override
  String get archiveCustomPeriodTab => 'カスタム';

  @override
  String archivePeriodDot(String period, String range) {
    return '$period · $range';
  }

  @override
  String get archivePreviousPeriod => '前の期間';

  @override
  String get archiveNextPeriod => '次の期間';

  @override
  String get archiveOpenDatePicker => '日付範囲を選択';

  @override
  String get archiveWeekdayMondayFull => '月曜日';

  @override
  String get archiveWeekdayTuesdayFull => '火曜日';

  @override
  String get archiveWeekdayWednesdayFull => '水曜日';

  @override
  String get archiveWeekdayThursdayFull => '木曜日';

  @override
  String get archiveWeekdayFridayFull => '金曜日';

  @override
  String get archiveWeekdaySaturdayFull => '土曜日';

  @override
  String get archiveWeekdaySundayFull => '日曜日';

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
    return '$day日';
  }

  @override
  String archiveDayRange(String start, String end) {
    return '$start—$end';
  }

  @override
  String archiveShortMonthDay(int month, int day) {
    return '$month/$day';
  }

  @override
  String archiveCustomRangeDays(int count) {
    return '$count 日間';
  }

  @override
  String get archivePickerDayTitle => '日付を選択';

  @override
  String get archivePickerWeekTitle => '週を選択';

  @override
  String get archivePickerMonthTitle => '月を選択';

  @override
  String get archivePickerRangeTitle => '期間を選択';

  @override
  String get archivePickerPrevMonth => '前の月';

  @override
  String get archivePickerNextMonth => '次の月';

  @override
  String get archivePickerPrevYear => '前の年';

  @override
  String get archivePickerNextYear => '次の年';

  @override
  String get archivePickerToday => '今日';

  @override
  String get archivePickerThisWeek => '今週';

  @override
  String get archivePickerThisMonth => '今月';

  @override
  String get archivePickerLast7Days => '過去 7 日間';

  @override
  String get archivePickerLast30Days => '過去 30 日間';

  @override
  String get archivePickerReselect => '選び直す';

  @override
  String get archivePickerMaxDaysHint => '最大 366 日まで選択できます';

  @override
  String get archivePickerMinDaysHint => '1 日のみの場合は「日」を選択してください';

  @override
  String archivePickerConfirmDays(int count) {
    return 'この $count 日間を見る';
  }

  @override
  String archivePickerDaySemantics(String date, String weekday) {
    return '$date $weekday';
  }

  @override
  String archivePickerWeekRangeSemantics(String range) {
    return '$range の 1 週間を選択';
  }

  @override
  String archivePickerDisabledSemantics(String date) {
    return '$date は選択できません';
  }

  @override
  String archivePickerSelectedStartSemantics(String date) {
    return '開始日 $date';
  }

  @override
  String archivePickerSelectedEndSemantics(String date) {
    return '終了日 $date';
  }

  @override
  String archivePickerInRangeSemantics(String date) {
    return '期間内の日付 $date';
  }

  @override
  String archiveComparePrefix(String previous) {
    return '$previous比';
  }

  @override
  String archiveCompareSame(String previous) {
    return '$previousと同じ';
  }

  @override
  String get archivePreviousYesterdaySameTime => '昨日の同時刻';

  @override
  String get archivePreviousDay => '前日';

  @override
  String get archivePreviousWeekSameTime => '先週の同時刻';

  @override
  String get archivePreviousWeek => '前の週';

  @override
  String get archivePreviousMonthSameTime => '先月の同時刻';

  @override
  String get archivePreviousMonth => '前の月';

  @override
  String archivePreviousDays(int count) {
    return '前 $count 日';
  }

  @override
  String archiveHeroInsight(String label, String window) {
    return '$labelに最も集中、$window に開始することが多い';
  }

  @override
  String archiveHeroInsightToday(String range, String window) {
    return '今日 $range に最も集中、$window に開始することが多い';
  }

  @override
  String archiveHeroInsightNoWindow(String label) {
    return '$labelに最も集中';
  }

  @override
  String archiveHeroInsightEmptyWindow(String window) {
    return 'よく $window に開始';
  }

  @override
  String archiveViewTheseRecords(int count) {
    return 'この $count 件の記録を見る';
  }

  @override
  String get archiveHeroZeroDistraction => '気散りなし';

  @override
  String archiveHeroRatio(int clean, int total) {
    return '$clean / $total 回';
  }

  @override
  String archiveTrendMetaPeak(String label, int minutes) {
    return 'ピーク：$label · $minutes 分';
  }

  @override
  String archiveTrendMetaPeakWeek(String label, int minutes) {
    return '$labelが今週のピーク · $minutes 分';
  }

  @override
  String archiveTrendMetaPeakMonth(String label, int minutes) {
    return '$labelが今月のピーク · $minutes 分';
  }

  @override
  String archiveTrendMetaSelected(String label, int minutes, int count) {
    return '$label · $minutes 分 · $count 回';
  }

  @override
  String archiveTagFilteredSubtitle(String tag) {
    return '「$tag」で絞り込み中 · もう一度タップで解除';
  }

  @override
  String archiveFilterBanner(String tag) {
    return '「$tag」のみ';
  }

  @override
  String archiveHoursEnough(String window) {
    return 'よく $window に開始します';
  }

  @override
  String get archiveHoursNotEnough => '記録がまだ少ないため、リズムのまとめは控えます';

  @override
  String get archiveHeatmapSectionTitle => '長期的な継続';

  @override
  String get archiveHeatmapSectionSubtitle => '選択した期間まで';

  @override
  String archiveHeatmapSubtitleUntil(String date) {
    return '$date までの 16 週 · 各マスが 1 日';
  }

  @override
  String archiveHeatmapFilteredPrefix(String tag) {
    return '「$tag」のみ · ';
  }

  @override
  String get archiveHeatmapDetailNoRecords => 'この日に集中記録はありません';

  @override
  String archiveHeatmapDetail(String date, int minutes, int count) {
    return '$date · $minutes 分 · $count 回';
  }

  @override
  String get archiveHeatmapViewDayRecords => '記録を見る';

  @override
  String archiveHeatCellDisabledSemantics(String date) {
    return '$date は選択できません';
  }

  @override
  String get archiveFirstRunValue1 => '集中時間の使い道がわかる';

  @override
  String get archiveFirstRunValue2 => '任意の日・週・月を振り返れる';

  @override
  String get archiveFirstRunValue3 => '継続カレンダーで積み重ねを記録';

  @override
  String archiveEmptyRangeTitle(String period) {
    return '$periodに集中記録はありません';
  }

  @override
  String get archiveEmptyCustomTitle => '選択した期間に集中記録はありません';

  @override
  String archiveEmptyFilteredTitle(String tag) {
    return 'この期間に「$tag」の記録はありません';
  }

  @override
  String get archiveViewLatestRecords => '最新の記録を見る';

  @override
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  ) {
    return '$date（$weekday）· $duration · $count 回';
  }

  @override
  String get archiveReportSubtitle => '旅程レポート';

  @override
  String archiveReplayProgress(String progress, String total) {
    return '再生進捗：$progress / $total km';
  }

  @override
  String get archiveReplaying => '再生中';

  @override
  String get archiveReplay => '軌跡を再生';

  @override
  String get archiveReplaySemantics => '再生進捗';

  @override
  String get archiveTotalInvestment => '総集中時間';

  @override
  String get archiveDistractionCount => '気散り回数';

  @override
  String get archiveAbandonCount => '中断したチェックポイント';

  @override
  String archiveCountTimes(int count) {
    return '$count 回';
  }

  @override
  String get archiveSessionSegments => '集中セッション記録';

  @override
  String get archiveNoSegments => 'セッション詳細なし';

  @override
  String get archiveReportMissing => 'レポートは存在しません';

  @override
  String archiveSessionDetail(int minutes, int distractions) {
    return '有効 $minutes 分 · 気散り $distractions 回';
  }

  @override
  String get storeTitle => '山の商店';

  @override
  String get storeFreeModeTitle => '全ルート無料開放';

  @override
  String get storeFreeModeBody =>
      'このバージョンにはアプリ内課金はありません。全ルートと Pro 機能を無料でお楽しみいただけます。';

  @override
  String get storeFreeModeBadge => '無料版';

  @override
  String get storeSubtitle => 'ルートと会員特典';

  @override
  String get storeRestorePurchases => '購入を復元';

  @override
  String get storePremiumRoutes => 'プレミアムルート買い切り';

  @override
  String storeFreeRoutes(int count) {
    return '無料公開ルート ($count 件)';
  }

  @override
  String storeRouteDistanceFree(String distance) {
    return '$distance km · 無料';
  }

  @override
  String storeRouteUnlockedToast(String route) {
    return '「$route」を解放しました';
  }

  @override
  String get storeProActivatedToast =>
      'FocusTrail Pro を有効にしました（Demo 権限がアクティブです）';

  @override
  String storeRestoreToast(int count) {
    return 'ローカルとストアの権限を復元しました（解放済みルート $count 件）';
  }

  @override
  String get storeProPassTitle => '全ルート山行パス';

  @override
  String get storeProBenefitRoutes => '· すべてのプレミアム・Pro 限定ルートを解放';

  @override
  String get storeProBenefitJourneys => '· 同時進行の旅程を無制限に保留（無料版は 3 件まで）';

  @override
  String get storeProBenefitReports => '· 完全な旅程セッションレポートと高解像度共有ポスター';

  @override
  String get storeAnnualPrice => '年払い · 初年度 ¥45';

  @override
  String get storeAnnualRenewal => '2 年目以降 ¥68/年';

  @override
  String get storeMonthlyPrice => '月払い · ¥18/月';

  @override
  String get storeCancelAnytime => 'いつでも解約可能';

  @override
  String get storeProActive => 'Pro 全ルートパス有効 ✓';

  @override
  String get storeStartTrial => '7 日間無料体験を開始（Demo）';

  @override
  String get storeTrialDisclaimer =>
      '7 日間無料。更新 24 時間前までに解約でき、自動課金はありません（ローカル Demo シミュレーション）。';

  @override
  String get storeUnlocked => '解放済み';

  @override
  String get storePriceTbd => '価格未定';

  @override
  String get storeProOnly => 'Pro 限定';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsHeaderKicker => '環境設定とアカウント';

  @override
  String get settingsLocalFirst => 'ローカル優先';

  @override
  String settingsAccountDemoConnected(String time) {
    return 'デモアカウント接続中 · 最終同期 $time';
  }

  @override
  String get settingsAccountJustNow => 'たった今';

  @override
  String get settingsAccountLocalOnly => 'ローカルモード · データはこの端末にのみ保存';

  @override
  String get settingsSectionFocus => '集中';

  @override
  String get settingsSectionSchedule => 'スケジュールと通知';

  @override
  String get settingsSectionAppearance => '外観と操作感';

  @override
  String get settingsSectionData => 'データとサポート';

  @override
  String get settingsSectionDanger => '危険な操作';

  @override
  String get settingsDailyGoalTitle => '1 日の集中目標';

  @override
  String get settingsDailyGoalSubtitle => '自分のペースで積み上げる';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '$minutes 分';
  }

  @override
  String get settingsGraceTitle => '切り替え猶予';

  @override
  String get settingsGraceSubtitle => 'これを超えると 1 回の逸脱として記録';

  @override
  String settingsGraceSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get settingsGraceOff => 'オフ';

  @override
  String get settingsDistractionTitle => '逸脱モニタリング';

  @override
  String get settingsDistractionSubtitle => 'アプリを離れるとやさしく通知して記録';

  @override
  String get settingsScreenOnTitle => '集中中は画面を点灯';

  @override
  String get settingsScreenOnSubtitle => '計測中に画面が消灯しないようにする';

  @override
  String get settingsReminderTitle => 'スケジュール通知';

  @override
  String get settingsReminderPermissionDenied =>
      '通知の許可がないため、リマインダーを配信できません。システム設定で通知を許可してください。';

  @override
  String get settingsReminderSubtitle => '開始時刻にやさしく通知。集中中や当日出発済みなら通知しません';

  @override
  String get settingsThemeTitle => 'テーマ';

  @override
  String get settingsThemeSubtitle => '今の環境に合った表示を選ぶ';

  @override
  String get settingsThemeLight => 'ペーパーライト';

  @override
  String get settingsThemeDark => 'マウンテンナイト';

  @override
  String get settingsThemeSelectedLight => 'ペーパーライトに切り替えました';

  @override
  String get settingsThemeSelectedDark => 'マウンテンナイトに切り替えました';

  @override
  String get settingsMapTitle => '地図スタイル';

  @override
  String get settingsMapSubtitle => 'OpenFreeMap Liberty 標準道路網';

  @override
  String get settingsMapFollowTheme => 'テーマに連動';

  @override
  String get settingsAnimationTitle => '拠点のマイクロアニメーション';

  @override
  String get settingsAnimationSubtitle => 'オフにすると動きと消費電力を抑えられます';

  @override
  String get settingsExportTitle => '設定と記録を書き出す';

  @override
  String get settingsExportSubtitle => '集中と旅のデータを JSON ファイルに保存';

  @override
  String get settingsExportBusy => '書き出し中';

  @override
  String get settingsExportAction => '書き出す';

  @override
  String get settingsExportDone => '集中と旅のデータを書き出しました（JSON）';

  @override
  String settingsExportFailed(String error) {
    return '書き出しに失敗しました：$error';
  }

  @override
  String get settingsRestoreTitle => '購入を復元';

  @override
  String get settingsRestoreSubtitle => '解放済みルートの権利を再確認';

  @override
  String get settingsRestoreBusy => '確認中';

  @override
  String get settingsRestoreAction => '同期';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '解放済みルート $count 件を確認しました',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreFailed(String error) {
    return '購入の復元に失敗しました：$error';
  }

  @override
  String get settingsReplayTitle => '導入をもう一度見る';

  @override
  String get settingsReplaySubtitle => '集中と旅の基本を確認';

  @override
  String get settingsViewAction => '見る';

  @override
  String get settingsPrivacyTitle => 'アプリ情報とプライバシー';

  @override
  String get settingsPrivacySubtitle => 'データの保存とプライバシーの説明を見る';

  @override
  String get settingsPrivacyAction => '詳しく';

  @override
  String get settingsPrivacyToast =>
      '位置情報は収集しません。データは既定でこの端末にのみ保存され、クラウド同期に接続したデモのみ同期済みとして扱われます。';

  @override
  String get settingsResetDemoTitle => 'Demo データをリセット';

  @override
  String get settingsResetDemoSubtitle => '初期サンプル状態に戻します。現在の変更は上書きされます';

  @override
  String get settingsResetDemoMessage => '初期サンプル状態に戻しますか？現在の変更はすべて上書きされます。';

  @override
  String get settingsResetDemoDone => 'Demo データをリセットしました';

  @override
  String get settingsClearAllTitle => 'すべてのデータを消去';

  @override
  String get settingsClearAllSubtitle => '旅・日記・写真・集中記録を削除';

  @override
  String get settingsClearAllMessage => 'すべての旅程データを消去しますか？';

  @override
  String get settingsClearAllConfirm => '消去';

  @override
  String get settingsClearAllDone => 'すべてのデータを消去しました';

  @override
  String get settingsSignOutTitle => 'デモアカウントからサインアウト';

  @override
  String get settingsSignOutMessage =>
      'サインアウトするとクラウド同期のデモは停止します。ローカルデータは影響を受けません。';

  @override
  String get settingsSignOutConfirm => 'サインアウト';

  @override
  String get settingsSignOutDone => 'デモアカウントからサインアウトしました';

  @override
  String get settingsSyncConnected => 'デモクラウド同期に接続しました';

  @override
  String get settingsSyncConnect => '同期する';

  @override
  String get settingsSyncDisconnect => '同期を解除';

  @override
  String get settingsDecrease => '減らす';

  @override
  String get settingsIncrease => '増やす';

  @override
  String get settingsFooterTagline => 'SNS なし · 位置情報の収集ゼロ';

  @override
  String get onboardingCoverTitle => '静けさを少し、\n山野を一歩。';

  @override
  String get onboardingCoverBody => '歩くほどに書き込まれる手帳。集中のたびに、道の一頁が増えていきます。';

  @override
  String get onboardingCoverFootnote => '登録不要 · 位置情報なし';

  @override
  String get onboardingCoverVolume => '第一巻';

  @override
  String get onboardingCoverCta => '最初の頁をひらく';

  @override
  String get onboardingRouteKicker => 'ルート';

  @override
  String get onboardingRouteTitle => 'まずは本物の\n道を選ぶ';

  @override
  String get onboardingRouteBody => '武功山、富士山、TMB——ルートは実在の軌跡から。仮想の風景ではありません。';

  @override
  String get onboardingRouteChip => '実際の軌跡';

  @override
  String get onboardingRouteMistName => '武功山';

  @override
  String get onboardingRouteMistMeta => '龍山村 · 江西省';

  @override
  String get onboardingRouteFujiName => '富士山';

  @override
  String get onboardingRouteFujiMeta => '吉田ルート · 日本';

  @override
  String get onboardingRouteTmbName => 'モンブラン周遊';

  @override
  String get onboardingRouteTmbMeta => 'TMB · フランス';

  @override
  String get onboardingConvertKicker => '換算';

  @override
  String get onboardingConvertTitle => '一分で、\n百メートル';

  @override
  String get onboardingConvertBody => '集中しているあいだ、旅人は実在のルートを進みます。25 分で 2.50 km。';

  @override
  String get onboardingConvertClockLabel => '集中時間';

  @override
  String get onboardingConvertDistanceLabel => '移動距離';

  @override
  String get onboardingConvertNote => '1 分 = 100 m · 地球は 0.25° 回る';

  @override
  String get onboardingGraceKicker => '猶予';

  @override
  String get onboardingGraceTitle => '少し離れても\n進みは残る';

  @override
  String get onboardingGraceBody =>
      '20 秒以内の切り替えは逸脱になりません。途中で止めてもチェックポイントは保存されます。';

  @override
  String get onboardingGraceLive => '集中中';

  @override
  String get onboardingGraceRoute => '武功山 · 発雲界';

  @override
  String onboardingGraceAway(int seconds) {
    return '$seconds 秒離脱';
  }

  @override
  String onboardingGraceProgress(int percent) {
    return '$percent% 進行';
  }

  @override
  String onboardingGraceRemaining(String distance) {
    return '残り $distance km';
  }

  @override
  String get onboardingCollectKicker => '収録';

  @override
  String get onboardingCollectTitle => '歩いた道は\n残っていく';

  @override
  String get onboardingCollectBody => '写真も、出会いも、記念品も。この一巻に自動で収まります。';

  @override
  String get onboardingCollectCaption => '日の出 · 発雲界';

  @override
  String get onboardingCollectTagPhoto => '写真';

  @override
  String get onboardingCollectTagEncounter => '出会い';

  @override
  String get onboardingCollectTagKeepsake => '記念品';

  @override
  String get onboardingCollectStamp => '記念';

  @override
  String get onboardingPrivacyKicker => 'プライバシー';

  @override
  String get onboardingPrivacyTitle => '距離は記録しても\n位置は記録しない';

  @override
  String get onboardingPrivacyBody => '位置情報の許可もアカウントも不要。記録はこの端末だけに残ります。';

  @override
  String get onboardingPrivacyStart => '起点';

  @override
  String get onboardingPrivacyEnd => '終点';

  @override
  String get onboardingPrivacyPoint1Title => '位置情報ゼロ';

  @override
  String get onboardingPrivacyPoint1Body => '位置情報の許可は不要。進行は集中時間だけで決まります';

  @override
  String get onboardingPrivacyPoint2Title => 'アカウント不要';

  @override
  String get onboardingPrivacyPoint2Body => 'ひらけば歩ける。登録もログインもありません';

  @override
  String get onboardingPrivacyPoint3Title => '端末内のみ';

  @override
  String get onboardingPrivacyPoint3Body => '記録はこの端末に残り、送信されません';

  @override
  String get onboardingBeginKicker => 'はじまり';

  @override
  String get onboardingBeginTitle => '最初の旅は\nここから';

  @override
  String get onboardingBeginBody => '最初の頁はもう開いてあります。あとは一歩を踏み出すだけ。';

  @override
  String get onboardingBeginFootnote => '「設定 · ガイドを再表示」でいつでも見られます';

  @override
  String onboardingBeginEntry(String distance) {
    return '今日は $distance km 歩きました。';
  }

  @override
  String get onboardingBeginSign => '第一巻 · 第 1 頁';

  @override
  String get onboardingBeginStamp => '第一巻';

  @override
  String get onboardingBeginNotifyTitle => '集中終了時に知らせる';

  @override
  String get onboardingBeginNotifyBody => '端末内の通知のみ。いつでもオフにできます';

  @override
  String get onboardingBeginCta => '最初の旅をはじめる';

  @override
  String get onboardingBackSemantics => '前の画面に戻る';

  @override
  String get onboardingContinue => '次へ';

  @override
  String get onboardingSkipSemantics => '導入をスキップ';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingNotifySemantics => '集中終了の通知をオンにする';

  @override
  String get onboardingNotifyDenied => '通知の許可が得られませんでした。あとでシステム設定から有効にできます。';

  @override
  String get onboardingInitFailedRetry => '初期化に失敗しました。もう一度お試しください。';

  @override
  String get settingsReplayConfirmTitle => '導入をもう一度見ますか？';

  @override
  String get settingsReplayConfirmMessage => '導入フローに戻ります。既存のデータには影響しません。';

  @override
  String onboardingPageSemantics(int page) {
    return '$page ページ目';
  }

  @override
  String get onboardingPreparing => '準備中…';

  @override
  String get commonSaveFailed => '保存に失敗しました。もう一度お試しください。';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '削除';

  @override
  String get scheduleWeekdayMon => '月';

  @override
  String get scheduleWeekdayTue => '火';

  @override
  String get scheduleWeekdayWed => '水';

  @override
  String get scheduleWeekdayThu => '木';

  @override
  String get scheduleWeekdayFri => '金';

  @override
  String get scheduleWeekdaySat => '土';

  @override
  String get scheduleWeekdaySun => '日';

  @override
  String scheduleDateMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String scheduleHeaderDayTitle(String range, String weekday) {
    return '$range（$weekday）';
  }

  @override
  String scheduleDateRangeSameMonth(DateTime start, int endDay) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString〜$endDay日';
  }

  @override
  String scheduleDateRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.MMMd(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString〜$endString';
  }

  @override
  String scheduleWeekStripSemantics(DateTime date, String load) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $load';
  }

  @override
  String get scheduleHeaderMenuSemantics => 'ビューメニュー';

  @override
  String get scheduleHeaderMenuFilteredSemantics => 'ビューメニュー（絞り込み中）';

  @override
  String get scheduleHeaderCreateSemantics => '新規予定';

  @override
  String get scheduleModeDay => '日';

  @override
  String get scheduleModeThreeDay => '3日';

  @override
  String get scheduleModeWeek => '週';

  @override
  String scheduleModeSemantics(String label) {
    return '$labelビュー';
  }

  @override
  String get scheduleMenuDayView => '日表示';

  @override
  String scheduleMenuDaysView(int count) {
    return '$count日表示';
  }

  @override
  String get scheduleMenuToday => '今日に戻る';

  @override
  String get scheduleMenuPrevious => '前の期間';

  @override
  String get scheduleMenuNext => '次の期間';

  @override
  String get scheduleMenuExpandAll => 'すべての時間帯を展開';

  @override
  String get scheduleMenuCollapseEmpty => '空き時間を折りたたむ';

  @override
  String get scheduleMenuFilterActive => '絞り込み（有効）';

  @override
  String get scheduleMenuFilterEnabled => '有効';

  @override
  String get scheduleMenuFullscreen => '全画面表示';

  @override
  String get scheduleGridTimeAxis => '時間帯';

  @override
  String get scheduleGridCreate => '新規';

  @override
  String scheduleGridNow(String time) {
    return '現在 · $time';
  }

  @override
  String scheduleGridIdleHours(int hours) {
    return '空き $hours 時間';
  }

  @override
  String get scheduleGridExpand => '展開';

  @override
  String scheduleGridFreeSlot(String range, String duration) {
    return '$range · 空き $duration';
  }

  @override
  String scheduleGridFlexibleCount(int count) {
    return 'フレキシブル $count';
  }

  @override
  String get scheduleGridCreateHere => 'ここに予定を入れる';

  @override
  String scheduleNowSummaryMultiRemain(int days, String total, int remain) {
    return '$days 日間 $total 予定 · 今日あと $remain 分';
  }

  @override
  String scheduleNowSummaryMulti(int days, String total) {
    return '$days 日間 $total 予定';
  }

  @override
  String scheduleNowSummaryOngoing(String title, int remain) {
    return '$title · 残り $remain 分';
  }

  @override
  String scheduleNowSummaryNext(String time, String title) {
    return '次は $time $title';
  }

  @override
  String get scheduleNowDayDone => '今日の予定は終了';

  @override
  String get scheduleNowNoRemainingToday => '今日の予定はもうありません';

  @override
  String get scheduleNowNoTimed => 'この日の時間指定の予定はありません';

  @override
  String get scheduleNowStartFocusSemantics => '集中を開始';

  @override
  String get scheduleNowFocus => '集中';

  @override
  String get scheduleNowLegendElapsed => '経過 ';

  @override
  String get scheduleNowLegendPlannedThen => ' · このあと予定 ';

  @override
  String get scheduleNowLegendPlanned => '予定 ';

  @override
  String get scheduleNowLegendFree => '自由 ';

  @override
  String get scheduleBlockCompletedSuffix => ' 完了';

  @override
  String scheduleBlockRemaining(int minutes) {
    return '残り${minutes}m';
  }

  @override
  String scheduleOvernightTime(String time) {
    return '翌日 $time';
  }

  @override
  String get scheduleFlexibleLabel => 'フレキシブル';

  @override
  String get scheduleFlexibleTitle => 'フレキシブルなタスク';

  @override
  String scheduleFlexibleSubtitle(DateTime date, String weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $weekday · フレキシブル';
  }

  @override
  String scheduleFlexibleProgress(int done, int total) {
    return '$done / $total 件完了 · ワンタップで空き時間へ';
  }

  @override
  String get scheduleFlexibleEmpty => '今日のフレキシブルはありません';

  @override
  String get scheduleFlexibleAdd => 'フレキシブルなタスクを追加';

  @override
  String get scheduleFlexibleFallbackTag => 'タスク';

  @override
  String get scheduleFlexibleScheduleIntoGap => '空き時間に入れる';

  @override
  String get scheduleFlexibleMoveTomorrow => '明日へ送る';

  @override
  String scheduleOverlapTitle(int count) {
    return '同時間帯 $count 件';
  }

  @override
  String scheduleOverlapSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · グリッドに並べて表示';
  }

  @override
  String get scheduleOverlapAdd => '同じ時間帯にもう 1 件';

  @override
  String get scheduleScopeTitle => 'これは繰り返しの予定です';

  @override
  String get scheduleScopeQuestion => 'この変更をどの日に適用しますか？';

  @override
  String get scheduleScopeOnce => '今回だけ';

  @override
  String scheduleScopeOnceHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString のこの 1 件だけ変更し、他の日はそのまま';
  }

  @override
  String get scheduleScopeThisAndFuture => '今回以降';

  @override
  String scheduleScopeThisAndFutureHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString から分割し、以降の予定もまとめて変更';
  }

  @override
  String get scheduleScopeAll => 'シリーズ全体';

  @override
  String get scheduleScopeAllHint => 'すべての日をまとめて変更（単発の例外は消去されます）';

  @override
  String get scheduleApplySingle => '今回のみ';

  @override
  String get scheduleApplySingleHint => 'この日だけ変更（分類とメモはそのまま）';

  @override
  String get scheduleApplyThisAndFuture => '今回以降';

  @override
  String get scheduleApplyThisAndFutureHint => 'この日から分割し、以降もまとめて変更';

  @override
  String get scheduleApplyAll => 'シリーズ全体';

  @override
  String get scheduleApplyAllHint => 'すべての日をまとめて変更（単発の例外は消去されます）';

  @override
  String get scheduleEditorTitleNew => '新しい予定';

  @override
  String get scheduleEditorTitleEdit => '予定を編集';

  @override
  String get scheduleEditorQuickFocus => '集中';

  @override
  String get scheduleEditorQuickDuplicate => '複製';

  @override
  String get scheduleEditorSeriesOnlyNotice =>
      '分類とメモはシリーズ全体の設定です。「シリーズ全体」に切り替えると編集できます';

  @override
  String get scheduleEditorArrangeMode => '配置方法';

  @override
  String get scheduleEditorFixedHint => 'タイムラインに固定した時間帯';

  @override
  String get scheduleEditorFlexibleHint => '当日のフレキシブル枠へ · ワンタップで空き時間に入る';

  @override
  String get scheduleEditorArrangeFixed => '固定時間';

  @override
  String get scheduleEditorArrangeFlexible => 'フレキシブルなタスク';

  @override
  String get scheduleEditorDateSection => '日付';

  @override
  String get scheduleEditorTimeSection => '時刻と長さ';

  @override
  String scheduleEditorOverlapNotice(String names) {
    return '$names と重なります。並べて表示します';
  }

  @override
  String scheduleEditorOverlapName(String name) {
    return '「$name」';
  }

  @override
  String scheduleEditorOverlapCount(int count) {
    return '$count 件の予定';
  }

  @override
  String get scheduleEditorNotesSection => 'メモ';

  @override
  String get scheduleEditorNotesPlaceholder => '補足（任意）';

  @override
  String get scheduleEditorResetAuto => '自動判定に戻す';

  @override
  String get scheduleEditorScopeSection => '適用範囲';

  @override
  String scheduleEditorQuickHint(String parts) {
    return '検出：$parts';
  }

  @override
  String get scheduleEditorQuickApply => '適用';

  @override
  String get scheduleEditorTitlePlaceholder => '何をしますか？';

  @override
  String get scheduleEditorTitleLabel => 'タイトル';

  @override
  String get scheduleEditorNoTag => 'タグなし';

  @override
  String get scheduleEditorMore => 'その他';

  @override
  String get scheduleFooterSkip => '今回はスキップ';

  @override
  String get scheduleFooterRestore => '今回を復元';

  @override
  String get scheduleDayToday => '今日';

  @override
  String get scheduleDayTomorrow => '明日';

  @override
  String get scheduleDayAfterTomorrow => '明後日';

  @override
  String get scheduleRecurrenceNone => '繰り返さない';

  @override
  String get scheduleRecurrenceDaily => '毎日';

  @override
  String get scheduleRecurrenceWorkdays => '平日';

  @override
  String get scheduleRecurrenceWeekly => '毎週';

  @override
  String get scheduleRecurrenceMonthly => '毎月';

  @override
  String get scheduleRecurrenceLongTerm => '終了日なし';

  @override
  String scheduleRecurrenceEnd(int month, int day) {
    return '終了 $month/$day';
  }

  @override
  String get scheduleTimeEarlier15 => '15 分早める';

  @override
  String get scheduleTimeLater15 => '15 分遅らせる';

  @override
  String scheduleTimeEndAt(String time) {
    return '$time 終了';
  }

  @override
  String get scheduleDurationDecrease15 => '15 分減らす';

  @override
  String get scheduleDurationIncrease15 => '15 分増やす';

  @override
  String scheduleDurationMinutesShort(int minutes) {
    return '$minutes 分';
  }

  @override
  String scheduleDurationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String scheduleDurationHours(int hours) {
    return '$hours 時間';
  }

  @override
  String scheduleDurationHoursMinutes(int hours, int minutes) {
    return '$hours 時間 $minutes 分';
  }

  @override
  String get scheduleDurationZero => '0 分';

  @override
  String get scheduleReminderAtStart => '開始時';

  @override
  String scheduleReminderBefore(int minutes) {
    return '$minutes 分前';
  }

  @override
  String get scheduleFilterTitle => '絞り込みと表示ツール';

  @override
  String get scheduleFilterSearchPlaceholder => 'タイトルかメモを検索';

  @override
  String get scheduleFilterSearchLabel => '検索';

  @override
  String get scheduleFilterByTag => '分類で絞り込む';

  @override
  String get scheduleFilterManageTags => 'タグ管理';

  @override
  String get scheduleFilterClear => 'クリア';

  @override
  String get scheduleFilterDone => '完了';

  @override
  String get scheduleFilterCompletedThisPeriod => '今期間の完了';

  @override
  String get scheduleFilterScheduledPrefix => '予定 ';

  @override
  String get scheduleTagManagerTitle => 'タグ管理';

  @override
  String get scheduleTagManagerSubtitle => 'スケジュールの分類と集中タグは共通です。削除しても履歴は残ります';

  @override
  String get scheduleTagManagerNameLabel => '名前';

  @override
  String get scheduleTagManagerNamePlaceholder => 'タグ名';

  @override
  String get scheduleTagManagerAddSection => 'タグを追加';

  @override
  String get scheduleTagManagerNewLabel => '新しいタグ';

  @override
  String get scheduleTagManagerNewPlaceholder => '例：朝の散歩';

  @override
  String get scheduleTagManagerAddButton => '追加';

  @override
  String get scheduleTagManagerConfirmDelete => '削除の確認';

  @override
  String get scheduleUndoAction => '元に戻す';

  @override
  String get scheduleUndoCompleted => '完了にしました';

  @override
  String get scheduleUndoUncompleted => '完了を取り消しました';

  @override
  String get scheduleUndoSkip => '今回はスキップしました';

  @override
  String get scheduleUndoRestore => '今回を復元しました';

  @override
  String get scheduleUndoResetAuto => '自動判定に戻しました';

  @override
  String scheduleUndoResized(int minutes) {
    return '長さを $minutes 分に変更';
  }

  @override
  String scheduleUndoMovedToDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString へ移動しました';
  }

  @override
  String get scheduleUndoRescheduled => '日程を変更しました';

  @override
  String scheduleUndoChangedTime(String time) {
    return '$time に変更しました';
  }

  @override
  String scheduleUndoMovedToDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $time へ移動しました';
  }

  @override
  String scheduleUndoCreated(String title) {
    return '「$title」を作成しました';
  }

  @override
  String get scheduleUntitled => '集中の予定';

  @override
  String get scheduleUndoSaved => '予定を保存しました';

  @override
  String get scheduleUndoSavedThis => '今回の予定を保存しました';

  @override
  String get scheduleUndoSplitSaved => '分割して保存しました';

  @override
  String get scheduleUndoDeletedThis => '今回を削除しました';

  @override
  String get scheduleUndoDeletedThisAndFuture => '今回以降を削除しました';

  @override
  String get scheduleUndoDeletedSeries => 'シリーズ全体を削除しました';

  @override
  String get partyTitle => 'パーティトレック';

  @override
  String partyMemberSelfName(String nickname) {
    return '$nickname（あなた）';
  }

  @override
  String partySizeOption(int size) {
    return '$size 人';
  }

  @override
  String get partyCreateClose => 'ルーム作成を閉じる';

  @override
  String get partyCreateGoalSection => '共通目標';

  @override
  String get partyCreateGoalOptional => '（任意）';

  @override
  String get partyCreateGoalNone => '目標なし';

  @override
  String get partyCreateGoalDuration => '集中時間';

  @override
  String get partyCreateGoalDistance => '距離';

  @override
  String get partyCreateGoalDurationLabel => '目標の集中時間';

  @override
  String get partyCreateGoalDistanceLabel => '目標の距離';

  @override
  String partyCreateMinutesValue(int minutes) {
    return '$minutes 分';
  }

  @override
  String partyCreateKmValue(String km) {
    return '$km km';
  }

  @override
  String get partyCreateGoalHint =>
      '目標を決めると、全員でひとつの目標に挑みます。決めなくても一緒に歩けます。どちらでも、歩くルートは全員同じです。';

  @override
  String get partyCreateSizeSection => '参加人数';

  @override
  String partyCreateCapacityHint(int size, int remaining) {
    return '最大 $size 人 · あと $remaining 人招待できます';
  }

  @override
  String get partyCreateNoteSameRoute => '全員が同じルートを歩きます';

  @override
  String get partyCreateNoteJoinLate => '途中参加OK、遅れてもペナルティなし';

  @override
  String get partyCreateNoteProgressOnly => '共有するのは進み具合だけ。顔出しも通話もなし';

  @override
  String get partyCreateSubmit => 'ルームを作って招待';

  @override
  String partyCreateRouteMeta(String km, int difficulty) {
    return '$km km · 難易度 $difficulty · 何度でも';
  }

  @override
  String get partyCreateMissingRoute => 'このルートは公開が終了しました';

  @override
  String get partyWaitingCodeCopied => '招待コードをコピーしました';

  @override
  String get partyWaitingInvalid => 'このルームは終了しました';

  @override
  String get partyWaitingMembersSection => 'いっしょに歩く人';

  @override
  String partyWaitingReadyCount(int ready, int total) {
    return '$ready / $total 準備完了';
  }

  @override
  String get partyWaitingBackToCreate => 'ルーム作成に戻る';

  @override
  String get partyWaitingShareInvite => '招待を共有';

  @override
  String get partyWaitingInviteCodeLabel => '招待コード · INVITE CODE';

  @override
  String get partyWaitingCodeHint => '友だちがこのコードを入力すると、このハイクに参加できます';

  @override
  String get partyWaitingCopyCode => '招待コードをコピー';

  @override
  String get partyWaitingShareLink => '共有リンク';

  @override
  String get partyWaitingQrSemantics => '招待用QRコード';

  @override
  String get partyWaitingScanToJoin => 'スキャンして参加';

  @override
  String get partyWaitingGroupHint => 'グループにリンクを送るだけでも参加できます。早い者順です。';

  @override
  String get partyWaitingReady => '準備OK';

  @override
  String get partyWaitingNotReady => 'まだ準備中';

  @override
  String partyWaitingHostStatus(String status) {
    return 'リーダー · $status';
  }

  @override
  String get partyWaitingInviteSemantics => '友だちを招待';

  @override
  String get partyWaitingWaitingFriend => '友だちを待っています';

  @override
  String get partyWaitingTapToInvite => 'タップして招待';

  @override
  String get partyWaitingGoalNone => '同じルートを一緒に歩きます';

  @override
  String partyWaitingGoalMinutes(int minutes) {
    return 'みんなで $minutes 分集中';
  }

  @override
  String partyWaitingGoalKm(String km) {
    return 'みんなで $km km 歩く';
  }

  @override
  String partyWaitingPlanMeta(String goal) {
    return '$goal · 何度でも · 途中参加OK';
  }

  @override
  String get partyWaitingStart => 'いっしょに出発';

  @override
  String get partyWaitingInviteMore => 'さらに友だちを招待';

  @override
  String get partyWaitingCountdownTitle => 'まもなく出発します';

  @override
  String partySettlePosterFailed(String error) {
    return '記念フォトを作成できませんでした：$error';
  }

  @override
  String get partySettleSaved => '写真に保存しました';

  @override
  String partySettleSaveFailed(String error) {
    return '保存できませんでした：$error';
  }

  @override
  String partySettleShareText(String route, String distance) {
    return '$route · 今日はみんなで $distance 歩きました';
  }

  @override
  String partySettleShareFailed(String error) {
    return '共有できませんでした：$error';
  }

  @override
  String get partySettleSelfSubtitle => 'リーダー · 最初から最後まで参加';

  @override
  String get partySettleTeammateFallback => '仲間';

  @override
  String get partySettleStatusFocusing => 'ずっと集中';

  @override
  String get partySettleStatusResting => '途中で少し休憩';

  @override
  String get partySettleStatusArrived => 'ゴールに到着';

  @override
  String get partySettleStatusOffline => 'オフライン';

  @override
  String get partySettleStatusJoined => '途中参加 · スタートから出発';

  @override
  String get partySettleEnded => 'このパーティは終了しました';

  @override
  String get partySettleGoHome => '旅に戻る';

  @override
  String get partySettleStart => 'スタート';

  @override
  String get partySettleFinish => 'ゴール';

  @override
  String partySettleTeamWalked(String distance) {
    return '今日、みんなで $distance 歩きました';
  }

  @override
  String get partySettleHeroLabel => '記念フォト · PARTY TREK';

  @override
  String partySettleHeroTitle(String route) {
    return '$route · みんなで歩いた道';
  }

  @override
  String partySettleHeroMeta(DateTime date, int count, String km) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'y.MM.dd',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $count 人で参加 · ${km}km';
  }

  @override
  String get partySettleTotalDistance => 'パーティの合計距離';

  @override
  String get partySettleAvgFocus => 'みんなの集中';

  @override
  String get partySettlePartners => '参加メンバー';

  @override
  String get partySettleProgress => 'パーティの進み具合';

  @override
  String partySettleAvgMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String partySettlePeopleCount(int count) {
    return '$count 人';
  }

  @override
  String partySettleStartLabel(String label) {
    return '$label · スタート';
  }

  @override
  String partySettleProgressLabel(String label, String pct) {
    return '$label · $pct% 進行';
  }

  @override
  String get partySettleGeneratePoster => '記念フォトを作成';

  @override
  String get partySettleAgain => 'もう一度';

  @override
  String get partySettleSaveToGallery => '写真に保存';

  @override
  String get mapOfflineIllustration => 'オフライン表示 · 軌跡とタイマーは動作中';

  @override
  String get mapOfflineMode => 'オフラインモード · 軌跡とタイマーは動作中';

  @override
  String get mapGlobalOverview => '全体表示';

  @override
  String get mapZoomIn => '地図を拡大';

  @override
  String get mapZoomOut => '地図を縮小';

  @override
  String mapTeammateLabelResting(String name) {
    return '$name · 休憩中';
  }

  @override
  String mapTeammateLabelOffline(String name) {
    return '$name · オフライン';
  }

  @override
  String mapTeammateLabelJoined(String name) {
    return '$name · 途中参加';
  }

  @override
  String get mapRegionChina => '中国';

  @override
  String get mapRegionJapan => '日本';

  @override
  String get mapRegionNorthAmerica => '北米';

  @override
  String get mapRegionEurope => 'ヨーロッパ';

  @override
  String get mapRegionOceania => 'オセアニア';

  @override
  String get mapRegionSouthAmerica => '南米';

  @override
  String get mapRegionAfrica => 'アフリカ';

  @override
  String get mapRegionHimalaya => 'ヒマラヤ';

  @override
  String get partyAvatarSemantics => 'ハイカーのアイコン';

  @override
  String get posterPartyLabel => '記念フォト · PARTY TREK';

  @override
  String posterPartyMeta(String date, int count, String km) {
    return '$date  ·  $count 人で同行  ·  ${km}km';
  }

  @override
  String posterPartyProgress(String pct) {
    return 'パーティの合計距離 · 進み具合 $pct%';
  }

  @override
  String posterPartyFooter(String distance) {
    return '今日、みんなで $distance 歩きました';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String posterShareFocus(int minutes, String pct) {
    return '有効集中 $minutes 分 · ルートの進捗 $pct%';
  }

  @override
  String get posterShareFailed => 'ポスターを作成できませんでした';

  @override
  String posterElevationTitle(int min, int max) {
    return '標高プロフィール · ${min}m – ${max}m';
  }

  @override
  String posterElevationGain(int gain) {
    return '累積標高 +${gain}m';
  }

  @override
  String planReminderTitle(String tag) {
    return '🌿 出発時間です · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分。タップして集中を始めましょう。';
  }

  @override
  String focusMomentWhisper(String place) {
    return '$placeでひと休み · 一枚撮って、数行綴った（セッション後に見られます）';
  }

  @override
  String get galleryPermissionDenied => '写真アルバムへのアクセスが許可されていません';

  @override
  String get partyRobotAlan => 'アラン';

  @override
  String get partyRobotXiaoye => 'シャオイエ';

  @override
  String get partyRobotAche => 'アチェ';

  @override
  String get partyWaitingShareReady => '共有リンクを作成しました';

  @override
  String get motionOverlayRouteDetail => 'ルート詳細';

  @override
  String get motionOverlayDeparture => '出発設定';

  @override
  String get motionOverlayFocusSession => '集中中';

  @override
  String get motionOverlayPartyWaiting => '待機ルーム';

  @override
  String get motionOverlaySettlement => 'セッション結果';

  @override
  String get motionOverlayPartySettle => 'パーティー結果';

  @override
  String get exploreGlobeLightingLabel => '昼夜モード';

  @override
  String get exploreGlobeLightingDay => '昼';

  @override
  String get exploreGlobeLightingFusion => '融合';

  @override
  String get exploreGlobeLightingNight => '夜';

  @override
  String get exploreGlobeBackToGlobal => '地球に戻る';

  @override
  String get exploreGlobeLabelAsia => 'アジア';

  @override
  String get exploreGlobeLabelEurope => 'ヨーロッパ';

  @override
  String get exploreGlobeLabelAfrica => 'アフリカ';

  @override
  String get exploreGlobeLabelNorthAmerica => '北アメリカ';

  @override
  String get exploreGlobeLabelSouthAmerica => '南アメリカ';

  @override
  String get exploreGlobeLabelOceania => 'オセアニア';

  @override
  String get exploreGlobeLabelAntarctica => '南極';

  @override
  String get exploreGlobeLabelPacific => '太平洋';

  @override
  String get exploreGlobeLabelAtlantic => '大西洋';

  @override
  String get exploreGlobeLabelIndian => 'インド洋';

  @override
  String get archiveDevMockTitle => 'モックデータ';

  @override
  String get archiveDevMockHint => 'デバッグ時のみ表示 · DB には書き込みません';

  @override
  String archiveDevMockActive(int count) {
    return '$count 件のモックデータを読み込み済み';
  }

  @override
  String get archiveDevMockFill => 'モックデータを入れる';

  @override
  String get archiveDevMockClear => '一括クリア';

  @override
  String get journalPassportCoverTitle => '集中山径シールブック';

  @override
  String journalPassportCoverSubtitle(String rank, int claimed, int total) {
    return '$rank · $claimed / $total 枚点灯';
  }

  @override
  String get journalPassportStatsTitle => '山行の足あと記録';

  @override
  String journalPassportStatsLine(String hours, String km, int journals) {
    return '集中 ${hours}h · 徒歩 $km km · 手記 $journals 篇';
  }

  @override
  String journalPassportClaimableReminder(int count) {
    return '$count 枚の山径シールが解放可能になりました';
  }

  @override
  String get journalPassportGoReveal => 'はがす';

  @override
  String journalPassportDirectoryTitle(int total) {
    return '全 $total 枚シールページ目次';
  }

  @override
  String get journalPassportDirectoryHint => '行をタップして該当ページへ';

  @override
  String get journalPassportDirectoryUnlockTag => '· 解放可能';

  @override
  String get journalPassportFooterMotto => '歩いた道を記す。自分を採点しない。';

  @override
  String get journalPassportCoverLabel => '扉';

  @override
  String journalPassportCoverPageCounter(String total, String label) {
    return '01 / $total · $label';
  }

  @override
  String get journalPassportChapter1Code => 'DOMAIN A · 01';

  @override
  String get journalPassportChapter1Short => '集中の深さ';

  @override
  String get journalPassportChapter1Title => '旅立ちと心';

  @override
  String get journalPassportChapter1Note => '集中そのものが旅。ゆっくり歩けばいい。';

  @override
  String get journalPassportChapter2Code => 'DOMAIN A & B';

  @override
  String get journalPassportChapter2Short => '深い森へ';

  @override
  String get journalPassportChapter2Title => '深い森と足あと';

  @override
  String get journalPassportChapter2Note => '森の光の中を抜けて。一歩一歩が確かなもの。';

  @override
  String get journalPassportChapter3Code => 'DOMAIN B · 02';

  @override
  String get journalPassportChapter3Short => '朝と夕のリズム';

  @override
  String get journalPassportChapter3Title => '朝昏とリズム';

  @override
  String get journalPassportChapter3Note => 'ゆるやかで続くリズムを。急がなくていい。';

  @override
  String get journalPassportChapter4Code => 'DOMAIN C · 03';

  @override
  String get journalPassportChapter4Short => 'ルート探索';

  @override
  String get journalPassportChapter4Title => '尾根と距離';

  @override
  String get journalPassportChapter4Note => '尾根を越えれば、どの小道にも響きがある。';

  @override
  String get journalPassportChapter5Code => 'DOMAIN C & D';

  @override
  String get journalPassportChapter5Short => '遠くの出会い';

  @override
  String get journalPassportChapter5Title => '遠方と出会い';

  @override
  String get journalPassportChapter5Note => '山で出会った手紙。思いがけない驚きを書き留めよう。';

  @override
  String get journalPassportChapter6Code => 'DOMAIN D · 04';

  @override
  String get journalPassportChapter6Short => '手記コレクション';

  @override
  String get journalPassportChapter6Title => '旅袋と光集め';

  @override
  String get journalPassportChapter6Note => '歩いた山径と光を、そっとページにしまう。';

  @override
  String get journalPassportTapToUnlock => 'タップしてはがす';

  @override
  String journalPassportPageCounter(String page, String total) {
    return '$page / $total';
  }

  @override
  String get journalPassportActionCover => '目次';

  @override
  String journalPassportActionPending(int count) {
    return '解放待ち ($count)';
  }

  @override
  String get journalPassportActionStudio => '創作台へ';

  @override
  String get journalPassportActionSavePage => 'このページを保存';

  @override
  String get journalPassportActionSaving => '書き出し中';

  @override
  String get journalPassportDetailLockedHint => '条件を達成するとカラーシールが現れます';

  @override
  String get journalPassportDetailHint => 'シールをなぞると 3D 視差と光沢を楽しめます';

  @override
  String journalPassportDetailProgress(
    String current,
    int target,
    String unit,
  ) {
    return '現在の進捗：$current / $target $unit';
  }

  @override
  String journalPassportClaimedOn(String date) {
    return '$date に収録';
  }

  @override
  String journalPassportRewardTitle(String label) {
    return '特典：$label';
  }

  @override
  String get journalPassportClaimReveal => 'シールをはがして収録';

  @override
  String get journalPassportGoJournal => '手記を書きに行く';

  @override
  String get journalPassportUseReward => '創作台で使う';

  @override
  String get journalPassportExportSticker => 'シール PNG を書き出す';

  @override
  String journalPassportStickerExported(String title) {
    return '透過背景シール「$title.png」を書き出しました';
  }

  @override
  String get journalPassportCloseDetail => '詳細を閉じる';

  @override
  String get journalPassportRewardPaper => '画紙';

  @override
  String get journalPassportRewardSticker => 'シール';

  @override
  String journalPassportClaimSuccess(String title) {
    return '「$title」をはがして収録しました';
  }

  @override
  String get journalPassportRhythmFirstDay => '初日';

  @override
  String get journalPassportRhythmFirstWeek => '初週';

  @override
  String get journalPassportRhythmFirstMonth => '初月';

  @override
  String get journalPassportRhythmMidTerm => '中期';

  @override
  String get journalPassportRhythmLongTerm => '長期';

  @override
  String get journalPassportUnitSessions => '回集中';

  @override
  String get journalPassportUnitMinutes => '分';

  @override
  String get journalPassportUnitZeroDistractSessions => '回分心ゼロ';

  @override
  String get journalPassportUnitDays => '日';

  @override
  String get journalPassportUnitDawnSessions => '回朝の集中';

  @override
  String get journalPassportUnitNightSessions => '回夜の集中';

  @override
  String get journalPassportUnitRoutes => 'ルート';

  @override
  String get journalPassportUnitKilometers => 'km';

  @override
  String get journalPassportUnitRevisits => '回リピート';

  @override
  String get journalPassportUnitRouteRuns => '回完走';

  @override
  String get journalPassportUnitStrokes => '本のストローク';

  @override
  String get journalPassportUnitExports => '回書き出し';

  @override
  String get journalPassportUnitJournalPages => '篇の手記';

  @override
  String get journalPassportUnitPhotos => '枚の写真';

  @override
  String get journalPassportRewardDaisyLabel => '手描きデイジーシール';

  @override
  String get journalPassportRewardDaisyDesc => '明るい黄色い花芯のデイジーシール。創作台で使えます';

  @override
  String get journalPassportRewardCyanotypeLabel => '星空シアノタイプ画紙';

  @override
  String get journalPassportRewardCyanotypeDesc => '深いプルシアンブルーに星の点描、金インクの文字';

  @override
  String get journalPassportRewardBoardingPassLabel => '搭乗券半券シール';

  @override
  String get journalPassportRewardBoardingPassDesc => 'クラシックな搭乗券の半券。旅の物語性を添えます';

  @override
  String get journalPassportRewardParchmentLabel => '羊皮紙の海図画紙';

  @override
  String get journalPassportRewardParchmentDesc => '経緯線の格子と羊皮紙の質感を備えた限定画紙';

  @override
  String get journalPassportRewardStarOrbitLabel => '金色の星軌バッジシール';

  @override
  String get journalPassportRewardStarOrbitDesc => '星の環と赤い星点のバッジ。手記の主役になります';

  @override
  String get journalPassportRewardPostPigeonLabel => 'ヴィンテージ消印の鳩シール';

  @override
  String get journalPassportRewardPostPigeonDesc => '航空便の封筒をくわえた森緑の線画の鳩シール';

  @override
  String get journalPassportRewardWaxSealLabel => '封蝋シール';

  @override
  String get journalPassportRewardWaxSealDesc => '朱色のレトロな封蝋印。手記の端に貼れます';

  @override
  String get journalPassportRewardSakuraLabel => '桜色の便箋画紙';

  @override
  String get journalPassportRewardSakuraDesc => 'やさしい罫線の便箋。春の桜と軽やかな旅の記録に';

  @override
  String get journalPassportFilterAria => 'シール状態フィルター';

  @override
  String journalPassportFilterAll(int count) {
    return 'すべて $count';
  }

  @override
  String journalPassportFilterClaimable(int count) {
    return '未開封 $count';
  }

  @override
  String journalPassportFilterClaimed(int count) {
    return '収集済み $count';
  }

  @override
  String journalPassportFilterLocked(int count) {
    return '未達成 $count';
  }

  @override
  String get journalPassportEmptyFilter => 'この分類にシールはありません';

  @override
  String get journalPassportShowAll => 'すべて表示';

  @override
  String get journalPassportTapToReveal => 'タップして開封';

  @override
  String get journalPassportCollected => '収録済み';

  @override
  String journalPassportStatsCompact(String hours, String km, int journals) {
    return '${hours}h · ${km}km · $journals 篇';
  }

  @override
  String get journalPassportPreviousPage => '前のページ';

  @override
  String get journalPassportNextPage => '次のページ';

  @override
  String mapPinCount(int count) {
    return '$count 件';
  }

  @override
  String mapPinDistance(String km) {
    return '$km km';
  }

  @override
  String mapPinSemantics(String name, int count) {
    return '$name のハイキングルート $count 件を表示';
  }

  @override
  String get mapAttributionLabel => '地図データの出典';

  @override
  String get roamEntryTitle => 'ロームモード';

  @override
  String get roamPlacesSection => 'ロームスポット';

  @override
  String roamPlaceCount(int count) {
    return '$count スポット';
  }

  @override
  String get roamStart => 'ロームを始める';

  @override
  String roamDurationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String get roamNoDestinationHint => '目的地なし · 実際の街を歩く';

  @override
  String roamPlaceBestTime(String time) {
    return 'おすすめの時間帯：$time';
  }

  @override
  String roamPlaceDurationRange(int min, int max) {
    return '目安 $min–$max 分';
  }

  @override
  String roamTargetDistance(String km) {
    return '目標距離 約 $km km';
  }

  @override
  String get roamTimerHintCountdown => '5〜90 分で設定、時間になったら終了';

  @override
  String get roamTimerHintCountup => 'カウントアップ、上限 90 分';

  @override
  String get roamTimerHintPomodoro => '10〜60 分の集中とポモドーロ休憩';

  @override
  String get roamCountupCap => 'カウントアップ · 上限 90 分';

  @override
  String get roamDepartureTitle => 'ローム出発設定';

  @override
  String get roamPlaceSheetClose => 'スポットカードを閉じる';

  @override
  String get roamPlaceDurationLabel => 'ローム時間';

  @override
  String get roamPlaceTagsLabel => 'タグ';

  @override
  String roamPlaceCardSemantics(String name, String region) {
    return 'ロームスポット $name、$region';
  }

  @override
  String get roamReady => 'ロームの準備';

  @override
  String get roamFocusTitle => 'ローム中';

  @override
  String get roamSessionPlaceholderTitle => 'ロームセッションの準備完了';

  @override
  String get roamSessionPlaceholderBody =>
      'ローム集中画面は次のバッチで追加予定。ルートと立ち寄りスポットは生成済みです。';

  @override
  String get roamSessionClose => 'ロームセッションを閉じる';

  @override
  String roamSessionEncounters(int count) {
    return '立ち寄り予定 $count 件';
  }

  @override
  String get roamGraphLoadFailed => 'ロームデータの読み込みに失敗しました';

  @override
  String get roamRouteMissing => 'ロームスポットが見つかりません';

  @override
  String get roamPoiCategoryCafe => 'カフェ';

  @override
  String get roamPoiCategoryBakery => 'パン屋';

  @override
  String get roamPoiCategoryBookshop => '書店';

  @override
  String get roamPoiCategorySight => '景観';

  @override
  String get roamPoiCategoryHeritage => '歴史的建造物';

  @override
  String get roamPoiCategoryMuseum => '博物館';

  @override
  String get roamPoiCategoryPark => '公園';

  @override
  String get roamPoiCategoryFood => '食堂';

  @override
  String get roamPoiCategoryBar => '居酒屋・バー';

  @override
  String get roamPoiCategorySweets => 'スイーツ';

  @override
  String get roamPoiCategoryShop => 'お店';

  @override
  String get roamPoiCategoryCulture => '劇場';

  @override
  String get roamPlaceParisName => 'パリ';

  @override
  String get roamPlaceParisEnglishName => 'Paris';

  @override
  String get roamPlaceParisRegion => 'マレ地区 · セーヌ左岸';

  @override
  String get roamPlaceParisBlurb =>
      'マレ地区の路地とセーヌ川沿いをゆっくり歩けば、カフェや古書店、橋の風が自然と現れます。';

  @override
  String get roamPlaceParisTags => 'カフェ · 古書店 · 川辺';

  @override
  String get roamPlaceParisBestTime => '早朝または夕暮れ';

  @override
  String get roamPlaceKyotoName => '京都';

  @override
  String get roamPlaceKyotoEnglishName => 'Kyoto';

  @override
  String get roamPlaceKyotoRegion => '祇園 · 東山';

  @override
  String get roamPlaceKyotoBlurb => '祇園の石畳から東山の路地へ。茶屋、寺院、古書店が角ごとに隠れています。';

  @override
  String get roamPlaceKyotoTags => '古い街並み · 茶屋 · 寺院';

  @override
  String get roamPlaceKyotoBestTime => '早朝または夕暮れ';

  @override
  String get roamPlaceGulangyuName => '鼓浪嶼';

  @override
  String get roamPlaceGulangyuEnglishName => 'Gulangyu';

  @override
  String get roamPlaceGulangyuRegion => '厦門 · 鼓浪嶼';

  @override
  String get roamPlaceGulangyuBlurb =>
      '車のない島で、古い別荘と海沿いの小道を歩けば、書店やカフェ、ピアノの音が寄り添ってくれます。';

  @override
  String get roamPlaceGulangyuTags => '島 · 古い別荘 · カフェ';

  @override
  String get roamPlaceGulangyuBestTime => '午前または夕暮れ';

  @override
  String roamWalkedKm(String distance) {
    return 'ローム $distance';
  }

  @override
  String get roamPaused => 'ロームを一時停止中';

  @override
  String get roamPausedHint => 'タイマーと足取りを止めています。再開ボタンで続けましょう。';

  @override
  String get roamEndConfirmTitle => 'このロームを終了しますか？';

  @override
  String roamEndConfirmMessage(int minutes, String distance) {
    return '$minutes 分 · $distance ロームしました。終了すると今回のロームが記録されます。';
  }

  @override
  String get roamContinue => 'ロームを続ける';

  @override
  String get roamEndConfirm => 'ロームを終了';

  @override
  String roamTargetReached(int minutes) {
    return '$minutes 分ロームしました';
  }

  @override
  String get roamTargetPrompt => '時間になりました。もう少し歩きますか、それとも終了しますか？';

  @override
  String get roamWeatherFallback => '街角の風がちょうどいい';

  @override
  String get roamSettleTitle => 'ローム終了';

  @override
  String roamSettleSubtitle(String place) {
    return '$place · あてもなく少し歩いた';
  }

  @override
  String roamSettleDuration(int minutes) {
    return '集中 $minutes 分';
  }

  @override
  String roamSettleEncounters(int count) {
    return '$count か所を通過';
  }

  @override
  String get roamSettleBackHome => 'ホームに戻る';

  @override
  String encounterToastTitle(String name) {
    return '通りがかり · $name';
  }

  @override
  String encounterToastSubtitle(String line) {
    return '$line';
  }

  @override
  String get roamShortCafe => 'コーヒーの香りが漂ってくる';

  @override
  String get roamShortBakery => '焼きたてのパンの香り';

  @override
  String get roamShortBookshop => 'ショーウィンドウに古い本';

  @override
  String get roamShortSight => '思わず足を止める景色';

  @override
  String get roamShortHeritage => '古い建物が街角に静かに立っている';

  @override
  String get roamShortMuseum => '博物館のポーチは静かだ';

  @override
  String get roamShortPark => '木漏れ日が差し込む';

  @override
  String get roamShortFood => '小さな食堂から料理の香り';

  @override
  String get roamShortBar => '小さな酒場の灯りがともる';

  @override
  String get roamShortSweets => 'ショーウィンドウの甘いものが誘う';

  @override
  String get roamShortShop => '小さな店先に並ぶ小物';

  @override
  String get roamShortCulture => '劇場の入口にポスター';

  @override
  String roamJournalTitle(String place) {
    return '$place · あてもなく少し歩いた';
  }

  @override
  String roamJournalOpening(String timeOfDay, String place) {
    return '目的地も、急ぐ道もない。$timeOfDay、$placeから路地をゆっくり歩き出す。';
  }

  @override
  String roamJournalClosing1(String place) {
    return '急がないでいると、$placeは小さなディテールを返してくれる。';
  }

  @override
  String roamJournalClosing2(String timeOfDay) {
    return '歩いているうちに、$timeOfDayの風もゆっくりになった。';
  }

  @override
  String roamJournalClosing3(String weather) {
    return '次は$weatherの中をまた歩いてみたい。';
  }

  @override
  String get roamJournalClosing4 => '目的地がなければ、角の一つまでやさしく見える。';

  @override
  String get roamJournalNoEncounters => '今回は特に書き留めることもなく、ただゆっくり歩いた。';

  @override
  String get roamJournalHighlightsTitle => '通りがかり';

  @override
  String roamJournalRouteDistance(String km) {
    return '$km km 歩いた';
  }

  @override
  String roamJournalTotalDistance(String km, int count) {
    return '$km km 歩いた · $count か所を通りがかり';
  }

  @override
  String roamJournalTicketTitle(String region) {
    return '$region · ローム';
  }

  @override
  String get roamJournalTimeMorning => '早朝';

  @override
  String get roamJournalTimeAfternoon => '午後';

  @override
  String get roamJournalTimeEvening => '夕暮れ';

  @override
  String get roamJournalTimeNight => '夜';

  @override
  String get roamJournalWeatherDefault => 'そよ風';

  @override
  String roamJournalEncounterCafe(String name) {
    return '「$name」を通りがかり、ドアの隙間からコーヒーの香りが漂ってきて、つい一杯飲んでいった。|「$name」を通りがかり、温かいコーヒーを頼んで窓際でぼんやりした。|「$name」を通りがかり、焙煎豆の香りが路地の先までついてきた。';
  }

  @override
  String roamJournalEncounterBakery(String name) {
    return '「$name」を通りがかり、焼きたてのパンの香りに足が止まった。|「$name」を通りがかり、クロワッサンを一つ買って歩きながら食べた。|「$name」を通りがかり、ショーケースのパンはまだ湯気を立てていた。';
  }

  @override
  String roamJournalEncounterBookshop(String name) {
    return '「$name」を通りがかり、入口で数ページめくって次に来る本をメモした。|「$name」を通りがかり、古い紙の匂いに歩調がゆるんだ。|「$name」を通りがかり、つい中を一回りして、出てきたら光がやわらかくなっていた。';
  }

  @override
  String roamJournalEncounterSight(String name) {
    return '「$name」を通りがかり、しばらく立ち止まって景色を心にしまった。|「$name」を通りがかり、風に裾を揺らされて、つい二度見した。|「$name」を通りがかり、光がちょうどよくて呼吸までゆっくりになった。';
  }

  @override
  String roamJournalEncounterHeritage(String name) {
    return '「$name」を通りがかり、古い建物の軒先を見上げた。|「$name」を通りがかり、壁の光と影に足を止めた。|「$name」を通りがかり、昔ここがどんなだったか想像した。';
  }

  @override
  String roamJournalEncounterMuseum(String name) {
    return '「$name」を通りがかり、入口の展覧会案内を見て次に来る展示をメモした。|「$name」を通りがかり、石段と玄関に静けさが漂っていた。|「$name」を通りがかり、階段に少し座った。';
  }

  @override
  String roamJournalEncounterPark(String name) {
    return '「$name」を通りがかり、木漏れ日が小道に落ちて、足取りが軽くなった。|「$name」を通りがかり、ベンチで少し休んだ。|「$name」を通りがかり、風に草木の匂いが混じっていた。';
  }

  @override
  String roamJournalEncounterFood(String name) {
    return '「$name」を通りがかり、窓から料理の香りが漂ってきた。|「$name」を通りがかり、入口の黒板に今日のメニューが書いてあった。|「$name」を通りがかり、つい歩調をゆるめた。';
  }

  @override
  String roamJournalEncounterBar(String name) {
    return '「$name」を通りがかり、入口の灯りはもう点いていた。|「$name」を通りがかり、中から小さな笑い声が聞こえた。|「$name」を通りがかり、次に来たい時間をメモした。';
  }

  @override
  String roamJournalEncounterSweets(String name) {
    return '「$name」を通りがかり、ショーケースの甘いものが足を止めさせた。|「$name」を通りがかり、小さなケーキを一つ買って、甘さが舌に残った。|「$name」を通りがかり、空気がクリームの香りでいっぱいだった。';
  }

  @override
  String roamJournalEncounterShop(String name) {
    return '「$name」を通りがかり、ショーケースの小さな雑貨をしばらく眺めた。|「$name」を通りがかり、ドアを開けて中をのぞいた。|「$name」を通りがかり、入口の風鈴が鳴った。';
  }

  @override
  String roamJournalEncounterCulture(String name) {
    return '「$name」を通りがかり、入口のポスターに今夜の公演と書いてあった。|「$name」を通りがかり、幕が上がる様子を想像した。|「$name」を通りがかり、階段にしばらく立っていた。';
  }

  @override
  String roamSettlementTitle(String place) {
    return '$place · ローム決算';
  }

  @override
  String get roamSettlementSubtitle => 'ローム決算';

  @override
  String get roamSettlementEncounters => '通りがかり';

  @override
  String roamSettlementEncounterCount(int count) {
    return '$count か所を通りがかり';
  }

  @override
  String get roamSettlementAgain => 'もう一度ローム';

  @override
  String get roamSettlementViewJournal => '旅記を見る';

  @override
  String get roamSettlementBackHome => 'ホームへ戻る';

  @override
  String get roamSettlementWalked => '歩いた距離';

  @override
  String get roamSettlementFocus => '集中時間';

  @override
  String get roamSettlementNoEncounters => '今回は特に書き留めることもなく、ただゆっくり歩いた。';

  @override
  String get roamSettlementJournalPreviewTitle => 'ローム旅記';

  @override
  String roamSettlementShareText(String place, int count) {
    return '$placeをあてもなく少し歩いて、$count か所を通りがかった。';
  }

  @override
  String roamSettlementPosterTitle(String place) {
    return '$placeをローム';
  }

  @override
  String get roamSettlementPosterMeta => '目的地なし · 実際の街を歩く';

  @override
  String roamSettlementPosterWalked(String km) {
    return '$km km 歩いた';
  }

  @override
  String roamSettlementPosterEncounters(int count) {
    return '$count か所を通りがかり';
  }

  @override
  String roamSettlementPosterFocus(int minutes) {
    return '集中 $minutes 分';
  }

  @override
  String get journeyWhisperTitle => 'いま道の上で';

  @override
  String get journeyWhisperSummaryTitle => 'この道のり';

  @override
  String get journeyWhisperSummaryEmpty => 'この道のりでまだ気持ちは集まっていません。';

  @override
  String get exploreWorldNowTitle => 'いまの遠く';

  @override
  String get exploreWorldNowExpand => '開く';

  @override
  String get exploreWorldNowCollapse => '閉じる';

  @override
  String get exploreWorldNowEmpty => '世界は静かに回っています。';

  @override
  String get worldNowSeasonTag => '季節';

  @override
  String get worldNowLocalTime => '現地時間';

  @override
  String get worldNowSourcePrefix => '出典：';

  @override
  String get postcardEntry => '世界のポストカード';

  @override
  String get postcardBackTitle => '辿り着いたあなたへ';

  @override
  String get postcardBackHint => 'ひとことを選ぶか、自分で書いてみましょう。';

  @override
  String get postcardBackPlaceholder => 'いまの自分にひとこと…';

  @override
  String get postcardBackEmpty => '書かなくても大丈夫';

  @override
  String get postcardBackShuffle => '入れ替える';

  @override
  String get postcardSave => 'ポストカードを保存';

  @override
  String get postcardShare => 'シェア';

  @override
  String get postcardClose => '閉じる';

  @override
  String get postcardNotYet => 'このルートの世界のポストカードは、次の到着で現れます。';

  @override
  String get postcardAlready => '今回は新しい世界のポストカードはありません。歩き続ければ、次がやってきます。';

  @override
  String get postcardSeasonNote => '季節の便り · リアルタイムではありません';

  @override
  String get postcardStampValue => '0.25°';

  @override
  String get postcardStampAlt => '1 MIN = 100 M';

  @override
  String get postcardBackLabel => '裏面のひとこと';

  @override
  String get postcardWorldNowLabel => 'いまの世界';

  @override
  String get postcardSwitchToShare => 'シェアカード';

  @override
  String get postcardSwitchToWorld => '世界のポストカード';

  @override
  String get aspirationsTitle => '願いごと';

  @override
  String get aspirationsSubtitle => '行きたい場所・やってみたいこと';

  @override
  String get aspirationsAdd => '願いを追加';

  @override
  String get aspirationsEmpty => 'まだ願いごとはありません。行きたい場所や、やってみたいことを書いてみましょう。';

  @override
  String get aspirationKindPlace => '行きたい場所';

  @override
  String get aspirationKindEvent => 'やってみたいこと';

  @override
  String get aspirationPlaceLabel => '場所';

  @override
  String get aspirationPlaceCustom => '自由入力';

  @override
  String get aspirationPlaceCustomHint => '例：祖母の家の古い木';

  @override
  String get aspirationEventTitleLabel => 'やってみたいこと';

  @override
  String get aspirationEventTitleHint => '例：ハーフマラソンを完走する';

  @override
  String get aspirationTargetDateLabel => '目標日（任意）';

  @override
  String get aspirationTargetDateHint => 'YYYY-MM-DD';

  @override
  String get aspirationTargetKmLabel => '目標距離 km（任意）';

  @override
  String get aspirationTargetFocusLabel => '目標集中時間（分・任意）';

  @override
  String get aspirationNoteLabel => 'メモ（任意）';

  @override
  String get aspirationNoteHint => 'なぜ行きたい / やってみたいか';

  @override
  String get aspirationSave => '願いを保存';

  @override
  String get aspirationEdit => '編集';

  @override
  String get aspirationDelete => '削除';

  @override
  String get aspirationDeleteTitle => 'この願いを削除しますか？';

  @override
  String get aspirationDeleteMessage => '添えた未来の手紙も一緒に削除されます。';

  @override
  String get aspirationMarkAchieved => 'やった';

  @override
  String get aspirationMarkArrived => '到着した';

  @override
  String aspirationAchievedPlace(String date) {
    return '到着 · $date';
  }

  @override
  String aspirationAchievedEvent(String date) {
    return '達成 · $date';
  }

  @override
  String aspirationDaysPlace(int days, String km) {
    return '会いに行くまであと $days 日 · そのために $km km 歩いた';
  }

  @override
  String aspirationDaysEvent(String title, int days, String hours) {
    return '$title まであと $days 日 · そのために $hours 集中した';
  }

  @override
  String aspirationNoDateKm(String km) {
    return 'そのために $km km 歩いた';
  }

  @override
  String aspirationNoDateFocus(String hours) {
    return 'そのために $hours 集中した';
  }

  @override
  String aspirationDaysOnly(int days) {
    return 'あと $days 日';
  }

  @override
  String get aspirationHomeTitle => '願いごと';

  @override
  String get aspirationHomeEmpty => '行きたい場所や、やってみたいことを書いてみましょう';

  @override
  String get aspirationHomeOpen => '願いを見る';

  @override
  String get aspirationFutureLetterLabel => 'かなえた日の自分へ（任意）';

  @override
  String get aspirationFutureLetterHint => 'かなえた日、今の自分に何を伝えたい？';

  @override
  String get aspirationFutureLetterSealed => 'この手紙は封をしました。かなえた日に開きます。';

  @override
  String get aspirationFutureLetterEcho => 'あのとき書いた言葉';

  @override
  String get aspirationFutureLetterOpen => 'この手紙を開く';

  @override
  String get aspirationFutureLetterDelete => 'この手紙を削除';

  @override
  String get aspirationFutureLetterDeleteTitle => 'この手紙を削除しますか？';

  @override
  String get aspirationFutureLetterDeleteMessage => '削除すると元に戻せません。';

  @override
  String get aspirationFutureLetterSaved => '手紙を封じました。かなえた日に開きましょう。';

  @override
  String get aspirationSaved => '願いを保存しました';

  @override
  String get aspirationAchievedToast => 'また一つ、やってみたいことをかなえた';

  @override
  String get aspirationArrivedToast => '行きたい場所に到着した';

  @override
  String get futureLettersTitle => '未来の自分への手紙';

  @override
  String get futureLettersEmpty => '未来への手紙はまだありません。';

  @override
  String futureLetterLockedUntil(String date) {
    return '$date に開封';
  }

  @override
  String get futureLetterLocked => 'まだ開くときではありません';

  @override
  String get futureLetterOpen => '開く';

  @override
  String get futureLetterOpened => '既読';

  @override
  String get futureLetterWriteTitle => 'かなえた日の自分へ';

  @override
  String get futureLetterWriteHint => 'かなえた日、今の自分に何を伝えたい？';

  @override
  String get futureLetterWriteSave => '手紙を封じる';

  @override
  String get futureLetterWriteSaved => '手紙を封じました';

  @override
  String get futureLetterWriteEntry => 'かなえた日の自分へ一言';

  @override
  String get futureLetterWriteEntrySubtitle => '封じたら編集できません。かなえた日に開きます';

  @override
  String get futureLetterWriteAction => '書く';

  @override
  String get futureLetterRouteLinked => 'このルートを歩き切った自分へ';

  @override
  String get futureLetterDelete => '削除';

  @override
  String get futureLetterDeleteTitle => 'この手紙を削除しますか？';

  @override
  String get futureLetterDeleteMessage => '削除すると元に戻せません。';

  @override
  String get futureLetterDeliverAtLabel => '開封日（任意）';

  @override
  String get futureLetterDeliverAtHint => 'YYYY-MM-DD';

  @override
  String get futureLetterBodyLabel => '手紙の内容';

  @override
  String get futureLetterBodyHint => 'かなえた日の自分へ…';

  @override
  String get futureLetterBodyRequired => '何か書いてから封じましょう';

  @override
  String get futureLetterTooLong => '200 文字まで';

  @override
  String get futureLetterOpenedToast => 'あのとき書いた言葉';

  @override
  String get worldMailboxTitle => '世界のポスト';

  @override
  String worldMailboxSubtitle(int count) {
    return 'ポストカード $count 枚';
  }

  @override
  String get worldMailboxEmpty => 'まだ世界のポストカードはありません。ルートを完了すると最初の一枚が届きます。';

  @override
  String get worldMailboxFirstBadge => '初めて届いた';

  @override
  String get worldMailboxFilterAll => 'すべて';

  @override
  String get worldMailboxFilterPlace => '場所';

  @override
  String get worldMailboxFilterSeason => '季節';

  @override
  String get worldMailboxSeasonSpring => '春';

  @override
  String get worldMailboxSeasonSummer => '夏';

  @override
  String get worldMailboxSeasonAutumn => '秋';

  @override
  String get worldMailboxSeasonWinter => '冬';

  @override
  String get worldMailboxLandscape => '横 3:2';

  @override
  String get worldMailboxPortrait => '縦 3:4';

  @override
  String get worldMailboxDelete => 'ポストカードを削除';

  @override
  String get worldMailboxDeleteTitle => 'このポストカードを削除しますか？';

  @override
  String get worldMailboxDeleteMessage => '削除すると元に戻せません。';

  @override
  String get worldMailboxSaved => 'ポストカードを保存しました';

  @override
  String get worldMailboxNoteSaved => 'メッセージを保存しました';

  @override
  String get worldMailboxBack => '世界のポストへ戻る';

  @override
  String get worldMailboxDetailTitle => '世界のポストカード';

  @override
  String worldMailboxShareText(String place) {
    return 'FocusTrail で$placeからの世界のポストカードを受け取りました。';
  }

  @override
  String get worldMailboxAchievementFirst => '最初の世界のポストカードが届いた';

  @override
  String get worldMailboxAchievementSeasons => '四季を集める';

  @override
  String worldMailboxAchievementSeasonsProgress(int count) {
    return '季節を $count/4 集めました';
  }

  @override
  String get worldMailboxEntry => '世界のポスト';

  @override
  String get settlementJourneyWhispersTitle => 'この道のり';

  @override
  String get settlementJourneyWhispersEmpty => 'この道のりでまだ気持ちは集まっていません。';

  @override
  String get settlementFutureLetterTitle => 'かなえた日の自分へ';

  @override
  String get settlementFutureLetterEcho => 'あのとき書いた言葉';

  @override
  String get worldNowMonthlyTitle => '世界の歳時記';

  @override
  String worldNowMonthlySubtitle(int month) {
    return '$month 月 · 歳時';
  }

  @override
  String get worldNowMonthlyEmpty => '今月の世界は静かです。';

  @override
  String get journeyReportWorldEchoTitle => 'そのあいだ世界で起きていたこと';

  @override
  String get journeyReportWorldEchoEmpty => 'そのあいだ世界は静かでした。';

  @override
  String get postcardPickWhisper => '道のりの気持ちをひとつ';

  @override
  String get postcardWhisperNone => '選ばない';

  @override
  String get onboardingThreePanelDesk => '机';

  @override
  String get onboardingThreePanelWindow => '窓の外';

  @override
  String get onboardingThreePanelEarth => '地球';
}
