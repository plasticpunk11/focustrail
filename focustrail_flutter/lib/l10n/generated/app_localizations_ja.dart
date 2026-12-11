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
  String get commonPleaseSelect => '選択してください';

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
  String get tabCabin => '拠点';

  @override
  String get tabArchive => '軌跡';

  @override
  String get focusDefaultTagName => '集中';

  @override
  String get notificationFocusTargetTitle => 'FocusTrail · 目標時間に到達しました';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '$minutes 分間集中しました。タップして振り返るか、そのまま進みましょう。';
  }

  @override
  String notificationPlanReminderTitle(String title) {
    return '🌿 そろそろ出発の時間です · $title';
  }

  @override
  String get notificationPlanReminderTitleUntitled => '🌿 そろそろ出発の時間です';

  @override
  String notificationPlanReminderBody(String title, int minutes) {
    return '$title · $minutes 分、タップして集中を開始。';
  }

  @override
  String notificationPlanReminderBodyUntitled(int minutes) {
    return '$minutes 分、タップして集中を開始。';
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
  String exploreFocusPaceHint(int meters) {
    return '集中 1 分につき $meters m 進みます · 分割して何度でも、進捗は自動保存';
  }

  @override
  String exploreBestSeason(String season) {
    return 'ベストシーズン：$season';
  }

  @override
  String get exploreTrailPreview => '実際の轨迹プレビュー';

  @override
  String get exploreTapToLocate => 'ノードをタップして位置を表示';

  @override
  String exploreMilestonesCount(int count) {
    return '沿道のマイルストーン ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '表紙写真：$credit';
  }

  @override
  String get exploreTotalFocus => '累計集中時間';

  @override
  String get exploreRealDistance => '実際の距離';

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
  String get exploreGoUnlock => '解放する';

  @override
  String get exploreMyProgress => 'マイ進捗';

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
  String get exploreUnlockPro => 'Pro 会員なら無料で解放';

  @override
  String exploreUnlockPrice(String price) {
    return 'このルートを解放 ¥$price';
  }

  @override
  String get exploreHikeAgain => 'もう一度歩く';

  @override
  String get exploreResumeFromCheckpoint => '続きから出発';

  @override
  String get exploreStartFromHere => 'ここから出発';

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
  String homeNextSchedule(String title, String time) {
    return '次 · $title · $time';
  }

  @override
  String get homeDepart => '出発';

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
  String get homeOrphanSnapshotTitle => '復元できない未精算セッション';

  @override
  String homeOrphanSnapshotBody(String routeId) {
    return 'このルートはカタログから削除されています（$routeId）。復元できないため、記録を削除して続行できます。';
  }

  @override
  String get homeOrphanSnapshotDiscard => '記録を削除';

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
  String get storyComingSoon => '物語は準備中';

  @override
  String get storyComingSoonHint =>
      'このルートの記録と写真の文章は準備中です。今後のアップデートで自動的に追加されます。';

  @override
  String focusSessionsToday(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日の集中 $count 回',
    );
    return '$_temp0';
  }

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
  String get commonExpand => '展開';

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
  String focusSessionMomentSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '記録 $count 件 · 写真 $count 枚',
    );
    return '$_temp0';
  }

  @override
  String focusSessionMomentAfterSession(String summary) {
    return '$summary（終了後に確認できます）';
  }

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
  String focusSessionEncounterUnlocked(String title) {
    return '出会いを解放：$title';
  }

  @override
  String focusSessionEncounterSubtitle(String name) {
    return '$name · 終了後にポストカードを確認できます';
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
  String get settlementOtherMoments => 'この旅のほかの思い出';

  @override
  String get settlementStoredInBag => 'リュックに収納済み';

  @override
  String settlementEncounterPostcards(int count) {
    return '沿道の出会いのポストカード ($count)';
  }

  @override
  String get settlementEncountersCollected => '出会い図鑑に追加済み';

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
  String get settlementSouvenirBackSemantics => 'ルート記念カードの裏面';

  @override
  String get settlementSouvenirFrontSemantics => 'ルート記念カード。タップして開く';

  @override
  String get settlementSouvenirDelivered => 'ルートの記念品が届きました';

  @override
  String get settlementTapToFlip => 'タップして記念カードを開く';

  @override
  String get settlementSouvenirBaseHint => '拠点の陳列ケースに自動で飾られます';

  @override
  String get settlementContinueBag => 'リュックにしまう';

  @override
  String get settlementContinueSouvenir => '拠点で記念品を飾る';

  @override
  String get settlementContinuePostcards => '拠点で新しいポストカードを見る';

  @override
  String get settlementBackHome => 'ホームに戻る';

  @override
  String get settlementAgain => 'もう一度';

  @override
  String get settlementGenerateShareCard => '共有カードを作る';

  @override
  String get settlementTodayPage => '今日の1ページ';

  @override
  String get settlementRoutePhotos => 'ルートの写真';

  @override
  String get settlementSavedDiary => '拠点の「山行日記」に収録済み';

  @override
  String get settlementTripData => '今回の行程データ';

  @override
  String settlementMomentSemantics(String title, String place) {
    return '$title、$place';
  }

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
    return '$duration · 集中 $count 回';
  }

  @override
  String get archiveEmptyStartTitle => 'まずは集中してみましょう';

  @override
  String get archiveEmptyStartDescription =>
      '集中を終えると、時間の推移、継続カレンダー、集中時間帯がここに表示されます。';

  @override
  String get archiveEmptyRangeTitle => 'この期間には集中記録がありません';

  @override
  String get archiveEmptyRangeDescription => '期間を変えるか、新しく集中を始めましょう。';

  @override
  String get archiveEmptyFilteredTitle => '現在の絞り込みには記録がありません';

  @override
  String get archiveEmptyFilteredDescription =>
      'タグの絞り込みを解除すると、この期間のすべての記録を見られます。';

  @override
  String get archiveStartFocus => '集中を始める';

  @override
  String get archiveClearTagFilter => '絞り込みを解除';

  @override
  String get archiveDataLabel => '集中データ';

  @override
  String get archiveAnalysisTitle => '集中分析';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '週';

  @override
  String get archiveRangeMonth => '月';

  @override
  String get archiveRangeYear => '年';

  @override
  String get archiveRangeSemantics => '統計期間';

  @override
  String get archiveAllTags => 'すべてのタグ';

  @override
  String get archivePeriodToday => '今日';

  @override
  String get archivePeriodWeek => '今週';

  @override
  String get archivePeriodMonth => '今月';

  @override
  String get archivePeriodYear => '今年';

  @override
  String archivePeriodFocus(String period) {
    return '$periodの集中';
  }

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
  String get archiveOverviewCaption => '集中時間と進んだ距離';

  @override
  String get archiveViewRecords => '記録を見る';

  @override
  String get archiveNoPreviousComparison => '前期間のデータなし';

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
  String get archiveWeekdayMondayShort => '月';

  @override
  String get archiveWeekdayTuesdayShort => '火';

  @override
  String get archiveWeekdayWednesdayShort => '水';

  @override
  String get archiveWeekdayThursdayShort => '木';

  @override
  String get archiveWeekdayFridayShort => '金';

  @override
  String get archiveWeekdaySaturdayShort => '土';

  @override
  String get archiveWeekdaySundayShort => '日';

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
  String get archiveHoursSubtitle => '1 日の中の集中分布';

  @override
  String archiveHourLabel(int hour) {
    return '$hour時';
  }

  @override
  String get archivePeakWindow => '高効率の時間帯 ';

  @override
  String get archivePeakHint => '最初の集中を終えると時間帯の提案を表示します';

  @override
  String get archiveHourlyPeakEmpty => '記録がまだ十分ではありません';

  @override
  String get archiveTrendSelectHint => '棒をタップして期間の詳細を表示';

  @override
  String archiveTrendDetail(String label, int minutes, int count) {
    return '$label · $minutes 分 · $count 回';
  }

  @override
  String get archiveTrendTitle => '集中の推移';

  @override
  String archiveTrendSubtitle(String range) {
    return '$range · 単位：分';
  }

  @override
  String archiveTrendBarSemantics(String label, int minutes) {
    return '$label 集中 $minutes 分';
  }

  @override
  String archiveTrendWeek(int week) {
    return '第 $week 週';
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
    return '$year年';
  }

  @override
  String get archiveTagTitle => '集中タグ';

  @override
  String get archiveTagStudy => '学業・試験';

  @override
  String get archiveTagRead => '読書・学習';

  @override
  String get archiveTagWrite => '文章・創作';

  @override
  String get archiveTagSubtitle => '投入時間の割合';

  @override
  String get archiveTagEmpty => 'この期間にタグ記録はありません';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '$minutes 分 · $pct%';
  }

  @override
  String get archiveCloseRecords => '記録を閉じる';

  @override
  String get archiveRecordsEmpty => 'この時間帯には集中記録がありません。';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '$date · 気散り $count 回';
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
  String collectionEncounterBookTitle(int owned, int total) {
    return '出会いのポストカード ($owned/$total)';
  }

  @override
  String get collectionEncounterBookSubtitle => '拠点 · ポストカードラック';

  @override
  String get collectionSavePostcardPng => 'ポストカード PNG を保存';

  @override
  String get collectionPostcardFilter => 'ポストカードの絞り込み';

  @override
  String get collectionFilterAll => 'すべて';

  @override
  String get collectionFilterWildlife => '野生生物';

  @override
  String get collectionFilterVista => '景色';

  @override
  String get collectionFilterUnlocked => '解放済み';

  @override
  String get collectionNoUnlockedPostcards => '解放済みのポストカードはまだありません';

  @override
  String get collectionEncounterEmptyHint =>
      '集中中にルートのマイルストーンへ到達すると、野生生物や山の風景のポストカードを自動で収集します。';

  @override
  String get collectionBackToPostcards => '← ポストカードラックへ戻る';

  @override
  String get collectionFallbackRoute => '山のルート';

  @override
  String collectionViewRoute(String route) {
    return '対応ルートを見る：$route →';
  }

  @override
  String get collectionPostcardSaved => 'ポストカードを写真に保存しました';

  @override
  String get collectionGalleryPermissionDenied => '写真ライブラリへのアクセスが許可されていません';

  @override
  String collectionSaveFailed(String error) {
    return '保存に失敗しました：$error';
  }

  @override
  String collectionShareFailed(String error) {
    return '共有に失敗しました：$error';
  }

  @override
  String get collectionEncounterNotMetWildlife => '生き物との出会いなし';

  @override
  String get collectionEncounterNotMetVista => '絶景との出会いなし';

  @override
  String collectionEncounterUnlockHint(String route, String milestone) {
    return '「$route · $milestone」に到達すると解放';
  }

  @override
  String get collectionFallbackTrail => '山道';

  @override
  String collectionSouvenirBookTitle(int owned, int total) {
    return 'お土産コレクション ($owned/$total)';
  }

  @override
  String get collectionSouvenirBookSubtitle => '拠点 · ディスプレイ棚';

  @override
  String get collectionBackToSouvenirs => '← すべてのお土産へ戻る';

  @override
  String collectionViewRouteNoArrow(String route) {
    return '対応ルートを見る：$route';
  }

  @override
  String get collectionSouvenirLocked => 'お土産未取得';

  @override
  String collectionSouvenirUnlockHint(String route) {
    return '「$route」を歩き切ると解放';
  }

  @override
  String get collectionAchievementTitle => '実績図鑑';

  @override
  String get collectionAchievementSubtitle => '暖炉の灯 · 旅の軌跡';

  @override
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  ) {
    return '$titleの進捗 $current/$target';
  }

  @override
  String get collectionPostcardWildlife => '沿道の野生生物';

  @override
  String get collectionPostcardVista => '山の風景';

  @override
  String get collectionNewlyCollected => '今回新たに収録';

  @override
  String collectionObtainedDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get storeTitle => '山の商店';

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
  String get settingsClearAllMessage => 'すべての旅・日記・写真を消去しますか？';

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
  String get onboardingSlide1Kicker => 'FOCUSTRAIL · 集中ハイキング';

  @override
  String get onboardingSlide1Title => 'その集中、すべてを\n本物の道の上へ';

  @override
  String get onboardingSlide1Body =>
      '実在するハイキングルートを選んで集中を始めると、画面上の旅人が 1:1 の地図軌跡を一歩ずつ進みます。';

  @override
  String get onboardingSlide2Kicker => '1 分 = 100 m';

  @override
  String get onboardingSlide2Title => 'やさしい中断の保存\n不安をあおる罰則なし';

  @override
  String get onboardingSlide2Body =>
      '20 秒以内の切り替えはペナルティなし。途中でやめてもチェックポイントは残ります。いつでも野営して休み、次はその地点から再出発できます。';

  @override
  String get onboardingSlide3Kicker => '登録不要 · ローカル優先';

  @override
  String get onboardingSlide3Title => '登録も位置情報も不要\n山野をあなたの拠点へ';

  @override
  String get onboardingSlide3Body =>
      'ルートを歩き切ると、2.5D の室内拠点に飾れる記念品が手に入ります。集中終了の通知はローカル表示のみで、位置情報は一切収集しません。';

  @override
  String onboardingInitFailed(String error) {
    return '初期化に失敗しました。もう一度お試しください（$error）';
  }

  @override
  String get onboardingStart => '旅をはじめる';

  @override
  String get onboardingContinue => '次へ';

  @override
  String get onboardingSkipSemantics => '導入をスキップ';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingRuleTitle => '集中の換算';

  @override
  String get onboardingRuleTier => '標準設定';

  @override
  String get onboardingRuleHint => '猶予 20 秒以内の切り替えは逸脱に数えません · チェックポイントは自動保存';

  @override
  String get onboardingNoLocationTitle => '位置情報の許可は不要';

  @override
  String get onboardingNoLocationBody => '集中時間だけで進む · 位置情報の収集ゼロ';

  @override
  String get onboardingNotifySemantics => '集中終了の通知をオンにする';

  @override
  String get onboardingNotifyEnabled => '集中終了の通知はオン';

  @override
  String get onboardingNotifyAction => '集中終了の通知をオンにする（任意）';

  @override
  String get onboardingNotifyDenied => '通知の許可が得られませんでした。あとでシステム設定から有効にできます。';

  @override
  String get onboardingInitFailedRetry => '初期化に失敗しました。もう一度お試しください。';

  @override
  String get settingsReplayConfirmTitle => '導入をもう一度見ますか？';

  @override
  String get settingsReplayConfirmMessage => '導入フローに戻ります。既存のデータには影響しません。';

  @override
  String get onboardingNotifyGrant => '許可';

  @override
  String onboardingPageSemantics(int page) {
    return '$page ページ目';
  }

  @override
  String get onboardingPreparing => '準備中…';

  @override
  String get commonSaveFailed => '保存に失敗しました。もう一度お試しください。';

  @override
  String get commonDeleteFailed => '削除に失敗しました。もう一度お試しください。';

  @override
  String get cabinDeleteJournalTitle => 'この随記を削除しますか？';

  @override
  String get cabinDeleteJournalMessage => '削除すると元に戻せません。';

  @override
  String get cabinDeletePhotoTitle => 'この写真を削除しますか？';

  @override
  String get cabinDeletePhotoMessage => '削除すると元に戻せません。';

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
  String get partyWaitingExpired => 'ルームはタイムアウトで閉じられました。新しく作成できます。';

  @override
  String get partyWaitingCodeCopied => '招待コードをコピーしました';

  @override
  String get partyWaitingShareGenerated => '共有は近日公開予定です。今は招待コードをコピーしてください。';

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
  String get cabinBaseTierForest => '林間拠点';

  @override
  String get cabinBaseTierRidge => '尾根拠点';

  @override
  String get cabinBaseTierCloud => '雲上拠点';

  @override
  String cabinBaseTitle(String nickname) {
    return '$nicknameの拠点';
  }

  @override
  String get cabinBaseSubtitle => 'CozyRoom 寝室 · 拠点の記録';

  @override
  String get cabinBaseSpecLabel => '現在の拠点グレード';

  @override
  String cabinBaseLevelTitle(int level, String tier) {
    return 'Lv.$level · $tier';
  }

  @override
  String cabinFireplaceLevel(int level) {
    return '暖炉 Lv.$level';
  }

  @override
  String get cabinDayNightNight => '現在の時間帯：星夜';

  @override
  String get cabinDayNightDay => '現在の時間帯：昼';

  @override
  String get cabinBedroomFixedDaylight => '寝室はずっと昼の明るさです';

  @override
  String get cabinOwnerLabel => '拠点の主の呼び名';

  @override
  String get cabinTotalFocus => '累計集中';

  @override
  String get cabinTotalDistance => '累計距離';

  @override
  String get cabinRoutesCompleted => '完了ルート';

  @override
  String cabinStreakDays(int days) {
    return '$days 日';
  }

  @override
  String get cabinStreakLabel => '連続集中';

  @override
  String get cabinIndexTitle => 'FocusTrail 拠点インデックス';

  @override
  String get cabinIndexJournal => '山行日記';

  @override
  String get cabinIndexPhotos => '旅の写真';

  @override
  String get cabinIndexSouvenirs => '記念品コレクション';

  @override
  String get cabinIndexAchievements => '実績図鑑';

  @override
  String get cabinIndexEncounters => '出会いのポストカード · 道中の生き物と風景';

  @override
  String get cabinIndexFootnote =>
      'FocusTrail の累計データは拠点の記録に残ります。CozyRoom の寝室は自由に模様替えできます';

  @override
  String get cabinBaseRecentPhotoFallback => '道中の写真';

  @override
  String get cabinMoodCalm => '静かな集中';

  @override
  String get cabinMoodUpright => '満ちて伸びやか';

  @override
  String get cabinMoodSteady => '余力を蓄えて';

  @override
  String get cabinMoodClear => '視界が開ける';

  @override
  String get cabinMoodTired => '少し疲れて野営';

  @override
  String get cabinWeatherClearBreeze => '晴れの微風';

  @override
  String get cabinWeatherRidgeMist => '尾根の薄霧';

  @override
  String get cabinWeatherCloudSea => '雲海の始まり';

  @override
  String get cabinWeatherStarryCold => '星夜の冷気';

  @override
  String get cabinWeatherForestRain => '森の小雨';

  @override
  String cabinJournalTitleCount(int count) {
    return '山行日記 ($count)';
  }

  @override
  String get cabinJournalSubtitle => '机 · 旅の日記帳';

  @override
  String get cabinJournalBackToRead => '読む画面に戻る';

  @override
  String get cabinJournalWriteNew => '日記を書く';

  @override
  String get cabinFieldRoute => 'ルート';

  @override
  String get cabinFieldTitle => '日記のタイトル';

  @override
  String get cabinJournalTitlePlaceholder => '例：尾根を越えた静かな夕暮れ';

  @override
  String get cabinFieldMood => '心境';

  @override
  String get cabinFieldWeather => '天気';

  @override
  String get cabinFieldBody => '日記の本文';

  @override
  String get cabinJournalBodyPlaceholder => 'この集中の旅の気持ち、ひと休みの瞬間、ひらめきを書き留めて…';

  @override
  String get cabinJournalSave => '日記帳を閉じて保存';

  @override
  String get cabinJournalAll => 'すべての日記';

  @override
  String get cabinJournalEmptyTitle => 'このルートのノートはまだありません';

  @override
  String get cabinJournalEmptyBody => '右上の「日記を書く」から、集中で歩いた山道を記録しましょう。';

  @override
  String get cabinJournalValidation => '日記のタイトルと本文を入力してください';

  @override
  String cabinJournalRouteLink(String route) {
    return 'ルート：$route →';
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
  String get cabinPhotoPresetMeadow => '武功山の草原';

  @override
  String get cabinPhotoPresetValley => '谷の秋林';

  @override
  String get cabinPhotoPresetSnowline => '雪線の礫地';

  @override
  String get cabinPhotoPresetFir => 'モミの朝霧';

  @override
  String cabinPhotoTitleCount(int count) {
    return '山野アルバム ($count)';
  }

  @override
  String get cabinPhotoSubtitle => '旅の写真 · 記憶の一枚';

  @override
  String get cabinPhotoBackToAlbum => 'アルバムに戻る';

  @override
  String get cabinPhotoAddNew => '写真を飾る';

  @override
  String get cabinFieldPhotoScene => '写真の風景を選ぶ';

  @override
  String get cabinFieldLocation => '場所の記録';

  @override
  String get cabinPhotoLocationPlaceholder => '例：四姑娘山 · 長坪溝';

  @override
  String get cabinFieldElevation => '標高 (m)';

  @override
  String get cabinFieldCaption => '写真のキャプション';

  @override
  String get cabinPhotoCaptionPlaceholder => 'この写真の風景と時刻を書き留めて…';

  @override
  String get cabinPhotoSave => '旅の写真に飾る';

  @override
  String get cabinPhotoBackToList => '← 写真一覧に戻る';

  @override
  String get cabinPhotoRemove => '写真を外す';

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
    return '所属ルート：$route →';
  }

  @override
  String get cabinPhotoEmptyTitle => '旅の写真はまだありません';

  @override
  String get cabinPhotoEmptyBody => '右上の「写真を飾る」から、道中で切り取った山野の光を集めましょう。';

  @override
  String get cabinPhotoValidation => '撮影場所と写真のキャプションを入力してください';

  @override
  String get cozyFurnitureTypeWardrobe => '木のワードローブ';

  @override
  String get cozyFurnitureTypeDrawer => '三段引き出しチェスト';

  @override
  String get cozyFurnitureTypeDeskDiary => '机と日記帳';

  @override
  String get cozyFurnitureTypeBed => '快適なシングルベッド';

  @override
  String get cozyFurnitureTypeLamp => '暖光ランプ';

  @override
  String get cozyFurnitureTypePlant => 'モンステラの鉢植え';

  @override
  String get cozyFurnitureTypeRug => '幾何学の織りラグ';

  @override
  String get cozyRoomProfileLoadFailed => '寝室データを読み込めませんでした';

  @override
  String get cozyRoomFurnitureLoadFailed => '家具データを読み込めませんでした';

  @override
  String cozyRoomSelected(String name) {
    return '$nameを選択しました';
  }

  @override
  String get cozyFurnitureFallback => '家具';

  @override
  String get cozyFeedbackWardrobe => 'クローゼットを開いて着替え ✨';

  @override
  String get cozyFeedbackDrawer => '引き出しのコレクションを覗く ✨';

  @override
  String get cozyFeedbackDiary => '日記を開く ✎';

  @override
  String get cozyFeedbackBed => 'ふかふかの枕～';

  @override
  String get cozyFeedbackPlant => '緑が生き生きしています';

  @override
  String get cozyFeedbackRug => '暖色の幾何学ラグ';

  @override
  String get cozyCharacterLineHappy => '今日はいい気分！';

  @override
  String get cozyCharacterLineOutfit => 'クローゼットで服を替えよう';

  @override
  String get cozyCharacterLineDiary => '日記も忘れずにね';

  @override
  String get cozyFeedbackActionFailed => '操作に失敗しました。もう一度お試しください';

  @override
  String get cozyFeedbackMoved => '移動しました';

  @override
  String get cozyFeedbackOutOfBounds => '部屋のグリッドの中にだけ移動できます';

  @override
  String get cozyFeedbackOccupied => 'ここには家具があります。別の場所を選んでください';

  @override
  String get cozyFeedbackNotFound => 'この家具は見つかりません';

  @override
  String get cozyFeedbackFlipped => '向きを変えました';

  @override
  String get cozyFeedbackLayoutReset => '初期レイアウトに戻しました';

  @override
  String get cozyFeedbackLampOn => '暖光ランプをつけました';

  @override
  String get cozyFeedbackLampOff => '暖光ランプを消しました';

  @override
  String get cozySceneLoading => 'シーンを読み込み中…';

  @override
  String get cozySceneLoadFailed => 'シーンの素材を読み込めませんでした';

  @override
  String cozySceneSemanticsLabel(String items) {
    return 'CozyRoom 寝室シーン：$items';
  }

  @override
  String cozySceneSemanticsJoin(String leading, String last) {
    return '$leadingと$last';
  }

  @override
  String get cozySceneSemanticsSeparator => '、';

  @override
  String get cozySceneFurnitureWardrobe => '木のワードローブ';

  @override
  String get cozySceneFurnitureDeskDiary => '机の日記';

  @override
  String get cozySceneFurnitureDrawer => '引き出し棚';

  @override
  String get cozySceneFurnitureBed => 'ベッド';

  @override
  String get cozySceneFurnitureLamp => '暖光ランプ';

  @override
  String get cozySceneFurniturePlant => '観葉植物';

  @override
  String get cozySceneFurnitureRug => 'ラグ';

  @override
  String get cozySceneInteractiveSemantics => 'CozyRoom 操作できる寝室シーン';

  @override
  String cozySceneFurnitureLampOn(String name) {
    return '$name、点灯中';
  }

  @override
  String cozySceneFurnitureLampOff(String name) {
    return '$name、消灯中';
  }

  @override
  String get cozySceneCharacter => '寝室のキャラクター';

  @override
  String get cozyChestEmpty => '開けられる宝箱がありません。集中セッションを完了すると獲得できます。';

  @override
  String get cozyChestFailed => '宝箱を開けられませんでした。もう一度お試しください。';

  @override
  String get cozyChestOpen => '宝箱を開ける';

  @override
  String get cozyChestTitle => 'サプライズ宝箱を開ける';

  @override
  String get cozyChestSubtitle => 'まじめに暮らすあなたへ、ささやかなご褒美';

  @override
  String cozyChestCoins(int coins) {
    return '+$coins コイン';
  }

  @override
  String get cozyChestWallet => '寝室の財布に入れました';

  @override
  String get cozyChestNewCollectible => '新しいコレクションも解放されました';

  @override
  String get cozyChestClaim => '受け取る';

  @override
  String get cozyCollectiblesTitle => '寝室のコレクション';

  @override
  String get cozyCollectiblesSubtitle => '引き出しの秘蔵と山行の記念 · 閲覧のみ';

  @override
  String get cozyCollectiblesLoadFailed => 'コレクションを読み込めませんでした';

  @override
  String get cozyCollectiblesTrail => '山行の記念';

  @override
  String get cozyCollectiblesProgressTitle => 'コレクションの進捗';

  @override
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  ) {
    return '寝室 $cozyOwned/$cozyTotal · 山行 $trailOwned/$trailTotal';
  }

  @override
  String get cozyCollectiblesCozyUnlockHint => 'コインで解放できます';

  @override
  String get cozyCollectiblesTrailSectionHint => 'ルート完了後の閲覧専用コレクション';

  @override
  String get cozyCollectibleOwned => '獲得済み';

  @override
  String get cozyCollectibleLocked => '未獲得';

  @override
  String cozySouvenirSemantics(String name, String state) {
    return '$name、$state、山行の記念、閲覧のみ';
  }

  @override
  String get cozySouvenirLockedTitle => '未獲得の記念品';

  @override
  String cozySouvenirUnlockHint(String route) {
    return '「$route」を歩き切ると解放';
  }

  @override
  String cozySouvenirLockedBody(String route) {
    return '「$route」を歩き切ると、この記念品が山行の記念に加わります。';
  }

  @override
  String get cozyCollectibleReadOnly => '閲覧のみ';

  @override
  String cozyCollectibleSemanticsUnlocked(String name) {
    return '$name、解放済み';
  }

  @override
  String cozyCollectibleSemanticsPrice(String name, int price) {
    return '$name、$price コインで解放';
  }

  @override
  String cozyCollectiblePrice(int price) {
    return '$price コインで解放';
  }

  @override
  String cozyCollectibleBalance(int coins) {
    return '残高 $coins';
  }

  @override
  String get cozyCollectibleKeep => 'しまう';

  @override
  String cozyCollectibleUnlockFor(int price) {
    return '$price コインで解放する';
  }

  @override
  String cozyCollectibleCoinsShort(int price) {
    return 'コイン不足（$price）';
  }

  @override
  String cozyCollectibleUnlockedToast(String name) {
    return '$nameを解放しました';
  }

  @override
  String get cozyCollectibleAlreadyUnlocked => 'このコレクションは解放済みです';

  @override
  String get cozyCollectibleInsufficientCoins => 'コインが足りません。もう少し貯めましょう';

  @override
  String get cozyCollectibleNotFound => 'このコレクションは見つかりません';

  @override
  String get cozyCollectibleUnlockFailed => '解放に失敗しました。もう一度お試しください';

  @override
  String get cozyBaseTitle => '拠点';

  @override
  String get cozyBaseImmersiveOpen => '部屋を没入表示';

  @override
  String get cozyBaseMenuOpen => '拠点のメニューを開く';

  @override
  String get cozyBaseRoomTitle => 'わたしの部屋';

  @override
  String get cozyBaseEditTitle => '部屋を飾る';

  @override
  String get cozyBaseImmersiveClose => '没入表示を終了';

  @override
  String get cozyBaseBuildClose => '配置モードを終了';

  @override
  String get cozyBaseResetCamera => '視点をリセット';

  @override
  String get cozyBaseSelectFurniture => '家具を選んでください';

  @override
  String get cozyBaseBuildHintNone => '家具をタップすると、グリッド移動や向きの切り替えができます。';

  @override
  String get cozyBaseBuildHintSelected => '床のグリッドをタップして家具を移動します。';

  @override
  String get cozyBaseFlip => '向きを変える';

  @override
  String get cozyBaseOverlayUnavailable => 'アプリの拠点画面からご利用ください';

  @override
  String get cozyBaseArchiveUnavailable => '下部ナビの「足跡」から開いてください';

  @override
  String get cozyBaseExploreUnavailable => '下部ナビから「探索」を選んでください';

  @override
  String get cozyBaseFocusUnavailable => '下部ナビの「旅」に戻って集中を始めてください';

  @override
  String get cozyBaseResetConfirmTitle => '寝室の初期レイアウトに戻しますか？';

  @override
  String get cozyBaseResetConfirmBody => '家具の位置・向き・ランプの状態が初期値に戻ります。';

  @override
  String get cozyBaseResetConfirmAction => '初期に戻す';

  @override
  String get cozyWardrobeTitle => 'わたしのクローゼット';

  @override
  String get cozyWardrobeSubtitle => 'リアルタイムプレビュー · 着替えは寝室に自動反映';

  @override
  String get cozyWardrobeCategoryLabel => 'カテゴリ';

  @override
  String get cozyWardrobeCategoryHat => '帽子';

  @override
  String get cozyWardrobeCategoryHair => 'ヘア';

  @override
  String get cozyWardrobeCategoryTop => 'トップス';

  @override
  String get cozyWardrobeCategoryBottom => 'ボトムス';

  @override
  String cozyWardrobeWearing(String name) {
    return '$name、着用中';
  }

  @override
  String cozyWardrobeEquipped(String name) {
    return '$nameに着替えました';
  }

  @override
  String get cozyWardrobeUpdateFailed => '着替えに失敗しました。もう一度お試しください';

  @override
  String get cozyWardrobeLoadFailed => '衣装を読み込めませんでした';

  @override
  String get cozyBaseRecentTitle => '最近の拾光';

  @override
  String get cozyBaseCollectionTitle => 'わたしの陳列';

  @override
  String get cozyBaseCollectionBook => 'コレクション帳';

  @override
  String get cozyBaseArchiveFooter => '旅の記録は「足跡」でご覧ください';

  @override
  String get cozyBaseRecentEmptyTitle => '旅の記録はまだありません';

  @override
  String get cozyBaseRecentEmptyBody => '集中を1回終えると、日記・写真・出会いがここに並びます。';

  @override
  String get cozyBaseMetricSouvenir => '記念品';

  @override
  String get cozyBaseUnitSouvenir => '点';

  @override
  String get cozyBaseNoteSouvenir => 'ルート完了で獲得';

  @override
  String get cozyBaseMetricEncounter => '出会いのポストカード';

  @override
  String get cozyBaseUnitEncounter => '枚';

  @override
  String get cozyBaseNoteEncounter => '道中で出会う風景';

  @override
  String get cozyBaseMetricAchievement => '実績';

  @override
  String get cozyBaseNoteAchievement => '一歩ずつ響いています';

  @override
  String get cozyBaseMetricPhotoJournal => '写真と手帳';

  @override
  String cozyBasePhotoJournalUnit(int count) {
    return '枚 · $count 件';
  }

  @override
  String get cozyBaseNotePhotoJournal => 'すべて足跡で見る';

  @override
  String get cozyBaseFirstTrail => 'ルートを選ぶ';

  @override
  String get cozyBaseStartFocus => '今日の集中を始める';

  @override
  String get cozyBasePanelCollapse => '最近の拾光と陳列パネルを閉じる';

  @override
  String get cozyBasePanelExpand => '最近の拾光と陳列パネルを開く';

  @override
  String get cozyBaseRecentDateUnknown => '時刻未定';

  @override
  String cozyBaseRecentSemantics(String kind, String title, String date) {
    return '$kind：$title、$date';
  }

  @override
  String get cozyBaseRecentFallbackRoute => '旅のコレクション';

  @override
  String get cozyBaseLoadPartial => '一部の旅コンテンツを読み込めていません。現在のコレクションを表示しています。';

  @override
  String get cozyBaseRecentJournal => '旅の手帳';

  @override
  String get cozyBaseRecentPhoto => '道中の写真';

  @override
  String get cozyMenuTitle => '寝室拠点のショートカット';

  @override
  String get cozyMenuSubtitle => 'CozyRoom の寝室機能と FocusTrail の拠点機能はここから開けます。';

  @override
  String get cozyMenuSectionCozy => 'わたしの寝室';

  @override
  String get cozyMenuWardrobeSubtitle => '髪型・帽子・服を変える';

  @override
  String get cozyMenuCollectiblesSubtitle => '秘蔵を見る・コレクションを解放';

  @override
  String get cozyMenuDiarySubtitle => '今日の小さな幸せを記す';

  @override
  String get cozyMenuFurnitureTitle => '家具リスト';

  @override
  String get cozyMenuFurnitureSubtitle => 'キーボードとスクリーンリーダー向けの入口';

  @override
  String get cozyMenuResetTitle => '寝室の初期レイアウトに戻す';

  @override
  String get cozyMenuResetSubtitle => 'すべての家具を初期位置に戻します';

  @override
  String get cozyMenuSectionTrail => 'FocusTrail の拠点機能';

  @override
  String get cozyMenuJournalSubtitle => '旅の記録を文字で';

  @override
  String get cozyMenuPhotoTitle => '旅の写真';

  @override
  String get cozyMenuPhotoSubtitle => '足跡にある旅の写真';

  @override
  String get cozyMenuSouvenirTitle => '記念品コレクション';

  @override
  String get cozyMenuSouvenirSubtitle => 'ルート完了後のコレクション';

  @override
  String get cozyMenuEncounterTitle => '出会いのポストカード帳';

  @override
  String get cozyMenuEncounterSubtitle => '道中の生きものと風景の出会い';

  @override
  String get cozyMenuAchievementTitle => '実績図鑑';

  @override
  String get cozyMenuAchievementSubtitle => '集中と旅の実績';

  @override
  String get cozyMenuHandbookTitle => '拠点の記録';

  @override
  String get cozyMenuHandbookSubtitle => 'ニックネーム・累計集中・距離・拠点レベル';

  @override
  String get cozyMenuArchiveTitle => '足跡アーカイブ';

  @override
  String get cozyMenuArchiveSubtitle => 'メニューを閉じて足跡タブを開く';

  @override
  String get cozyMenuShowLabels => '家具ラベルを表示';

  @override
  String get cozyMenuShowLabelsSubtitle => 'シーンに家具名を表示';

  @override
  String cozyMenuFurniturePosition(int x, int y) {
    return '位置 $x, $y';
  }

  @override
  String get cozyDiaryTitle => '暮らしの日記';

  @override
  String get cozyDiarySubtitle => '暮らしの記録と山行の日記 · 閲覧のみ';

  @override
  String get cozyDiaryTrail => '山行の日記';

  @override
  String get cozyDiaryLoadFailed => '日記を読み込めませんでした';

  @override
  String get cozyDiaryWriteNew => '暮らしの日記を書く';

  @override
  String get cozyDiaryFilterAll => 'すべて';

  @override
  String get cozyDiaryAllRoutes => 'すべてのルート';

  @override
  String get cozyDiaryDateUnknown => '日付不明';

  @override
  String get cozyDiaryReadOnlyNote => '山行の日記はここでは閲覧のみです。元のページで管理してください。';

  @override
  String get cozyDiaryNewTitle => '新しい日記を書く';

  @override
  String get cozyDiaryEditTitle => '日記を編集';

  @override
  String get cozyDiaryEditorSubtitle => '本文は必須です。タイトルが空のときは「無題の記録」になります';

  @override
  String get cozyDiaryFieldTitle => 'タイトル';

  @override
  String get cozyDiaryTitlePlaceholder => '無題の記録';

  @override
  String get cozyDiaryFieldContent => '今日あったこと';

  @override
  String get cozyDiaryContentPlaceholder => '残しておきたい小さなことを書きましょう…';

  @override
  String get cozyDiarySave => '日記を保存';

  @override
  String get cozyDiarySaveHint => '本文を書いてから保存してください';

  @override
  String get cozyDiarySavedToast => '日記を保存しました';

  @override
  String get cozyDiaryUpdatedToast => '日記を更新しました';

  @override
  String get cozyDiarySaveFailedToast => '保存に失敗しました。もう一度お試しください';

  @override
  String get cozyDiaryDeleteConfirmTitle => 'この日記を削除しますか？';

  @override
  String cozyDiaryDeleteConfirmBody(String title) {
    return '「$title」は削除すると元に戻せません。';
  }

  @override
  String get cozyDiaryDeletedToast => '日記を削除しました';

  @override
  String get cozyDiaryDeleteFailedToast => '削除に失敗しました。もう一度お試しください';

  @override
  String get cozyDiaryEmptyTrailTitle => '山行の日記はまだありません';

  @override
  String get cozyDiaryEmptyTitle => 'このタブにはまだ日記がありません';

  @override
  String get cozyDiaryEmptyTrailBody => '集中の旅は山行の日記ページで記録します';

  @override
  String get cozyDiaryEmptyBody => '今日の部屋のできごとを書きましょう';

  @override
  String get cozyDiaryWriteShort => '日記を書く';

  @override
  String cozyDiaryCozyCardSemantics(String title, String mood) {
    return '$title、$mood、暮らしの日記を編集';
  }

  @override
  String cozyDiaryTrailCardSemantics(String title, String mood) {
    return '$title、山行の日記、$mood、閲覧のみ';
  }

  @override
  String cozyDiaryDeleteLabel(String title) {
    return '$titleを削除';
  }

  @override
  String get cozyDiaryMoodHappy => 'うれしい';

  @override
  String get cozyDiaryMoodCalm => 'おだやか';

  @override
  String get cozyDiaryMoodInspired => 'ひらめき';

  @override
  String get cozyDiaryMoodJoy => '小さな幸せ';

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
  String get posterPartyFailed => '記念フォトを作成できませんでした';

  @override
  String posterPostcardCollector(String nickname) {
    return '採集者：$nickname';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get posterPostcardFailed => 'ポストカードを作成できませんでした';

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
  String get cozyCollectibleRocketName => 'ローポリロケット';

  @override
  String get cozyCollectibleRocketCategory => '机の置物';

  @override
  String get cozyCollectibleRocketDescription =>
      '赤と白の幾何学的な小さなロケット。引き出しの一段目にしまっておいた子ども時代の夢。';

  @override
  String get cozyCollectibleCatName => '幾何学の招き猫';

  @override
  String get cozyCollectibleCatCategory => '幸運のお守り';

  @override
  String get cozyCollectibleCatDescription =>
      '六つの三角面で組んだ乳白色の子猫。いつも静かに寝室を見つめている。';

  @override
  String get cozyCollectibleVinylName => '快晴のレコード';

  @override
  String get cozyCollectibleVinylCategory => '音楽の記憶';

  @override
  String get cozyCollectibleVinylDescription =>
      'ジャケットには斜め45度の波のライン。夜にランプの灯りで聴くのが似合う。';

  @override
  String get cozyCollectibleCameraName => 'レトロなフィルムカメラ';

  @override
  String get cozyCollectibleCameraCategory => '旅の記念';

  @override
  String get cozyCollectibleCameraDescription =>
      'コーラルオレンジの低ポリカメラ。日々の良い天気を記録してくれる。';

  @override
  String get cozyCollectibleGlobeName => 'クリスタルスノードーム';

  @override
  String get cozyCollectibleGlobeCategory => '不思議な小物';

  @override
  String get cozyCollectibleGlobeDescription => '振ると幾何学の雪が舞う小さなガラス玉。';

  @override
  String get cozyCollectibleTrophyName => '陽だまりの小さな金杯';

  @override
  String get cozyCollectibleTrophyCategory => '達成のバッジ';

  @override
  String get cozyCollectibleTrophyDescription => '毎日きちんと気分を記録して、部屋を整えるあなたへ。';

  @override
  String get cozyCollectibleCactusName => 'ミニサボテン';

  @override
  String get cozyCollectibleCactusCategory => '植物標本';

  @override
  String get cozyCollectibleCactusDescription =>
      '土の鉢に収まった低ポリの小さな棘の玉。水やりはほとんど要らない。';

  @override
  String get cozyCollectibleCompassName => '真鍮のコンパス';

  @override
  String get cozyCollectibleCompassCategory => '探検コレクション';

  @override
  String get cozyCollectibleCompassDescription => 'どこへ行っても、針は心地よいわが家へ連れ戻してくれる。';

  @override
  String get cozyOutfitHatNone => '帽子なし';

  @override
  String get cozyOutfitHatBeanieCoral => 'コーラルのニット帽';

  @override
  String get cozyOutfitHatCapSky => '快晴のキャップ';

  @override
  String get cozyOutfitHatCrownGold => 'ミニ王冠';

  @override
  String get cozyOutfitHatBeretMint => 'ミントのベレー帽';

  @override
  String get cozyOutfitHairBobBrown => '栗色のボブ';

  @override
  String get cozyOutfitHairSunnyBlonde => '陽だまりの金髪';

  @override
  String get cozyOutfitHairInkBlack => '漆黒のショート';

  @override
  String get cozyOutfitHairBerryPink => 'ベリーピンク';

  @override
  String get cozyOutfitTopCoral => '鮮やかコーラル';

  @override
  String get cozyOutfitTopSky => '快晴ブルーのパーカー';

  @override
  String get cozyOutfitTopSunny => 'レモンクリームのシャツ';

  @override
  String get cozyOutfitTopMint => 'フレッシュミント';

  @override
  String get cozyOutfitTopLavender => 'タロウパープルのニット';

  @override
  String get cozyOutfitBottomDenim => '定番デニム';

  @override
  String get cozyOutfitBottomCharcoal => 'ミニマルチャコール';

  @override
  String get cozyOutfitBottomKhaki => 'ウォームサンドのカーキ';

  @override
  String get cozyOutfitBottomCream => 'クリームホワイト';

  @override
  String planReminderTitle(String tag) {
    return '🌿 出発時間です · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分。タップして集中を始めましょう。';
  }

  @override
  String get cozyDiaryUntitled => '無題のメモ';

  @override
  String focusMomentWhisper(String place) {
    return '$placeでひと休み · 一枚撮って、数行綴った（セッション後に見られます）';
  }
}
