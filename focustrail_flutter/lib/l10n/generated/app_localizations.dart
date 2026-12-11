import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    Locale('zh', 'XA'),
  ];

  /// 品牌名，四语言一致，不翻译
  ///
  /// In zh, this message translates to:
  /// **'FocusTrail'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中'**
  String get commonLoading;

  /// No description provided for @commonPleaseSelect.
  ///
  /// In zh, this message translates to:
  /// **'请选择'**
  String get commonPleaseSelect;

  /// No description provided for @commonOptions.
  ///
  /// In zh, this message translates to:
  /// **'选项'**
  String get commonOptions;

  /// 无障碍语义：标记该按钮会执行不可逆的危险操作
  ///
  /// In zh, this message translates to:
  /// **'{label}（危险操作）'**
  String commonDangerousAction(String label);

  /// No description provided for @tabHome.
  ///
  /// In zh, this message translates to:
  /// **'旅程'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In zh, this message translates to:
  /// **'探索'**
  String get tabExplore;

  /// No description provided for @tabSchedule.
  ///
  /// In zh, this message translates to:
  /// **'日程'**
  String get tabSchedule;

  /// No description provided for @tabCabin.
  ///
  /// In zh, this message translates to:
  /// **'基地'**
  String get tabCabin;

  /// No description provided for @tabArchive.
  ///
  /// In zh, this message translates to:
  /// **'足迹'**
  String get tabArchive;

  /// No description provided for @focusDefaultTagName.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get focusDefaultTagName;

  /// No description provided for @notificationFocusTargetTitle.
  ///
  /// In zh, this message translates to:
  /// **'FocusTrail · 本程目标已达成'**
  String get notificationFocusTargetTitle;

  /// No description provided for @notificationFocusTargetBody.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {minutes} 分钟专注，点击结算或继续前行。'**
  String notificationFocusTargetBody(int minutes);

  /// No description provided for @notificationPlanReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'🌿 该出发了 · {title}'**
  String notificationPlanReminderTitle(String title);

  /// No description provided for @notificationPlanReminderTitleUntitled.
  ///
  /// In zh, this message translates to:
  /// **'🌿 该出发了'**
  String get notificationPlanReminderTitleUntitled;

  /// No description provided for @notificationPlanReminderBody.
  ///
  /// In zh, this message translates to:
  /// **'{title} · {minutes} 分钟，点按开始专注。'**
  String notificationPlanReminderBody(String title, int minutes);

  /// No description provided for @notificationPlanReminderBodyUntitled.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟，点按开始专注。'**
  String notificationPlanReminderBodyUntitled(int minutes);

  /// No description provided for @commonReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get commonReset;

  /// No description provided for @commonAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get commonAll;

  /// No description provided for @exploreLoadingRoutes.
  ///
  /// In zh, this message translates to:
  /// **'正在加载路线…'**
  String get exploreLoadingRoutes;

  /// No description provided for @exploreSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索路线、山脉或地区...'**
  String get exploreSearchHint;

  /// No description provided for @exploreClearSearch.
  ///
  /// In zh, this message translates to:
  /// **'清空搜索'**
  String get exploreClearSearch;

  /// No description provided for @exploreSearchResultsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{找到 {count} 条路线}}'**
  String exploreSearchResultsCount(int count);

  /// No description provided for @exploreSearchAreaCount.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{此区域 {count} 条路线}}'**
  String exploreSearchAreaCount(int count);

  /// No description provided for @exploreFilter.
  ///
  /// In zh, this message translates to:
  /// **'筛选'**
  String get exploreFilter;

  /// No description provided for @exploreFilterWithCount.
  ///
  /// In zh, this message translates to:
  /// **'筛选 ({count})'**
  String exploreFilterWithCount(int count);

  /// No description provided for @exploreNoResults.
  ///
  /// In zh, this message translates to:
  /// **'没有符合条件的路线，试试调整筛选或搜索词。'**
  String get exploreNoResults;

  /// No description provided for @exploreFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'筛选与图例'**
  String get exploreFilterTitle;

  /// No description provided for @exploreRegion.
  ///
  /// In zh, this message translates to:
  /// **'地区'**
  String get exploreRegion;

  /// No description provided for @exploreRegionAll.
  ///
  /// In zh, this message translates to:
  /// **'全部地区'**
  String get exploreRegionAll;

  /// No description provided for @exploreRegionChina.
  ///
  /// In zh, this message translates to:
  /// **'中国境内'**
  String get exploreRegionChina;

  /// No description provided for @exploreRegionIntl.
  ///
  /// In zh, this message translates to:
  /// **'海外经典'**
  String get exploreRegionIntl;

  /// No description provided for @exploreDifficulty.
  ///
  /// In zh, this message translates to:
  /// **'难度等级'**
  String get exploreDifficulty;

  /// No description provided for @exploreDifficultyEasy.
  ///
  /// In zh, this message translates to:
  /// **'入门 1-2★'**
  String get exploreDifficultyEasy;

  /// No description provided for @exploreDifficultyMid.
  ///
  /// In zh, this message translates to:
  /// **'进阶 3★'**
  String get exploreDifficultyMid;

  /// No description provided for @exploreDifficultyHard.
  ///
  /// In zh, this message translates to:
  /// **'挑战 4-5★'**
  String get exploreDifficultyHard;

  /// No description provided for @exploreAccess.
  ///
  /// In zh, this message translates to:
  /// **'解锁方式'**
  String get exploreAccess;

  /// No description provided for @explorePriceFree.
  ///
  /// In zh, this message translates to:
  /// **'免费路线'**
  String get explorePriceFree;

  /// No description provided for @explorePricePaid.
  ///
  /// In zh, this message translates to:
  /// **'精品 / Pro'**
  String get explorePricePaid;

  /// No description provided for @exploreLegendCompleted.
  ///
  /// In zh, this message translates to:
  /// **'已完成路线'**
  String get exploreLegendCompleted;

  /// No description provided for @exploreLegendPending.
  ///
  /// In zh, this message translates to:
  /// **'待探索轨迹'**
  String get exploreLegendPending;

  /// No description provided for @exploreLegendStartFinish.
  ///
  /// In zh, this message translates to:
  /// **'▲ 起点 · ✓ 抵达'**
  String get exploreLegendStartFinish;

  /// No description provided for @exploreViewRoutesCount.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{查看 {count} 条路线}}'**
  String exploreViewRoutesCount(int count);

  /// No description provided for @exploreRouteNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到路线 {routeId}'**
  String exploreRouteNotFound(String routeId);

  /// No description provided for @exploreFocusPaceHint.
  ///
  /// In zh, this message translates to:
  /// **'每专注 1 分钟前进 {meters} 米 · 可分多次完成，进度自动保存'**
  String exploreFocusPaceHint(int meters);

  /// No description provided for @exploreBestSeason.
  ///
  /// In zh, this message translates to:
  /// **'最佳季节：{season}'**
  String exploreBestSeason(String season);

  /// No description provided for @exploreTrailPreview.
  ///
  /// In zh, this message translates to:
  /// **'真实轨迹预览'**
  String get exploreTrailPreview;

  /// No description provided for @exploreTapToLocate.
  ///
  /// In zh, this message translates to:
  /// **'点节点定位'**
  String get exploreTapToLocate;

  /// No description provided for @exploreMilestonesCount.
  ///
  /// In zh, this message translates to:
  /// **'沿途里程碑 ({count})'**
  String exploreMilestonesCount(int count);

  /// No description provided for @exploreCoverCredit.
  ///
  /// In zh, this message translates to:
  /// **'封面照片：{credit}'**
  String exploreCoverCredit(String credit);

  /// No description provided for @exploreTotalFocus.
  ///
  /// In zh, this message translates to:
  /// **'全程累计专注'**
  String get exploreTotalFocus;

  /// No description provided for @exploreRealDistance.
  ///
  /// In zh, this message translates to:
  /// **'真实长度'**
  String get exploreRealDistance;

  /// No description provided for @exploreDifficultySemantics.
  ///
  /// In zh, this message translates to:
  /// **'难度 {difficulty} / 5'**
  String exploreDifficultySemantics(int difficulty);

  /// No description provided for @exploreDifficultyValue.
  ///
  /// In zh, this message translates to:
  /// **'难度 · {label}'**
  String exploreDifficultyValue(String label);

  /// No description provided for @difficultyEasy1.
  ///
  /// In zh, this message translates to:
  /// **'轻松'**
  String get difficultyEasy1;

  /// No description provided for @difficultyEasy2.
  ///
  /// In zh, this message translates to:
  /// **'入门'**
  String get difficultyEasy2;

  /// No description provided for @difficultyModerate.
  ///
  /// In zh, this message translates to:
  /// **'适中'**
  String get difficultyModerate;

  /// No description provided for @difficultyHard.
  ///
  /// In zh, this message translates to:
  /// **'挑战'**
  String get difficultyHard;

  /// No description provided for @difficultyExtreme.
  ///
  /// In zh, this message translates to:
  /// **'极限'**
  String get difficultyExtreme;

  /// No description provided for @exploreLockedMapHint.
  ///
  /// In zh, this message translates to:
  /// **'未解锁路线仅展示起点预览'**
  String get exploreLockedMapHint;

  /// No description provided for @exploreGoUnlock.
  ///
  /// In zh, this message translates to:
  /// **'去解锁'**
  String get exploreGoUnlock;

  /// No description provided for @exploreMyProgress.
  ///
  /// In zh, this message translates to:
  /// **'我的进度'**
  String get exploreMyProgress;

  /// No description provided for @exploreHikeProgressSemantics.
  ///
  /// In zh, this message translates to:
  /// **'徒步进度 {percent}%'**
  String exploreHikeProgressSemantics(String percent);

  /// No description provided for @exploreRemainingDistance.
  ///
  /// In zh, this message translates to:
  /// **'剩余 {distance}'**
  String exploreRemainingDistance(String distance);

  /// No description provided for @exploreTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'总长 {km} km'**
  String exploreTotalDistance(String km);

  /// No description provided for @exploreSessionStats.
  ///
  /// In zh, this message translates to:
  /// **'累计专注 {focus} · 分心 {distractions} 次 · 放弃 {abandons} 次'**
  String exploreSessionStats(String focus, int distractions, int abandons);

  /// No description provided for @exploreMilestoneStart.
  ///
  /// In zh, this message translates to:
  /// **'起点'**
  String get exploreMilestoneStart;

  /// No description provided for @exploreMilestoneFinish.
  ///
  /// In zh, this message translates to:
  /// **'终点'**
  String get exploreMilestoneFinish;

  /// No description provided for @exploreMilestoneNext.
  ///
  /// In zh, this message translates to:
  /// **'下一站'**
  String get exploreMilestoneNext;

  /// No description provided for @exploreMilestoneSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{name}，{distance}'**
  String exploreMilestoneSemantics(String name, String distance);

  /// No description provided for @explorePreTripNotice.
  ///
  /// In zh, this message translates to:
  /// **'行前提示：{notice}'**
  String explorePreTripNotice(String notice);

  /// No description provided for @exploreUnlockPro.
  ///
  /// In zh, this message translates to:
  /// **'Pro 会员免费解锁'**
  String get exploreUnlockPro;

  /// No description provided for @exploreUnlockPrice.
  ///
  /// In zh, this message translates to:
  /// **'解锁此路线 ¥{price}'**
  String exploreUnlockPrice(String price);

  /// No description provided for @exploreHikeAgain.
  ///
  /// In zh, this message translates to:
  /// **'再次徒步（重走此路）'**
  String get exploreHikeAgain;

  /// No description provided for @exploreResumeFromCheckpoint.
  ///
  /// In zh, this message translates to:
  /// **'从断点继续出发'**
  String get exploreResumeFromCheckpoint;

  /// No description provided for @exploreStartFromHere.
  ///
  /// In zh, this message translates to:
  /// **'从这里出发'**
  String get exploreStartFromHere;

  /// No description provided for @exploreUpgradePro.
  ///
  /// In zh, this message translates to:
  /// **'升级 Pro'**
  String get exploreUpgradePro;

  /// No description provided for @explorePauseLimitNotice.
  ///
  /// In zh, this message translates to:
  /// **'免费版最多同时搁置 3 条路线，请先完成或恢复一条搁置路线，或升级 Pro 解锁无限搁置。'**
  String get explorePauseLimitNotice;

  /// No description provided for @homeOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'打开设置'**
  String get homeOpenSettings;

  /// No description provided for @homeSeasonal.
  ///
  /// In zh, this message translates to:
  /// **'时令策展'**
  String get homeSeasonal;

  /// No description provided for @homeSwipeMore.
  ///
  /// In zh, this message translates to:
  /// **'左右滑动 ›'**
  String get homeSwipeMore;

  /// No description provided for @homeEditorsPicks.
  ///
  /// In zh, this message translates to:
  /// **'编辑精选 · 世界路线'**
  String get homeEditorsPicks;

  /// No description provided for @homeAllMore.
  ///
  /// In zh, this message translates to:
  /// **'全部 ›'**
  String get homeAllMore;

  /// No description provided for @homeByMood.
  ///
  /// In zh, this message translates to:
  /// **'按心境挑选'**
  String get homeByMood;

  /// No description provided for @homeWorldRoutes.
  ///
  /// In zh, this message translates to:
  /// **'世界路线 · 慢慢逛'**
  String get homeWorldRoutes;

  /// No description provided for @homeTotalMileage.
  ///
  /// In zh, this message translates to:
  /// **'累计里程'**
  String get homeTotalMileage;

  /// No description provided for @homeFinishedJourneys.
  ///
  /// In zh, this message translates to:
  /// **'完成旅程'**
  String get homeFinishedJourneys;

  /// No description provided for @homeExplorableRoutes.
  ///
  /// In zh, this message translates to:
  /// **'可探索路线'**
  String get homeExplorableRoutes;

  /// No description provided for @homeJourneyCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'条'**
  String get homeJourneyCountUnit;

  /// No description provided for @homeRouteCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'条'**
  String get homeRouteCountUnit;

  /// No description provided for @homeDifficultyShort.
  ///
  /// In zh, this message translates to:
  /// **'难度 {difficulty}'**
  String homeDifficultyShort(int difficulty);

  /// No description provided for @homeGoalDone.
  ///
  /// In zh, this message translates to:
  /// **'今日目标已达成，剩下的都是额外收获。'**
  String get homeGoalDone;

  /// No description provided for @homeGoalLeftLate.
  ///
  /// In zh, this message translates to:
  /// **'还差 {minutes} 分钟，夜深了，明天继续也好。'**
  String homeGoalLeftLate(int minutes);

  /// No description provided for @homeGoalLeftMorning.
  ///
  /// In zh, this message translates to:
  /// **'还差 {minutes} 分钟，上午正是专注的好时候。'**
  String homeGoalLeftMorning(Object minutes);

  /// No description provided for @homeGoalLeftAfternoon.
  ///
  /// In zh, this message translates to:
  /// **'还差 {minutes} 分钟，下午有空就出发。'**
  String homeGoalLeftAfternoon(Object minutes);

  /// No description provided for @homeGoalLeftEvening.
  ///
  /// In zh, this message translates to:
  /// **'还差 {minutes} 分钟，晚上有空随时出发。'**
  String homeGoalLeftEvening(Object minutes);

  /// No description provided for @homeTodayFocus.
  ///
  /// In zh, this message translates to:
  /// **'今日专注'**
  String get homeTodayFocus;

  /// No description provided for @homeStreakDays.
  ///
  /// In zh, this message translates to:
  /// **'连续 {days} 天'**
  String homeStreakDays(int days);

  /// No description provided for @homeGoalMinutes.
  ///
  /// In zh, this message translates to:
  /// **'/ {goal} 分'**
  String homeGoalMinutes(int goal);

  /// No description provided for @homeScheduleSummary.
  ///
  /// In zh, this message translates to:
  /// **'今日日程 · {count} 项 · 完成 {done}'**
  String homeScheduleSummary(int count, int done);

  /// No description provided for @homeNextSchedule.
  ///
  /// In zh, this message translates to:
  /// **'下一项 · {title} · {time}'**
  String homeNextSchedule(String title, String time);

  /// No description provided for @homeDepart.
  ///
  /// In zh, this message translates to:
  /// **'出发'**
  String get homeDepart;

  /// No description provided for @homeViewSchedule.
  ///
  /// In zh, this message translates to:
  /// **'查看日程 ›'**
  String get homeViewSchedule;

  /// No description provided for @homeCurrentTrek.
  ///
  /// In zh, this message translates to:
  /// **'正在进行 · {region}'**
  String homeCurrentTrek(String region);

  /// No description provided for @homeStartJourney.
  ///
  /// In zh, this message translates to:
  /// **'开始一段旅程'**
  String get homeStartJourney;

  /// No description provided for @homeStartJourneySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'挑选一条世界路线，马上出发'**
  String get homeStartJourneySubtitle;

  /// No description provided for @homePartySemantics.
  ///
  /// In zh, this message translates to:
  /// **'结伴徒步，发起组队'**
  String get homePartySemantics;

  /// No description provided for @homePartyTitle.
  ///
  /// In zh, this message translates to:
  /// **'结伴徒步'**
  String get homePartyTitle;

  /// No description provided for @homePartySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'拉上好友，一起走一段路 · 最多 4 人'**
  String get homePartySubtitle;

  /// No description provided for @homePartyCreate.
  ///
  /// In zh, this message translates to:
  /// **'发起'**
  String get homePartyCreate;

  /// No description provided for @homeRouteMeta.
  ///
  /// In zh, this message translates to:
  /// **'{km} km · 难度 {difficulty}'**
  String homeRouteMeta(String km, int difficulty);

  /// No description provided for @homeEditorsNote.
  ///
  /// In zh, this message translates to:
  /// **'—— 编辑手记'**
  String get homeEditorsNote;

  /// No description provided for @homeOrphanSnapshotTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现无法恢复的未结算记录'**
  String get homeOrphanSnapshotTitle;

  /// No description provided for @homeOrphanSnapshotBody.
  ///
  /// In zh, this message translates to:
  /// **'该路线已从目录中移除（{routeId}），记录不再可恢复，可清理后继续。'**
  String homeOrphanSnapshotBody(String routeId);

  /// No description provided for @homeOrphanSnapshotDiscard.
  ///
  /// In zh, this message translates to:
  /// **'清理记录'**
  String get homeOrphanSnapshotDiscard;

  /// No description provided for @homePendingFocusDetected.
  ///
  /// In zh, this message translates to:
  /// **'检测到未结算专注：{route}'**
  String homePendingFocusDetected(String route);

  /// No description provided for @homePendingFocusMinutes.
  ///
  /// In zh, this message translates to:
  /// **'已记录 {minutes} 分钟'**
  String homePendingFocusMinutes(int minutes);

  /// No description provided for @homeDiscard.
  ///
  /// In zh, this message translates to:
  /// **'丢弃'**
  String get homeDiscard;

  /// No description provided for @homeDiscardPendingSemantics.
  ///
  /// In zh, this message translates to:
  /// **'丢弃未结算专注'**
  String get homeDiscardPendingSemantics;

  /// No description provided for @homeResumeTimer.
  ///
  /// In zh, this message translates to:
  /// **'恢复计时'**
  String get homeResumeTimer;

  /// No description provided for @homeDiscardPendingTitle.
  ///
  /// In zh, this message translates to:
  /// **'丢弃未结算专注'**
  String get homeDiscardPendingTitle;

  /// No description provided for @homeDiscardPendingMessage.
  ///
  /// In zh, this message translates to:
  /// **'确认丢弃？已记录的 {minutes} 分钟不会计入旅程。'**
  String homeDiscardPendingMessage(Object minutes);

  /// No description provided for @homeSeason1Kicker.
  ///
  /// In zh, this message translates to:
  /// **'时令策展 · 立冬'**
  String get homeSeason1Kicker;

  /// No description provided for @homeSeason1Title.
  ///
  /// In zh, this message translates to:
  /// **'去看今冬第一场雪线'**
  String get homeSeason1Title;

  /// No description provided for @homeSeason1Desc.
  ///
  /// In zh, this message translates to:
  /// **'冷空气南下，雪线正悄悄降低。'**
  String get homeSeason1Desc;

  /// No description provided for @homeSeason2Kicker.
  ///
  /// In zh, this message translates to:
  /// **'时令策展 · 深秋'**
  String get homeSeason2Kicker;

  /// No description provided for @homeSeason2Title.
  ///
  /// In zh, this message translates to:
  /// **'去山里捡一片红叶'**
  String get homeSeason2Title;

  /// No description provided for @homeSeason2Desc.
  ///
  /// In zh, this message translates to:
  /// **'层林尽染，一年里最浓的秋天。'**
  String get homeSeason2Desc;

  /// No description provided for @homeSeason3Kicker.
  ///
  /// In zh, this message translates to:
  /// **'时令策展 · 春日'**
  String get homeSeason3Kicker;

  /// No description provided for @homeSeason3Title.
  ///
  /// In zh, this message translates to:
  /// **'去看漫山草甸返青'**
  String get homeSeason3Title;

  /// No description provided for @homeSeason3Desc.
  ///
  /// In zh, this message translates to:
  /// **'雪线退去，草甸与云海次第醒来。'**
  String get homeSeason3Desc;

  /// No description provided for @homeSeason4Kicker.
  ///
  /// In zh, this message translates to:
  /// **'时令策展 · 夏日'**
  String get homeSeason4Kicker;

  /// No description provided for @homeSeason4Title.
  ///
  /// In zh, this message translates to:
  /// **'去火山口等一场日出'**
  String get homeSeason4Title;

  /// No description provided for @homeSeason4Desc.
  ///
  /// In zh, this message translates to:
  /// **'七月开山，黎明前登上剑峰。'**
  String get homeSeason4Desc;

  /// No description provided for @homeMoodCloudSea.
  ///
  /// In zh, this message translates to:
  /// **'云海之上'**
  String get homeMoodCloudSea;

  /// No description provided for @homeMoodPilgrimage.
  ///
  /// In zh, this message translates to:
  /// **'朝圣长线'**
  String get homeMoodPilgrimage;

  /// No description provided for @homeMoodSnowline.
  ///
  /// In zh, this message translates to:
  /// **'雪线挑战'**
  String get homeMoodSnowline;

  /// No description provided for @homeMoodDayHike.
  ///
  /// In zh, this message translates to:
  /// **'一日山野'**
  String get homeMoodDayHike;

  /// No description provided for @homeQuote1.
  ///
  /// In zh, this message translates to:
  /// **'行到水穷处，坐看云起时。'**
  String get homeQuote1;

  /// No description provided for @homeQuote2.
  ///
  /// In zh, this message translates to:
  /// **'会当凌绝顶，一览众山小。'**
  String get homeQuote2;

  /// No description provided for @homeQuote3.
  ///
  /// In zh, this message translates to:
  /// **'路漫漫其修远兮，吾将上下而求索。'**
  String get homeQuote3;

  /// No description provided for @homeQuote4.
  ///
  /// In zh, this message translates to:
  /// **'山就在那里。'**
  String get homeQuote4;

  /// No description provided for @homeQuote5.
  ///
  /// In zh, this message translates to:
  /// **'心远地自偏。'**
  String get homeQuote5;

  /// No description provided for @homeQuote6.
  ///
  /// In zh, this message translates to:
  /// **'一蓑烟雨任平生。'**
  String get homeQuote6;

  /// No description provided for @homeQuote7.
  ///
  /// In zh, this message translates to:
  /// **'采菊东篱下，悠然见南山。'**
  String get homeQuote7;

  /// No description provided for @homeQuote8.
  ///
  /// In zh, this message translates to:
  /// **'我见青山多妩媚。'**
  String get homeQuote8;

  /// No description provided for @homeQuote9.
  ///
  /// In zh, this message translates to:
  /// **'千里之行，始于足下。'**
  String get homeQuote9;

  /// No description provided for @homeQuote10.
  ///
  /// In zh, this message translates to:
  /// **'不积跬步，无以至千里。'**
  String get homeQuote10;

  /// No description provided for @homeQuote11.
  ///
  /// In zh, this message translates to:
  /// **'慢下来，才看得见风景。'**
  String get homeQuote11;

  /// No description provided for @homeQuote12.
  ///
  /// In zh, this message translates to:
  /// **'山不向我走来，我便向山走去。'**
  String get homeQuote12;

  /// No description provided for @settingsLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'界面与内容的显示语言'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsLanguageFollowSystemHint.
  ///
  /// In zh, this message translates to:
  /// **'跟随设备语言自动匹配'**
  String get settingsLanguageFollowSystemHint;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get settingsLanguageZh;

  /// No description provided for @settingsLanguageZhHant.
  ///
  /// In zh, this message translates to:
  /// **'繁體中文'**
  String get settingsLanguageZhHant;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsLanguageJa.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get settingsLanguageJa;

  /// 昵称为空时的展示名；数据库存空串表示未设置
  ///
  /// In zh, this message translates to:
  /// **'山行者'**
  String get settingsDefaultNickname;

  /// No description provided for @storyComingSoon.
  ///
  /// In zh, this message translates to:
  /// **'叙事筹备中'**
  String get storyComingSoon;

  /// No description provided for @storyComingSoonHint.
  ///
  /// In zh, this message translates to:
  /// **'这条路线的手记与照片文案仍在筹备，完成后会随更新自动补齐。'**
  String get storyComingSoonHint;

  /// 占位符与复数示例：中文无语数变化，统一走 other
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{今日 {count} 次专注}}'**
  String focusSessionsToday(num count);

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @commonNext.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get commonNext;

  /// No description provided for @commonPrevious.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get commonPrevious;

  /// No description provided for @commonAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get commonAdd;

  /// No description provided for @commonGotIt.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get commonGotIt;

  /// No description provided for @commonShare.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get commonShare;

  /// No description provided for @commonExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开'**
  String get commonExpand;

  /// No description provided for @commonCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get commonCollapse;

  /// No description provided for @commonElevationMeters.
  ///
  /// In zh, this message translates to:
  /// **'海拔 {meters}m'**
  String commonElevationMeters(int meters);

  /// No description provided for @focusSessionTimerHintCountdown.
  ///
  /// In zh, this message translates to:
  /// **'设定目标时长，走完自动结算'**
  String get focusSessionTimerHintCountdown;

  /// No description provided for @focusSessionTimerHintCountup.
  ///
  /// In zh, this message translates to:
  /// **'不设目标，自由心流，随时停下结束'**
  String get focusSessionTimerHintCountup;

  /// No description provided for @focusSessionTimerHintPomodoro.
  ///
  /// In zh, this message translates to:
  /// **'按固定节奏行军与歇脚，循环推进'**
  String get focusSessionTimerHintPomodoro;

  /// No description provided for @focusSessionCloseDeparture.
  ///
  /// In zh, this message translates to:
  /// **'关闭出发配置'**
  String get focusSessionCloseDeparture;

  /// No description provided for @focusSessionReady.
  ///
  /// In zh, this message translates to:
  /// **'准备踏上山路'**
  String get focusSessionReady;

  /// No description provided for @focusSessionTimerMode.
  ///
  /// In zh, this message translates to:
  /// **'计时模式'**
  String get focusSessionTimerMode;

  /// No description provided for @focusSessionDurationMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String focusSessionDurationMinutes(int minutes);

  /// No description provided for @focusSessionPomoPerRound.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟 / 轮'**
  String focusSessionPomoPerRound(int minutes);

  /// No description provided for @focusSessionTimerCountdown.
  ///
  /// In zh, this message translates to:
  /// **'倒计时'**
  String get focusSessionTimerCountdown;

  /// No description provided for @focusSessionTimerCountup.
  ///
  /// In zh, this message translates to:
  /// **'正计时'**
  String get focusSessionTimerCountup;

  /// No description provided for @focusSessionTimerPomodoro.
  ///
  /// In zh, this message translates to:
  /// **'番茄'**
  String get focusSessionTimerPomodoro;

  /// No description provided for @focusSessionCountupDescription.
  ///
  /// In zh, this message translates to:
  /// **'从 00:00 开始自由向上计时（单次上限 240 分钟），不被倒计时闹钟打断心流，随时点击「结束专注」按实际时长结算里程。'**
  String get focusSessionCountupDescription;

  /// No description provided for @focusSessionTagsSection.
  ///
  /// In zh, this message translates to:
  /// **'专注事务标签'**
  String get focusSessionTagsSection;

  /// No description provided for @focusSessionNewTag.
  ///
  /// In zh, this message translates to:
  /// **'新建标签'**
  String get focusSessionNewTag;

  /// No description provided for @focusSessionTagPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'输入标签名（如：论文修改）'**
  String get focusSessionTagPlaceholder;

  /// No description provided for @focusSessionDeveloperOptions.
  ///
  /// In zh, this message translates to:
  /// **'开发者选项'**
  String get focusSessionDeveloperOptions;

  /// No description provided for @focusSessionDistractionMonitor.
  ///
  /// In zh, this message translates to:
  /// **'专注防分心监测'**
  String get focusSessionDistractionMonitor;

  /// No description provided for @focusSessionDistractionHint.
  ///
  /// In zh, this message translates to:
  /// **'切出超过 {seconds} 秒将温和暂停计时'**
  String focusSessionDistractionHint(int seconds);

  /// No description provided for @focusSessionDistractionOffHint.
  ///
  /// In zh, this message translates to:
  /// **'切出监测已关闭，不会自动暂停计时'**
  String get focusSessionDistractionOffHint;

  /// No description provided for @focusSessionRouteMeta.
  ///
  /// In zh, this message translates to:
  /// **'{distance} km · 难度 {difficulty} · 建议 {days} 天'**
  String focusSessionRouteMeta(String distance, int difficulty, int days);

  /// No description provided for @focusSessionInviteTitle.
  ///
  /// In zh, this message translates to:
  /// **'邀请好友一起'**
  String get focusSessionInviteTitle;

  /// No description provided for @focusSessionInviteSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选好路线后，拉朋友结伴同行'**
  String get focusSessionInviteSubtitle;

  /// No description provided for @focusSessionInvite.
  ///
  /// In zh, this message translates to:
  /// **'邀请'**
  String get focusSessionInvite;

  /// No description provided for @focusSessionPomoFocus.
  ///
  /// In zh, this message translates to:
  /// **'行军 {minutes} 分'**
  String focusSessionPomoFocus(int minutes);

  /// No description provided for @focusSessionPomoBreak.
  ///
  /// In zh, this message translates to:
  /// **'歇脚 {minutes} 分'**
  String focusSessionPomoBreak(int minutes);

  /// No description provided for @focusSessionPomoRounds.
  ///
  /// In zh, this message translates to:
  /// **'× {count} 轮'**
  String focusSessionPomoRounds(int count);

  /// No description provided for @focusSessionPomoLongBreak.
  ///
  /// In zh, this message translates to:
  /// **'长歇 {minutes} 分'**
  String focusSessionPomoLongBreak(int minutes);

  /// No description provided for @focusSessionPomoExplanation.
  ///
  /// In zh, this message translates to:
  /// **'完成一轮行军自动进入歇脚，歇脚期间计时暂停、不产生行进里程。'**
  String get focusSessionPomoExplanation;

  /// No description provided for @focusSessionTagSelected.
  ///
  /// In zh, this message translates to:
  /// **'{name}，已选中'**
  String focusSessionTagSelected(String name);

  /// No description provided for @focusSessionMoreTags.
  ///
  /// In zh, this message translates to:
  /// **'更多 +{count}'**
  String focusSessionMoreTags(int count);

  /// No description provided for @focusSessionHoursMinutes.
  ///
  /// In zh, this message translates to:
  /// **'小时:分钟'**
  String get focusSessionHoursMinutes;

  /// No description provided for @focusSessionDemoSpeedTitle.
  ///
  /// In zh, this message translates to:
  /// **'Demo 行进倍速体验'**
  String get focusSessionDemoSpeedTitle;

  /// No description provided for @focusSessionDemoSpeedDescription.
  ///
  /// In zh, this message translates to:
  /// **'开启 60× 后 1 秒等于 1 分钟，便于快速体验里程碑奇遇'**
  String get focusSessionDemoSpeedDescription;

  /// No description provided for @focusSessionDepart.
  ///
  /// In zh, this message translates to:
  /// **'出发'**
  String get focusSessionDepart;

  /// No description provided for @focusSessionSoundWind.
  ///
  /// In zh, this message translates to:
  /// **'山风'**
  String get focusSessionSoundWind;

  /// No description provided for @focusSessionSoundStream.
  ///
  /// In zh, this message translates to:
  /// **'溪流'**
  String get focusSessionSoundStream;

  /// No description provided for @focusSessionSoundCampfire.
  ///
  /// In zh, this message translates to:
  /// **'营火'**
  String get focusSessionSoundCampfire;

  /// No description provided for @focusSessionSoundRain.
  ///
  /// In zh, this message translates to:
  /// **'细雨'**
  String get focusSessionSoundRain;

  /// No description provided for @focusSessionSoundBirds.
  ///
  /// In zh, this message translates to:
  /// **'鸟鸣'**
  String get focusSessionSoundBirds;

  /// No description provided for @focusSessionSoundFootsteps.
  ///
  /// In zh, this message translates to:
  /// **'脚步'**
  String get focusSessionSoundFootsteps;

  /// No description provided for @focusSessionSoundLeaves.
  ///
  /// In zh, this message translates to:
  /// **'林叶'**
  String get focusSessionSoundLeaves;

  /// No description provided for @focusSessionSoundSnowWind.
  ///
  /// In zh, this message translates to:
  /// **'风雪'**
  String get focusSessionSoundSnowWind;

  /// No description provided for @focusSessionSoundCrickets.
  ///
  /// In zh, this message translates to:
  /// **'夜虫'**
  String get focusSessionSoundCrickets;

  /// No description provided for @focusSessionRouteMissing.
  ///
  /// In zh, this message translates to:
  /// **'路线不存在或已下架'**
  String get focusSessionRouteMissing;

  /// No description provided for @focusSessionMomentSummary.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{已记 {count} 段随笔 · 拍下 {count} 张照片}}'**
  String focusSessionMomentSummary(int count);

  /// No description provided for @focusSessionMomentAfterSession.
  ///
  /// In zh, this message translates to:
  /// **'{summary}（结束后可查看）'**
  String focusSessionMomentAfterSession(String summary);

  /// No description provided for @focusSessionOvertime.
  ///
  /// In zh, this message translates to:
  /// **'心流加班中'**
  String get focusSessionOvertime;

  /// No description provided for @focusSessionTargetMode.
  ///
  /// In zh, this message translates to:
  /// **'目标 {minutes} 分钟'**
  String focusSessionTargetMode(int minutes);

  /// No description provided for @focusSessionCountupMode.
  ///
  /// In zh, this message translates to:
  /// **'自由正计时'**
  String get focusSessionCountupMode;

  /// No description provided for @focusSessionPomodoroRound.
  ///
  /// In zh, this message translates to:
  /// **'第 {round}/{cycles} 轮 · {phase}'**
  String focusSessionPomodoroRound(int round, int cycles, String phase);

  /// No description provided for @focusSessionPhaseFocus.
  ///
  /// In zh, this message translates to:
  /// **'行军'**
  String get focusSessionPhaseFocus;

  /// No description provided for @focusSessionPhaseShortBreak.
  ///
  /// In zh, this message translates to:
  /// **'歇脚'**
  String get focusSessionPhaseShortBreak;

  /// No description provided for @focusSessionPhaseLongBreak.
  ///
  /// In zh, this message translates to:
  /// **'长歇'**
  String get focusSessionPhaseLongBreak;

  /// No description provided for @focusSessionSprintFinish.
  ///
  /// In zh, this message translates to:
  /// **'冲刺终点'**
  String get focusSessionSprintFinish;

  /// No description provided for @focusSessionNextStop.
  ///
  /// In zh, this message translates to:
  /// **'下一站 {name}'**
  String focusSessionNextStop(String name);

  /// No description provided for @focusSessionPartyTag.
  ///
  /// In zh, this message translates to:
  /// **'{tag} · 结伴同行'**
  String focusSessionPartyTag(String tag);

  /// No description provided for @focusSessionSelf.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get focusSessionSelf;

  /// No description provided for @focusSessionTeammateFallback.
  ///
  /// In zh, this message translates to:
  /// **'队友'**
  String get focusSessionTeammateFallback;

  /// No description provided for @focusSessionMixer.
  ///
  /// In zh, this message translates to:
  /// **'环境音混音'**
  String get focusSessionMixer;

  /// No description provided for @focusSessionMoreOptions.
  ///
  /// In zh, this message translates to:
  /// **'更多选项'**
  String get focusSessionMoreOptions;

  /// No description provided for @focusSessionSpeedSemantics.
  ///
  /// In zh, this message translates to:
  /// **'Demo 倍速 {multiplier}×，点击切换'**
  String focusSessionSpeedSemantics(int multiplier);

  /// No description provided for @focusSessionPausedTitle.
  ///
  /// In zh, this message translates to:
  /// **'已暂停行进'**
  String get focusSessionPausedTitle;

  /// No description provided for @focusSessionPausedHint.
  ///
  /// In zh, this message translates to:
  /// **'旅者正在原地休整，点击继续按钮恢复'**
  String get focusSessionPausedHint;

  /// No description provided for @focusSessionResume.
  ///
  /// In zh, this message translates to:
  /// **'继续行进'**
  String get focusSessionResume;

  /// No description provided for @focusSessionPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get focusSessionPause;

  /// No description provided for @focusSessionEnd.
  ///
  /// In zh, this message translates to:
  /// **'结束专注'**
  String get focusSessionEnd;

  /// No description provided for @focusSessionProgressStats.
  ///
  /// In zh, this message translates to:
  /// **'已走 +{walked} · 已行 {percent}% · 剩余 {remaining}'**
  String focusSessionProgressStats(
    String walked,
    String percent,
    String remaining,
  );

  /// No description provided for @focusSessionMixerTitle.
  ///
  /// In zh, this message translates to:
  /// **'环境音混音台'**
  String get focusSessionMixerTitle;

  /// No description provided for @focusSessionUnmute.
  ///
  /// In zh, this message translates to:
  /// **'取消静音'**
  String get focusSessionUnmute;

  /// No description provided for @focusSessionMuteAll.
  ///
  /// In zh, this message translates to:
  /// **'全部静音'**
  String get focusSessionMuteAll;

  /// No description provided for @focusSessionVolumeSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{label} 音量，百分比'**
  String focusSessionVolumeSemantics(String label);

  /// No description provided for @focusSessionTargetReached.
  ///
  /// In zh, this message translates to:
  /// **'已达成 {minutes} 分钟目标！'**
  String focusSessionTargetReached(int minutes);

  /// No description provided for @focusSessionTargetPrompt.
  ///
  /// In zh, this message translates to:
  /// **'旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。'**
  String get focusSessionTargetPrompt;

  /// No description provided for @focusSessionContinueOvertime.
  ///
  /// In zh, this message translates to:
  /// **'继续心流前行'**
  String get focusSessionContinueOvertime;

  /// No description provided for @focusSessionCampAndSettle.
  ///
  /// In zh, this message translates to:
  /// **'扎营并结算'**
  String get focusSessionCampAndSettle;

  /// No description provided for @focusSessionEndTitle.
  ///
  /// In zh, this message translates to:
  /// **'本次先扎营休息？'**
  String get focusSessionEndTitle;

  /// No description provided for @focusSessionEndMessage.
  ///
  /// In zh, this message translates to:
  /// **'本次「{tag}」有效专注 {minutes} 分钟（累计 {elapsed}），将为你结算 {distance} 行程并保存断点。'**
  String focusSessionEndMessage(
    String tag,
    int minutes,
    String elapsed,
    String distance,
  );

  /// No description provided for @focusSessionContinueFocus.
  ///
  /// In zh, this message translates to:
  /// **'继续专注'**
  String get focusSessionContinueFocus;

  /// No description provided for @focusSessionConfirmCamp.
  ///
  /// In zh, this message translates to:
  /// **'确认扎营'**
  String get focusSessionConfirmCamp;

  /// No description provided for @focusSessionAbandonTitle.
  ///
  /// In zh, this message translates to:
  /// **'提前扎营，保存本次进度'**
  String get focusSessionAbandonTitle;

  /// No description provided for @focusSessionAbandonMessage.
  ///
  /// In zh, this message translates to:
  /// **'不必苛责自己：已走里程会完整保留在断点处，随时可以回来继续。'**
  String get focusSessionAbandonMessage;

  /// No description provided for @focusSessionSlideToCamp.
  ///
  /// In zh, this message translates to:
  /// **'向右滑动确认扎营'**
  String get focusSessionSlideToCamp;

  /// No description provided for @focusSessionCampProgressSemantics.
  ///
  /// In zh, this message translates to:
  /// **'扎营确认进度，百分比'**
  String get focusSessionCampProgressSemantics;

  /// No description provided for @focusSessionBackToFocus.
  ///
  /// In zh, this message translates to:
  /// **'返回专注'**
  String get focusSessionBackToFocus;

  /// No description provided for @focusSessionPartyOnline.
  ///
  /// In zh, this message translates to:
  /// **'队友 {count} 人在线'**
  String focusSessionPartyOnline(int count);

  /// No description provided for @focusSessionPartyWalked.
  ///
  /// In zh, this message translates to:
  /// **'队伍已同走 {km} km{goal}'**
  String focusSessionPartyWalked(String km, String goal);

  /// No description provided for @focusSessionPartyGoalRemainingMinutes.
  ///
  /// In zh, this message translates to:
  /// **' · 目标还差 {remaining} 分钟'**
  String focusSessionPartyGoalRemainingMinutes(int remaining);

  /// No description provided for @focusSessionPartyGoalRemainingKm.
  ///
  /// In zh, this message translates to:
  /// **' · 目标还差 {remaining} km'**
  String focusSessionPartyGoalRemainingKm(String remaining);

  /// No description provided for @focusSessionPartyGoalMinutes.
  ///
  /// In zh, this message translates to:
  /// **'队伍目标 · {target} 分钟'**
  String focusSessionPartyGoalMinutes(int target);

  /// No description provided for @focusSessionPartyGoalDoneMinutes.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {done} 分钟'**
  String focusSessionPartyGoalDoneMinutes(int done);

  /// No description provided for @focusSessionPartyGoalKm.
  ///
  /// In zh, this message translates to:
  /// **'队伍目标 · {target} km'**
  String focusSessionPartyGoalKm(String target);

  /// No description provided for @focusSessionPartyGoalDoneKm.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {done} km'**
  String focusSessionPartyGoalDoneKm(String done);

  /// No description provided for @focusSessionMilestoneReached.
  ///
  /// In zh, this message translates to:
  /// **'已抵达里程碑「{name}」'**
  String focusSessionMilestoneReached(String name);

  /// No description provided for @focusSessionEncounterUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'奇遇解锁：{title}'**
  String focusSessionEncounterUnlocked(String title);

  /// No description provided for @focusSessionEncounterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 结束后可查看明信片'**
  String focusSessionEncounterSubtitle(String name);

  /// No description provided for @focusSessionSettleFailed.
  ///
  /// In zh, this message translates to:
  /// **'结算失败：{error}'**
  String focusSessionSettleFailed(String error);

  /// No description provided for @focusSessionDefaultTag.
  ///
  /// In zh, this message translates to:
  /// **'深度工作'**
  String get focusSessionDefaultTag;

  /// No description provided for @focusSessionAwayNotice.
  ///
  /// In zh, this message translates to:
  /// **'刚刚离开页面 {seconds} 秒，已温和暂停，点击继续前行'**
  String focusSessionAwayNotice(int seconds);

  /// No description provided for @settlementDefaultTag.
  ///
  /// In zh, this message translates to:
  /// **'静心探索'**
  String get settlementDefaultTag;

  /// No description provided for @settlementOtherMoments.
  ///
  /// In zh, this message translates to:
  /// **'这一程的其他拾光'**
  String get settlementOtherMoments;

  /// No description provided for @settlementStoredInBag.
  ///
  /// In zh, this message translates to:
  /// **'已收入行囊'**
  String get settlementStoredInBag;

  /// No description provided for @settlementEncounterPostcards.
  ///
  /// In zh, this message translates to:
  /// **'沿途奇遇明信片 ({count})'**
  String settlementEncounterPostcards(int count);

  /// No description provided for @settlementEncountersCollected.
  ///
  /// In zh, this message translates to:
  /// **'已收入奇遇图鉴'**
  String get settlementEncountersCollected;

  /// No description provided for @settlementTodayStats.
  ///
  /// In zh, this message translates to:
  /// **'今日累计专注 {minutes} 分钟 · 连续专注 {days} 天'**
  String settlementTodayStats(int minutes, int days);

  /// No description provided for @settlementPosterFailed.
  ///
  /// In zh, this message translates to:
  /// **'海报生成失败：{error}'**
  String settlementPosterFailed(String error);

  /// No description provided for @settlementSaveCard.
  ///
  /// In zh, this message translates to:
  /// **'保存卡片'**
  String get settlementSaveCard;

  /// No description provided for @settlementSavedToGallery.
  ///
  /// In zh, this message translates to:
  /// **'已保存到相册'**
  String get settlementSavedToGallery;

  /// No description provided for @settlementSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String settlementSaveFailed(String error);

  /// No description provided for @settlementShareFailed.
  ///
  /// In zh, this message translates to:
  /// **'分享失败：{error}'**
  String settlementShareFailed(String error);

  /// No description provided for @settlementShareText.
  ///
  /// In zh, this message translates to:
  /// **'{route} · 本次行进 +{distance}'**
  String settlementShareText(String route, String distance);

  /// No description provided for @settlementArrived.
  ///
  /// In zh, this message translates to:
  /// **'抵达路线终点'**
  String get settlementArrived;

  /// No description provided for @settlementCampRested.
  ///
  /// In zh, this message translates to:
  /// **'今日扎营休息'**
  String get settlementCampRested;

  /// No description provided for @settlementCampHeader.
  ///
  /// In zh, this message translates to:
  /// **'{status} · {tag}'**
  String settlementCampHeader(String status, String tag);

  /// No description provided for @settlementEffectiveFocus.
  ///
  /// In zh, this message translates to:
  /// **'有效专注'**
  String get settlementEffectiveFocus;

  /// No description provided for @settlementSessionDistance.
  ///
  /// In zh, this message translates to:
  /// **'本次行进'**
  String get settlementSessionDistance;

  /// No description provided for @settlementCumulativeProgress.
  ///
  /// In zh, this message translates to:
  /// **'累计进度'**
  String get settlementCumulativeProgress;

  /// No description provided for @settlementProgressSemantics.
  ///
  /// In zh, this message translates to:
  /// **'累计进度 {percent}%'**
  String settlementProgressSemantics(String percent);

  /// No description provided for @settlementWalkedKm.
  ///
  /// In zh, this message translates to:
  /// **'已走 {km} km'**
  String settlementWalkedKm(String km);

  /// No description provided for @settlementTotalKm.
  ///
  /// In zh, this message translates to:
  /// **'全程 {km} km'**
  String settlementTotalKm(String km);

  /// No description provided for @settlementCheckpointSaved.
  ///
  /// In zh, this message translates to:
  /// **'断点已保存，下次从当前位置继续。'**
  String get settlementCheckpointSaved;

  /// No description provided for @settlementOverflow.
  ///
  /// In zh, this message translates to:
  /// **'超出终点的 {distance} 已计入你的累计总里程'**
  String settlementOverflow(String distance);

  /// No description provided for @settlementMilestoneUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'解锁新里程碑：{names}'**
  String settlementMilestoneUnlocked(String names);

  /// No description provided for @settlementSouvenirBackSemantics.
  ///
  /// In zh, this message translates to:
  /// **'路线纪念卡背面'**
  String get settlementSouvenirBackSemantics;

  /// No description provided for @settlementSouvenirFrontSemantics.
  ///
  /// In zh, this message translates to:
  /// **'路线纪念卡，轻触翻开'**
  String get settlementSouvenirFrontSemantics;

  /// No description provided for @settlementSouvenirDelivered.
  ///
  /// In zh, this message translates to:
  /// **'路线纪念品已送达'**
  String get settlementSouvenirDelivered;

  /// No description provided for @settlementTapToFlip.
  ///
  /// In zh, this message translates to:
  /// **'轻触翻开纪念卡'**
  String get settlementTapToFlip;

  /// No description provided for @settlementSouvenirBaseHint.
  ///
  /// In zh, this message translates to:
  /// **'将自动陈列于「基地」陈列柜中'**
  String get settlementSouvenirBaseHint;

  /// No description provided for @settlementContinueBag.
  ///
  /// In zh, this message translates to:
  /// **'收入行囊'**
  String get settlementContinueBag;

  /// No description provided for @settlementContinueSouvenir.
  ///
  /// In zh, this message translates to:
  /// **'去「基地」陈列纪念品'**
  String get settlementContinueSouvenir;

  /// No description provided for @settlementContinuePostcards.
  ///
  /// In zh, this message translates to:
  /// **'去「基地」查看新奇遇明信片'**
  String get settlementContinuePostcards;

  /// No description provided for @settlementBackHome.
  ///
  /// In zh, this message translates to:
  /// **'回到首页'**
  String get settlementBackHome;

  /// No description provided for @settlementAgain.
  ///
  /// In zh, this message translates to:
  /// **'再来一次'**
  String get settlementAgain;

  /// No description provided for @settlementGenerateShareCard.
  ///
  /// In zh, this message translates to:
  /// **'生成分享卡'**
  String get settlementGenerateShareCard;

  /// No description provided for @settlementTodayPage.
  ///
  /// In zh, this message translates to:
  /// **'今日一页'**
  String get settlementTodayPage;

  /// No description provided for @settlementRoutePhotos.
  ///
  /// In zh, this message translates to:
  /// **'路线影像'**
  String get settlementRoutePhotos;

  /// No description provided for @settlementSavedDiary.
  ///
  /// In zh, this message translates to:
  /// **'已收入基地「山行日记」'**
  String get settlementSavedDiary;

  /// No description provided for @settlementTripData.
  ///
  /// In zh, this message translates to:
  /// **'本次行程数据'**
  String get settlementTripData;

  /// No description provided for @settlementMomentSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{title}，{place}'**
  String settlementMomentSemantics(String title, String place);

  /// No description provided for @archiveLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'专注记录加载失败'**
  String get archiveLoadFailed;

  /// No description provided for @archivePeriodRecordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'{period}专注记录'**
  String archivePeriodRecordsTitle(String period);

  /// No description provided for @archivePeriodRecordsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{range} · {duration} · {count} 次'**
  String archivePeriodRecordsSubtitle(String range, String duration, int count);

  /// No description provided for @archiveDayRecordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'{date}专注记录'**
  String archiveDayRecordsTitle(String date);

  /// No description provided for @archiveDayRecordsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{duration} · {count} 次专注'**
  String archiveDayRecordsSubtitle(String duration, int count);

  /// No description provided for @archiveEmptyStartTitle.
  ///
  /// In zh, this message translates to:
  /// **'从一段专注开始'**
  String get archiveEmptyStartTitle;

  /// No description provided for @archiveEmptyStartDescription.
  ///
  /// In zh, this message translates to:
  /// **'完成专注后，这里会显示时长趋势、坚持日历和专注时段。'**
  String get archiveEmptyStartDescription;

  /// No description provided for @archiveEmptyRangeTitle.
  ///
  /// In zh, this message translates to:
  /// **'这个时间段还没有专注记录'**
  String get archiveEmptyRangeTitle;

  /// No description provided for @archiveEmptyRangeDescription.
  ///
  /// In zh, this message translates to:
  /// **'换一个时间范围，或从一段专注开始。'**
  String get archiveEmptyRangeDescription;

  /// No description provided for @archiveEmptyFilteredTitle.
  ///
  /// In zh, this message translates to:
  /// **'当前筛选暂无记录'**
  String get archiveEmptyFilteredTitle;

  /// No description provided for @archiveEmptyFilteredDescription.
  ///
  /// In zh, this message translates to:
  /// **'清除标签筛选，查看当前范围的全部记录。'**
  String get archiveEmptyFilteredDescription;

  /// No description provided for @archiveStartFocus.
  ///
  /// In zh, this message translates to:
  /// **'开始专注'**
  String get archiveStartFocus;

  /// No description provided for @archiveClearTagFilter.
  ///
  /// In zh, this message translates to:
  /// **'清除筛选'**
  String get archiveClearTagFilter;

  /// No description provided for @archiveDataLabel.
  ///
  /// In zh, this message translates to:
  /// **'专注数据'**
  String get archiveDataLabel;

  /// No description provided for @archiveAnalysisTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注分析'**
  String get archiveAnalysisTitle;

  /// No description provided for @archiveRangeDay.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get archiveRangeDay;

  /// No description provided for @archiveRangeWeek.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get archiveRangeWeek;

  /// No description provided for @archiveRangeMonth.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get archiveRangeMonth;

  /// No description provided for @archiveRangeYear.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get archiveRangeYear;

  /// No description provided for @archiveRangeSemantics.
  ///
  /// In zh, this message translates to:
  /// **'统计范围'**
  String get archiveRangeSemantics;

  /// No description provided for @archiveAllTags.
  ///
  /// In zh, this message translates to:
  /// **'全部标签'**
  String get archiveAllTags;

  /// No description provided for @archivePeriodToday.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get archivePeriodToday;

  /// No description provided for @archivePeriodWeek.
  ///
  /// In zh, this message translates to:
  /// **'本周'**
  String get archivePeriodWeek;

  /// No description provided for @archivePeriodMonth.
  ///
  /// In zh, this message translates to:
  /// **'本月'**
  String get archivePeriodMonth;

  /// No description provided for @archivePeriodYear.
  ///
  /// In zh, this message translates to:
  /// **'今年'**
  String get archivePeriodYear;

  /// No description provided for @archivePeriodFocus.
  ///
  /// In zh, this message translates to:
  /// **'{period}专注'**
  String archivePeriodFocus(String period);

  /// No description provided for @archiveActiveDaysSessions.
  ///
  /// In zh, this message translates to:
  /// **'{days} 个活跃日 · {count} 次专注'**
  String archiveActiveDaysSessions(int days, int count);

  /// No description provided for @archiveMinuteUnit.
  ///
  /// In zh, this message translates to:
  /// **' 分钟'**
  String get archiveMinuteUnit;

  /// No description provided for @archiveHourUnit.
  ///
  /// In zh, this message translates to:
  /// **' 小时'**
  String get archiveHourUnit;

  /// No description provided for @archiveKmUnit.
  ///
  /// In zh, this message translates to:
  /// **' 公里'**
  String get archiveKmUnit;

  /// No description provided for @archiveSessionCountUnit.
  ///
  /// In zh, this message translates to:
  /// **' 次'**
  String get archiveSessionCountUnit;

  /// No description provided for @archiveSessionCount.
  ///
  /// In zh, this message translates to:
  /// **'专注次数'**
  String get archiveSessionCount;

  /// No description provided for @archiveDailyAverage.
  ///
  /// In zh, this message translates to:
  /// **'活跃日均'**
  String get archiveDailyAverage;

  /// No description provided for @archiveDistance.
  ///
  /// In zh, this message translates to:
  /// **'行进里程'**
  String get archiveDistance;

  /// No description provided for @archiveOverviewCaption.
  ///
  /// In zh, this message translates to:
  /// **'专注投入与行进产出'**
  String get archiveOverviewCaption;

  /// No description provided for @archiveViewRecords.
  ///
  /// In zh, this message translates to:
  /// **'查看记录'**
  String get archiveViewRecords;

  /// No description provided for @archiveNoPreviousComparison.
  ///
  /// In zh, this message translates to:
  /// **'暂无上期对比'**
  String get archiveNoPreviousComparison;

  /// No description provided for @archivePuritySemantics.
  ///
  /// In zh, this message translates to:
  /// **'零分心纯净率 {value}'**
  String archivePuritySemantics(String value);

  /// No description provided for @archiveNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get archiveNoData;

  /// No description provided for @archiveZeroDistraction.
  ///
  /// In zh, this message translates to:
  /// **'零分心'**
  String get archiveZeroDistraction;

  /// No description provided for @archiveHeatmapTitle.
  ///
  /// In zh, this message translates to:
  /// **'坚持日历'**
  String get archiveHeatmapTitle;

  /// No description provided for @archiveHeatmapSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'近 16 周 · 每格代表一天'**
  String get archiveHeatmapSubtitle;

  /// No description provided for @archiveWeekdayMondayShort.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get archiveWeekdayMondayShort;

  /// No description provided for @archiveWeekdayTuesdayShort.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get archiveWeekdayTuesdayShort;

  /// No description provided for @archiveWeekdayWednesdayShort.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get archiveWeekdayWednesdayShort;

  /// No description provided for @archiveWeekdayThursdayShort.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get archiveWeekdayThursdayShort;

  /// No description provided for @archiveWeekdayFridayShort.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get archiveWeekdayFridayShort;

  /// No description provided for @archiveWeekdaySaturdayShort.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get archiveWeekdaySaturdayShort;

  /// No description provided for @archiveWeekdaySundayShort.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get archiveWeekdaySundayShort;

  /// No description provided for @archiveLess.
  ///
  /// In zh, this message translates to:
  /// **'少'**
  String get archiveLess;

  /// No description provided for @archiveMore.
  ///
  /// In zh, this message translates to:
  /// **'多'**
  String get archiveMore;

  /// No description provided for @archiveHeatCellTagSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date} 专注 {minutes} 分钟，主要标签「{tag}」'**
  String archiveHeatCellTagSemantics(String date, int minutes, String tag);

  /// No description provided for @archiveHeatCellSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date} 专注 {minutes} 分钟'**
  String archiveHeatCellSemantics(String date, int minutes);

  /// No description provided for @archiveHoursTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注时段'**
  String get archiveHoursTitle;

  /// No description provided for @archiveHoursSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'一天中的专注分布'**
  String get archiveHoursSubtitle;

  /// No description provided for @archiveHourLabel.
  ///
  /// In zh, this message translates to:
  /// **'{hour}时'**
  String archiveHourLabel(int hour);

  /// No description provided for @archivePeakWindow.
  ///
  /// In zh, this message translates to:
  /// **'高效窗口 '**
  String get archivePeakWindow;

  /// No description provided for @archivePeakHint.
  ///
  /// In zh, this message translates to:
  /// **'完成首次专注后生成时段建议'**
  String get archivePeakHint;

  /// No description provided for @archiveHourlyPeakEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无足够记录'**
  String get archiveHourlyPeakEmpty;

  /// No description provided for @archiveTrendSelectHint.
  ///
  /// In zh, this message translates to:
  /// **'轻触柱条查看时段明细'**
  String get archiveTrendSelectHint;

  /// No description provided for @archiveTrendDetail.
  ///
  /// In zh, this message translates to:
  /// **'{label} · {minutes} 分钟 · {count} 次'**
  String archiveTrendDetail(String label, int minutes, int count);

  /// No description provided for @archiveTrendTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注趋势'**
  String get archiveTrendTitle;

  /// No description provided for @archiveTrendSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{range} · 单位：分钟'**
  String archiveTrendSubtitle(String range);

  /// No description provided for @archiveTrendBarSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{label} {minutes} 分钟'**
  String archiveTrendBarSemantics(String label, int minutes);

  /// No description provided for @archiveTrendWeek.
  ///
  /// In zh, this message translates to:
  /// **'第 {week} 周'**
  String archiveTrendWeek(int week);

  /// No description provided for @archiveMonthShort.
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String archiveMonthShort(DateTime date);

  /// No description provided for @archiveDateMedium.
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String archiveDateMedium(DateTime date);

  /// No description provided for @archiveYearLabel.
  ///
  /// In zh, this message translates to:
  /// **'{year}年'**
  String archiveYearLabel(int year);

  /// No description provided for @archiveTagTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注标签'**
  String get archiveTagTitle;

  /// No description provided for @archiveTagStudy.
  ///
  /// In zh, this message translates to:
  /// **'学业备考'**
  String get archiveTagStudy;

  /// No description provided for @archiveTagRead.
  ///
  /// In zh, this message translates to:
  /// **'阅读研习'**
  String get archiveTagRead;

  /// No description provided for @archiveTagWrite.
  ///
  /// In zh, this message translates to:
  /// **'写作创作'**
  String get archiveTagWrite;

  /// No description provided for @archiveTagSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'时间投入占比'**
  String get archiveTagSubtitle;

  /// No description provided for @archiveTagEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前范围暂无标签记录'**
  String get archiveTagEmpty;

  /// No description provided for @archiveTagMinutesPercent.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟 · {pct}%'**
  String archiveTagMinutesPercent(int minutes, int pct);

  /// No description provided for @archiveCloseRecords.
  ///
  /// In zh, this message translates to:
  /// **'关闭记录'**
  String get archiveCloseRecords;

  /// No description provided for @archiveRecordsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个时段还没有专注记录。'**
  String get archiveRecordsEmpty;

  /// No description provided for @archiveRecordDateDistractions.
  ///
  /// In zh, this message translates to:
  /// **'{date} · 分心 {count} 次'**
  String archiveRecordDateDistractions(String date, int count);

  /// No description provided for @archiveReportSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'旅程报告'**
  String get archiveReportSubtitle;

  /// No description provided for @archiveReplayProgress.
  ///
  /// In zh, this message translates to:
  /// **'回放进度：{progress} / {total} km'**
  String archiveReplayProgress(String progress, String total);

  /// No description provided for @archiveReplaying.
  ///
  /// In zh, this message translates to:
  /// **'重播中'**
  String get archiveReplaying;

  /// No description provided for @archiveReplay.
  ///
  /// In zh, this message translates to:
  /// **'回放轨迹'**
  String get archiveReplay;

  /// No description provided for @archiveReplaySemantics.
  ///
  /// In zh, this message translates to:
  /// **'回放进度'**
  String get archiveReplaySemantics;

  /// No description provided for @archiveTotalInvestment.
  ///
  /// In zh, this message translates to:
  /// **'总投入'**
  String get archiveTotalInvestment;

  /// No description provided for @archiveDistractionCount.
  ///
  /// In zh, this message translates to:
  /// **'分心次数'**
  String get archiveDistractionCount;

  /// No description provided for @archiveAbandonCount.
  ///
  /// In zh, this message translates to:
  /// **'放弃断点'**
  String get archiveAbandonCount;

  /// No description provided for @archiveCountTimes.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String archiveCountTimes(int count);

  /// No description provided for @archiveSessionSegments.
  ///
  /// In zh, this message translates to:
  /// **'专注分段记录'**
  String get archiveSessionSegments;

  /// No description provided for @archiveNoSegments.
  ///
  /// In zh, this message translates to:
  /// **'暂无分段明细'**
  String get archiveNoSegments;

  /// No description provided for @archiveReportMissing.
  ///
  /// In zh, this message translates to:
  /// **'报告已不存在'**
  String get archiveReportMissing;

  /// No description provided for @archiveSessionDetail.
  ///
  /// In zh, this message translates to:
  /// **'有效 {minutes} 分钟 · 分心 {distractions} 次'**
  String archiveSessionDetail(int minutes, int distractions);

  /// No description provided for @collectionEncounterBookTitle.
  ///
  /// In zh, this message translates to:
  /// **'奇遇明信片册 ({owned}/{total})'**
  String collectionEncounterBookTitle(int owned, int total);

  /// No description provided for @collectionEncounterBookSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'基地 · 明信片架'**
  String get collectionEncounterBookSubtitle;

  /// No description provided for @collectionSavePostcardPng.
  ///
  /// In zh, this message translates to:
  /// **'保存明信片 PNG'**
  String get collectionSavePostcardPng;

  /// No description provided for @collectionPostcardFilter.
  ///
  /// In zh, this message translates to:
  /// **'明信片筛选'**
  String get collectionPostcardFilter;

  /// No description provided for @collectionFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get collectionFilterAll;

  /// No description provided for @collectionFilterWildlife.
  ///
  /// In zh, this message translates to:
  /// **'野生物'**
  String get collectionFilterWildlife;

  /// No description provided for @collectionFilterVista.
  ///
  /// In zh, this message translates to:
  /// **'风景'**
  String get collectionFilterVista;

  /// No description provided for @collectionFilterUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get collectionFilterUnlocked;

  /// No description provided for @collectionNoUnlockedPostcards.
  ///
  /// In zh, this message translates to:
  /// **'暂无已解锁的明信片'**
  String get collectionNoUnlockedPostcards;

  /// No description provided for @collectionEncounterEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'每次专注抵达路线沿途里程碑时，将自动收录野生物与山野风景明信片。'**
  String get collectionEncounterEmptyHint;

  /// No description provided for @collectionBackToPostcards.
  ///
  /// In zh, this message translates to:
  /// **'← 返回明信片架'**
  String get collectionBackToPostcards;

  /// No description provided for @collectionFallbackRoute.
  ///
  /// In zh, this message translates to:
  /// **'山野路线'**
  String get collectionFallbackRoute;

  /// No description provided for @collectionViewRoute.
  ///
  /// In zh, this message translates to:
  /// **'查看对应路线：{route} →'**
  String collectionViewRoute(String route);

  /// No description provided for @collectionPostcardSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存明信片到相册'**
  String get collectionPostcardSaved;

  /// No description provided for @collectionGalleryPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得相册保存权限'**
  String get collectionGalleryPermissionDenied;

  /// No description provided for @collectionSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String collectionSaveFailed(String error);

  /// No description provided for @collectionShareFailed.
  ///
  /// In zh, this message translates to:
  /// **'分享失败：{error}'**
  String collectionShareFailed(String error);

  /// No description provided for @collectionEncounterNotMetWildlife.
  ///
  /// In zh, this message translates to:
  /// **'未邂逅生灵'**
  String get collectionEncounterNotMetWildlife;

  /// No description provided for @collectionEncounterNotMetVista.
  ///
  /// In zh, this message translates to:
  /// **'未邂逅胜景'**
  String get collectionEncounterNotMetVista;

  /// No description provided for @collectionEncounterUnlockHint.
  ///
  /// In zh, this message translates to:
  /// **'抵达「{route} · {milestone}」解锁'**
  String collectionEncounterUnlockHint(String route, String milestone);

  /// No description provided for @collectionFallbackTrail.
  ///
  /// In zh, this message translates to:
  /// **'山路'**
  String get collectionFallbackTrail;

  /// No description provided for @collectionSouvenirBookTitle.
  ///
  /// In zh, this message translates to:
  /// **'纪念品收藏册 ({owned}/{total})'**
  String collectionSouvenirBookTitle(int owned, int total);

  /// No description provided for @collectionSouvenirBookSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'基地 · 陈列柜'**
  String get collectionSouvenirBookSubtitle;

  /// No description provided for @collectionBackToSouvenirs.
  ///
  /// In zh, this message translates to:
  /// **'← 返回全部纪念品'**
  String get collectionBackToSouvenirs;

  /// No description provided for @collectionViewRouteNoArrow.
  ///
  /// In zh, this message translates to:
  /// **'查看对应路线：{route}'**
  String collectionViewRouteNoArrow(String route);

  /// No description provided for @collectionSouvenirLocked.
  ///
  /// In zh, this message translates to:
  /// **'未获得纪念品'**
  String get collectionSouvenirLocked;

  /// No description provided for @collectionSouvenirUnlockHint.
  ///
  /// In zh, this message translates to:
  /// **'走完「{route}」解锁'**
  String collectionSouvenirUnlockHint(String route);

  /// No description provided for @collectionAchievementTitle.
  ///
  /// In zh, this message translates to:
  /// **'成就图鉴'**
  String get collectionAchievementTitle;

  /// No description provided for @collectionAchievementSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'壁炉微光 · 历程印记'**
  String get collectionAchievementSubtitle;

  /// No description provided for @collectionAchievementProgressSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{title}进度 {current}/{target}'**
  String collectionAchievementProgressSemantics(
    String title,
    int current,
    int target,
  );

  /// No description provided for @collectionPostcardWildlife.
  ///
  /// In zh, this message translates to:
  /// **'沿途野生物'**
  String get collectionPostcardWildlife;

  /// No description provided for @collectionPostcardVista.
  ///
  /// In zh, this message translates to:
  /// **'山野风光'**
  String get collectionPostcardVista;

  /// No description provided for @collectionNewlyCollected.
  ///
  /// In zh, this message translates to:
  /// **'本次新收录'**
  String get collectionNewlyCollected;

  /// No description provided for @collectionObtainedDate.
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String collectionObtainedDate(DateTime date);

  /// No description provided for @storeTitle.
  ///
  /// In zh, this message translates to:
  /// **'山野商店'**
  String get storeTitle;

  /// No description provided for @storeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'路线与会员权益'**
  String get storeSubtitle;

  /// No description provided for @storeRestorePurchases.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买'**
  String get storeRestorePurchases;

  /// No description provided for @storePremiumRoutes.
  ///
  /// In zh, this message translates to:
  /// **'精品路线买断'**
  String get storePremiumRoutes;

  /// No description provided for @storeFreeRoutes.
  ///
  /// In zh, this message translates to:
  /// **'免费开放路线 ({count} 条)'**
  String storeFreeRoutes(int count);

  /// No description provided for @storeRouteDistanceFree.
  ///
  /// In zh, this message translates to:
  /// **'{distance} km · 免费'**
  String storeRouteDistanceFree(String distance);

  /// No description provided for @storeRouteUnlockedToast.
  ///
  /// In zh, this message translates to:
  /// **'已解锁「{route}」'**
  String storeRouteUnlockedToast(String route);

  /// No description provided for @storeProActivatedToast.
  ///
  /// In zh, this message translates to:
  /// **'已开启 FocusTrail Pro（Demo 演示权限已激活）'**
  String get storeProActivatedToast;

  /// No description provided for @storeRestoreToast.
  ///
  /// In zh, this message translates to:
  /// **'已恢复本地与商店权益（共 {count} 条已解锁路线）'**
  String storeRestoreToast(int count);

  /// No description provided for @storeProPassTitle.
  ///
  /// In zh, this message translates to:
  /// **'全境山野通行证'**
  String get storeProPassTitle;

  /// No description provided for @storeProBenefitRoutes.
  ///
  /// In zh, this message translates to:
  /// **'· 解锁全部精品与 Pro 专属路线'**
  String get storeProBenefitRoutes;

  /// No description provided for @storeProBenefitJourneys.
  ///
  /// In zh, this message translates to:
  /// **'· 无限搁置同时行进的旅程数（免费版上限 3 条）'**
  String get storeProBenefitJourneys;

  /// No description provided for @storeProBenefitReports.
  ///
  /// In zh, this message translates to:
  /// **'· 完整旅程分段报告与高清分享海报'**
  String get storeProBenefitReports;

  /// No description provided for @storeAnnualPrice.
  ///
  /// In zh, this message translates to:
  /// **'年付 · 首年 ¥45'**
  String get storeAnnualPrice;

  /// No description provided for @storeAnnualRenewal.
  ///
  /// In zh, this message translates to:
  /// **'次年起 ¥68/年'**
  String get storeAnnualRenewal;

  /// No description provided for @storeMonthlyPrice.
  ///
  /// In zh, this message translates to:
  /// **'月付 · ¥18/月'**
  String get storeMonthlyPrice;

  /// No description provided for @storeCancelAnytime.
  ///
  /// In zh, this message translates to:
  /// **'随时可取消'**
  String get storeCancelAnytime;

  /// No description provided for @storeProActive.
  ///
  /// In zh, this message translates to:
  /// **'已激活 Pro 全境通行证 ✓'**
  String get storeProActive;

  /// No description provided for @storeStartTrial.
  ///
  /// In zh, this message translates to:
  /// **'免费试用 7 天并开通（Demo 演示）'**
  String get storeStartTrial;

  /// No description provided for @storeTrialDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'7 天免费试用，到期前 24 小时可随时取消，不产生自动扣费（Demo 本地模拟）'**
  String get storeTrialDisclaimer;

  /// No description provided for @storeUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get storeUnlocked;

  /// No description provided for @storePriceTbd.
  ///
  /// In zh, this message translates to:
  /// **'价格待定'**
  String get storePriceTbd;

  /// No description provided for @storeProOnly.
  ///
  /// In zh, this message translates to:
  /// **'Pro 专属'**
  String get storeProOnly;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsHeaderKicker.
  ///
  /// In zh, this message translates to:
  /// **'偏好与账户'**
  String get settingsHeaderKicker;

  /// No description provided for @settingsLocalFirst.
  ///
  /// In zh, this message translates to:
  /// **'本地优先'**
  String get settingsLocalFirst;

  /// No description provided for @settingsAccountDemoConnected.
  ///
  /// In zh, this message translates to:
  /// **'演示账号已连接 · 上次同步 {time}'**
  String settingsAccountDemoConnected(String time);

  /// No description provided for @settingsAccountJustNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get settingsAccountJustNow;

  /// No description provided for @settingsAccountLocalOnly.
  ///
  /// In zh, this message translates to:
  /// **'本地模式 · 数据仅保存在此设备'**
  String get settingsAccountLocalOnly;

  /// No description provided for @settingsSectionFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get settingsSectionFocus;

  /// No description provided for @settingsSectionSchedule.
  ///
  /// In zh, this message translates to:
  /// **'课表与提醒'**
  String get settingsSectionSchedule;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观与体验'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionData.
  ///
  /// In zh, this message translates to:
  /// **'数据与支持'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionDanger.
  ///
  /// In zh, this message translates to:
  /// **'危险操作'**
  String get settingsSectionDanger;

  /// No description provided for @settingsDailyGoalTitle.
  ///
  /// In zh, this message translates to:
  /// **'每日专注目标'**
  String get settingsDailyGoalTitle;

  /// No description provided for @settingsDailyGoalSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'按自己的节奏积累'**
  String get settingsDailyGoalSubtitle;

  /// No description provided for @settingsDailyGoalValue.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分'**
  String settingsDailyGoalValue(int minutes);

  /// No description provided for @settingsGraceTitle.
  ///
  /// In zh, this message translates to:
  /// **'切出宽限期'**
  String get settingsGraceTitle;

  /// No description provided for @settingsGraceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'超过等待时间后记为一次分心'**
  String get settingsGraceSubtitle;

  /// No description provided for @settingsGraceSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒'**
  String settingsGraceSeconds(int seconds);

  /// No description provided for @settingsGraceOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get settingsGraceOff;

  /// No description provided for @settingsDistractionTitle.
  ///
  /// In zh, this message translates to:
  /// **'分心监测'**
  String get settingsDistractionTitle;

  /// No description provided for @settingsDistractionSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'切出应用时温和提醒并记录'**
  String get settingsDistractionSubtitle;

  /// No description provided for @settingsScreenOnTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注时屏幕常亮'**
  String get settingsScreenOnTitle;

  /// No description provided for @settingsScreenOnSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'避免计时过程中自动息屏'**
  String get settingsScreenOnSubtitle;

  /// No description provided for @settingsReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'课表提醒'**
  String get settingsReminderTitle;

  /// No description provided for @settingsReminderPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得通知权限，提醒无法送达。请到系统设置中允许通知。'**
  String get settingsReminderPermissionDenied;

  /// No description provided for @settingsReminderSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'到点轻提醒；专注中 / 当天已出发不打扰'**
  String get settingsReminderSubtitle;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择更适合当前环境的显示方式'**
  String get settingsThemeSubtitle;

  /// No description provided for @settingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色素纸'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色山夜'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSelectedLight.
  ///
  /// In zh, this message translates to:
  /// **'已选择浅色素纸主题'**
  String get settingsThemeSelectedLight;

  /// No description provided for @settingsThemeSelectedDark.
  ///
  /// In zh, this message translates to:
  /// **'已选择深色山夜主题'**
  String get settingsThemeSelectedDark;

  /// No description provided for @settingsMapTitle.
  ///
  /// In zh, this message translates to:
  /// **'地图底图'**
  String get settingsMapTitle;

  /// No description provided for @settingsMapSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'OpenFreeMap Liberty 标准路网'**
  String get settingsMapSubtitle;

  /// No description provided for @settingsMapFollowTheme.
  ///
  /// In zh, this message translates to:
  /// **'随主题'**
  String get settingsMapFollowTheme;

  /// No description provided for @settingsAnimationTitle.
  ///
  /// In zh, this message translates to:
  /// **'基地微动画'**
  String get settingsAnimationTitle;

  /// No description provided for @settingsAnimationSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'关闭后可减少动态效果与耗电'**
  String get settingsAnimationSubtitle;

  /// No description provided for @settingsExportTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出设置与记录'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'生成 JSON 文件，保留专注与旅程数据'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsExportBusy.
  ///
  /// In zh, this message translates to:
  /// **'导出中'**
  String get settingsExportBusy;

  /// No description provided for @settingsExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get settingsExportAction;

  /// No description provided for @settingsExportDone.
  ///
  /// In zh, this message translates to:
  /// **'已导出专注与旅程数据 (JSON)'**
  String get settingsExportDone;

  /// No description provided for @settingsExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败：{error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsRestoreTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买'**
  String get settingsRestoreTitle;

  /// No description provided for @settingsRestoreSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'重新验证已解锁的路线权益'**
  String get settingsRestoreSubtitle;

  /// No description provided for @settingsRestoreBusy.
  ///
  /// In zh, this message translates to:
  /// **'验证中'**
  String get settingsRestoreBusy;

  /// No description provided for @settingsRestoreAction.
  ///
  /// In zh, this message translates to:
  /// **'同步'**
  String get settingsRestoreAction;

  /// No description provided for @settingsRestoreDone.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{已验证 {count} 条已解锁路线权益}}'**
  String settingsRestoreDone(int count);

  /// No description provided for @settingsRestoreFailed.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买失败：{error}'**
  String settingsRestoreFailed(String error);

  /// No description provided for @settingsReplayTitle.
  ///
  /// In zh, this message translates to:
  /// **'重看首次引导'**
  String get settingsReplayTitle;

  /// No description provided for @settingsReplaySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'重新了解专注与旅程的基本用法'**
  String get settingsReplaySubtitle;

  /// No description provided for @settingsViewAction.
  ///
  /// In zh, this message translates to:
  /// **'查看'**
  String get settingsViewAction;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于与隐私'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'查看数据存储与隐私说明'**
  String get settingsPrivacySubtitle;

  /// No description provided for @settingsPrivacyAction.
  ///
  /// In zh, this message translates to:
  /// **'了解'**
  String get settingsPrivacyAction;

  /// No description provided for @settingsPrivacyToast.
  ///
  /// In zh, this message translates to:
  /// **'不采集位置信息，数据默认仅存本设备；连接云同步后演示数据才标记为已同步'**
  String get settingsPrivacyToast;

  /// No description provided for @settingsResetDemoTitle.
  ///
  /// In zh, this message translates to:
  /// **'重置 Demo 数据'**
  String get settingsResetDemoTitle;

  /// No description provided for @settingsResetDemoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复初始示例状态，当前改动将被覆盖'**
  String get settingsResetDemoSubtitle;

  /// No description provided for @settingsResetDemoMessage.
  ///
  /// In zh, this message translates to:
  /// **'确认重置为初始示例状态？当前所有改动将被覆盖。'**
  String get settingsResetDemoMessage;

  /// No description provided for @settingsResetDemoDone.
  ///
  /// In zh, this message translates to:
  /// **'已重置为初始 Demo 数据'**
  String get settingsResetDemoDone;

  /// No description provided for @settingsClearAllTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空全部数据'**
  String get settingsClearAllTitle;

  /// No description provided for @settingsClearAllSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'删除旅程、日记、照片与专注记录'**
  String get settingsClearAllSubtitle;

  /// No description provided for @settingsClearAllMessage.
  ///
  /// In zh, this message translates to:
  /// **'确认清空全部旅程、日记与照片？'**
  String get settingsClearAllMessage;

  /// No description provided for @settingsClearAllConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get settingsClearAllConfirm;

  /// No description provided for @settingsClearAllDone.
  ///
  /// In zh, this message translates to:
  /// **'已清空全部数据'**
  String get settingsClearAllDone;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出演示账号'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutMessage.
  ///
  /// In zh, this message translates to:
  /// **'退出后将停止云同步演示，本地数据不受影响。'**
  String get settingsSignOutMessage;

  /// No description provided for @settingsSignOutConfirm.
  ///
  /// In zh, this message translates to:
  /// **'退出'**
  String get settingsSignOutConfirm;

  /// No description provided for @settingsSignOutDone.
  ///
  /// In zh, this message translates to:
  /// **'已退出演示账号'**
  String get settingsSignOutDone;

  /// No description provided for @settingsSyncConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接演示云同步'**
  String get settingsSyncConnected;

  /// No description provided for @settingsSyncConnect.
  ///
  /// In zh, this message translates to:
  /// **'连接同步'**
  String get settingsSyncConnect;

  /// No description provided for @settingsSyncDisconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开同步'**
  String get settingsSyncDisconnect;

  /// No description provided for @settingsDecrease.
  ///
  /// In zh, this message translates to:
  /// **'减少'**
  String get settingsDecrease;

  /// No description provided for @settingsIncrease.
  ///
  /// In zh, this message translates to:
  /// **'增加'**
  String get settingsIncrease;

  /// No description provided for @settingsFooterTagline.
  ///
  /// In zh, this message translates to:
  /// **'纯净无社交 · 隐私零位置采集'**
  String get settingsFooterTagline;

  /// No description provided for @onboardingSlide1Kicker.
  ///
  /// In zh, this message translates to:
  /// **'FOCUSTRAIL · 专注徒步'**
  String get onboardingSlide1Kicker;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In zh, this message translates to:
  /// **'让每一次专注\n都走在真实的路上'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In zh, this message translates to:
  /// **'选择一条真实世界徒步路线。开始专注，屏幕上的旅者便沿 1:1 地图轨迹一步步向前行进。'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Kicker.
  ///
  /// In zh, this message translates to:
  /// **'1 分钟 = 100 米'**
  String get onboardingSlide2Kicker;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In zh, this message translates to:
  /// **'温和的断点保留\n不设焦虑惩罚'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In zh, this message translates to:
  /// **'短暂切出 20 秒内无惩罚；中途放弃也会保留已走断点。随时停下扎营，下次从原地继续出发。'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Kicker.
  ///
  /// In zh, this message translates to:
  /// **'零门槛 · 本地优先'**
  String get onboardingSlide3Kicker;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In zh, this message translates to:
  /// **'无需注册与定位\n把山野收进你的基地'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In zh, this message translates to:
  /// **'走完路线解锁专属纪念品，陈列在 2.5D 室内基地。专注结束提醒仅作本地提示，不采集任何位置隐私。'**
  String get onboardingSlide3Body;

  /// No description provided for @onboardingInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'初始化失败，请重试（{error}）'**
  String onboardingInitFailed(String error);

  /// No description provided for @onboardingStart.
  ///
  /// In zh, this message translates to:
  /// **'踏上旅程'**
  String get onboardingStart;

  /// No description provided for @onboardingContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get onboardingContinue;

  /// No description provided for @onboardingSkipSemantics.
  ///
  /// In zh, this message translates to:
  /// **'跳过引导'**
  String get onboardingSkipSemantics;

  /// No description provided for @onboardingSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get onboardingSkip;

  /// No description provided for @onboardingRuleTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注换算'**
  String get onboardingRuleTitle;

  /// No description provided for @onboardingRuleTier.
  ///
  /// In zh, this message translates to:
  /// **'标准档位'**
  String get onboardingRuleTier;

  /// No description provided for @onboardingRuleHint.
  ///
  /// In zh, this message translates to:
  /// **'宽限期 20 秒内切出不计分心 · 断点坐标自动保存'**
  String get onboardingRuleHint;

  /// No description provided for @onboardingNoLocationTitle.
  ///
  /// In zh, this message translates to:
  /// **'无需定位权限'**
  String get onboardingNoLocationTitle;

  /// No description provided for @onboardingNoLocationBody.
  ///
  /// In zh, this message translates to:
  /// **'纯专注时长驱动 · 零位置采集'**
  String get onboardingNoLocationBody;

  /// No description provided for @onboardingNotifySemantics.
  ///
  /// In zh, this message translates to:
  /// **'开启专注结束通知'**
  String get onboardingNotifySemantics;

  /// No description provided for @onboardingNotifyEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已开启专注结束提醒'**
  String get onboardingNotifyEnabled;

  /// No description provided for @onboardingNotifyAction.
  ///
  /// In zh, this message translates to:
  /// **'开启专注结束通知（可选）'**
  String get onboardingNotifyAction;

  /// No description provided for @onboardingNotifyDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得通知权限，可稍后在系统设置中开启'**
  String get onboardingNotifyDenied;

  /// No description provided for @onboardingInitFailedRetry.
  ///
  /// In zh, this message translates to:
  /// **'初始化失败，请重试'**
  String get onboardingInitFailedRetry;

  /// No description provided for @settingsReplayConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'重看首次引导？'**
  String get settingsReplayConfirmTitle;

  /// No description provided for @settingsReplayConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将回到引导页重新走一遍流程，已有数据不受影响。'**
  String get settingsReplayConfirmMessage;

  /// No description provided for @onboardingNotifyGrant.
  ///
  /// In zh, this message translates to:
  /// **'授权'**
  String get onboardingNotifyGrant;

  /// No description provided for @onboardingPageSemantics.
  ///
  /// In zh, this message translates to:
  /// **'第 {page} 页'**
  String onboardingPageSemantics(int page);

  /// No description provided for @onboardingPreparing.
  ///
  /// In zh, this message translates to:
  /// **'正在准备…'**
  String get onboardingPreparing;

  /// No description provided for @commonSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get commonSaveFailed;

  /// No description provided for @commonDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败，请重试'**
  String get commonDeleteFailed;

  /// No description provided for @cabinDeleteJournalTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这篇随记？'**
  String get cabinDeleteJournalTitle;

  /// No description provided for @cabinDeleteJournalMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get cabinDeleteJournalMessage;

  /// No description provided for @cabinDeletePhotoTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这张照片？'**
  String get cabinDeletePhotoTitle;

  /// No description provided for @cabinDeletePhotoMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get cabinDeletePhotoMessage;

  /// No description provided for @commonSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get commonDelete;

  /// No description provided for @scheduleWeekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get scheduleWeekdayMon;

  /// No description provided for @scheduleWeekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get scheduleWeekdayTue;

  /// No description provided for @scheduleWeekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get scheduleWeekdayWed;

  /// No description provided for @scheduleWeekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get scheduleWeekdayThu;

  /// No description provided for @scheduleWeekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get scheduleWeekdayFri;

  /// No description provided for @scheduleWeekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get scheduleWeekdaySat;

  /// No description provided for @scheduleWeekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get scheduleWeekdaySun;

  /// 日程模块的月日短格式，禁止在 ARB 里拼「x月x日」
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String scheduleDateMonthDay(DateTime date);

  /// No description provided for @scheduleHeaderDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'{range} 周{weekday}'**
  String scheduleHeaderDayTitle(String range, String weekday);

  /// No description provided for @scheduleDateRangeSameMonth.
  ///
  /// In zh, this message translates to:
  /// **'{start}–{endDay}日'**
  String scheduleDateRangeSameMonth(DateTime start, int endDay);

  /// No description provided for @scheduleDateRange.
  ///
  /// In zh, this message translates to:
  /// **'{start}–{end}'**
  String scheduleDateRange(DateTime start, DateTime end);

  /// 无障碍语义：一周日期条单格的日期与已排时长
  ///
  /// In zh, this message translates to:
  /// **'{date} {load}'**
  String scheduleWeekStripSemantics(DateTime date, String load);

  /// No description provided for @scheduleHeaderMenuSemantics.
  ///
  /// In zh, this message translates to:
  /// **'视图菜单'**
  String get scheduleHeaderMenuSemantics;

  /// No description provided for @scheduleHeaderMenuFilteredSemantics.
  ///
  /// In zh, this message translates to:
  /// **'视图菜单（已筛选）'**
  String get scheduleHeaderMenuFilteredSemantics;

  /// No description provided for @scheduleHeaderCreateSemantics.
  ///
  /// In zh, this message translates to:
  /// **'新建安排'**
  String get scheduleHeaderCreateSemantics;

  /// No description provided for @scheduleModeDay.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get scheduleModeDay;

  /// No description provided for @scheduleModeThreeDay.
  ///
  /// In zh, this message translates to:
  /// **'三日'**
  String get scheduleModeThreeDay;

  /// No description provided for @scheduleModeWeek.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get scheduleModeWeek;

  /// No description provided for @scheduleModeSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{label}视图'**
  String scheduleModeSemantics(String label);

  /// No description provided for @scheduleMenuDayView.
  ///
  /// In zh, this message translates to:
  /// **'日视图'**
  String get scheduleMenuDayView;

  /// No description provided for @scheduleMenuDaysView.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天视图'**
  String scheduleMenuDaysView(int count);

  /// No description provided for @scheduleMenuToday.
  ///
  /// In zh, this message translates to:
  /// **'回到今天'**
  String get scheduleMenuToday;

  /// No description provided for @scheduleMenuPrevious.
  ///
  /// In zh, this message translates to:
  /// **'上一周期'**
  String get scheduleMenuPrevious;

  /// No description provided for @scheduleMenuNext.
  ///
  /// In zh, this message translates to:
  /// **'下一周期'**
  String get scheduleMenuNext;

  /// No description provided for @scheduleMenuExpandAll.
  ///
  /// In zh, this message translates to:
  /// **'展开全部时段'**
  String get scheduleMenuExpandAll;

  /// No description provided for @scheduleMenuCollapseEmpty.
  ///
  /// In zh, this message translates to:
  /// **'折叠空闲时段'**
  String get scheduleMenuCollapseEmpty;

  /// No description provided for @scheduleMenuFilterActive.
  ///
  /// In zh, this message translates to:
  /// **'筛选（已启用）'**
  String get scheduleMenuFilterActive;

  /// No description provided for @scheduleMenuFilterEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get scheduleMenuFilterEnabled;

  /// No description provided for @scheduleMenuFullscreen.
  ///
  /// In zh, this message translates to:
  /// **'全屏查看'**
  String get scheduleMenuFullscreen;

  /// No description provided for @scheduleGridTimeAxis.
  ///
  /// In zh, this message translates to:
  /// **'时段'**
  String get scheduleGridTimeAxis;

  /// No description provided for @scheduleGridCreate.
  ///
  /// In zh, this message translates to:
  /// **'新建'**
  String get scheduleGridCreate;

  /// No description provided for @scheduleGridNow.
  ///
  /// In zh, this message translates to:
  /// **'现在 · {time}'**
  String scheduleGridNow(String time);

  /// No description provided for @scheduleGridIdleHours.
  ///
  /// In zh, this message translates to:
  /// **'空闲 {hours} 小时'**
  String scheduleGridIdleHours(int hours);

  /// No description provided for @scheduleGridExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开'**
  String get scheduleGridExpand;

  /// No description provided for @scheduleGridFreeSlot.
  ///
  /// In zh, this message translates to:
  /// **'{range} · 空着 {duration}'**
  String scheduleGridFreeSlot(String range, String duration);

  /// No description provided for @scheduleGridFlexibleCount.
  ///
  /// In zh, this message translates to:
  /// **'弹性 {count}'**
  String scheduleGridFlexibleCount(int count);

  /// No description provided for @scheduleGridCreateHere.
  ///
  /// In zh, this message translates to:
  /// **'在这里排一件事'**
  String get scheduleGridCreateHere;

  /// No description provided for @scheduleNowSummaryMultiRemain.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天已排 {total} · 今天剩 {remain} 分钟'**
  String scheduleNowSummaryMultiRemain(int days, String total, int remain);

  /// No description provided for @scheduleNowSummaryMulti.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天已排 {total}'**
  String scheduleNowSummaryMulti(int days, String total);

  /// No description provided for @scheduleNowSummaryOngoing.
  ///
  /// In zh, this message translates to:
  /// **'{title} · 剩 {remain} 分钟'**
  String scheduleNowSummaryOngoing(String title, int remain);

  /// No description provided for @scheduleNowSummaryNext.
  ///
  /// In zh, this message translates to:
  /// **'下一件 {time} {title}'**
  String scheduleNowSummaryNext(String time, String title);

  /// No description provided for @scheduleNowDayDone.
  ///
  /// In zh, this message translates to:
  /// **'当天已过完'**
  String get scheduleNowDayDone;

  /// No description provided for @scheduleNowNoRemainingToday.
  ///
  /// In zh, this message translates to:
  /// **'今天没有剩余安排'**
  String get scheduleNowNoRemainingToday;

  /// No description provided for @scheduleNowNoTimed.
  ///
  /// In zh, this message translates to:
  /// **'当天没有定时安排'**
  String get scheduleNowNoTimed;

  /// No description provided for @scheduleNowStartFocusSemantics.
  ///
  /// In zh, this message translates to:
  /// **'开始专注'**
  String get scheduleNowStartFocusSemantics;

  /// No description provided for @scheduleNowFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get scheduleNowFocus;

  /// 值末尾的空格用于 RichText 与数值拼接，翻译时保留分隔
  ///
  /// In zh, this message translates to:
  /// **'已过 '**
  String get scheduleNowLegendElapsed;

  /// 值两端空格用于 RichText 拼接，翻译时保留分隔
  ///
  /// In zh, this message translates to:
  /// **' · 接下来已排 '**
  String get scheduleNowLegendPlannedThen;

  /// 值末尾的空格用于 RichText 与数值拼接，翻译时保留分隔
  ///
  /// In zh, this message translates to:
  /// **'已排 '**
  String get scheduleNowLegendPlanned;

  /// 值末尾的空格用于 RichText 与数值拼接，翻译时保留分隔
  ///
  /// In zh, this message translates to:
  /// **'自由 '**
  String get scheduleNowLegendFree;

  /// 值开头的空格用于与时间标签拼接
  ///
  /// In zh, this message translates to:
  /// **' 已完成'**
  String get scheduleBlockCompletedSuffix;

  /// No description provided for @scheduleBlockRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩 {minutes}m'**
  String scheduleBlockRemaining(int minutes);

  /// No description provided for @scheduleOvernightTime.
  ///
  /// In zh, this message translates to:
  /// **'次日 {time}'**
  String scheduleOvernightTime(String time);

  /// No description provided for @scheduleFlexibleLabel.
  ///
  /// In zh, this message translates to:
  /// **'弹性'**
  String get scheduleFlexibleLabel;

  /// No description provided for @scheduleFlexibleTitle.
  ///
  /// In zh, this message translates to:
  /// **'弹性待办'**
  String get scheduleFlexibleTitle;

  /// No description provided for @scheduleFlexibleSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{date} {weekday} · 弹性待办'**
  String scheduleFlexibleSubtitle(DateTime date, String weekday);

  /// No description provided for @scheduleFlexibleProgress.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {done} / {total} 项 · 可一键排入当日空档'**
  String scheduleFlexibleProgress(int done, int total);

  /// No description provided for @scheduleFlexibleEmpty.
  ///
  /// In zh, this message translates to:
  /// **'今天没有弹性待办'**
  String get scheduleFlexibleEmpty;

  /// No description provided for @scheduleFlexibleAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增弹性任务'**
  String get scheduleFlexibleAdd;

  /// No description provided for @scheduleFlexibleFallbackTag.
  ///
  /// In zh, this message translates to:
  /// **'待办'**
  String get scheduleFlexibleFallbackTag;

  /// No description provided for @scheduleFlexibleScheduleIntoGap.
  ///
  /// In zh, this message translates to:
  /// **'排入空档'**
  String get scheduleFlexibleScheduleIntoGap;

  /// No description provided for @scheduleFlexibleMoveTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'顺延明天'**
  String get scheduleFlexibleMoveTomorrow;

  /// No description provided for @scheduleOverlapTitle.
  ///
  /// In zh, this message translates to:
  /// **'同时段 {count} 项安排'**
  String scheduleOverlapTitle(int count);

  /// No description provided for @scheduleOverlapSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{date} · 会并排显示在网格里'**
  String scheduleOverlapSubtitle(DateTime date);

  /// No description provided for @scheduleOverlapAdd.
  ///
  /// In zh, this message translates to:
  /// **'同时段再添一项'**
  String get scheduleOverlapAdd;

  /// No description provided for @scheduleScopeTitle.
  ///
  /// In zh, this message translates to:
  /// **'这是一条重复安排'**
  String get scheduleScopeTitle;

  /// No description provided for @scheduleScopeQuestion.
  ///
  /// In zh, this message translates to:
  /// **'要把这次调整应用到哪些日期？'**
  String get scheduleScopeQuestion;

  /// No description provided for @scheduleScopeOnce.
  ///
  /// In zh, this message translates to:
  /// **'仅这一次'**
  String get scheduleScopeOnce;

  /// No description provided for @scheduleScopeOnceHint.
  ///
  /// In zh, this message translates to:
  /// **'只调整 {date} 的这一条，其他日期不变'**
  String scheduleScopeOnceHint(DateTime date);

  /// No description provided for @scheduleScopeThisAndFuture.
  ///
  /// In zh, this message translates to:
  /// **'这次及以后'**
  String get scheduleScopeThisAndFuture;

  /// No description provided for @scheduleScopeThisAndFutureHint.
  ///
  /// In zh, this message translates to:
  /// **'从 {date} 起拆分，之后的安排一起调整'**
  String scheduleScopeThisAndFutureHint(DateTime date);

  /// No description provided for @scheduleScopeAll.
  ///
  /// In zh, this message translates to:
  /// **'整个系列'**
  String get scheduleScopeAll;

  /// No description provided for @scheduleScopeAllHint.
  ///
  /// In zh, this message translates to:
  /// **'所有日期一起调整，单次例外会被清理'**
  String get scheduleScopeAllHint;

  /// No description provided for @scheduleApplySingle.
  ///
  /// In zh, this message translates to:
  /// **'仅本次'**
  String get scheduleApplySingle;

  /// No description provided for @scheduleApplySingleHint.
  ///
  /// In zh, this message translates to:
  /// **'只改这一天的安排，分类与备注保持不变'**
  String get scheduleApplySingleHint;

  /// No description provided for @scheduleApplyThisAndFuture.
  ///
  /// In zh, this message translates to:
  /// **'本次及以后'**
  String get scheduleApplyThisAndFuture;

  /// No description provided for @scheduleApplyThisAndFutureHint.
  ///
  /// In zh, this message translates to:
  /// **'从这天起拆分，之后的安排一起改'**
  String get scheduleApplyThisAndFutureHint;

  /// No description provided for @scheduleApplyAll.
  ///
  /// In zh, this message translates to:
  /// **'整个系列'**
  String get scheduleApplyAll;

  /// No description provided for @scheduleApplyAllHint.
  ///
  /// In zh, this message translates to:
  /// **'所有日期一起改，单次例外会被清理'**
  String get scheduleApplyAllHint;

  /// No description provided for @scheduleEditorTitleNew.
  ///
  /// In zh, this message translates to:
  /// **'新建日程'**
  String get scheduleEditorTitleNew;

  /// No description provided for @scheduleEditorTitleEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑日程'**
  String get scheduleEditorTitleEdit;

  /// No description provided for @scheduleEditorQuickFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get scheduleEditorQuickFocus;

  /// No description provided for @scheduleEditorQuickDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get scheduleEditorQuickDuplicate;

  /// No description provided for @scheduleEditorSeriesOnlyNotice.
  ///
  /// In zh, this message translates to:
  /// **'分类与备注属于整个系列，切到「整个系列」才能修改'**
  String get scheduleEditorSeriesOnlyNotice;

  /// No description provided for @scheduleEditorArrangeMode.
  ///
  /// In zh, this message translates to:
  /// **'安排方式'**
  String get scheduleEditorArrangeMode;

  /// No description provided for @scheduleEditorFixedHint.
  ///
  /// In zh, this message translates to:
  /// **'固定在时间轴上的时段'**
  String get scheduleEditorFixedHint;

  /// No description provided for @scheduleEditorFlexibleHint.
  ///
  /// In zh, this message translates to:
  /// **'归入当日弹性区 · 可一键排入空档'**
  String get scheduleEditorFlexibleHint;

  /// No description provided for @scheduleEditorArrangeFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定时段'**
  String get scheduleEditorArrangeFixed;

  /// No description provided for @scheduleEditorArrangeFlexible.
  ///
  /// In zh, this message translates to:
  /// **'弹性任务'**
  String get scheduleEditorArrangeFlexible;

  /// No description provided for @scheduleEditorDateSection.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get scheduleEditorDateSection;

  /// No description provided for @scheduleEditorTimeSection.
  ///
  /// In zh, this message translates to:
  /// **'时间与时长'**
  String get scheduleEditorTimeSection;

  /// No description provided for @scheduleEditorOverlapNotice.
  ///
  /// In zh, this message translates to:
  /// **'与 {names} 重叠，将并排展示'**
  String scheduleEditorOverlapNotice(String names);

  /// No description provided for @scheduleEditorOverlapName.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」'**
  String scheduleEditorOverlapName(String name);

  /// No description provided for @scheduleEditorOverlapCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项安排'**
  String scheduleEditorOverlapCount(int count);

  /// No description provided for @scheduleEditorNotesSection.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get scheduleEditorNotesSection;

  /// No description provided for @scheduleEditorNotesPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'补充说明（可选）'**
  String get scheduleEditorNotesPlaceholder;

  /// No description provided for @scheduleEditorResetAuto.
  ///
  /// In zh, this message translates to:
  /// **'恢复自动判定'**
  String get scheduleEditorResetAuto;

  /// No description provided for @scheduleEditorScopeSection.
  ///
  /// In zh, this message translates to:
  /// **'作用范围'**
  String get scheduleEditorScopeSection;

  /// No description provided for @scheduleEditorQuickHint.
  ///
  /// In zh, this message translates to:
  /// **'识别：{parts}'**
  String scheduleEditorQuickHint(String parts);

  /// No description provided for @scheduleEditorQuickApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get scheduleEditorQuickApply;

  /// No description provided for @scheduleEditorTitlePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'要做什么？'**
  String get scheduleEditorTitlePlaceholder;

  /// No description provided for @scheduleEditorTitleLabel.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get scheduleEditorTitleLabel;

  /// No description provided for @scheduleEditorNoTag.
  ///
  /// In zh, this message translates to:
  /// **'无标签'**
  String get scheduleEditorNoTag;

  /// No description provided for @scheduleEditorMore.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get scheduleEditorMore;

  /// No description provided for @scheduleFooterSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过本次'**
  String get scheduleFooterSkip;

  /// No description provided for @scheduleFooterRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复本次'**
  String get scheduleFooterRestore;

  /// No description provided for @scheduleDayToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get scheduleDayToday;

  /// No description provided for @scheduleDayTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'明天'**
  String get scheduleDayTomorrow;

  /// No description provided for @scheduleDayAfterTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'后天'**
  String get scheduleDayAfterTomorrow;

  /// No description provided for @scheduleRecurrenceNone.
  ///
  /// In zh, this message translates to:
  /// **'不重复'**
  String get scheduleRecurrenceNone;

  /// No description provided for @scheduleRecurrenceDaily.
  ///
  /// In zh, this message translates to:
  /// **'每天'**
  String get scheduleRecurrenceDaily;

  /// No description provided for @scheduleRecurrenceWorkdays.
  ///
  /// In zh, this message translates to:
  /// **'工作日'**
  String get scheduleRecurrenceWorkdays;

  /// No description provided for @scheduleRecurrenceWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get scheduleRecurrenceWeekly;

  /// No description provided for @scheduleRecurrenceMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get scheduleRecurrenceMonthly;

  /// No description provided for @scheduleRecurrenceLongTerm.
  ///
  /// In zh, this message translates to:
  /// **'长期有效'**
  String get scheduleRecurrenceLongTerm;

  /// No description provided for @scheduleRecurrenceEnd.
  ///
  /// In zh, this message translates to:
  /// **'结束 {month}/{day}'**
  String scheduleRecurrenceEnd(int month, int day);

  /// No description provided for @scheduleTimeEarlier15.
  ///
  /// In zh, this message translates to:
  /// **'提前 15 分钟'**
  String get scheduleTimeEarlier15;

  /// No description provided for @scheduleTimeLater15.
  ///
  /// In zh, this message translates to:
  /// **'推迟 15 分钟'**
  String get scheduleTimeLater15;

  /// No description provided for @scheduleTimeEndAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 结束'**
  String scheduleTimeEndAt(String time);

  /// No description provided for @scheduleDurationDecrease15.
  ///
  /// In zh, this message translates to:
  /// **'减少 15 分钟'**
  String get scheduleDurationDecrease15;

  /// No description provided for @scheduleDurationIncrease15.
  ///
  /// In zh, this message translates to:
  /// **'增加 15 分钟'**
  String get scheduleDurationIncrease15;

  /// No description provided for @scheduleDurationMinutesShort.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分'**
  String scheduleDurationMinutesShort(int minutes);

  /// No description provided for @scheduleDurationMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String scheduleDurationMinutes(int minutes);

  /// No description provided for @scheduleDurationHours.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小时'**
  String scheduleDurationHours(int hours);

  /// No description provided for @scheduleDurationHoursMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小时 {minutes} 分'**
  String scheduleDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @scheduleDurationZero.
  ///
  /// In zh, this message translates to:
  /// **'0 分钟'**
  String get scheduleDurationZero;

  /// No description provided for @scheduleReminderAtStart.
  ///
  /// In zh, this message translates to:
  /// **'开始时'**
  String get scheduleReminderAtStart;

  /// No description provided for @scheduleReminderBefore.
  ///
  /// In zh, this message translates to:
  /// **'提前 {minutes}'**
  String scheduleReminderBefore(int minutes);

  /// No description provided for @scheduleFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'筛选与视图工具'**
  String get scheduleFilterTitle;

  /// No description provided for @scheduleFilterSearchPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'搜索标题或备注'**
  String get scheduleFilterSearchPlaceholder;

  /// No description provided for @scheduleFilterSearchLabel.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get scheduleFilterSearchLabel;

  /// No description provided for @scheduleFilterByTag.
  ///
  /// In zh, this message translates to:
  /// **'按分类筛选'**
  String get scheduleFilterByTag;

  /// No description provided for @scheduleFilterManageTags.
  ///
  /// In zh, this message translates to:
  /// **'管理标签'**
  String get scheduleFilterManageTags;

  /// No description provided for @scheduleFilterClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get scheduleFilterClear;

  /// No description provided for @scheduleFilterDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get scheduleFilterDone;

  /// No description provided for @scheduleFilterCompletedThisPeriod.
  ///
  /// In zh, this message translates to:
  /// **'本周期完成'**
  String get scheduleFilterCompletedThisPeriod;

  /// 值末尾的空格用于与时长数值拼接
  ///
  /// In zh, this message translates to:
  /// **'已排 '**
  String get scheduleFilterScheduledPrefix;

  /// No description provided for @scheduleTagManagerTitle.
  ///
  /// In zh, this message translates to:
  /// **'标签管理'**
  String get scheduleTagManagerTitle;

  /// No description provided for @scheduleTagManagerSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'日程分类与专注标签共用一套；删除后历史记录仍保留'**
  String get scheduleTagManagerSubtitle;

  /// No description provided for @scheduleTagManagerNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get scheduleTagManagerNameLabel;

  /// No description provided for @scheduleTagManagerNamePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'标签名称'**
  String get scheduleTagManagerNamePlaceholder;

  /// No description provided for @scheduleTagManagerAddSection.
  ///
  /// In zh, this message translates to:
  /// **'新增标签'**
  String get scheduleTagManagerAddSection;

  /// No description provided for @scheduleTagManagerNewLabel.
  ///
  /// In zh, this message translates to:
  /// **'新标签'**
  String get scheduleTagManagerNewLabel;

  /// No description provided for @scheduleTagManagerNewPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'例如：晨间散步'**
  String get scheduleTagManagerNewPlaceholder;

  /// No description provided for @scheduleTagManagerAddButton.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get scheduleTagManagerAddButton;

  /// No description provided for @scheduleTagManagerConfirmDelete.
  ///
  /// In zh, this message translates to:
  /// **'确认删除'**
  String get scheduleTagManagerConfirmDelete;

  /// No description provided for @scheduleUndoAction.
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get scheduleUndoAction;

  /// No description provided for @scheduleUndoCompleted.
  ///
  /// In zh, this message translates to:
  /// **'已标记完成'**
  String get scheduleUndoCompleted;

  /// No description provided for @scheduleUndoUncompleted.
  ///
  /// In zh, this message translates to:
  /// **'已取消完成'**
  String get scheduleUndoUncompleted;

  /// No description provided for @scheduleUndoSkip.
  ///
  /// In zh, this message translates to:
  /// **'已跳过本次'**
  String get scheduleUndoSkip;

  /// No description provided for @scheduleUndoRestore.
  ///
  /// In zh, this message translates to:
  /// **'已恢复本次'**
  String get scheduleUndoRestore;

  /// No description provided for @scheduleUndoResetAuto.
  ///
  /// In zh, this message translates to:
  /// **'已恢复自动判定'**
  String get scheduleUndoResetAuto;

  /// No description provided for @scheduleUndoResized.
  ///
  /// In zh, this message translates to:
  /// **'时长改为 {minutes} 分钟'**
  String scheduleUndoResized(int minutes);

  /// No description provided for @scheduleUndoMovedToDate.
  ///
  /// In zh, this message translates to:
  /// **'已移到 {date}'**
  String scheduleUndoMovedToDate(DateTime date);

  /// No description provided for @scheduleUndoRescheduled.
  ///
  /// In zh, this message translates to:
  /// **'已改期'**
  String get scheduleUndoRescheduled;

  /// No description provided for @scheduleUndoChangedTime.
  ///
  /// In zh, this message translates to:
  /// **'已改到 {time}'**
  String scheduleUndoChangedTime(String time);

  /// No description provided for @scheduleUndoMovedToDateTime.
  ///
  /// In zh, this message translates to:
  /// **'已移到 {date} {time}'**
  String scheduleUndoMovedToDateTime(DateTime date, String time);

  /// No description provided for @scheduleUndoCreated.
  ///
  /// In zh, this message translates to:
  /// **'已新建「{title}」'**
  String scheduleUndoCreated(String title);

  /// No description provided for @scheduleUntitled.
  ///
  /// In zh, this message translates to:
  /// **'专注安排'**
  String get scheduleUntitled;

  /// No description provided for @scheduleUndoSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存安排'**
  String get scheduleUndoSaved;

  /// No description provided for @scheduleUndoSavedThis.
  ///
  /// In zh, this message translates to:
  /// **'已保存本次安排'**
  String get scheduleUndoSavedThis;

  /// No description provided for @scheduleUndoSplitSaved.
  ///
  /// In zh, this message translates to:
  /// **'已拆分并保存'**
  String get scheduleUndoSplitSaved;

  /// No description provided for @scheduleUndoDeletedThis.
  ///
  /// In zh, this message translates to:
  /// **'已删除本次'**
  String get scheduleUndoDeletedThis;

  /// No description provided for @scheduleUndoDeletedThisAndFuture.
  ///
  /// In zh, this message translates to:
  /// **'已删除这次及以后'**
  String get scheduleUndoDeletedThisAndFuture;

  /// No description provided for @scheduleUndoDeletedSeries.
  ///
  /// In zh, this message translates to:
  /// **'已删除整个系列'**
  String get scheduleUndoDeletedSeries;

  /// No description provided for @partyTitle.
  ///
  /// In zh, this message translates to:
  /// **'结伴徒步'**
  String get partyTitle;

  /// No description provided for @partyMemberSelfName.
  ///
  /// In zh, this message translates to:
  /// **'{nickname}（我）'**
  String partyMemberSelfName(String nickname);

  /// No description provided for @partySizeOption.
  ///
  /// In zh, this message translates to:
  /// **'{size} 人'**
  String partySizeOption(int size);

  /// No description provided for @partyCreateClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭创建房间'**
  String get partyCreateClose;

  /// No description provided for @partyCreateGoalSection.
  ///
  /// In zh, this message translates to:
  /// **'共同目标'**
  String get partyCreateGoalSection;

  /// No description provided for @partyCreateGoalOptional.
  ///
  /// In zh, this message translates to:
  /// **'（可选）'**
  String get partyCreateGoalOptional;

  /// No description provided for @partyCreateGoalNone.
  ///
  /// In zh, this message translates to:
  /// **'不设目标'**
  String get partyCreateGoalNone;

  /// No description provided for @partyCreateGoalDuration.
  ///
  /// In zh, this message translates to:
  /// **'专注时长'**
  String get partyCreateGoalDuration;

  /// No description provided for @partyCreateGoalDistance.
  ///
  /// In zh, this message translates to:
  /// **'同行里程'**
  String get partyCreateGoalDistance;

  /// No description provided for @partyCreateGoalDurationLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标专注时长'**
  String get partyCreateGoalDurationLabel;

  /// No description provided for @partyCreateGoalDistanceLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标同行里程'**
  String get partyCreateGoalDistanceLabel;

  /// No description provided for @partyCreateMinutesValue.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String partyCreateMinutesValue(int minutes);

  /// No description provided for @partyCreateKmValue.
  ///
  /// In zh, this message translates to:
  /// **'{km} km'**
  String partyCreateKmValue(String km);

  /// No description provided for @partyCreateGoalHint.
  ///
  /// In zh, this message translates to:
  /// **'有目标时全队共用一个目标；没有目标也能一起走。无论哪种，大家走的都是同一条路线。'**
  String get partyCreateGoalHint;

  /// No description provided for @partyCreateSizeSection.
  ///
  /// In zh, this message translates to:
  /// **'同行人数'**
  String get partyCreateSizeSection;

  /// No description provided for @partyCreateCapacityHint.
  ///
  /// In zh, this message translates to:
  /// **'最多 {size} 人 · 还差 {remaining} 位好友'**
  String partyCreateCapacityHint(int size, int remaining);

  /// No description provided for @partyCreateNoteSameRoute.
  ///
  /// In zh, this message translates to:
  /// **'所有人走同一条路线'**
  String get partyCreateNoteSameRoute;

  /// No description provided for @partyCreateNoteJoinLate.
  ///
  /// In zh, this message translates to:
  /// **'可中途加入，不惩罚掉队'**
  String get partyCreateNoteJoinLate;

  /// No description provided for @partyCreateNoteProgressOnly.
  ///
  /// In zh, this message translates to:
  /// **'只共享进度，不露脸、不连麦'**
  String get partyCreateNoteProgressOnly;

  /// No description provided for @partyCreateSubmit.
  ///
  /// In zh, this message translates to:
  /// **'创建房间并邀请'**
  String get partyCreateSubmit;

  /// No description provided for @partyCreateRouteMeta.
  ///
  /// In zh, this message translates to:
  /// **'{km} km · 难度 {difficulty} · 可重走'**
  String partyCreateRouteMeta(String km, int difficulty);

  /// No description provided for @partyCreateMissingRoute.
  ///
  /// In zh, this message translates to:
  /// **'路线不存在或已下架'**
  String get partyCreateMissingRoute;

  /// No description provided for @partyWaitingExpired.
  ///
  /// In zh, this message translates to:
  /// **'房间已超时关闭，可重新发起'**
  String get partyWaitingExpired;

  /// No description provided for @partyWaitingCodeCopied.
  ///
  /// In zh, this message translates to:
  /// **'邀请码已复制'**
  String get partyWaitingCodeCopied;

  /// No description provided for @partyWaitingShareGenerated.
  ///
  /// In zh, this message translates to:
  /// **'分享功能即将上线，可先复制邀请码'**
  String get partyWaitingShareGenerated;

  /// No description provided for @partyWaitingInvalid.
  ///
  /// In zh, this message translates to:
  /// **'房间已失效'**
  String get partyWaitingInvalid;

  /// No description provided for @partyWaitingMembersSection.
  ///
  /// In zh, this message translates to:
  /// **'同行的人'**
  String get partyWaitingMembersSection;

  /// No description provided for @partyWaitingReadyCount.
  ///
  /// In zh, this message translates to:
  /// **'{ready} / {total} 已准备'**
  String partyWaitingReadyCount(int ready, int total);

  /// No description provided for @partyWaitingBackToCreate.
  ///
  /// In zh, this message translates to:
  /// **'返回创建房间'**
  String get partyWaitingBackToCreate;

  /// No description provided for @partyWaitingShareInvite.
  ///
  /// In zh, this message translates to:
  /// **'分享邀请'**
  String get partyWaitingShareInvite;

  /// No description provided for @partyWaitingInviteCodeLabel.
  ///
  /// In zh, this message translates to:
  /// **'邀请码 · INVITE CODE'**
  String get partyWaitingInviteCodeLabel;

  /// No description provided for @partyWaitingCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'好友输入这串码，就能加入这场徒步'**
  String get partyWaitingCodeHint;

  /// No description provided for @partyWaitingCopyCode.
  ///
  /// In zh, this message translates to:
  /// **'复制邀请码'**
  String get partyWaitingCopyCode;

  /// No description provided for @partyWaitingShareLink.
  ///
  /// In zh, this message translates to:
  /// **'分享链接'**
  String get partyWaitingShareLink;

  /// No description provided for @partyWaitingQrSemantics.
  ///
  /// In zh, this message translates to:
  /// **'邀请二维码'**
  String get partyWaitingQrSemantics;

  /// No description provided for @partyWaitingScanToJoin.
  ///
  /// In zh, this message translates to:
  /// **'扫码加入'**
  String get partyWaitingScanToJoin;

  /// No description provided for @partyWaitingGroupHint.
  ///
  /// In zh, this message translates to:
  /// **'也可以直接把链接发到群里，谁先到谁先入座。'**
  String get partyWaitingGroupHint;

  /// No description provided for @partyWaitingReady.
  ///
  /// In zh, this message translates to:
  /// **'已准备'**
  String get partyWaitingReady;

  /// No description provided for @partyWaitingNotReady.
  ///
  /// In zh, this message translates to:
  /// **'未准备'**
  String get partyWaitingNotReady;

  /// No description provided for @partyWaitingHostStatus.
  ///
  /// In zh, this message translates to:
  /// **'队长 · {status}'**
  String partyWaitingHostStatus(String status);

  /// No description provided for @partyWaitingInviteSemantics.
  ///
  /// In zh, this message translates to:
  /// **'邀请好友加入'**
  String get partyWaitingInviteSemantics;

  /// No description provided for @partyWaitingWaitingFriend.
  ///
  /// In zh, this message translates to:
  /// **'等待好友'**
  String get partyWaitingWaitingFriend;

  /// No description provided for @partyWaitingTapToInvite.
  ///
  /// In zh, this message translates to:
  /// **'点此邀请'**
  String get partyWaitingTapToInvite;

  /// No description provided for @partyWaitingGoalNone.
  ///
  /// In zh, this message translates to:
  /// **'一起走同一条路线'**
  String get partyWaitingGoalNone;

  /// No description provided for @partyWaitingGoalMinutes.
  ///
  /// In zh, this message translates to:
  /// **'一起专注 {minutes} 分钟'**
  String partyWaitingGoalMinutes(int minutes);

  /// No description provided for @partyWaitingGoalKm.
  ///
  /// In zh, this message translates to:
  /// **'一起走 {km} km'**
  String partyWaitingGoalKm(String km);

  /// No description provided for @partyWaitingPlanMeta.
  ///
  /// In zh, this message translates to:
  /// **'{goal} · 可重走 · 允许中途加入'**
  String partyWaitingPlanMeta(String goal);

  /// No description provided for @partyWaitingStart.
  ///
  /// In zh, this message translates to:
  /// **'一起出发'**
  String get partyWaitingStart;

  /// No description provided for @partyWaitingInviteMore.
  ///
  /// In zh, this message translates to:
  /// **'继续邀请好友'**
  String get partyWaitingInviteMore;

  /// No description provided for @partyWaitingCountdownTitle.
  ///
  /// In zh, this message translates to:
  /// **'队伍即将出发'**
  String get partyWaitingCountdownTitle;

  /// No description provided for @partySettlePosterFailed.
  ///
  /// In zh, this message translates to:
  /// **'结伴合影生成失败：{error}'**
  String partySettlePosterFailed(String error);

  /// No description provided for @partySettleSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存到相册'**
  String get partySettleSaved;

  /// No description provided for @partySettleSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String partySettleSaveFailed(String error);

  /// No description provided for @partySettleShareText.
  ///
  /// In zh, this message translates to:
  /// **'{route} · 今天，我们一起走了 {distance}'**
  String partySettleShareText(String route, String distance);

  /// No description provided for @partySettleShareFailed.
  ///
  /// In zh, this message translates to:
  /// **'分享失败：{error}'**
  String partySettleShareFailed(String error);

  /// No description provided for @partySettleSelfSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'队长 · 全程在线'**
  String get partySettleSelfSubtitle;

  /// No description provided for @partySettleTeammateFallback.
  ///
  /// In zh, this message translates to:
  /// **'队友'**
  String get partySettleTeammateFallback;

  /// No description provided for @partySettleStatusFocusing.
  ///
  /// In zh, this message translates to:
  /// **'一路专注'**
  String get partySettleStatusFocusing;

  /// No description provided for @partySettleStatusResting.
  ///
  /// In zh, this message translates to:
  /// **'中途在路边歇了一会儿'**
  String get partySettleStatusResting;

  /// No description provided for @partySettleStatusArrived.
  ///
  /// In zh, this message translates to:
  /// **'已抵达终点'**
  String get partySettleStatusArrived;

  /// No description provided for @partySettleStatusOffline.
  ///
  /// In zh, this message translates to:
  /// **'离线'**
  String get partySettleStatusOffline;

  /// No description provided for @partySettleStatusJoined.
  ///
  /// In zh, this message translates to:
  /// **'中途加入 · 从起点出发'**
  String get partySettleStatusJoined;

  /// No description provided for @partySettleEnded.
  ///
  /// In zh, this message translates to:
  /// **'队伍已结束'**
  String get partySettleEnded;

  /// No description provided for @partySettleGoHome.
  ///
  /// In zh, this message translates to:
  /// **'回到旅程'**
  String get partySettleGoHome;

  /// No description provided for @partySettleStart.
  ///
  /// In zh, this message translates to:
  /// **'起点'**
  String get partySettleStart;

  /// No description provided for @partySettleFinish.
  ///
  /// In zh, this message translates to:
  /// **'终点'**
  String get partySettleFinish;

  /// No description provided for @partySettleTeamWalked.
  ///
  /// In zh, this message translates to:
  /// **'今天，你们一起走了 {distance}'**
  String partySettleTeamWalked(String distance);

  /// No description provided for @partySettleHeroLabel.
  ///
  /// In zh, this message translates to:
  /// **'结伴合影 · PARTY TREK'**
  String get partySettleHeroLabel;

  /// No description provided for @partySettleHeroTitle.
  ///
  /// In zh, this message translates to:
  /// **'{route} · 一起走过的路'**
  String partySettleHeroTitle(String route);

  /// No description provided for @partySettleHeroMeta.
  ///
  /// In zh, this message translates to:
  /// **'{date} · {count} 人同行 · {km}km'**
  String partySettleHeroMeta(DateTime date, int count, String km);

  /// No description provided for @partySettleTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'队伍总里程'**
  String get partySettleTotalDistance;

  /// No description provided for @partySettleAvgFocus.
  ///
  /// In zh, this message translates to:
  /// **'共同专注'**
  String get partySettleAvgFocus;

  /// No description provided for @partySettlePartners.
  ///
  /// In zh, this message translates to:
  /// **'同行伙伴'**
  String get partySettlePartners;

  /// No description provided for @partySettleProgress.
  ///
  /// In zh, this message translates to:
  /// **'队伍进度'**
  String get partySettleProgress;

  /// No description provided for @partySettleAvgMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} min'**
  String partySettleAvgMinutes(int minutes);

  /// No description provided for @partySettlePeopleCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 人'**
  String partySettlePeopleCount(int count);

  /// No description provided for @partySettleStartLabel.
  ///
  /// In zh, this message translates to:
  /// **'{label} · 起点'**
  String partySettleStartLabel(String label);

  /// No description provided for @partySettleProgressLabel.
  ///
  /// In zh, this message translates to:
  /// **'{label} · 已行 {pct}%'**
  String partySettleProgressLabel(String label, String pct);

  /// No description provided for @partySettleGeneratePoster.
  ///
  /// In zh, this message translates to:
  /// **'生成结伴合影'**
  String get partySettleGeneratePoster;

  /// No description provided for @partySettleAgain.
  ///
  /// In zh, this message translates to:
  /// **'再来一次'**
  String get partySettleAgain;

  /// No description provided for @partySettleSaveToGallery.
  ///
  /// In zh, this message translates to:
  /// **'保存到相册'**
  String get partySettleSaveToGallery;

  /// No description provided for @cabinBaseTierForest.
  ///
  /// In zh, this message translates to:
  /// **'林间基地'**
  String get cabinBaseTierForest;

  /// No description provided for @cabinBaseTierRidge.
  ///
  /// In zh, this message translates to:
  /// **'山脊基地'**
  String get cabinBaseTierRidge;

  /// No description provided for @cabinBaseTierCloud.
  ///
  /// In zh, this message translates to:
  /// **'云端基地'**
  String get cabinBaseTierCloud;

  /// No description provided for @cabinBaseTitle.
  ///
  /// In zh, this message translates to:
  /// **'{nickname}的基地'**
  String cabinBaseTitle(String nickname);

  /// No description provided for @cabinBaseSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'CozyRoom 卧室 · 基地档案'**
  String get cabinBaseSubtitle;

  /// No description provided for @cabinBaseSpecLabel.
  ///
  /// In zh, this message translates to:
  /// **'当前基地规格'**
  String get cabinBaseSpecLabel;

  /// No description provided for @cabinBaseLevelTitle.
  ///
  /// In zh, this message translates to:
  /// **'Lv.{level} · {tier}'**
  String cabinBaseLevelTitle(int level, String tier);

  /// No description provided for @cabinFireplaceLevel.
  ///
  /// In zh, this message translates to:
  /// **'壁炉 Lv.{level}'**
  String cabinFireplaceLevel(int level);

  /// No description provided for @cabinDayNightNight.
  ///
  /// In zh, this message translates to:
  /// **'当前昼夜：星夜'**
  String get cabinDayNightNight;

  /// No description provided for @cabinDayNightDay.
  ///
  /// In zh, this message translates to:
  /// **'当前昼夜：白昼'**
  String get cabinDayNightDay;

  /// No description provided for @cabinBedroomFixedDaylight.
  ///
  /// In zh, this message translates to:
  /// **'卧室场景保持固定白天'**
  String get cabinBedroomFixedDaylight;

  /// No description provided for @cabinOwnerLabel.
  ///
  /// In zh, this message translates to:
  /// **'基地主人称呼'**
  String get cabinOwnerLabel;

  /// No description provided for @cabinTotalFocus.
  ///
  /// In zh, this message translates to:
  /// **'累计专注'**
  String get cabinTotalFocus;

  /// No description provided for @cabinTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'累计里程'**
  String get cabinTotalDistance;

  /// No description provided for @cabinRoutesCompleted.
  ///
  /// In zh, this message translates to:
  /// **'完成路线'**
  String get cabinRoutesCompleted;

  /// No description provided for @cabinStreakDays.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天'**
  String cabinStreakDays(int days);

  /// No description provided for @cabinStreakLabel.
  ///
  /// In zh, this message translates to:
  /// **'连续专注'**
  String get cabinStreakLabel;

  /// No description provided for @cabinIndexTitle.
  ///
  /// In zh, this message translates to:
  /// **'FocusTrail 基地索引'**
  String get cabinIndexTitle;

  /// No description provided for @cabinIndexJournal.
  ///
  /// In zh, this message translates to:
  /// **'山行日记'**
  String get cabinIndexJournal;

  /// No description provided for @cabinIndexPhotos.
  ///
  /// In zh, this message translates to:
  /// **'旅途照片'**
  String get cabinIndexPhotos;

  /// No description provided for @cabinIndexSouvenirs.
  ///
  /// In zh, this message translates to:
  /// **'纪念品收藏册'**
  String get cabinIndexSouvenirs;

  /// No description provided for @cabinIndexAchievements.
  ///
  /// In zh, this message translates to:
  /// **'成就图鉴'**
  String get cabinIndexAchievements;

  /// No description provided for @cabinIndexEncounters.
  ///
  /// In zh, this message translates to:
  /// **'奇遇明信片册 · 沿途野生物与风景'**
  String get cabinIndexEncounters;

  /// No description provided for @cabinIndexFootnote.
  ///
  /// In zh, this message translates to:
  /// **'FocusTrail 累计数据保留在基地档案；CozyRoom 卧室家具可自由布置'**
  String get cabinIndexFootnote;

  /// No description provided for @cabinBaseRecentPhotoFallback.
  ///
  /// In zh, this message translates to:
  /// **'沿途照片'**
  String get cabinBaseRecentPhotoFallback;

  /// No description provided for @cabinMoodCalm.
  ///
  /// In zh, this message translates to:
  /// **'沉静心流'**
  String get cabinMoodCalm;

  /// No description provided for @cabinMoodUpright.
  ///
  /// In zh, this message translates to:
  /// **'充实舒展'**
  String get cabinMoodUpright;

  /// No description provided for @cabinMoodSteady.
  ///
  /// In zh, this message translates to:
  /// **'从容蓄力'**
  String get cabinMoodSteady;

  /// No description provided for @cabinMoodClear.
  ///
  /// In zh, this message translates to:
  /// **'豁然开朗'**
  String get cabinMoodClear;

  /// No description provided for @cabinMoodTired.
  ///
  /// In zh, this message translates to:
  /// **'微倦扎营'**
  String get cabinMoodTired;

  /// No description provided for @cabinWeatherClearBreeze.
  ///
  /// In zh, this message translates to:
  /// **'晴朗微风'**
  String get cabinWeatherClearBreeze;

  /// No description provided for @cabinWeatherRidgeMist.
  ///
  /// In zh, this message translates to:
  /// **'山脊薄雾'**
  String get cabinWeatherRidgeMist;

  /// No description provided for @cabinWeatherCloudSea.
  ///
  /// In zh, this message translates to:
  /// **'云海初开'**
  String get cabinWeatherCloudSea;

  /// No description provided for @cabinWeatherStarryCold.
  ///
  /// In zh, this message translates to:
  /// **'星夜清寒'**
  String get cabinWeatherStarryCold;

  /// No description provided for @cabinWeatherForestRain.
  ///
  /// In zh, this message translates to:
  /// **'林间细雨'**
  String get cabinWeatherForestRain;

  /// No description provided for @cabinJournalTitleCount.
  ///
  /// In zh, this message translates to:
  /// **'山行日记 ({count})'**
  String cabinJournalTitleCount(int count);

  /// No description provided for @cabinJournalSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'书桌 · 旅途日记本'**
  String get cabinJournalSubtitle;

  /// No description provided for @cabinJournalBackToRead.
  ///
  /// In zh, this message translates to:
  /// **'返回阅读'**
  String get cabinJournalBackToRead;

  /// No description provided for @cabinJournalWriteNew.
  ///
  /// In zh, this message translates to:
  /// **'写一篇日记'**
  String get cabinJournalWriteNew;

  /// No description provided for @cabinFieldRoute.
  ///
  /// In zh, this message translates to:
  /// **'关联路线'**
  String get cabinFieldRoute;

  /// No description provided for @cabinFieldTitle.
  ///
  /// In zh, this message translates to:
  /// **'日记标题'**
  String get cabinFieldTitle;

  /// No description provided for @cabinJournalTitlePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'例如：翻过山脊后的静谧黄昏'**
  String get cabinJournalTitlePlaceholder;

  /// No description provided for @cabinFieldMood.
  ///
  /// In zh, this message translates to:
  /// **'心境'**
  String get cabinFieldMood;

  /// No description provided for @cabinFieldWeather.
  ///
  /// In zh, this message translates to:
  /// **'天气'**
  String get cabinFieldWeather;

  /// No description provided for @cabinFieldBody.
  ///
  /// In zh, this message translates to:
  /// **'日记正文'**
  String get cabinFieldBody;

  /// No description provided for @cabinJournalBodyPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'写下这段专注旅程的心绪、断点时刻或灵感片段…'**
  String get cabinJournalBodyPlaceholder;

  /// No description provided for @cabinJournalSave.
  ///
  /// In zh, this message translates to:
  /// **'合上日记本并保存'**
  String get cabinJournalSave;

  /// No description provided for @cabinJournalAll.
  ///
  /// In zh, this message translates to:
  /// **'全部日记'**
  String get cabinJournalAll;

  /// No description provided for @cabinJournalEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'书桌上还没有这一线的笔记'**
  String get cabinJournalEmptyTitle;

  /// No description provided for @cabinJournalEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'点击右上角「写一篇日记」，记录每次专注走过的山路。'**
  String get cabinJournalEmptyBody;

  /// No description provided for @cabinJournalValidation.
  ///
  /// In zh, this message translates to:
  /// **'请填写日记标题和正文内容'**
  String get cabinJournalValidation;

  /// No description provided for @cabinJournalRouteLink.
  ///
  /// In zh, this message translates to:
  /// **'路线：{route} →'**
  String cabinJournalRouteLink(String route);

  /// 日记卡片元信息：日期用 cabinJournalDate，心境/天气用预设键映射
  ///
  /// In zh, this message translates to:
  /// **'{date} · {mood} · {weather}'**
  String cabinJournalCardMeta(String date, String mood, String weather);

  /// 日记创建日期；格式由 intl 按 locale 解析
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String cabinJournalDate(DateTime date);

  /// No description provided for @cabinPhotoPresetMeadow.
  ///
  /// In zh, this message translates to:
  /// **'武功山草甸'**
  String get cabinPhotoPresetMeadow;

  /// No description provided for @cabinPhotoPresetValley.
  ///
  /// In zh, this message translates to:
  /// **'山谷秋林'**
  String get cabinPhotoPresetValley;

  /// No description provided for @cabinPhotoPresetSnowline.
  ///
  /// In zh, this message translates to:
  /// **'雪线砾石'**
  String get cabinPhotoPresetSnowline;

  /// No description provided for @cabinPhotoPresetFir.
  ///
  /// In zh, this message translates to:
  /// **'冷杉晨雾'**
  String get cabinPhotoPresetFir;

  /// No description provided for @cabinPhotoTitleCount.
  ///
  /// In zh, this message translates to:
  /// **'山野影集 ({count})'**
  String cabinPhotoTitleCount(int count);

  /// No description provided for @cabinPhotoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'旅途照片 · 记忆定格'**
  String get cabinPhotoSubtitle;

  /// No description provided for @cabinPhotoBackToAlbum.
  ///
  /// In zh, this message translates to:
  /// **'返回影集'**
  String get cabinPhotoBackToAlbum;

  /// No description provided for @cabinPhotoAddNew.
  ///
  /// In zh, this message translates to:
  /// **'挂上新照片'**
  String get cabinPhotoAddNew;

  /// No description provided for @cabinFieldPhotoScene.
  ///
  /// In zh, this message translates to:
  /// **'选择照片画面'**
  String get cabinFieldPhotoScene;

  /// No description provided for @cabinFieldLocation.
  ///
  /// In zh, this message translates to:
  /// **'地点标注'**
  String get cabinFieldLocation;

  /// No description provided for @cabinPhotoLocationPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'例如：四姑娘山 · 长坪沟'**
  String get cabinPhotoLocationPlaceholder;

  /// No description provided for @cabinFieldElevation.
  ///
  /// In zh, this message translates to:
  /// **'海拔 (m)'**
  String get cabinFieldElevation;

  /// No description provided for @cabinFieldCaption.
  ///
  /// In zh, this message translates to:
  /// **'照片配文'**
  String get cabinFieldCaption;

  /// No description provided for @cabinPhotoCaptionPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'写下这张照片背后的风景与时刻…'**
  String get cabinPhotoCaptionPlaceholder;

  /// No description provided for @cabinPhotoSave.
  ///
  /// In zh, this message translates to:
  /// **'挂到旅途照片'**
  String get cabinPhotoSave;

  /// No description provided for @cabinPhotoBackToList.
  ///
  /// In zh, this message translates to:
  /// **'← 返回照片列表'**
  String get cabinPhotoBackToList;

  /// No description provided for @cabinPhotoRemove.
  ///
  /// In zh, this message translates to:
  /// **'取下照片'**
  String get cabinPhotoRemove;

  /// No description provided for @cabinPhotoElevation.
  ///
  /// In zh, this message translates to:
  /// **'{elevation}m'**
  String cabinPhotoElevation(int elevation);

  /// 照片拍摄月日；格式由 intl 按 locale 解析
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String cabinPhotoMonthDay(DateTime date);

  /// No description provided for @cabinPhotoElevationDate.
  ///
  /// In zh, this message translates to:
  /// **'{elevation} · {date}'**
  String cabinPhotoElevationDate(String elevation, String date);

  /// No description provided for @cabinPhotoRouteLink.
  ///
  /// In zh, this message translates to:
  /// **'所属路线：{route} →'**
  String cabinPhotoRouteLink(String route);

  /// No description provided for @cabinPhotoEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有旅途照片'**
  String get cabinPhotoEmptyTitle;

  /// No description provided for @cabinPhotoEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'点击右上角「挂上新照片」，收藏沿途定格的山野光影。'**
  String get cabinPhotoEmptyBody;

  /// No description provided for @cabinPhotoValidation.
  ///
  /// In zh, this message translates to:
  /// **'请填写拍摄地点与照片配文'**
  String get cabinPhotoValidation;

  /// No description provided for @cozyFurnitureTypeWardrobe.
  ///
  /// In zh, this message translates to:
  /// **'木质衣柜'**
  String get cozyFurnitureTypeWardrobe;

  /// No description provided for @cozyFurnitureTypeDrawer.
  ///
  /// In zh, this message translates to:
  /// **'三层抽屉柜'**
  String get cozyFurnitureTypeDrawer;

  /// No description provided for @cozyFurnitureTypeDeskDiary.
  ///
  /// In zh, this message translates to:
  /// **'书桌与日记本'**
  String get cozyFurnitureTypeDeskDiary;

  /// No description provided for @cozyFurnitureTypeBed.
  ///
  /// In zh, this message translates to:
  /// **'舒适单人床'**
  String get cozyFurnitureTypeBed;

  /// No description provided for @cozyFurnitureTypeLamp.
  ///
  /// In zh, this message translates to:
  /// **'暖光台灯'**
  String get cozyFurnitureTypeLamp;

  /// No description provided for @cozyFurnitureTypePlant.
  ///
  /// In zh, this message translates to:
  /// **'龟背竹盆栽'**
  String get cozyFurnitureTypePlant;

  /// No description provided for @cozyFurnitureTypeRug.
  ///
  /// In zh, this message translates to:
  /// **'几何编织地毯'**
  String get cozyFurnitureTypeRug;

  /// No description provided for @cozyRoomProfileLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'卧室数据加载失败'**
  String get cozyRoomProfileLoadFailed;

  /// No description provided for @cozyRoomFurnitureLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'家具数据加载失败'**
  String get cozyRoomFurnitureLoadFailed;

  /// No description provided for @cozyRoomSelected.
  ///
  /// In zh, this message translates to:
  /// **'已选中 {name}'**
  String cozyRoomSelected(String name);

  /// No description provided for @cozyFurnitureFallback.
  ///
  /// In zh, this message translates to:
  /// **'家具'**
  String get cozyFurnitureFallback;

  /// No description provided for @cozyFeedbackWardrobe.
  ///
  /// In zh, this message translates to:
  /// **'打开衣柜换装 ✨'**
  String get cozyFeedbackWardrobe;

  /// No description provided for @cozyFeedbackDrawer.
  ///
  /// In zh, this message translates to:
  /// **'翻看抽屉收集品 ✨'**
  String get cozyFeedbackDrawer;

  /// No description provided for @cozyFeedbackDiary.
  ///
  /// In zh, this message translates to:
  /// **'翻开日记本 ✎'**
  String get cozyFeedbackDiary;

  /// No description provided for @cozyFeedbackBed.
  ///
  /// In zh, this message translates to:
  /// **'软绵绵的枕头~'**
  String get cozyFeedbackBed;

  /// No description provided for @cozyFeedbackPlant.
  ///
  /// In zh, this message translates to:
  /// **'绿意生机盎然'**
  String get cozyFeedbackPlant;

  /// No description provided for @cozyFeedbackRug.
  ///
  /// In zh, this message translates to:
  /// **'暖色几何地毯'**
  String get cozyFeedbackRug;

  /// No description provided for @cozyCharacterLineHappy.
  ///
  /// In zh, this message translates to:
  /// **'今天心情真不错！'**
  String get cozyCharacterLineHappy;

  /// No description provided for @cozyCharacterLineOutfit.
  ///
  /// In zh, this message translates to:
  /// **'去衣柜换身新衣服吧'**
  String get cozyCharacterLineOutfit;

  /// No description provided for @cozyCharacterLineDiary.
  ///
  /// In zh, this message translates to:
  /// **'记得写篇日记哦'**
  String get cozyCharacterLineDiary;

  /// No description provided for @cozyFeedbackActionFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败，请重试'**
  String get cozyFeedbackActionFailed;

  /// No description provided for @cozyFeedbackMoved.
  ///
  /// In zh, this message translates to:
  /// **'已移动位置'**
  String get cozyFeedbackMoved;

  /// No description provided for @cozyFeedbackOutOfBounds.
  ///
  /// In zh, this message translates to:
  /// **'只能移动到房间网格内'**
  String get cozyFeedbackOutOfBounds;

  /// No description provided for @cozyFeedbackOccupied.
  ///
  /// In zh, this message translates to:
  /// **'这里已有家具，请换一个位置'**
  String get cozyFeedbackOccupied;

  /// No description provided for @cozyFeedbackNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到这件家具'**
  String get cozyFeedbackNotFound;

  /// No description provided for @cozyFeedbackFlipped.
  ///
  /// In zh, this message translates to:
  /// **'已切换朝向'**
  String get cozyFeedbackFlipped;

  /// No description provided for @cozyFeedbackLayoutReset.
  ///
  /// In zh, this message translates to:
  /// **'已恢复默认布局'**
  String get cozyFeedbackLayoutReset;

  /// No description provided for @cozyFeedbackLampOn.
  ///
  /// In zh, this message translates to:
  /// **'暖光台灯已开启'**
  String get cozyFeedbackLampOn;

  /// No description provided for @cozyFeedbackLampOff.
  ///
  /// In zh, this message translates to:
  /// **'暖光台灯已关闭'**
  String get cozyFeedbackLampOff;

  /// No description provided for @cozySceneLoading.
  ///
  /// In zh, this message translates to:
  /// **'场景加载中…'**
  String get cozySceneLoading;

  /// No description provided for @cozySceneLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'场景资源加载失败'**
  String get cozySceneLoadFailed;

  /// No description provided for @cozySceneSemanticsLabel.
  ///
  /// In zh, this message translates to:
  /// **'CozyRoom 卧室场景：{items}'**
  String cozySceneSemanticsLabel(String items);

  /// No description provided for @cozySceneSemanticsJoin.
  ///
  /// In zh, this message translates to:
  /// **'{leading}和{last}'**
  String cozySceneSemanticsJoin(String leading, String last);

  /// No description provided for @cozySceneSemanticsSeparator.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get cozySceneSemanticsSeparator;

  /// No description provided for @cozySceneFurnitureWardrobe.
  ///
  /// In zh, this message translates to:
  /// **'木质衣柜'**
  String get cozySceneFurnitureWardrobe;

  /// No description provided for @cozySceneFurnitureDeskDiary.
  ///
  /// In zh, this message translates to:
  /// **'书桌日记'**
  String get cozySceneFurnitureDeskDiary;

  /// No description provided for @cozySceneFurnitureDrawer.
  ///
  /// In zh, this message translates to:
  /// **'抽屉柜'**
  String get cozySceneFurnitureDrawer;

  /// No description provided for @cozySceneFurnitureBed.
  ///
  /// In zh, this message translates to:
  /// **'床'**
  String get cozySceneFurnitureBed;

  /// No description provided for @cozySceneFurnitureLamp.
  ///
  /// In zh, this message translates to:
  /// **'暖光台灯'**
  String get cozySceneFurnitureLamp;

  /// No description provided for @cozySceneFurniturePlant.
  ///
  /// In zh, this message translates to:
  /// **'盆栽'**
  String get cozySceneFurniturePlant;

  /// No description provided for @cozySceneFurnitureRug.
  ///
  /// In zh, this message translates to:
  /// **'地毯'**
  String get cozySceneFurnitureRug;

  /// No description provided for @cozySceneInteractiveSemantics.
  ///
  /// In zh, this message translates to:
  /// **'CozyRoom 交互卧室场景'**
  String get cozySceneInteractiveSemantics;

  /// No description provided for @cozySceneFurnitureLampOn.
  ///
  /// In zh, this message translates to:
  /// **'{name}，已开启'**
  String cozySceneFurnitureLampOn(String name);

  /// No description provided for @cozySceneFurnitureLampOff.
  ///
  /// In zh, this message translates to:
  /// **'{name}，已关闭'**
  String cozySceneFurnitureLampOff(String name);

  /// No description provided for @cozySceneCharacter.
  ///
  /// In zh, this message translates to:
  /// **'卧室角色'**
  String get cozySceneCharacter;

  /// No description provided for @cozyChestEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂时没有可开启的宝箱，完成专注会获得新的宝箱。'**
  String get cozyChestEmpty;

  /// No description provided for @cozyChestFailed.
  ///
  /// In zh, this message translates to:
  /// **'开启宝箱失败，请重试'**
  String get cozyChestFailed;

  /// No description provided for @cozyChestOpen.
  ///
  /// In zh, this message translates to:
  /// **'开启宝箱'**
  String get cozyChestOpen;

  /// No description provided for @cozyChestTitle.
  ///
  /// In zh, this message translates to:
  /// **'开启惊喜宝箱'**
  String get cozyChestTitle;

  /// No description provided for @cozyChestSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'小小的奖励，给认真生活的你'**
  String get cozyChestSubtitle;

  /// No description provided for @cozyChestCoins.
  ///
  /// In zh, this message translates to:
  /// **'+{coins} 金币'**
  String cozyChestCoins(int coins);

  /// No description provided for @cozyChestWallet.
  ///
  /// In zh, this message translates to:
  /// **'已放入你的卧室钱包'**
  String get cozyChestWallet;

  /// No description provided for @cozyChestNewCollectible.
  ///
  /// In zh, this message translates to:
  /// **'还解锁了一件新收集品'**
  String get cozyChestNewCollectible;

  /// No description provided for @cozyChestClaim.
  ///
  /// In zh, this message translates to:
  /// **'收下奖励'**
  String get cozyChestClaim;

  /// No description provided for @cozyCollectiblesTitle.
  ///
  /// In zh, this message translates to:
  /// **'卧室收集品'**
  String get cozyCollectiblesTitle;

  /// No description provided for @cozyCollectiblesSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'抽屉珍藏与山行纪念 · 只读合并展示'**
  String get cozyCollectiblesSubtitle;

  /// No description provided for @cozyCollectiblesLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'收集品加载失败'**
  String get cozyCollectiblesLoadFailed;

  /// No description provided for @cozyCollectiblesTrail.
  ///
  /// In zh, this message translates to:
  /// **'山行纪念'**
  String get cozyCollectiblesTrail;

  /// No description provided for @cozyCollectiblesProgressTitle.
  ///
  /// In zh, this message translates to:
  /// **'收藏进度'**
  String get cozyCollectiblesProgressTitle;

  /// No description provided for @cozyCollectiblesProgress.
  ///
  /// In zh, this message translates to:
  /// **'卧室 {cozyOwned}/{cozyTotal} · 山行 {trailOwned}/{trailTotal}'**
  String cozyCollectiblesProgress(
    int cozyOwned,
    int cozyTotal,
    int trailOwned,
    int trailTotal,
  );

  /// No description provided for @cozyCollectiblesCozyUnlockHint.
  ///
  /// In zh, this message translates to:
  /// **'可用金币解锁'**
  String get cozyCollectiblesCozyUnlockHint;

  /// No description provided for @cozyCollectiblesTrailSectionHint.
  ///
  /// In zh, this message translates to:
  /// **'路线完成后的只读收藏'**
  String get cozyCollectiblesTrailSectionHint;

  /// No description provided for @cozyCollectibleOwned.
  ///
  /// In zh, this message translates to:
  /// **'已获得'**
  String get cozyCollectibleOwned;

  /// No description provided for @cozyCollectibleLocked.
  ///
  /// In zh, this message translates to:
  /// **'未获得'**
  String get cozyCollectibleLocked;

  /// No description provided for @cozySouvenirSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{name}，{state}，山行纪念，只读'**
  String cozySouvenirSemantics(String name, String state);

  /// No description provided for @cozySouvenirLockedTitle.
  ///
  /// In zh, this message translates to:
  /// **'未获得纪念品'**
  String get cozySouvenirLockedTitle;

  /// No description provided for @cozySouvenirUnlockHint.
  ///
  /// In zh, this message translates to:
  /// **'走完「{route}」解锁'**
  String cozySouvenirUnlockHint(String route);

  /// No description provided for @cozySouvenirLockedBody.
  ///
  /// In zh, this message translates to:
  /// **'走完「{route}」后，这件纪念品会出现在山行纪念收藏中。'**
  String cozySouvenirLockedBody(String route);

  /// No description provided for @cozyCollectibleReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'只读查看'**
  String get cozyCollectibleReadOnly;

  /// No description provided for @cozyCollectibleSemanticsUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'{name}，已解锁'**
  String cozyCollectibleSemanticsUnlocked(String name);

  /// No description provided for @cozyCollectibleSemanticsPrice.
  ///
  /// In zh, this message translates to:
  /// **'{name}，{price} 金币解锁'**
  String cozyCollectibleSemanticsPrice(String name, int price);

  /// No description provided for @cozyCollectiblePrice.
  ///
  /// In zh, this message translates to:
  /// **'{price} 金币解锁'**
  String cozyCollectiblePrice(int price);

  /// No description provided for @cozyCollectibleBalance.
  ///
  /// In zh, this message translates to:
  /// **'当前余额 {coins}'**
  String cozyCollectibleBalance(int coins);

  /// No description provided for @cozyCollectibleKeep.
  ///
  /// In zh, this message translates to:
  /// **'收好'**
  String get cozyCollectibleKeep;

  /// No description provided for @cozyCollectibleUnlockFor.
  ///
  /// In zh, this message translates to:
  /// **'花 {price} 金币解锁'**
  String cozyCollectibleUnlockFor(int price);

  /// No description provided for @cozyCollectibleCoinsShort.
  ///
  /// In zh, this message translates to:
  /// **'金币不足（{price}）'**
  String cozyCollectibleCoinsShort(int price);

  /// No description provided for @cozyCollectibleUnlockedToast.
  ///
  /// In zh, this message translates to:
  /// **'已解锁{name}'**
  String cozyCollectibleUnlockedToast(String name);

  /// No description provided for @cozyCollectibleAlreadyUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'这件收集品已经解锁'**
  String get cozyCollectibleAlreadyUnlocked;

  /// No description provided for @cozyCollectibleInsufficientCoins.
  ///
  /// In zh, this message translates to:
  /// **'金币不足，再攒一攒吧'**
  String get cozyCollectibleInsufficientCoins;

  /// No description provided for @cozyCollectibleNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到这件收集品'**
  String get cozyCollectibleNotFound;

  /// No description provided for @cozyCollectibleUnlockFailed.
  ///
  /// In zh, this message translates to:
  /// **'解锁失败，请重试'**
  String get cozyCollectibleUnlockFailed;

  /// No description provided for @cozyBaseTitle.
  ///
  /// In zh, this message translates to:
  /// **'基地'**
  String get cozyBaseTitle;

  /// No description provided for @cozyBaseImmersiveOpen.
  ///
  /// In zh, this message translates to:
  /// **'沉浸查看房间'**
  String get cozyBaseImmersiveOpen;

  /// No description provided for @cozyBaseMenuOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开基地更多入口'**
  String get cozyBaseMenuOpen;

  /// No description provided for @cozyBaseRoomTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的小屋'**
  String get cozyBaseRoomTitle;

  /// No description provided for @cozyBaseEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'布置房间'**
  String get cozyBaseEditTitle;

  /// No description provided for @cozyBaseImmersiveClose.
  ///
  /// In zh, this message translates to:
  /// **'退出沉浸查看'**
  String get cozyBaseImmersiveClose;

  /// No description provided for @cozyBaseBuildClose.
  ///
  /// In zh, this message translates to:
  /// **'退出布置模式'**
  String get cozyBaseBuildClose;

  /// No description provided for @cozyBaseResetCamera.
  ///
  /// In zh, this message translates to:
  /// **'重置视角'**
  String get cozyBaseResetCamera;

  /// No description provided for @cozyBaseSelectFurniture.
  ///
  /// In zh, this message translates to:
  /// **'选择一件家具'**
  String get cozyBaseSelectFurniture;

  /// No description provided for @cozyBaseBuildHintNone.
  ///
  /// In zh, this message translates to:
  /// **'点击家具后，可通过网格移动或切换朝向。'**
  String get cozyBaseBuildHintNone;

  /// No description provided for @cozyBaseBuildHintSelected.
  ///
  /// In zh, this message translates to:
  /// **'点击地面网格移动所选家具。'**
  String get cozyBaseBuildHintSelected;

  /// No description provided for @cozyBaseFlip.
  ///
  /// In zh, this message translates to:
  /// **'切换朝向'**
  String get cozyBaseFlip;

  /// No description provided for @cozyBaseOverlayUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'请在应用基地中使用此入口'**
  String get cozyBaseOverlayUnavailable;

  /// No description provided for @cozyBaseArchiveUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'请从应用底部导航前往足迹'**
  String get cozyBaseArchiveUnavailable;

  /// No description provided for @cozyBaseExploreUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'请从底部导航选择探索'**
  String get cozyBaseExploreUnavailable;

  /// No description provided for @cozyBaseFocusUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'请从底部导航回到旅程开始专注'**
  String get cozyBaseFocusUnavailable;

  /// No description provided for @cozyBaseResetConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认卧室布局？'**
  String get cozyBaseResetConfirmTitle;

  /// No description provided for @cozyBaseResetConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'当前家具位置、朝向和台灯状态将恢复为初始值。'**
  String get cozyBaseResetConfirmBody;

  /// No description provided for @cozyBaseResetConfirmAction.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get cozyBaseResetConfirmAction;

  /// No description provided for @cozyWardrobeTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的衣柜'**
  String get cozyWardrobeTitle;

  /// No description provided for @cozyWardrobeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'实时预览 · 换装后自动同步回卧室'**
  String get cozyWardrobeSubtitle;

  /// No description provided for @cozyWardrobeCategoryLabel.
  ///
  /// In zh, this message translates to:
  /// **'服饰分类'**
  String get cozyWardrobeCategoryLabel;

  /// No description provided for @cozyWardrobeCategoryHat.
  ///
  /// In zh, this message translates to:
  /// **'帽子'**
  String get cozyWardrobeCategoryHat;

  /// No description provided for @cozyWardrobeCategoryHair.
  ///
  /// In zh, this message translates to:
  /// **'发型'**
  String get cozyWardrobeCategoryHair;

  /// No description provided for @cozyWardrobeCategoryTop.
  ///
  /// In zh, this message translates to:
  /// **'上衣'**
  String get cozyWardrobeCategoryTop;

  /// No description provided for @cozyWardrobeCategoryBottom.
  ///
  /// In zh, this message translates to:
  /// **'下装'**
  String get cozyWardrobeCategoryBottom;

  /// No description provided for @cozyWardrobeWearing.
  ///
  /// In zh, this message translates to:
  /// **'{name}，已穿戴'**
  String cozyWardrobeWearing(String name);

  /// No description provided for @cozyWardrobeEquipped.
  ///
  /// In zh, this message translates to:
  /// **'已换上{name}'**
  String cozyWardrobeEquipped(String name);

  /// No description provided for @cozyWardrobeUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'换装失败，请重试'**
  String get cozyWardrobeUpdateFailed;

  /// No description provided for @cozyWardrobeLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'服饰加载失败'**
  String get cozyWardrobeLoadFailed;

  /// No description provided for @cozyBaseRecentTitle.
  ///
  /// In zh, this message translates to:
  /// **'最近拾光'**
  String get cozyBaseRecentTitle;

  /// No description provided for @cozyBaseCollectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的陈列'**
  String get cozyBaseCollectionTitle;

  /// No description provided for @cozyBaseCollectionBook.
  ///
  /// In zh, this message translates to:
  /// **'收藏册'**
  String get cozyBaseCollectionBook;

  /// No description provided for @cozyBaseArchiveFooter.
  ///
  /// In zh, this message translates to:
  /// **'完整旅程记录请前往「足迹」'**
  String get cozyBaseArchiveFooter;

  /// No description provided for @cozyBaseRecentEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有带回旅程内容'**
  String get cozyBaseRecentEmptyTitle;

  /// No description provided for @cozyBaseRecentEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'完成一次专注，日记、照片和奇遇会出现在这里。'**
  String get cozyBaseRecentEmptyBody;

  /// No description provided for @cozyBaseMetricSouvenir.
  ///
  /// In zh, this message translates to:
  /// **'纪念品'**
  String get cozyBaseMetricSouvenir;

  /// No description provided for @cozyBaseUnitSouvenir.
  ///
  /// In zh, this message translates to:
  /// **'枚'**
  String get cozyBaseUnitSouvenir;

  /// No description provided for @cozyBaseNoteSouvenir.
  ///
  /// In zh, this message translates to:
  /// **'完成路线后获得'**
  String get cozyBaseNoteSouvenir;

  /// No description provided for @cozyBaseMetricEncounter.
  ///
  /// In zh, this message translates to:
  /// **'奇遇明信片'**
  String get cozyBaseMetricEncounter;

  /// No description provided for @cozyBaseUnitEncounter.
  ///
  /// In zh, this message translates to:
  /// **'张'**
  String get cozyBaseUnitEncounter;

  /// No description provided for @cozyBaseNoteEncounter.
  ///
  /// In zh, this message translates to:
  /// **'沿途遇见的风景'**
  String get cozyBaseNoteEncounter;

  /// No description provided for @cozyBaseMetricAchievement.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get cozyBaseMetricAchievement;

  /// No description provided for @cozyBaseNoteAchievement.
  ///
  /// In zh, this message translates to:
  /// **'每一步都有回响'**
  String get cozyBaseNoteAchievement;

  /// No description provided for @cozyBaseMetricPhotoJournal.
  ///
  /// In zh, this message translates to:
  /// **'照片与手账'**
  String get cozyBaseMetricPhotoJournal;

  /// No description provided for @cozyBasePhotoJournalUnit.
  ///
  /// In zh, this message translates to:
  /// **'张 · {count} 篇'**
  String cozyBasePhotoJournalUnit(int count);

  /// No description provided for @cozyBaseNotePhotoJournal.
  ///
  /// In zh, this message translates to:
  /// **'在足迹中查看全部'**
  String get cozyBaseNotePhotoJournal;

  /// No description provided for @cozyBaseFirstTrail.
  ///
  /// In zh, this message translates to:
  /// **'去选一条路线'**
  String get cozyBaseFirstTrail;

  /// No description provided for @cozyBaseStartFocus.
  ///
  /// In zh, this message translates to:
  /// **'开始今日专注'**
  String get cozyBaseStartFocus;

  /// No description provided for @cozyBasePanelCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起最近拾光与陈列面板'**
  String get cozyBasePanelCollapse;

  /// No description provided for @cozyBasePanelExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开最近拾光与陈列面板'**
  String get cozyBasePanelExpand;

  /// No description provided for @cozyBaseRecentDateUnknown.
  ///
  /// In zh, this message translates to:
  /// **'时间待补充'**
  String get cozyBaseRecentDateUnknown;

  /// No description provided for @cozyBaseRecentSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{kind}：{title}，{date}'**
  String cozyBaseRecentSemantics(String kind, String title, String date);

  /// No description provided for @cozyBaseRecentFallbackRoute.
  ///
  /// In zh, this message translates to:
  /// **'旅程收藏'**
  String get cozyBaseRecentFallbackRoute;

  /// No description provided for @cozyBaseLoadPartial.
  ///
  /// In zh, this message translates to:
  /// **'部分旅程内容暂未加载，已显示现有收藏。'**
  String get cozyBaseLoadPartial;

  /// No description provided for @cozyBaseRecentJournal.
  ///
  /// In zh, this message translates to:
  /// **'旅程手账'**
  String get cozyBaseRecentJournal;

  /// No description provided for @cozyBaseRecentPhoto.
  ///
  /// In zh, this message translates to:
  /// **'沿途照片'**
  String get cozyBaseRecentPhoto;

  /// No description provided for @cozyMenuTitle.
  ///
  /// In zh, this message translates to:
  /// **'卧室基地快捷入口'**
  String get cozyMenuTitle;

  /// No description provided for @cozyMenuSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'CozyRoom 卧室功能与 FocusTrail 原有基地能力都从这里进入。'**
  String get cozyMenuSubtitle;

  /// No description provided for @cozyMenuSectionCozy.
  ///
  /// In zh, this message translates to:
  /// **'我的卧室'**
  String get cozyMenuSectionCozy;

  /// No description provided for @cozyMenuWardrobeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'更换发型、帽子与穿搭'**
  String get cozyMenuWardrobeSubtitle;

  /// No description provided for @cozyMenuCollectiblesSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'查看珍藏或解锁收集品'**
  String get cozyMenuCollectiblesSubtitle;

  /// No description provided for @cozyMenuDiarySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'记录今日小确幸'**
  String get cozyMenuDiarySubtitle;

  /// No description provided for @cozyMenuFurnitureTitle.
  ///
  /// In zh, this message translates to:
  /// **'家具列表'**
  String get cozyMenuFurnitureTitle;

  /// No description provided for @cozyMenuFurnitureSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'键盘与屏幕阅读器快捷入口'**
  String get cozyMenuFurnitureSubtitle;

  /// No description provided for @cozyMenuResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认卧室布局'**
  String get cozyMenuResetTitle;

  /// No description provided for @cozyMenuResetSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'将所有家具放回初始位置'**
  String get cozyMenuResetSubtitle;

  /// No description provided for @cozyMenuSectionTrail.
  ///
  /// In zh, this message translates to:
  /// **'FocusTrail 基地能力'**
  String get cozyMenuSectionTrail;

  /// No description provided for @cozyMenuJournalSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'旅程中的文字记录'**
  String get cozyMenuJournalSubtitle;

  /// No description provided for @cozyMenuPhotoTitle.
  ///
  /// In zh, this message translates to:
  /// **'旅途照片'**
  String get cozyMenuPhotoTitle;

  /// No description provided for @cozyMenuPhotoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'足迹里的旅途照片'**
  String get cozyMenuPhotoSubtitle;

  /// No description provided for @cozyMenuSouvenirTitle.
  ///
  /// In zh, this message translates to:
  /// **'纪念品收藏册'**
  String get cozyMenuSouvenirTitle;

  /// No description provided for @cozyMenuSouvenirSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'路线完成后的收藏'**
  String get cozyMenuSouvenirSubtitle;

  /// No description provided for @cozyMenuEncounterTitle.
  ///
  /// In zh, this message translates to:
  /// **'奇遇明信片册'**
  String get cozyMenuEncounterTitle;

  /// No description provided for @cozyMenuEncounterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'沿途野生物与风景奇遇'**
  String get cozyMenuEncounterSubtitle;

  /// No description provided for @cozyMenuAchievementTitle.
  ///
  /// In zh, this message translates to:
  /// **'成就图鉴'**
  String get cozyMenuAchievementTitle;

  /// No description provided for @cozyMenuAchievementSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'专注与旅程成就'**
  String get cozyMenuAchievementSubtitle;

  /// No description provided for @cozyMenuHandbookTitle.
  ///
  /// In zh, this message translates to:
  /// **'基地档案'**
  String get cozyMenuHandbookTitle;

  /// No description provided for @cozyMenuHandbookSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'昵称、累计专注、里程与基地等级'**
  String get cozyMenuHandbookSubtitle;

  /// No description provided for @cozyMenuArchiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'足迹档案'**
  String get cozyMenuArchiveTitle;

  /// No description provided for @cozyMenuArchiveSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'关闭菜单后前往足迹 Tab'**
  String get cozyMenuArchiveSubtitle;

  /// No description provided for @cozyMenuShowLabels.
  ///
  /// In zh, this message translates to:
  /// **'显示家具标签'**
  String get cozyMenuShowLabels;

  /// No description provided for @cozyMenuShowLabelsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'在场景中显示家具名称'**
  String get cozyMenuShowLabelsSubtitle;

  /// No description provided for @cozyMenuFurniturePosition.
  ///
  /// In zh, this message translates to:
  /// **'位置 {x}, {y}'**
  String cozyMenuFurniturePosition(int x, int y);

  /// No description provided for @cozyDiaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'生活日记'**
  String get cozyDiaryTitle;

  /// No description provided for @cozyDiarySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'生活随记与山行日记 · 只读合并展示'**
  String get cozyDiarySubtitle;

  /// No description provided for @cozyDiaryTrail.
  ///
  /// In zh, this message translates to:
  /// **'山行日记'**
  String get cozyDiaryTrail;

  /// No description provided for @cozyDiaryLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'日记加载失败'**
  String get cozyDiaryLoadFailed;

  /// No description provided for @cozyDiaryWriteNew.
  ///
  /// In zh, this message translates to:
  /// **'写一篇生活日记'**
  String get cozyDiaryWriteNew;

  /// No description provided for @cozyDiaryFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get cozyDiaryFilterAll;

  /// No description provided for @cozyDiaryAllRoutes.
  ///
  /// In zh, this message translates to:
  /// **'全部路线'**
  String get cozyDiaryAllRoutes;

  /// No description provided for @cozyDiaryDateUnknown.
  ///
  /// In zh, this message translates to:
  /// **'日期未知'**
  String get cozyDiaryDateUnknown;

  /// No description provided for @cozyDiaryReadOnlyNote.
  ///
  /// In zh, this message translates to:
  /// **'山行日记为只读展示，请在山行日记原页面管理。'**
  String get cozyDiaryReadOnlyNote;

  /// No description provided for @cozyDiaryNewTitle.
  ///
  /// In zh, this message translates to:
  /// **'记一篇新日记'**
  String get cozyDiaryNewTitle;

  /// No description provided for @cozyDiaryEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑日记'**
  String get cozyDiaryEditTitle;

  /// No description provided for @cozyDiaryEditorSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'正文不能为空，标题留空会自动命名为“无题随记”'**
  String get cozyDiaryEditorSubtitle;

  /// No description provided for @cozyDiaryFieldTitle.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get cozyDiaryFieldTitle;

  /// No description provided for @cozyDiaryTitlePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'无题随记'**
  String get cozyDiaryTitlePlaceholder;

  /// No description provided for @cozyDiaryFieldContent.
  ///
  /// In zh, this message translates to:
  /// **'今天发生了什么'**
  String get cozyDiaryFieldContent;

  /// No description provided for @cozyDiaryContentPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'写下此刻想留住的小事…'**
  String get cozyDiaryContentPlaceholder;

  /// No description provided for @cozyDiarySave.
  ///
  /// In zh, this message translates to:
  /// **'保存日记'**
  String get cozyDiarySave;

  /// No description provided for @cozyDiarySaveHint.
  ///
  /// In zh, this message translates to:
  /// **'请先写下正文再保存'**
  String get cozyDiarySaveHint;

  /// No description provided for @cozyDiarySavedToast.
  ///
  /// In zh, this message translates to:
  /// **'日记已保存'**
  String get cozyDiarySavedToast;

  /// No description provided for @cozyDiaryUpdatedToast.
  ///
  /// In zh, this message translates to:
  /// **'日记已更新'**
  String get cozyDiaryUpdatedToast;

  /// No description provided for @cozyDiarySaveFailedToast.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get cozyDiarySaveFailedToast;

  /// No description provided for @cozyDiaryDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这篇日记？'**
  String get cozyDiaryDeleteConfirmTitle;

  /// No description provided for @cozyDiaryDeleteConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'“{title}”删除后无法恢复。'**
  String cozyDiaryDeleteConfirmBody(String title);

  /// No description provided for @cozyDiaryDeletedToast.
  ///
  /// In zh, this message translates to:
  /// **'日记已删除'**
  String get cozyDiaryDeletedToast;

  /// No description provided for @cozyDiaryDeleteFailedToast.
  ///
  /// In zh, this message translates to:
  /// **'删除失败，请重试'**
  String get cozyDiaryDeleteFailedToast;

  /// No description provided for @cozyDiaryEmptyTrailTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有山行日记'**
  String get cozyDiaryEmptyTrailTitle;

  /// No description provided for @cozyDiaryEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'这一栏还没有日记'**
  String get cozyDiaryEmptyTitle;

  /// No description provided for @cozyDiaryEmptyTrailBody.
  ///
  /// In zh, this message translates to:
  /// **'在山行日记原页面记录专注旅程'**
  String get cozyDiaryEmptyTrailBody;

  /// No description provided for @cozyDiaryEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'写下今天发生在小屋的故事吧'**
  String get cozyDiaryEmptyBody;

  /// No description provided for @cozyDiaryWriteShort.
  ///
  /// In zh, this message translates to:
  /// **'写日记'**
  String get cozyDiaryWriteShort;

  /// No description provided for @cozyDiaryCozyCardSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{title}，{mood}，编辑生活日记'**
  String cozyDiaryCozyCardSemantics(String title, String mood);

  /// No description provided for @cozyDiaryTrailCardSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{title}，山行日记，{mood}，只读'**
  String cozyDiaryTrailCardSemantics(String title, String mood);

  /// No description provided for @cozyDiaryDeleteLabel.
  ///
  /// In zh, this message translates to:
  /// **'删除{title}'**
  String cozyDiaryDeleteLabel(String title);

  /// No description provided for @cozyDiaryMoodHappy.
  ///
  /// In zh, this message translates to:
  /// **'开心'**
  String get cozyDiaryMoodHappy;

  /// No description provided for @cozyDiaryMoodCalm.
  ///
  /// In zh, this message translates to:
  /// **'平静'**
  String get cozyDiaryMoodCalm;

  /// No description provided for @cozyDiaryMoodInspired.
  ///
  /// In zh, this message translates to:
  /// **'灵感'**
  String get cozyDiaryMoodInspired;

  /// No description provided for @cozyDiaryMoodJoy.
  ///
  /// In zh, this message translates to:
  /// **'小确幸'**
  String get cozyDiaryMoodJoy;

  /// No description provided for @mapOfflineIllustration.
  ///
  /// In zh, this message translates to:
  /// **'地图离线示意 · 轨迹与计时正常运行'**
  String get mapOfflineIllustration;

  /// No description provided for @mapOfflineMode.
  ///
  /// In zh, this message translates to:
  /// **'地图离线模式 · 轨迹与计时正常运行'**
  String get mapOfflineMode;

  /// No description provided for @mapGlobalOverview.
  ///
  /// In zh, this message translates to:
  /// **'全球全览'**
  String get mapGlobalOverview;

  /// No description provided for @mapZoomIn.
  ///
  /// In zh, this message translates to:
  /// **'放大地图'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In zh, this message translates to:
  /// **'缩小地图'**
  String get mapZoomOut;

  /// No description provided for @mapTeammateLabelResting.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 休息'**
  String mapTeammateLabelResting(String name);

  /// No description provided for @mapTeammateLabelOffline.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 离线'**
  String mapTeammateLabelOffline(String name);

  /// No description provided for @mapTeammateLabelJoined.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 刚加入'**
  String mapTeammateLabelJoined(String name);

  /// No description provided for @mapRegionChina.
  ///
  /// In zh, this message translates to:
  /// **'中国'**
  String get mapRegionChina;

  /// No description provided for @mapRegionJapan.
  ///
  /// In zh, this message translates to:
  /// **'日本'**
  String get mapRegionJapan;

  /// No description provided for @mapRegionNorthAmerica.
  ///
  /// In zh, this message translates to:
  /// **'北美'**
  String get mapRegionNorthAmerica;

  /// No description provided for @mapRegionEurope.
  ///
  /// In zh, this message translates to:
  /// **'欧洲'**
  String get mapRegionEurope;

  /// No description provided for @mapRegionOceania.
  ///
  /// In zh, this message translates to:
  /// **'大洋洲'**
  String get mapRegionOceania;

  /// No description provided for @mapRegionSouthAmerica.
  ///
  /// In zh, this message translates to:
  /// **'南美'**
  String get mapRegionSouthAmerica;

  /// No description provided for @mapRegionAfrica.
  ///
  /// In zh, this message translates to:
  /// **'非洲'**
  String get mapRegionAfrica;

  /// No description provided for @mapRegionHimalaya.
  ///
  /// In zh, this message translates to:
  /// **'喜马拉雅'**
  String get mapRegionHimalaya;

  /// No description provided for @partyAvatarSemantics.
  ///
  /// In zh, this message translates to:
  /// **'徒步小人'**
  String get partyAvatarSemantics;

  /// No description provided for @posterPartyLabel.
  ///
  /// In zh, this message translates to:
  /// **'结伴合影 · PARTY TREK'**
  String get posterPartyLabel;

  /// No description provided for @posterPartyMeta.
  ///
  /// In zh, this message translates to:
  /// **'{date}  ·  {count} 人同行  ·  {km}km'**
  String posterPartyMeta(String date, int count, String km);

  /// No description provided for @posterPartyProgress.
  ///
  /// In zh, this message translates to:
  /// **'队伍总里程 · 队伍进度 {pct}%'**
  String posterPartyProgress(String pct);

  /// No description provided for @posterPartyFooter.
  ///
  /// In zh, this message translates to:
  /// **'今天，你们一起走了 {distance}'**
  String posterPartyFooter(String distance);

  /// No description provided for @posterPartyFailed.
  ///
  /// In zh, this message translates to:
  /// **'结伴合影生成失败'**
  String get posterPartyFailed;

  /// No description provided for @posterPostcardCollector.
  ///
  /// In zh, this message translates to:
  /// **'采集者：{nickname}'**
  String posterPostcardCollector(String nickname);

  /// No description provided for @posterDateYmd.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月{day}日'**
  String posterDateYmd(int year, int month, int day);

  /// No description provided for @posterPostcardFailed.
  ///
  /// In zh, this message translates to:
  /// **'明信片生成失败'**
  String get posterPostcardFailed;

  /// No description provided for @posterShareFocus.
  ///
  /// In zh, this message translates to:
  /// **'有效专注 {minutes} 分钟 · 路线总进度 {pct}%'**
  String posterShareFocus(int minutes, String pct);

  /// No description provided for @posterShareFailed.
  ///
  /// In zh, this message translates to:
  /// **'海报生成失败'**
  String get posterShareFailed;

  /// No description provided for @posterElevationTitle.
  ///
  /// In zh, this message translates to:
  /// **'海拔剖面 · {min}m – {max}m'**
  String posterElevationTitle(int min, int max);

  /// No description provided for @posterElevationGain.
  ///
  /// In zh, this message translates to:
  /// **'+{gain}m 爬升'**
  String posterElevationGain(int gain);

  /// No description provided for @cozyCollectibleRocketName.
  ///
  /// In zh, this message translates to:
  /// **'低多边形火箭'**
  String get cozyCollectibleRocketName;

  /// No description provided for @cozyCollectibleRocketCategory.
  ///
  /// In zh, this message translates to:
  /// **'桌面摆件'**
  String get cozyCollectibleRocketCategory;

  /// No description provided for @cozyCollectibleRocketDescription.
  ///
  /// In zh, this message translates to:
  /// **'红白配色几何小火箭，放在抽屉第一格的童年梦。'**
  String get cozyCollectibleRocketDescription;

  /// No description provided for @cozyCollectibleCatName.
  ///
  /// In zh, this message translates to:
  /// **'几何招财猫'**
  String get cozyCollectibleCatName;

  /// No description provided for @cozyCollectibleCatCategory.
  ///
  /// In zh, this message translates to:
  /// **'幸运好物'**
  String get cozyCollectibleCatCategory;

  /// No description provided for @cozyCollectibleCatDescription.
  ///
  /// In zh, this message translates to:
  /// **'用六个三角面拼出的奶白小猫，总在安静地看着卧室。'**
  String get cozyCollectibleCatDescription;

  /// No description provided for @cozyCollectibleVinylName.
  ///
  /// In zh, this message translates to:
  /// **'晴空黑胶唱片'**
  String get cozyCollectibleVinylName;

  /// No description provided for @cozyCollectibleVinylCategory.
  ///
  /// In zh, this message translates to:
  /// **'音乐记忆'**
  String get cozyCollectibleVinylCategory;

  /// No description provided for @cozyCollectibleVinylDescription.
  ///
  /// In zh, this message translates to:
  /// **'封套印着斜 45° 的海浪线条，适合夜晚配着台灯聆听。'**
  String get cozyCollectibleVinylDescription;

  /// No description provided for @cozyCollectibleCameraName.
  ///
  /// In zh, this message translates to:
  /// **'复古胶片机'**
  String get cozyCollectibleCameraName;

  /// No description provided for @cozyCollectibleCameraCategory.
  ///
  /// In zh, this message translates to:
  /// **'旅行纪念'**
  String get cozyCollectibleCameraCategory;

  /// No description provided for @cozyCollectibleCameraDescription.
  ///
  /// In zh, this message translates to:
  /// **'珊瑚橙蒙皮的低多边形小相机，记录生活里的好天气。'**
  String get cozyCollectibleCameraDescription;

  /// No description provided for @cozyCollectibleGlobeName.
  ///
  /// In zh, this message translates to:
  /// **'水晶雪花球'**
  String get cozyCollectibleGlobeName;

  /// No description provided for @cozyCollectibleGlobeCategory.
  ///
  /// In zh, this message translates to:
  /// **'奇趣小物'**
  String get cozyCollectibleGlobeCategory;

  /// No description provided for @cozyCollectibleGlobeDescription.
  ///
  /// In zh, this message translates to:
  /// **'摇一摇就会飘起几何雪花的小玻璃球。'**
  String get cozyCollectibleGlobeDescription;

  /// No description provided for @cozyCollectibleTrophyName.
  ///
  /// In zh, this message translates to:
  /// **'阳光小金杯'**
  String get cozyCollectibleTrophyName;

  /// No description provided for @cozyCollectibleTrophyCategory.
  ///
  /// In zh, this message translates to:
  /// **'成就徽章'**
  String get cozyCollectibleTrophyCategory;

  /// No description provided for @cozyCollectibleTrophyDescription.
  ///
  /// In zh, this message translates to:
  /// **'送给每天认真记录心情和打理小屋的你。'**
  String get cozyCollectibleTrophyDescription;

  /// No description provided for @cozyCollectibleCactusName.
  ///
  /// In zh, this message translates to:
  /// **'迷你仙人掌'**
  String get cozyCollectibleCactusName;

  /// No description provided for @cozyCollectibleCactusCategory.
  ///
  /// In zh, this message translates to:
  /// **'植物标本'**
  String get cozyCollectibleCactusCategory;

  /// No description provided for @cozyCollectibleCactusDescription.
  ///
  /// In zh, this message translates to:
  /// **'陶土盆里的低多边形小刺球，几乎不用浇水。'**
  String get cozyCollectibleCactusDescription;

  /// No description provided for @cozyCollectibleCompassName.
  ///
  /// In zh, this message translates to:
  /// **'黄铜指南针'**
  String get cozyCollectibleCompassName;

  /// No description provided for @cozyCollectibleCompassCategory.
  ///
  /// In zh, this message translates to:
  /// **'探险收藏'**
  String get cozyCollectibleCompassCategory;

  /// No description provided for @cozyCollectibleCompassDescription.
  ///
  /// In zh, this message translates to:
  /// **'无论走到哪里，指针总会带你回到舒适的小窝。'**
  String get cozyCollectibleCompassDescription;

  /// No description provided for @cozyOutfitHatNone.
  ///
  /// In zh, this message translates to:
  /// **'无帽子'**
  String get cozyOutfitHatNone;

  /// No description provided for @cozyOutfitHatBeanieCoral.
  ///
  /// In zh, this message translates to:
  /// **'珊瑚毛线帽'**
  String get cozyOutfitHatBeanieCoral;

  /// No description provided for @cozyOutfitHatCapSky.
  ///
  /// In zh, this message translates to:
  /// **'晴空棒球帽'**
  String get cozyOutfitHatCapSky;

  /// No description provided for @cozyOutfitHatCrownGold.
  ///
  /// In zh, this message translates to:
  /// **'迷你小皇冠'**
  String get cozyOutfitHatCrownGold;

  /// No description provided for @cozyOutfitHatBeretMint.
  ///
  /// In zh, this message translates to:
  /// **'薄荷贝雷帽'**
  String get cozyOutfitHatBeretMint;

  /// No description provided for @cozyOutfitHairBobBrown.
  ///
  /// In zh, this message translates to:
  /// **'栗棕短发'**
  String get cozyOutfitHairBobBrown;

  /// No description provided for @cozyOutfitHairSunnyBlonde.
  ///
  /// In zh, this message translates to:
  /// **'暖阳金发'**
  String get cozyOutfitHairSunnyBlonde;

  /// No description provided for @cozyOutfitHairInkBlack.
  ///
  /// In zh, this message translates to:
  /// **'乌黑碎发'**
  String get cozyOutfitHairInkBlack;

  /// No description provided for @cozyOutfitHairBerryPink.
  ///
  /// In zh, this message translates to:
  /// **'莓果粉发'**
  String get cozyOutfitHairBerryPink;

  /// No description provided for @cozyOutfitTopCoral.
  ///
  /// In zh, this message translates to:
  /// **'活力珊瑚橙'**
  String get cozyOutfitTopCoral;

  /// No description provided for @cozyOutfitTopSky.
  ///
  /// In zh, this message translates to:
  /// **'晴空蓝卫衣'**
  String get cozyOutfitTopSky;

  /// No description provided for @cozyOutfitTopSunny.
  ///
  /// In zh, this message translates to:
  /// **'柠檬奶黄衫'**
  String get cozyOutfitTopSunny;

  /// No description provided for @cozyOutfitTopMint.
  ///
  /// In zh, this message translates to:
  /// **'清新薄荷绿'**
  String get cozyOutfitTopMint;

  /// No description provided for @cozyOutfitTopLavender.
  ///
  /// In zh, this message translates to:
  /// **'香芋紫针织'**
  String get cozyOutfitTopLavender;

  /// No description provided for @cozyOutfitBottomDenim.
  ///
  /// In zh, this message translates to:
  /// **'经典牛仔蓝'**
  String get cozyOutfitBottomDenim;

  /// No description provided for @cozyOutfitBottomCharcoal.
  ///
  /// In zh, this message translates to:
  /// **'极简炭灰裤'**
  String get cozyOutfitBottomCharcoal;

  /// No description provided for @cozyOutfitBottomKhaki.
  ///
  /// In zh, this message translates to:
  /// **'暖沙卡其裤'**
  String get cozyOutfitBottomKhaki;

  /// No description provided for @cozyOutfitBottomCream.
  ///
  /// In zh, this message translates to:
  /// **'奶油白长裤'**
  String get cozyOutfitBottomCream;

  /// No description provided for @planReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'🌿 该出发了 · {tag}'**
  String planReminderTitle(String tag);

  /// No description provided for @planReminderBody.
  ///
  /// In zh, this message translates to:
  /// **'{tag} · {minutes} 分钟，点按开始专注。'**
  String planReminderBody(String tag, int minutes);

  /// No description provided for @cozyDiaryUntitled.
  ///
  /// In zh, this message translates to:
  /// **'无题随记'**
  String get cozyDiaryUntitled;

  /// No description provided for @focusMomentWhisper.
  ///
  /// In zh, this message translates to:
  /// **'在{place}停了一会儿 · 拍下一张，记了几行（结束后可看）'**
  String focusMomentWhisper(String place);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'XA':
            return AppLocalizationsZhXa();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
