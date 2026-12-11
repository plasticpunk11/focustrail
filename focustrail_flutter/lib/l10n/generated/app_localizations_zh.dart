// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'FocusTrail';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonClose => '关闭';

  @override
  String get commonBack => '返回';

  @override
  String get commonRetry => '重试';

  @override
  String get commonLoading => '加载中';

  @override
  String get commonPleaseSelect => '请选择';

  @override
  String get commonOptions => '选项';

  @override
  String commonDangerousAction(String label) {
    return '$label（危险操作）';
  }

  @override
  String get tabHome => '旅程';

  @override
  String get tabExplore => '探索';

  @override
  String get tabSchedule => '日程';

  @override
  String get tabCabin => '基地';

  @override
  String get tabArchive => '足迹';

  @override
  String get focusDefaultTagName => '专注';

  @override
  String get notificationFocusTargetTitle => 'FocusTrail · 本程目标已达成';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '已完成 $minutes 分钟专注，点击结算或继续前行。';
  }

  @override
  String notificationPlanReminderTitle(String title) {
    return '🌿 该出发了 · $title';
  }

  @override
  String get notificationPlanReminderTitleUntitled => '🌿 该出发了';

  @override
  String notificationPlanReminderBody(String title, int minutes) {
    return '$title · $minutes 分钟，点按开始专注。';
  }

  @override
  String notificationPlanReminderBodyUntitled(int minutes) {
    return '$minutes 分钟，点按开始专注。';
  }

  @override
  String get commonReset => '重置';

  @override
  String get commonAll => '全部';

  @override
  String get exploreLoadingRoutes => '正在加载路线…';

  @override
  String get exploreSearchHint => '搜索路线、山脉或地区...';

  @override
  String get exploreClearSearch => '清空搜索';

  @override
  String exploreSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 条路线',
    );
    return '$_temp0';
  }

  @override
  String exploreSearchAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此区域 $count 条路线',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilter => '筛选';

  @override
  String exploreFilterWithCount(int count) {
    return '筛选 ($count)';
  }

  @override
  String get exploreNoResults => '没有符合条件的路线，试试调整筛选或搜索词。';

  @override
  String get exploreFilterTitle => '筛选与图例';

  @override
  String get exploreRegion => '地区';

  @override
  String get exploreRegionAll => '全部地区';

  @override
  String get exploreRegionChina => '中国境内';

  @override
  String get exploreRegionIntl => '海外经典';

  @override
  String get exploreDifficulty => '难度等级';

  @override
  String get exploreDifficultyEasy => '入门 1-2★';

  @override
  String get exploreDifficultyMid => '进阶 3★';

  @override
  String get exploreDifficultyHard => '挑战 4-5★';

  @override
  String get exploreAccess => '解锁方式';

  @override
  String get explorePriceFree => '免费路线';

  @override
  String get explorePricePaid => '精品 / Pro';

  @override
  String get exploreLegendCompleted => '已完成路线';

  @override
  String get exploreLegendPending => '待探索轨迹';

  @override
  String get exploreLegendStartFinish => '▲ 起点 · ✓ 抵达';

  @override
  String exploreViewRoutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 条路线',
    );
    return '$_temp0';
  }

  @override
  String exploreRouteNotFound(String routeId) {
    return '未找到路线 $routeId';
  }

  @override
  String exploreFocusPaceHint(int meters) {
    return '每专注 1 分钟前进 $meters 米 · 可分多次完成，进度自动保存';
  }

  @override
  String exploreBestSeason(String season) {
    return '最佳季节：$season';
  }

  @override
  String get exploreTrailPreview => '真实轨迹预览';

  @override
  String get exploreTapToLocate => '点节点定位';

  @override
  String exploreMilestonesCount(int count) {
    return '沿途里程碑 ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '封面照片：$credit';
  }

  @override
  String get exploreTotalFocus => '全程累计专注';

  @override
  String get exploreRealDistance => '真实长度';

  @override
  String exploreDifficultySemantics(int difficulty) {
    return '难度 $difficulty / 5';
  }

  @override
  String exploreDifficultyValue(String label) {
    return '难度 · $label';
  }

  @override
  String get difficultyEasy1 => '轻松';

  @override
  String get difficultyEasy2 => '入门';

  @override
  String get difficultyModerate => '适中';

  @override
  String get difficultyHard => '挑战';

  @override
  String get difficultyExtreme => '极限';

  @override
  String get exploreLockedMapHint => '未解锁路线仅展示起点预览';

  @override
  String get exploreGoUnlock => '去解锁';

  @override
  String get exploreMyProgress => '我的进度';

  @override
  String exploreHikeProgressSemantics(String percent) {
    return '徒步进度 $percent%';
  }

  @override
  String exploreRemainingDistance(String distance) {
    return '剩余 $distance';
  }

  @override
  String exploreTotalDistance(String km) {
    return '总长 $km km';
  }

  @override
  String exploreSessionStats(String focus, int distractions, int abandons) {
    return '累计专注 $focus · 分心 $distractions 次 · 放弃 $abandons 次';
  }

  @override
  String get exploreMilestoneStart => '起点';

  @override
  String get exploreMilestoneFinish => '终点';

  @override
  String get exploreMilestoneNext => '下一站';

  @override
  String exploreMilestoneSemantics(String name, String distance) {
    return '$name，$distance';
  }

  @override
  String explorePreTripNotice(String notice) {
    return '行前提示：$notice';
  }

  @override
  String get exploreUnlockPro => 'Pro 会员免费解锁';

  @override
  String exploreUnlockPrice(String price) {
    return '解锁此路线 ¥$price';
  }

  @override
  String get exploreHikeAgain => '再次徒步（重走此路）';

  @override
  String get exploreResumeFromCheckpoint => '从断点继续出发';

  @override
  String get exploreStartFromHere => '从这里出发';

  @override
  String get exploreUpgradePro => '升级 Pro';

  @override
  String get explorePauseLimitNotice =>
      '免费版最多同时搁置 3 条路线，请先完成或恢复一条搁置路线，或升级 Pro 解锁无限搁置。';

  @override
  String get homeOpenSettings => '打开设置';

  @override
  String get homeSeasonal => '时令策展';

  @override
  String get homeSwipeMore => '左右滑动 ›';

  @override
  String get homeEditorsPicks => '编辑精选 · 世界路线';

  @override
  String get homeAllMore => '全部 ›';

  @override
  String get homeByMood => '按心境挑选';

  @override
  String get homeWorldRoutes => '世界路线 · 慢慢逛';

  @override
  String get homeTotalMileage => '累计里程';

  @override
  String get homeFinishedJourneys => '完成旅程';

  @override
  String get homeExplorableRoutes => '可探索路线';

  @override
  String get homeJourneyCountUnit => '条';

  @override
  String get homeRouteCountUnit => '条';

  @override
  String homeDifficultyShort(int difficulty) {
    return '难度 $difficulty';
  }

  @override
  String get homeGoalDone => '今日目标已达成，剩下的都是额外收获。';

  @override
  String homeGoalLeftLate(int minutes) {
    return '还差 $minutes 分钟，夜深了，明天继续也好。';
  }

  @override
  String homeGoalLeftMorning(Object minutes) {
    return '还差 $minutes 分钟，上午正是专注的好时候。';
  }

  @override
  String homeGoalLeftAfternoon(Object minutes) {
    return '还差 $minutes 分钟，下午有空就出发。';
  }

  @override
  String homeGoalLeftEvening(Object minutes) {
    return '还差 $minutes 分钟，晚上有空随时出发。';
  }

  @override
  String get homeTodayFocus => '今日专注';

  @override
  String homeStreakDays(int days) {
    return '连续 $days 天';
  }

  @override
  String homeGoalMinutes(int goal) {
    return '/ $goal 分';
  }

  @override
  String homeScheduleSummary(int count, int done) {
    return '今日日程 · $count 项 · 完成 $done';
  }

  @override
  String homeNextSchedule(String title, String time) {
    return '下一项 · $title · $time';
  }

  @override
  String get homeDepart => '出发';

  @override
  String get homeViewSchedule => '查看日程 ›';

  @override
  String homeCurrentTrek(String region) {
    return '正在进行 · $region';
  }

  @override
  String get homeStartJourney => '开始一段旅程';

  @override
  String get homeStartJourneySubtitle => '挑选一条世界路线，马上出发';

  @override
  String get homePartySemantics => '结伴徒步，发起组队';

  @override
  String get homePartyTitle => '结伴徒步';

  @override
  String get homePartySubtitle => '拉上好友，一起走一段路 · 最多 4 人';

  @override
  String get homePartyCreate => '发起';

  @override
  String homeRouteMeta(String km, int difficulty) {
    return '$km km · 难度 $difficulty';
  }

  @override
  String get homeEditorsNote => '—— 编辑手记';

  @override
  String get homeOrphanSnapshotTitle => '发现无法恢复的未结算记录';

  @override
  String homeOrphanSnapshotBody(String routeId) {
    return '该路线已从目录中移除（$routeId），记录不再可恢复，可清理后继续。';
  }

  @override
  String get homeOrphanSnapshotDiscard => '清理记录';

  @override
  String homePendingFocusDetected(String route) {
    return '检测到未结算专注：$route';
  }

  @override
  String homePendingFocusMinutes(int minutes) {
    return '已记录 $minutes 分钟';
  }

  @override
  String get homeDiscard => '丢弃';

  @override
  String get homeDiscardPendingSemantics => '丢弃未结算专注';

  @override
  String get homeResumeTimer => '恢复计时';

  @override
  String get homeDiscardPendingTitle => '丢弃未结算专注';

  @override
  String homeDiscardPendingMessage(Object minutes) {
    return '确认丢弃？已记录的 $minutes 分钟不会计入旅程。';
  }

  @override
  String get homeSeason1Kicker => '时令策展 · 立冬';

  @override
  String get homeSeason1Title => '去看今冬第一场雪线';

  @override
  String get homeSeason1Desc => '冷空气南下，雪线正悄悄降低。';

  @override
  String get homeSeason2Kicker => '时令策展 · 深秋';

  @override
  String get homeSeason2Title => '去山里捡一片红叶';

  @override
  String get homeSeason2Desc => '层林尽染，一年里最浓的秋天。';

  @override
  String get homeSeason3Kicker => '时令策展 · 春日';

  @override
  String get homeSeason3Title => '去看漫山草甸返青';

  @override
  String get homeSeason3Desc => '雪线退去，草甸与云海次第醒来。';

  @override
  String get homeSeason4Kicker => '时令策展 · 夏日';

  @override
  String get homeSeason4Title => '去火山口等一场日出';

  @override
  String get homeSeason4Desc => '七月开山，黎明前登上剑峰。';

  @override
  String get homeMoodCloudSea => '云海之上';

  @override
  String get homeMoodPilgrimage => '朝圣长线';

  @override
  String get homeMoodSnowline => '雪线挑战';

  @override
  String get homeMoodDayHike => '一日山野';

  @override
  String get homeQuote1 => '行到水穷处，坐看云起时。';

  @override
  String get homeQuote2 => '会当凌绝顶，一览众山小。';

  @override
  String get homeQuote3 => '路漫漫其修远兮，吾将上下而求索。';

  @override
  String get homeQuote4 => '山就在那里。';

  @override
  String get homeQuote5 => '心远地自偏。';

  @override
  String get homeQuote6 => '一蓑烟雨任平生。';

  @override
  String get homeQuote7 => '采菊东篱下，悠然见南山。';

  @override
  String get homeQuote8 => '我见青山多妩媚。';

  @override
  String get homeQuote9 => '千里之行，始于足下。';

  @override
  String get homeQuote10 => '不积跬步，无以至千里。';

  @override
  String get homeQuote11 => '慢下来，才看得见风景。';

  @override
  String get homeQuote12 => '山不向我走来，我便向山走去。';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSubtitle => '界面与内容的显示语言';

  @override
  String get settingsLanguageFollowSystemHint => '跟随设备语言自动匹配';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageZhHant => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageJa => '日本語';

  @override
  String get settingsDefaultNickname => '山行者';

  @override
  String get storyComingSoon => '叙事筹备中';

  @override
  String get storyComingSoonHint => '这条路线的手记与照片文案仍在筹备，完成后会随更新自动补齐。';

  @override
  String focusSessionsToday(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日 $count 次专注',
    );
    return '$_temp0';
  }

  @override
  String get commonDone => '完成';

  @override
  String get commonNext => '下一步';

  @override
  String get commonPrevious => '上一步';

  @override
  String get commonAdd => '添加';

  @override
  String get commonGotIt => '知道了';

  @override
  String get commonShare => '分享';

  @override
  String get commonExpand => '展开';

  @override
  String get commonCollapse => '收起';

  @override
  String commonElevationMeters(int meters) {
    return '海拔 ${meters}m';
  }

  @override
  String get focusSessionTimerHintCountdown => '设定目标时长，走完自动结算';

  @override
  String get focusSessionTimerHintCountup => '不设目标，自由心流，随时停下结束';

  @override
  String get focusSessionTimerHintPomodoro => '按固定节奏行军与歇脚，循环推进';

  @override
  String get focusSessionCloseDeparture => '关闭出发配置';

  @override
  String get focusSessionReady => '准备踏上山路';

  @override
  String get focusSessionTimerMode => '计时模式';

  @override
  String focusSessionDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String focusSessionPomoPerRound(int minutes) {
    return '$minutes 分钟 / 轮';
  }

  @override
  String get focusSessionTimerCountdown => '倒计时';

  @override
  String get focusSessionTimerCountup => '正计时';

  @override
  String get focusSessionTimerPomodoro => '番茄';

  @override
  String get focusSessionCountupDescription =>
      '从 00:00 开始自由向上计时（单次上限 240 分钟），不被倒计时闹钟打断心流，随时点击「结束专注」按实际时长结算里程。';

  @override
  String get focusSessionTagsSection => '专注事务标签';

  @override
  String get focusSessionNewTag => '新建标签';

  @override
  String get focusSessionTagPlaceholder => '输入标签名（如：论文修改）';

  @override
  String get focusSessionDeveloperOptions => '开发者选项';

  @override
  String get focusSessionDistractionMonitor => '专注防分心监测';

  @override
  String focusSessionDistractionHint(int seconds) {
    return '切出超过 $seconds 秒将温和暂停计时';
  }

  @override
  String get focusSessionDistractionOffHint => '切出监测已关闭，不会自动暂停计时';

  @override
  String focusSessionRouteMeta(String distance, int difficulty, int days) {
    return '$distance km · 难度 $difficulty · 建议 $days 天';
  }

  @override
  String get focusSessionInviteTitle => '邀请好友一起';

  @override
  String get focusSessionInviteSubtitle => '选好路线后，拉朋友结伴同行';

  @override
  String get focusSessionInvite => '邀请';

  @override
  String focusSessionPomoFocus(int minutes) {
    return '行军 $minutes 分';
  }

  @override
  String focusSessionPomoBreak(int minutes) {
    return '歇脚 $minutes 分';
  }

  @override
  String focusSessionPomoRounds(int count) {
    return '× $count 轮';
  }

  @override
  String focusSessionPomoLongBreak(int minutes) {
    return '长歇 $minutes 分';
  }

  @override
  String get focusSessionPomoExplanation => '完成一轮行军自动进入歇脚，歇脚期间计时暂停、不产生行进里程。';

  @override
  String focusSessionTagSelected(String name) {
    return '$name，已选中';
  }

  @override
  String focusSessionMoreTags(int count) {
    return '更多 +$count';
  }

  @override
  String get focusSessionHoursMinutes => '小时:分钟';

  @override
  String get focusSessionDemoSpeedTitle => 'Demo 行进倍速体验';

  @override
  String get focusSessionDemoSpeedDescription =>
      '开启 60× 后 1 秒等于 1 分钟，便于快速体验里程碑奇遇';

  @override
  String get focusSessionDepart => '出发';

  @override
  String get focusSessionSoundWind => '山风';

  @override
  String get focusSessionSoundStream => '溪流';

  @override
  String get focusSessionSoundCampfire => '营火';

  @override
  String get focusSessionSoundRain => '细雨';

  @override
  String get focusSessionSoundBirds => '鸟鸣';

  @override
  String get focusSessionSoundFootsteps => '脚步';

  @override
  String get focusSessionSoundLeaves => '林叶';

  @override
  String get focusSessionSoundSnowWind => '风雪';

  @override
  String get focusSessionSoundCrickets => '夜虫';

  @override
  String get focusSessionRouteMissing => '路线不存在或已下架';

  @override
  String focusSessionMomentSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已记 $count 段随笔 · 拍下 $count 张照片',
    );
    return '$_temp0';
  }

  @override
  String focusSessionMomentAfterSession(String summary) {
    return '$summary（结束后可查看）';
  }

  @override
  String get focusSessionOvertime => '心流加班中';

  @override
  String focusSessionTargetMode(int minutes) {
    return '目标 $minutes 分钟';
  }

  @override
  String get focusSessionCountupMode => '自由正计时';

  @override
  String focusSessionPomodoroRound(int round, int cycles, String phase) {
    return '第 $round/$cycles 轮 · $phase';
  }

  @override
  String get focusSessionPhaseFocus => '行军';

  @override
  String get focusSessionPhaseShortBreak => '歇脚';

  @override
  String get focusSessionPhaseLongBreak => '长歇';

  @override
  String get focusSessionSprintFinish => '冲刺终点';

  @override
  String focusSessionNextStop(String name) {
    return '下一站 $name';
  }

  @override
  String focusSessionPartyTag(String tag) {
    return '$tag · 结伴同行';
  }

  @override
  String get focusSessionSelf => '我';

  @override
  String get focusSessionTeammateFallback => '队友';

  @override
  String get focusSessionMixer => '环境音混音';

  @override
  String get focusSessionMoreOptions => '更多选项';

  @override
  String focusSessionSpeedSemantics(int multiplier) {
    return 'Demo 倍速 $multiplier×，点击切换';
  }

  @override
  String get focusSessionPausedTitle => '已暂停行进';

  @override
  String get focusSessionPausedHint => '旅者正在原地休整，点击继续按钮恢复';

  @override
  String get focusSessionResume => '继续行进';

  @override
  String get focusSessionPause => '暂停';

  @override
  String get focusSessionEnd => '结束专注';

  @override
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  ) {
    return '已走 +$walked · 已行 $percent% · 剩余 $remaining';
  }

  @override
  String get focusSessionMixerTitle => '环境音混音台';

  @override
  String get focusSessionUnmute => '取消静音';

  @override
  String get focusSessionMuteAll => '全部静音';

  @override
  String focusSessionVolumeSemantics(String label) {
    return '$label 音量，百分比';
  }

  @override
  String focusSessionTargetReached(int minutes) {
    return '已达成 $minutes 分钟目标！';
  }

  @override
  String get focusSessionTargetPrompt => '旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。';

  @override
  String get focusSessionContinueOvertime => '继续心流前行';

  @override
  String get focusSessionCampAndSettle => '扎营并结算';

  @override
  String get focusSessionEndTitle => '本次先扎营休息？';

  @override
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  ) {
    return '本次「$tag」有效专注 $minutes 分钟（累计 $elapsed），将为你结算 $distance 行程并保存断点。';
  }

  @override
  String get focusSessionContinueFocus => '继续专注';

  @override
  String get focusSessionConfirmCamp => '确认扎营';

  @override
  String get focusSessionAbandonTitle => '提前扎营，保存本次进度';

  @override
  String get focusSessionAbandonMessage => '不必苛责自己：已走里程会完整保留在断点处，随时可以回来继续。';

  @override
  String get focusSessionSlideToCamp => '向右滑动确认扎营';

  @override
  String get focusSessionCampProgressSemantics => '扎营确认进度，百分比';

  @override
  String get focusSessionBackToFocus => '返回专注';

  @override
  String focusSessionPartyOnline(int count) {
    return '队友 $count 人在线';
  }

  @override
  String focusSessionPartyWalked(String km, String goal) {
    return '队伍已同走 $km km$goal';
  }

  @override
  String focusSessionPartyGoalRemainingMinutes(int remaining) {
    return ' · 目标还差 $remaining 分钟';
  }

  @override
  String focusSessionPartyGoalRemainingKm(String remaining) {
    return ' · 目标还差 $remaining km';
  }

  @override
  String focusSessionPartyGoalMinutes(int target) {
    return '队伍目标 · $target 分钟';
  }

  @override
  String focusSessionPartyGoalDoneMinutes(int done) {
    return '已完成 $done 分钟';
  }

  @override
  String focusSessionPartyGoalKm(String target) {
    return '队伍目标 · $target km';
  }

  @override
  String focusSessionPartyGoalDoneKm(String done) {
    return '已完成 $done km';
  }

  @override
  String focusSessionMilestoneReached(String name) {
    return '已抵达里程碑「$name」';
  }

  @override
  String focusSessionEncounterUnlocked(String title) {
    return '奇遇解锁：$title';
  }

  @override
  String focusSessionEncounterSubtitle(String name) {
    return '$name · 结束后可查看明信片';
  }

  @override
  String focusSessionSettleFailed(String error) {
    return '结算失败：$error';
  }

  @override
  String get focusSessionDefaultTag => '深度工作';

  @override
  String focusSessionAwayNotice(int seconds) {
    return '刚刚离开页面 $seconds 秒，已温和暂停，点击继续前行';
  }

  @override
  String get settlementDefaultTag => '静心探索';

  @override
  String get settlementOtherMoments => '这一程的其他拾光';

  @override
  String get settlementStoredInBag => '已收入行囊';

  @override
  String settlementEncounterPostcards(int count) {
    return '沿途奇遇明信片 ($count)';
  }

  @override
  String get settlementEncountersCollected => '已收入奇遇图鉴';

  @override
  String settlementTodayStats(int minutes, int days) {
    return '今日累计专注 $minutes 分钟 · 连续专注 $days 天';
  }

  @override
  String settlementPosterFailed(String error) {
    return '海报生成失败：$error';
  }

  @override
  String get settlementSaveCard => '保存卡片';

  @override
  String get settlementSavedToGallery => '已保存到相册';

  @override
  String settlementSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String settlementShareFailed(String error) {
    return '分享失败：$error';
  }

  @override
  String settlementShareText(String route, String distance) {
    return '$route · 本次行进 +$distance';
  }

  @override
  String get settlementArrived => '抵达路线终点';

  @override
  String get settlementCampRested => '今日扎营休息';

  @override
  String settlementCampHeader(String status, String tag) {
    return '$status · $tag';
  }

  @override
  String get settlementEffectiveFocus => '有效专注';

  @override
  String get settlementSessionDistance => '本次行进';

  @override
  String get settlementCumulativeProgress => '累计进度';

  @override
  String settlementProgressSemantics(String percent) {
    return '累计进度 $percent%';
  }

  @override
  String settlementWalkedKm(String km) {
    return '已走 $km km';
  }

  @override
  String settlementTotalKm(String km) {
    return '全程 $km km';
  }

  @override
  String get settlementCheckpointSaved => '断点已保存，下次从当前位置继续。';

  @override
  String settlementOverflow(String distance) {
    return '超出终点的 $distance 已计入你的累计总里程';
  }

  @override
  String settlementMilestoneUnlocked(String names) {
    return '解锁新里程碑：$names';
  }

  @override
  String get settlementSouvenirBackSemantics => '路线纪念卡背面';

  @override
  String get settlementSouvenirFrontSemantics => '路线纪念卡，轻触翻开';

  @override
  String get settlementSouvenirDelivered => '路线纪念品已送达';

  @override
  String get settlementTapToFlip => '轻触翻开纪念卡';

  @override
  String get settlementSouvenirBaseHint => '将自动陈列于「基地」陈列柜中';

  @override
  String get settlementContinueBag => '收入行囊';

  @override
  String get settlementContinueSouvenir => '去「基地」陈列纪念品';

  @override
  String get settlementContinuePostcards => '去「基地」查看新奇遇明信片';

  @override
  String get settlementBackHome => '回到首页';

  @override
  String get settlementAgain => '再来一次';

  @override
  String get settlementGenerateShareCard => '生成分享卡';

  @override
  String get settlementTodayPage => '今日一页';

  @override
  String get settlementRoutePhotos => '路线影像';

  @override
  String get settlementSavedDiary => '已收入基地「山行日记」';

  @override
  String get settlementTripData => '本次行程数据';

  @override
  String settlementMomentSemantics(String title, String place) {
    return '$title，$place';
  }

  @override
  String get archiveLoadFailed => '专注记录加载失败';

  @override
  String archivePeriodRecordsTitle(String period) {
    return '$period专注记录';
  }

  @override
  String archivePeriodRecordsSubtitle(
    String range,
    String duration,
    int count,
  ) {
    return '$range · $duration · $count 次';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '$date专注记录';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count 次专注';
  }

  @override
  String get archiveEmptyStartTitle => '从一段专注开始';

  @override
  String get archiveEmptyStartDescription => '完成专注后，这里会显示时长趋势、坚持日历和专注时段。';

  @override
  String get archiveEmptyRangeTitle => '这个时间段还没有专注记录';

  @override
  String get archiveEmptyRangeDescription => '换一个时间范围，或从一段专注开始。';

  @override
  String get archiveEmptyFilteredTitle => '当前筛选暂无记录';

  @override
  String get archiveEmptyFilteredDescription => '清除标签筛选，查看当前范围的全部记录。';

  @override
  String get archiveStartFocus => '开始专注';

  @override
  String get archiveClearTagFilter => '清除筛选';

  @override
  String get archiveDataLabel => '专注数据';

  @override
  String get archiveAnalysisTitle => '专注分析';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '周';

  @override
  String get archiveRangeMonth => '月';

  @override
  String get archiveRangeYear => '年';

  @override
  String get archiveRangeSemantics => '统计范围';

  @override
  String get archiveAllTags => '全部标签';

  @override
  String get archivePeriodToday => '今日';

  @override
  String get archivePeriodWeek => '本周';

  @override
  String get archivePeriodMonth => '本月';

  @override
  String get archivePeriodYear => '今年';

  @override
  String archivePeriodFocus(String period) {
    return '$period专注';
  }

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '$days 个活跃日 · $count 次专注';
  }

  @override
  String get archiveMinuteUnit => ' 分钟';

  @override
  String get archiveHourUnit => ' 小时';

  @override
  String get archiveKmUnit => ' 公里';

  @override
  String get archiveSessionCountUnit => ' 次';

  @override
  String get archiveSessionCount => '专注次数';

  @override
  String get archiveDailyAverage => '活跃日均';

  @override
  String get archiveDistance => '行进里程';

  @override
  String get archiveOverviewCaption => '专注投入与行进产出';

  @override
  String get archiveViewRecords => '查看记录';

  @override
  String get archiveNoPreviousComparison => '暂无上期对比';

  @override
  String archivePuritySemantics(String value) {
    return '零分心纯净率 $value';
  }

  @override
  String get archiveNoData => '暂无数据';

  @override
  String get archiveZeroDistraction => '零分心';

  @override
  String get archiveHeatmapTitle => '坚持日历';

  @override
  String get archiveHeatmapSubtitle => '近 16 周 · 每格代表一天';

  @override
  String get archiveWeekdayMondayShort => '一';

  @override
  String get archiveWeekdayTuesdayShort => '二';

  @override
  String get archiveWeekdayWednesdayShort => '三';

  @override
  String get archiveWeekdayThursdayShort => '四';

  @override
  String get archiveWeekdayFridayShort => '五';

  @override
  String get archiveWeekdaySaturdayShort => '六';

  @override
  String get archiveWeekdaySundayShort => '日';

  @override
  String get archiveLess => '少';

  @override
  String get archiveMore => '多';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '$date 专注 $minutes 分钟，主要标签「$tag」';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '$date 专注 $minutes 分钟';
  }

  @override
  String get archiveHoursTitle => '专注时段';

  @override
  String get archiveHoursSubtitle => '一天中的专注分布';

  @override
  String archiveHourLabel(int hour) {
    return '$hour时';
  }

  @override
  String get archivePeakWindow => '高效窗口 ';

  @override
  String get archivePeakHint => '完成首次专注后生成时段建议';

  @override
  String get archiveHourlyPeakEmpty => '暂无足够记录';

  @override
  String get archiveTrendSelectHint => '轻触柱条查看时段明细';

  @override
  String archiveTrendDetail(String label, int minutes, int count) {
    return '$label · $minutes 分钟 · $count 次';
  }

  @override
  String get archiveTrendTitle => '专注趋势';

  @override
  String archiveTrendSubtitle(String range) {
    return '$range · 单位：分钟';
  }

  @override
  String archiveTrendBarSemantics(String label, int minutes) {
    return '$label $minutes 分钟';
  }

  @override
  String archiveTrendWeek(int week) {
    return '第 $week 周';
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
  String get archiveTagTitle => '专注标签';

  @override
  String get archiveTagStudy => '学业备考';

  @override
  String get archiveTagRead => '阅读研习';

  @override
  String get archiveTagWrite => '写作创作';

  @override
  String get archiveTagSubtitle => '时间投入占比';

  @override
  String get archiveTagEmpty => '当前范围暂无标签记录';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '$minutes 分钟 · $pct%';
  }

  @override
  String get archiveCloseRecords => '关闭记录';

  @override
  String get archiveRecordsEmpty => '这个时段还没有专注记录。';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '$date · 分心 $count 次';
  }

  @override
  String get archiveReportSubtitle => '旅程报告';

  @override
  String archiveReplayProgress(String progress, String total) {
    return '回放进度：$progress / $total km';
  }

  @override
  String get archiveReplaying => '重播中';

  @override
  String get archiveReplay => '回放轨迹';

  @override
  String get archiveReplaySemantics => '回放进度';

  @override
  String get archiveTotalInvestment => '总投入';

  @override
  String get archiveDistractionCount => '分心次数';

  @override
  String get archiveAbandonCount => '放弃断点';

  @override
  String archiveCountTimes(int count) {
    return '$count 次';
  }

  @override
  String get archiveSessionSegments => '专注分段记录';

  @override
  String get archiveNoSegments => '暂无分段明细';

  @override
  String get archiveReportMissing => '报告已不存在';

  @override
  String archiveSessionDetail(int minutes, int distractions) {
    return '有效 $minutes 分钟 · 分心 $distractions 次';
  }

  @override
  String collectionEncounterBookTitle(int owned, int total) {
    return '奇遇明信片册 ($owned/$total)';
  }

  @override
  String get collectionEncounterBookSubtitle => '基地 · 明信片架';

  @override
  String get collectionSavePostcardPng => '保存明信片 PNG';

  @override
  String get collectionPostcardFilter => '明信片筛选';

  @override
  String get collectionFilterAll => '全部';

  @override
  String get collectionFilterWildlife => '野生物';

  @override
  String get collectionFilterVista => '风景';

  @override
  String get collectionFilterUnlocked => '已解锁';

  @override
  String get collectionNoUnlockedPostcards => '暂无已解锁的明信片';

  @override
  String get collectionEncounterEmptyHint => '每次专注抵达路线沿途里程碑时，将自动收录野生物与山野风景明信片。';

  @override
  String get collectionBackToPostcards => '← 返回明信片架';

  @override
  String get collectionFallbackRoute => '山野路线';

  @override
  String collectionViewRoute(String route) {
    return '查看对应路线：$route →';
  }

  @override
  String get collectionPostcardSaved => '已保存明信片到相册';

  @override
  String get collectionGalleryPermissionDenied => '未获得相册保存权限';

  @override
  String collectionSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String collectionShareFailed(String error) {
    return '分享失败：$error';
  }

  @override
  String get collectionEncounterNotMetWildlife => '未邂逅生灵';

  @override
  String get collectionEncounterNotMetVista => '未邂逅胜景';

  @override
  String collectionEncounterUnlockHint(String route, String milestone) {
    return '抵达「$route · $milestone」解锁';
  }

  @override
  String get collectionFallbackTrail => '山路';

  @override
  String collectionSouvenirBookTitle(int owned, int total) {
    return '纪念品收藏册 ($owned/$total)';
  }

  @override
  String get collectionSouvenirBookSubtitle => '基地 · 陈列柜';

  @override
  String get collectionBackToSouvenirs => '← 返回全部纪念品';

  @override
  String collectionViewRouteNoArrow(String route) {
    return '查看对应路线：$route';
  }

  @override
  String get collectionSouvenirLocked => '未获得纪念品';

  @override
  String collectionSouvenirUnlockHint(String route) {
    return '走完「$route」解锁';
  }

  @override
  String get collectionAchievementTitle => '成就图鉴';

  @override
  String get collectionAchievementSubtitle => '壁炉微光 · 历程印记';

  @override
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  ) {
    return '$title进度 $current/$target';
  }

  @override
  String get collectionPostcardWildlife => '沿途野生物';

  @override
  String get collectionPostcardVista => '山野风光';

  @override
  String get collectionNewlyCollected => '本次新收录';

  @override
  String collectionObtainedDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get storeTitle => '山野商店';

  @override
  String get storeSubtitle => '路线与会员权益';

  @override
  String get storeRestorePurchases => '恢复购买';

  @override
  String get storePremiumRoutes => '精品路线买断';

  @override
  String storeFreeRoutes(int count) {
    return '免费开放路线 ($count 条)';
  }

  @override
  String storeRouteDistanceFree(String distance) {
    return '$distance km · 免费';
  }

  @override
  String storeRouteUnlockedToast(String route) {
    return '已解锁「$route」';
  }

  @override
  String get storeProActivatedToast => '已开启 FocusTrail Pro（Demo 演示权限已激活）';

  @override
  String storeRestoreToast(int count) {
    return '已恢复本地与商店权益（共 $count 条已解锁路线）';
  }

  @override
  String get storeProPassTitle => '全境山野通行证';

  @override
  String get storeProBenefitRoutes => '· 解锁全部精品与 Pro 专属路线';

  @override
  String get storeProBenefitJourneys => '· 无限搁置同时行进的旅程数（免费版上限 3 条）';

  @override
  String get storeProBenefitReports => '· 完整旅程分段报告与高清分享海报';

  @override
  String get storeAnnualPrice => '年付 · 首年 ¥45';

  @override
  String get storeAnnualRenewal => '次年起 ¥68/年';

  @override
  String get storeMonthlyPrice => '月付 · ¥18/月';

  @override
  String get storeCancelAnytime => '随时可取消';

  @override
  String get storeProActive => '已激活 Pro 全境通行证 ✓';

  @override
  String get storeStartTrial => '免费试用 7 天并开通（Demo 演示）';

  @override
  String get storeTrialDisclaimer =>
      '7 天免费试用，到期前 24 小时可随时取消，不产生自动扣费（Demo 本地模拟）';

  @override
  String get storeUnlocked => '已解锁';

  @override
  String get storePriceTbd => '价格待定';

  @override
  String get storeProOnly => 'Pro 专属';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsHeaderKicker => '偏好与账户';

  @override
  String get settingsLocalFirst => '本地优先';

  @override
  String settingsAccountDemoConnected(String time) {
    return '演示账号已连接 · 上次同步 $time';
  }

  @override
  String get settingsAccountJustNow => '刚刚';

  @override
  String get settingsAccountLocalOnly => '本地模式 · 数据仅保存在此设备';

  @override
  String get settingsSectionFocus => '专注';

  @override
  String get settingsSectionSchedule => '课表与提醒';

  @override
  String get settingsSectionAppearance => '外观与体验';

  @override
  String get settingsSectionData => '数据与支持';

  @override
  String get settingsSectionDanger => '危险操作';

  @override
  String get settingsDailyGoalTitle => '每日专注目标';

  @override
  String get settingsDailyGoalSubtitle => '按自己的节奏积累';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '$minutes 分';
  }

  @override
  String get settingsGraceTitle => '切出宽限期';

  @override
  String get settingsGraceSubtitle => '超过等待时间后记为一次分心';

  @override
  String settingsGraceSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get settingsGraceOff => '关闭';

  @override
  String get settingsDistractionTitle => '分心监测';

  @override
  String get settingsDistractionSubtitle => '切出应用时温和提醒并记录';

  @override
  String get settingsScreenOnTitle => '专注时屏幕常亮';

  @override
  String get settingsScreenOnSubtitle => '避免计时过程中自动息屏';

  @override
  String get settingsReminderTitle => '课表提醒';

  @override
  String get settingsReminderPermissionDenied => '未获得通知权限，提醒无法送达。请到系统设置中允许通知。';

  @override
  String get settingsReminderSubtitle => '到点轻提醒；专注中 / 当天已出发不打扰';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeSubtitle => '选择更适合当前环境的显示方式';

  @override
  String get settingsThemeLight => '浅色素纸';

  @override
  String get settingsThemeDark => '深色山夜';

  @override
  String get settingsThemeSelectedLight => '已选择浅色素纸主题';

  @override
  String get settingsThemeSelectedDark => '已选择深色山夜主题';

  @override
  String get settingsMapTitle => '地图底图';

  @override
  String get settingsMapSubtitle => 'OpenFreeMap Liberty 标准路网';

  @override
  String get settingsMapFollowTheme => '随主题';

  @override
  String get settingsAnimationTitle => '基地微动画';

  @override
  String get settingsAnimationSubtitle => '关闭后可减少动态效果与耗电';

  @override
  String get settingsExportTitle => '导出设置与记录';

  @override
  String get settingsExportSubtitle => '生成 JSON 文件，保留专注与旅程数据';

  @override
  String get settingsExportBusy => '导出中';

  @override
  String get settingsExportAction => '导出';

  @override
  String get settingsExportDone => '已导出专注与旅程数据 (JSON)';

  @override
  String settingsExportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get settingsRestoreTitle => '恢复购买';

  @override
  String get settingsRestoreSubtitle => '重新验证已解锁的路线权益';

  @override
  String get settingsRestoreBusy => '验证中';

  @override
  String get settingsRestoreAction => '同步';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已验证 $count 条已解锁路线权益',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreFailed(String error) {
    return '恢复购买失败：$error';
  }

  @override
  String get settingsReplayTitle => '重看首次引导';

  @override
  String get settingsReplaySubtitle => '重新了解专注与旅程的基本用法';

  @override
  String get settingsViewAction => '查看';

  @override
  String get settingsPrivacyTitle => '关于与隐私';

  @override
  String get settingsPrivacySubtitle => '查看数据存储与隐私说明';

  @override
  String get settingsPrivacyAction => '了解';

  @override
  String get settingsPrivacyToast => '不采集位置信息，数据默认仅存本设备；连接云同步后演示数据才标记为已同步';

  @override
  String get settingsResetDemoTitle => '重置 Demo 数据';

  @override
  String get settingsResetDemoSubtitle => '恢复初始示例状态，当前改动将被覆盖';

  @override
  String get settingsResetDemoMessage => '确认重置为初始示例状态？当前所有改动将被覆盖。';

  @override
  String get settingsResetDemoDone => '已重置为初始 Demo 数据';

  @override
  String get settingsClearAllTitle => '清空全部数据';

  @override
  String get settingsClearAllSubtitle => '删除旅程、日记、照片与专注记录';

  @override
  String get settingsClearAllMessage => '确认清空全部旅程、日记与照片？';

  @override
  String get settingsClearAllConfirm => '清空';

  @override
  String get settingsClearAllDone => '已清空全部数据';

  @override
  String get settingsSignOutTitle => '退出演示账号';

  @override
  String get settingsSignOutMessage => '退出后将停止云同步演示，本地数据不受影响。';

  @override
  String get settingsSignOutConfirm => '退出';

  @override
  String get settingsSignOutDone => '已退出演示账号';

  @override
  String get settingsSyncConnected => '已连接演示云同步';

  @override
  String get settingsSyncConnect => '连接同步';

  @override
  String get settingsSyncDisconnect => '断开同步';

  @override
  String get settingsDecrease => '减少';

  @override
  String get settingsIncrease => '增加';

  @override
  String get settingsFooterTagline => '纯净无社交 · 隐私零位置采集';

  @override
  String get onboardingSlide1Kicker => 'FOCUSTRAIL · 专注徒步';

  @override
  String get onboardingSlide1Title => '让每一次专注\n都走在真实的路上';

  @override
  String get onboardingSlide1Body =>
      '选择一条真实世界徒步路线。开始专注，屏幕上的旅者便沿 1:1 地图轨迹一步步向前行进。';

  @override
  String get onboardingSlide2Kicker => '1 分钟 = 100 米';

  @override
  String get onboardingSlide2Title => '温和的断点保留\n不设焦虑惩罚';

  @override
  String get onboardingSlide2Body =>
      '短暂切出 20 秒内无惩罚；中途放弃也会保留已走断点。随时停下扎营，下次从原地继续出发。';

  @override
  String get onboardingSlide3Kicker => '零门槛 · 本地优先';

  @override
  String get onboardingSlide3Title => '无需注册与定位\n把山野收进你的基地';

  @override
  String get onboardingSlide3Body =>
      '走完路线解锁专属纪念品，陈列在 2.5D 室内基地。专注结束提醒仅作本地提示，不采集任何位置隐私。';

  @override
  String onboardingInitFailed(String error) {
    return '初始化失败，请重试（$error）';
  }

  @override
  String get onboardingStart => '踏上旅程';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingSkipSemantics => '跳过引导';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingRuleTitle => '专注换算';

  @override
  String get onboardingRuleTier => '标准档位';

  @override
  String get onboardingRuleHint => '宽限期 20 秒内切出不计分心 · 断点坐标自动保存';

  @override
  String get onboardingNoLocationTitle => '无需定位权限';

  @override
  String get onboardingNoLocationBody => '纯专注时长驱动 · 零位置采集';

  @override
  String get onboardingNotifySemantics => '开启专注结束通知';

  @override
  String get onboardingNotifyEnabled => '已开启专注结束提醒';

  @override
  String get onboardingNotifyAction => '开启专注结束通知（可选）';

  @override
  String get onboardingNotifyDenied => '未获得通知权限，可稍后在系统设置中开启';

  @override
  String get onboardingInitFailedRetry => '初始化失败，请重试';

  @override
  String get settingsReplayConfirmTitle => '重看首次引导？';

  @override
  String get settingsReplayConfirmMessage => '将回到引导页重新走一遍流程，已有数据不受影响。';

  @override
  String get onboardingNotifyGrant => '授权';

  @override
  String onboardingPageSemantics(int page) {
    return '第 $page 页';
  }

  @override
  String get onboardingPreparing => '正在准备…';

  @override
  String get commonSaveFailed => '保存失败，请重试';

  @override
  String get commonDeleteFailed => '删除失败，请重试';

  @override
  String get cabinDeleteJournalTitle => '删除这篇随记？';

  @override
  String get cabinDeleteJournalMessage => '删除后无法恢复。';

  @override
  String get cabinDeletePhotoTitle => '删除这张照片？';

  @override
  String get cabinDeletePhotoMessage => '删除后无法恢复。';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get scheduleWeekdayMon => '一';

  @override
  String get scheduleWeekdayTue => '二';

  @override
  String get scheduleWeekdayWed => '三';

  @override
  String get scheduleWeekdayThu => '四';

  @override
  String get scheduleWeekdayFri => '五';

  @override
  String get scheduleWeekdaySat => '六';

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
    return '$range 周$weekday';
  }

  @override
  String scheduleDateRangeSameMonth(DateTime start, int endDay) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString–$endDay日';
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
  String get scheduleHeaderMenuSemantics => '视图菜单';

  @override
  String get scheduleHeaderMenuFilteredSemantics => '视图菜单（已筛选）';

  @override
  String get scheduleHeaderCreateSemantics => '新建安排';

  @override
  String get scheduleModeDay => '日';

  @override
  String get scheduleModeThreeDay => '三日';

  @override
  String get scheduleModeWeek => '周';

  @override
  String scheduleModeSemantics(String label) {
    return '$label视图';
  }

  @override
  String get scheduleMenuDayView => '日视图';

  @override
  String scheduleMenuDaysView(int count) {
    return '$count 天视图';
  }

  @override
  String get scheduleMenuToday => '回到今天';

  @override
  String get scheduleMenuPrevious => '上一周期';

  @override
  String get scheduleMenuNext => '下一周期';

  @override
  String get scheduleMenuExpandAll => '展开全部时段';

  @override
  String get scheduleMenuCollapseEmpty => '折叠空闲时段';

  @override
  String get scheduleMenuFilterActive => '筛选（已启用）';

  @override
  String get scheduleMenuFilterEnabled => '已启用';

  @override
  String get scheduleMenuFullscreen => '全屏查看';

  @override
  String get scheduleGridTimeAxis => '时段';

  @override
  String get scheduleGridCreate => '新建';

  @override
  String scheduleGridNow(String time) {
    return '现在 · $time';
  }

  @override
  String scheduleGridIdleHours(int hours) {
    return '空闲 $hours 小时';
  }

  @override
  String get scheduleGridExpand => '展开';

  @override
  String scheduleGridFreeSlot(String range, String duration) {
    return '$range · 空着 $duration';
  }

  @override
  String scheduleGridFlexibleCount(int count) {
    return '弹性 $count';
  }

  @override
  String get scheduleGridCreateHere => '在这里排一件事';

  @override
  String scheduleNowSummaryMultiRemain(int days, String total, int remain) {
    return '$days 天已排 $total · 今天剩 $remain 分钟';
  }

  @override
  String scheduleNowSummaryMulti(int days, String total) {
    return '$days 天已排 $total';
  }

  @override
  String scheduleNowSummaryOngoing(String title, int remain) {
    return '$title · 剩 $remain 分钟';
  }

  @override
  String scheduleNowSummaryNext(String time, String title) {
    return '下一件 $time $title';
  }

  @override
  String get scheduleNowDayDone => '当天已过完';

  @override
  String get scheduleNowNoRemainingToday => '今天没有剩余安排';

  @override
  String get scheduleNowNoTimed => '当天没有定时安排';

  @override
  String get scheduleNowStartFocusSemantics => '开始专注';

  @override
  String get scheduleNowFocus => '专注';

  @override
  String get scheduleNowLegendElapsed => '已过 ';

  @override
  String get scheduleNowLegendPlannedThen => ' · 接下来已排 ';

  @override
  String get scheduleNowLegendPlanned => '已排 ';

  @override
  String get scheduleNowLegendFree => '自由 ';

  @override
  String get scheduleBlockCompletedSuffix => ' 已完成';

  @override
  String scheduleBlockRemaining(int minutes) {
    return '剩 ${minutes}m';
  }

  @override
  String scheduleOvernightTime(String time) {
    return '次日 $time';
  }

  @override
  String get scheduleFlexibleLabel => '弹性';

  @override
  String get scheduleFlexibleTitle => '弹性待办';

  @override
  String scheduleFlexibleSubtitle(DateTime date, String weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $weekday · 弹性待办';
  }

  @override
  String scheduleFlexibleProgress(int done, int total) {
    return '已完成 $done / $total 项 · 可一键排入当日空档';
  }

  @override
  String get scheduleFlexibleEmpty => '今天没有弹性待办';

  @override
  String get scheduleFlexibleAdd => '新增弹性任务';

  @override
  String get scheduleFlexibleFallbackTag => '待办';

  @override
  String get scheduleFlexibleScheduleIntoGap => '排入空档';

  @override
  String get scheduleFlexibleMoveTomorrow => '顺延明天';

  @override
  String scheduleOverlapTitle(int count) {
    return '同时段 $count 项安排';
  }

  @override
  String scheduleOverlapSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · 会并排显示在网格里';
  }

  @override
  String get scheduleOverlapAdd => '同时段再添一项';

  @override
  String get scheduleScopeTitle => '这是一条重复安排';

  @override
  String get scheduleScopeQuestion => '要把这次调整应用到哪些日期？';

  @override
  String get scheduleScopeOnce => '仅这一次';

  @override
  String scheduleScopeOnceHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '只调整 $dateString 的这一条，其他日期不变';
  }

  @override
  String get scheduleScopeThisAndFuture => '这次及以后';

  @override
  String scheduleScopeThisAndFutureHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '从 $dateString 起拆分，之后的安排一起调整';
  }

  @override
  String get scheduleScopeAll => '整个系列';

  @override
  String get scheduleScopeAllHint => '所有日期一起调整，单次例外会被清理';

  @override
  String get scheduleApplySingle => '仅本次';

  @override
  String get scheduleApplySingleHint => '只改这一天的安排，分类与备注保持不变';

  @override
  String get scheduleApplyThisAndFuture => '本次及以后';

  @override
  String get scheduleApplyThisAndFutureHint => '从这天起拆分，之后的安排一起改';

  @override
  String get scheduleApplyAll => '整个系列';

  @override
  String get scheduleApplyAllHint => '所有日期一起改，单次例外会被清理';

  @override
  String get scheduleEditorTitleNew => '新建日程';

  @override
  String get scheduleEditorTitleEdit => '编辑日程';

  @override
  String get scheduleEditorQuickFocus => '专注';

  @override
  String get scheduleEditorQuickDuplicate => '复制';

  @override
  String get scheduleEditorSeriesOnlyNotice => '分类与备注属于整个系列，切到「整个系列」才能修改';

  @override
  String get scheduleEditorArrangeMode => '安排方式';

  @override
  String get scheduleEditorFixedHint => '固定在时间轴上的时段';

  @override
  String get scheduleEditorFlexibleHint => '归入当日弹性区 · 可一键排入空档';

  @override
  String get scheduleEditorArrangeFixed => '固定时段';

  @override
  String get scheduleEditorArrangeFlexible => '弹性任务';

  @override
  String get scheduleEditorDateSection => '日期';

  @override
  String get scheduleEditorTimeSection => '时间与时长';

  @override
  String scheduleEditorOverlapNotice(String names) {
    return '与 $names 重叠，将并排展示';
  }

  @override
  String scheduleEditorOverlapName(String name) {
    return '「$name」';
  }

  @override
  String scheduleEditorOverlapCount(int count) {
    return '$count 项安排';
  }

  @override
  String get scheduleEditorNotesSection => '备注';

  @override
  String get scheduleEditorNotesPlaceholder => '补充说明（可选）';

  @override
  String get scheduleEditorResetAuto => '恢复自动判定';

  @override
  String get scheduleEditorScopeSection => '作用范围';

  @override
  String scheduleEditorQuickHint(String parts) {
    return '识别：$parts';
  }

  @override
  String get scheduleEditorQuickApply => '应用';

  @override
  String get scheduleEditorTitlePlaceholder => '要做什么？';

  @override
  String get scheduleEditorTitleLabel => '标题';

  @override
  String get scheduleEditorNoTag => '无标签';

  @override
  String get scheduleEditorMore => '更多';

  @override
  String get scheduleFooterSkip => '跳过本次';

  @override
  String get scheduleFooterRestore => '恢复本次';

  @override
  String get scheduleDayToday => '今天';

  @override
  String get scheduleDayTomorrow => '明天';

  @override
  String get scheduleDayAfterTomorrow => '后天';

  @override
  String get scheduleRecurrenceNone => '不重复';

  @override
  String get scheduleRecurrenceDaily => '每天';

  @override
  String get scheduleRecurrenceWorkdays => '工作日';

  @override
  String get scheduleRecurrenceWeekly => '每周';

  @override
  String get scheduleRecurrenceMonthly => '每月';

  @override
  String get scheduleRecurrenceLongTerm => '长期有效';

  @override
  String scheduleRecurrenceEnd(int month, int day) {
    return '结束 $month/$day';
  }

  @override
  String get scheduleTimeEarlier15 => '提前 15 分钟';

  @override
  String get scheduleTimeLater15 => '推迟 15 分钟';

  @override
  String scheduleTimeEndAt(String time) {
    return '$time 结束';
  }

  @override
  String get scheduleDurationDecrease15 => '减少 15 分钟';

  @override
  String get scheduleDurationIncrease15 => '增加 15 分钟';

  @override
  String scheduleDurationMinutesShort(int minutes) {
    return '$minutes 分';
  }

  @override
  String scheduleDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String scheduleDurationHours(int hours) {
    return '$hours 小时';
  }

  @override
  String scheduleDurationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分';
  }

  @override
  String get scheduleDurationZero => '0 分钟';

  @override
  String get scheduleReminderAtStart => '开始时';

  @override
  String scheduleReminderBefore(int minutes) {
    return '提前 $minutes';
  }

  @override
  String get scheduleFilterTitle => '筛选与视图工具';

  @override
  String get scheduleFilterSearchPlaceholder => '搜索标题或备注';

  @override
  String get scheduleFilterSearchLabel => '搜索';

  @override
  String get scheduleFilterByTag => '按分类筛选';

  @override
  String get scheduleFilterManageTags => '管理标签';

  @override
  String get scheduleFilterClear => '清除';

  @override
  String get scheduleFilterDone => '完成';

  @override
  String get scheduleFilterCompletedThisPeriod => '本周期完成';

  @override
  String get scheduleFilterScheduledPrefix => '已排 ';

  @override
  String get scheduleTagManagerTitle => '标签管理';

  @override
  String get scheduleTagManagerSubtitle => '日程分类与专注标签共用一套；删除后历史记录仍保留';

  @override
  String get scheduleTagManagerNameLabel => '名称';

  @override
  String get scheduleTagManagerNamePlaceholder => '标签名称';

  @override
  String get scheduleTagManagerAddSection => '新增标签';

  @override
  String get scheduleTagManagerNewLabel => '新标签';

  @override
  String get scheduleTagManagerNewPlaceholder => '例如：晨间散步';

  @override
  String get scheduleTagManagerAddButton => '添加';

  @override
  String get scheduleTagManagerConfirmDelete => '确认删除';

  @override
  String get scheduleUndoAction => '撤销';

  @override
  String get scheduleUndoCompleted => '已标记完成';

  @override
  String get scheduleUndoUncompleted => '已取消完成';

  @override
  String get scheduleUndoSkip => '已跳过本次';

  @override
  String get scheduleUndoRestore => '已恢复本次';

  @override
  String get scheduleUndoResetAuto => '已恢复自动判定';

  @override
  String scheduleUndoResized(int minutes) {
    return '时长改为 $minutes 分钟';
  }

  @override
  String scheduleUndoMovedToDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '已移到 $dateString';
  }

  @override
  String get scheduleUndoRescheduled => '已改期';

  @override
  String scheduleUndoChangedTime(String time) {
    return '已改到 $time';
  }

  @override
  String scheduleUndoMovedToDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '已移到 $dateString $time';
  }

  @override
  String scheduleUndoCreated(String title) {
    return '已新建「$title」';
  }

  @override
  String get scheduleUntitled => '专注安排';

  @override
  String get scheduleUndoSaved => '已保存安排';

  @override
  String get scheduleUndoSavedThis => '已保存本次安排';

  @override
  String get scheduleUndoSplitSaved => '已拆分并保存';

  @override
  String get scheduleUndoDeletedThis => '已删除本次';

  @override
  String get scheduleUndoDeletedThisAndFuture => '已删除这次及以后';

  @override
  String get scheduleUndoDeletedSeries => '已删除整个系列';

  @override
  String get partyTitle => '结伴徒步';

  @override
  String partyMemberSelfName(String nickname) {
    return '$nickname（我）';
  }

  @override
  String partySizeOption(int size) {
    return '$size 人';
  }

  @override
  String get partyCreateClose => '关闭创建房间';

  @override
  String get partyCreateGoalSection => '共同目标';

  @override
  String get partyCreateGoalOptional => '（可选）';

  @override
  String get partyCreateGoalNone => '不设目标';

  @override
  String get partyCreateGoalDuration => '专注时长';

  @override
  String get partyCreateGoalDistance => '同行里程';

  @override
  String get partyCreateGoalDurationLabel => '目标专注时长';

  @override
  String get partyCreateGoalDistanceLabel => '目标同行里程';

  @override
  String partyCreateMinutesValue(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String partyCreateKmValue(String km) {
    return '$km km';
  }

  @override
  String get partyCreateGoalHint => '有目标时全队共用一个目标；没有目标也能一起走。无论哪种，大家走的都是同一条路线。';

  @override
  String get partyCreateSizeSection => '同行人数';

  @override
  String partyCreateCapacityHint(int size, int remaining) {
    return '最多 $size 人 · 还差 $remaining 位好友';
  }

  @override
  String get partyCreateNoteSameRoute => '所有人走同一条路线';

  @override
  String get partyCreateNoteJoinLate => '可中途加入，不惩罚掉队';

  @override
  String get partyCreateNoteProgressOnly => '只共享进度，不露脸、不连麦';

  @override
  String get partyCreateSubmit => '创建房间并邀请';

  @override
  String partyCreateRouteMeta(String km, int difficulty) {
    return '$km km · 难度 $difficulty · 可重走';
  }

  @override
  String get partyCreateMissingRoute => '路线不存在或已下架';

  @override
  String get partyWaitingExpired => '房间已超时关闭，可重新发起';

  @override
  String get partyWaitingCodeCopied => '邀请码已复制';

  @override
  String get partyWaitingShareGenerated => '分享功能即将上线，可先复制邀请码';

  @override
  String get partyWaitingInvalid => '房间已失效';

  @override
  String get partyWaitingMembersSection => '同行的人';

  @override
  String partyWaitingReadyCount(int ready, int total) {
    return '$ready / $total 已准备';
  }

  @override
  String get partyWaitingBackToCreate => '返回创建房间';

  @override
  String get partyWaitingShareInvite => '分享邀请';

  @override
  String get partyWaitingInviteCodeLabel => '邀请码 · INVITE CODE';

  @override
  String get partyWaitingCodeHint => '好友输入这串码，就能加入这场徒步';

  @override
  String get partyWaitingCopyCode => '复制邀请码';

  @override
  String get partyWaitingShareLink => '分享链接';

  @override
  String get partyWaitingQrSemantics => '邀请二维码';

  @override
  String get partyWaitingScanToJoin => '扫码加入';

  @override
  String get partyWaitingGroupHint => '也可以直接把链接发到群里，谁先到谁先入座。';

  @override
  String get partyWaitingReady => '已准备';

  @override
  String get partyWaitingNotReady => '未准备';

  @override
  String partyWaitingHostStatus(String status) {
    return '队长 · $status';
  }

  @override
  String get partyWaitingInviteSemantics => '邀请好友加入';

  @override
  String get partyWaitingWaitingFriend => '等待好友';

  @override
  String get partyWaitingTapToInvite => '点此邀请';

  @override
  String get partyWaitingGoalNone => '一起走同一条路线';

  @override
  String partyWaitingGoalMinutes(int minutes) {
    return '一起专注 $minutes 分钟';
  }

  @override
  String partyWaitingGoalKm(String km) {
    return '一起走 $km km';
  }

  @override
  String partyWaitingPlanMeta(String goal) {
    return '$goal · 可重走 · 允许中途加入';
  }

  @override
  String get partyWaitingStart => '一起出发';

  @override
  String get partyWaitingInviteMore => '继续邀请好友';

  @override
  String get partyWaitingCountdownTitle => '队伍即将出发';

  @override
  String partySettlePosterFailed(String error) {
    return '结伴合影生成失败：$error';
  }

  @override
  String get partySettleSaved => '已保存到相册';

  @override
  String partySettleSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String partySettleShareText(String route, String distance) {
    return '$route · 今天，我们一起走了 $distance';
  }

  @override
  String partySettleShareFailed(String error) {
    return '分享失败：$error';
  }

  @override
  String get partySettleSelfSubtitle => '队长 · 全程在线';

  @override
  String get partySettleTeammateFallback => '队友';

  @override
  String get partySettleStatusFocusing => '一路专注';

  @override
  String get partySettleStatusResting => '中途在路边歇了一会儿';

  @override
  String get partySettleStatusArrived => '已抵达终点';

  @override
  String get partySettleStatusOffline => '离线';

  @override
  String get partySettleStatusJoined => '中途加入 · 从起点出发';

  @override
  String get partySettleEnded => '队伍已结束';

  @override
  String get partySettleGoHome => '回到旅程';

  @override
  String get partySettleStart => '起点';

  @override
  String get partySettleFinish => '终点';

  @override
  String partySettleTeamWalked(String distance) {
    return '今天，你们一起走了 $distance';
  }

  @override
  String get partySettleHeroLabel => '结伴合影 · PARTY TREK';

  @override
  String partySettleHeroTitle(String route) {
    return '$route · 一起走过的路';
  }

  @override
  String partySettleHeroMeta(DateTime date, int count, String km) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'y.MM.dd',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $count 人同行 · ${km}km';
  }

  @override
  String get partySettleTotalDistance => '队伍总里程';

  @override
  String get partySettleAvgFocus => '共同专注';

  @override
  String get partySettlePartners => '同行伙伴';

  @override
  String get partySettleProgress => '队伍进度';

  @override
  String partySettleAvgMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String partySettlePeopleCount(int count) {
    return '$count 人';
  }

  @override
  String partySettleStartLabel(String label) {
    return '$label · 起点';
  }

  @override
  String partySettleProgressLabel(String label, String pct) {
    return '$label · 已行 $pct%';
  }

  @override
  String get partySettleGeneratePoster => '生成结伴合影';

  @override
  String get partySettleAgain => '再来一次';

  @override
  String get partySettleSaveToGallery => '保存到相册';

  @override
  String get cabinBaseTierForest => '林间基地';

  @override
  String get cabinBaseTierRidge => '山脊基地';

  @override
  String get cabinBaseTierCloud => '云端基地';

  @override
  String cabinBaseTitle(String nickname) {
    return '$nickname的基地';
  }

  @override
  String get cabinBaseSubtitle => 'CozyRoom 卧室 · 基地档案';

  @override
  String get cabinBaseSpecLabel => '当前基地规格';

  @override
  String cabinBaseLevelTitle(int level, String tier) {
    return 'Lv.$level · $tier';
  }

  @override
  String cabinFireplaceLevel(int level) {
    return '壁炉 Lv.$level';
  }

  @override
  String get cabinDayNightNight => '当前昼夜：星夜';

  @override
  String get cabinDayNightDay => '当前昼夜：白昼';

  @override
  String get cabinBedroomFixedDaylight => '卧室场景保持固定白天';

  @override
  String get cabinOwnerLabel => '基地主人称呼';

  @override
  String get cabinTotalFocus => '累计专注';

  @override
  String get cabinTotalDistance => '累计里程';

  @override
  String get cabinRoutesCompleted => '完成路线';

  @override
  String cabinStreakDays(int days) {
    return '$days 天';
  }

  @override
  String get cabinStreakLabel => '连续专注';

  @override
  String get cabinIndexTitle => 'FocusTrail 基地索引';

  @override
  String get cabinIndexJournal => '山行日记';

  @override
  String get cabinIndexPhotos => '旅途照片';

  @override
  String get cabinIndexSouvenirs => '纪念品收藏册';

  @override
  String get cabinIndexAchievements => '成就图鉴';

  @override
  String get cabinIndexEncounters => '奇遇明信片册 · 沿途野生物与风景';

  @override
  String get cabinIndexFootnote => 'FocusTrail 累计数据保留在基地档案；CozyRoom 卧室家具可自由布置';

  @override
  String get cabinBaseRecentPhotoFallback => '沿途照片';

  @override
  String get cabinMoodCalm => '沉静心流';

  @override
  String get cabinMoodUpright => '充实舒展';

  @override
  String get cabinMoodSteady => '从容蓄力';

  @override
  String get cabinMoodClear => '豁然开朗';

  @override
  String get cabinMoodTired => '微倦扎营';

  @override
  String get cabinWeatherClearBreeze => '晴朗微风';

  @override
  String get cabinWeatherRidgeMist => '山脊薄雾';

  @override
  String get cabinWeatherCloudSea => '云海初开';

  @override
  String get cabinWeatherStarryCold => '星夜清寒';

  @override
  String get cabinWeatherForestRain => '林间细雨';

  @override
  String cabinJournalTitleCount(int count) {
    return '山行日记 ($count)';
  }

  @override
  String get cabinJournalSubtitle => '书桌 · 旅途日记本';

  @override
  String get cabinJournalBackToRead => '返回阅读';

  @override
  String get cabinJournalWriteNew => '写一篇日记';

  @override
  String get cabinFieldRoute => '关联路线';

  @override
  String get cabinFieldTitle => '日记标题';

  @override
  String get cabinJournalTitlePlaceholder => '例如：翻过山脊后的静谧黄昏';

  @override
  String get cabinFieldMood => '心境';

  @override
  String get cabinFieldWeather => '天气';

  @override
  String get cabinFieldBody => '日记正文';

  @override
  String get cabinJournalBodyPlaceholder => '写下这段专注旅程的心绪、断点时刻或灵感片段…';

  @override
  String get cabinJournalSave => '合上日记本并保存';

  @override
  String get cabinJournalAll => '全部日记';

  @override
  String get cabinJournalEmptyTitle => '书桌上还没有这一线的笔记';

  @override
  String get cabinJournalEmptyBody => '点击右上角「写一篇日记」，记录每次专注走过的山路。';

  @override
  String get cabinJournalValidation => '请填写日记标题和正文内容';

  @override
  String cabinJournalRouteLink(String route) {
    return '路线：$route →';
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
  String get cabinPhotoPresetMeadow => '武功山草甸';

  @override
  String get cabinPhotoPresetValley => '山谷秋林';

  @override
  String get cabinPhotoPresetSnowline => '雪线砾石';

  @override
  String get cabinPhotoPresetFir => '冷杉晨雾';

  @override
  String cabinPhotoTitleCount(int count) {
    return '山野影集 ($count)';
  }

  @override
  String get cabinPhotoSubtitle => '旅途照片 · 记忆定格';

  @override
  String get cabinPhotoBackToAlbum => '返回影集';

  @override
  String get cabinPhotoAddNew => '挂上新照片';

  @override
  String get cabinFieldPhotoScene => '选择照片画面';

  @override
  String get cabinFieldLocation => '地点标注';

  @override
  String get cabinPhotoLocationPlaceholder => '例如：四姑娘山 · 长坪沟';

  @override
  String get cabinFieldElevation => '海拔 (m)';

  @override
  String get cabinFieldCaption => '照片配文';

  @override
  String get cabinPhotoCaptionPlaceholder => '写下这张照片背后的风景与时刻…';

  @override
  String get cabinPhotoSave => '挂到旅途照片';

  @override
  String get cabinPhotoBackToList => '← 返回照片列表';

  @override
  String get cabinPhotoRemove => '取下照片';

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
    return '所属路线：$route →';
  }

  @override
  String get cabinPhotoEmptyTitle => '还没有旅途照片';

  @override
  String get cabinPhotoEmptyBody => '点击右上角「挂上新照片」，收藏沿途定格的山野光影。';

  @override
  String get cabinPhotoValidation => '请填写拍摄地点与照片配文';

  @override
  String get cozyFurnitureTypeWardrobe => '木质衣柜';

  @override
  String get cozyFurnitureTypeDrawer => '三层抽屉柜';

  @override
  String get cozyFurnitureTypeDeskDiary => '书桌与日记本';

  @override
  String get cozyFurnitureTypeBed => '舒适单人床';

  @override
  String get cozyFurnitureTypeLamp => '暖光台灯';

  @override
  String get cozyFurnitureTypePlant => '龟背竹盆栽';

  @override
  String get cozyFurnitureTypeRug => '几何编织地毯';

  @override
  String get cozyRoomProfileLoadFailed => '卧室数据加载失败';

  @override
  String get cozyRoomFurnitureLoadFailed => '家具数据加载失败';

  @override
  String cozyRoomSelected(String name) {
    return '已选中 $name';
  }

  @override
  String get cozyFurnitureFallback => '家具';

  @override
  String get cozyFeedbackWardrobe => '打开衣柜换装 ✨';

  @override
  String get cozyFeedbackDrawer => '翻看抽屉收集品 ✨';

  @override
  String get cozyFeedbackDiary => '翻开日记本 ✎';

  @override
  String get cozyFeedbackBed => '软绵绵的枕头~';

  @override
  String get cozyFeedbackPlant => '绿意生机盎然';

  @override
  String get cozyFeedbackRug => '暖色几何地毯';

  @override
  String get cozyCharacterLineHappy => '今天心情真不错！';

  @override
  String get cozyCharacterLineOutfit => '去衣柜换身新衣服吧';

  @override
  String get cozyCharacterLineDiary => '记得写篇日记哦';

  @override
  String get cozyFeedbackActionFailed => '操作失败，请重试';

  @override
  String get cozyFeedbackMoved => '已移动位置';

  @override
  String get cozyFeedbackOutOfBounds => '只能移动到房间网格内';

  @override
  String get cozyFeedbackOccupied => '这里已有家具，请换一个位置';

  @override
  String get cozyFeedbackNotFound => '未找到这件家具';

  @override
  String get cozyFeedbackFlipped => '已切换朝向';

  @override
  String get cozyFeedbackLayoutReset => '已恢复默认布局';

  @override
  String get cozyFeedbackLampOn => '暖光台灯已开启';

  @override
  String get cozyFeedbackLampOff => '暖光台灯已关闭';

  @override
  String get cozySceneLoading => '场景加载中…';

  @override
  String get cozySceneLoadFailed => '场景资源加载失败';

  @override
  String cozySceneSemanticsLabel(String items) {
    return 'CozyRoom 卧室场景：$items';
  }

  @override
  String cozySceneSemanticsJoin(String leading, String last) {
    return '$leading和$last';
  }

  @override
  String get cozySceneSemanticsSeparator => '、';

  @override
  String get cozySceneFurnitureWardrobe => '木质衣柜';

  @override
  String get cozySceneFurnitureDeskDiary => '书桌日记';

  @override
  String get cozySceneFurnitureDrawer => '抽屉柜';

  @override
  String get cozySceneFurnitureBed => '床';

  @override
  String get cozySceneFurnitureLamp => '暖光台灯';

  @override
  String get cozySceneFurniturePlant => '盆栽';

  @override
  String get cozySceneFurnitureRug => '地毯';

  @override
  String get cozySceneInteractiveSemantics => 'CozyRoom 交互卧室场景';

  @override
  String cozySceneFurnitureLampOn(String name) {
    return '$name，已开启';
  }

  @override
  String cozySceneFurnitureLampOff(String name) {
    return '$name，已关闭';
  }

  @override
  String get cozySceneCharacter => '卧室角色';

  @override
  String get cozyChestEmpty => '暂时没有可开启的宝箱，完成专注会获得新的宝箱。';

  @override
  String get cozyChestFailed => '开启宝箱失败，请重试';

  @override
  String get cozyChestOpen => '开启宝箱';

  @override
  String get cozyChestTitle => '开启惊喜宝箱';

  @override
  String get cozyChestSubtitle => '小小的奖励，给认真生活的你';

  @override
  String cozyChestCoins(int coins) {
    return '+$coins 金币';
  }

  @override
  String get cozyChestWallet => '已放入你的卧室钱包';

  @override
  String get cozyChestNewCollectible => '还解锁了一件新收集品';

  @override
  String get cozyChestClaim => '收下奖励';

  @override
  String get cozyCollectiblesTitle => '卧室收集品';

  @override
  String get cozyCollectiblesSubtitle => '抽屉珍藏与山行纪念 · 只读合并展示';

  @override
  String get cozyCollectiblesLoadFailed => '收集品加载失败';

  @override
  String get cozyCollectiblesTrail => '山行纪念';

  @override
  String get cozyCollectiblesProgressTitle => '收藏进度';

  @override
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  ) {
    return '卧室 $cozyOwned/$cozyTotal · 山行 $trailOwned/$trailTotal';
  }

  @override
  String get cozyCollectiblesCozyUnlockHint => '可用金币解锁';

  @override
  String get cozyCollectiblesTrailSectionHint => '路线完成后的只读收藏';

  @override
  String get cozyCollectibleOwned => '已获得';

  @override
  String get cozyCollectibleLocked => '未获得';

  @override
  String cozySouvenirSemantics(String name, String state) {
    return '$name，$state，山行纪念，只读';
  }

  @override
  String get cozySouvenirLockedTitle => '未获得纪念品';

  @override
  String cozySouvenirUnlockHint(String route) {
    return '走完「$route」解锁';
  }

  @override
  String cozySouvenirLockedBody(String route) {
    return '走完「$route」后，这件纪念品会出现在山行纪念收藏中。';
  }

  @override
  String get cozyCollectibleReadOnly => '只读查看';

  @override
  String cozyCollectibleSemanticsUnlocked(String name) {
    return '$name，已解锁';
  }

  @override
  String cozyCollectibleSemanticsPrice(String name, int price) {
    return '$name，$price 金币解锁';
  }

  @override
  String cozyCollectiblePrice(int price) {
    return '$price 金币解锁';
  }

  @override
  String cozyCollectibleBalance(int coins) {
    return '当前余额 $coins';
  }

  @override
  String get cozyCollectibleKeep => '收好';

  @override
  String cozyCollectibleUnlockFor(int price) {
    return '花 $price 金币解锁';
  }

  @override
  String cozyCollectibleCoinsShort(int price) {
    return '金币不足（$price）';
  }

  @override
  String cozyCollectibleUnlockedToast(String name) {
    return '已解锁$name';
  }

  @override
  String get cozyCollectibleAlreadyUnlocked => '这件收集品已经解锁';

  @override
  String get cozyCollectibleInsufficientCoins => '金币不足，再攒一攒吧';

  @override
  String get cozyCollectibleNotFound => '未找到这件收集品';

  @override
  String get cozyCollectibleUnlockFailed => '解锁失败，请重试';

  @override
  String get cozyBaseTitle => '基地';

  @override
  String get cozyBaseImmersiveOpen => '沉浸查看房间';

  @override
  String get cozyBaseMenuOpen => '打开基地更多入口';

  @override
  String get cozyBaseRoomTitle => '我的小屋';

  @override
  String get cozyBaseEditTitle => '布置房间';

  @override
  String get cozyBaseImmersiveClose => '退出沉浸查看';

  @override
  String get cozyBaseBuildClose => '退出布置模式';

  @override
  String get cozyBaseResetCamera => '重置视角';

  @override
  String get cozyBaseSelectFurniture => '选择一件家具';

  @override
  String get cozyBaseBuildHintNone => '点击家具后，可通过网格移动或切换朝向。';

  @override
  String get cozyBaseBuildHintSelected => '点击地面网格移动所选家具。';

  @override
  String get cozyBaseFlip => '切换朝向';

  @override
  String get cozyBaseOverlayUnavailable => '请在应用基地中使用此入口';

  @override
  String get cozyBaseArchiveUnavailable => '请从应用底部导航前往足迹';

  @override
  String get cozyBaseExploreUnavailable => '请从底部导航选择探索';

  @override
  String get cozyBaseFocusUnavailable => '请从底部导航回到旅程开始专注';

  @override
  String get cozyBaseResetConfirmTitle => '恢复默认卧室布局？';

  @override
  String get cozyBaseResetConfirmBody => '当前家具位置、朝向和台灯状态将恢复为初始值。';

  @override
  String get cozyBaseResetConfirmAction => '恢复默认';

  @override
  String get cozyWardrobeTitle => '我的衣柜';

  @override
  String get cozyWardrobeSubtitle => '实时预览 · 换装后自动同步回卧室';

  @override
  String get cozyWardrobeCategoryLabel => '服饰分类';

  @override
  String get cozyWardrobeCategoryHat => '帽子';

  @override
  String get cozyWardrobeCategoryHair => '发型';

  @override
  String get cozyWardrobeCategoryTop => '上衣';

  @override
  String get cozyWardrobeCategoryBottom => '下装';

  @override
  String cozyWardrobeWearing(String name) {
    return '$name，已穿戴';
  }

  @override
  String cozyWardrobeEquipped(String name) {
    return '已换上$name';
  }

  @override
  String get cozyWardrobeUpdateFailed => '换装失败，请重试';

  @override
  String get cozyWardrobeLoadFailed => '服饰加载失败';

  @override
  String get cozyBaseRecentTitle => '最近拾光';

  @override
  String get cozyBaseCollectionTitle => '我的陈列';

  @override
  String get cozyBaseCollectionBook => '收藏册';

  @override
  String get cozyBaseArchiveFooter => '完整旅程记录请前往「足迹」';

  @override
  String get cozyBaseRecentEmptyTitle => '还没有带回旅程内容';

  @override
  String get cozyBaseRecentEmptyBody => '完成一次专注，日记、照片和奇遇会出现在这里。';

  @override
  String get cozyBaseMetricSouvenir => '纪念品';

  @override
  String get cozyBaseUnitSouvenir => '枚';

  @override
  String get cozyBaseNoteSouvenir => '完成路线后获得';

  @override
  String get cozyBaseMetricEncounter => '奇遇明信片';

  @override
  String get cozyBaseUnitEncounter => '张';

  @override
  String get cozyBaseNoteEncounter => '沿途遇见的风景';

  @override
  String get cozyBaseMetricAchievement => '成就';

  @override
  String get cozyBaseNoteAchievement => '每一步都有回响';

  @override
  String get cozyBaseMetricPhotoJournal => '照片与手账';

  @override
  String cozyBasePhotoJournalUnit(int count) {
    return '张 · $count 篇';
  }

  @override
  String get cozyBaseNotePhotoJournal => '在足迹中查看全部';

  @override
  String get cozyBaseFirstTrail => '去选一条路线';

  @override
  String get cozyBaseStartFocus => '开始今日专注';

  @override
  String get cozyBasePanelCollapse => '收起最近拾光与陈列面板';

  @override
  String get cozyBasePanelExpand => '展开最近拾光与陈列面板';

  @override
  String get cozyBaseRecentDateUnknown => '时间待补充';

  @override
  String cozyBaseRecentSemantics(String kind, String title, String date) {
    return '$kind：$title，$date';
  }

  @override
  String get cozyBaseRecentFallbackRoute => '旅程收藏';

  @override
  String get cozyBaseLoadPartial => '部分旅程内容暂未加载，已显示现有收藏。';

  @override
  String get cozyBaseRecentJournal => '旅程手账';

  @override
  String get cozyBaseRecentPhoto => '沿途照片';

  @override
  String get cozyMenuTitle => '卧室基地快捷入口';

  @override
  String get cozyMenuSubtitle => 'CozyRoom 卧室功能与 FocusTrail 原有基地能力都从这里进入。';

  @override
  String get cozyMenuSectionCozy => '我的卧室';

  @override
  String get cozyMenuWardrobeSubtitle => '更换发型、帽子与穿搭';

  @override
  String get cozyMenuCollectiblesSubtitle => '查看珍藏或解锁收集品';

  @override
  String get cozyMenuDiarySubtitle => '记录今日小确幸';

  @override
  String get cozyMenuFurnitureTitle => '家具列表';

  @override
  String get cozyMenuFurnitureSubtitle => '键盘与屏幕阅读器快捷入口';

  @override
  String get cozyMenuResetTitle => '恢复默认卧室布局';

  @override
  String get cozyMenuResetSubtitle => '将所有家具放回初始位置';

  @override
  String get cozyMenuSectionTrail => 'FocusTrail 基地能力';

  @override
  String get cozyMenuJournalSubtitle => '旅程中的文字记录';

  @override
  String get cozyMenuPhotoTitle => '旅途照片';

  @override
  String get cozyMenuPhotoSubtitle => '足迹里的旅途照片';

  @override
  String get cozyMenuSouvenirTitle => '纪念品收藏册';

  @override
  String get cozyMenuSouvenirSubtitle => '路线完成后的收藏';

  @override
  String get cozyMenuEncounterTitle => '奇遇明信片册';

  @override
  String get cozyMenuEncounterSubtitle => '沿途野生物与风景奇遇';

  @override
  String get cozyMenuAchievementTitle => '成就图鉴';

  @override
  String get cozyMenuAchievementSubtitle => '专注与旅程成就';

  @override
  String get cozyMenuHandbookTitle => '基地档案';

  @override
  String get cozyMenuHandbookSubtitle => '昵称、累计专注、里程与基地等级';

  @override
  String get cozyMenuArchiveTitle => '足迹档案';

  @override
  String get cozyMenuArchiveSubtitle => '关闭菜单后前往足迹 Tab';

  @override
  String get cozyMenuShowLabels => '显示家具标签';

  @override
  String get cozyMenuShowLabelsSubtitle => '在场景中显示家具名称';

  @override
  String cozyMenuFurniturePosition(int x, int y) {
    return '位置 $x, $y';
  }

  @override
  String get cozyDiaryTitle => '生活日记';

  @override
  String get cozyDiarySubtitle => '生活随记与山行日记 · 只读合并展示';

  @override
  String get cozyDiaryTrail => '山行日记';

  @override
  String get cozyDiaryLoadFailed => '日记加载失败';

  @override
  String get cozyDiaryWriteNew => '写一篇生活日记';

  @override
  String get cozyDiaryFilterAll => '全部';

  @override
  String get cozyDiaryAllRoutes => '全部路线';

  @override
  String get cozyDiaryDateUnknown => '日期未知';

  @override
  String get cozyDiaryReadOnlyNote => '山行日记为只读展示，请在山行日记原页面管理。';

  @override
  String get cozyDiaryNewTitle => '记一篇新日记';

  @override
  String get cozyDiaryEditTitle => '编辑日记';

  @override
  String get cozyDiaryEditorSubtitle => '正文不能为空，标题留空会自动命名为“无题随记”';

  @override
  String get cozyDiaryFieldTitle => '标题';

  @override
  String get cozyDiaryTitlePlaceholder => '无题随记';

  @override
  String get cozyDiaryFieldContent => '今天发生了什么';

  @override
  String get cozyDiaryContentPlaceholder => '写下此刻想留住的小事…';

  @override
  String get cozyDiarySave => '保存日记';

  @override
  String get cozyDiarySaveHint => '请先写下正文再保存';

  @override
  String get cozyDiarySavedToast => '日记已保存';

  @override
  String get cozyDiaryUpdatedToast => '日记已更新';

  @override
  String get cozyDiarySaveFailedToast => '保存失败，请重试';

  @override
  String get cozyDiaryDeleteConfirmTitle => '删除这篇日记？';

  @override
  String cozyDiaryDeleteConfirmBody(String title) {
    return '“$title”删除后无法恢复。';
  }

  @override
  String get cozyDiaryDeletedToast => '日记已删除';

  @override
  String get cozyDiaryDeleteFailedToast => '删除失败，请重试';

  @override
  String get cozyDiaryEmptyTrailTitle => '还没有山行日记';

  @override
  String get cozyDiaryEmptyTitle => '这一栏还没有日记';

  @override
  String get cozyDiaryEmptyTrailBody => '在山行日记原页面记录专注旅程';

  @override
  String get cozyDiaryEmptyBody => '写下今天发生在小屋的故事吧';

  @override
  String get cozyDiaryWriteShort => '写日记';

  @override
  String cozyDiaryCozyCardSemantics(String title, String mood) {
    return '$title，$mood，编辑生活日记';
  }

  @override
  String cozyDiaryTrailCardSemantics(String title, String mood) {
    return '$title，山行日记，$mood，只读';
  }

  @override
  String cozyDiaryDeleteLabel(String title) {
    return '删除$title';
  }

  @override
  String get cozyDiaryMoodHappy => '开心';

  @override
  String get cozyDiaryMoodCalm => '平静';

  @override
  String get cozyDiaryMoodInspired => '灵感';

  @override
  String get cozyDiaryMoodJoy => '小确幸';

  @override
  String get mapOfflineIllustration => '地图离线示意 · 轨迹与计时正常运行';

  @override
  String get mapOfflineMode => '地图离线模式 · 轨迹与计时正常运行';

  @override
  String get mapGlobalOverview => '全球全览';

  @override
  String get mapZoomIn => '放大地图';

  @override
  String get mapZoomOut => '缩小地图';

  @override
  String mapTeammateLabelResting(String name) {
    return '$name · 休息';
  }

  @override
  String mapTeammateLabelOffline(String name) {
    return '$name · 离线';
  }

  @override
  String mapTeammateLabelJoined(String name) {
    return '$name · 刚加入';
  }

  @override
  String get mapRegionChina => '中国';

  @override
  String get mapRegionJapan => '日本';

  @override
  String get mapRegionNorthAmerica => '北美';

  @override
  String get mapRegionEurope => '欧洲';

  @override
  String get mapRegionOceania => '大洋洲';

  @override
  String get mapRegionSouthAmerica => '南美';

  @override
  String get mapRegionAfrica => '非洲';

  @override
  String get mapRegionHimalaya => '喜马拉雅';

  @override
  String get partyAvatarSemantics => '徒步小人';

  @override
  String get posterPartyLabel => '结伴合影 · PARTY TREK';

  @override
  String posterPartyMeta(String date, int count, String km) {
    return '$date  ·  $count 人同行  ·  ${km}km';
  }

  @override
  String posterPartyProgress(String pct) {
    return '队伍总里程 · 队伍进度 $pct%';
  }

  @override
  String posterPartyFooter(String distance) {
    return '今天，你们一起走了 $distance';
  }

  @override
  String get posterPartyFailed => '结伴合影生成失败';

  @override
  String posterPostcardCollector(String nickname) {
    return '采集者：$nickname';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get posterPostcardFailed => '明信片生成失败';

  @override
  String posterShareFocus(int minutes, String pct) {
    return '有效专注 $minutes 分钟 · 路线总进度 $pct%';
  }

  @override
  String get posterShareFailed => '海报生成失败';

  @override
  String posterElevationTitle(int min, int max) {
    return '海拔剖面 · ${min}m – ${max}m';
  }

  @override
  String posterElevationGain(int gain) {
    return '+${gain}m 爬升';
  }

  @override
  String get cozyCollectibleRocketName => '低多边形火箭';

  @override
  String get cozyCollectibleRocketCategory => '桌面摆件';

  @override
  String get cozyCollectibleRocketDescription => '红白配色几何小火箭，放在抽屉第一格的童年梦。';

  @override
  String get cozyCollectibleCatName => '几何招财猫';

  @override
  String get cozyCollectibleCatCategory => '幸运好物';

  @override
  String get cozyCollectibleCatDescription => '用六个三角面拼出的奶白小猫，总在安静地看着卧室。';

  @override
  String get cozyCollectibleVinylName => '晴空黑胶唱片';

  @override
  String get cozyCollectibleVinylCategory => '音乐记忆';

  @override
  String get cozyCollectibleVinylDescription => '封套印着斜 45° 的海浪线条，适合夜晚配着台灯聆听。';

  @override
  String get cozyCollectibleCameraName => '复古胶片机';

  @override
  String get cozyCollectibleCameraCategory => '旅行纪念';

  @override
  String get cozyCollectibleCameraDescription => '珊瑚橙蒙皮的低多边形小相机，记录生活里的好天气。';

  @override
  String get cozyCollectibleGlobeName => '水晶雪花球';

  @override
  String get cozyCollectibleGlobeCategory => '奇趣小物';

  @override
  String get cozyCollectibleGlobeDescription => '摇一摇就会飘起几何雪花的小玻璃球。';

  @override
  String get cozyCollectibleTrophyName => '阳光小金杯';

  @override
  String get cozyCollectibleTrophyCategory => '成就徽章';

  @override
  String get cozyCollectibleTrophyDescription => '送给每天认真记录心情和打理小屋的你。';

  @override
  String get cozyCollectibleCactusName => '迷你仙人掌';

  @override
  String get cozyCollectibleCactusCategory => '植物标本';

  @override
  String get cozyCollectibleCactusDescription => '陶土盆里的低多边形小刺球，几乎不用浇水。';

  @override
  String get cozyCollectibleCompassName => '黄铜指南针';

  @override
  String get cozyCollectibleCompassCategory => '探险收藏';

  @override
  String get cozyCollectibleCompassDescription => '无论走到哪里，指针总会带你回到舒适的小窝。';

  @override
  String get cozyOutfitHatNone => '无帽子';

  @override
  String get cozyOutfitHatBeanieCoral => '珊瑚毛线帽';

  @override
  String get cozyOutfitHatCapSky => '晴空棒球帽';

  @override
  String get cozyOutfitHatCrownGold => '迷你小皇冠';

  @override
  String get cozyOutfitHatBeretMint => '薄荷贝雷帽';

  @override
  String get cozyOutfitHairBobBrown => '栗棕短发';

  @override
  String get cozyOutfitHairSunnyBlonde => '暖阳金发';

  @override
  String get cozyOutfitHairInkBlack => '乌黑碎发';

  @override
  String get cozyOutfitHairBerryPink => '莓果粉发';

  @override
  String get cozyOutfitTopCoral => '活力珊瑚橙';

  @override
  String get cozyOutfitTopSky => '晴空蓝卫衣';

  @override
  String get cozyOutfitTopSunny => '柠檬奶黄衫';

  @override
  String get cozyOutfitTopMint => '清新薄荷绿';

  @override
  String get cozyOutfitTopLavender => '香芋紫针织';

  @override
  String get cozyOutfitBottomDenim => '经典牛仔蓝';

  @override
  String get cozyOutfitBottomCharcoal => '极简炭灰裤';

  @override
  String get cozyOutfitBottomKhaki => '暖沙卡其裤';

  @override
  String get cozyOutfitBottomCream => '奶油白长裤';

  @override
  String planReminderTitle(String tag) {
    return '🌿 该出发了 · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分钟，点按开始专注。';
  }

  @override
  String get cozyDiaryUntitled => '无题随记';

  @override
  String focusMomentWhisper(String place) {
    return '在$place停了一会儿 · 拍下一张，记了几行（结束后可看）';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appName => 'FocusTrail';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確定';

  @override
  String get commonClose => '關閉';

  @override
  String get commonBack => '返回';

  @override
  String get commonRetry => '重試';

  @override
  String get commonLoading => '載入中';

  @override
  String get commonPleaseSelect => '請選擇';

  @override
  String get commonOptions => '選項';

  @override
  String commonDangerousAction(String label) {
    return '$label（危險操作）';
  }

  @override
  String get tabHome => '旅程';

  @override
  String get tabExplore => '探索';

  @override
  String get tabSchedule => '日程';

  @override
  String get tabCabin => '基地';

  @override
  String get tabArchive => '足跡';

  @override
  String get focusDefaultTagName => '專注';

  @override
  String get notificationFocusTargetTitle => 'FocusTrail · 本程目標已達成';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '已完成 $minutes 分鐘專注，點擊結算或繼續前行。';
  }

  @override
  String notificationPlanReminderTitle(String title) {
    return '🌿 該出發了 · $title';
  }

  @override
  String get notificationPlanReminderTitleUntitled => '🌿 該出發了';

  @override
  String notificationPlanReminderBody(String title, int minutes) {
    return '$title · $minutes 分鐘，點按開始專注。';
  }

  @override
  String notificationPlanReminderBodyUntitled(int minutes) {
    return '$minutes 分鐘，點按開始專注。';
  }

  @override
  String get commonReset => '重設';

  @override
  String get commonAll => '全部';

  @override
  String get exploreLoadingRoutes => '正在載入路線…';

  @override
  String get exploreSearchHint => '搜尋路線、山脈或地區...';

  @override
  String get exploreClearSearch => '清空搜尋';

  @override
  String exploreSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 條路線',
    );
    return '$_temp0';
  }

  @override
  String exploreSearchAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此地區 $count 條路線',
    );
    return '$_temp0';
  }

  @override
  String get exploreFilter => '篩選';

  @override
  String exploreFilterWithCount(int count) {
    return '篩選 ($count)';
  }

  @override
  String get exploreNoResults => '沒有符合條件的路線，試試調整篩選或搜尋詞。';

  @override
  String get exploreFilterTitle => '篩選與圖例';

  @override
  String get exploreRegion => '地區';

  @override
  String get exploreRegionAll => '全部地區';

  @override
  String get exploreRegionChina => '中國境內';

  @override
  String get exploreRegionIntl => '海外經典';

  @override
  String get exploreDifficulty => '難度等級';

  @override
  String get exploreDifficultyEasy => '入門 1-2★';

  @override
  String get exploreDifficultyMid => '進階 3★';

  @override
  String get exploreDifficultyHard => '挑戰 4-5★';

  @override
  String get exploreAccess => '解鎖方式';

  @override
  String get explorePriceFree => '免費路線';

  @override
  String get explorePricePaid => '精品 / Pro';

  @override
  String get exploreLegendCompleted => '已完成路線';

  @override
  String get exploreLegendPending => '待探索軌跡';

  @override
  String get exploreLegendStartFinish => '▲ 起點 · ✓ 抵達';

  @override
  String exploreViewRoutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 條路線',
    );
    return '$_temp0';
  }

  @override
  String exploreRouteNotFound(String routeId) {
    return '找不到路線 $routeId';
  }

  @override
  String exploreFocusPaceHint(int meters) {
    return '每專注 1 分鐘前進 $meters 公尺 · 可分多次完成，進度自動儲存';
  }

  @override
  String exploreBestSeason(String season) {
    return '最佳季節：$season';
  }

  @override
  String get exploreTrailPreview => '真實軌跡預覽';

  @override
  String get exploreTapToLocate => '點節點定位';

  @override
  String exploreMilestonesCount(int count) {
    return '沿途里程碑 ($count)';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '封面照片：$credit';
  }

  @override
  String get exploreTotalFocus => '全程累計專注';

  @override
  String get exploreRealDistance => '真實長度';

  @override
  String exploreDifficultySemantics(int difficulty) {
    return '難度 $difficulty / 5';
  }

  @override
  String exploreDifficultyValue(String label) {
    return '難度 · $label';
  }

  @override
  String get difficultyEasy1 => '輕鬆';

  @override
  String get difficultyEasy2 => '入門';

  @override
  String get difficultyModerate => '適中';

  @override
  String get difficultyHard => '挑戰';

  @override
  String get difficultyExtreme => '極限';

  @override
  String get exploreLockedMapHint => '未解鎖路線僅展示起點預覽';

  @override
  String get exploreGoUnlock => '去解鎖';

  @override
  String get exploreMyProgress => '我的進度';

  @override
  String exploreHikeProgressSemantics(String percent) {
    return '徒步進度 $percent%';
  }

  @override
  String exploreRemainingDistance(String distance) {
    return '剩餘 $distance';
  }

  @override
  String exploreTotalDistance(String km) {
    return '總長 $km km';
  }

  @override
  String exploreSessionStats(String focus, int distractions, int abandons) {
    return '累計專注 $focus · 分心 $distractions 次 · 放棄 $abandons 次';
  }

  @override
  String get exploreMilestoneStart => '起點';

  @override
  String get exploreMilestoneFinish => '終點';

  @override
  String get exploreMilestoneNext => '下一站';

  @override
  String exploreMilestoneSemantics(String name, String distance) {
    return '$name，$distance';
  }

  @override
  String explorePreTripNotice(String notice) {
    return '行前提示：$notice';
  }

  @override
  String get exploreUnlockPro => 'Pro 會員免費解鎖';

  @override
  String exploreUnlockPrice(String price) {
    return '解鎖此路線 ¥$price';
  }

  @override
  String get exploreHikeAgain => '再次徒步（重走此路）';

  @override
  String get exploreResumeFromCheckpoint => '從斷點繼續出發';

  @override
  String get exploreStartFromHere => '從這裡出發';

  @override
  String get exploreUpgradePro => '升級 Pro';

  @override
  String get explorePauseLimitNotice =>
      '免費版最多同時擱置 3 條路線，請先完成或恢復一條擱置路線，或升級 Pro 解鎖無限擱置。';

  @override
  String get homeOpenSettings => '開啟設定';

  @override
  String get homeSeasonal => '時令策展';

  @override
  String get homeSwipeMore => '左右滑動 ›';

  @override
  String get homeEditorsPicks => '編輯精選 · 世界路線';

  @override
  String get homeAllMore => '全部 ›';

  @override
  String get homeByMood => '按心境挑選';

  @override
  String get homeWorldRoutes => '世界路線 · 慢慢逛';

  @override
  String get homeTotalMileage => '累計里程';

  @override
  String get homeFinishedJourneys => '完成旅程';

  @override
  String get homeExplorableRoutes => '可探索路線';

  @override
  String get homeJourneyCountUnit => '條';

  @override
  String get homeRouteCountUnit => '條';

  @override
  String homeDifficultyShort(int difficulty) {
    return '難度 $difficulty';
  }

  @override
  String get homeGoalDone => '今日目標已達成，剩下的都是額外收穫。';

  @override
  String homeGoalLeftLate(int minutes) {
    return '還差 $minutes 分鐘，夜深了，明天繼續也好。';
  }

  @override
  String homeGoalLeftMorning(Object minutes) {
    return '還差 $minutes 分鐘，上午正是專注的好時候。';
  }

  @override
  String homeGoalLeftAfternoon(Object minutes) {
    return '還差 $minutes 分鐘，下午有空就出發。';
  }

  @override
  String homeGoalLeftEvening(Object minutes) {
    return '還差 $minutes 分鐘，晚上有空隨時出發。';
  }

  @override
  String get homeTodayFocus => '今日專注';

  @override
  String homeStreakDays(int days) {
    return '連續 $days 天';
  }

  @override
  String homeGoalMinutes(int goal) {
    return '/ $goal 分';
  }

  @override
  String homeScheduleSummary(int count, int done) {
    return '今日日程 · $count 項 · 完成 $done';
  }

  @override
  String homeNextSchedule(String title, String time) {
    return '下一項 · $title · $time';
  }

  @override
  String get homeDepart => '出發';

  @override
  String get homeViewSchedule => '查看日程 ›';

  @override
  String homeCurrentTrek(String region) {
    return '進行中 · $region';
  }

  @override
  String get homeStartJourney => '開始一段旅程';

  @override
  String get homeStartJourneySubtitle => '挑選一條世界路線，馬上出發';

  @override
  String get homePartySemantics => '結伴徒步，發起組隊';

  @override
  String get homePartyTitle => '結伴徒步';

  @override
  String get homePartySubtitle => '找好友一起走一段路 · 最多 4 人';

  @override
  String get homePartyCreate => '發起';

  @override
  String homeRouteMeta(String km, int difficulty) {
    return '$km km · 難度 $difficulty';
  }

  @override
  String get homeEditorsNote => '—— 編輯手記';

  @override
  String get homeOrphanSnapshotTitle => '發現無法復原的未結算紀錄';

  @override
  String homeOrphanSnapshotBody(String routeId) {
    return '此路線已從目錄移除（$routeId），紀錄無法復原，可清理後繼續。';
  }

  @override
  String get homeOrphanSnapshotDiscard => '清理紀錄';

  @override
  String homePendingFocusDetected(String route) {
    return '偵測到未結算專注：$route';
  }

  @override
  String homePendingFocusMinutes(int minutes) {
    return '已記錄 $minutes 分鐘';
  }

  @override
  String get homeDiscard => '丟棄';

  @override
  String get homeDiscardPendingSemantics => '丟棄未結算專注';

  @override
  String get homeResumeTimer => '恢復計時';

  @override
  String get homeDiscardPendingTitle => '丟棄未結算專注';

  @override
  String homeDiscardPendingMessage(Object minutes) {
    return '確認丟棄？已記錄的 $minutes 分鐘不會計入旅程。';
  }

  @override
  String get homeSeason1Kicker => '時令策展 · 立冬';

  @override
  String get homeSeason1Title => '去看今冬第一場雪線';

  @override
  String get homeSeason1Desc => '冷空氣南下，雪線正悄悄降低。';

  @override
  String get homeSeason2Kicker => '時令策展 · 深秋';

  @override
  String get homeSeason2Title => '去山裡撿一片紅葉';

  @override
  String get homeSeason2Desc => '層林盡染，一年裡最濃的秋天。';

  @override
  String get homeSeason3Kicker => '時令策展 · 春日';

  @override
  String get homeSeason3Title => '去看漫山草甸返青';

  @override
  String get homeSeason3Desc => '雪線退去，草甸與雲海依次醒來。';

  @override
  String get homeSeason4Kicker => '時令策展 · 夏日';

  @override
  String get homeSeason4Title => '去火山口等一場日出';

  @override
  String get homeSeason4Desc => '七月開山，黎明前登上劍峰。';

  @override
  String get homeMoodCloudSea => '雲海之上';

  @override
  String get homeMoodPilgrimage => '朝聖長線';

  @override
  String get homeMoodSnowline => '雪線挑戰';

  @override
  String get homeMoodDayHike => '一日山野';

  @override
  String get homeQuote1 => '行到水窮處，坐看雲起時。';

  @override
  String get homeQuote2 => '會當凌絕頂，一覽眾山小。';

  @override
  String get homeQuote3 => '路漫漫其修遠兮，吾將上下而求索。';

  @override
  String get homeQuote4 => '山就在那裡。';

  @override
  String get homeQuote5 => '心遠地自偏。';

  @override
  String get homeQuote6 => '一蓑煙雨任平生。';

  @override
  String get homeQuote7 => '採菊東籬下，悠然見南山。';

  @override
  String get homeQuote8 => '我見青山多嫵媚。';

  @override
  String get homeQuote9 => '千里之行，始於足下。';

  @override
  String get homeQuote10 => '不積跬步，無以至千里。';

  @override
  String get homeQuote11 => '慢下來，才看得見風景。';

  @override
  String get homeQuote12 => '山不向我走來，我便向山走去。';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSubtitle => '介面與內容的顯示語言';

  @override
  String get settingsLanguageFollowSystemHint => '跟隨裝置語言自動配對';

  @override
  String get settingsLanguageSystem => '跟隨系統';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageZhHant => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageJa => '日本語';

  @override
  String get settingsDefaultNickname => '山行者';

  @override
  String get storyComingSoon => '敘事籌備中';

  @override
  String get storyComingSoonHint => '這條路線的手記與照片文案仍在籌備，完成後會隨更新自動補齊。';

  @override
  String focusSessionsToday(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日 $count 次專注',
    );
    return '$_temp0';
  }

  @override
  String get commonDone => '完成';

  @override
  String get commonNext => '下一步';

  @override
  String get commonPrevious => '上一步';

  @override
  String get commonAdd => '新增';

  @override
  String get commonGotIt => '知道了';

  @override
  String get commonShare => '分享';

  @override
  String get commonExpand => '展開';

  @override
  String get commonCollapse => '收起';

  @override
  String commonElevationMeters(int meters) {
    return '海拔 ${meters}m';
  }

  @override
  String get focusSessionTimerHintCountdown => '設定目標時長，走完自動結算';

  @override
  String get focusSessionTimerHintCountup => '不設目標，自由心流，隨時停下結束';

  @override
  String get focusSessionTimerHintPomodoro => '按固定節奏行軍與歇腳，循環推進';

  @override
  String get focusSessionCloseDeparture => '關閉出發設定';

  @override
  String get focusSessionReady => '準備踏上山路';

  @override
  String get focusSessionTimerMode => '計時模式';

  @override
  String focusSessionDurationMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String focusSessionPomoPerRound(int minutes) {
    return '$minutes 分鐘 / 輪';
  }

  @override
  String get focusSessionTimerCountdown => '倒計時';

  @override
  String get focusSessionTimerCountup => '正計時';

  @override
  String get focusSessionTimerPomodoro => '番茄';

  @override
  String get focusSessionCountupDescription =>
      '從 00:00 開始自由向上計時（單次上限 240 分鐘），不被倒計時鬧鐘打斷心流，隨時點擊「結束專注」按實際時長結算里程。';

  @override
  String get focusSessionTagsSection => '專注事務標籤';

  @override
  String get focusSessionNewTag => '新建標籤';

  @override
  String get focusSessionTagPlaceholder => '輸入標籤名（如：論文修改）';

  @override
  String get focusSessionDeveloperOptions => '開發者選項';

  @override
  String get focusSessionDistractionMonitor => '專注防分心監測';

  @override
  String focusSessionDistractionHint(int seconds) {
    return '切出超過 $seconds 秒將溫和暫停計時';
  }

  @override
  String get focusSessionDistractionOffHint => '切出監測已關閉，不會自動暫停計時';

  @override
  String focusSessionRouteMeta(String distance, int difficulty, int days) {
    return '$distance km · 難度 $difficulty · 建議 $days 天';
  }

  @override
  String get focusSessionInviteTitle => '邀請好友一起';

  @override
  String get focusSessionInviteSubtitle => '選好路線後，找朋友結伴同行';

  @override
  String get focusSessionInvite => '邀請';

  @override
  String focusSessionPomoFocus(int minutes) {
    return '行軍 $minutes 分';
  }

  @override
  String focusSessionPomoBreak(int minutes) {
    return '歇腳 $minutes 分';
  }

  @override
  String focusSessionPomoRounds(int count) {
    return '× $count 輪';
  }

  @override
  String focusSessionPomoLongBreak(int minutes) {
    return '長歇 $minutes 分';
  }

  @override
  String get focusSessionPomoExplanation => '完成一輪行軍自動進入歇腳，歇腳期間計時暫停、不產生行進里程。';

  @override
  String focusSessionTagSelected(String name) {
    return '$name，已選中';
  }

  @override
  String focusSessionMoreTags(int count) {
    return '更多 +$count';
  }

  @override
  String get focusSessionHoursMinutes => '小時:分鐘';

  @override
  String get focusSessionDemoSpeedTitle => 'Demo 行進倍速體驗';

  @override
  String get focusSessionDemoSpeedDescription =>
      '開啟 60× 後 1 秒等於 1 分鐘，便於快速體驗里程碑奇遇';

  @override
  String get focusSessionDepart => '出發';

  @override
  String get focusSessionSoundWind => '山風';

  @override
  String get focusSessionSoundStream => '溪流';

  @override
  String get focusSessionSoundCampfire => '營火';

  @override
  String get focusSessionSoundRain => '細雨';

  @override
  String get focusSessionSoundBirds => '鳥鳴';

  @override
  String get focusSessionSoundFootsteps => '腳步';

  @override
  String get focusSessionSoundLeaves => '林葉';

  @override
  String get focusSessionSoundSnowWind => '風雪';

  @override
  String get focusSessionSoundCrickets => '夜蟲';

  @override
  String get focusSessionRouteMissing => '路線不存在或已下架';

  @override
  String focusSessionMomentSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已記 $count 段隨筆 · 拍下 $count 張照片',
    );
    return '$_temp0';
  }

  @override
  String focusSessionMomentAfterSession(String summary) {
    return '$summary（結束後可查看）';
  }

  @override
  String get focusSessionOvertime => '心流加班中';

  @override
  String focusSessionTargetMode(int minutes) {
    return '目標 $minutes 分鐘';
  }

  @override
  String get focusSessionCountupMode => '自由正計時';

  @override
  String focusSessionPomodoroRound(int round, int cycles, String phase) {
    return '第 $round/$cycles 輪 · $phase';
  }

  @override
  String get focusSessionPhaseFocus => '行軍';

  @override
  String get focusSessionPhaseShortBreak => '歇腳';

  @override
  String get focusSessionPhaseLongBreak => '長歇';

  @override
  String get focusSessionSprintFinish => '衝刺終點';

  @override
  String focusSessionNextStop(String name) {
    return '下一站 $name';
  }

  @override
  String focusSessionPartyTag(String tag) {
    return '$tag · 結伴同行';
  }

  @override
  String get focusSessionSelf => '我';

  @override
  String get focusSessionTeammateFallback => '隊友';

  @override
  String get focusSessionMixer => '環境音混音';

  @override
  String get focusSessionMoreOptions => '更多選項';

  @override
  String focusSessionSpeedSemantics(int multiplier) {
    return 'Demo 倍速 $multiplier×，點擊切換';
  }

  @override
  String get focusSessionPausedTitle => '已暫停行進';

  @override
  String get focusSessionPausedHint => '旅者正在原地休整，點擊繼續按鈕恢復';

  @override
  String get focusSessionResume => '繼續行進';

  @override
  String get focusSessionPause => '暫停';

  @override
  String get focusSessionEnd => '結束專注';

  @override
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  ) {
    return '已走 +$walked · 已行 $percent% · 剩餘 $remaining';
  }

  @override
  String get focusSessionMixerTitle => '環境音混音台';

  @override
  String get focusSessionUnmute => '取消靜音';

  @override
  String get focusSessionMuteAll => '全部靜音';

  @override
  String focusSessionVolumeSemantics(String label) {
    return '$label 音量，百分比';
  }

  @override
  String focusSessionTargetReached(int minutes) {
    return '已達成 $minutes 分鐘目標！';
  }

  @override
  String get focusSessionTargetPrompt => '旅者仍在山路上等待你的決定：現在紮營結算，或繼續心流加班積累更多里程。';

  @override
  String get focusSessionContinueOvertime => '繼續心流前行';

  @override
  String get focusSessionCampAndSettle => '紮營並結算';

  @override
  String get focusSessionEndTitle => '本次先紮營休息？';

  @override
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  ) {
    return '本次「$tag」有效專注 $minutes 分鐘（累計 $elapsed），將為你結算 $distance 行程並保存斷點。';
  }

  @override
  String get focusSessionContinueFocus => '繼續專注';

  @override
  String get focusSessionConfirmCamp => '確認紮營';

  @override
  String get focusSessionAbandonTitle => '提前紮營，保存本次進度';

  @override
  String get focusSessionAbandonMessage => '不必苛責自己：已走里程會完整保留在斷點處，隨時可以回來繼續。';

  @override
  String get focusSessionSlideToCamp => '向右滑動確認紮營';

  @override
  String get focusSessionCampProgressSemantics => '紮營確認進度，百分比';

  @override
  String get focusSessionBackToFocus => '返回專注';

  @override
  String focusSessionPartyOnline(int count) {
    return '隊友 $count 人線上';
  }

  @override
  String focusSessionPartyWalked(String km, String goal) {
    return '隊伍已同走 $km km$goal';
  }

  @override
  String focusSessionPartyGoalRemainingMinutes(int remaining) {
    return ' · 目標還差 $remaining 分鐘';
  }

  @override
  String focusSessionPartyGoalRemainingKm(String remaining) {
    return ' · 目標還差 $remaining km';
  }

  @override
  String focusSessionPartyGoalMinutes(int target) {
    return '隊伍目標 · $target 分鐘';
  }

  @override
  String focusSessionPartyGoalDoneMinutes(int done) {
    return '已完成 $done 分鐘';
  }

  @override
  String focusSessionPartyGoalKm(String target) {
    return '隊伍目標 · $target km';
  }

  @override
  String focusSessionPartyGoalDoneKm(String done) {
    return '已完成 $done km';
  }

  @override
  String focusSessionMilestoneReached(String name) {
    return '已抵達里程碑「$name」';
  }

  @override
  String focusSessionEncounterUnlocked(String title) {
    return '奇遇解鎖：$title';
  }

  @override
  String focusSessionEncounterSubtitle(String name) {
    return '$name · 結束後可查看明信片';
  }

  @override
  String focusSessionSettleFailed(String error) {
    return '結算失敗：$error';
  }

  @override
  String get focusSessionDefaultTag => '深度工作';

  @override
  String focusSessionAwayNotice(int seconds) {
    return '剛剛離開頁面 $seconds 秒，已溫和暫停，點擊繼續前行';
  }

  @override
  String get settlementDefaultTag => '靜心探索';

  @override
  String get settlementOtherMoments => '這一程的其他拾光';

  @override
  String get settlementStoredInBag => '已收入行囊';

  @override
  String settlementEncounterPostcards(int count) {
    return '沿途奇遇明信片 ($count)';
  }

  @override
  String get settlementEncountersCollected => '已收入奇遇圖鑑';

  @override
  String settlementTodayStats(int minutes, int days) {
    return '今日累計專注 $minutes 分鐘 · 連續專注 $days 天';
  }

  @override
  String settlementPosterFailed(String error) {
    return '海報生成失敗：$error';
  }

  @override
  String get settlementSaveCard => '儲存卡片';

  @override
  String get settlementSavedToGallery => '已保存到相簿';

  @override
  String settlementSaveFailed(String error) {
    return '保存失敗：$error';
  }

  @override
  String settlementShareFailed(String error) {
    return '分享失敗：$error';
  }

  @override
  String settlementShareText(String route, String distance) {
    return '$route · 本次行進 +$distance';
  }

  @override
  String get settlementArrived => '抵達路線終點';

  @override
  String get settlementCampRested => '今日紮營休息';

  @override
  String settlementCampHeader(String status, String tag) {
    return '$status · $tag';
  }

  @override
  String get settlementEffectiveFocus => '有效專注';

  @override
  String get settlementSessionDistance => '本次行進';

  @override
  String get settlementCumulativeProgress => '累計進度';

  @override
  String settlementProgressSemantics(String percent) {
    return '累計進度 $percent%';
  }

  @override
  String settlementWalkedKm(String km) {
    return '已走 $km km';
  }

  @override
  String settlementTotalKm(String km) {
    return '全程 $km km';
  }

  @override
  String get settlementCheckpointSaved => '斷點已保存，下次從目前位置繼續。';

  @override
  String settlementOverflow(String distance) {
    return '超出終點的 $distance 已計入你的累計總里程';
  }

  @override
  String settlementMilestoneUnlocked(String names) {
    return '解鎖新里程碑：$names';
  }

  @override
  String get settlementSouvenirBackSemantics => '路線紀念卡背面';

  @override
  String get settlementSouvenirFrontSemantics => '路線紀念卡，輕觸翻開';

  @override
  String get settlementSouvenirDelivered => '路線紀念品已送達';

  @override
  String get settlementTapToFlip => '輕觸翻開紀念卡';

  @override
  String get settlementSouvenirBaseHint => '將自動陳列於「基地」陳列櫃中';

  @override
  String get settlementContinueBag => '收入行囊';

  @override
  String get settlementContinueSouvenir => '去「基地」陳列紀念品';

  @override
  String get settlementContinuePostcards => '去「基地」查看新奇遇明信片';

  @override
  String get settlementBackHome => '回到首頁';

  @override
  String get settlementAgain => '再來一次';

  @override
  String get settlementGenerateShareCard => '生成分享卡';

  @override
  String get settlementTodayPage => '今日一頁';

  @override
  String get settlementRoutePhotos => '路線影像';

  @override
  String get settlementSavedDiary => '已收入基地「山行日記」';

  @override
  String get settlementTripData => '本次行程資料';

  @override
  String settlementMomentSemantics(String title, String place) {
    return '$title，$place';
  }

  @override
  String get archiveLoadFailed => '專注記錄載入失敗';

  @override
  String archivePeriodRecordsTitle(String period) {
    return '$period專注記錄';
  }

  @override
  String archivePeriodRecordsSubtitle(
    String range,
    String duration,
    int count,
  ) {
    return '$range · $duration · $count 次';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '$date專注記錄';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count 次專注';
  }

  @override
  String get archiveEmptyStartTitle => '從一段專注開始';

  @override
  String get archiveEmptyStartDescription => '完成專注後，這裡會顯示時長趨勢、堅持日曆和專注時段。';

  @override
  String get archiveEmptyRangeTitle => '這個時段還沒有專注記錄';

  @override
  String get archiveEmptyRangeDescription => '換一個時間範圍，或從一段專注開始。';

  @override
  String get archiveEmptyFilteredTitle => '目前篩選尚無記錄';

  @override
  String get archiveEmptyFilteredDescription => '清除標籤篩選，查看目前範圍的全部記錄。';

  @override
  String get archiveStartFocus => '開始專注';

  @override
  String get archiveClearTagFilter => '清除篩選';

  @override
  String get archiveDataLabel => '專注資料';

  @override
  String get archiveAnalysisTitle => '專注分析';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '週';

  @override
  String get archiveRangeMonth => '月';

  @override
  String get archiveRangeYear => '年';

  @override
  String get archiveRangeSemantics => '統計範圍';

  @override
  String get archiveAllTags => '全部標籤';

  @override
  String get archivePeriodToday => '今日';

  @override
  String get archivePeriodWeek => '本週';

  @override
  String get archivePeriodMonth => '本月';

  @override
  String get archivePeriodYear => '今年';

  @override
  String archivePeriodFocus(String period) {
    return '$period專注';
  }

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '$days 個活躍日 · $count 次專注';
  }

  @override
  String get archiveMinuteUnit => ' 分鐘';

  @override
  String get archiveHourUnit => ' 小時';

  @override
  String get archiveKmUnit => ' 公里';

  @override
  String get archiveSessionCountUnit => ' 次';

  @override
  String get archiveSessionCount => '專注次數';

  @override
  String get archiveDailyAverage => '活躍日均';

  @override
  String get archiveDistance => '行進里程';

  @override
  String get archiveOverviewCaption => '專注投入與行進產出';

  @override
  String get archiveViewRecords => '查看記錄';

  @override
  String get archiveNoPreviousComparison => '尚無上期比較';

  @override
  String archivePuritySemantics(String value) {
    return '零分心純淨率 $value';
  }

  @override
  String get archiveNoData => '尚無資料';

  @override
  String get archiveZeroDistraction => '零分心';

  @override
  String get archiveHeatmapTitle => '堅持日曆';

  @override
  String get archiveHeatmapSubtitle => '近 16 週 · 每格代表一天';

  @override
  String get archiveWeekdayMondayShort => '一';

  @override
  String get archiveWeekdayTuesdayShort => '二';

  @override
  String get archiveWeekdayWednesdayShort => '三';

  @override
  String get archiveWeekdayThursdayShort => '四';

  @override
  String get archiveWeekdayFridayShort => '五';

  @override
  String get archiveWeekdaySaturdayShort => '六';

  @override
  String get archiveWeekdaySundayShort => '日';

  @override
  String get archiveLess => '少';

  @override
  String get archiveMore => '多';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '$date 專注 $minutes 分鐘，主要標籤「$tag」';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '$date 專注 $minutes 分鐘';
  }

  @override
  String get archiveHoursTitle => '專注時段';

  @override
  String get archiveHoursSubtitle => '一天中的專注分布';

  @override
  String archiveHourLabel(int hour) {
    return '$hour時';
  }

  @override
  String get archivePeakWindow => '高效時段 ';

  @override
  String get archivePeakHint => '完成首次專注後生成時段建議';

  @override
  String get archiveHourlyPeakEmpty => '暫無足夠記錄';

  @override
  String get archiveTrendSelectHint => '輕觸柱條查看時段明細';

  @override
  String archiveTrendDetail(String label, int minutes, int count) {
    return '$label · $minutes 分鐘 · $count 次';
  }

  @override
  String get archiveTrendTitle => '專注趨勢';

  @override
  String archiveTrendSubtitle(String range) {
    return '$range · 單位：分鐘';
  }

  @override
  String archiveTrendBarSemantics(String label, int minutes) {
    return '$label $minutes 分鐘';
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
  String get archiveTagTitle => '專注標籤';

  @override
  String get archiveTagStudy => '學業備考';

  @override
  String get archiveTagRead => '閱讀研習';

  @override
  String get archiveTagWrite => '寫作創作';

  @override
  String get archiveTagSubtitle => '時間投入佔比';

  @override
  String get archiveTagEmpty => '目前範圍尚無標籤記錄';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '$minutes 分鐘 · $pct%';
  }

  @override
  String get archiveCloseRecords => '關閉記錄';

  @override
  String get archiveRecordsEmpty => '這個時段還沒有專注記錄。';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '$date · 分心 $count 次';
  }

  @override
  String get archiveReportSubtitle => '旅程報告';

  @override
  String archiveReplayProgress(String progress, String total) {
    return '回放進度：$progress / $total km';
  }

  @override
  String get archiveReplaying => '重播中';

  @override
  String get archiveReplay => '回放軌跡';

  @override
  String get archiveReplaySemantics => '回放進度';

  @override
  String get archiveTotalInvestment => '總投入';

  @override
  String get archiveDistractionCount => '分心次數';

  @override
  String get archiveAbandonCount => '放棄斷點';

  @override
  String archiveCountTimes(int count) {
    return '$count 次';
  }

  @override
  String get archiveSessionSegments => '專注分段記錄';

  @override
  String get archiveNoSegments => '尚無分段明細';

  @override
  String get archiveReportMissing => '報告已不存在';

  @override
  String archiveSessionDetail(int minutes, int distractions) {
    return '有效 $minutes 分鐘 · 分心 $distractions 次';
  }

  @override
  String collectionEncounterBookTitle(int owned, int total) {
    return '奇遇明信片冊 ($owned/$total)';
  }

  @override
  String get collectionEncounterBookSubtitle => '基地 · 明信片架';

  @override
  String get collectionSavePostcardPng => '儲存明信片 PNG';

  @override
  String get collectionPostcardFilter => '明信片篩選';

  @override
  String get collectionFilterAll => '全部';

  @override
  String get collectionFilterWildlife => '野生生物';

  @override
  String get collectionFilterVista => '風景';

  @override
  String get collectionFilterUnlocked => '已解鎖';

  @override
  String get collectionNoUnlockedPostcards => '尚無已解鎖的明信片';

  @override
  String get collectionEncounterEmptyHint =>
      '每次專注抵達路線沿途里程碑時，將自動收錄野生生物與山野風景明信片。';

  @override
  String get collectionBackToPostcards => '← 返回明信片架';

  @override
  String get collectionFallbackRoute => '山野路線';

  @override
  String collectionViewRoute(String route) {
    return '查看對應路線：$route →';
  }

  @override
  String get collectionPostcardSaved => '已儲存明信片到相簿';

  @override
  String get collectionGalleryPermissionDenied => '未獲得相簿儲存權限';

  @override
  String collectionSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String collectionShareFailed(String error) {
    return '分享失敗：$error';
  }

  @override
  String get collectionEncounterNotMetWildlife => '未邂逅生靈';

  @override
  String get collectionEncounterNotMetVista => '未邂逅勝景';

  @override
  String collectionEncounterUnlockHint(String route, String milestone) {
    return '抵達「$route · $milestone」解鎖';
  }

  @override
  String get collectionFallbackTrail => '山路';

  @override
  String collectionSouvenirBookTitle(int owned, int total) {
    return '紀念品收藏冊 ($owned/$total)';
  }

  @override
  String get collectionSouvenirBookSubtitle => '基地 · 陳列櫃';

  @override
  String get collectionBackToSouvenirs => '← 返回全部紀念品';

  @override
  String collectionViewRouteNoArrow(String route) {
    return '查看對應路線：$route';
  }

  @override
  String get collectionSouvenirLocked => '未獲得紀念品';

  @override
  String collectionSouvenirUnlockHint(String route) {
    return '走完「$route」解鎖';
  }

  @override
  String get collectionAchievementTitle => '成就圖鑑';

  @override
  String get collectionAchievementSubtitle => '壁爐微光 · 歷程印記';

  @override
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  ) {
    return '$title進度 $current/$target';
  }

  @override
  String get collectionPostcardWildlife => '沿途野生生物';

  @override
  String get collectionPostcardVista => '山野風光';

  @override
  String get collectionNewlyCollected => '本次新收錄';

  @override
  String collectionObtainedDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get storeTitle => '山野商店';

  @override
  String get storeSubtitle => '路線與會員權益';

  @override
  String get storeRestorePurchases => '恢復購買';

  @override
  String get storePremiumRoutes => '精品路線買斷';

  @override
  String storeFreeRoutes(int count) {
    return '免費開放路線 ($count 條)';
  }

  @override
  String storeRouteDistanceFree(String distance) {
    return '$distance km · 免費';
  }

  @override
  String storeRouteUnlockedToast(String route) {
    return '已解鎖「$route」';
  }

  @override
  String get storeProActivatedToast => '已開啟 FocusTrail Pro（Demo 演示權限已啟用）';

  @override
  String storeRestoreToast(int count) {
    return '已恢復本機與商店權益（共 $count 條已解鎖路線）';
  }

  @override
  String get storeProPassTitle => '全境山野通行證';

  @override
  String get storeProBenefitRoutes => '· 解鎖全部精品與 Pro 專屬路線';

  @override
  String get storeProBenefitJourneys => '· 無限擱置同時行進的旅程數（免費版上限 3 條）';

  @override
  String get storeProBenefitReports => '· 完整旅程分段報告與高清分享海報';

  @override
  String get storeAnnualPrice => '年付 · 首年 ¥45';

  @override
  String get storeAnnualRenewal => '次年起 ¥68/年';

  @override
  String get storeMonthlyPrice => '月付 · ¥18/月';

  @override
  String get storeCancelAnytime => '隨時可取消';

  @override
  String get storeProActive => '已啟用 Pro 全境通行證 ✓';

  @override
  String get storeStartTrial => '免費試用 7 天並開通（Demo 演示）';

  @override
  String get storeTrialDisclaimer =>
      '7 天免費試用，到期前 24 小時可隨時取消，不產生自動扣費（Demo 本機模擬）';

  @override
  String get storeUnlocked => '已解鎖';

  @override
  String get storePriceTbd => '價格待定';

  @override
  String get storeProOnly => 'Pro 專屬';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsHeaderKicker => '偏好與帳號';

  @override
  String get settingsLocalFirst => '本機優先';

  @override
  String settingsAccountDemoConnected(String time) {
    return '示範帳號已連線 · 上次同步 $time';
  }

  @override
  String get settingsAccountJustNow => '剛剛';

  @override
  String get settingsAccountLocalOnly => '本機模式 · 資料僅儲存在此裝置';

  @override
  String get settingsSectionFocus => '專注';

  @override
  String get settingsSectionSchedule => '課表與提醒';

  @override
  String get settingsSectionAppearance => '外觀與體驗';

  @override
  String get settingsSectionData => '資料與支援';

  @override
  String get settingsSectionDanger => '危險操作';

  @override
  String get settingsDailyGoalTitle => '每日專注目標';

  @override
  String get settingsDailyGoalSubtitle => '按自己的節奏累積';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '$minutes 分';
  }

  @override
  String get settingsGraceTitle => '切出寬限期';

  @override
  String get settingsGraceSubtitle => '超過等待時間後記為一次分心';

  @override
  String settingsGraceSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get settingsGraceOff => '關閉';

  @override
  String get settingsDistractionTitle => '分心監測';

  @override
  String get settingsDistractionSubtitle => '切出應用程式時溫和提醒並記錄';

  @override
  String get settingsScreenOnTitle => '專注時螢幕恆亮';

  @override
  String get settingsScreenOnSubtitle => '避免計時過程中自動休眠';

  @override
  String get settingsReminderTitle => '課表提醒';

  @override
  String get settingsReminderPermissionDenied => '未取得通知權限，提醒無法送達。請到系統設定中允許通知。';

  @override
  String get settingsReminderSubtitle => '到點輕提醒；專注中／當天已出發不打擾';

  @override
  String get settingsThemeTitle => '主題';

  @override
  String get settingsThemeSubtitle => '選擇更適合目前環境的顯示方式';

  @override
  String get settingsThemeLight => '淺色素紙';

  @override
  String get settingsThemeDark => '深色山夜';

  @override
  String get settingsThemeSelectedLight => '已選擇淺色素紙主題';

  @override
  String get settingsThemeSelectedDark => '已選擇深色山夜主題';

  @override
  String get settingsMapTitle => '地圖底圖';

  @override
  String get settingsMapSubtitle => 'OpenFreeMap Liberty 標準路網';

  @override
  String get settingsMapFollowTheme => '隨主題';

  @override
  String get settingsAnimationTitle => '基地微動畫';

  @override
  String get settingsAnimationSubtitle => '關閉後可減少動態效果與耗電';

  @override
  String get settingsExportTitle => '匯出設定與紀錄';

  @override
  String get settingsExportSubtitle => '產生 JSON 檔案，保留專注與旅程資料';

  @override
  String get settingsExportBusy => '匯出中';

  @override
  String get settingsExportAction => '匯出';

  @override
  String get settingsExportDone => '已匯出專注與旅程資料 (JSON)';

  @override
  String settingsExportFailed(String error) {
    return '匯出失敗：$error';
  }

  @override
  String get settingsRestoreTitle => '恢復購買';

  @override
  String get settingsRestoreSubtitle => '重新驗證已解鎖的路線權益';

  @override
  String get settingsRestoreBusy => '驗證中';

  @override
  String get settingsRestoreAction => '同步';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已驗證 $count 條已解鎖路線權益',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreFailed(String error) {
    return '恢復購買失敗：$error';
  }

  @override
  String get settingsReplayTitle => '重看首次引導';

  @override
  String get settingsReplaySubtitle => '重新了解專注與旅程的基本用法';

  @override
  String get settingsViewAction => '查看';

  @override
  String get settingsPrivacyTitle => '關於與隱私';

  @override
  String get settingsPrivacySubtitle => '查看資料儲存與隱私說明';

  @override
  String get settingsPrivacyAction => '了解';

  @override
  String get settingsPrivacyToast => '不蒐集位置資訊，資料預設僅存本機；連線雲端同步後示範資料才標記為已同步';

  @override
  String get settingsResetDemoTitle => '重設 Demo 資料';

  @override
  String get settingsResetDemoSubtitle => '恢復初始範例狀態，目前變更將被覆蓋';

  @override
  String get settingsResetDemoMessage => '確認重設為初始範例狀態？目前所有變更將被覆蓋。';

  @override
  String get settingsResetDemoDone => '已重設為初始 Demo 資料';

  @override
  String get settingsClearAllTitle => '清除全部資料';

  @override
  String get settingsClearAllSubtitle => '刪除旅程、日記、照片與專注紀錄';

  @override
  String get settingsClearAllMessage => '確認清除全部旅程、日記與照片？';

  @override
  String get settingsClearAllConfirm => '清除';

  @override
  String get settingsClearAllDone => '已清除全部資料';

  @override
  String get settingsSignOutTitle => '登出示範帳號';

  @override
  String get settingsSignOutMessage => '登出後將停止雲端同步示範，本機資料不受影響。';

  @override
  String get settingsSignOutConfirm => '登出';

  @override
  String get settingsSignOutDone => '已登出示範帳號';

  @override
  String get settingsSyncConnected => '已連線示範雲端同步';

  @override
  String get settingsSyncConnect => '連線同步';

  @override
  String get settingsSyncDisconnect => '中斷同步';

  @override
  String get settingsDecrease => '減少';

  @override
  String get settingsIncrease => '增加';

  @override
  String get settingsFooterTagline => '純淨無社群 · 隱私零位置蒐集';

  @override
  String get onboardingSlide1Kicker => 'FOCUSTRAIL · 專注徒步';

  @override
  String get onboardingSlide1Title => '讓每一次專注\n都走在真實的路上';

  @override
  String get onboardingSlide1Body =>
      '選擇一條真實世界健行路線。開始專注，螢幕上的旅人便沿 1:1 地圖軌跡一步步向前行進。';

  @override
  String get onboardingSlide2Kicker => '1 分鐘 = 100 公尺';

  @override
  String get onboardingSlide2Title => '溫和的斷點保留\n不設焦慮懲罰';

  @override
  String get onboardingSlide2Body =>
      '短暫切出 20 秒內無懲罰；中途放棄也會保留已走斷點。隨時停下紮營，下次從原地繼續出發。';

  @override
  String get onboardingSlide3Kicker => '零門檻 · 本機優先';

  @override
  String get onboardingSlide3Title => '無需註冊與定位\n把山野收進你的基地';

  @override
  String get onboardingSlide3Body =>
      '走完路線解鎖專屬紀念品，陳列在 2.5D 室內基地。專注結束提醒僅作本機提示，不蒐集任何位置隱私。';

  @override
  String onboardingInitFailed(String error) {
    return '初始化失敗，請重試（$error）';
  }

  @override
  String get onboardingStart => '踏上旅程';

  @override
  String get onboardingContinue => '繼續';

  @override
  String get onboardingSkipSemantics => '跳過引導';

  @override
  String get onboardingSkip => '跳過';

  @override
  String get onboardingRuleTitle => '專注換算';

  @override
  String get onboardingRuleTier => '標準檔位';

  @override
  String get onboardingRuleHint => '寬限期 20 秒內切出不計分心 · 斷點座標自動儲存';

  @override
  String get onboardingNoLocationTitle => '無需定位權限';

  @override
  String get onboardingNoLocationBody => '純專注時長驅動 · 零位置蒐集';

  @override
  String get onboardingNotifySemantics => '開啟專注結束通知';

  @override
  String get onboardingNotifyEnabled => '已開啟專注結束提醒';

  @override
  String get onboardingNotifyAction => '開啟專注結束通知（選填）';

  @override
  String get onboardingNotifyDenied => '未取得通知權限，可稍後在系統設定中開啟';

  @override
  String get onboardingInitFailedRetry => '初始化失敗，請重試';

  @override
  String get settingsReplayConfirmTitle => '重看首次引導？';

  @override
  String get settingsReplayConfirmMessage => '將回到引導頁重新走一遍流程，既有資料不受影響。';

  @override
  String get onboardingNotifyGrant => '授權';

  @override
  String onboardingPageSemantics(int page) {
    return '第 $page 頁';
  }

  @override
  String get onboardingPreparing => '正在準備…';

  @override
  String get commonSaveFailed => '儲存失敗，請重試';

  @override
  String get commonDeleteFailed => '刪除失敗，請重試';

  @override
  String get cabinDeleteJournalTitle => '刪除這篇隨記？';

  @override
  String get cabinDeleteJournalMessage => '刪除後無法復原。';

  @override
  String get cabinDeletePhotoTitle => '刪除這張照片？';

  @override
  String get cabinDeletePhotoMessage => '刪除後無法復原。';

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get scheduleWeekdayMon => '一';

  @override
  String get scheduleWeekdayTue => '二';

  @override
  String get scheduleWeekdayWed => '三';

  @override
  String get scheduleWeekdayThu => '四';

  @override
  String get scheduleWeekdayFri => '五';

  @override
  String get scheduleWeekdaySat => '六';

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
    return '$range 週$weekday';
  }

  @override
  String scheduleDateRangeSameMonth(DateTime start, int endDay) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString–$endDay日';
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
  String get scheduleHeaderMenuSemantics => '檢視選單';

  @override
  String get scheduleHeaderMenuFilteredSemantics => '檢視選單（已篩選）';

  @override
  String get scheduleHeaderCreateSemantics => '新增安排';

  @override
  String get scheduleModeDay => '日';

  @override
  String get scheduleModeThreeDay => '三日';

  @override
  String get scheduleModeWeek => '週';

  @override
  String scheduleModeSemantics(String label) {
    return '$label檢視';
  }

  @override
  String get scheduleMenuDayView => '日檢視';

  @override
  String scheduleMenuDaysView(int count) {
    return '$count 天檢視';
  }

  @override
  String get scheduleMenuToday => '回到今天';

  @override
  String get scheduleMenuPrevious => '上一週期';

  @override
  String get scheduleMenuNext => '下一週期';

  @override
  String get scheduleMenuExpandAll => '展開全部時段';

  @override
  String get scheduleMenuCollapseEmpty => '收合空閒時段';

  @override
  String get scheduleMenuFilterActive => '篩選（已啟用）';

  @override
  String get scheduleMenuFilterEnabled => '已啟用';

  @override
  String get scheduleMenuFullscreen => '全螢幕檢視';

  @override
  String get scheduleGridTimeAxis => '時段';

  @override
  String get scheduleGridCreate => '新增';

  @override
  String scheduleGridNow(String time) {
    return '現在 · $time';
  }

  @override
  String scheduleGridIdleHours(int hours) {
    return '空閒 $hours 小時';
  }

  @override
  String get scheduleGridExpand => '展開';

  @override
  String scheduleGridFreeSlot(String range, String duration) {
    return '$range · 空著 $duration';
  }

  @override
  String scheduleGridFlexibleCount(int count) {
    return '彈性 $count';
  }

  @override
  String get scheduleGridCreateHere => '在這裡排一件事';

  @override
  String scheduleNowSummaryMultiRemain(int days, String total, int remain) {
    return '$days 天已排 $total · 今天剩 $remain 分鐘';
  }

  @override
  String scheduleNowSummaryMulti(int days, String total) {
    return '$days 天已排 $total';
  }

  @override
  String scheduleNowSummaryOngoing(String title, int remain) {
    return '$title · 剩 $remain 分鐘';
  }

  @override
  String scheduleNowSummaryNext(String time, String title) {
    return '下一件 $time $title';
  }

  @override
  String get scheduleNowDayDone => '當天已過完';

  @override
  String get scheduleNowNoRemainingToday => '今天沒有剩餘安排';

  @override
  String get scheduleNowNoTimed => '當天沒有定時安排';

  @override
  String get scheduleNowStartFocusSemantics => '開始專注';

  @override
  String get scheduleNowFocus => '專注';

  @override
  String get scheduleNowLegendElapsed => '已過 ';

  @override
  String get scheduleNowLegendPlannedThen => ' · 接下來已排 ';

  @override
  String get scheduleNowLegendPlanned => '已排 ';

  @override
  String get scheduleNowLegendFree => '自由 ';

  @override
  String get scheduleBlockCompletedSuffix => ' 已完成';

  @override
  String scheduleBlockRemaining(int minutes) {
    return '剩 ${minutes}m';
  }

  @override
  String scheduleOvernightTime(String time) {
    return '次日 $time';
  }

  @override
  String get scheduleFlexibleLabel => '彈性';

  @override
  String get scheduleFlexibleTitle => '彈性待辦';

  @override
  String scheduleFlexibleSubtitle(DateTime date, String weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString $weekday · 彈性待辦';
  }

  @override
  String scheduleFlexibleProgress(int done, int total) {
    return '已完成 $done / $total 項 · 可一鍵排入當日空檔';
  }

  @override
  String get scheduleFlexibleEmpty => '今天沒有彈性待辦';

  @override
  String get scheduleFlexibleAdd => '新增彈性任務';

  @override
  String get scheduleFlexibleFallbackTag => '待辦';

  @override
  String get scheduleFlexibleScheduleIntoGap => '排入空檔';

  @override
  String get scheduleFlexibleMoveTomorrow => '順延明天';

  @override
  String scheduleOverlapTitle(int count) {
    return '同時段 $count 項安排';
  }

  @override
  String scheduleOverlapSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · 會並排顯示在網格裡';
  }

  @override
  String get scheduleOverlapAdd => '同時段再添一項';

  @override
  String get scheduleScopeTitle => '這是一條重複安排';

  @override
  String get scheduleScopeQuestion => '要把這次調整套用到哪些日期？';

  @override
  String get scheduleScopeOnce => '僅這一次';

  @override
  String scheduleScopeOnceHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '只調整 $dateString 的這一條，其他日期不變';
  }

  @override
  String get scheduleScopeThisAndFuture => '這次及以後';

  @override
  String scheduleScopeThisAndFutureHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '從 $dateString 起拆分，之後的安排一起調整';
  }

  @override
  String get scheduleScopeAll => '整個系列';

  @override
  String get scheduleScopeAllHint => '所有日期一起調整，單次例外會被清理';

  @override
  String get scheduleApplySingle => '僅本次';

  @override
  String get scheduleApplySingleHint => '只改這一天的安排，分類與備註保持不變';

  @override
  String get scheduleApplyThisAndFuture => '本次及以後';

  @override
  String get scheduleApplyThisAndFutureHint => '從這天起拆分，之後的安排一起改';

  @override
  String get scheduleApplyAll => '整個系列';

  @override
  String get scheduleApplyAllHint => '所有日期一起改，單次例外會被清理';

  @override
  String get scheduleEditorTitleNew => '新增日程';

  @override
  String get scheduleEditorTitleEdit => '編輯日程';

  @override
  String get scheduleEditorQuickFocus => '專注';

  @override
  String get scheduleEditorQuickDuplicate => '複製';

  @override
  String get scheduleEditorSeriesOnlyNotice => '分類與備註屬於整個系列，切到「整個系列」才能修改';

  @override
  String get scheduleEditorArrangeMode => '安排方式';

  @override
  String get scheduleEditorFixedHint => '固定在時間軸上的時段';

  @override
  String get scheduleEditorFlexibleHint => '歸入當日彈性區 · 可一鍵排入空檔';

  @override
  String get scheduleEditorArrangeFixed => '固定時段';

  @override
  String get scheduleEditorArrangeFlexible => '彈性任務';

  @override
  String get scheduleEditorDateSection => '日期';

  @override
  String get scheduleEditorTimeSection => '時間與時長';

  @override
  String scheduleEditorOverlapNotice(String names) {
    return '與 $names 重疊，將並排展示';
  }

  @override
  String scheduleEditorOverlapName(String name) {
    return '「$name」';
  }

  @override
  String scheduleEditorOverlapCount(int count) {
    return '$count 項安排';
  }

  @override
  String get scheduleEditorNotesSection => '備註';

  @override
  String get scheduleEditorNotesPlaceholder => '補充說明（選填）';

  @override
  String get scheduleEditorResetAuto => '恢復自動判定';

  @override
  String get scheduleEditorScopeSection => '作用範圍';

  @override
  String scheduleEditorQuickHint(String parts) {
    return '辨識：$parts';
  }

  @override
  String get scheduleEditorQuickApply => '套用';

  @override
  String get scheduleEditorTitlePlaceholder => '要做什麼？';

  @override
  String get scheduleEditorTitleLabel => '標題';

  @override
  String get scheduleEditorNoTag => '無標籤';

  @override
  String get scheduleEditorMore => '更多';

  @override
  String get scheduleFooterSkip => '跳過本次';

  @override
  String get scheduleFooterRestore => '恢復本次';

  @override
  String get scheduleDayToday => '今天';

  @override
  String get scheduleDayTomorrow => '明天';

  @override
  String get scheduleDayAfterTomorrow => '後天';

  @override
  String get scheduleRecurrenceNone => '不重複';

  @override
  String get scheduleRecurrenceDaily => '每天';

  @override
  String get scheduleRecurrenceWorkdays => '工作日';

  @override
  String get scheduleRecurrenceWeekly => '每週';

  @override
  String get scheduleRecurrenceMonthly => '每月';

  @override
  String get scheduleRecurrenceLongTerm => '長期有效';

  @override
  String scheduleRecurrenceEnd(int month, int day) {
    return '結束 $month/$day';
  }

  @override
  String get scheduleTimeEarlier15 => '提前 15 分鐘';

  @override
  String get scheduleTimeLater15 => '延後 15 分鐘';

  @override
  String scheduleTimeEndAt(String time) {
    return '$time 結束';
  }

  @override
  String get scheduleDurationDecrease15 => '減少 15 分鐘';

  @override
  String get scheduleDurationIncrease15 => '增加 15 分鐘';

  @override
  String scheduleDurationMinutesShort(int minutes) {
    return '$minutes 分';
  }

  @override
  String scheduleDurationMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String scheduleDurationHours(int hours) {
    return '$hours 小時';
  }

  @override
  String scheduleDurationHoursMinutes(int hours, int minutes) {
    return '$hours 小時 $minutes 分';
  }

  @override
  String get scheduleDurationZero => '0 分鐘';

  @override
  String get scheduleReminderAtStart => '開始時';

  @override
  String scheduleReminderBefore(int minutes) {
    return '提前 $minutes';
  }

  @override
  String get scheduleFilterTitle => '篩選與檢視工具';

  @override
  String get scheduleFilterSearchPlaceholder => '搜尋標題或備註';

  @override
  String get scheduleFilterSearchLabel => '搜尋';

  @override
  String get scheduleFilterByTag => '依分類篩選';

  @override
  String get scheduleFilterManageTags => '管理標籤';

  @override
  String get scheduleFilterClear => '清除';

  @override
  String get scheduleFilterDone => '完成';

  @override
  String get scheduleFilterCompletedThisPeriod => '本週期完成';

  @override
  String get scheduleFilterScheduledPrefix => '已排 ';

  @override
  String get scheduleTagManagerTitle => '標籤管理';

  @override
  String get scheduleTagManagerSubtitle => '日程分類與專注標籤共用一套；刪除後歷史紀錄仍保留';

  @override
  String get scheduleTagManagerNameLabel => '名稱';

  @override
  String get scheduleTagManagerNamePlaceholder => '標籤名稱';

  @override
  String get scheduleTagManagerAddSection => '新增標籤';

  @override
  String get scheduleTagManagerNewLabel => '新標籤';

  @override
  String get scheduleTagManagerNewPlaceholder => '例如：晨間散步';

  @override
  String get scheduleTagManagerAddButton => '新增';

  @override
  String get scheduleTagManagerConfirmDelete => '確認刪除';

  @override
  String get scheduleUndoAction => '復原';

  @override
  String get scheduleUndoCompleted => '已標記完成';

  @override
  String get scheduleUndoUncompleted => '已取消完成';

  @override
  String get scheduleUndoSkip => '已跳過本次';

  @override
  String get scheduleUndoRestore => '已恢復本次';

  @override
  String get scheduleUndoResetAuto => '已恢復自動判定';

  @override
  String scheduleUndoResized(int minutes) {
    return '時長改為 $minutes 分鐘';
  }

  @override
  String scheduleUndoMovedToDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '已移到 $dateString';
  }

  @override
  String get scheduleUndoRescheduled => '已改期';

  @override
  String scheduleUndoChangedTime(String time) {
    return '已改到 $time';
  }

  @override
  String scheduleUndoMovedToDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '已移到 $dateString $time';
  }

  @override
  String scheduleUndoCreated(String title) {
    return '已新增「$title」';
  }

  @override
  String get scheduleUntitled => '專注安排';

  @override
  String get scheduleUndoSaved => '已儲存安排';

  @override
  String get scheduleUndoSavedThis => '已儲存本次安排';

  @override
  String get scheduleUndoSplitSaved => '已拆分並儲存';

  @override
  String get scheduleUndoDeletedThis => '已刪除本次';

  @override
  String get scheduleUndoDeletedThisAndFuture => '已刪除這次及以後';

  @override
  String get scheduleUndoDeletedSeries => '已刪除整個系列';

  @override
  String get partyTitle => '結伴健行';

  @override
  String partyMemberSelfName(String nickname) {
    return '$nickname（我）';
  }

  @override
  String partySizeOption(int size) {
    return '$size 人';
  }

  @override
  String get partyCreateClose => '關閉建立房間';

  @override
  String get partyCreateGoalSection => '共同目標';

  @override
  String get partyCreateGoalOptional => '（選填）';

  @override
  String get partyCreateGoalNone => '不設目標';

  @override
  String get partyCreateGoalDuration => '專注時間';

  @override
  String get partyCreateGoalDistance => '同行里程';

  @override
  String get partyCreateGoalDurationLabel => '目標專注時間';

  @override
  String get partyCreateGoalDistanceLabel => '目標同行里程';

  @override
  String partyCreateMinutesValue(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String partyCreateKmValue(String km) {
    return '$km km';
  }

  @override
  String get partyCreateGoalHint => '有目標時全隊共用一個目標；沒有目標也能一起走。無論哪種，大家走的都是同一條路線。';

  @override
  String get partyCreateSizeSection => '同行人數';

  @override
  String partyCreateCapacityHint(int size, int remaining) {
    return '最多 $size 人 · 還差 $remaining 位好友';
  }

  @override
  String get partyCreateNoteSameRoute => '所有人走同一條路線';

  @override
  String get partyCreateNoteJoinLate => '可中途加入，不懲罰脫隊';

  @override
  String get partyCreateNoteProgressOnly => '只分享進度，不露臉、不連麥';

  @override
  String get partyCreateSubmit => '建立房間並邀請';

  @override
  String partyCreateRouteMeta(String km, int difficulty) {
    return '$km km · 難度 $difficulty · 可重走';
  }

  @override
  String get partyCreateMissingRoute => '路線不存在或已下架';

  @override
  String get partyWaitingExpired => '房間已逾時關閉，可重新發起';

  @override
  String get partyWaitingCodeCopied => '邀請碼已複製';

  @override
  String get partyWaitingShareGenerated => '分享功能即將上線，可先複製邀請碼';

  @override
  String get partyWaitingInvalid => '房間已失效';

  @override
  String get partyWaitingMembersSection => '同行的人';

  @override
  String partyWaitingReadyCount(int ready, int total) {
    return '$ready / $total 已準備';
  }

  @override
  String get partyWaitingBackToCreate => '返回建立房間';

  @override
  String get partyWaitingShareInvite => '分享邀請';

  @override
  String get partyWaitingInviteCodeLabel => '邀請碼 · INVITE CODE';

  @override
  String get partyWaitingCodeHint => '好友輸入這串碼，就能加入這場健行';

  @override
  String get partyWaitingCopyCode => '複製邀請碼';

  @override
  String get partyWaitingShareLink => '分享連結';

  @override
  String get partyWaitingQrSemantics => '邀請 QR Code';

  @override
  String get partyWaitingScanToJoin => '掃碼加入';

  @override
  String get partyWaitingGroupHint => '也可以直接把連結傳到群組，誰先到誰先入座。';

  @override
  String get partyWaitingReady => '已準備';

  @override
  String get partyWaitingNotReady => '未準備';

  @override
  String partyWaitingHostStatus(String status) {
    return '隊長 · $status';
  }

  @override
  String get partyWaitingInviteSemantics => '邀請好友加入';

  @override
  String get partyWaitingWaitingFriend => '等待好友';

  @override
  String get partyWaitingTapToInvite => '點此邀請';

  @override
  String get partyWaitingGoalNone => '一起走同一條路線';

  @override
  String partyWaitingGoalMinutes(int minutes) {
    return '一起專注 $minutes 分鐘';
  }

  @override
  String partyWaitingGoalKm(String km) {
    return '一起走 $km km';
  }

  @override
  String partyWaitingPlanMeta(String goal) {
    return '$goal · 可重走 · 允許中途加入';
  }

  @override
  String get partyWaitingStart => '一起出發';

  @override
  String get partyWaitingInviteMore => '繼續邀請好友';

  @override
  String get partyWaitingCountdownTitle => '隊伍即將出發';

  @override
  String partySettlePosterFailed(String error) {
    return '結伴合影產生失敗：$error';
  }

  @override
  String get partySettleSaved => '已儲存到相簿';

  @override
  String partySettleSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String partySettleShareText(String route, String distance) {
    return '$route · 今天，我們一起走了 $distance';
  }

  @override
  String partySettleShareFailed(String error) {
    return '分享失敗：$error';
  }

  @override
  String get partySettleSelfSubtitle => '隊長 · 全程在線';

  @override
  String get partySettleTeammateFallback => '隊友';

  @override
  String get partySettleStatusFocusing => '一路專注';

  @override
  String get partySettleStatusResting => '中途在路邊歇了一會兒';

  @override
  String get partySettleStatusArrived => '已抵達終點';

  @override
  String get partySettleStatusOffline => '離線';

  @override
  String get partySettleStatusJoined => '中途加入 · 從起點出發';

  @override
  String get partySettleEnded => '隊伍已結束';

  @override
  String get partySettleGoHome => '回到旅程';

  @override
  String get partySettleStart => '起點';

  @override
  String get partySettleFinish => '終點';

  @override
  String partySettleTeamWalked(String distance) {
    return '今天，你們一起走了 $distance';
  }

  @override
  String get partySettleHeroLabel => '結伴合影 · PARTY TREK';

  @override
  String partySettleHeroTitle(String route) {
    return '$route · 一起走過的路';
  }

  @override
  String partySettleHeroMeta(DateTime date, int count, String km) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'y.MM.dd',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $count 人同行 · ${km}km';
  }

  @override
  String get partySettleTotalDistance => '隊伍總里程';

  @override
  String get partySettleAvgFocus => '共同專注';

  @override
  String get partySettlePartners => '同行夥伴';

  @override
  String get partySettleProgress => '隊伍進度';

  @override
  String partySettleAvgMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String partySettlePeopleCount(int count) {
    return '$count 人';
  }

  @override
  String partySettleStartLabel(String label) {
    return '$label · 起點';
  }

  @override
  String partySettleProgressLabel(String label, String pct) {
    return '$label · 已行 $pct%';
  }

  @override
  String get partySettleGeneratePoster => '產生結伴合影';

  @override
  String get partySettleAgain => '再來一次';

  @override
  String get partySettleSaveToGallery => '儲存到相簿';

  @override
  String get cabinBaseTierForest => '林間基地';

  @override
  String get cabinBaseTierRidge => '山脊基地';

  @override
  String get cabinBaseTierCloud => '雲端基地';

  @override
  String cabinBaseTitle(String nickname) {
    return '$nickname的基地';
  }

  @override
  String get cabinBaseSubtitle => 'CozyRoom 臥室 · 基地檔案';

  @override
  String get cabinBaseSpecLabel => '當前基地規格';

  @override
  String cabinBaseLevelTitle(int level, String tier) {
    return 'Lv.$level · $tier';
  }

  @override
  String cabinFireplaceLevel(int level) {
    return '壁爐 Lv.$level';
  }

  @override
  String get cabinDayNightNight => '當前晝夜：星夜';

  @override
  String get cabinDayNightDay => '當前晝夜：白晝';

  @override
  String get cabinBedroomFixedDaylight => '臥室場景保持固定白天';

  @override
  String get cabinOwnerLabel => '基地主人稱呼';

  @override
  String get cabinTotalFocus => '累計專注';

  @override
  String get cabinTotalDistance => '累計里程';

  @override
  String get cabinRoutesCompleted => '完成路線';

  @override
  String cabinStreakDays(int days) {
    return '$days 天';
  }

  @override
  String get cabinStreakLabel => '連續專注';

  @override
  String get cabinIndexTitle => 'FocusTrail 基地索引';

  @override
  String get cabinIndexJournal => '山行日記';

  @override
  String get cabinIndexPhotos => '旅途照片';

  @override
  String get cabinIndexSouvenirs => '紀念品收藏冊';

  @override
  String get cabinIndexAchievements => '成就圖鑑';

  @override
  String get cabinIndexEncounters => '奇遇明信片冊 · 沿途野生物與風景';

  @override
  String get cabinIndexFootnote => 'FocusTrail 累計資料保留在基地檔案；CozyRoom 臥室家具可自由佈置';

  @override
  String get cabinBaseRecentPhotoFallback => '沿途照片';

  @override
  String get cabinMoodCalm => '沉靜心流';

  @override
  String get cabinMoodUpright => '充實舒展';

  @override
  String get cabinMoodSteady => '從容蓄力';

  @override
  String get cabinMoodClear => '豁然開朗';

  @override
  String get cabinMoodTired => '微倦紮營';

  @override
  String get cabinWeatherClearBreeze => '晴朗微風';

  @override
  String get cabinWeatherRidgeMist => '山脊薄霧';

  @override
  String get cabinWeatherCloudSea => '雲海初開';

  @override
  String get cabinWeatherStarryCold => '星夜清寒';

  @override
  String get cabinWeatherForestRain => '林間細雨';

  @override
  String cabinJournalTitleCount(int count) {
    return '山行日記 ($count)';
  }

  @override
  String get cabinJournalSubtitle => '書桌 · 旅途日記本';

  @override
  String get cabinJournalBackToRead => '返回閱讀';

  @override
  String get cabinJournalWriteNew => '寫一篇日記';

  @override
  String get cabinFieldRoute => '關聯路線';

  @override
  String get cabinFieldTitle => '日記標題';

  @override
  String get cabinJournalTitlePlaceholder => '例如：翻過山脊後的靜謐黃昏';

  @override
  String get cabinFieldMood => '心境';

  @override
  String get cabinFieldWeather => '天氣';

  @override
  String get cabinFieldBody => '日記正文';

  @override
  String get cabinJournalBodyPlaceholder => '寫下這段專注旅程的心緒、斷點時刻或靈感片段…';

  @override
  String get cabinJournalSave => '闔上日記本並儲存';

  @override
  String get cabinJournalAll => '全部日記';

  @override
  String get cabinJournalEmptyTitle => '書桌上還沒有這一線的筆記';

  @override
  String get cabinJournalEmptyBody => '點擊右上角「寫一篇日記」，記錄每次專注走過的山路。';

  @override
  String get cabinJournalValidation => '請填寫日記標題和正文內容';

  @override
  String cabinJournalRouteLink(String route) {
    return '路線：$route →';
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
  String get cabinPhotoPresetMeadow => '武功山草甸';

  @override
  String get cabinPhotoPresetValley => '山谷秋林';

  @override
  String get cabinPhotoPresetSnowline => '雪線礫石';

  @override
  String get cabinPhotoPresetFir => '冷杉晨霧';

  @override
  String cabinPhotoTitleCount(int count) {
    return '山野相簿 ($count)';
  }

  @override
  String get cabinPhotoSubtitle => '旅途照片 · 記憶定格';

  @override
  String get cabinPhotoBackToAlbum => '返回相簿';

  @override
  String get cabinPhotoAddNew => '掛上新照片';

  @override
  String get cabinFieldPhotoScene => '選擇照片畫面';

  @override
  String get cabinFieldLocation => '地點標註';

  @override
  String get cabinPhotoLocationPlaceholder => '例如：四姑娘山 · 長坪溝';

  @override
  String get cabinFieldElevation => '海拔 (m)';

  @override
  String get cabinFieldCaption => '照片配文';

  @override
  String get cabinPhotoCaptionPlaceholder => '寫下這張照片背後的風景與時刻…';

  @override
  String get cabinPhotoSave => '掛到旅途照片';

  @override
  String get cabinPhotoBackToList => '← 返回照片列表';

  @override
  String get cabinPhotoRemove => '取下照片';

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
    return '所屬路線：$route →';
  }

  @override
  String get cabinPhotoEmptyTitle => '還沒有旅途照片';

  @override
  String get cabinPhotoEmptyBody => '點擊右上角「掛上新照片」，收藏沿途定格的山野光影。';

  @override
  String get cabinPhotoValidation => '請填寫拍攝地點與照片配文';

  @override
  String get cozyFurnitureTypeWardrobe => '木質衣櫃';

  @override
  String get cozyFurnitureTypeDrawer => '三層抽屜櫃';

  @override
  String get cozyFurnitureTypeDeskDiary => '書桌與日記本';

  @override
  String get cozyFurnitureTypeBed => '舒適單人床';

  @override
  String get cozyFurnitureTypeLamp => '暖光檯燈';

  @override
  String get cozyFurnitureTypePlant => '龜背芋盆栽';

  @override
  String get cozyFurnitureTypeRug => '幾何編織地毯';

  @override
  String get cozyRoomProfileLoadFailed => '臥室資料載入失敗';

  @override
  String get cozyRoomFurnitureLoadFailed => '家具資料載入失敗';

  @override
  String cozyRoomSelected(String name) {
    return '已選取 $name';
  }

  @override
  String get cozyFurnitureFallback => '家具';

  @override
  String get cozyFeedbackWardrobe => '開啟衣櫃換裝 ✨';

  @override
  String get cozyFeedbackDrawer => '翻看抽屜收藏品 ✨';

  @override
  String get cozyFeedbackDiary => '翻開日記本 ✎';

  @override
  String get cozyFeedbackBed => '軟綿綿的枕頭～';

  @override
  String get cozyFeedbackPlant => '綠意生機盎然';

  @override
  String get cozyFeedbackRug => '暖色幾何地毯';

  @override
  String get cozyCharacterLineHappy => '今天心情真不錯！';

  @override
  String get cozyCharacterLineOutfit => '去衣櫃換身新衣服吧';

  @override
  String get cozyCharacterLineDiary => '記得寫篇日記喔';

  @override
  String get cozyFeedbackActionFailed => '操作失敗，請重試';

  @override
  String get cozyFeedbackMoved => '已移動位置';

  @override
  String get cozyFeedbackOutOfBounds => '只能移動到房間格線內';

  @override
  String get cozyFeedbackOccupied => '這裡已有家具，請換一個位置';

  @override
  String get cozyFeedbackNotFound => '找不到這件家具';

  @override
  String get cozyFeedbackFlipped => '已切換朝向';

  @override
  String get cozyFeedbackLayoutReset => '已恢復預設佈局';

  @override
  String get cozyFeedbackLampOn => '暖光檯燈已開啟';

  @override
  String get cozyFeedbackLampOff => '暖光檯燈已關閉';

  @override
  String get cozySceneLoading => '場景載入中…';

  @override
  String get cozySceneLoadFailed => '場景資源載入失敗';

  @override
  String cozySceneSemanticsLabel(String items) {
    return 'CozyRoom 臥室場景：$items';
  }

  @override
  String cozySceneSemanticsJoin(String leading, String last) {
    return '$leading和$last';
  }

  @override
  String get cozySceneSemanticsSeparator => '、';

  @override
  String get cozySceneFurnitureWardrobe => '木質衣櫃';

  @override
  String get cozySceneFurnitureDeskDiary => '書桌日記';

  @override
  String get cozySceneFurnitureDrawer => '抽屜櫃';

  @override
  String get cozySceneFurnitureBed => '床';

  @override
  String get cozySceneFurnitureLamp => '暖光檯燈';

  @override
  String get cozySceneFurniturePlant => '盆栽';

  @override
  String get cozySceneFurnitureRug => '地毯';

  @override
  String get cozySceneInteractiveSemantics => 'CozyRoom 互動臥室場景';

  @override
  String cozySceneFurnitureLampOn(String name) {
    return '$name，已開啟';
  }

  @override
  String cozySceneFurnitureLampOff(String name) {
    return '$name，已關閉';
  }

  @override
  String get cozySceneCharacter => '臥室角色';

  @override
  String get cozyChestEmpty => '目前沒有可開啟的寶箱，完成專注可獲得新寶箱。';

  @override
  String get cozyChestFailed => '開啟寶箱失敗，請重試';

  @override
  String get cozyChestOpen => '開啟寶箱';

  @override
  String get cozyChestTitle => '開啟驚喜寶箱';

  @override
  String get cozyChestSubtitle => '小小的獎勵，給認真生活的你';

  @override
  String cozyChestCoins(int coins) {
    return '+$coins 金幣';
  }

  @override
  String get cozyChestWallet => '已放入你的臥室錢包';

  @override
  String get cozyChestNewCollectible => '還解鎖了一件新收藏品';

  @override
  String get cozyChestClaim => '收下獎勵';

  @override
  String get cozyCollectiblesTitle => '臥室收藏品';

  @override
  String get cozyCollectiblesSubtitle => '抽屜珍藏與山行紀念 · 唯讀合併展示';

  @override
  String get cozyCollectiblesLoadFailed => '收藏品載入失敗';

  @override
  String get cozyCollectiblesTrail => '山行紀念';

  @override
  String get cozyCollectiblesProgressTitle => '收藏進度';

  @override
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  ) {
    return '臥室 $cozyOwned/$cozyTotal · 山行 $trailOwned/$trailTotal';
  }

  @override
  String get cozyCollectiblesCozyUnlockHint => '可用金幣解鎖';

  @override
  String get cozyCollectiblesTrailSectionHint => '路線完成後的唯讀收藏';

  @override
  String get cozyCollectibleOwned => '已獲得';

  @override
  String get cozyCollectibleLocked => '未獲得';

  @override
  String cozySouvenirSemantics(String name, String state) {
    return '$name，$state，山行紀念，唯讀';
  }

  @override
  String get cozySouvenirLockedTitle => '未獲得紀念品';

  @override
  String cozySouvenirUnlockHint(String route) {
    return '走完「$route」解鎖';
  }

  @override
  String cozySouvenirLockedBody(String route) {
    return '走完「$route」後，這件紀念品會出現在山行紀念收藏中。';
  }

  @override
  String get cozyCollectibleReadOnly => '唯讀檢視';

  @override
  String cozyCollectibleSemanticsUnlocked(String name) {
    return '$name，已解鎖';
  }

  @override
  String cozyCollectibleSemanticsPrice(String name, int price) {
    return '$name，$price 金幣解鎖';
  }

  @override
  String cozyCollectiblePrice(int price) {
    return '$price 金幣解鎖';
  }

  @override
  String cozyCollectibleBalance(int coins) {
    return '目前餘額 $coins';
  }

  @override
  String get cozyCollectibleKeep => '收好';

  @override
  String cozyCollectibleUnlockFor(int price) {
    return '花 $price 金幣解鎖';
  }

  @override
  String cozyCollectibleCoinsShort(int price) {
    return '金幣不足（$price）';
  }

  @override
  String cozyCollectibleUnlockedToast(String name) {
    return '已解鎖$name';
  }

  @override
  String get cozyCollectibleAlreadyUnlocked => '這件收藏品已經解鎖';

  @override
  String get cozyCollectibleInsufficientCoins => '金幣不足，再存一下吧';

  @override
  String get cozyCollectibleNotFound => '找不到這件收藏品';

  @override
  String get cozyCollectibleUnlockFailed => '解鎖失敗，請重試';

  @override
  String get cozyBaseTitle => '基地';

  @override
  String get cozyBaseImmersiveOpen => '沉浸檢視房間';

  @override
  String get cozyBaseMenuOpen => '開啟基地更多入口';

  @override
  String get cozyBaseRoomTitle => '我的小屋';

  @override
  String get cozyBaseEditTitle => '佈置房間';

  @override
  String get cozyBaseImmersiveClose => '退出沉浸檢視';

  @override
  String get cozyBaseBuildClose => '退出佈置模式';

  @override
  String get cozyBaseResetCamera => '重設視角';

  @override
  String get cozyBaseSelectFurniture => '選擇一件家具';

  @override
  String get cozyBaseBuildHintNone => '點擊家具後，可透過格線移動或切換朝向。';

  @override
  String get cozyBaseBuildHintSelected => '點擊地面格線移動所選家具。';

  @override
  String get cozyBaseFlip => '切換朝向';

  @override
  String get cozyBaseOverlayUnavailable => '請在應用基地中使用此入口';

  @override
  String get cozyBaseArchiveUnavailable => '請從應用底部導覽前往足跡';

  @override
  String get cozyBaseExploreUnavailable => '請從底部導覽選擇探索';

  @override
  String get cozyBaseFocusUnavailable => '請從底部導覽回到旅程開始專注';

  @override
  String get cozyBaseResetConfirmTitle => '恢復預設臥室佈局？';

  @override
  String get cozyBaseResetConfirmBody => '目前家具位置、朝向和檯燈狀態將恢復為初始值。';

  @override
  String get cozyBaseResetConfirmAction => '恢復預設';

  @override
  String get cozyWardrobeTitle => '我的衣櫃';

  @override
  String get cozyWardrobeSubtitle => '即時預覽 · 換裝後自動同步回臥室';

  @override
  String get cozyWardrobeCategoryLabel => '服飾分類';

  @override
  String get cozyWardrobeCategoryHat => '帽子';

  @override
  String get cozyWardrobeCategoryHair => '髮型';

  @override
  String get cozyWardrobeCategoryTop => '上衣';

  @override
  String get cozyWardrobeCategoryBottom => '下著';

  @override
  String cozyWardrobeWearing(String name) {
    return '$name，已穿戴';
  }

  @override
  String cozyWardrobeEquipped(String name) {
    return '已換上$name';
  }

  @override
  String get cozyWardrobeUpdateFailed => '換裝失敗，請重試';

  @override
  String get cozyWardrobeLoadFailed => '服飾載入失敗';

  @override
  String get cozyBaseRecentTitle => '最近拾光';

  @override
  String get cozyBaseCollectionTitle => '我的陳列';

  @override
  String get cozyBaseCollectionBook => '收藏冊';

  @override
  String get cozyBaseArchiveFooter => '完整旅程記錄請前往「足跡」';

  @override
  String get cozyBaseRecentEmptyTitle => '還沒有帶回旅程內容';

  @override
  String get cozyBaseRecentEmptyBody => '完成一次專注，日記、照片和奇遇會出現在這裡。';

  @override
  String get cozyBaseMetricSouvenir => '紀念品';

  @override
  String get cozyBaseUnitSouvenir => '枚';

  @override
  String get cozyBaseNoteSouvenir => '完成路線後獲得';

  @override
  String get cozyBaseMetricEncounter => '奇遇明信片';

  @override
  String get cozyBaseUnitEncounter => '張';

  @override
  String get cozyBaseNoteEncounter => '沿途遇見的風景';

  @override
  String get cozyBaseMetricAchievement => '成就';

  @override
  String get cozyBaseNoteAchievement => '每一步都有回響';

  @override
  String get cozyBaseMetricPhotoJournal => '照片與手帳';

  @override
  String cozyBasePhotoJournalUnit(int count) {
    return '張 · $count 篇';
  }

  @override
  String get cozyBaseNotePhotoJournal => '在足跡中檢視全部';

  @override
  String get cozyBaseFirstTrail => '去選一條路線';

  @override
  String get cozyBaseStartFocus => '開始今日專注';

  @override
  String get cozyBasePanelCollapse => '收起最近拾光與陳列面板';

  @override
  String get cozyBasePanelExpand => '展開最近拾光與陳列面板';

  @override
  String get cozyBaseRecentDateUnknown => '時間待補充';

  @override
  String cozyBaseRecentSemantics(String kind, String title, String date) {
    return '$kind：$title，$date';
  }

  @override
  String get cozyBaseRecentFallbackRoute => '旅程收藏';

  @override
  String get cozyBaseLoadPartial => '部分旅程內容暫未載入，已顯示現有收藏。';

  @override
  String get cozyBaseRecentJournal => '旅程手帳';

  @override
  String get cozyBaseRecentPhoto => '沿途照片';

  @override
  String get cozyMenuTitle => '臥室基地快捷入口';

  @override
  String get cozyMenuSubtitle => 'CozyRoom 臥室功能與 FocusTrail 原有基地能力都從這裡進入。';

  @override
  String get cozyMenuSectionCozy => '我的臥室';

  @override
  String get cozyMenuWardrobeSubtitle => '更換髮型、帽子與穿搭';

  @override
  String get cozyMenuCollectiblesSubtitle => '檢視珍藏或解鎖收藏品';

  @override
  String get cozyMenuDiarySubtitle => '記錄今日小確幸';

  @override
  String get cozyMenuFurnitureTitle => '家具列表';

  @override
  String get cozyMenuFurnitureSubtitle => '鍵盤與螢幕閱讀器快捷入口';

  @override
  String get cozyMenuResetTitle => '恢復預設臥室佈局';

  @override
  String get cozyMenuResetSubtitle => '將所有家具放回初始位置';

  @override
  String get cozyMenuSectionTrail => 'FocusTrail 基地能力';

  @override
  String get cozyMenuJournalSubtitle => '旅程中的文字記錄';

  @override
  String get cozyMenuPhotoTitle => '旅途照片';

  @override
  String get cozyMenuPhotoSubtitle => '足跡裡的旅途照片';

  @override
  String get cozyMenuSouvenirTitle => '紀念品收藏冊';

  @override
  String get cozyMenuSouvenirSubtitle => '路線完成後的收藏';

  @override
  String get cozyMenuEncounterTitle => '奇遇明信片冊';

  @override
  String get cozyMenuEncounterSubtitle => '沿途野生物與風景奇遇';

  @override
  String get cozyMenuAchievementTitle => '成就圖鑑';

  @override
  String get cozyMenuAchievementSubtitle => '專注與旅程成就';

  @override
  String get cozyMenuHandbookTitle => '基地檔案';

  @override
  String get cozyMenuHandbookSubtitle => '暱稱、累計專注、里程與基地等級';

  @override
  String get cozyMenuArchiveTitle => '足跡檔案';

  @override
  String get cozyMenuArchiveSubtitle => '關閉選單後前往足跡分頁';

  @override
  String get cozyMenuShowLabels => '顯示家具標籤';

  @override
  String get cozyMenuShowLabelsSubtitle => '在場景中顯示家具名稱';

  @override
  String cozyMenuFurniturePosition(int x, int y) {
    return '位置 $x, $y';
  }

  @override
  String get cozyDiaryTitle => '生活日記';

  @override
  String get cozyDiarySubtitle => '生活隨記與山行日記 · 唯讀合併展示';

  @override
  String get cozyDiaryTrail => '山行日記';

  @override
  String get cozyDiaryLoadFailed => '日記載入失敗';

  @override
  String get cozyDiaryWriteNew => '寫一篇生活日記';

  @override
  String get cozyDiaryFilterAll => '全部';

  @override
  String get cozyDiaryAllRoutes => '全部路線';

  @override
  String get cozyDiaryDateUnknown => '日期未知';

  @override
  String get cozyDiaryReadOnlyNote => '山行日記為唯讀展示，請在山行日記原頁面管理。';

  @override
  String get cozyDiaryNewTitle => '記一篇新日記';

  @override
  String get cozyDiaryEditTitle => '編輯日記';

  @override
  String get cozyDiaryEditorSubtitle => '正文不能為空，標題留空會自動命名為「無題隨記」';

  @override
  String get cozyDiaryFieldTitle => '標題';

  @override
  String get cozyDiaryTitlePlaceholder => '無題隨記';

  @override
  String get cozyDiaryFieldContent => '今天發生了什麼';

  @override
  String get cozyDiaryContentPlaceholder => '寫下此刻想留住的小事…';

  @override
  String get cozyDiarySave => '儲存日記';

  @override
  String get cozyDiarySaveHint => '請先寫下正文再儲存';

  @override
  String get cozyDiarySavedToast => '日記已儲存';

  @override
  String get cozyDiaryUpdatedToast => '日記已更新';

  @override
  String get cozyDiarySaveFailedToast => '儲存失敗，請重試';

  @override
  String get cozyDiaryDeleteConfirmTitle => '刪除這篇日記？';

  @override
  String cozyDiaryDeleteConfirmBody(String title) {
    return '「$title」刪除後無法恢復。';
  }

  @override
  String get cozyDiaryDeletedToast => '日記已刪除';

  @override
  String get cozyDiaryDeleteFailedToast => '刪除失敗，請重試';

  @override
  String get cozyDiaryEmptyTrailTitle => '還沒有山行日記';

  @override
  String get cozyDiaryEmptyTitle => '這一欄還沒有日記';

  @override
  String get cozyDiaryEmptyTrailBody => '在山行日記原頁面記錄專注旅程';

  @override
  String get cozyDiaryEmptyBody => '寫下今天發生在小屋的故事吧';

  @override
  String get cozyDiaryWriteShort => '寫日記';

  @override
  String cozyDiaryCozyCardSemantics(String title, String mood) {
    return '$title，$mood，編輯生活日記';
  }

  @override
  String cozyDiaryTrailCardSemantics(String title, String mood) {
    return '$title，山行日記，$mood，唯讀';
  }

  @override
  String cozyDiaryDeleteLabel(String title) {
    return '刪除$title';
  }

  @override
  String get cozyDiaryMoodHappy => '開心';

  @override
  String get cozyDiaryMoodCalm => '平靜';

  @override
  String get cozyDiaryMoodInspired => '靈感';

  @override
  String get cozyDiaryMoodJoy => '小確幸';

  @override
  String get mapOfflineIllustration => '地圖離線示意 · 軌跡與計時正常運作';

  @override
  String get mapOfflineMode => '地圖離線模式 · 軌跡與計時正常運作';

  @override
  String get mapGlobalOverview => '全球總覽';

  @override
  String get mapZoomIn => '放大地圖';

  @override
  String get mapZoomOut => '縮小地圖';

  @override
  String mapTeammateLabelResting(String name) {
    return '$name · 休息';
  }

  @override
  String mapTeammateLabelOffline(String name) {
    return '$name · 離線';
  }

  @override
  String mapTeammateLabelJoined(String name) {
    return '$name · 剛加入';
  }

  @override
  String get mapRegionChina => '中國';

  @override
  String get mapRegionJapan => '日本';

  @override
  String get mapRegionNorthAmerica => '北美';

  @override
  String get mapRegionEurope => '歐洲';

  @override
  String get mapRegionOceania => '大洋洲';

  @override
  String get mapRegionSouthAmerica => '南美';

  @override
  String get mapRegionAfrica => '非洲';

  @override
  String get mapRegionHimalaya => '喜馬拉雅';

  @override
  String get partyAvatarSemantics => '健行小人';

  @override
  String get posterPartyLabel => '結伴合影 · PARTY TREK';

  @override
  String posterPartyMeta(String date, int count, String km) {
    return '$date  ·  $count 人同行  ·  ${km}km';
  }

  @override
  String posterPartyProgress(String pct) {
    return '隊伍總里程 · 隊伍進度 $pct%';
  }

  @override
  String posterPartyFooter(String distance) {
    return '今天，你們一起走了 $distance';
  }

  @override
  String get posterPartyFailed => '結伴合影產生失敗';

  @override
  String posterPostcardCollector(String nickname) {
    return '採集者：$nickname';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get posterPostcardFailed => '明信片產生失敗';

  @override
  String posterShareFocus(int minutes, String pct) {
    return '有效專注 $minutes 分鐘 · 路線總進度 $pct%';
  }

  @override
  String get posterShareFailed => '海報產生失敗';

  @override
  String posterElevationTitle(int min, int max) {
    return '海拔剖面 · ${min}m – ${max}m';
  }

  @override
  String posterElevationGain(int gain) {
    return '+${gain}m 爬升';
  }

  @override
  String get cozyCollectibleRocketName => '低多邊形火箭';

  @override
  String get cozyCollectibleRocketCategory => '桌面擺飾';

  @override
  String get cozyCollectibleRocketDescription => '紅白配色幾何小火箭，放在抽屜第一格的童年夢。';

  @override
  String get cozyCollectibleCatName => '幾何招財貓';

  @override
  String get cozyCollectibleCatCategory => '幸運好物';

  @override
  String get cozyCollectibleCatDescription => '用六個三角面拼出的奶白小貓，總在安靜地看著臥室。';

  @override
  String get cozyCollectibleVinylName => '晴空黑膠唱片';

  @override
  String get cozyCollectibleVinylCategory => '音樂記憶';

  @override
  String get cozyCollectibleVinylDescription => '封套印著斜 45° 的海浪線條，適合夜晚配著檯燈聆聽。';

  @override
  String get cozyCollectibleCameraName => '復古膠片機';

  @override
  String get cozyCollectibleCameraCategory => '旅行紀念';

  @override
  String get cozyCollectibleCameraDescription => '珊瑚橙蒙皮的低多邊形小相機，記錄生活裡的好天氣。';

  @override
  String get cozyCollectibleGlobeName => '水晶雪花球';

  @override
  String get cozyCollectibleGlobeCategory => '奇趣小物';

  @override
  String get cozyCollectibleGlobeDescription => '搖一搖就會飄起幾何雪花的小玻璃球。';

  @override
  String get cozyCollectibleTrophyName => '陽光小金杯';

  @override
  String get cozyCollectibleTrophyCategory => '成就徽章';

  @override
  String get cozyCollectibleTrophyDescription => '送給每天認真記錄心情和打理小屋的你。';

  @override
  String get cozyCollectibleCactusName => '迷你仙人掌';

  @override
  String get cozyCollectibleCactusCategory => '植物標本';

  @override
  String get cozyCollectibleCactusDescription => '陶土盆裡的低多邊形小刺球，幾乎不用澆水。';

  @override
  String get cozyCollectibleCompassName => '黃銅指南針';

  @override
  String get cozyCollectibleCompassCategory => '探險收藏';

  @override
  String get cozyCollectibleCompassDescription => '無論走到哪裡，指針總會帶你回到舒適的小窩。';

  @override
  String get cozyOutfitHatNone => '無帽子';

  @override
  String get cozyOutfitHatBeanieCoral => '珊瑚毛線帽';

  @override
  String get cozyOutfitHatCapSky => '晴空棒球帽';

  @override
  String get cozyOutfitHatCrownGold => '迷你小皇冠';

  @override
  String get cozyOutfitHatBeretMint => '薄荷貝雷帽';

  @override
  String get cozyOutfitHairBobBrown => '栗棕短髮';

  @override
  String get cozyOutfitHairSunnyBlonde => '暖陽金髮';

  @override
  String get cozyOutfitHairInkBlack => '烏黑碎髮';

  @override
  String get cozyOutfitHairBerryPink => '莓果粉髮';

  @override
  String get cozyOutfitTopCoral => '活力珊瑚橙';

  @override
  String get cozyOutfitTopSky => '晴空藍衛衣';

  @override
  String get cozyOutfitTopSunny => '檸檬奶黃衫';

  @override
  String get cozyOutfitTopMint => '清新薄荷綠';

  @override
  String get cozyOutfitTopLavender => '香芋紫針織';

  @override
  String get cozyOutfitBottomDenim => '經典牛仔藍';

  @override
  String get cozyOutfitBottomCharcoal => '極簡炭灰褲';

  @override
  String get cozyOutfitBottomKhaki => '暖沙卡其褲';

  @override
  String get cozyOutfitBottomCream => '奶油白長褲';

  @override
  String planReminderTitle(String tag) {
    return '🌿 該出發了 · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分鐘，點按開始專注。';
  }

  @override
  String get cozyDiaryUntitled => '無題隨記';

  @override
  String focusMomentWhisper(String place) {
    return '在$place停了一會兒 · 拍下一張，記了幾行（結束後可看）';
  }
}

/// The translations for Chinese (`zh_XA`).
class AppLocalizationsZhXa extends AppLocalizationsZh {
  AppLocalizationsZhXa() : super('zh_XA');

  @override
  String get appName => '⟦FóçúšTráíl····⟧';

  @override
  String get commonCancel => '⟦取消·⟧';

  @override
  String get commonConfirm => '⟦确定·⟧';

  @override
  String get commonClose => '⟦关闭·⟧';

  @override
  String get commonBack => '⟦返回·⟧';

  @override
  String get commonRetry => '⟦重试·⟧';

  @override
  String get commonLoading => '⟦加载中·⟧';

  @override
  String get commonPleaseSelect => '⟦请选择·⟧';

  @override
  String get commonOptions => '⟦选项·⟧';

  @override
  String commonDangerousAction(String label) {
    return '⟦$label（危险操作）·····⟧';
  }

  @override
  String get tabHome => '⟦旅程·⟧';

  @override
  String get tabExplore => '⟦探索·⟧';

  @override
  String get tabSchedule => '⟦日程·⟧';

  @override
  String get tabCabin => '⟦基地·⟧';

  @override
  String get tabArchive => '⟦足迹·⟧';

  @override
  String get focusDefaultTagName => '⟦专注·⟧';

  @override
  String get notificationFocusTargetTitle => '⟦FóçúšTráíl · 本程目标已达成·······⟧';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '⟦已完成 $minutes 分钟专注，点击结算或继续前行。··········⟧';
  }

  @override
  String notificationPlanReminderTitle(String title) {
    return '⟦🌿 该出发了 · $title······⟧';
  }

  @override
  String get notificationPlanReminderTitleUntitled => '⟦🌿 该出发了··⟧';

  @override
  String notificationPlanReminderBody(String title, int minutes) {
    return '⟦$title · $minutes 分钟，点按开始专注。···········⟧';
  }

  @override
  String notificationPlanReminderBodyUntitled(int minutes) {
    return '⟦$minutes 分钟，点按开始专注。·······⟧';
  }

  @override
  String get commonReset => '⟦重置·⟧';

  @override
  String get commonAll => '⟦全部·⟧';

  @override
  String get exploreLoadingRoutes => '⟦正在加载路线…··⟧';

  @override
  String get exploreSearchHint => '⟦搜索路线、山脉或地区...·····⟧';

  @override
  String get exploreClearSearch => '⟦清空搜索·⟧';

  @override
  String exploreSearchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 条路线',
    );
    return '⟦$_temp0·············⟧';
  }

  @override
  String exploreSearchAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此区域 $count 条路线',
    );
    return '⟦$_temp0··············⟧';
  }

  @override
  String get exploreFilter => '⟦筛选·⟧';

  @override
  String exploreFilterWithCount(int count) {
    return '⟦筛选 ($count)····⟧';
  }

  @override
  String get exploreNoResults => '⟦没有符合条件的路线，试试调整筛选或搜索词。·······⟧';

  @override
  String get exploreFilterTitle => '⟦筛选与图例··⟧';

  @override
  String get exploreRegion => '⟦地区·⟧';

  @override
  String get exploreRegionAll => '⟦全部地区·⟧';

  @override
  String get exploreRegionChina => '⟦中国境内·⟧';

  @override
  String get exploreRegionIntl => '⟦海外经典·⟧';

  @override
  String get exploreDifficulty => '⟦难度等级·⟧';

  @override
  String get exploreDifficultyEasy => '⟦入门 1-2★··⟧';

  @override
  String get exploreDifficultyMid => '⟦进阶 3★··⟧';

  @override
  String get exploreDifficultyHard => '⟦挑战 4-5★··⟧';

  @override
  String get exploreAccess => '⟦解锁方式·⟧';

  @override
  String get explorePriceFree => '⟦免费路线·⟧';

  @override
  String get explorePricePaid => '⟦精品 / Pró···⟧';

  @override
  String get exploreLegendCompleted => '⟦已完成路线··⟧';

  @override
  String get exploreLegendPending => '⟦待探索轨迹··⟧';

  @override
  String get exploreLegendStartFinish => '⟦▲ 起点 · ✓ 抵达····⟧';

  @override
  String exploreViewRoutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 条路线',
    );
    return '⟦$_temp0·············⟧';
  }

  @override
  String exploreRouteNotFound(String routeId) {
    return '⟦未找到路线 $routeId·····⟧';
  }

  @override
  String exploreFocusPaceHint(int meters) {
    return '⟦每专注 1 分钟前进 $meters 米 · 可分多次完成，进度自动保存·············⟧';
  }

  @override
  String exploreBestSeason(String season) {
    return '⟦最佳季节：$season·····⟧';
  }

  @override
  String get exploreTrailPreview => '⟦真实轨迹预览··⟧';

  @override
  String get exploreTapToLocate => '⟦点节点定位··⟧';

  @override
  String exploreMilestonesCount(int count) {
    return '⟦沿途里程碑 ($count)·····⟧';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '⟦封面照片：$credit·····⟧';
  }

  @override
  String get exploreTotalFocus => '⟦全程累计专注··⟧';

  @override
  String get exploreRealDistance => '⟦真实长度·⟧';

  @override
  String exploreDifficultySemantics(int difficulty) {
    return '⟦难度 $difficulty / 5·······⟧';
  }

  @override
  String exploreDifficultyValue(String label) {
    return '⟦难度 · $label····⟧';
  }

  @override
  String get difficultyEasy1 => '⟦轻松·⟧';

  @override
  String get difficultyEasy2 => '⟦入门·⟧';

  @override
  String get difficultyModerate => '⟦适中·⟧';

  @override
  String get difficultyHard => '⟦挑战·⟧';

  @override
  String get difficultyExtreme => '⟦极限·⟧';

  @override
  String get exploreLockedMapHint => '⟦未解锁路线仅展示起点预览····⟧';

  @override
  String get exploreGoUnlock => '⟦去解锁·⟧';

  @override
  String get exploreMyProgress => '⟦我的进度·⟧';

  @override
  String exploreHikeProgressSemantics(String percent) {
    return '⟦徒步进度 $percent%·····⟧';
  }

  @override
  String exploreRemainingDistance(String distance) {
    return '⟦剩余 $distance·····⟧';
  }

  @override
  String exploreTotalDistance(String km) {
    return '⟦总长 $km km····⟧';
  }

  @override
  String exploreSessionStats(String focus, int distractions, int abandons) {
    return '⟦累计专注 $focus · 分心 $distractions 次 · 放弃 $abandons 次··················⟧';
  }

  @override
  String get exploreMilestoneStart => '⟦起点·⟧';

  @override
  String get exploreMilestoneFinish => '⟦终点·⟧';

  @override
  String get exploreMilestoneNext => '⟦下一站·⟧';

  @override
  String exploreMilestoneSemantics(String name, String distance) {
    return '⟦$name，$distance······⟧';
  }

  @override
  String explorePreTripNotice(String notice) {
    return '⟦行前提示：$notice·····⟧';
  }

  @override
  String get exploreUnlockPro => '⟦Pró 会员免费解锁····⟧';

  @override
  String exploreUnlockPrice(String price) {
    return '⟦解锁此路线 ¥$price·····⟧';
  }

  @override
  String get exploreHikeAgain => '⟦再次徒步（重走此路）····⟧';

  @override
  String get exploreResumeFromCheckpoint => '⟦从断点继续出发··⟧';

  @override
  String get exploreStartFromHere => '⟦从这里出发··⟧';

  @override
  String get exploreUpgradePro => '⟦升级 Pró··⟧';

  @override
  String get explorePauseLimitNotice =>
      '⟦免费版最多同时搁置 3 条路线，请先完成或恢复一条搁置路线，或升级 Pró 解锁无限搁置。················⟧';

  @override
  String get homeOpenSettings => '⟦打开设置·⟧';

  @override
  String get homeSeasonal => '⟦时令策展·⟧';

  @override
  String get homeSwipeMore => '⟦左右滑动 ›··⟧';

  @override
  String get homeEditorsPicks => '⟦编辑精选 · 世界路线····⟧';

  @override
  String get homeAllMore => '⟦全部 ›·⟧';

  @override
  String get homeByMood => '⟦按心境挑选··⟧';

  @override
  String get homeWorldRoutes => '⟦世界路线 · 慢慢逛····⟧';

  @override
  String get homeTotalMileage => '⟦累计里程·⟧';

  @override
  String get homeFinishedJourneys => '⟦完成旅程·⟧';

  @override
  String get homeExplorableRoutes => '⟦可探索路线··⟧';

  @override
  String get homeJourneyCountUnit => '⟦条⟧';

  @override
  String get homeRouteCountUnit => '⟦条⟧';

  @override
  String homeDifficultyShort(int difficulty) {
    return '⟦难度 $difficulty·····⟧';
  }

  @override
  String get homeGoalDone => '⟦今日目标已达成，剩下的都是额外收获。······⟧';

  @override
  String homeGoalLeftLate(int minutes) {
    return '⟦还差 $minutes 分钟，夜深了，明天继续也好。·········⟧';
  }

  @override
  String homeGoalLeftMorning(Object minutes) {
    return '⟦还差 $minutes 分钟，上午正是专注的好时候。·········⟧';
  }

  @override
  String homeGoalLeftAfternoon(Object minutes) {
    return '⟦还差 $minutes 分钟，下午有空就出发。········⟧';
  }

  @override
  String homeGoalLeftEvening(Object minutes) {
    return '⟦还差 $minutes 分钟，晚上有空随时出发。·········⟧';
  }

  @override
  String get homeTodayFocus => '⟦今日专注·⟧';

  @override
  String homeStreakDays(int days) {
    return '⟦连续 $days 天····⟧';
  }

  @override
  String homeGoalMinutes(int goal) {
    return '⟦/ $goal 分····⟧';
  }

  @override
  String homeScheduleSummary(int count, int done) {
    return '⟦今日日程 · $count 项 · 完成 $done··········⟧';
  }

  @override
  String homeNextSchedule(String title, String time) {
    return '⟦下一项 · $title · $time········⟧';
  }

  @override
  String get homeDepart => '⟦出发·⟧';

  @override
  String get homeViewSchedule => '⟦查看日程 ›··⟧';

  @override
  String homeCurrentTrek(String region) {
    return '⟦正在进行 · $region·····⟧';
  }

  @override
  String get homeStartJourney => '⟦开始一段旅程··⟧';

  @override
  String get homeStartJourneySubtitle => '⟦挑选一条世界路线，马上出发·····⟧';

  @override
  String get homePartySemantics => '⟦结伴徒步，发起组队···⟧';

  @override
  String get homePartyTitle => '⟦结伴徒步·⟧';

  @override
  String get homePartySubtitle => '⟦拉上好友，一起走一段路 · 最多 4 人·······⟧';

  @override
  String get homePartyCreate => '⟦发起·⟧';

  @override
  String homeRouteMeta(String km, int difficulty) {
    return '⟦$km km · 难度 $difficulty·········⟧';
  }

  @override
  String get homeEditorsNote => '⟦—— 编辑手记··⟧';

  @override
  String get homeOrphanSnapshotTitle => '⟦发现无法恢复的未结算记录·········⟧';

  @override
  String homeOrphanSnapshotBody(String routeId) {
    return '⟦该路线已从目录中移除（$routeId），记录不再可恢复，可清理后继续。··················⟧';
  }

  @override
  String get homeOrphanSnapshotDiscard => '⟦清理记录····⟧';

  @override
  String homePendingFocusDetected(String route) {
    return '⟦检测到未结算专注：$route······⟧';
  }

  @override
  String homePendingFocusMinutes(int minutes) {
    return '⟦已记录 $minutes 分钟······⟧';
  }

  @override
  String get homeDiscard => '⟦丢弃·⟧';

  @override
  String get homeDiscardPendingSemantics => '⟦丢弃未结算专注··⟧';

  @override
  String get homeResumeTimer => '⟦恢复计时·⟧';

  @override
  String get homeDiscardPendingTitle => '⟦丢弃未结算专注··⟧';

  @override
  String homeDiscardPendingMessage(Object minutes) {
    return '⟦确认丢弃？已记录的 $minutes 分钟不会计入旅程。··········⟧';
  }

  @override
  String get homeSeason1Kicker => '⟦时令策展 · 立冬···⟧';

  @override
  String get homeSeason1Title => '⟦去看今冬第一场雪线···⟧';

  @override
  String get homeSeason1Desc => '⟦冷空气南下，雪线正悄悄降低。·····⟧';

  @override
  String get homeSeason2Kicker => '⟦时令策展 · 深秋···⟧';

  @override
  String get homeSeason2Title => '⟦去山里捡一片红叶···⟧';

  @override
  String get homeSeason2Desc => '⟦层林尽染，一年里最浓的秋天。·····⟧';

  @override
  String get homeSeason3Kicker => '⟦时令策展 · 春日···⟧';

  @override
  String get homeSeason3Title => '⟦去看漫山草甸返青···⟧';

  @override
  String get homeSeason3Desc => '⟦雪线退去，草甸与云海次第醒来。·····⟧';

  @override
  String get homeSeason4Kicker => '⟦时令策展 · 夏日···⟧';

  @override
  String get homeSeason4Title => '⟦去火山口等一场日出···⟧';

  @override
  String get homeSeason4Desc => '⟦七月开山，黎明前登上剑峰。·····⟧';

  @override
  String get homeMoodCloudSea => '⟦云海之上·⟧';

  @override
  String get homeMoodPilgrimage => '⟦朝圣长线·⟧';

  @override
  String get homeMoodSnowline => '⟦雪线挑战·⟧';

  @override
  String get homeMoodDayHike => '⟦一日山野·⟧';

  @override
  String get homeQuote1 => '⟦行到水穷处，坐看云起时。····⟧';

  @override
  String get homeQuote2 => '⟦会当凌绝顶，一览众山小。····⟧';

  @override
  String get homeQuote3 => '⟦路漫漫其修远兮，吾将上下而求索。······⟧';

  @override
  String get homeQuote4 => '⟦山就在那里。··⟧';

  @override
  String get homeQuote5 => '⟦心远地自偏。··⟧';

  @override
  String get homeQuote6 => '⟦一蓑烟雨任平生。···⟧';

  @override
  String get homeQuote7 => '⟦采菊东篱下，悠然见南山。····⟧';

  @override
  String get homeQuote8 => '⟦我见青山多妩媚。···⟧';

  @override
  String get homeQuote9 => '⟦千里之行，始于足下。····⟧';

  @override
  String get homeQuote10 => '⟦不积跬步，无以至千里。····⟧';

  @override
  String get homeQuote11 => '⟦慢下来，才看得见风景。····⟧';

  @override
  String get homeQuote12 => '⟦山不向我走来，我便向山走去。·····⟧';

  @override
  String get settingsLanguage => '⟦语言·⟧';

  @override
  String get settingsLanguageSubtitle => '⟦界面与内容的显示语言····⟧';

  @override
  String get settingsLanguageFollowSystemHint => '⟦跟随设备语言自动匹配····⟧';

  @override
  String get settingsLanguageSystem => '⟦跟随系统·⟧';

  @override
  String get settingsLanguageZh => '⟦简体中文·⟧';

  @override
  String get settingsLanguageZhHant => '⟦繁體中文·⟧';

  @override
  String get settingsLanguageEn => '⟦Éñglíšh··⟧';

  @override
  String get settingsLanguageJa => '⟦日本語·⟧';

  @override
  String get settingsDefaultNickname => '⟦山行者·⟧';

  @override
  String get storyComingSoon => '⟦叙事筹备中··⟧';

  @override
  String get storyComingSoonHint => '⟦这条路线的手记与照片文案仍在筹备，完成后会随更新自动补齐。··········⟧';

  @override
  String focusSessionsToday(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日 $count 次专注',
    );
    return '⟦$_temp0·············⟧';
  }

  @override
  String get commonDone => '⟦完成·⟧';

  @override
  String get commonNext => '⟦下一步·⟧';

  @override
  String get commonPrevious => '⟦上一步·⟧';

  @override
  String get commonAdd => '⟦添加·⟧';

  @override
  String get commonGotIt => '⟦知道了·⟧';

  @override
  String get commonShare => '⟦分享·⟧';

  @override
  String get commonExpand => '⟦展开·⟧';

  @override
  String get commonCollapse => '⟦收起·⟧';

  @override
  String commonElevationMeters(int meters) {
    return '⟦海拔 ${meters}m····⟧';
  }

  @override
  String get focusSessionTimerHintCountdown => '⟦设定目标时长，走完自动结算·····⟧';

  @override
  String get focusSessionTimerHintCountup => '⟦不设目标，自由心流，随时停下结束······⟧';

  @override
  String get focusSessionTimerHintPomodoro => '⟦按固定节奏行军与歇脚，循环推进·····⟧';

  @override
  String get focusSessionCloseDeparture => '⟦关闭出发配置··⟧';

  @override
  String get focusSessionReady => '⟦准备踏上山路··⟧';

  @override
  String get focusSessionTimerMode => '⟦计时模式·⟧';

  @override
  String focusSessionDurationMinutes(int minutes) {
    return '⟦$minutes 分钟····⟧';
  }

  @override
  String focusSessionPomoPerRound(int minutes) {
    return '⟦$minutes 分钟 / 轮······⟧';
  }

  @override
  String get focusSessionTimerCountdown => '⟦倒计时·⟧';

  @override
  String get focusSessionTimerCountup => '⟦正计时·⟧';

  @override
  String get focusSessionTimerPomodoro => '⟦番茄·⟧';

  @override
  String get focusSessionCountupDescription =>
      '⟦从 00:00 开始自由向上计时（单次上限 240 分钟），不被倒计时闹钟打断心流，随时点击「结束专注」按实际时长结算里程。······················⟧';

  @override
  String get focusSessionTagsSection => '⟦专注事务标签··⟧';

  @override
  String get focusSessionNewTag => '⟦新建标签·⟧';

  @override
  String get focusSessionTagPlaceholder => '⟦输入标签名（如：论文修改）·····⟧';

  @override
  String get focusSessionDeveloperOptions => '⟦开发者选项··⟧';

  @override
  String get focusSessionDistractionMonitor => '⟦专注防分心监测··⟧';

  @override
  String focusSessionDistractionHint(int seconds) {
    return '⟦切出超过 $seconds 秒将温和暂停计时········⟧';
  }

  @override
  String get focusSessionDistractionOffHint => '⟦切出监测已关闭，不会自动暂停计时······⟧';

  @override
  String focusSessionRouteMeta(String distance, int difficulty, int days) {
    return '⟦$distance km · 难度 $difficulty · 建议 $days 天················⟧';
  }

  @override
  String get focusSessionInviteTitle => '⟦邀请好友一起··⟧';

  @override
  String get focusSessionInviteSubtitle => '⟦选好路线后，拉朋友结伴同行·····⟧';

  @override
  String get focusSessionInvite => '⟦邀请·⟧';

  @override
  String focusSessionPomoFocus(int minutes) {
    return '⟦行军 $minutes 分·····⟧';
  }

  @override
  String focusSessionPomoBreak(int minutes) {
    return '⟦歇脚 $minutes 分·····⟧';
  }

  @override
  String focusSessionPomoRounds(int count) {
    return '⟦× $count 轮····⟧';
  }

  @override
  String focusSessionPomoLongBreak(int minutes) {
    return '⟦长歇 $minutes 分·····⟧';
  }

  @override
  String get focusSessionPomoExplanation =>
      '⟦完成一轮行军自动进入歇脚，歇脚期间计时暂停、不产生行进里程。···········⟧';

  @override
  String focusSessionTagSelected(String name) {
    return '⟦$name，已选中····⟧';
  }

  @override
  String focusSessionMoreTags(int count) {
    return '⟦更多 +$count····⟧';
  }

  @override
  String get focusSessionHoursMinutes => '⟦小时:分钟··⟧';

  @override
  String get focusSessionDemoSpeedTitle => '⟦Démó 行进倍速体验····⟧';

  @override
  String get focusSessionDemoSpeedDescription =>
      '⟦开启 60× 后 1 秒等于 1 分钟，便于快速体验里程碑奇遇···········⟧';

  @override
  String get focusSessionDepart => '⟦出发·⟧';

  @override
  String get focusSessionSoundWind => '⟦山风·⟧';

  @override
  String get focusSessionSoundStream => '⟦溪流·⟧';

  @override
  String get focusSessionSoundCampfire => '⟦营火·⟧';

  @override
  String get focusSessionSoundRain => '⟦细雨·⟧';

  @override
  String get focusSessionSoundBirds => '⟦鸟鸣·⟧';

  @override
  String get focusSessionSoundFootsteps => '⟦脚步·⟧';

  @override
  String get focusSessionSoundLeaves => '⟦林叶·⟧';

  @override
  String get focusSessionSoundSnowWind => '⟦风雪·⟧';

  @override
  String get focusSessionSoundCrickets => '⟦夜虫·⟧';

  @override
  String get focusSessionRouteMissing => '⟦路线不存在或已下架···⟧';

  @override
  String focusSessionMomentSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已记 $count 段随笔 · 拍下 $count 张照片',
    );
    return '⟦$_temp0···················⟧';
  }

  @override
  String focusSessionMomentAfterSession(String summary) {
    return '⟦$summary（结束后可查看）······⟧';
  }

  @override
  String get focusSessionOvertime => '⟦心流加班中··⟧';

  @override
  String focusSessionTargetMode(int minutes) {
    return '⟦目标 $minutes 分钟·····⟧';
  }

  @override
  String get focusSessionCountupMode => '⟦自由正计时··⟧';

  @override
  String focusSessionPomodoroRound(int round, int cycles, String phase) {
    return '⟦第 $round/$cycles 轮 · $phase···········⟧';
  }

  @override
  String get focusSessionPhaseFocus => '⟦行军·⟧';

  @override
  String get focusSessionPhaseShortBreak => '⟦歇脚·⟧';

  @override
  String get focusSessionPhaseLongBreak => '⟦长歇·⟧';

  @override
  String get focusSessionSprintFinish => '⟦冲刺终点·⟧';

  @override
  String focusSessionNextStop(String name) {
    return '⟦下一站 $name····⟧';
  }

  @override
  String focusSessionPartyTag(String tag) {
    return '⟦$tag · 结伴同行····⟧';
  }

  @override
  String get focusSessionSelf => '⟦我⟧';

  @override
  String get focusSessionTeammateFallback => '⟦队友·⟧';

  @override
  String get focusSessionMixer => '⟦环境音混音··⟧';

  @override
  String get focusSessionMoreOptions => '⟦更多选项·⟧';

  @override
  String focusSessionSpeedSemantics(int multiplier) {
    return '⟦Démó 倍速 $multiplier×，点击切换·········⟧';
  }

  @override
  String get focusSessionPausedTitle => '⟦已暂停行进··⟧';

  @override
  String get focusSessionPausedHint => '⟦旅者正在原地休整，点击继续按钮恢复······⟧';

  @override
  String get focusSessionResume => '⟦继续行进·⟧';

  @override
  String get focusSessionPause => '⟦暂停·⟧';

  @override
  String get focusSessionEnd => '⟦结束专注·⟧';

  @override
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  ) {
    return '⟦已走 +$walked · 已行 $percent% · 剩余 $remaining················⟧';
  }

  @override
  String get focusSessionMixerTitle => '⟦环境音混音台··⟧';

  @override
  String get focusSessionUnmute => '⟦取消静音·⟧';

  @override
  String get focusSessionMuteAll => '⟦全部静音·⟧';

  @override
  String focusSessionVolumeSemantics(String label) {
    return '⟦$label 音量，百分比·····⟧';
  }

  @override
  String focusSessionTargetReached(int minutes) {
    return '⟦已达成 $minutes 分钟目标！·······⟧';
  }

  @override
  String get focusSessionTargetPrompt =>
      '⟦旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。············⟧';

  @override
  String get focusSessionContinueOvertime => '⟦继续心流前行··⟧';

  @override
  String get focusSessionCampAndSettle => '⟦扎营并结算··⟧';

  @override
  String get focusSessionEndTitle => '⟦本次先扎营休息？···⟧';

  @override
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  ) {
    return '⟦本次「$tag」有效专注 $minutes 分钟（累计 $elapsed），将为你结算 $distance 行程并保存断点。·······················⟧';
  }

  @override
  String get focusSessionContinueFocus => '⟦继续专注·⟧';

  @override
  String get focusSessionConfirmCamp => '⟦确认扎营·⟧';

  @override
  String get focusSessionAbandonTitle => '⟦提前扎营，保存本次进度····⟧';

  @override
  String get focusSessionAbandonMessage =>
      '⟦不必苛责自己：已走里程会完整保留在断点处，随时可以回来继续。···········⟧';

  @override
  String get focusSessionSlideToCamp => '⟦向右滑动确认扎营···⟧';

  @override
  String get focusSessionCampProgressSemantics => '⟦扎营确认进度，百分比····⟧';

  @override
  String get focusSessionBackToFocus => '⟦返回专注·⟧';

  @override
  String focusSessionPartyOnline(int count) {
    return '⟦队友 $count 人在线·····⟧';
  }

  @override
  String focusSessionPartyWalked(String km, String goal) {
    return '⟦队伍已同走 $km km$goal·······⟧';
  }

  @override
  String focusSessionPartyGoalRemainingMinutes(int remaining) {
    return '⟦ · 目标还差 $remaining 分钟········⟧';
  }

  @override
  String focusSessionPartyGoalRemainingKm(String remaining) {
    return '⟦ · 目标还差 $remaining km········⟧';
  }

  @override
  String focusSessionPartyGoalMinutes(int target) {
    return '⟦队伍目标 · $target 分钟······⟧';
  }

  @override
  String focusSessionPartyGoalDoneMinutes(int done) {
    return '⟦已完成 $done 分钟·····⟧';
  }

  @override
  String focusSessionPartyGoalKm(String target) {
    return '⟦队伍目标 · $target km······⟧';
  }

  @override
  String focusSessionPartyGoalDoneKm(String done) {
    return '⟦已完成 $done km·····⟧';
  }

  @override
  String focusSessionMilestoneReached(String name) {
    return '⟦已抵达里程碑「$name」·····⟧';
  }

  @override
  String focusSessionEncounterUnlocked(String title) {
    return '⟦奇遇解锁：$title····⟧';
  }

  @override
  String focusSessionEncounterSubtitle(String name) {
    return '⟦$name · 结束后可查看明信片······⟧';
  }

  @override
  String focusSessionSettleFailed(String error) {
    return '⟦结算失败：$error····⟧';
  }

  @override
  String get focusSessionDefaultTag => '⟦深度工作·⟧';

  @override
  String focusSessionAwayNotice(int seconds) {
    return '⟦刚刚离开页面 $seconds 秒，已温和暂停，点击继续前行···········⟧';
  }

  @override
  String get settlementDefaultTag => '⟦静心探索·⟧';

  @override
  String get settlementOtherMoments => '⟦这一程的其他拾光···⟧';

  @override
  String get settlementStoredInBag => '⟦已收入行囊··⟧';

  @override
  String settlementEncounterPostcards(int count) {
    return '⟦沿途奇遇明信片 ($count)······⟧';
  }

  @override
  String get settlementEncountersCollected => '⟦已收入奇遇图鉴··⟧';

  @override
  String settlementTodayStats(int minutes, int days) {
    return '⟦今日累计专注 $minutes 分钟 · 连续专注 $days 天············⟧';
  }

  @override
  String settlementPosterFailed(String error) {
    return '⟦海报生成失败：$error·····⟧';
  }

  @override
  String get settlementSaveCard => '⟦保存卡片·⟧';

  @override
  String get settlementSavedToGallery => '⟦已保存到相册··⟧';

  @override
  String settlementSaveFailed(String error) {
    return '⟦保存失败：$error····⟧';
  }

  @override
  String settlementShareFailed(String error) {
    return '⟦分享失败：$error····⟧';
  }

  @override
  String settlementShareText(String route, String distance) {
    return '⟦$route · 本次行进 +$distance·········⟧';
  }

  @override
  String get settlementArrived => '⟦抵达路线终点··⟧';

  @override
  String get settlementCampRested => '⟦今日扎营休息··⟧';

  @override
  String settlementCampHeader(String status, String tag) {
    return '⟦$status · $tag······⟧';
  }

  @override
  String get settlementEffectiveFocus => '⟦有效专注·⟧';

  @override
  String get settlementSessionDistance => '⟦本次行进·⟧';

  @override
  String get settlementCumulativeProgress => '⟦累计进度·⟧';

  @override
  String settlementProgressSemantics(String percent) {
    return '⟦累计进度 $percent%·····⟧';
  }

  @override
  String settlementWalkedKm(String km) {
    return '⟦已走 $km km····⟧';
  }

  @override
  String settlementTotalKm(String km) {
    return '⟦全程 $km km····⟧';
  }

  @override
  String get settlementCheckpointSaved => '⟦断点已保存，下次从当前位置继续。······⟧';

  @override
  String settlementOverflow(String distance) {
    return '⟦超出终点的 $distance 已计入你的累计总里程·········⟧';
  }

  @override
  String settlementMilestoneUnlocked(String names) {
    return '⟦解锁新里程碑：$names·····⟧';
  }

  @override
  String get settlementSouvenirBackSemantics => '⟦路线纪念卡背面··⟧';

  @override
  String get settlementSouvenirFrontSemantics => '⟦路线纪念卡，轻触翻开····⟧';

  @override
  String get settlementSouvenirDelivered => '⟦路线纪念品已送达···⟧';

  @override
  String get settlementTapToFlip => '⟦轻触翻开纪念卡··⟧';

  @override
  String get settlementSouvenirBaseHint => '⟦将自动陈列于「基地」陈列柜中·····⟧';

  @override
  String get settlementContinueBag => '⟦收入行囊·⟧';

  @override
  String get settlementContinueSouvenir => '⟦去「基地」陈列纪念品····⟧';

  @override
  String get settlementContinuePostcards => '⟦去「基地」查看新奇遇明信片·····⟧';

  @override
  String get settlementBackHome => '⟦回到首页·⟧';

  @override
  String get settlementAgain => '⟦再来一次·⟧';

  @override
  String get settlementGenerateShareCard => '⟦生成分享卡··⟧';

  @override
  String get settlementTodayPage => '⟦今日一页·⟧';

  @override
  String get settlementRoutePhotos => '⟦路线影像·⟧';

  @override
  String get settlementSavedDiary => '⟦已收入基地「山行日记」····⟧';

  @override
  String get settlementTripData => '⟦本次行程数据··⟧';

  @override
  String settlementMomentSemantics(String title, String place) {
    return '⟦$title，$place·····⟧';
  }

  @override
  String get archiveLoadFailed => '⟦专注记录加载失败···⟧';

  @override
  String archivePeriodRecordsTitle(String period) {
    return '⟦$period专注记录····⟧';
  }

  @override
  String archivePeriodRecordsSubtitle(
    String range,
    String duration,
    int count,
  ) {
    return '⟦$range · $duration · $count 次···········⟧';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '⟦$date专注记录····⟧';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '⟦$duration · $count 次专注········⟧';
  }

  @override
  String get archiveEmptyStartTitle => '⟦从一段专注开始··⟧';

  @override
  String get archiveEmptyStartDescription =>
      '⟦完成专注后，这里会显示时长趋势、坚持日历和专注时段。·········⟧';

  @override
  String get archiveEmptyRangeTitle => '⟦这个时间段还没有专注记录····⟧';

  @override
  String get archiveEmptyRangeDescription => '⟦换一个时间范围，或从一段专注开始。······⟧';

  @override
  String get archiveEmptyFilteredTitle => '⟦当前筛选暂无记录···⟧';

  @override
  String get archiveEmptyFilteredDescription => '⟦清除标签筛选，查看当前范围的全部记录。·······⟧';

  @override
  String get archiveStartFocus => '⟦开始专注·⟧';

  @override
  String get archiveClearTagFilter => '⟦清除筛选·⟧';

  @override
  String get archiveDataLabel => '⟦专注数据·⟧';

  @override
  String get archiveAnalysisTitle => '⟦专注分析·⟧';

  @override
  String get archiveRangeDay => '⟦日⟧';

  @override
  String get archiveRangeWeek => '⟦周⟧';

  @override
  String get archiveRangeMonth => '⟦月⟧';

  @override
  String get archiveRangeYear => '⟦年⟧';

  @override
  String get archiveRangeSemantics => '⟦统计范围·⟧';

  @override
  String get archiveAllTags => '⟦全部标签·⟧';

  @override
  String get archivePeriodToday => '⟦今日·⟧';

  @override
  String get archivePeriodWeek => '⟦本周·⟧';

  @override
  String get archivePeriodMonth => '⟦本月·⟧';

  @override
  String get archivePeriodYear => '⟦今年·⟧';

  @override
  String archivePeriodFocus(String period) {
    return '⟦$period专注····⟧';
  }

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '⟦$days 个活跃日 · $count 次专注·········⟧';
  }

  @override
  String get archiveMinuteUnit => '⟦ 分钟·⟧';

  @override
  String get archiveHourUnit => '⟦ 小时·⟧';

  @override
  String get archiveKmUnit => '⟦ 公里·⟧';

  @override
  String get archiveSessionCountUnit => '⟦ 次·⟧';

  @override
  String get archiveSessionCount => '⟦专注次数·⟧';

  @override
  String get archiveDailyAverage => '⟦活跃日均·⟧';

  @override
  String get archiveDistance => '⟦行进里程·⟧';

  @override
  String get archiveOverviewCaption => '⟦专注投入与行进产出···⟧';

  @override
  String get archiveViewRecords => '⟦查看记录·⟧';

  @override
  String get archiveNoPreviousComparison => '⟦暂无上期对比··⟧';

  @override
  String archivePuritySemantics(String value) {
    return '⟦零分心纯净率 $value·····⟧';
  }

  @override
  String get archiveNoData => '⟦暂无数据·⟧';

  @override
  String get archiveZeroDistraction => '⟦零分心·⟧';

  @override
  String get archiveHeatmapTitle => '⟦坚持日历·⟧';

  @override
  String get archiveHeatmapSubtitle => '⟦近 16 周 · 每格代表一天·····⟧';

  @override
  String get archiveWeekdayMondayShort => '⟦一⟧';

  @override
  String get archiveWeekdayTuesdayShort => '⟦二⟧';

  @override
  String get archiveWeekdayWednesdayShort => '⟦三⟧';

  @override
  String get archiveWeekdayThursdayShort => '⟦四⟧';

  @override
  String get archiveWeekdayFridayShort => '⟦五⟧';

  @override
  String get archiveWeekdaySaturdayShort => '⟦六⟧';

  @override
  String get archiveWeekdaySundayShort => '⟦日⟧';

  @override
  String get archiveLess => '⟦少⟧';

  @override
  String get archiveMore => '⟦多⟧';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '⟦$date 专注 $minutes 分钟，主要标签「$tag」·········⟧';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '⟦$date 专注 $minutes 分钟········⟧';
  }

  @override
  String get archiveHoursTitle => '⟦专注时段·⟧';

  @override
  String get archiveHoursSubtitle => '⟦一天中的专注分布···⟧';

  @override
  String archiveHourLabel(int hour) {
    return '⟦$hour时··⟧';
  }

  @override
  String get archivePeakWindow => '⟦高效窗口 ··⟧';

  @override
  String get archivePeakHint => '⟦完成首次专注后生成时段建议·····⟧';

  @override
  String get archiveHourlyPeakEmpty => '⟦暂无足够记录··⟧';

  @override
  String get archiveTrendSelectHint => '⟦轻触柱条查看时段明细····⟧';

  @override
  String archiveTrendDetail(String label, int minutes, int count) {
    return '⟦$label · $minutes 分钟 · $count 次············⟧';
  }

  @override
  String get archiveTrendTitle => '⟦专注趋势·⟧';

  @override
  String archiveTrendSubtitle(String range) {
    return '⟦$range · 单位：分钟·····⟧';
  }

  @override
  String archiveTrendBarSemantics(String label, int minutes) {
    return '⟦$label $minutes 分钟·······⟧';
  }

  @override
  String archiveTrendWeek(int week) {
    return '⟦第 $week 周····⟧';
  }

  @override
  String archiveMonthShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String archiveDateMedium(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String archiveYearLabel(int year) {
    return '⟦$year年··⟧';
  }

  @override
  String get archiveTagTitle => '⟦专注标签·⟧';

  @override
  String get archiveTagStudy => '⟦学业备考·⟧';

  @override
  String get archiveTagRead => '⟦阅读研习·⟧';

  @override
  String get archiveTagWrite => '⟦写作创作·⟧';

  @override
  String get archiveTagSubtitle => '⟦时间投入占比··⟧';

  @override
  String get archiveTagEmpty => '⟦当前范围暂无标签记录····⟧';

  @override
  String archiveTagMinutesPercent(int minutes, int pct) {
    return '⟦$minutes 分钟 · $pct%·······⟧';
  }

  @override
  String get archiveCloseRecords => '⟦关闭记录·⟧';

  @override
  String get archiveRecordsEmpty => '⟦这个时段还没有专注记录。····⟧';

  @override
  String archiveRecordDateDistractions(String date, int count) {
    return '⟦$date · 分心 $count 次·······⟧';
  }

  @override
  String get archiveReportSubtitle => '⟦旅程报告·⟧';

  @override
  String archiveReplayProgress(String progress, String total) {
    return '⟦回放进度：$progress / $total km··········⟧';
  }

  @override
  String get archiveReplaying => '⟦重播中·⟧';

  @override
  String get archiveReplay => '⟦回放轨迹·⟧';

  @override
  String get archiveReplaySemantics => '⟦回放进度·⟧';

  @override
  String get archiveTotalInvestment => '⟦总投入·⟧';

  @override
  String get archiveDistractionCount => '⟦分心次数·⟧';

  @override
  String get archiveAbandonCount => '⟦放弃断点·⟧';

  @override
  String archiveCountTimes(int count) {
    return '⟦$count 次···⟧';
  }

  @override
  String get archiveSessionSegments => '⟦专注分段记录··⟧';

  @override
  String get archiveNoSegments => '⟦暂无分段明细··⟧';

  @override
  String get archiveReportMissing => '⟦报告已不存在··⟧';

  @override
  String archiveSessionDetail(int minutes, int distractions) {
    return '⟦有效 $minutes 分钟 · 分心 $distractions 次·············⟧';
  }

  @override
  String collectionEncounterBookTitle(int owned, int total) {
    return '⟦奇遇明信片册 ($owned/$total)········⟧';
  }

  @override
  String get collectionEncounterBookSubtitle => '⟦基地 · 明信片架···⟧';

  @override
  String get collectionSavePostcardPng => '⟦保存明信片 PÑG···⟧';

  @override
  String get collectionPostcardFilter => '⟦明信片筛选··⟧';

  @override
  String get collectionFilterAll => '⟦全部·⟧';

  @override
  String get collectionFilterWildlife => '⟦野生物·⟧';

  @override
  String get collectionFilterVista => '⟦风景·⟧';

  @override
  String get collectionFilterUnlocked => '⟦已解锁·⟧';

  @override
  String get collectionNoUnlockedPostcards => '⟦暂无已解锁的明信片···⟧';

  @override
  String get collectionEncounterEmptyHint =>
      '⟦每次专注抵达路线沿途里程碑时，将自动收录野生物与山野风景明信片。···········⟧';

  @override
  String get collectionBackToPostcards => '⟦← 返回明信片架···⟧';

  @override
  String get collectionFallbackRoute => '⟦山野路线·⟧';

  @override
  String collectionViewRoute(String route) {
    return '⟦查看对应路线：$route →······⟧';
  }

  @override
  String get collectionPostcardSaved => '⟦已保存明信片到相册···⟧';

  @override
  String get collectionGalleryPermissionDenied => '⟦未获得相册保存权限···⟧';

  @override
  String collectionSaveFailed(String error) {
    return '⟦保存失败：$error····⟧';
  }

  @override
  String collectionShareFailed(String error) {
    return '⟦分享失败：$error····⟧';
  }

  @override
  String get collectionEncounterNotMetWildlife => '⟦未邂逅生灵··⟧';

  @override
  String get collectionEncounterNotMetVista => '⟦未邂逅胜景··⟧';

  @override
  String collectionEncounterUnlockHint(String route, String milestone) {
    return '⟦抵达「$route · $milestone」解锁·········⟧';
  }

  @override
  String get collectionFallbackTrail => '⟦山路·⟧';

  @override
  String collectionSouvenirBookTitle(int owned, int total) {
    return '⟦纪念品收藏册 ($owned/$total)········⟧';
  }

  @override
  String get collectionSouvenirBookSubtitle => '⟦基地 · 陈列柜···⟧';

  @override
  String get collectionBackToSouvenirs => '⟦← 返回全部纪念品···⟧';

  @override
  String collectionViewRouteNoArrow(String route) {
    return '⟦查看对应路线：$route·····⟧';
  }

  @override
  String get collectionSouvenirLocked => '⟦未获得纪念品··⟧';

  @override
  String collectionSouvenirUnlockHint(String route) {
    return '⟦走完「$route」解锁·····⟧';
  }

  @override
  String get collectionAchievementTitle => '⟦成就图鉴·⟧';

  @override
  String get collectionAchievementSubtitle => '⟦壁炉微光 · 历程印记····⟧';

  @override
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  ) {
    return '⟦$title进度 $current/$target··········⟧';
  }

  @override
  String get collectionPostcardWildlife => '⟦沿途野生物··⟧';

  @override
  String get collectionPostcardVista => '⟦山野风光·⟧';

  @override
  String get collectionNewlyCollected => '⟦本次新收录··⟧';

  @override
  String collectionObtainedDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String get storeTitle => '⟦山野商店·⟧';

  @override
  String get storeSubtitle => '⟦路线与会员权益··⟧';

  @override
  String get storeRestorePurchases => '⟦恢复购买·⟧';

  @override
  String get storePremiumRoutes => '⟦精品路线买断··⟧';

  @override
  String storeFreeRoutes(int count) {
    return '⟦免费开放路线 ($count 条)······⟧';
  }

  @override
  String storeRouteDistanceFree(String distance) {
    return '⟦$distance km · 免费······⟧';
  }

  @override
  String storeRouteUnlockedToast(String route) {
    return '⟦已解锁「$route」····⟧';
  }

  @override
  String get storeProActivatedToast =>
      '⟦已开启 FóçúšTráíl Pró（Démó 演示权限已激活）···········⟧';

  @override
  String storeRestoreToast(int count) {
    return '⟦已恢复本地与商店权益（共 $count 条已解锁路线）··········⟧';
  }

  @override
  String get storeProPassTitle => '⟦全境山野通行证··⟧';

  @override
  String get storeProBenefitRoutes => '⟦· 解锁全部精品与 Pró 专属路线······⟧';

  @override
  String get storeProBenefitJourneys => '⟦· 无限搁置同时行进的旅程数（免费版上限 3 条）·········⟧';

  @override
  String get storeProBenefitReports => '⟦· 完整旅程分段报告与高清分享海报······⟧';

  @override
  String get storeAnnualPrice => '⟦年付 · 首年 ¥45····⟧';

  @override
  String get storeAnnualRenewal => '⟦次年起 ¥68/年···⟧';

  @override
  String get storeMonthlyPrice => '⟦月付 · ¥18/月····⟧';

  @override
  String get storeCancelAnytime => '⟦随时可取消··⟧';

  @override
  String get storeProActive => '⟦已激活 Pró 全境通行证 ✓·····⟧';

  @override
  String get storeStartTrial => '⟦免费试用 7 天并开通（Démó 演示）·······⟧';

  @override
  String get storeTrialDisclaimer =>
      '⟦7 天免费试用，到期前 24 小时可随时取消，不产生自动扣费（Démó 本地模拟）··············⟧';

  @override
  String get storeUnlocked => '⟦已解锁·⟧';

  @override
  String get storePriceTbd => '⟦价格待定···⟧';

  @override
  String get storeProOnly => '⟦Pró 专属··⟧';

  @override
  String get settingsTitle => '⟦设置·⟧';

  @override
  String get settingsHeaderKicker => '⟦偏好与账户··⟧';

  @override
  String get settingsLocalFirst => '⟦本地优先·⟧';

  @override
  String settingsAccountDemoConnected(String time) {
    return '⟦演示账号已连接 · 上次同步 $time·······⟧';
  }

  @override
  String get settingsAccountJustNow => '⟦刚刚·⟧';

  @override
  String get settingsAccountLocalOnly => '⟦本地模式 · 数据仅保存在此设备······⟧';

  @override
  String get settingsSectionFocus => '⟦专注·⟧';

  @override
  String get settingsSectionSchedule => '⟦课表与提醒··⟧';

  @override
  String get settingsSectionAppearance => '⟦外观与体验··⟧';

  @override
  String get settingsSectionData => '⟦数据与支持··⟧';

  @override
  String get settingsSectionDanger => '⟦危险操作·⟧';

  @override
  String get settingsDailyGoalTitle => '⟦每日专注目标··⟧';

  @override
  String get settingsDailyGoalSubtitle => '⟦按自己的节奏积累···⟧';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '⟦$minutes 分····⟧';
  }

  @override
  String get settingsGraceTitle => '⟦切出宽限期··⟧';

  @override
  String get settingsGraceSubtitle => '⟦超过等待时间后记为一次分心·····⟧';

  @override
  String settingsGraceSeconds(int seconds) {
    return '⟦$seconds 秒····⟧';
  }

  @override
  String get settingsGraceOff => '⟦关闭·⟧';

  @override
  String get settingsDistractionTitle => '⟦分心监测·⟧';

  @override
  String get settingsDistractionSubtitle => '⟦切出应用时温和提醒并记录····⟧';

  @override
  String get settingsScreenOnTitle => '⟦专注时屏幕常亮··⟧';

  @override
  String get settingsScreenOnSubtitle => '⟦避免计时过程中自动息屏····⟧';

  @override
  String get settingsReminderTitle => '⟦课表提醒·⟧';

  @override
  String get settingsReminderPermissionDenied =>
      '⟦未获得通知权限，提醒无法送达。请到系统设置中允许通知。··········⟧';

  @override
  String get settingsReminderSubtitle => '⟦到点轻提醒；专注中 / 当天已出发不打扰·······⟧';

  @override
  String get settingsThemeTitle => '⟦主题·⟧';

  @override
  String get settingsThemeSubtitle => '⟦选择更适合当前环境的显示方式·····⟧';

  @override
  String get settingsThemeLight => '⟦浅色素纸·⟧';

  @override
  String get settingsThemeDark => '⟦深色山夜·⟧';

  @override
  String get settingsThemeSelectedLight => '⟦已选择浅色素纸主题···⟧';

  @override
  String get settingsThemeSelectedDark => '⟦已选择深色山夜主题···⟧';

  @override
  String get settingsMapTitle => '⟦地图底图·⟧';

  @override
  String get settingsMapSubtitle => '⟦ÓpéñFrééMáp Líbértý 标准路网········⟧';

  @override
  String get settingsMapFollowTheme => '⟦随主题·⟧';

  @override
  String get settingsAnimationTitle => '⟦基地微动画··⟧';

  @override
  String get settingsAnimationSubtitle => '⟦关闭后可减少动态效果与耗电·····⟧';

  @override
  String get settingsExportTitle => '⟦导出设置与记录··⟧';

  @override
  String get settingsExportSubtitle => '⟦生成 JŠÓÑ 文件，保留专注与旅程数据·······⟧';

  @override
  String get settingsExportBusy => '⟦导出中·⟧';

  @override
  String get settingsExportAction => '⟦导出·⟧';

  @override
  String get settingsExportDone => '⟦已导出专注与旅程数据 (JŠÓÑ)······⟧';

  @override
  String settingsExportFailed(String error) {
    return '⟦导出失败：$error····⟧';
  }

  @override
  String get settingsRestoreTitle => '⟦恢复购买·⟧';

  @override
  String get settingsRestoreSubtitle => '⟦重新验证已解锁的路线权益····⟧';

  @override
  String get settingsRestoreBusy => '⟦验证中·⟧';

  @override
  String get settingsRestoreAction => '⟦同步·⟧';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已验证 $count 条已解锁路线权益',
    );
    return '⟦$_temp0···············⟧';
  }

  @override
  String settingsRestoreFailed(String error) {
    return '⟦恢复购买失败：$error·····⟧';
  }

  @override
  String get settingsReplayTitle => '⟦重看首次引导··⟧';

  @override
  String get settingsReplaySubtitle => '⟦重新了解专注与旅程的基本用法·····⟧';

  @override
  String get settingsViewAction => '⟦查看·⟧';

  @override
  String get settingsPrivacyTitle => '⟦关于与隐私··⟧';

  @override
  String get settingsPrivacySubtitle => '⟦查看数据存储与隐私说明····⟧';

  @override
  String get settingsPrivacyAction => '⟦了解·⟧';

  @override
  String get settingsPrivacyToast =>
      '⟦不采集位置信息，数据默认仅存本设备；连接云同步后演示数据才标记为已同步············⟧';

  @override
  String get settingsResetDemoTitle => '⟦重置 Démó 数据····⟧';

  @override
  String get settingsResetDemoSubtitle => '⟦恢复初始示例状态，当前改动将被覆盖······⟧';

  @override
  String get settingsResetDemoMessage => '⟦确认重置为初始示例状态？当前所有改动将被覆盖。········⟧';

  @override
  String get settingsResetDemoDone => '⟦已重置为初始 Démó 数据·····⟧';

  @override
  String get settingsClearAllTitle => '⟦清空全部数据··⟧';

  @override
  String get settingsClearAllSubtitle => '⟦删除旅程、日记、照片与专注记录·····⟧';

  @override
  String get settingsClearAllMessage => '⟦确认清空全部旅程、日记与照片？·····⟧';

  @override
  String get settingsClearAllConfirm => '⟦清空·⟧';

  @override
  String get settingsClearAllDone => '⟦已清空全部数据··⟧';

  @override
  String get settingsSignOutTitle => '⟦退出演示账号··⟧';

  @override
  String get settingsSignOutMessage => '⟦退出后将停止云同步演示，本地数据不受影响。·······⟧';

  @override
  String get settingsSignOutConfirm => '⟦退出·⟧';

  @override
  String get settingsSignOutDone => '⟦已退出演示账号··⟧';

  @override
  String get settingsSyncConnected => '⟦已连接演示云同步···⟧';

  @override
  String get settingsSyncConnect => '⟦连接同步·⟧';

  @override
  String get settingsSyncDisconnect => '⟦断开同步·⟧';

  @override
  String get settingsDecrease => '⟦减少·⟧';

  @override
  String get settingsIncrease => '⟦增加·⟧';

  @override
  String get settingsFooterTagline => '⟦纯净无社交 · 隐私零位置采集·····⟧';

  @override
  String get onboardingSlide1Kicker => '⟦FÓÇÚŠTRÁÍL · 专注徒步······⟧';

  @override
  String get onboardingSlide1Title => '⟦让每一次专注\n都走在真实的路上·····⟧';

  @override
  String get onboardingSlide1Body =>
      '⟦选择一条真实世界徒步路线。开始专注，屏幕上的旅者便沿 1:1 地图轨迹一步步向前行进。···············⟧';

  @override
  String get onboardingSlide2Kicker => '⟦1 分钟 = 100 米····⟧';

  @override
  String get onboardingSlide2Title => '⟦温和的断点保留\n不设焦虑惩罚·····⟧';

  @override
  String get onboardingSlide2Body =>
      '⟦短暂切出 20 秒内无惩罚；中途放弃也会保留已走断点。随时停下扎营，下次从原地继续出发。···············⟧';

  @override
  String get onboardingSlide3Kicker => '⟦零门槛 · 本地优先····⟧';

  @override
  String get onboardingSlide3Title => '⟦无需注册与定位\n把山野收进你的基地······⟧';

  @override
  String get onboardingSlide3Body =>
      '⟦走完路线解锁专属纪念品，陈列在 2.5D 室内基地。专注结束提醒仅作本地提示，不采集任何位置隐私。·················⟧';

  @override
  String onboardingInitFailed(String error) {
    return '⟦初始化失败，请重试（$error）······⟧';
  }

  @override
  String get onboardingStart => '⟦踏上旅程·⟧';

  @override
  String get onboardingContinue => '⟦继续·⟧';

  @override
  String get onboardingSkipSemantics => '⟦跳过引导·⟧';

  @override
  String get onboardingSkip => '⟦跳过·⟧';

  @override
  String get onboardingRuleTitle => '⟦专注换算·⟧';

  @override
  String get onboardingRuleTier => '⟦标准档位·⟧';

  @override
  String get onboardingRuleHint => '⟦宽限期 20 秒内切出不计分心 · 断点坐标自动保存·········⟧';

  @override
  String get onboardingNoLocationTitle => '⟦无需定位权限··⟧';

  @override
  String get onboardingNoLocationBody => '⟦纯专注时长驱动 · 零位置采集·····⟧';

  @override
  String get onboardingNotifySemantics => '⟦开启专注结束通知···⟧';

  @override
  String get onboardingNotifyEnabled => '⟦已开启专注结束提醒···⟧';

  @override
  String get onboardingNotifyAction => '⟦开启专注结束通知（可选）····⟧';

  @override
  String get onboardingNotifyDenied => '⟦未获得通知权限，可稍后在系统设置中开启··········⟧';

  @override
  String get onboardingInitFailedRetry => '⟦初始化失败，请重试······⟧';

  @override
  String get settingsReplayConfirmTitle => '⟦重看首次引导？·····⟧';

  @override
  String get settingsReplayConfirmMessage =>
      '⟦将回到引导页重新走一遍流程，已有数据不受影响。················⟧';

  @override
  String get onboardingNotifyGrant => '⟦授权·⟧';

  @override
  String onboardingPageSemantics(int page) {
    return '⟦第 $page 页····⟧';
  }

  @override
  String get onboardingPreparing => '⟦正在准备…··⟧';

  @override
  String get commonSaveFailed => '⟦保存失败，请重试·····⟧';

  @override
  String get commonDeleteFailed => '⟦删除失败，请重试·····⟧';

  @override
  String get cabinDeleteJournalTitle => '⟦删除这篇随记？······⟧';

  @override
  String get cabinDeleteJournalMessage => '⟦删除后无法恢复。······⟧';

  @override
  String get cabinDeletePhotoTitle => '⟦删除这张照片？······⟧';

  @override
  String get cabinDeletePhotoMessage => '⟦删除后无法恢复。······⟧';

  @override
  String get commonSave => '⟦保存·⟧';

  @override
  String get commonDelete => '⟦删除·⟧';

  @override
  String get scheduleWeekdayMon => '⟦一⟧';

  @override
  String get scheduleWeekdayTue => '⟦二⟧';

  @override
  String get scheduleWeekdayWed => '⟦三⟧';

  @override
  String get scheduleWeekdayThu => '⟦四⟧';

  @override
  String get scheduleWeekdayFri => '⟦五⟧';

  @override
  String get scheduleWeekdaySat => '⟦六⟧';

  @override
  String get scheduleWeekdaySun => '⟦日⟧';

  @override
  String scheduleDateMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String scheduleHeaderDayTitle(String range, String weekday) {
    return '⟦$range 周$weekday······⟧';
  }

  @override
  String scheduleDateRangeSameMonth(DateTime start, int endDay) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);

    return '⟦$startString–$endDay日······⟧';
  }

  @override
  String scheduleDateRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.MMMd(localeName);
    final String endString = endDateFormat.format(end);

    return '⟦$startString–$endString·····⟧';
  }

  @override
  String scheduleWeekStripSemantics(DateTime date, String load) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString $load·····⟧';
  }

  @override
  String get scheduleHeaderMenuSemantics => '⟦视图菜单·⟧';

  @override
  String get scheduleHeaderMenuFilteredSemantics => '⟦视图菜单（已筛选）···⟧';

  @override
  String get scheduleHeaderCreateSemantics => '⟦新建安排·⟧';

  @override
  String get scheduleModeDay => '⟦日⟧';

  @override
  String get scheduleModeThreeDay => '⟦三日·⟧';

  @override
  String get scheduleModeWeek => '⟦周⟧';

  @override
  String scheduleModeSemantics(String label) {
    return '⟦$label视图···⟧';
  }

  @override
  String get scheduleMenuDayView => '⟦日视图·⟧';

  @override
  String scheduleMenuDaysView(int count) {
    return '⟦$count 天视图····⟧';
  }

  @override
  String get scheduleMenuToday => '⟦回到今天·⟧';

  @override
  String get scheduleMenuPrevious => '⟦上一周期·⟧';

  @override
  String get scheduleMenuNext => '⟦下一周期·⟧';

  @override
  String get scheduleMenuExpandAll => '⟦展开全部时段··⟧';

  @override
  String get scheduleMenuCollapseEmpty => '⟦折叠空闲时段··⟧';

  @override
  String get scheduleMenuFilterActive => '⟦筛选（已启用）··⟧';

  @override
  String get scheduleMenuFilterEnabled => '⟦已启用·⟧';

  @override
  String get scheduleMenuFullscreen => '⟦全屏查看·⟧';

  @override
  String get scheduleGridTimeAxis => '⟦时段·⟧';

  @override
  String get scheduleGridCreate => '⟦新建·⟧';

  @override
  String scheduleGridNow(String time) {
    return '⟦现在 · $time····⟧';
  }

  @override
  String scheduleGridIdleHours(int hours) {
    return '⟦空闲 $hours 小时·····⟧';
  }

  @override
  String get scheduleGridExpand => '⟦展开·⟧';

  @override
  String scheduleGridFreeSlot(String range, String duration) {
    return '⟦$range · 空着 $duration········⟧';
  }

  @override
  String scheduleGridFlexibleCount(int count) {
    return '⟦弹性 $count····⟧';
  }

  @override
  String get scheduleGridCreateHere => '⟦在这里排一件事··⟧';

  @override
  String scheduleNowSummaryMultiRemain(int days, String total, int remain) {
    return '⟦$days 天已排 $total · 今天剩 $remain 分钟·············⟧';
  }

  @override
  String scheduleNowSummaryMulti(int days, String total) {
    return '⟦$days 天已排 $total······⟧';
  }

  @override
  String scheduleNowSummaryOngoing(String title, int remain) {
    return '⟦$title · 剩 $remain 分钟········⟧';
  }

  @override
  String scheduleNowSummaryNext(String time, String title) {
    return '⟦下一件 $time $title······⟧';
  }

  @override
  String get scheduleNowDayDone => '⟦当天已过完··⟧';

  @override
  String get scheduleNowNoRemainingToday => '⟦今天没有剩余安排···⟧';

  @override
  String get scheduleNowNoTimed => '⟦当天没有定时安排···⟧';

  @override
  String get scheduleNowStartFocusSemantics => '⟦开始专注·⟧';

  @override
  String get scheduleNowFocus => '⟦专注·⟧';

  @override
  String get scheduleNowLegendElapsed => '⟦已过 ·⟧';

  @override
  String get scheduleNowLegendPlannedThen => '⟦ · 接下来已排 ···⟧';

  @override
  String get scheduleNowLegendPlanned => '⟦已排 ·⟧';

  @override
  String get scheduleNowLegendFree => '⟦自由 ·⟧';

  @override
  String get scheduleBlockCompletedSuffix => '⟦ 已完成·⟧';

  @override
  String scheduleBlockRemaining(int minutes) {
    return '⟦剩 ${minutes}m····⟧';
  }

  @override
  String scheduleOvernightTime(String time) {
    return '⟦次日 $time·⟧';
  }

  @override
  String get scheduleFlexibleLabel => '⟦弹性·⟧';

  @override
  String get scheduleFlexibleTitle => '⟦弹性待办·⟧';

  @override
  String scheduleFlexibleSubtitle(DateTime date, String weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString $weekday · 弹性待办········⟧';
  }

  @override
  String scheduleFlexibleProgress(int done, int total) {
    return '⟦已完成 $done / $total 项 · 可一键排入当日空档············⟧';
  }

  @override
  String get scheduleFlexibleEmpty => '⟦今天没有弹性待办···⟧';

  @override
  String get scheduleFlexibleAdd => '⟦新增弹性任务··⟧';

  @override
  String get scheduleFlexibleFallbackTag => '⟦待办·⟧';

  @override
  String get scheduleFlexibleScheduleIntoGap => '⟦排入空档·⟧';

  @override
  String get scheduleFlexibleMoveTomorrow => '⟦顺延明天·⟧';

  @override
  String scheduleOverlapTitle(int count) {
    return '⟦同时段 $count 项安排·····⟧';
  }

  @override
  String scheduleOverlapSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString · 会并排显示在网格里······⟧';
  }

  @override
  String get scheduleOverlapAdd => '⟦同时段再添一项··⟧';

  @override
  String get scheduleScopeTitle => '⟦这是一条重复安排···⟧';

  @override
  String get scheduleScopeQuestion => '⟦要把这次调整应用到哪些日期？·····⟧';

  @override
  String get scheduleScopeOnce => '⟦仅这一次·⟧';

  @override
  String scheduleScopeOnceHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦只调整 $dateString 的这一条，其他日期不变········⟧';
  }

  @override
  String get scheduleScopeThisAndFuture => '⟦这次及以后··⟧';

  @override
  String scheduleScopeThisAndFutureHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦从 $dateString 起拆分，之后的安排一起调整········⟧';
  }

  @override
  String get scheduleScopeAll => '⟦整个系列·⟧';

  @override
  String get scheduleScopeAllHint => '⟦所有日期一起调整，单次例外会被清理······⟧';

  @override
  String get scheduleApplySingle => '⟦仅本次·⟧';

  @override
  String get scheduleApplySingleHint => '⟦只改这一天的安排，分类与备注保持不变······⟧';

  @override
  String get scheduleApplyThisAndFuture => '⟦本次及以后··⟧';

  @override
  String get scheduleApplyThisAndFutureHint => '⟦从这天起拆分，之后的安排一起改·····⟧';

  @override
  String get scheduleApplyAll => '⟦整个系列·⟧';

  @override
  String get scheduleApplyAllHint => '⟦所有日期一起改，单次例外会被清理······⟧';

  @override
  String get scheduleEditorTitleNew => '⟦新建日程·⟧';

  @override
  String get scheduleEditorTitleEdit => '⟦编辑日程·⟧';

  @override
  String get scheduleEditorQuickFocus => '⟦专注·⟧';

  @override
  String get scheduleEditorQuickDuplicate => '⟦复制·⟧';

  @override
  String get scheduleEditorSeriesOnlyNotice =>
      '⟦分类与备注属于整个系列，切到「整个系列」才能修改········⟧';

  @override
  String get scheduleEditorArrangeMode => '⟦安排方式·⟧';

  @override
  String get scheduleEditorFixedHint => '⟦固定在时间轴上的时段····⟧';

  @override
  String get scheduleEditorFlexibleHint => '⟦归入当日弹性区 · 可一键排入空档······⟧';

  @override
  String get scheduleEditorArrangeFixed => '⟦固定时段·⟧';

  @override
  String get scheduleEditorArrangeFlexible => '⟦弹性任务·⟧';

  @override
  String get scheduleEditorDateSection => '⟦日期·⟧';

  @override
  String get scheduleEditorTimeSection => '⟦时间与时长··⟧';

  @override
  String scheduleEditorOverlapNotice(String names) {
    return '⟦与 $names 重叠，将并排展示······⟧';
  }

  @override
  String scheduleEditorOverlapName(String name) {
    return '⟦「$name」···⟧';
  }

  @override
  String scheduleEditorOverlapCount(int count) {
    return '⟦$count 项安排····⟧';
  }

  @override
  String get scheduleEditorNotesSection => '⟦备注·⟧';

  @override
  String get scheduleEditorNotesPlaceholder => '⟦补充说明（可选）···⟧';

  @override
  String get scheduleEditorResetAuto => '⟦恢复自动判定··⟧';

  @override
  String get scheduleEditorScopeSection => '⟦作用范围·⟧';

  @override
  String scheduleEditorQuickHint(String parts) {
    return '⟦识别：$parts····⟧';
  }

  @override
  String get scheduleEditorQuickApply => '⟦应用·⟧';

  @override
  String get scheduleEditorTitlePlaceholder => '⟦要做什么？··⟧';

  @override
  String get scheduleEditorTitleLabel => '⟦标题·⟧';

  @override
  String get scheduleEditorNoTag => '⟦无标签·⟧';

  @override
  String get scheduleEditorMore => '⟦更多·⟧';

  @override
  String get scheduleFooterSkip => '⟦跳过本次·⟧';

  @override
  String get scheduleFooterRestore => '⟦恢复本次·⟧';

  @override
  String get scheduleDayToday => '⟦今天·⟧';

  @override
  String get scheduleDayTomorrow => '⟦明天·⟧';

  @override
  String get scheduleDayAfterTomorrow => '⟦后天·⟧';

  @override
  String get scheduleRecurrenceNone => '⟦不重复·⟧';

  @override
  String get scheduleRecurrenceDaily => '⟦每天·⟧';

  @override
  String get scheduleRecurrenceWorkdays => '⟦工作日·⟧';

  @override
  String get scheduleRecurrenceWeekly => '⟦每周·⟧';

  @override
  String get scheduleRecurrenceMonthly => '⟦每月·⟧';

  @override
  String get scheduleRecurrenceLongTerm => '⟦长期有效·⟧';

  @override
  String scheduleRecurrenceEnd(int month, int day) {
    return '⟦结束 $month/$day······⟧';
  }

  @override
  String get scheduleTimeEarlier15 => '⟦提前 15 分钟···⟧';

  @override
  String get scheduleTimeLater15 => '⟦推迟 15 分钟···⟧';

  @override
  String scheduleTimeEndAt(String time) {
    return '⟦$time 结束···⟧';
  }

  @override
  String get scheduleDurationDecrease15 => '⟦减少 15 分钟···⟧';

  @override
  String get scheduleDurationIncrease15 => '⟦增加 15 分钟···⟧';

  @override
  String scheduleDurationMinutesShort(int minutes) {
    return '⟦$minutes 分····⟧';
  }

  @override
  String scheduleDurationMinutes(int minutes) {
    return '⟦$minutes 分钟····⟧';
  }

  @override
  String scheduleDurationHours(int hours) {
    return '⟦$hours 小时····⟧';
  }

  @override
  String scheduleDurationHoursMinutes(int hours, int minutes) {
    return '⟦$hours 小时 $minutes 分········⟧';
  }

  @override
  String get scheduleDurationZero => '⟦0 分钟·⟧';

  @override
  String get scheduleReminderAtStart => '⟦开始时·⟧';

  @override
  String scheduleReminderBefore(int minutes) {
    return '⟦提前 $minutes····⟧';
  }

  @override
  String get scheduleFilterTitle => '⟦筛选与视图工具··⟧';

  @override
  String get scheduleFilterSearchPlaceholder => '⟦搜索标题或备注··⟧';

  @override
  String get scheduleFilterSearchLabel => '⟦搜索·⟧';

  @override
  String get scheduleFilterByTag => '⟦按分类筛选··⟧';

  @override
  String get scheduleFilterManageTags => '⟦管理标签·⟧';

  @override
  String get scheduleFilterClear => '⟦清除·⟧';

  @override
  String get scheduleFilterDone => '⟦完成·⟧';

  @override
  String get scheduleFilterCompletedThisPeriod => '⟦本周期完成··⟧';

  @override
  String get scheduleFilterScheduledPrefix => '⟦已排 ·⟧';

  @override
  String get scheduleTagManagerTitle => '⟦标签管理·⟧';

  @override
  String get scheduleTagManagerSubtitle => '⟦日程分类与专注标签共用一套；删除后历史记录仍保留········⟧';

  @override
  String get scheduleTagManagerNameLabel => '⟦名称·⟧';

  @override
  String get scheduleTagManagerNamePlaceholder => '⟦标签名称·⟧';

  @override
  String get scheduleTagManagerAddSection => '⟦新增标签·⟧';

  @override
  String get scheduleTagManagerNewLabel => '⟦新标签·⟧';

  @override
  String get scheduleTagManagerNewPlaceholder => '⟦例如：晨间散步··⟧';

  @override
  String get scheduleTagManagerAddButton => '⟦添加·⟧';

  @override
  String get scheduleTagManagerConfirmDelete => '⟦确认删除·⟧';

  @override
  String get scheduleUndoAction => '⟦撤销·⟧';

  @override
  String get scheduleUndoCompleted => '⟦已标记完成··⟧';

  @override
  String get scheduleUndoUncompleted => '⟦已取消完成··⟧';

  @override
  String get scheduleUndoSkip => '⟦已跳过本次··⟧';

  @override
  String get scheduleUndoRestore => '⟦已恢复本次··⟧';

  @override
  String get scheduleUndoResetAuto => '⟦已恢复自动判定··⟧';

  @override
  String scheduleUndoResized(int minutes) {
    return '⟦时长改为 $minutes 分钟······⟧';
  }

  @override
  String scheduleUndoMovedToDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦已移到 $dateString····⟧';
  }

  @override
  String get scheduleUndoRescheduled => '⟦已改期·⟧';

  @override
  String scheduleUndoChangedTime(String time) {
    return '⟦已改到 $time····⟧';
  }

  @override
  String scheduleUndoMovedToDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦已移到 $dateString $time······⟧';
  }

  @override
  String scheduleUndoCreated(String title) {
    return '⟦已新建「$title」····⟧';
  }

  @override
  String get scheduleUntitled => '⟦专注安排·⟧';

  @override
  String get scheduleUndoSaved => '⟦已保存安排··⟧';

  @override
  String get scheduleUndoSavedThis => '⟦已保存本次安排··⟧';

  @override
  String get scheduleUndoSplitSaved => '⟦已拆分并保存··⟧';

  @override
  String get scheduleUndoDeletedThis => '⟦已删除本次··⟧';

  @override
  String get scheduleUndoDeletedThisAndFuture => '⟦已删除这次及以后···⟧';

  @override
  String get scheduleUndoDeletedSeries => '⟦已删除整个系列··⟧';

  @override
  String get partyTitle => '⟦结伴徒步·⟧';

  @override
  String partyMemberSelfName(String nickname) {
    return '⟦$nickname（我）·····⟧';
  }

  @override
  String partySizeOption(int size) {
    return '⟦$size 人···⟧';
  }

  @override
  String get partyCreateClose => '⟦关闭创建房间··⟧';

  @override
  String get partyCreateGoalSection => '⟦共同目标·⟧';

  @override
  String get partyCreateGoalOptional => '⟦（可选）·⟧';

  @override
  String get partyCreateGoalNone => '⟦不设目标·⟧';

  @override
  String get partyCreateGoalDuration => '⟦专注时长·⟧';

  @override
  String get partyCreateGoalDistance => '⟦同行里程·⟧';

  @override
  String get partyCreateGoalDurationLabel => '⟦目标专注时长··⟧';

  @override
  String get partyCreateGoalDistanceLabel => '⟦目标同行里程··⟧';

  @override
  String partyCreateMinutesValue(int minutes) {
    return '⟦$minutes 分钟····⟧';
  }

  @override
  String partyCreateKmValue(String km) {
    return '⟦$km km··⟧';
  }

  @override
  String get partyCreateGoalHint =>
      '⟦有目标时全队共用一个目标；没有目标也能一起走。无论哪种，大家走的都是同一条路线。··············⟧';

  @override
  String get partyCreateSizeSection => '⟦同行人数·⟧';

  @override
  String partyCreateCapacityHint(int size, int remaining) {
    return '⟦最多 $size 人 · 还差 $remaining 位好友···········⟧';
  }

  @override
  String get partyCreateNoteSameRoute => '⟦所有人走同一条路线···⟧';

  @override
  String get partyCreateNoteJoinLate => '⟦可中途加入，不惩罚掉队····⟧';

  @override
  String get partyCreateNoteProgressOnly => '⟦只共享进度，不露脸、不连麦·····⟧';

  @override
  String get partyCreateSubmit => '⟦创建房间并邀请··⟧';

  @override
  String partyCreateRouteMeta(String km, int difficulty) {
    return '⟦$km km · 难度 $difficulty · 可重走···········⟧';
  }

  @override
  String get partyCreateMissingRoute => '⟦路线不存在或已下架···⟧';

  @override
  String get partyWaitingExpired => '⟦房间已超时关闭，可重新发起·······⟧';

  @override
  String get partyWaitingCodeCopied => '⟦邀请码已复制··⟧';

  @override
  String get partyWaitingShareGenerated => '⟦分享功能即将上线，可先复制邀请码·········⟧';

  @override
  String get partyWaitingInvalid => '⟦房间已失效··⟧';

  @override
  String get partyWaitingMembersSection => '⟦同行的人·⟧';

  @override
  String partyWaitingReadyCount(int ready, int total) {
    return '⟦$ready / $total 已准备·······⟧';
  }

  @override
  String get partyWaitingBackToCreate => '⟦返回创建房间··⟧';

  @override
  String get partyWaitingShareInvite => '⟦分享邀请·⟧';

  @override
  String get partyWaitingInviteCodeLabel => '⟦邀请码 · ÍÑVÍTÉ ÇÓDÉ······⟧';

  @override
  String get partyWaitingCodeHint => '⟦好友输入这串码，就能加入这场徒步······⟧';

  @override
  String get partyWaitingCopyCode => '⟦复制邀请码··⟧';

  @override
  String get partyWaitingShareLink => '⟦分享链接·⟧';

  @override
  String get partyWaitingQrSemantics => '⟦邀请二维码··⟧';

  @override
  String get partyWaitingScanToJoin => '⟦扫码加入·⟧';

  @override
  String get partyWaitingGroupHint => '⟦也可以直接把链接发到群里，谁先到谁先入座。·······⟧';

  @override
  String get partyWaitingReady => '⟦已准备·⟧';

  @override
  String get partyWaitingNotReady => '⟦未准备·⟧';

  @override
  String partyWaitingHostStatus(String status) {
    return '⟦队长 · $status·····⟧';
  }

  @override
  String get partyWaitingInviteSemantics => '⟦邀请好友加入··⟧';

  @override
  String get partyWaitingWaitingFriend => '⟦等待好友·⟧';

  @override
  String get partyWaitingTapToInvite => '⟦点此邀请·⟧';

  @override
  String get partyWaitingGoalNone => '⟦一起走同一条路线···⟧';

  @override
  String partyWaitingGoalMinutes(int minutes) {
    return '⟦一起专注 $minutes 分钟······⟧';
  }

  @override
  String partyWaitingGoalKm(String km) {
    return '⟦一起走 $km km····⟧';
  }

  @override
  String partyWaitingPlanMeta(String goal) {
    return '⟦$goal · 可重走 · 允许中途加入·······⟧';
  }

  @override
  String get partyWaitingStart => '⟦一起出发·⟧';

  @override
  String get partyWaitingInviteMore => '⟦继续邀请好友··⟧';

  @override
  String get partyWaitingCountdownTitle => '⟦队伍即将出发··⟧';

  @override
  String partySettlePosterFailed(String error) {
    return '⟦结伴合影生成失败：$error······⟧';
  }

  @override
  String get partySettleSaved => '⟦已保存到相册··⟧';

  @override
  String partySettleSaveFailed(String error) {
    return '⟦保存失败：$error····⟧';
  }

  @override
  String partySettleShareText(String route, String distance) {
    return '⟦$route · 今天，我们一起走了 $distance···········⟧';
  }

  @override
  String partySettleShareFailed(String error) {
    return '⟦分享失败：$error····⟧';
  }

  @override
  String get partySettleSelfSubtitle => '⟦队长 · 全程在线···⟧';

  @override
  String get partySettleTeammateFallback => '⟦队友·⟧';

  @override
  String get partySettleStatusFocusing => '⟦一路专注·⟧';

  @override
  String get partySettleStatusResting => '⟦中途在路边歇了一会儿····⟧';

  @override
  String get partySettleStatusArrived => '⟦已抵达终点··⟧';

  @override
  String get partySettleStatusOffline => '⟦离线·⟧';

  @override
  String get partySettleStatusJoined => '⟦中途加入 · 从起点出发····⟧';

  @override
  String get partySettleEnded => '⟦队伍已结束··⟧';

  @override
  String get partySettleGoHome => '⟦回到旅程·⟧';

  @override
  String get partySettleStart => '⟦起点·⟧';

  @override
  String get partySettleFinish => '⟦终点·⟧';

  @override
  String partySettleTeamWalked(String distance) {
    return '⟦今天，你们一起走了 $distance·······⟧';
  }

  @override
  String get partySettleHeroLabel => '⟦结伴合影 · PÁRTÝ TRÉK······⟧';

  @override
  String partySettleHeroTitle(String route) {
    return '⟦$route · 一起走过的路······⟧';
  }

  @override
  String partySettleHeroMeta(DateTime date, int count, String km) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'y.MM.dd',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString · $count 人同行 · ${km}km··········⟧';
  }

  @override
  String get partySettleTotalDistance => '⟦队伍总里程··⟧';

  @override
  String get partySettleAvgFocus => '⟦共同专注·⟧';

  @override
  String get partySettlePartners => '⟦同行伙伴·⟧';

  @override
  String get partySettleProgress => '⟦队伍进度·⟧';

  @override
  String partySettleAvgMinutes(int minutes) {
    return '⟦$minutes míñ·····⟧';
  }

  @override
  String partySettlePeopleCount(int count) {
    return '⟦$count 人···⟧';
  }

  @override
  String partySettleStartLabel(String label) {
    return '⟦$label · 起点····⟧';
  }

  @override
  String partySettleProgressLabel(String label, String pct) {
    return '⟦$label · 已行 $pct%·······⟧';
  }

  @override
  String get partySettleGeneratePoster => '⟦生成结伴合影··⟧';

  @override
  String get partySettleAgain => '⟦再来一次·⟧';

  @override
  String get partySettleSaveToGallery => '⟦保存到相册··⟧';

  @override
  String get cabinBaseTierForest => '⟦林间基地·⟧';

  @override
  String get cabinBaseTierRidge => '⟦山脊基地·⟧';

  @override
  String get cabinBaseTierCloud => '⟦云端基地·⟧';

  @override
  String cabinBaseTitle(String nickname) {
    return '⟦$nickname的基地·····⟧';
  }

  @override
  String get cabinBaseSubtitle => '⟦ÇóžýRóóm 卧室 · 基地档案······⟧';

  @override
  String get cabinBaseSpecLabel => '⟦当前基地规格··⟧';

  @override
  String cabinBaseLevelTitle(int level, String tier) {
    return '⟦Lv.$level · $tier·······⟧';
  }

  @override
  String cabinFireplaceLevel(int level) {
    return '⟦壁炉 Lv.$level·····⟧';
  }

  @override
  String get cabinDayNightNight => '⟦当前昼夜：星夜··⟧';

  @override
  String get cabinDayNightDay => '⟦当前昼夜：白昼··⟧';

  @override
  String get cabinBedroomFixedDaylight => '⟦卧室场景保持固定白天····⟧';

  @override
  String get cabinOwnerLabel => '⟦基地主人称呼··⟧';

  @override
  String get cabinTotalFocus => '⟦累计专注·⟧';

  @override
  String get cabinTotalDistance => '⟦累计里程·⟧';

  @override
  String get cabinRoutesCompleted => '⟦完成路线·⟧';

  @override
  String cabinStreakDays(int days) {
    return '⟦$days 天···⟧';
  }

  @override
  String get cabinStreakLabel => '⟦连续专注·⟧';

  @override
  String get cabinIndexTitle => '⟦FóçúšTráíl 基地索引·····⟧';

  @override
  String get cabinIndexJournal => '⟦山行日记·⟧';

  @override
  String get cabinIndexPhotos => '⟦旅途照片·⟧';

  @override
  String get cabinIndexSouvenirs => '⟦纪念品收藏册··⟧';

  @override
  String get cabinIndexAchievements => '⟦成就图鉴·⟧';

  @override
  String get cabinIndexEncounters => '⟦奇遇明信片册 · 沿途野生物与风景······⟧';

  @override
  String get cabinIndexFootnote =>
      '⟦FóçúšTráíl 累计数据保留在基地档案；ÇóžýRóóm 卧室家具可自由布置··············⟧';

  @override
  String get cabinBaseRecentPhotoFallback => '⟦沿途照片·⟧';

  @override
  String get cabinMoodCalm => '⟦沉静心流·⟧';

  @override
  String get cabinMoodUpright => '⟦充实舒展·⟧';

  @override
  String get cabinMoodSteady => '⟦从容蓄力·⟧';

  @override
  String get cabinMoodClear => '⟦豁然开朗·⟧';

  @override
  String get cabinMoodTired => '⟦微倦扎营·⟧';

  @override
  String get cabinWeatherClearBreeze => '⟦晴朗微风·⟧';

  @override
  String get cabinWeatherRidgeMist => '⟦山脊薄雾·⟧';

  @override
  String get cabinWeatherCloudSea => '⟦云海初开·⟧';

  @override
  String get cabinWeatherStarryCold => '⟦星夜清寒·⟧';

  @override
  String get cabinWeatherForestRain => '⟦林间细雨·⟧';

  @override
  String cabinJournalTitleCount(int count) {
    return '⟦山行日记 ($count)·····⟧';
  }

  @override
  String get cabinJournalSubtitle => '⟦书桌 · 旅途日记本····⟧';

  @override
  String get cabinJournalBackToRead => '⟦返回阅读·⟧';

  @override
  String get cabinJournalWriteNew => '⟦写一篇日记··⟧';

  @override
  String get cabinFieldRoute => '⟦关联路线·⟧';

  @override
  String get cabinFieldTitle => '⟦日记标题·⟧';

  @override
  String get cabinJournalTitlePlaceholder => '⟦例如：翻过山脊后的静谧黄昏·····⟧';

  @override
  String get cabinFieldMood => '⟦心境·⟧';

  @override
  String get cabinFieldWeather => '⟦天气·⟧';

  @override
  String get cabinFieldBody => '⟦日记正文·⟧';

  @override
  String get cabinJournalBodyPlaceholder => '⟦写下这段专注旅程的心绪、断点时刻或灵感片段…········⟧';

  @override
  String get cabinJournalSave => '⟦合上日记本并保存···⟧';

  @override
  String get cabinJournalAll => '⟦全部日记·⟧';

  @override
  String get cabinJournalEmptyTitle => '⟦书桌上还没有这一线的笔记····⟧';

  @override
  String get cabinJournalEmptyBody => '⟦点击右上角「写一篇日记」，记录每次专注走过的山路。·········⟧';

  @override
  String get cabinJournalValidation => '⟦请填写日记标题和正文内容····⟧';

  @override
  String cabinJournalRouteLink(String route) {
    return '⟦路线：$route →····⟧';
  }

  @override
  String cabinJournalCardMeta(String date, String mood, String weather) {
    return '⟦$date · $mood · $weather·········⟧';
  }

  @override
  String cabinJournalDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String get cabinPhotoPresetMeadow => '⟦武功山草甸··⟧';

  @override
  String get cabinPhotoPresetValley => '⟦山谷秋林·⟧';

  @override
  String get cabinPhotoPresetSnowline => '⟦雪线砾石·⟧';

  @override
  String get cabinPhotoPresetFir => '⟦冷杉晨雾·⟧';

  @override
  String cabinPhotoTitleCount(int count) {
    return '⟦山野影集 ($count)·····⟧';
  }

  @override
  String get cabinPhotoSubtitle => '⟦旅途照片 · 记忆定格····⟧';

  @override
  String get cabinPhotoBackToAlbum => '⟦返回影集·⟧';

  @override
  String get cabinPhotoAddNew => '⟦挂上新照片··⟧';

  @override
  String get cabinFieldPhotoScene => '⟦选择照片画面··⟧';

  @override
  String get cabinFieldLocation => '⟦地点标注·⟧';

  @override
  String get cabinPhotoLocationPlaceholder => '⟦例如：四姑娘山 · 长坪沟·····⟧';

  @override
  String get cabinFieldElevation => '⟦海拔 (m)··⟧';

  @override
  String get cabinFieldCaption => '⟦照片配文·⟧';

  @override
  String get cabinPhotoCaptionPlaceholder => '⟦写下这张照片背后的风景与时刻…·····⟧';

  @override
  String get cabinPhotoSave => '⟦挂到旅途照片··⟧';

  @override
  String get cabinPhotoBackToList => '⟦← 返回照片列表···⟧';

  @override
  String get cabinPhotoRemove => '⟦取下照片·⟧';

  @override
  String cabinPhotoElevation(int elevation) {
    return '⟦${elevation}m····⟧';
  }

  @override
  String cabinPhotoMonthDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String cabinPhotoElevationDate(String elevation, String date) {
    return '⟦$elevation · $date·······⟧';
  }

  @override
  String cabinPhotoRouteLink(String route) {
    return '⟦所属路线：$route →·····⟧';
  }

  @override
  String get cabinPhotoEmptyTitle => '⟦还没有旅途照片··⟧';

  @override
  String get cabinPhotoEmptyBody => '⟦点击右上角「挂上新照片」，收藏沿途定格的山野光影。·········⟧';

  @override
  String get cabinPhotoValidation => '⟦请填写拍摄地点与照片配文····⟧';

  @override
  String get cozyFurnitureTypeWardrobe => '⟦木质衣柜·⟧';

  @override
  String get cozyFurnitureTypeDrawer => '⟦三层抽屉柜··⟧';

  @override
  String get cozyFurnitureTypeDeskDiary => '⟦书桌与日记本··⟧';

  @override
  String get cozyFurnitureTypeBed => '⟦舒适单人床··⟧';

  @override
  String get cozyFurnitureTypeLamp => '⟦暖光台灯·⟧';

  @override
  String get cozyFurnitureTypePlant => '⟦龟背竹盆栽··⟧';

  @override
  String get cozyFurnitureTypeRug => '⟦几何编织地毯··⟧';

  @override
  String get cozyRoomProfileLoadFailed => '⟦卧室数据加载失败···⟧';

  @override
  String get cozyRoomFurnitureLoadFailed => '⟦家具数据加载失败···⟧';

  @override
  String cozyRoomSelected(String name) {
    return '⟦已选中 $name····⟧';
  }

  @override
  String get cozyFurnitureFallback => '⟦家具·⟧';

  @override
  String get cozyFeedbackWardrobe => '⟦打开衣柜换装 ✨···⟧';

  @override
  String get cozyFeedbackDrawer => '⟦翻看抽屉收集品 ✨···⟧';

  @override
  String get cozyFeedbackDiary => '⟦翻开日记本 ✎··⟧';

  @override
  String get cozyFeedbackBed => '⟦软绵绵的枕头~··⟧';

  @override
  String get cozyFeedbackPlant => '⟦绿意生机盎然··⟧';

  @override
  String get cozyFeedbackRug => '⟦暖色几何地毯··⟧';

  @override
  String get cozyCharacterLineHappy => '⟦今天心情真不错！···⟧';

  @override
  String get cozyCharacterLineOutfit => '⟦去衣柜换身新衣服吧···⟧';

  @override
  String get cozyCharacterLineDiary => '⟦记得写篇日记哦··⟧';

  @override
  String get cozyFeedbackActionFailed => '⟦操作失败，请重试···⟧';

  @override
  String get cozyFeedbackMoved => '⟦已移动位置··⟧';

  @override
  String get cozyFeedbackOutOfBounds => '⟦只能移动到房间网格内····⟧';

  @override
  String get cozyFeedbackOccupied => '⟦这里已有家具，请换一个位置·····⟧';

  @override
  String get cozyFeedbackNotFound => '⟦未找到这件家具··⟧';

  @override
  String get cozyFeedbackFlipped => '⟦已切换朝向··⟧';

  @override
  String get cozyFeedbackLayoutReset => '⟦已恢复默认布局··⟧';

  @override
  String get cozyFeedbackLampOn => '⟦暖光台灯已开启··⟧';

  @override
  String get cozyFeedbackLampOff => '⟦暖光台灯已关闭··⟧';

  @override
  String get cozySceneLoading => '⟦场景加载中…··⟧';

  @override
  String get cozySceneLoadFailed => '⟦场景资源加载失败···⟧';

  @override
  String cozySceneSemanticsLabel(String items) {
    return '⟦ÇóžýRóóm 卧室场景：$items·······⟧';
  }

  @override
  String cozySceneSemanticsJoin(String leading, String last) {
    return '⟦$leading和$last······⟧';
  }

  @override
  String get cozySceneSemanticsSeparator => '⟦、⟧';

  @override
  String get cozySceneFurnitureWardrobe => '⟦木质衣柜·⟧';

  @override
  String get cozySceneFurnitureDeskDiary => '⟦书桌日记·⟧';

  @override
  String get cozySceneFurnitureDrawer => '⟦抽屉柜·⟧';

  @override
  String get cozySceneFurnitureBed => '⟦床⟧';

  @override
  String get cozySceneFurnitureLamp => '⟦暖光台灯·⟧';

  @override
  String get cozySceneFurniturePlant => '⟦盆栽·⟧';

  @override
  String get cozySceneFurnitureRug => '⟦地毯·⟧';

  @override
  String get cozySceneInteractiveSemantics => '⟦ÇóžýRóóm 交互卧室场景·····⟧';

  @override
  String cozySceneFurnitureLampOn(String name) {
    return '⟦$name，已开启····⟧';
  }

  @override
  String cozySceneFurnitureLampOff(String name) {
    return '⟦$name，已关闭····⟧';
  }

  @override
  String get cozySceneCharacter => '⟦卧室角色·⟧';

  @override
  String get cozyChestEmpty => '⟦暂时没有可开启的宝箱，完成专注会获得新的宝箱。················⟧';

  @override
  String get cozyChestFailed => '⟦开启宝箱失败，请重试········⟧';

  @override
  String get cozyChestOpen => '⟦开启宝箱····⟧';

  @override
  String get cozyChestTitle => '⟦开启惊喜宝箱··⟧';

  @override
  String get cozyChestSubtitle => '⟦小小的奖励，给认真生活的你·····⟧';

  @override
  String cozyChestCoins(int coins) {
    return '⟦+$coins 金币····⟧';
  }

  @override
  String get cozyChestWallet => '⟦已放入你的卧室钱包···⟧';

  @override
  String get cozyChestNewCollectible => '⟦还解锁了一件新收集品····⟧';

  @override
  String get cozyChestClaim => '⟦收下奖励·⟧';

  @override
  String get cozyCollectiblesTitle => '⟦卧室收集品··⟧';

  @override
  String get cozyCollectiblesSubtitle => '⟦抽屉珍藏与山行纪念 · 只读合并展示······⟧';

  @override
  String get cozyCollectiblesLoadFailed => '⟦收集品加载失败··⟧';

  @override
  String get cozyCollectiblesTrail => '⟦山行纪念·⟧';

  @override
  String get cozyCollectiblesProgressTitle => '⟦收藏进度·⟧';

  @override
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  ) {
    return '⟦卧室 $cozyOwned/$cozyTotal · 山行 $trailOwned/$trailTotal····················⟧';
  }

  @override
  String get cozyCollectiblesCozyUnlockHint => '⟦可用金币解锁··⟧';

  @override
  String get cozyCollectiblesTrailSectionHint => '⟦路线完成后的只读收藏····⟧';

  @override
  String get cozyCollectibleOwned => '⟦已获得·⟧';

  @override
  String get cozyCollectibleLocked => '⟦未获得·⟧';

  @override
  String cozySouvenirSemantics(String name, String state) {
    return '⟦$name，$state，山行纪念，只读········⟧';
  }

  @override
  String get cozySouvenirLockedTitle => '⟦未获得纪念品··⟧';

  @override
  String cozySouvenirUnlockHint(String route) {
    return '⟦走完「$route」解锁·····⟧';
  }

  @override
  String cozySouvenirLockedBody(String route) {
    return '⟦走完「$route」后，这件纪念品会出现在山行纪念收藏中。···········⟧';
  }

  @override
  String get cozyCollectibleReadOnly => '⟦只读查看·⟧';

  @override
  String cozyCollectibleSemanticsUnlocked(String name) {
    return '⟦$name，已解锁····⟧';
  }

  @override
  String cozyCollectibleSemanticsPrice(String name, int price) {
    return '⟦$name，$price 金币解锁·······⟧';
  }

  @override
  String cozyCollectiblePrice(int price) {
    return '⟦$price 金币解锁····⟧';
  }

  @override
  String cozyCollectibleBalance(int coins) {
    return '⟦当前余额 $coins····⟧';
  }

  @override
  String get cozyCollectibleKeep => '⟦收好·⟧';

  @override
  String cozyCollectibleUnlockFor(int price) {
    return '⟦花 $price 金币解锁·····⟧';
  }

  @override
  String cozyCollectibleCoinsShort(int price) {
    return '⟦金币不足（$price）·····⟧';
  }

  @override
  String cozyCollectibleUnlockedToast(String name) {
    return '⟦已解锁$name···⟧';
  }

  @override
  String get cozyCollectibleAlreadyUnlocked => '⟦这件收集品已经解锁···⟧';

  @override
  String get cozyCollectibleInsufficientCoins => '⟦金币不足，再攒一攒吧····⟧';

  @override
  String get cozyCollectibleNotFound => '⟦未找到这件收集品···⟧';

  @override
  String get cozyCollectibleUnlockFailed => '⟦解锁失败，请重试···⟧';

  @override
  String get cozyBaseTitle => '⟦基地·⟧';

  @override
  String get cozyBaseImmersiveOpen => '⟦沉浸查看房间··⟧';

  @override
  String get cozyBaseMenuOpen => '⟦打开基地更多入口···⟧';

  @override
  String get cozyBaseRoomTitle => '⟦我的小屋·⟧';

  @override
  String get cozyBaseEditTitle => '⟦布置房间·⟧';

  @override
  String get cozyBaseImmersiveClose => '⟦退出沉浸查看··⟧';

  @override
  String get cozyBaseBuildClose => '⟦退出布置模式··⟧';

  @override
  String get cozyBaseResetCamera => '⟦重置视角·⟧';

  @override
  String get cozyBaseSelectFurniture => '⟦选择一件家具··⟧';

  @override
  String get cozyBaseBuildHintNone => '⟦点击家具后，可通过网格移动或切换朝向。·······⟧';

  @override
  String get cozyBaseBuildHintSelected => '⟦点击地面网格移动所选家具。·····⟧';

  @override
  String get cozyBaseFlip => '⟦切换朝向·⟧';

  @override
  String get cozyBaseOverlayUnavailable => '⟦请在应用基地中使用此入口····⟧';

  @override
  String get cozyBaseArchiveUnavailable => '⟦请从应用底部导航前往足迹····⟧';

  @override
  String get cozyBaseExploreUnavailable => '⟦请从底部导航选择探索····⟧';

  @override
  String get cozyBaseFocusUnavailable => '⟦请从底部导航回到旅程开始专注·····⟧';

  @override
  String get cozyBaseResetConfirmTitle => '⟦恢复默认卧室布局？···⟧';

  @override
  String get cozyBaseResetConfirmBody => '⟦当前家具位置、朝向和台灯状态将恢复为初始值。········⟧';

  @override
  String get cozyBaseResetConfirmAction => '⟦恢复默认·⟧';

  @override
  String get cozyWardrobeTitle => '⟦我的衣柜·⟧';

  @override
  String get cozyWardrobeSubtitle => '⟦实时预览 · 换装后自动同步回卧室······⟧';

  @override
  String get cozyWardrobeCategoryLabel => '⟦服饰分类·⟧';

  @override
  String get cozyWardrobeCategoryHat => '⟦帽子·⟧';

  @override
  String get cozyWardrobeCategoryHair => '⟦发型·⟧';

  @override
  String get cozyWardrobeCategoryTop => '⟦上衣·⟧';

  @override
  String get cozyWardrobeCategoryBottom => '⟦下装·⟧';

  @override
  String cozyWardrobeWearing(String name) {
    return '⟦$name，已穿戴····⟧';
  }

  @override
  String cozyWardrobeEquipped(String name) {
    return '⟦已换上$name···⟧';
  }

  @override
  String get cozyWardrobeUpdateFailed => '⟦换装失败，请重试···⟧';

  @override
  String get cozyWardrobeLoadFailed => '⟦服饰加载失败··⟧';

  @override
  String get cozyBaseRecentTitle => '⟦最近拾光·⟧';

  @override
  String get cozyBaseCollectionTitle => '⟦我的陈列·⟧';

  @override
  String get cozyBaseCollectionBook => '⟦收藏册·⟧';

  @override
  String get cozyBaseArchiveFooter => '⟦完整旅程记录请前往「足迹」·····⟧';

  @override
  String get cozyBaseRecentEmptyTitle => '⟦还没有带回旅程内容···⟧';

  @override
  String get cozyBaseRecentEmptyBody => '⟦完成一次专注，日记、照片和奇遇会出现在这里。········⟧';

  @override
  String get cozyBaseMetricSouvenir => '⟦纪念品·⟧';

  @override
  String get cozyBaseUnitSouvenir => '⟦枚⟧';

  @override
  String get cozyBaseNoteSouvenir => '⟦完成路线后获得··⟧';

  @override
  String get cozyBaseMetricEncounter => '⟦奇遇明信片··⟧';

  @override
  String get cozyBaseUnitEncounter => '⟦张⟧';

  @override
  String get cozyBaseNoteEncounter => '⟦沿途遇见的风景··⟧';

  @override
  String get cozyBaseMetricAchievement => '⟦成就·⟧';

  @override
  String get cozyBaseNoteAchievement => '⟦每一步都有回响··⟧';

  @override
  String get cozyBaseMetricPhotoJournal => '⟦照片与手账··⟧';

  @override
  String cozyBasePhotoJournalUnit(int count) {
    return '⟦张 · $count 篇·····⟧';
  }

  @override
  String get cozyBaseNotePhotoJournal => '⟦在足迹中查看全部···⟧';

  @override
  String get cozyBaseFirstTrail => '⟦去选一条路线··⟧';

  @override
  String get cozyBaseStartFocus => '⟦开始今日专注··⟧';

  @override
  String get cozyBasePanelCollapse => '⟦收起最近拾光与陈列面板····⟧';

  @override
  String get cozyBasePanelExpand => '⟦展开最近拾光与陈列面板····⟧';

  @override
  String get cozyBaseRecentDateUnknown => '⟦时间待补充··⟧';

  @override
  String cozyBaseRecentSemantics(String kind, String title, String date) {
    return '⟦$kind：$title，$date·······⟧';
  }

  @override
  String get cozyBaseRecentFallbackRoute => '⟦旅程收藏·⟧';

  @override
  String get cozyBaseLoadPartial => '⟦部分旅程内容暂未加载，已显示现有收藏。·······⟧';

  @override
  String get cozyBaseRecentJournal => '⟦旅程手账·⟧';

  @override
  String get cozyBaseRecentPhoto => '⟦沿途照片·⟧';

  @override
  String get cozyMenuTitle => '⟦卧室基地快捷入口···⟧';

  @override
  String get cozyMenuSubtitle =>
      '⟦ÇóžýRóóm 卧室功能与 FóçúšTráíl 原有基地能力都从这里进入。··············⟧';

  @override
  String get cozyMenuSectionCozy => '⟦我的卧室·⟧';

  @override
  String get cozyMenuWardrobeSubtitle => '⟦更换发型、帽子与穿搭····⟧';

  @override
  String get cozyMenuCollectiblesSubtitle => '⟦查看珍藏或解锁收集品····⟧';

  @override
  String get cozyMenuDiarySubtitle => '⟦记录今日小确幸··⟧';

  @override
  String get cozyMenuFurnitureTitle => '⟦家具列表·⟧';

  @override
  String get cozyMenuFurnitureSubtitle => '⟦键盘与屏幕阅读器快捷入口····⟧';

  @override
  String get cozyMenuResetTitle => '⟦恢复默认卧室布局···⟧';

  @override
  String get cozyMenuResetSubtitle => '⟦将所有家具放回初始位置····⟧';

  @override
  String get cozyMenuSectionTrail => '⟦FóçúšTráíl 基地能力·····⟧';

  @override
  String get cozyMenuJournalSubtitle => '⟦旅程中的文字记录···⟧';

  @override
  String get cozyMenuPhotoTitle => '⟦旅途照片·⟧';

  @override
  String get cozyMenuPhotoSubtitle => '⟦足迹里的旅途照片···⟧';

  @override
  String get cozyMenuSouvenirTitle => '⟦纪念品收藏册··⟧';

  @override
  String get cozyMenuSouvenirSubtitle => '⟦路线完成后的收藏···⟧';

  @override
  String get cozyMenuEncounterTitle => '⟦奇遇明信片册··⟧';

  @override
  String get cozyMenuEncounterSubtitle => '⟦沿途野生物与风景奇遇····⟧';

  @override
  String get cozyMenuAchievementTitle => '⟦成就图鉴·⟧';

  @override
  String get cozyMenuAchievementSubtitle => '⟦专注与旅程成就··⟧';

  @override
  String get cozyMenuHandbookTitle => '⟦基地档案·⟧';

  @override
  String get cozyMenuHandbookSubtitle => '⟦昵称、累计专注、里程与基地等级·····⟧';

  @override
  String get cozyMenuArchiveTitle => '⟦足迹档案·⟧';

  @override
  String get cozyMenuArchiveSubtitle => '⟦关闭菜单后前往足迹 Táb·····⟧';

  @override
  String get cozyMenuShowLabels => '⟦显示家具标签··⟧';

  @override
  String get cozyMenuShowLabelsSubtitle => '⟦在场景中显示家具名称····⟧';

  @override
  String cozyMenuFurniturePosition(int x, int y) {
    return '⟦位置 $x, $y····⟧';
  }

  @override
  String get cozyDiaryTitle => '⟦生活日记·⟧';

  @override
  String get cozyDiarySubtitle => '⟦生活随记与山行日记 · 只读合并展示······⟧';

  @override
  String get cozyDiaryTrail => '⟦山行日记·⟧';

  @override
  String get cozyDiaryLoadFailed => '⟦日记加载失败··⟧';

  @override
  String get cozyDiaryWriteNew => '⟦写一篇生活日记··⟧';

  @override
  String get cozyDiaryFilterAll => '⟦全部·⟧';

  @override
  String get cozyDiaryAllRoutes => '⟦全部路线·⟧';

  @override
  String get cozyDiaryDateUnknown => '⟦日期未知·⟧';

  @override
  String get cozyDiaryReadOnlyNote => '⟦山行日记为只读展示，请在山行日记原页面管理。········⟧';

  @override
  String get cozyDiaryNewTitle => '⟦记一篇新日记··⟧';

  @override
  String get cozyDiaryEditTitle => '⟦编辑日记·⟧';

  @override
  String get cozyDiaryEditorSubtitle => '⟦正文不能为空，标题留空会自动命名为“无题随记”········⟧';

  @override
  String get cozyDiaryFieldTitle => '⟦标题·⟧';

  @override
  String get cozyDiaryTitlePlaceholder => '⟦无题随记·⟧';

  @override
  String get cozyDiaryFieldContent => '⟦今天发生了什么··⟧';

  @override
  String get cozyDiaryContentPlaceholder => '⟦写下此刻想留住的小事…····⟧';

  @override
  String get cozyDiarySave => '⟦保存日记·⟧';

  @override
  String get cozyDiarySaveHint => '⟦请先写下正文再保存···⟧';

  @override
  String get cozyDiarySavedToast => '⟦日记已保存··⟧';

  @override
  String get cozyDiaryUpdatedToast => '⟦日记已更新··⟧';

  @override
  String get cozyDiarySaveFailedToast => '⟦保存失败，请重试···⟧';

  @override
  String get cozyDiaryDeleteConfirmTitle => '⟦删除这篇日记？··⟧';

  @override
  String cozyDiaryDeleteConfirmBody(String title) {
    return '⟦“$title”删除后无法恢复。······⟧';
  }

  @override
  String get cozyDiaryDeletedToast => '⟦日记已删除··⟧';

  @override
  String get cozyDiaryDeleteFailedToast => '⟦删除失败，请重试···⟧';

  @override
  String get cozyDiaryEmptyTrailTitle => '⟦还没有山行日记··⟧';

  @override
  String get cozyDiaryEmptyTitle => '⟦这一栏还没有日记···⟧';

  @override
  String get cozyDiaryEmptyTrailBody => '⟦在山行日记原页面记录专注旅程·····⟧';

  @override
  String get cozyDiaryEmptyBody => '⟦写下今天发生在小屋的故事吧·····⟧';

  @override
  String get cozyDiaryWriteShort => '⟦写日记·⟧';

  @override
  String cozyDiaryCozyCardSemantics(String title, String mood) {
    return '⟦$title，$mood，编辑生活日记·······⟧';
  }

  @override
  String cozyDiaryTrailCardSemantics(String title, String mood) {
    return '⟦$title，山行日记，$mood，只读········⟧';
  }

  @override
  String cozyDiaryDeleteLabel(String title) {
    return '⟦删除$title···⟧';
  }

  @override
  String get cozyDiaryMoodHappy => '⟦开心·⟧';

  @override
  String get cozyDiaryMoodCalm => '⟦平静·⟧';

  @override
  String get cozyDiaryMoodInspired => '⟦灵感·⟧';

  @override
  String get cozyDiaryMoodJoy => '⟦小确幸·⟧';

  @override
  String get mapOfflineIllustration => '⟦地图离线示意 · 轨迹与计时正常运行······⟧';

  @override
  String get mapOfflineMode => '⟦地图离线模式 · 轨迹与计时正常运行······⟧';

  @override
  String get mapGlobalOverview => '⟦全球全览·⟧';

  @override
  String get mapZoomIn => '⟦放大地图·⟧';

  @override
  String get mapZoomOut => '⟦缩小地图·⟧';

  @override
  String mapTeammateLabelResting(String name) {
    return '⟦$name · 休息····⟧';
  }

  @override
  String mapTeammateLabelOffline(String name) {
    return '⟦$name · 离线····⟧';
  }

  @override
  String mapTeammateLabelJoined(String name) {
    return '⟦$name · 刚加入····⟧';
  }

  @override
  String get mapRegionChina => '⟦中国·⟧';

  @override
  String get mapRegionJapan => '⟦日本·⟧';

  @override
  String get mapRegionNorthAmerica => '⟦北美·⟧';

  @override
  String get mapRegionEurope => '⟦欧洲·⟧';

  @override
  String get mapRegionOceania => '⟦大洋洲·⟧';

  @override
  String get mapRegionSouthAmerica => '⟦南美·⟧';

  @override
  String get mapRegionAfrica => '⟦非洲·⟧';

  @override
  String get mapRegionHimalaya => '⟦喜马拉雅·⟧';

  @override
  String get partyAvatarSemantics => '⟦徒步小人·⟧';

  @override
  String get posterPartyLabel => '⟦结伴合影 · PÁRTÝ TRÉK······⟧';

  @override
  String posterPartyMeta(String date, int count, String km) {
    return '⟦$date  ·  $count 人同行  ·  ${km}km············⟧';
  }

  @override
  String posterPartyProgress(String pct) {
    return '⟦队伍总里程 · 队伍进度 $pct%·······⟧';
  }

  @override
  String posterPartyFooter(String distance) {
    return '⟦今天，你们一起走了 $distance·······⟧';
  }

  @override
  String get posterPartyFailed => '⟦结伴合影生成失败···⟧';

  @override
  String posterPostcardCollector(String nickname) {
    return '⟦采集者：$nickname·····⟧';
  }

  @override
  String posterDateYmd(int year, int month, int day) {
    return '⟦$year年$month月$day日·······⟧';
  }

  @override
  String get posterPostcardFailed => '⟦明信片生成失败··⟧';

  @override
  String posterShareFocus(int minutes, String pct) {
    return '⟦有效专注 $minutes 分钟 · 路线总进度 $pct%···········⟧';
  }

  @override
  String get posterShareFailed => '⟦海报生成失败··⟧';

  @override
  String posterElevationTitle(int min, int max) {
    return '⟦海拔剖面 · ${min}m – ${max}m········⟧';
  }

  @override
  String posterElevationGain(int gain) {
    return '⟦+${gain}m 爬升····⟧';
  }

  @override
  String get cozyCollectibleRocketName => '⟦低多边形火箭··⟧';

  @override
  String get cozyCollectibleRocketCategory => '⟦桌面摆件·⟧';

  @override
  String get cozyCollectibleRocketDescription =>
      '⟦红白配色几何小火箭，放在抽屉第一格的童年梦。········⟧';

  @override
  String get cozyCollectibleCatName => '⟦几何招财猫··⟧';

  @override
  String get cozyCollectibleCatCategory => '⟦幸运好物·⟧';

  @override
  String get cozyCollectibleCatDescription =>
      '⟦用六个三角面拼出的奶白小猫，总在安静地看着卧室。········⟧';

  @override
  String get cozyCollectibleVinylName => '⟦晴空黑胶唱片··⟧';

  @override
  String get cozyCollectibleVinylCategory => '⟦音乐记忆·⟧';

  @override
  String get cozyCollectibleVinylDescription =>
      '⟦封套印着斜 45° 的海浪线条，适合夜晚配着台灯聆听。·········⟧';

  @override
  String get cozyCollectibleCameraName => '⟦复古胶片机··⟧';

  @override
  String get cozyCollectibleCameraCategory => '⟦旅行纪念·⟧';

  @override
  String get cozyCollectibleCameraDescription =>
      '⟦珊瑚橙蒙皮的低多边形小相机，记录生活里的好天气。········⟧';

  @override
  String get cozyCollectibleGlobeName => '⟦水晶雪花球··⟧';

  @override
  String get cozyCollectibleGlobeCategory => '⟦奇趣小物·⟧';

  @override
  String get cozyCollectibleGlobeDescription => '⟦摇一摇就会飘起几何雪花的小玻璃球。······⟧';

  @override
  String get cozyCollectibleTrophyName => '⟦阳光小金杯··⟧';

  @override
  String get cozyCollectibleTrophyCategory => '⟦成就徽章·⟧';

  @override
  String get cozyCollectibleTrophyDescription => '⟦送给每天认真记录心情和打理小屋的你。······⟧';

  @override
  String get cozyCollectibleCactusName => '⟦迷你仙人掌··⟧';

  @override
  String get cozyCollectibleCactusCategory => '⟦植物标本·⟧';

  @override
  String get cozyCollectibleCactusDescription =>
      '⟦陶土盆里的低多边形小刺球，几乎不用浇水。·······⟧';

  @override
  String get cozyCollectibleCompassName => '⟦黄铜指南针··⟧';

  @override
  String get cozyCollectibleCompassCategory => '⟦探险收藏·⟧';

  @override
  String get cozyCollectibleCompassDescription =>
      '⟦无论走到哪里，指针总会带你回到舒适的小窝。·······⟧';

  @override
  String get cozyOutfitHatNone => '⟦无帽子·⟧';

  @override
  String get cozyOutfitHatBeanieCoral => '⟦珊瑚毛线帽··⟧';

  @override
  String get cozyOutfitHatCapSky => '⟦晴空棒球帽··⟧';

  @override
  String get cozyOutfitHatCrownGold => '⟦迷你小皇冠··⟧';

  @override
  String get cozyOutfitHatBeretMint => '⟦薄荷贝雷帽··⟧';

  @override
  String get cozyOutfitHairBobBrown => '⟦栗棕短发·⟧';

  @override
  String get cozyOutfitHairSunnyBlonde => '⟦暖阳金发·⟧';

  @override
  String get cozyOutfitHairInkBlack => '⟦乌黑碎发·⟧';

  @override
  String get cozyOutfitHairBerryPink => '⟦莓果粉发·⟧';

  @override
  String get cozyOutfitTopCoral => '⟦活力珊瑚橙··⟧';

  @override
  String get cozyOutfitTopSky => '⟦晴空蓝卫衣··⟧';

  @override
  String get cozyOutfitTopSunny => '⟦柠檬奶黄衫··⟧';

  @override
  String get cozyOutfitTopMint => '⟦清新薄荷绿··⟧';

  @override
  String get cozyOutfitTopLavender => '⟦香芋紫针织··⟧';

  @override
  String get cozyOutfitBottomDenim => '⟦经典牛仔蓝··⟧';

  @override
  String get cozyOutfitBottomCharcoal => '⟦极简炭灰裤··⟧';

  @override
  String get cozyOutfitBottomKhaki => '⟦暖沙卡其裤··⟧';

  @override
  String get cozyOutfitBottomCream => '⟦奶油白长裤··⟧';

  @override
  String planReminderTitle(String tag) {
    return '⟦🌿 该出发了 · $tag·····⟧';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '⟦$tag · $minutes 分钟，点按开始专注。··········⟧';
  }

  @override
  String get cozyDiaryUntitled => '⟦无题随记·⟧';

  @override
  String focusMomentWhisper(String place) {
    return '⟦在$place停了一会儿 · 拍下一张，记了几行（结束后可看）···········⟧';
  }
}
