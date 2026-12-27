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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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

  /// No description provided for @tabJournal.
  ///
  /// In zh, this message translates to:
  /// **'旅记'**
  String get tabJournal;

  /// No description provided for @journalHubTitle.
  ///
  /// In zh, this message translates to:
  /// **'拾光旅记'**
  String get journalHubTitle;

  /// No description provided for @journalSectionPages.
  ///
  /// In zh, this message translates to:
  /// **'手账本 ({count})'**
  String journalSectionPages(int count);

  /// No description provided for @journalSectionAchievements.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get journalSectionAchievements;

  /// No description provided for @journalCreate.
  ///
  /// In zh, this message translates to:
  /// **'创作'**
  String get journalCreate;

  /// No description provided for @journalContinueDraft.
  ///
  /// In zh, this message translates to:
  /// **'继续草稿'**
  String get journalContinueDraft;

  /// No description provided for @journalNewPage.
  ///
  /// In zh, this message translates to:
  /// **'新建一页'**
  String get journalNewPage;

  /// No description provided for @journalEditPage.
  ///
  /// In zh, this message translates to:
  /// **'编辑此页'**
  String get journalEditPage;

  /// No description provided for @journalDeletePage.
  ///
  /// In zh, this message translates to:
  /// **'删除当前页'**
  String get journalDeletePage;

  /// No description provided for @journalDeletePageTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这页手账？'**
  String get journalDeletePageTitle;

  /// No description provided for @journalDeletePageMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复，已获得的成就与创作累计会保留。'**
  String get journalDeletePageMessage;

  /// No description provided for @journalSaving.
  ///
  /// In zh, this message translates to:
  /// **'保存中'**
  String get journalSaving;

  /// No description provided for @journalSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get journalSave;

  /// No description provided for @journalSaved.
  ///
  /// In zh, this message translates to:
  /// **'已收录至总手账本'**
  String get journalSaved;

  /// No description provided for @journalSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get journalSaveFailed;

  /// No description provided for @journalDraftSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'草稿保存失败，请检查存储空间'**
  String get journalDraftSaveFailed;

  /// No description provided for @journalDiscardTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃未保存的修改？'**
  String get journalDiscardTitle;

  /// No description provided for @journalDiscardMessage.
  ///
  /// In zh, this message translates to:
  /// **'离开前可以先保存到总手账本；放弃后仍保留自动草稿直到下次保存。'**
  String get journalDiscardMessage;

  /// No description provided for @journalDiscard.
  ///
  /// In zh, this message translates to:
  /// **'放弃修改'**
  String get journalDiscard;

  /// No description provided for @journalContinueEditing.
  ///
  /// In zh, this message translates to:
  /// **'继续编辑'**
  String get journalContinueEditing;

  /// No description provided for @journalUndo.
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get journalUndo;

  /// No description provided for @journalRedo.
  ///
  /// In zh, this message translates to:
  /// **'重做'**
  String get journalRedo;

  /// No description provided for @journalNoPages.
  ///
  /// In zh, this message translates to:
  /// **'还没有已保存的手账页'**
  String get journalNoPages;

  /// No description provided for @journalPageCounter.
  ///
  /// In zh, this message translates to:
  /// **'{current} / {total}'**
  String journalPageCounter(int current, int total);

  /// No description provided for @journalPreviousPage.
  ///
  /// In zh, this message translates to:
  /// **'上一页'**
  String get journalPreviousPage;

  /// No description provided for @journalNextPage.
  ///
  /// In zh, this message translates to:
  /// **'下一页'**
  String get journalNextPage;

  /// No description provided for @journalToolTrip.
  ///
  /// In zh, this message translates to:
  /// **'旅途'**
  String get journalToolTrip;

  /// No description provided for @journalToolTemplate.
  ///
  /// In zh, this message translates to:
  /// **'换版'**
  String get journalToolTemplate;

  /// No description provided for @journalToolSticker.
  ///
  /// In zh, this message translates to:
  /// **'图贴'**
  String get journalToolSticker;

  /// No description provided for @journalToolFrame.
  ///
  /// In zh, this message translates to:
  /// **'相框'**
  String get journalToolFrame;

  /// No description provided for @journalToolBrush.
  ///
  /// In zh, this message translates to:
  /// **'画笔'**
  String get journalToolBrush;

  /// No description provided for @journalToolStyle.
  ///
  /// In zh, this message translates to:
  /// **'样式'**
  String get journalToolStyle;

  /// No description provided for @journalSelectRoute.
  ///
  /// In zh, this message translates to:
  /// **'选择旅途'**
  String get journalSelectRoute;

  /// No description provided for @journalRoutePending.
  ///
  /// In zh, this message translates to:
  /// **'待出发'**
  String get journalRoutePending;

  /// No description provided for @journalRemix.
  ///
  /// In zh, this message translates to:
  /// **'随机整理'**
  String get journalRemix;

  /// No description provided for @journalSameLayoutCycle.
  ///
  /// In zh, this message translates to:
  /// **'同版换风'**
  String get journalSameLayoutCycle;

  /// No description provided for @journalStyleVariantCount.
  ///
  /// In zh, this message translates to:
  /// **'样式 {current}/3'**
  String journalStyleVariantCount(int current);

  /// No description provided for @journalGenreMapGuide.
  ///
  /// In zh, this message translates to:
  /// **'导览地图'**
  String get journalGenreMapGuide;

  /// No description provided for @journalGenreEditorial.
  ///
  /// In zh, this message translates to:
  /// **'杂志极简'**
  String get journalGenreEditorial;

  /// No description provided for @journalGenreFilm.
  ///
  /// In zh, this message translates to:
  /// **'胶片复古'**
  String get journalGenreFilm;

  /// No description provided for @journalGenreScrapbook.
  ///
  /// In zh, this message translates to:
  /// **'手账拼贴'**
  String get journalGenreScrapbook;

  /// No description provided for @journalPhotoCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'{count}图'**
  String journalPhotoCountUnit(int count);

  /// No description provided for @journalHasMapBadge.
  ///
  /// In zh, this message translates to:
  /// **'地图'**
  String get journalHasMapBadge;

  /// No description provided for @journalPaper.
  ///
  /// In zh, this message translates to:
  /// **'纸张'**
  String get journalPaper;

  /// No description provided for @journalFrame.
  ///
  /// In zh, this message translates to:
  /// **'相框'**
  String get journalFrame;

  /// No description provided for @journalRotateLeft.
  ///
  /// In zh, this message translates to:
  /// **'向左旋转'**
  String get journalRotateLeft;

  /// No description provided for @journalRotateRight.
  ///
  /// In zh, this message translates to:
  /// **'向右旋转'**
  String get journalRotateRight;

  /// No description provided for @journalLayerUp.
  ///
  /// In zh, this message translates to:
  /// **'图层上移'**
  String get journalLayerUp;

  /// No description provided for @journalLayerDown.
  ///
  /// In zh, this message translates to:
  /// **'图层下移'**
  String get journalLayerDown;

  /// No description provided for @journalDeleteElement.
  ///
  /// In zh, this message translates to:
  /// **'删除元素'**
  String get journalDeleteElement;

  /// No description provided for @journalEditText.
  ///
  /// In zh, this message translates to:
  /// **'编辑文字'**
  String get journalEditText;

  /// No description provided for @journalTextTitle.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get journalTextTitle;

  /// No description provided for @journalTextSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'副标题'**
  String get journalTextSubtitle;

  /// No description provided for @journalTextBody.
  ///
  /// In zh, this message translates to:
  /// **'正文'**
  String get journalTextBody;

  /// No description provided for @journalTextCaption.
  ///
  /// In zh, this message translates to:
  /// **'文字内容'**
  String get journalTextCaption;

  /// No description provided for @journalTextMeta.
  ///
  /// In zh, this message translates to:
  /// **'小字 / 时间地点'**
  String get journalTextMeta;

  /// No description provided for @journalHeading.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get journalHeading;

  /// No description provided for @journalOk.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get journalOk;

  /// No description provided for @journalBrushPen.
  ///
  /// In zh, this message translates to:
  /// **'普通笔'**
  String get journalBrushPen;

  /// No description provided for @journalBrushHighlighter.
  ///
  /// In zh, this message translates to:
  /// **'荧光笔'**
  String get journalBrushHighlighter;

  /// No description provided for @journalBrushUndo.
  ///
  /// In zh, this message translates to:
  /// **'撤销上一笔'**
  String get journalBrushUndo;

  /// No description provided for @journalBrushClear.
  ///
  /// In zh, this message translates to:
  /// **'清空笔迹'**
  String get journalBrushClear;

  /// No description provided for @journalPhotos.
  ///
  /// In zh, this message translates to:
  /// **'路线图片'**
  String get journalPhotos;

  /// No description provided for @journalRouteImageHint.
  ///
  /// In zh, this message translates to:
  /// **'以下为路线资料图片，不是本次实拍'**
  String get journalRouteImageHint;

  /// No description provided for @journalReplacePhoto.
  ///
  /// In zh, this message translates to:
  /// **'替换照片'**
  String get journalReplacePhoto;

  /// No description provided for @journalAddPhoto.
  ///
  /// In zh, this message translates to:
  /// **'添加照片'**
  String get journalAddPhoto;

  /// No description provided for @journalLockedReward.
  ///
  /// In zh, this message translates to:
  /// **'领取对应成就后解锁'**
  String get journalLockedReward;

  /// No description provided for @journalLockedRewardCondition.
  ///
  /// In zh, this message translates to:
  /// **'「{title}」领取后解锁：{condition}'**
  String journalLockedRewardCondition(String title, String condition);

  /// No description provided for @journalLoadingRoutes.
  ///
  /// In zh, this message translates to:
  /// **'正在加载路线…'**
  String get journalLoadingRoutes;

  /// No description provided for @journalLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'旅记加载失败'**
  String get journalLoadFailed;

  /// No description provided for @journalCorruptedPages.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 页数据损坏，已暂时跳过'**
  String journalCorruptedPages(int count);

  /// No description provided for @journalAchDomainFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注深度与时长'**
  String get journalAchDomainFocus;

  /// No description provided for @journalAchDomainRhythm.
  ///
  /// In zh, this message translates to:
  /// **'节律与连续'**
  String get journalAchDomainRhythm;

  /// No description provided for @journalAchDomainRoute.
  ///
  /// In zh, this message translates to:
  /// **'路线与探索'**
  String get journalAchDomainRoute;

  /// No description provided for @journalAchDomainCollection.
  ///
  /// In zh, this message translates to:
  /// **'收藏与手记'**
  String get journalAchDomainCollection;

  /// No description provided for @journalAchClaim.
  ///
  /// In zh, this message translates to:
  /// **'领取'**
  String get journalAchClaim;

  /// No description provided for @journalAchClaimed.
  ///
  /// In zh, this message translates to:
  /// **'已收录'**
  String get journalAchClaimed;

  /// No description provided for @journalAchGoUse.
  ///
  /// In zh, this message translates to:
  /// **'去使用'**
  String get journalAchGoUse;

  /// No description provided for @journalAchProgress.
  ///
  /// In zh, this message translates to:
  /// **'{current} / {target}'**
  String journalAchProgress(String current, int target);

  /// No description provided for @journalTravelerRankTrail01.
  ///
  /// In zh, this message translates to:
  /// **'初踏山路旅人'**
  String get journalTravelerRankTrail01;

  /// No description provided for @journalTravelerRankVoyager06.
  ///
  /// In zh, this message translates to:
  /// **'山径拾光旅人'**
  String get journalTravelerRankVoyager06;

  /// No description provided for @journalTravelerRankRanger12.
  ///
  /// In zh, this message translates to:
  /// **'深林漫游行者'**
  String get journalTravelerRankRanger12;

  /// No description provided for @journalTravelerRankSummit24.
  ///
  /// In zh, this message translates to:
  /// **'山海归途旅者'**
  String get journalTravelerRankSummit24;

  /// No description provided for @journalAchFirstStepTitle.
  ///
  /// In zh, this message translates to:
  /// **'踏上山路'**
  String get journalAchFirstStepTitle;

  /// No description provided for @journalAchFirstStepDesc.
  ///
  /// In zh, this message translates to:
  /// **'完成首次专注，开启属于你的山径之旅'**
  String get journalAchFirstStepDesc;

  /// No description provided for @journalAchTenHoursTitle.
  ///
  /// In zh, this message translates to:
  /// **'十小时长路'**
  String get journalAchTenHoursTitle;

  /// No description provided for @journalAchTenHoursDesc.
  ///
  /// In zh, this message translates to:
  /// **'累计有效专注时长达到 600 分钟'**
  String get journalAchTenHoursDesc;

  /// No description provided for @journalAchZeroDistractTitle.
  ///
  /// In zh, this message translates to:
  /// **'止水心境'**
  String get journalAchZeroDistractTitle;

  /// No description provided for @journalAchZeroDistractDesc.
  ///
  /// In zh, this message translates to:
  /// **'完成 5 次全程零分心专注'**
  String get journalAchZeroDistractDesc;

  /// No description provided for @journalAchFiftyMinutesTitle.
  ///
  /// In zh, this message translates to:
  /// **'一气呵成'**
  String get journalAchFiftyMinutesTitle;

  /// No description provided for @journalAchFiftyMinutesDesc.
  ///
  /// In zh, this message translates to:
  /// **'单次有效专注达到 50 分钟'**
  String get journalAchFiftyMinutesDesc;

  /// No description provided for @journalAchNinetyZenTitle.
  ///
  /// In zh, this message translates to:
  /// **'深林独行'**
  String get journalAchNinetyZenTitle;

  /// No description provided for @journalAchNinetyZenDesc.
  ///
  /// In zh, this message translates to:
  /// **'同一次专注 ≥90 分钟且保持零分心'**
  String get journalAchNinetyZenDesc;

  /// No description provided for @journalAchDayFourHoursTitle.
  ///
  /// In zh, this message translates to:
  /// **'山中一日'**
  String get journalAchDayFourHoursTitle;

  /// No description provided for @journalAchDayFourHoursDesc.
  ///
  /// In zh, this message translates to:
  /// **'单日累计有效专注达到 240 分钟'**
  String get journalAchDayFourHoursDesc;

  /// No description provided for @journalAchFiftySessionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'步履不停'**
  String get journalAchFiftySessionsTitle;

  /// No description provided for @journalAchFiftySessionsDesc.
  ///
  /// In zh, this message translates to:
  /// **'累计完成 50 次专注行程'**
  String get journalAchFiftySessionsDesc;

  /// No description provided for @journalAchThreeDayStreakTitle.
  ///
  /// In zh, this message translates to:
  /// **'三日不息'**
  String get journalAchThreeDayStreakTitle;

  /// No description provided for @journalAchThreeDayStreakDesc.
  ///
  /// In zh, this message translates to:
  /// **'历史最长连续 3 个自然日有专注记录'**
  String get journalAchThreeDayStreakDesc;

  /// No description provided for @journalAchSevenDayStreakTitle.
  ///
  /// In zh, this message translates to:
  /// **'七日山行'**
  String get journalAchSevenDayStreakTitle;

  /// No description provided for @journalAchSevenDayStreakDesc.
  ///
  /// In zh, this message translates to:
  /// **'历史最长连续 7 个自然日有专注记录'**
  String get journalAchSevenDayStreakDesc;

  /// No description provided for @journalAchFiveDaysWeekTitle.
  ///
  /// In zh, this message translates to:
  /// **'一周五程'**
  String get journalAchFiveDaysWeekTitle;

  /// No description provided for @journalAchFiveDaysWeekDesc.
  ///
  /// In zh, this message translates to:
  /// **'任意连续 7 个自然日内有 5 天专注'**
  String get journalAchFiveDaysWeekDesc;

  /// No description provided for @journalAchDawnFocusTitle.
  ///
  /// In zh, this message translates to:
  /// **'晨光启程'**
  String get journalAchDawnFocusTitle;

  /// No description provided for @journalAchDawnFocusDesc.
  ///
  /// In zh, this message translates to:
  /// **'在清晨 05:00–08:00 完成一次专注'**
  String get journalAchDawnFocusDesc;

  /// No description provided for @journalAchNightFocusTitle.
  ///
  /// In zh, this message translates to:
  /// **'星夜归途'**
  String get journalAchNightFocusTitle;

  /// No description provided for @journalAchNightFocusDesc.
  ///
  /// In zh, this message translates to:
  /// **'在夜晚 22:00–02:00 完成一次专注'**
  String get journalAchNightFocusDesc;

  /// No description provided for @journalAchFirstFinishTitle.
  ///
  /// In zh, this message translates to:
  /// **'初次抵达'**
  String get journalAchFirstFinishTitle;

  /// No description provided for @journalAchFirstFinishDesc.
  ///
  /// In zh, this message translates to:
  /// **'走完第 1 条真实徒步路线'**
  String get journalAchFirstFinishDesc;

  /// No description provided for @journalAchThreePeaksTitle.
  ///
  /// In zh, this message translates to:
  /// **'山脊漫游者'**
  String get journalAchThreePeaksTitle;

  /// No description provided for @journalAchThreePeaksDesc.
  ///
  /// In zh, this message translates to:
  /// **'走完 3 条不同路线，或为 3 条路线保存手账'**
  String get journalAchThreePeaksDesc;

  /// No description provided for @journalAchHundredKmTitle.
  ///
  /// In zh, this message translates to:
  /// **'百公里丈量'**
  String get journalAchHundredKmTitle;

  /// No description provided for @journalAchHundredKmDesc.
  ///
  /// In zh, this message translates to:
  /// **'累计徒步里程达到 100 公里'**
  String get journalAchHundredKmDesc;

  /// No description provided for @journalAchRouteRevisitTitle.
  ///
  /// In zh, this message translates to:
  /// **'故道重逢'**
  String get journalAchRouteRevisitTitle;

  /// No description provided for @journalAchRouteRevisitDesc.
  ///
  /// In zh, this message translates to:
  /// **'同一条路线累计走完 5 次'**
  String get journalAchRouteRevisitDesc;

  /// No description provided for @journalAchRouteSingleRunTitle.
  ///
  /// In zh, this message translates to:
  /// **'一气走完'**
  String get journalAchRouteSingleRunTitle;

  /// No description provided for @journalAchRouteSingleRunDesc.
  ///
  /// In zh, this message translates to:
  /// **'单场专注换算里程达到该路线全程'**
  String get journalAchRouteSingleRunDesc;

  /// No description provided for @journalAchFiveRoutesTitle.
  ///
  /// In zh, this message translates to:
  /// **'五径通幽'**
  String get journalAchFiveRoutesTitle;

  /// No description provided for @journalAchFiveRoutesDesc.
  ///
  /// In zh, this message translates to:
  /// **'走完 5 条不同的徒步路线'**
  String get journalAchFiveRoutesDesc;

  /// No description provided for @journalAchThousandKmTitle.
  ///
  /// In zh, this message translates to:
  /// **'千里之行'**
  String get journalAchThousandKmTitle;

  /// No description provided for @journalAchThousandKmDesc.
  ///
  /// In zh, this message translates to:
  /// **'累计徒步里程达到 1000 公里'**
  String get journalAchThousandKmDesc;

  /// No description provided for @journalAchTenStrokesTitle.
  ///
  /// In zh, this message translates to:
  /// **'落笔成痕'**
  String get journalAchTenStrokesTitle;

  /// No description provided for @journalAchTenStrokesDesc.
  ///
  /// In zh, this message translates to:
  /// **'在创作台累计留下 10 条画笔笔迹'**
  String get journalAchTenStrokesDesc;

  /// No description provided for @journalAchThreeExportsTitle.
  ///
  /// In zh, this message translates to:
  /// **'寄出山页'**
  String get journalAchThreeExportsTitle;

  /// No description provided for @journalAchThreeExportsDesc.
  ///
  /// In zh, this message translates to:
  /// **'成功导出 3 次手账图片'**
  String get journalAchThreeExportsDesc;

  /// No description provided for @journalAchFirstJournalTitle.
  ///
  /// In zh, this message translates to:
  /// **'提笔时刻'**
  String get journalAchFirstJournalTitle;

  /// No description provided for @journalAchFirstJournalDesc.
  ///
  /// In zh, this message translates to:
  /// **'保存第 1 篇手账至总手账本'**
  String get journalAchFirstJournalDesc;

  /// No description provided for @journalAchTenJournalsTitle.
  ///
  /// In zh, this message translates to:
  /// **'山中日记'**
  String get journalAchTenJournalsTitle;

  /// No description provided for @journalAchTenJournalsDesc.
  ///
  /// In zh, this message translates to:
  /// **'累计保存 10 篇手账'**
  String get journalAchTenJournalsDesc;

  /// No description provided for @journalAchTenPhotosTitle.
  ///
  /// In zh, this message translates to:
  /// **'光影拾遗'**
  String get journalAchTenPhotosTitle;

  /// No description provided for @journalAchTenPhotosDesc.
  ///
  /// In zh, this message translates to:
  /// **'当前手账页中累计收录 10 张照片'**
  String get journalAchTenPhotosDesc;

  /// No description provided for @journalExportBook.
  ///
  /// In zh, this message translates to:
  /// **'导出整本长图'**
  String get journalExportBook;

  /// No description provided for @journalExportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'手账图片已保存'**
  String get journalExportSuccess;

  /// No description provided for @journalExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败，请重试'**
  String get journalExportFailed;

  /// No description provided for @journalExporting.
  ///
  /// In zh, this message translates to:
  /// **'正在导出…'**
  String get journalExporting;

  /// No description provided for @journalBookExportTitle.
  ///
  /// In zh, this message translates to:
  /// **'拾光旅行总手账本'**
  String get journalBookExportTitle;

  /// No description provided for @journalBookExportSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 篇旅途记录'**
  String journalBookExportSubtitle(int count);

  /// No description provided for @journalGenHighlightsTitle.
  ///
  /// In zh, this message translates to:
  /// **'看点'**
  String get journalGenHighlightsTitle;

  /// No description provided for @journalGenHike.
  ///
  /// In zh, this message translates to:
  /// **'徒步'**
  String get journalGenHike;

  /// No description provided for @journalGenSlowNote.
  ///
  /// In zh, this message translates to:
  /// **'注意补给，慢慢走~'**
  String get journalGenSlowNote;

  /// No description provided for @journalGenWeatherSlowNote.
  ///
  /// In zh, this message translates to:
  /// **'{weather}，慢慢走~'**
  String journalGenWeatherSlowNote(String weather);

  /// No description provided for @journalGenRouteDistance.
  ///
  /// In zh, this message translates to:
  /// **'{km} 公里 · {elevation} 米爬升'**
  String journalGenRouteDistance(String km, int elevation);

  /// No description provided for @journalGenBestSeason.
  ///
  /// In zh, this message translates to:
  /// **'最佳季节：{season}'**
  String journalGenBestSeason(String season);

  /// No description provided for @journalGenTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'全程 {km} 公里，累计爬升 {elevation} 米'**
  String journalGenTotalDistance(String km, int elevation);

  /// No description provided for @journalGenViaMilestones.
  ///
  /// In zh, this message translates to:
  /// **'途经{milestones}'**
  String journalGenViaMilestones(String milestones);

  /// No description provided for @journalGenMilestoneSeparator.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get journalGenMilestoneSeparator;

  /// No description provided for @journalGenDifficultyCaption.
  ///
  /// In zh, this message translates to:
  /// **'难度 {difficulty}/5 · {km} 公里 · 爬升 {elevation} 米。'**
  String journalGenDifficultyCaption(int difficulty, String km, int elevation);

  /// No description provided for @journalGenFallbackQuote.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天 · {theme}，值得慢慢走。'**
  String journalGenFallbackQuote(int days, String theme);

  /// No description provided for @journalGenFieldAtlasDay.
  ///
  /// In zh, this message translates to:
  /// **'行迹路线 · {distance}'**
  String journalGenFieldAtlasDay(String distance);

  /// No description provided for @journalGenNightEdition.
  ///
  /// In zh, this message translates to:
  /// **'NIGHT EDITION · 夜间特刊'**
  String get journalGenNightEdition;

  /// No description provided for @journalGenTravelEssay.
  ///
  /// In zh, this message translates to:
  /// **'TRAVEL ESSAY · 旅途随笔'**
  String get journalGenTravelEssay;

  /// No description provided for @journalGenTimelineDay.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天 · {date}'**
  String journalGenTimelineDay(String day, String date);

  /// No description provided for @journalTplRouteGuide.
  ///
  /// In zh, this message translates to:
  /// **'路线导览版'**
  String get journalTplRouteGuide;

  /// No description provided for @journalTplRouteGuideDesc.
  ///
  /// In zh, this message translates to:
  /// **'路线图 + 双图 + 看点提示'**
  String get journalTplRouteGuideDesc;

  /// No description provided for @journalTplFieldAtlas.
  ///
  /// In zh, this message translates to:
  /// **'田野手绘志'**
  String get journalTplFieldAtlas;

  /// No description provided for @journalTplFieldAtlasDesc.
  ///
  /// In zh, this message translates to:
  /// **'大地图 + 1图 + 时刻日程'**
  String get journalTplFieldAtlasDesc;

  /// No description provided for @journalTplEditorial.
  ///
  /// In zh, this message translates to:
  /// **'杂志双栏画报'**
  String get journalTplEditorial;

  /// No description provided for @journalTplEditorialDesc.
  ///
  /// In zh, this message translates to:
  /// **'大画幅 + 长随笔 · 无贴纸'**
  String get journalTplEditorialDesc;

  /// No description provided for @journalTplGallery.
  ///
  /// In zh, this message translates to:
  /// **'极简画廊三联'**
  String get journalTplGallery;

  /// No description provided for @journalTplGalleryDesc.
  ///
  /// In zh, this message translates to:
  /// **'3图留白网格 · 极简短句'**
  String get journalTplGalleryDesc;

  /// No description provided for @journalTplFilm.
  ///
  /// In zh, this message translates to:
  /// **'暗房35mm胶片'**
  String get journalTplFilm;

  /// No description provided for @journalTplFilmDesc.
  ///
  /// In zh, this message translates to:
  /// **'暗黑底片 + 3连胶卷 + 票根'**
  String get journalTplFilmDesc;

  /// No description provided for @journalTplPostcard.
  ///
  /// In zh, this message translates to:
  /// **'航空明信片'**
  String get journalTplPostcard;

  /// No description provided for @journalTplPostcardDesc.
  ///
  /// In zh, this message translates to:
  /// **'邮票明信片 + 牛皮纸短札'**
  String get journalTplPostcardDesc;

  /// No description provided for @journalTplPolaroid.
  ///
  /// In zh, this message translates to:
  /// **'拍立得拼贴'**
  String get journalTplPolaroid;

  /// No description provided for @journalTplPolaroidDesc.
  ///
  /// In zh, this message translates to:
  /// **'3图错落 + 便利贴 + 小星星'**
  String get journalTplPolaroidDesc;

  /// No description provided for @journalTplQuad.
  ///
  /// In zh, this message translates to:
  /// **'四格照片墙'**
  String get journalTplQuad;

  /// No description provided for @journalTplQuadDesc.
  ///
  /// In zh, this message translates to:
  /// **'4图混搭框 + 车票 + 涂鸦'**
  String get journalTplQuadDesc;

  /// No description provided for @journalTplTimeline.
  ///
  /// In zh, this message translates to:
  /// **'慢时光日程本'**
  String get journalTplTimeline;

  /// No description provided for @journalTplTimelineDesc.
  ///
  /// In zh, this message translates to:
  /// **'时间轴 + 双图 + 随手批注'**
  String get journalTplTimelineDesc;

  /// No description provided for @journalMix1p.
  ///
  /// In zh, this message translates to:
  /// **'1图·长文画报'**
  String get journalMix1p;

  /// No description provided for @journalMix1pDesc.
  ///
  /// In zh, this message translates to:
  /// **'单张主图配刊物长随笔'**
  String get journalMix1pDesc;

  /// No description provided for @journalMix2p.
  ///
  /// In zh, this message translates to:
  /// **'2图·路线攻略'**
  String get journalMix2p;

  /// No description provided for @journalMix2pDesc.
  ///
  /// In zh, this message translates to:
  /// **'手绘地图配双图与看点'**
  String get journalMix2pDesc;

  /// No description provided for @journalMix3p.
  ///
  /// In zh, this message translates to:
  /// **'3图·轻便签风'**
  String get journalMix3p;

  /// No description provided for @journalMix3pDesc.
  ///
  /// In zh, this message translates to:
  /// **'三图拼贴配便签与车票'**
  String get journalMix3pDesc;

  /// No description provided for @journalMix4p.
  ///
  /// In zh, this message translates to:
  /// **'4图·四格照片墙'**
  String get journalMix4p;

  /// No description provided for @journalMix4pDesc.
  ///
  /// In zh, this message translates to:
  /// **'四张同程瞬间搭精简短句'**
  String get journalMix4pDesc;

  /// No description provided for @journalVarMintJournal.
  ///
  /// In zh, this message translates to:
  /// **'浅青手账'**
  String get journalVarMintJournal;

  /// No description provided for @journalVarKraftRetro.
  ///
  /// In zh, this message translates to:
  /// **'牛皮复古'**
  String get journalVarKraftRetro;

  /// No description provided for @journalVarSageGuide.
  ///
  /// In zh, this message translates to:
  /// **'松绿导览'**
  String get journalVarSageGuide;

  /// No description provided for @journalVarSageAtlas.
  ///
  /// In zh, this message translates to:
  /// **'松绿图志'**
  String get journalVarSageAtlas;

  /// No description provided for @journalVarCreamMirror.
  ///
  /// In zh, this message translates to:
  /// **'暖米镜像'**
  String get journalVarCreamMirror;

  /// No description provided for @journalVarNewsNotes.
  ///
  /// In zh, this message translates to:
  /// **'报刊手记'**
  String get journalVarNewsNotes;

  /// No description provided for @journalVarNewsDay.
  ///
  /// In zh, this message translates to:
  /// **'报刊白昼'**
  String get journalVarNewsDay;

  /// No description provided for @journalVarDarkIssue.
  ///
  /// In zh, this message translates to:
  /// **'暗夜特刊'**
  String get journalVarDarkIssue;

  /// No description provided for @journalVarLinenGrid.
  ///
  /// In zh, this message translates to:
  /// **'素白方格'**
  String get journalVarLinenGrid;

  /// No description provided for @journalVarWhiteGallery.
  ///
  /// In zh, this message translates to:
  /// **'素白展陈'**
  String get journalVarWhiteGallery;

  /// No description provided for @journalVarDarkGallery.
  ///
  /// In zh, this message translates to:
  /// **'暗黑画廊'**
  String get journalVarDarkGallery;

  /// No description provided for @journalVarNewsInstant.
  ///
  /// In zh, this message translates to:
  /// **'暖纸拍立得'**
  String get journalVarNewsInstant;

  /// No description provided for @journalVarDarkRoom.
  ///
  /// In zh, this message translates to:
  /// **'暗房黑底'**
  String get journalVarDarkRoom;

  /// No description provided for @journalVarKraftProof.
  ///
  /// In zh, this message translates to:
  /// **'牛皮小样'**
  String get journalVarKraftProof;

  /// No description provided for @journalVarWhitePrint.
  ///
  /// In zh, this message translates to:
  /// **'素白印相'**
  String get journalVarWhitePrint;

  /// No description provided for @journalVarKraftAir.
  ///
  /// In zh, this message translates to:
  /// **'牛皮航空'**
  String get journalVarKraftAir;

  /// No description provided for @journalVarCreamMail.
  ///
  /// In zh, this message translates to:
  /// **'暖米邮札'**
  String get journalVarCreamMail;

  /// No description provided for @journalVarMintBreeze.
  ///
  /// In zh, this message translates to:
  /// **'浅青海风'**
  String get journalVarMintBreeze;

  /// No description provided for @journalVarCreamCollage.
  ///
  /// In zh, this message translates to:
  /// **'暖米拼贴'**
  String get journalVarCreamCollage;

  /// No description provided for @journalVarMintMirror.
  ///
  /// In zh, this message translates to:
  /// **'浅青镜像'**
  String get journalVarMintMirror;

  /// No description provided for @journalVarKraftMail.
  ///
  /// In zh, this message translates to:
  /// **'牛皮邮札'**
  String get journalVarKraftMail;

  /// No description provided for @journalVarCreamQuad.
  ///
  /// In zh, this message translates to:
  /// **'暖米四格'**
  String get journalVarCreamQuad;

  /// No description provided for @journalVarDarkWall.
  ///
  /// In zh, this message translates to:
  /// **'暗房胶片墙'**
  String get journalVarDarkWall;

  /// No description provided for @journalVarSageMix.
  ///
  /// In zh, this message translates to:
  /// **'松绿混搭'**
  String get journalVarSageMix;

  /// No description provided for @journalVarMintSchedule.
  ///
  /// In zh, this message translates to:
  /// **'浅青日程'**
  String get journalVarMintSchedule;

  /// No description provided for @journalVarCreamSymmetry.
  ///
  /// In zh, this message translates to:
  /// **'暖米对称'**
  String get journalVarCreamSymmetry;

  /// No description provided for @journalVarNewsDocumentary.
  ///
  /// In zh, this message translates to:
  /// **'报刊纪实'**
  String get journalVarNewsDocumentary;

  /// No description provided for @journalPaperMintDots.
  ///
  /// In zh, this message translates to:
  /// **'薄荷点阵'**
  String get journalPaperMintDots;

  /// No description provided for @journalPaperCreamDots.
  ///
  /// In zh, this message translates to:
  /// **'暖米点阵'**
  String get journalPaperCreamDots;

  /// No description provided for @journalPaperKraftDots.
  ///
  /// In zh, this message translates to:
  /// **'牛皮点阵'**
  String get journalPaperKraftDots;

  /// No description provided for @journalPaperLinenGrid.
  ///
  /// In zh, this message translates to:
  /// **'亚麻方格'**
  String get journalPaperLinenGrid;

  /// No description provided for @journalPaperDarkFilm.
  ///
  /// In zh, this message translates to:
  /// **'暗房黑'**
  String get journalPaperDarkFilm;

  /// No description provided for @journalPaperSageMatte.
  ///
  /// In zh, this message translates to:
  /// **'鼠尾草'**
  String get journalPaperSageMatte;

  /// No description provided for @journalPaperNewsprint.
  ///
  /// In zh, this message translates to:
  /// **'旧报纸'**
  String get journalPaperNewsprint;

  /// No description provided for @journalPaperParchmentMap.
  ///
  /// In zh, this message translates to:
  /// **'羊皮地图'**
  String get journalPaperParchmentMap;

  /// No description provided for @journalPaperCyanotypeStar.
  ///
  /// In zh, this message translates to:
  /// **'蓝晒星夜'**
  String get journalPaperCyanotypeStar;

  /// No description provided for @journalPaperSakuraLetter.
  ///
  /// In zh, this message translates to:
  /// **'樱花信笺'**
  String get journalPaperSakuraLetter;

  /// No description provided for @journalFontHandwriting.
  ///
  /// In zh, this message translates to:
  /// **'手写'**
  String get journalFontHandwriting;

  /// No description provided for @journalFontLiterary.
  ///
  /// In zh, this message translates to:
  /// **'文学'**
  String get journalFontLiterary;

  /// No description provided for @journalFontPlayful.
  ///
  /// In zh, this message translates to:
  /// **'童趣'**
  String get journalFontPlayful;

  /// No description provided for @journalFontRetro.
  ///
  /// In zh, this message translates to:
  /// **'复古'**
  String get journalFontRetro;

  /// No description provided for @journalFramePolaroid.
  ///
  /// In zh, this message translates to:
  /// **'拍立得'**
  String get journalFramePolaroid;

  /// No description provided for @journalFrameWashiTape.
  ///
  /// In zh, this message translates to:
  /// **'和纸胶带'**
  String get journalFrameWashiTape;

  /// No description provided for @journalFrameRoundClip.
  ///
  /// In zh, this message translates to:
  /// **'圆形裁切'**
  String get journalFrameRoundClip;

  /// No description provided for @journalFrameDieCut.
  ///
  /// In zh, this message translates to:
  /// **'模切白边'**
  String get journalFrameDieCut;

  /// No description provided for @journalFrameFilmStrip.
  ///
  /// In zh, this message translates to:
  /// **'电影胶片'**
  String get journalFrameFilmStrip;

  /// No description provided for @journalFramePostcard.
  ///
  /// In zh, this message translates to:
  /// **'航空明信片'**
  String get journalFramePostcard;

  /// No description provided for @journalFrameEditorialMat.
  ///
  /// In zh, this message translates to:
  /// **'杂志衬边'**
  String get journalFrameEditorialMat;

  /// No description provided for @journalTapeYellowDots.
  ///
  /// In zh, this message translates to:
  /// **'黄点胶带'**
  String get journalTapeYellowDots;

  /// No description provided for @journalTapeBlueStripes.
  ///
  /// In zh, this message translates to:
  /// **'蓝条纹'**
  String get journalTapeBlueStripes;

  /// No description provided for @journalTapeSageKraft.
  ///
  /// In zh, this message translates to:
  /// **'鼠尾草'**
  String get journalTapeSageKraft;

  /// No description provided for @journalTapeCrimsonGingham.
  ///
  /// In zh, this message translates to:
  /// **'红格纹'**
  String get journalTapeCrimsonGingham;

  /// No description provided for @journalDoodleHeart.
  ///
  /// In zh, this message translates to:
  /// **'爱心'**
  String get journalDoodleHeart;

  /// No description provided for @journalDoodleStar.
  ///
  /// In zh, this message translates to:
  /// **'星星'**
  String get journalDoodleStar;

  /// No description provided for @journalDoodleArrow.
  ///
  /// In zh, this message translates to:
  /// **'箭头'**
  String get journalDoodleArrow;

  /// No description provided for @journalDoodleCompass.
  ///
  /// In zh, this message translates to:
  /// **'指南针'**
  String get journalDoodleCompass;

  /// No description provided for @journalDoodleSpark.
  ///
  /// In zh, this message translates to:
  /// **'闪光'**
  String get journalDoodleSpark;

  /// No description provided for @journalDoodlePin.
  ///
  /// In zh, this message translates to:
  /// **'定位'**
  String get journalDoodlePin;

  /// No description provided for @journalDoodleWaxSeal.
  ///
  /// In zh, this message translates to:
  /// **'火漆印'**
  String get journalDoodleWaxSeal;

  /// No description provided for @journalDoodleBoardingPass.
  ///
  /// In zh, this message translates to:
  /// **'登机牌'**
  String get journalDoodleBoardingPass;

  /// No description provided for @journalDoodleDaisy.
  ///
  /// In zh, this message translates to:
  /// **'雏菊'**
  String get journalDoodleDaisy;

  /// No description provided for @journalDoodlePostPigeon.
  ///
  /// In zh, this message translates to:
  /// **'信鸽'**
  String get journalDoodlePostPigeon;

  /// No description provided for @journalDoodleStarOrbit.
  ///
  /// In zh, this message translates to:
  /// **'星轨'**
  String get journalDoodleStarOrbit;

  /// No description provided for @journalExportPng.
  ///
  /// In zh, this message translates to:
  /// **'导出当前页'**
  String get journalExportPng;

  /// No description provided for @journalBrushWidthFine.
  ///
  /// In zh, this message translates to:
  /// **'细'**
  String get journalBrushWidthFine;

  /// No description provided for @journalBrushWidthMedium.
  ///
  /// In zh, this message translates to:
  /// **'中'**
  String get journalBrushWidthMedium;

  /// No description provided for @journalBrushWidthBold.
  ///
  /// In zh, this message translates to:
  /// **'粗'**
  String get journalBrushWidthBold;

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

  /// No description provided for @notificationFocusTargetBody.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {minutes} 分钟专注，点击结算或继续前行。'**
  String notificationFocusTargetBody(int minutes);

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

  /// No description provided for @explorePaceMain.
  ///
  /// In zh, this message translates to:
  /// **'专注 1 分钟，前进 {meters} 米'**
  String explorePaceMain(int meters);

  /// No description provided for @explorePaceSub.
  ///
  /// In zh, this message translates to:
  /// **'可分多次完成 · 进度自动保存'**
  String get explorePaceSub;

  /// No description provided for @exploreBestSeason.
  ///
  /// In zh, this message translates to:
  /// **'最佳季节：{season}'**
  String exploreBestSeason(String season);

  /// No description provided for @exploreTrailPreview.
  ///
  /// In zh, this message translates to:
  /// **'路线轨迹'**
  String get exploreTrailPreview;

  /// No description provided for @exploreMilestonesCount.
  ///
  /// In zh, this message translates to:
  /// **'沿途里程碑（{count}）'**
  String exploreMilestonesCount(int count);

  /// No description provided for @exploreCoverCredit.
  ///
  /// In zh, this message translates to:
  /// **'封面照片：{credit}'**
  String exploreCoverCredit(String credit);

  /// No description provided for @exploreFocusCost.
  ///
  /// In zh, this message translates to:
  /// **'需专注 {duration}'**
  String exploreFocusCost(String duration);

  /// No description provided for @exploreGainAndMax.
  ///
  /// In zh, this message translates to:
  /// **'累计爬升 · 最高 {max} m'**
  String exploreGainAndMax(int max);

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
  /// **'解锁路线'**
  String get exploreGoUnlock;

  /// No description provided for @exploreYouAreHere.
  ///
  /// In zh, this message translates to:
  /// **'你在这里'**
  String get exploreYouAreHere;

  /// No description provided for @exploreProfileSemantics.
  ///
  /// In zh, this message translates to:
  /// **'海拔剖面，已走 {walked} / 共 {total}，最高 {max} 米'**
  String exploreProfileSemantics(String walked, String total, int max);

  /// No description provided for @exploreYourJourney.
  ///
  /// In zh, this message translates to:
  /// **'你的旅程'**
  String get exploreYourJourney;

  /// No description provided for @exploreNextStopFocus.
  ///
  /// In zh, this message translates to:
  /// **'下一站 {name} · 还需专注 {duration}'**
  String exploreNextStopFocus(String name, String duration);

  /// No description provided for @exploreFocusRemaining.
  ///
  /// In zh, this message translates to:
  /// **'还需专注 {duration}'**
  String exploreFocusRemaining(String duration);

  /// No description provided for @exploreFinished.
  ///
  /// In zh, this message translates to:
  /// **'完走'**
  String get exploreFinished;

  /// No description provided for @exploreFinishedOn.
  ///
  /// In zh, this message translates to:
  /// **'完走 · {date}'**
  String exploreFinishedOn(DateTime date);

  /// No description provided for @exploreFocusTotalLabel.
  ///
  /// In zh, this message translates to:
  /// **'累计专注'**
  String get exploreFocusTotalLabel;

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

  /// No description provided for @exploreAltitudeRisk.
  ///
  /// In zh, this message translates to:
  /// **'最高点 {ele} m，有高原反应风险；真实徒步请预留海拔适应时间。'**
  String exploreAltitudeRisk(int ele);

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
  /// **'重走此路线'**
  String get exploreHikeAgain;

  /// No description provided for @exploreResumeFromCheckpoint.
  ///
  /// In zh, this message translates to:
  /// **'继续徒步 · 已走 {distance}'**
  String exploreResumeFromCheckpoint(String distance);

  /// No description provided for @exploreStartFromHere.
  ///
  /// In zh, this message translates to:
  /// **'开始徒步此路线'**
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

  /// No description provided for @settlementContinueSouvenir.
  ///
  /// In zh, this message translates to:
  /// **'打开旅记看看这趟旅程'**
  String get settlementContinueSouvenir;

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
  /// **'{range} · {duration} · {count} 段'**
  String archivePeriodRecordsSubtitle(String range, String duration, int count);

  /// No description provided for @archiveDayRecordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'{date}专注记录'**
  String archiveDayRecordsTitle(String date);

  /// No description provided for @archiveDayRecordsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{duration} · {count} 段专注'**
  String archiveDayRecordsSubtitle(String duration, int count);

  /// No description provided for @archiveEmptyStartTitle.
  ///
  /// In zh, this message translates to:
  /// **'从第一段专注开始'**
  String get archiveEmptyStartTitle;

  /// No description provided for @archiveEmptyStartDescription.
  ///
  /// In zh, this message translates to:
  /// **'完成专注后，这里会记录你的时长趋势、节律与长期坚持。'**
  String get archiveEmptyStartDescription;

  /// No description provided for @archiveEmptyRangeDescription.
  ///
  /// In zh, this message translates to:
  /// **'换个时间范围，或从一段专注开始。'**
  String get archiveEmptyRangeDescription;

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

  /// No description provided for @archivePeriodFocus.
  ///
  /// In zh, this message translates to:
  /// **'{period}专注'**
  String archivePeriodFocus(String period);

  /// No description provided for @archiveTodayFocus.
  ///
  /// In zh, this message translates to:
  /// **'今日专注'**
  String get archiveTodayFocus;

  /// No description provided for @archiveActiveDaysSessions.
  ///
  /// In zh, this message translates to:
  /// **'{days} 个活跃日 · {count} 段专注'**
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

  /// No description provided for @archiveNoPreviousComparison.
  ///
  /// In zh, this message translates to:
  /// **'暂无同期对比'**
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
  /// **'按开始时间统计 · 基于 {count} 段专注，仅作回顾参考'**
  String archiveHoursSubtitle(int count);

  /// No description provided for @archiveHourLabel.
  ///
  /// In zh, this message translates to:
  /// **'{hour}时'**
  String archiveHourLabel(int hour);

  /// No description provided for @archiveTrendTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注节奏'**
  String get archiveTrendTitle;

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
  /// **'时间去向'**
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
  /// **'点击标签只看这一类'**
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

  /// No description provided for @archiveBackToCurrent.
  ///
  /// In zh, this message translates to:
  /// **'回到{period}'**
  String archiveBackToCurrent(String period);

  /// No description provided for @archiveBackToThisWeek.
  ///
  /// In zh, this message translates to:
  /// **'回到本周'**
  String get archiveBackToThisWeek;

  /// No description provided for @archiveCurrentToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get archiveCurrentToday;

  /// No description provided for @archiveCurrentWeek.
  ///
  /// In zh, this message translates to:
  /// **'本周'**
  String get archiveCurrentWeek;

  /// No description provided for @archiveCurrentMonth.
  ///
  /// In zh, this message translates to:
  /// **'本月'**
  String get archiveCurrentMonth;

  /// No description provided for @archivePeriodSemantics.
  ///
  /// In zh, this message translates to:
  /// **'浏览粒度'**
  String get archivePeriodSemantics;

  /// No description provided for @archiveCustomPeriodTab.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get archiveCustomPeriodTab;

  /// No description provided for @archivePeriodDot.
  ///
  /// In zh, this message translates to:
  /// **'{period} · {range}'**
  String archivePeriodDot(String period, String range);

  /// No description provided for @archivePreviousPeriod.
  ///
  /// In zh, this message translates to:
  /// **'上一周期'**
  String get archivePreviousPeriod;

  /// No description provided for @archiveNextPeriod.
  ///
  /// In zh, this message translates to:
  /// **'下一周期'**
  String get archiveNextPeriod;

  /// No description provided for @archiveOpenDatePicker.
  ///
  /// In zh, this message translates to:
  /// **'选择日期范围'**
  String get archiveOpenDatePicker;

  /// No description provided for @archiveWeekdayMondayFull.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get archiveWeekdayMondayFull;

  /// No description provided for @archiveWeekdayTuesdayFull.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get archiveWeekdayTuesdayFull;

  /// No description provided for @archiveWeekdayWednesdayFull.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get archiveWeekdayWednesdayFull;

  /// No description provided for @archiveWeekdayThursdayFull.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get archiveWeekdayThursdayFull;

  /// No description provided for @archiveWeekdayFridayFull.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get archiveWeekdayFridayFull;

  /// No description provided for @archiveWeekdaySaturdayFull.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get archiveWeekdaySaturdayFull;

  /// No description provided for @archiveWeekdaySundayFull.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get archiveWeekdaySundayFull;

  /// No description provided for @archiveYearMonth.
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String archiveYearMonth(DateTime date);

  /// No description provided for @archiveFullDate.
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String archiveFullDate(DateTime date);

  /// No description provided for @archiveDayOnly.
  ///
  /// In zh, this message translates to:
  /// **'{day}日'**
  String archiveDayOnly(int day);

  /// No description provided for @archiveDayRange.
  ///
  /// In zh, this message translates to:
  /// **'{start}—{end}'**
  String archiveDayRange(String start, String end);

  /// No description provided for @archiveShortMonthDay.
  ///
  /// In zh, this message translates to:
  /// **'{month}/{day}'**
  String archiveShortMonthDay(int month, int day);

  /// No description provided for @archiveCustomRangeDays.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 天'**
  String archiveCustomRangeDays(int count);

  /// No description provided for @archivePickerDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get archivePickerDayTitle;

  /// No description provided for @archivePickerWeekTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择一周'**
  String get archivePickerWeekTitle;

  /// No description provided for @archivePickerMonthTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择月份'**
  String get archivePickerMonthTitle;

  /// No description provided for @archivePickerRangeTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择日期区间'**
  String get archivePickerRangeTitle;

  /// No description provided for @archivePickerPrevMonth.
  ///
  /// In zh, this message translates to:
  /// **'上个月'**
  String get archivePickerPrevMonth;

  /// No description provided for @archivePickerNextMonth.
  ///
  /// In zh, this message translates to:
  /// **'下个月'**
  String get archivePickerNextMonth;

  /// No description provided for @archivePickerPrevYear.
  ///
  /// In zh, this message translates to:
  /// **'上一年'**
  String get archivePickerPrevYear;

  /// No description provided for @archivePickerNextYear.
  ///
  /// In zh, this message translates to:
  /// **'下一年'**
  String get archivePickerNextYear;

  /// No description provided for @archivePickerToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get archivePickerToday;

  /// No description provided for @archivePickerThisWeek.
  ///
  /// In zh, this message translates to:
  /// **'本周'**
  String get archivePickerThisWeek;

  /// No description provided for @archivePickerThisMonth.
  ///
  /// In zh, this message translates to:
  /// **'本月'**
  String get archivePickerThisMonth;

  /// No description provided for @archivePickerLast7Days.
  ///
  /// In zh, this message translates to:
  /// **'最近 7 天'**
  String get archivePickerLast7Days;

  /// No description provided for @archivePickerLast30Days.
  ///
  /// In zh, this message translates to:
  /// **'最近 30 天'**
  String get archivePickerLast30Days;

  /// No description provided for @archivePickerReselect.
  ///
  /// In zh, this message translates to:
  /// **'重选'**
  String get archivePickerReselect;

  /// No description provided for @archivePickerMaxDaysHint.
  ///
  /// In zh, this message translates to:
  /// **'最多选择 366 天'**
  String get archivePickerMaxDaysHint;

  /// No description provided for @archivePickerMinDaysHint.
  ///
  /// In zh, this message translates to:
  /// **'只看一天请用「日」'**
  String get archivePickerMinDaysHint;

  /// No description provided for @archivePickerConfirmDays.
  ///
  /// In zh, this message translates to:
  /// **'查看这 {count} 天'**
  String archivePickerConfirmDays(int count);

  /// No description provided for @archivePickerDaySemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date} {weekday}'**
  String archivePickerDaySemantics(String date, String weekday);

  /// No description provided for @archivePickerWeekRangeSemantics.
  ///
  /// In zh, this message translates to:
  /// **'选择 {range} 整周'**
  String archivePickerWeekRangeSemantics(String range);

  /// No description provided for @archivePickerDisabledSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date} 不可选择'**
  String archivePickerDisabledSemantics(String date);

  /// No description provided for @archivePickerSelectedStartSemantics.
  ///
  /// In zh, this message translates to:
  /// **'开始日期 {date}'**
  String archivePickerSelectedStartSemantics(String date);

  /// No description provided for @archivePickerSelectedEndSemantics.
  ///
  /// In zh, this message translates to:
  /// **'结束日期 {date}'**
  String archivePickerSelectedEndSemantics(String date);

  /// No description provided for @archivePickerInRangeSemantics.
  ///
  /// In zh, this message translates to:
  /// **'区间内日期 {date}'**
  String archivePickerInRangeSemantics(String date);

  /// No description provided for @archiveComparePrefix.
  ///
  /// In zh, this message translates to:
  /// **'较{previous}'**
  String archiveComparePrefix(String previous);

  /// No description provided for @archiveCompareSame.
  ///
  /// In zh, this message translates to:
  /// **'与{previous}持平'**
  String archiveCompareSame(String previous);

  /// No description provided for @archivePreviousYesterdaySameTime.
  ///
  /// In zh, this message translates to:
  /// **'昨日同时段'**
  String get archivePreviousYesterdaySameTime;

  /// No description provided for @archivePreviousDay.
  ///
  /// In zh, this message translates to:
  /// **'前一日'**
  String get archivePreviousDay;

  /// No description provided for @archivePreviousWeekSameTime.
  ///
  /// In zh, this message translates to:
  /// **'上周同期'**
  String get archivePreviousWeekSameTime;

  /// No description provided for @archivePreviousWeek.
  ///
  /// In zh, this message translates to:
  /// **'前一周'**
  String get archivePreviousWeek;

  /// No description provided for @archivePreviousMonthSameTime.
  ///
  /// In zh, this message translates to:
  /// **'上月同期'**
  String get archivePreviousMonthSameTime;

  /// No description provided for @archivePreviousMonth.
  ///
  /// In zh, this message translates to:
  /// **'前一月'**
  String get archivePreviousMonth;

  /// No description provided for @archivePreviousDays.
  ///
  /// In zh, this message translates to:
  /// **'前 {count} 天'**
  String archivePreviousDays(int count);

  /// No description provided for @archiveHeroInsight.
  ///
  /// In zh, this message translates to:
  /// **'{label}最投入，常在 {window} 开始专注'**
  String archiveHeroInsight(String label, String window);

  /// No description provided for @archiveHeroInsightToday.
  ///
  /// In zh, this message translates to:
  /// **'今天 {range} 最投入，常在 {window} 开始专注'**
  String archiveHeroInsightToday(String range, String window);

  /// No description provided for @archiveHeroInsightNoWindow.
  ///
  /// In zh, this message translates to:
  /// **'{label}最投入'**
  String archiveHeroInsightNoWindow(String label);

  /// No description provided for @archiveHeroInsightEmptyWindow.
  ///
  /// In zh, this message translates to:
  /// **'常在 {window} 开始专注'**
  String archiveHeroInsightEmptyWindow(String window);

  /// No description provided for @archiveViewTheseRecords.
  ///
  /// In zh, this message translates to:
  /// **'查看这 {count} 段记录'**
  String archiveViewTheseRecords(int count);

  /// No description provided for @archiveHeroZeroDistraction.
  ///
  /// In zh, this message translates to:
  /// **'零分心场次'**
  String get archiveHeroZeroDistraction;

  /// No description provided for @archiveHeroRatio.
  ///
  /// In zh, this message translates to:
  /// **'{clean} / {total} 段'**
  String archiveHeroRatio(int clean, int total);

  /// No description provided for @archiveTrendMetaPeak.
  ///
  /// In zh, this message translates to:
  /// **'{label}最投入 · {minutes} 分钟'**
  String archiveTrendMetaPeak(String label, int minutes);

  /// No description provided for @archiveTrendMetaPeakWeek.
  ///
  /// In zh, this message translates to:
  /// **'{label}是本周峰值 · {minutes} 分钟'**
  String archiveTrendMetaPeakWeek(String label, int minutes);

  /// No description provided for @archiveTrendMetaPeakMonth.
  ///
  /// In zh, this message translates to:
  /// **'{label}是本月峰值 · {minutes} 分钟'**
  String archiveTrendMetaPeakMonth(String label, int minutes);

  /// No description provided for @archiveTrendMetaSelected.
  ///
  /// In zh, this message translates to:
  /// **'{label} · {minutes} 分钟 · {count} 段专注'**
  String archiveTrendMetaSelected(String label, int minutes, int count);

  /// No description provided for @archiveTagFilteredSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'已筛选「{tag}」· 再点一次取消'**
  String archiveTagFilteredSubtitle(String tag);

  /// No description provided for @archiveFilterBanner.
  ///
  /// In zh, this message translates to:
  /// **'只看「{tag}」'**
  String archiveFilterBanner(String tag);

  /// No description provided for @archiveHoursEnough.
  ///
  /// In zh, this message translates to:
  /// **'常在 {window} 开始专注'**
  String archiveHoursEnough(String window);

  /// No description provided for @archiveHoursNotEnough.
  ///
  /// In zh, this message translates to:
  /// **'记录还不多，先不急着总结节律'**
  String get archiveHoursNotEnough;

  /// No description provided for @archiveHeatmapSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'长期坚持'**
  String get archiveHeatmapSectionTitle;

  /// No description provided for @archiveHeatmapSectionSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'截至所选周期'**
  String get archiveHeatmapSectionSubtitle;

  /// No description provided for @archiveHeatmapSubtitleUntil.
  ///
  /// In zh, this message translates to:
  /// **'截至 {date} 的近 16 周 · 每格代表一天'**
  String archiveHeatmapSubtitleUntil(String date);

  /// No description provided for @archiveHeatmapFilteredPrefix.
  ///
  /// In zh, this message translates to:
  /// **'仅看「{tag}」· '**
  String archiveHeatmapFilteredPrefix(String tag);

  /// No description provided for @archiveHeatmapDetailNoRecords.
  ///
  /// In zh, this message translates to:
  /// **'这一天没有专注记录'**
  String get archiveHeatmapDetailNoRecords;

  /// No description provided for @archiveHeatmapDetail.
  ///
  /// In zh, this message translates to:
  /// **'{date} · {minutes} 分钟 · {count} 段专注'**
  String archiveHeatmapDetail(String date, int minutes, int count);

  /// No description provided for @archiveHeatmapViewDayRecords.
  ///
  /// In zh, this message translates to:
  /// **'查看记录'**
  String get archiveHeatmapViewDayRecords;

  /// No description provided for @archiveHeatCellDisabledSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{date} 不可查看'**
  String archiveHeatCellDisabledSemantics(String date);

  /// No description provided for @archiveFirstRunValue1.
  ///
  /// In zh, this message translates to:
  /// **'看清每段专注花在哪里'**
  String get archiveFirstRunValue1;

  /// No description provided for @archiveFirstRunValue2.
  ///
  /// In zh, this message translates to:
  /// **'回看任意一天、一周或一月'**
  String get archiveFirstRunValue2;

  /// No description provided for @archiveFirstRunValue3.
  ///
  /// In zh, this message translates to:
  /// **'用坚持日历记录长期积累'**
  String get archiveFirstRunValue3;

  /// No description provided for @archiveEmptyRangeTitle.
  ///
  /// In zh, this message translates to:
  /// **'{period}还没有专注记录'**
  String archiveEmptyRangeTitle(String period);

  /// No description provided for @archiveEmptyCustomTitle.
  ///
  /// In zh, this message translates to:
  /// **'所选区间还没有专注记录'**
  String get archiveEmptyCustomTitle;

  /// No description provided for @archiveEmptyFilteredTitle.
  ///
  /// In zh, this message translates to:
  /// **'这个区间没有「{tag}」的记录'**
  String archiveEmptyFilteredTitle(String tag);

  /// No description provided for @archiveViewLatestRecords.
  ///
  /// In zh, this message translates to:
  /// **'查看最近记录'**
  String get archiveViewLatestRecords;

  /// No description provided for @archiveRecordDayTotal.
  ///
  /// In zh, this message translates to:
  /// **'{date} {weekday} · {duration} · {count} 段'**
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  );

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

  /// No description provided for @storeTitle.
  ///
  /// In zh, this message translates to:
  /// **'山野商店'**
  String get storeTitle;

  /// No description provided for @storeFreeModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'全部路线免费开放'**
  String get storeFreeModeTitle;

  /// No description provided for @storeFreeModeBody.
  ///
  /// In zh, this message translates to:
  /// **'当前版本不含内购，全部路线与 Pro 权益免费体验。'**
  String get storeFreeModeBody;

  /// No description provided for @storeFreeModeBadge.
  ///
  /// In zh, this message translates to:
  /// **'免费版'**
  String get storeFreeModeBadge;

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
  /// **'确认清空全部旅程数据？'**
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

  /// No description provided for @onboardingCoverTitle.
  ///
  /// In zh, this message translates to:
  /// **'少一点喧嚣，\n多一步山野。'**
  String get onboardingCoverTitle;

  /// No description provided for @onboardingCoverBody.
  ///
  /// In zh, this message translates to:
  /// **'一本会随你走路的手记。每一次专注，都是路上的一页。'**
  String get onboardingCoverBody;

  /// No description provided for @onboardingCoverFootnote.
  ///
  /// In zh, this message translates to:
  /// **'无需注册 · 不采集位置'**
  String get onboardingCoverFootnote;

  /// No description provided for @onboardingCoverVolume.
  ///
  /// In zh, this message translates to:
  /// **'第一卷'**
  String get onboardingCoverVolume;

  /// No description provided for @onboardingCoverCta.
  ///
  /// In zh, this message translates to:
  /// **'翻开第一页'**
  String get onboardingCoverCta;

  /// No description provided for @onboardingRouteKicker.
  ///
  /// In zh, this message translates to:
  /// **'选路'**
  String get onboardingRouteKicker;

  /// No description provided for @onboardingRouteTitle.
  ///
  /// In zh, this message translates to:
  /// **'先选一条\n真实的路'**
  String get onboardingRouteTitle;

  /// No description provided for @onboardingRouteBody.
  ///
  /// In zh, this message translates to:
  /// **'武功山、富士山、TMB——路线来自真实轨迹，不是虚拟风景。'**
  String get onboardingRouteBody;

  /// No description provided for @onboardingRouteChip.
  ///
  /// In zh, this message translates to:
  /// **'真实轨迹'**
  String get onboardingRouteChip;

  /// No description provided for @onboardingRouteMistName.
  ///
  /// In zh, this message translates to:
  /// **'武功山'**
  String get onboardingRouteMistName;

  /// No description provided for @onboardingRouteMistMeta.
  ///
  /// In zh, this message translates to:
  /// **'龙山村 · 江西'**
  String get onboardingRouteMistMeta;

  /// No description provided for @onboardingRouteFujiName.
  ///
  /// In zh, this message translates to:
  /// **'富士山'**
  String get onboardingRouteFujiName;

  /// No description provided for @onboardingRouteFujiMeta.
  ///
  /// In zh, this message translates to:
  /// **'吉田线 · 日本'**
  String get onboardingRouteFujiMeta;

  /// No description provided for @onboardingRouteTmbName.
  ///
  /// In zh, this message translates to:
  /// **'环勃朗峰'**
  String get onboardingRouteTmbName;

  /// No description provided for @onboardingRouteTmbMeta.
  ///
  /// In zh, this message translates to:
  /// **'TMB · 法国'**
  String get onboardingRouteTmbMeta;

  /// No description provided for @onboardingConvertKicker.
  ///
  /// In zh, this message translates to:
  /// **'换算'**
  String get onboardingConvertKicker;

  /// No description provided for @onboardingConvertTitle.
  ///
  /// In zh, this message translates to:
  /// **'一分钟，\n一百米'**
  String get onboardingConvertTitle;

  /// No description provided for @onboardingConvertBody.
  ///
  /// In zh, this message translates to:
  /// **'专注时，旅者沿着真实路线前进。25 分钟，就是 2.50 公里。'**
  String get onboardingConvertBody;

  /// No description provided for @onboardingConvertClockLabel.
  ///
  /// In zh, this message translates to:
  /// **'专注时长'**
  String get onboardingConvertClockLabel;

  /// No description provided for @onboardingConvertDistanceLabel.
  ///
  /// In zh, this message translates to:
  /// **'行进距离'**
  String get onboardingConvertDistanceLabel;

  /// No description provided for @onboardingConvertNote.
  ///
  /// In zh, this message translates to:
  /// **'1 分钟 = 100 米 · 地球转过 0.25°'**
  String get onboardingConvertNote;

  /// No description provided for @onboardingGraceKicker.
  ///
  /// In zh, this message translates to:
  /// **'宽限'**
  String get onboardingGraceKicker;

  /// No description provided for @onboardingGraceTitle.
  ///
  /// In zh, this message translates to:
  /// **'离开一下\n进度还在'**
  String get onboardingGraceTitle;

  /// No description provided for @onboardingGraceBody.
  ///
  /// In zh, this message translates to:
  /// **'20 秒内切出不记分心；中途停下也会保存断点，下次从原地继续。'**
  String get onboardingGraceBody;

  /// No description provided for @onboardingGraceLive.
  ///
  /// In zh, this message translates to:
  /// **'专注中'**
  String get onboardingGraceLive;

  /// No description provided for @onboardingGraceRoute.
  ///
  /// In zh, this message translates to:
  /// **'武功山 · 发云界'**
  String get onboardingGraceRoute;

  /// No description provided for @onboardingGraceAway.
  ///
  /// In zh, this message translates to:
  /// **'已切出 {seconds}s'**
  String onboardingGraceAway(int seconds);

  /// No description provided for @onboardingGraceProgress.
  ///
  /// In zh, this message translates to:
  /// **'已走 {percent}%'**
  String onboardingGraceProgress(int percent);

  /// No description provided for @onboardingGraceRemaining.
  ///
  /// In zh, this message translates to:
  /// **'距终点 {distance} km'**
  String onboardingGraceRemaining(String distance);

  /// No description provided for @onboardingCollectKicker.
  ///
  /// In zh, this message translates to:
  /// **'收录'**
  String get onboardingCollectKicker;

  /// No description provided for @onboardingCollectTitle.
  ///
  /// In zh, this message translates to:
  /// **'走过的路\n会留下来'**
  String get onboardingCollectTitle;

  /// No description provided for @onboardingCollectBody.
  ///
  /// In zh, this message translates to:
  /// **'照片、奇遇与纪念品，自动收进这一卷手记。'**
  String get onboardingCollectBody;

  /// No description provided for @onboardingCollectCaption.
  ///
  /// In zh, this message translates to:
  /// **'日出 · 发云界'**
  String get onboardingCollectCaption;

  /// No description provided for @onboardingCollectTagPhoto.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get onboardingCollectTagPhoto;

  /// No description provided for @onboardingCollectTagEncounter.
  ///
  /// In zh, this message translates to:
  /// **'奇遇'**
  String get onboardingCollectTagEncounter;

  /// No description provided for @onboardingCollectTagKeepsake.
  ///
  /// In zh, this message translates to:
  /// **'纪念品'**
  String get onboardingCollectTagKeepsake;

  /// No description provided for @onboardingCollectStamp.
  ///
  /// In zh, this message translates to:
  /// **'纪念'**
  String get onboardingCollectStamp;

  /// No description provided for @onboardingPrivacyKicker.
  ///
  /// In zh, this message translates to:
  /// **'隐私'**
  String get onboardingPrivacyKicker;

  /// No description provided for @onboardingPrivacyTitle.
  ///
  /// In zh, this message translates to:
  /// **'只记路程\n不记你的位置'**
  String get onboardingPrivacyTitle;

  /// No description provided for @onboardingPrivacyBody.
  ///
  /// In zh, this message translates to:
  /// **'不请求定位、不需要账号，所有记录只留在这台设备上。'**
  String get onboardingPrivacyBody;

  /// No description provided for @onboardingPrivacyStart.
  ///
  /// In zh, this message translates to:
  /// **'起点'**
  String get onboardingPrivacyStart;

  /// No description provided for @onboardingPrivacyEnd.
  ///
  /// In zh, this message translates to:
  /// **'终点'**
  String get onboardingPrivacyEnd;

  /// No description provided for @onboardingPrivacyPoint1Title.
  ///
  /// In zh, this message translates to:
  /// **'零位置采集'**
  String get onboardingPrivacyPoint1Title;

  /// No description provided for @onboardingPrivacyPoint1Body.
  ///
  /// In zh, this message translates to:
  /// **'不请求定位权限，行进只由专注时长驱动'**
  String get onboardingPrivacyPoint1Body;

  /// No description provided for @onboardingPrivacyPoint2Title.
  ///
  /// In zh, this message translates to:
  /// **'无需账号'**
  String get onboardingPrivacyPoint2Title;

  /// No description provided for @onboardingPrivacyPoint2Body.
  ///
  /// In zh, this message translates to:
  /// **'打开就能走，没有注册和登录'**
  String get onboardingPrivacyPoint2Body;

  /// No description provided for @onboardingPrivacyPoint3Title.
  ///
  /// In zh, this message translates to:
  /// **'仅存本机'**
  String get onboardingPrivacyPoint3Title;

  /// No description provided for @onboardingPrivacyPoint3Body.
  ///
  /// In zh, this message translates to:
  /// **'记录留在这台设备上，不上传'**
  String get onboardingPrivacyPoint3Body;

  /// No description provided for @onboardingBeginKicker.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get onboardingBeginKicker;

  /// No description provided for @onboardingBeginTitle.
  ///
  /// In zh, this message translates to:
  /// **'第一段旅程\n从这里开始'**
  String get onboardingBeginTitle;

  /// No description provided for @onboardingBeginBody.
  ///
  /// In zh, this message translates to:
  /// **'我们已经为你翻开第一页。只差你走出第一步。'**
  String get onboardingBeginBody;

  /// No description provided for @onboardingBeginFootnote.
  ///
  /// In zh, this message translates to:
  /// **'可在「设置 · 重看引导」再次查看'**
  String get onboardingBeginFootnote;

  /// No description provided for @onboardingBeginEntry.
  ///
  /// In zh, this message translates to:
  /// **'今天，我走了 {distance} 公里。'**
  String onboardingBeginEntry(String distance);

  /// No description provided for @onboardingBeginSign.
  ///
  /// In zh, this message translates to:
  /// **'第一卷 · 第 1 页'**
  String get onboardingBeginSign;

  /// No description provided for @onboardingBeginStamp.
  ///
  /// In zh, this message translates to:
  /// **'第一卷'**
  String get onboardingBeginStamp;

  /// No description provided for @onboardingBeginNotifyTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注结束时提醒我'**
  String get onboardingBeginNotifyTitle;

  /// No description provided for @onboardingBeginNotifyBody.
  ///
  /// In zh, this message translates to:
  /// **'仅本地提醒，可随时关闭'**
  String get onboardingBeginNotifyBody;

  /// No description provided for @onboardingBeginCta.
  ///
  /// In zh, this message translates to:
  /// **'开始第一段旅程'**
  String get onboardingBeginCta;

  /// No description provided for @onboardingBackSemantics.
  ///
  /// In zh, this message translates to:
  /// **'返回上一页'**
  String get onboardingBackSemantics;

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

  /// No description provided for @onboardingNotifySemantics.
  ///
  /// In zh, this message translates to:
  /// **'开启专注结束通知'**
  String get onboardingNotifySemantics;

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

  /// No description provided for @partyWaitingCodeCopied.
  ///
  /// In zh, this message translates to:
  /// **'邀请码已复制'**
  String get partyWaitingCodeCopied;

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

  /// No description provided for @posterDateYmd.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月{day}日'**
  String posterDateYmd(int year, int month, int day);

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

  /// No description provided for @focusMomentWhisper.
  ///
  /// In zh, this message translates to:
  /// **'在{place}停了一会儿 · 拍下一张，记了几行（结束后可看）'**
  String focusMomentWhisper(String place);

  /// No description provided for @galleryPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得相册保存权限'**
  String get galleryPermissionDenied;

  /// 演示机器人队友昵称（专名）。zh_Hant 用「阿藍」，因 TC 字体子集未收录「嵐」
  ///
  /// In zh, this message translates to:
  /// **'阿岚'**
  String get partyRobotAlan;

  /// No description provided for @partyRobotXiaoye.
  ///
  /// In zh, this message translates to:
  /// **'小野'**
  String get partyRobotXiaoye;

  /// No description provided for @partyRobotAche.
  ///
  /// In zh, this message translates to:
  /// **'阿澈'**
  String get partyRobotAche;

  /// No description provided for @partyWaitingShareReady.
  ///
  /// In zh, this message translates to:
  /// **'已生成分享链接'**
  String get partyWaitingShareReady;

  /// No description provided for @motionOverlayRouteDetail.
  ///
  /// In zh, this message translates to:
  /// **'路线详情'**
  String get motionOverlayRouteDetail;

  /// No description provided for @motionOverlayDeparture.
  ///
  /// In zh, this message translates to:
  /// **'出发配置'**
  String get motionOverlayDeparture;

  /// No description provided for @motionOverlayFocusSession.
  ///
  /// In zh, this message translates to:
  /// **'专注中'**
  String get motionOverlayFocusSession;

  /// No description provided for @motionOverlayPartyWaiting.
  ///
  /// In zh, this message translates to:
  /// **'等待厅'**
  String get motionOverlayPartyWaiting;

  /// No description provided for @motionOverlaySettlement.
  ///
  /// In zh, this message translates to:
  /// **'专注结算'**
  String get motionOverlaySettlement;

  /// No description provided for @motionOverlayPartySettle.
  ///
  /// In zh, this message translates to:
  /// **'结伴合影'**
  String get motionOverlayPartySettle;

  /// No description provided for @exploreGlobeLightingLabel.
  ///
  /// In zh, this message translates to:
  /// **'昼夜模式'**
  String get exploreGlobeLightingLabel;

  /// No description provided for @exploreGlobeLightingDay.
  ///
  /// In zh, this message translates to:
  /// **'日间'**
  String get exploreGlobeLightingDay;

  /// No description provided for @exploreGlobeLightingFusion.
  ///
  /// In zh, this message translates to:
  /// **'融合'**
  String get exploreGlobeLightingFusion;

  /// No description provided for @exploreGlobeLightingNight.
  ///
  /// In zh, this message translates to:
  /// **'夜间'**
  String get exploreGlobeLightingNight;

  /// No description provided for @exploreGlobeBackToGlobal.
  ///
  /// In zh, this message translates to:
  /// **'回到全球'**
  String get exploreGlobeBackToGlobal;

  /// No description provided for @exploreGlobeLabelAsia.
  ///
  /// In zh, this message translates to:
  /// **'亚洲'**
  String get exploreGlobeLabelAsia;

  /// No description provided for @exploreGlobeLabelEurope.
  ///
  /// In zh, this message translates to:
  /// **'欧洲'**
  String get exploreGlobeLabelEurope;

  /// No description provided for @exploreGlobeLabelAfrica.
  ///
  /// In zh, this message translates to:
  /// **'非洲'**
  String get exploreGlobeLabelAfrica;

  /// No description provided for @exploreGlobeLabelNorthAmerica.
  ///
  /// In zh, this message translates to:
  /// **'北美洲'**
  String get exploreGlobeLabelNorthAmerica;

  /// No description provided for @exploreGlobeLabelSouthAmerica.
  ///
  /// In zh, this message translates to:
  /// **'南美洲'**
  String get exploreGlobeLabelSouthAmerica;

  /// No description provided for @exploreGlobeLabelOceania.
  ///
  /// In zh, this message translates to:
  /// **'大洋洲'**
  String get exploreGlobeLabelOceania;

  /// No description provided for @exploreGlobeLabelAntarctica.
  ///
  /// In zh, this message translates to:
  /// **'南极洲'**
  String get exploreGlobeLabelAntarctica;

  /// No description provided for @exploreGlobeLabelPacific.
  ///
  /// In zh, this message translates to:
  /// **'太平洋'**
  String get exploreGlobeLabelPacific;

  /// No description provided for @exploreGlobeLabelAtlantic.
  ///
  /// In zh, this message translates to:
  /// **'大西洋'**
  String get exploreGlobeLabelAtlantic;

  /// No description provided for @exploreGlobeLabelIndian.
  ///
  /// In zh, this message translates to:
  /// **'印度洋'**
  String get exploreGlobeLabelIndian;

  /// No description provided for @archiveDevMockTitle.
  ///
  /// In zh, this message translates to:
  /// **'模拟数据'**
  String get archiveDevMockTitle;

  /// No description provided for @archiveDevMockHint.
  ///
  /// In zh, this message translates to:
  /// **'仅调试可见 · 不写入数据库'**
  String get archiveDevMockHint;

  /// No description provided for @archiveDevMockActive.
  ///
  /// In zh, this message translates to:
  /// **'已填充 {count} 条模拟记录'**
  String archiveDevMockActive(int count);

  /// No description provided for @archiveDevMockFill.
  ///
  /// In zh, this message translates to:
  /// **'填充模拟数据'**
  String get archiveDevMockFill;

  /// No description provided for @archiveDevMockClear.
  ///
  /// In zh, this message translates to:
  /// **'一键清除'**
  String get archiveDevMockClear;

  /// No description provided for @journalPassportCoverTitle.
  ///
  /// In zh, this message translates to:
  /// **'专注山径贴纸集'**
  String get journalPassportCoverTitle;

  /// No description provided for @journalPassportCoverSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{rank} · 已点亮 {claimed} / {total} 枚'**
  String journalPassportCoverSubtitle(String rank, int claimed, int total);

  /// No description provided for @journalPassportStatsTitle.
  ///
  /// In zh, this message translates to:
  /// **'山行足迹记录'**
  String get journalPassportStatsTitle;

  /// No description provided for @journalPassportStatsLine.
  ///
  /// In zh, this message translates to:
  /// **'专注 {hours}h · 徒步 {km} km · 手记 {journals} 篇'**
  String journalPassportStatsLine(String hours, String km, int journals);

  /// No description provided for @journalPassportClaimableReminder.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 枚山径贴纸已达标可揭开'**
  String journalPassportClaimableReminder(int count);

  /// No description provided for @journalPassportGoReveal.
  ///
  /// In zh, this message translates to:
  /// **'去揭开'**
  String get journalPassportGoReveal;

  /// No description provided for @journalPassportDirectoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'{total} 枚贴纸页码目录'**
  String journalPassportDirectoryTitle(int total);

  /// No description provided for @journalPassportDirectoryHint.
  ///
  /// In zh, this message translates to:
  /// **'点击行翻至对应内页'**
  String get journalPassportDirectoryHint;

  /// No description provided for @journalPassportDirectoryUnlockTag.
  ///
  /// In zh, this message translates to:
  /// **'· 可解锁'**
  String get journalPassportDirectoryUnlockTag;

  /// No description provided for @journalPassportFooterMotto.
  ///
  /// In zh, this message translates to:
  /// **'记录走过的路，而非考核自己'**
  String get journalPassportFooterMotto;

  /// No description provided for @journalPassportCoverLabel.
  ///
  /// In zh, this message translates to:
  /// **'扉页'**
  String get journalPassportCoverLabel;

  /// No description provided for @journalPassportCoverPageCounter.
  ///
  /// In zh, this message translates to:
  /// **'01 / {total} · {label}'**
  String journalPassportCoverPageCounter(String total, String label);

  /// No description provided for @journalPassportChapter1Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN A · 01'**
  String get journalPassportChapter1Code;

  /// No description provided for @journalPassportChapter1Short.
  ///
  /// In zh, this message translates to:
  /// **'专注深度'**
  String get journalPassportChapter1Short;

  /// No description provided for @journalPassportChapter1Title.
  ///
  /// In zh, this message translates to:
  /// **'启程与心境'**
  String get journalPassportChapter1Title;

  /// No description provided for @journalPassportChapter1Note.
  ///
  /// In zh, this message translates to:
  /// **'专注本身就是旅行，慢慢走也很好。'**
  String get journalPassportChapter1Note;

  /// No description provided for @journalPassportChapter2Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN A & B'**
  String get journalPassportChapter2Code;

  /// No description provided for @journalPassportChapter2Short.
  ///
  /// In zh, this message translates to:
  /// **'深林初行'**
  String get journalPassportChapter2Short;

  /// No description provided for @journalPassportChapter2Title.
  ///
  /// In zh, this message translates to:
  /// **'深林与步履'**
  String get journalPassportChapter2Title;

  /// No description provided for @journalPassportChapter2Note.
  ///
  /// In zh, this message translates to:
  /// **'穿过林间光影，每一步都算数。'**
  String get journalPassportChapter2Note;

  /// No description provided for @journalPassportChapter3Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN B · 02'**
  String get journalPassportChapter3Code;

  /// No description provided for @journalPassportChapter3Short.
  ///
  /// In zh, this message translates to:
  /// **'节律晨昏'**
  String get journalPassportChapter3Short;

  /// No description provided for @journalPassportChapter3Title.
  ///
  /// In zh, this message translates to:
  /// **'晨昏与节律'**
  String get journalPassportChapter3Title;

  /// No description provided for @journalPassportChapter3Note.
  ///
  /// In zh, this message translates to:
  /// **'保持松弛而持久的节律，不赶时间。'**
  String get journalPassportChapter3Note;

  /// No description provided for @journalPassportChapter4Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN C · 03'**
  String get journalPassportChapter4Code;

  /// No description provided for @journalPassportChapter4Short.
  ///
  /// In zh, this message translates to:
  /// **'路线探索'**
  String get journalPassportChapter4Short;

  /// No description provided for @journalPassportChapter4Title.
  ///
  /// In zh, this message translates to:
  /// **'山脊与里程'**
  String get journalPassportChapter4Title;

  /// No description provided for @journalPassportChapter4Note.
  ///
  /// In zh, this message translates to:
  /// **'翻过山脊，每一条小径都有回响。'**
  String get journalPassportChapter4Note;

  /// No description provided for @journalPassportChapter5Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN C & D'**
  String get journalPassportChapter5Code;

  /// No description provided for @journalPassportChapter5Short.
  ///
  /// In zh, this message translates to:
  /// **'远行奇遇'**
  String get journalPassportChapter5Short;

  /// No description provided for @journalPassportChapter5Title.
  ///
  /// In zh, this message translates to:
  /// **'远方与奇遇'**
  String get journalPassportChapter5Title;

  /// No description provided for @journalPassportChapter5Note.
  ///
  /// In zh, this message translates to:
  /// **'偶遇山间信件，记下不期而遇的惊喜。'**
  String get journalPassportChapter5Note;

  /// No description provided for @journalPassportChapter6Code.
  ///
  /// In zh, this message translates to:
  /// **'DOMAIN D · 04'**
  String get journalPassportChapter6Code;

  /// No description provided for @journalPassportChapter6Short.
  ///
  /// In zh, this message translates to:
  /// **'收藏手记'**
  String get journalPassportChapter6Short;

  /// No description provided for @journalPassportChapter6Title.
  ///
  /// In zh, this message translates to:
  /// **'行囊与拾光'**
  String get journalPassportChapter6Title;

  /// No description provided for @journalPassportChapter6Note.
  ///
  /// In zh, this message translates to:
  /// **'把走过的山径与光影，温柔收进册页。'**
  String get journalPassportChapter6Note;

  /// No description provided for @journalPassportTapToUnlock.
  ///
  /// In zh, this message translates to:
  /// **'点击解锁贴纸'**
  String get journalPassportTapToUnlock;

  /// No description provided for @journalPassportPageCounter.
  ///
  /// In zh, this message translates to:
  /// **'{page} / {total}'**
  String journalPassportPageCounter(String page, String total);

  /// No description provided for @journalPassportActionCover.
  ///
  /// In zh, this message translates to:
  /// **'扉页目录'**
  String get journalPassportActionCover;

  /// No description provided for @journalPassportActionPending.
  ///
  /// In zh, this message translates to:
  /// **'待解锁 ({count})'**
  String journalPassportActionPending(int count);

  /// No description provided for @journalPassportActionStudio.
  ///
  /// In zh, this message translates to:
  /// **'去创作台'**
  String get journalPassportActionStudio;

  /// No description provided for @journalPassportActionSavePage.
  ///
  /// In zh, this message translates to:
  /// **'存此页'**
  String get journalPassportActionSavePage;

  /// No description provided for @journalPassportActionSaving.
  ///
  /// In zh, this message translates to:
  /// **'导出中'**
  String get journalPassportActionSaving;

  /// No description provided for @journalPassportDetailLockedHint.
  ///
  /// In zh, this message translates to:
  /// **'达成条件后可揭开彩色贴纸'**
  String get journalPassportDetailLockedHint;

  /// No description provided for @journalPassportDetailHint.
  ///
  /// In zh, this message translates to:
  /// **'滑动贴纸可体验 3D 视差、闪光与反光'**
  String get journalPassportDetailHint;

  /// No description provided for @journalPassportDetailProgress.
  ///
  /// In zh, this message translates to:
  /// **'当前进度：{current} / {target} {unit}'**
  String journalPassportDetailProgress(String current, int target, String unit);

  /// No description provided for @journalPassportClaimedOn.
  ///
  /// In zh, this message translates to:
  /// **'已收录 {date}'**
  String journalPassportClaimedOn(String date);

  /// No description provided for @journalPassportRewardTitle.
  ///
  /// In zh, this message translates to:
  /// **'附赠：{label}'**
  String journalPassportRewardTitle(String label);

  /// No description provided for @journalPassportClaimReveal.
  ///
  /// In zh, this message translates to:
  /// **'揭开贴纸并收录'**
  String get journalPassportClaimReveal;

  /// No description provided for @journalPassportGoJournal.
  ///
  /// In zh, this message translates to:
  /// **'去记录手账'**
  String get journalPassportGoJournal;

  /// No description provided for @journalPassportUseReward.
  ///
  /// In zh, this message translates to:
  /// **'去创作台使用'**
  String get journalPassportUseReward;

  /// No description provided for @journalPassportExportSticker.
  ///
  /// In zh, this message translates to:
  /// **'导出单图 PNG'**
  String get journalPassportExportSticker;

  /// No description provided for @journalPassportStickerExported.
  ///
  /// In zh, this message translates to:
  /// **'已导出透明底贴纸「{title}.png」'**
  String journalPassportStickerExported(String title);

  /// No description provided for @journalPassportCloseDetail.
  ///
  /// In zh, this message translates to:
  /// **'关闭详情'**
  String get journalPassportCloseDetail;

  /// No description provided for @journalPassportRewardPaper.
  ///
  /// In zh, this message translates to:
  /// **'画纸'**
  String get journalPassportRewardPaper;

  /// No description provided for @journalPassportRewardSticker.
  ///
  /// In zh, this message translates to:
  /// **'贴纸'**
  String get journalPassportRewardSticker;

  /// No description provided for @journalPassportClaimSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已揭开并收录「{title}」'**
  String journalPassportClaimSuccess(String title);

  /// No description provided for @journalPassportRhythmFirstDay.
  ///
  /// In zh, this message translates to:
  /// **'首日'**
  String get journalPassportRhythmFirstDay;

  /// No description provided for @journalPassportRhythmFirstWeek.
  ///
  /// In zh, this message translates to:
  /// **'首周'**
  String get journalPassportRhythmFirstWeek;

  /// No description provided for @journalPassportRhythmFirstMonth.
  ///
  /// In zh, this message translates to:
  /// **'首月'**
  String get journalPassportRhythmFirstMonth;

  /// No description provided for @journalPassportRhythmMidTerm.
  ///
  /// In zh, this message translates to:
  /// **'中期'**
  String get journalPassportRhythmMidTerm;

  /// No description provided for @journalPassportRhythmLongTerm.
  ///
  /// In zh, this message translates to:
  /// **'长线'**
  String get journalPassportRhythmLongTerm;

  /// No description provided for @journalPassportUnitSessions.
  ///
  /// In zh, this message translates to:
  /// **'次专注'**
  String get journalPassportUnitSessions;

  /// No description provided for @journalPassportUnitMinutes.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get journalPassportUnitMinutes;

  /// No description provided for @journalPassportUnitZeroDistractSessions.
  ///
  /// In zh, this message translates to:
  /// **'次零分心'**
  String get journalPassportUnitZeroDistractSessions;

  /// No description provided for @journalPassportUnitDays.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get journalPassportUnitDays;

  /// No description provided for @journalPassportUnitDawnSessions.
  ///
  /// In zh, this message translates to:
  /// **'次晨行'**
  String get journalPassportUnitDawnSessions;

  /// No description provided for @journalPassportUnitNightSessions.
  ///
  /// In zh, this message translates to:
  /// **'次夜行'**
  String get journalPassportUnitNightSessions;

  /// No description provided for @journalPassportUnitRoutes.
  ///
  /// In zh, this message translates to:
  /// **'条路线'**
  String get journalPassportUnitRoutes;

  /// No description provided for @journalPassportUnitKilometers.
  ///
  /// In zh, this message translates to:
  /// **'公里'**
  String get journalPassportUnitKilometers;

  /// No description provided for @journalPassportUnitRevisits.
  ///
  /// In zh, this message translates to:
  /// **'次重访'**
  String get journalPassportUnitRevisits;

  /// No description provided for @journalPassportUnitRouteRuns.
  ///
  /// In zh, this message translates to:
  /// **'次走完'**
  String get journalPassportUnitRouteRuns;

  /// No description provided for @journalPassportUnitStrokes.
  ///
  /// In zh, this message translates to:
  /// **'条笔迹'**
  String get journalPassportUnitStrokes;

  /// No description provided for @journalPassportUnitExports.
  ///
  /// In zh, this message translates to:
  /// **'次导出'**
  String get journalPassportUnitExports;

  /// No description provided for @journalPassportUnitJournalPages.
  ///
  /// In zh, this message translates to:
  /// **'篇手账'**
  String get journalPassportUnitJournalPages;

  /// No description provided for @journalPassportUnitPhotos.
  ///
  /// In zh, this message translates to:
  /// **'张照片'**
  String get journalPassportUnitPhotos;

  /// No description provided for @journalPassportRewardDaisyLabel.
  ///
  /// In zh, this message translates to:
  /// **'手绘小雏菊贴纸'**
  String get journalPassportRewardDaisyLabel;

  /// No description provided for @journalPassportRewardDaisyDesc.
  ///
  /// In zh, this message translates to:
  /// **'明快暖黄花蕊的小雏菊插画贴纸，可在创作台使用'**
  String get journalPassportRewardDaisyDesc;

  /// No description provided for @journalPassportRewardCyanotypeLabel.
  ///
  /// In zh, this message translates to:
  /// **'星空蓝晒画纸'**
  String get journalPassportRewardCyanotypeLabel;

  /// No description provided for @journalPassportRewardCyanotypeDesc.
  ///
  /// In zh, this message translates to:
  /// **'深普鲁士蓝显影星点底纹，配金墨文字'**
  String get journalPassportRewardCyanotypeDesc;

  /// No description provided for @journalPassportRewardBoardingPassLabel.
  ///
  /// In zh, this message translates to:
  /// **'登机牌存根贴纸'**
  String get journalPassportRewardBoardingPassLabel;

  /// No description provided for @journalPassportRewardBoardingPassDesc.
  ///
  /// In zh, this message translates to:
  /// **'经典航班撕角存根，增添旅途叙事感'**
  String get journalPassportRewardBoardingPassDesc;

  /// No description provided for @journalPassportRewardParchmentLabel.
  ///
  /// In zh, this message translates to:
  /// **'羊皮航海图画纸'**
  String get journalPassportRewardParchmentLabel;

  /// No description provided for @journalPassportRewardParchmentDesc.
  ///
  /// In zh, this message translates to:
  /// **'带有经纬网格与羊皮肌理的限定底纸'**
  String get journalPassportRewardParchmentDesc;

  /// No description provided for @journalPassportRewardStarOrbitLabel.
  ///
  /// In zh, this message translates to:
  /// **'金色星轨徽章贴纸'**
  String get journalPassportRewardStarOrbitLabel;

  /// No description provided for @journalPassportRewardStarOrbitDesc.
  ///
  /// In zh, this message translates to:
  /// **'星环与赤色星点徽章，点亮压轴手账'**
  String get journalPassportRewardStarOrbitDesc;

  /// No description provided for @journalPassportRewardPostPigeonLabel.
  ///
  /// In zh, this message translates to:
  /// **'复古邮戳信鸽贴纸'**
  String get journalPassportRewardPostPigeonLabel;

  /// No description provided for @journalPassportRewardPostPigeonDesc.
  ///
  /// In zh, this message translates to:
  /// **'衔着航空信封的森林绿线描邮鸽贴纸'**
  String get journalPassportRewardPostPigeonDesc;

  /// No description provided for @journalPassportRewardWaxSealLabel.
  ///
  /// In zh, this message translates to:
  /// **'火漆蜡封贴纸'**
  String get journalPassportRewardWaxSealLabel;

  /// No description provided for @journalPassportRewardWaxSealDesc.
  ///
  /// In zh, this message translates to:
  /// **'朱红复古火漆印章，可贴在手账边角'**
  String get journalPassportRewardWaxSealDesc;

  /// No description provided for @journalPassportRewardSakuraLabel.
  ///
  /// In zh, this message translates to:
  /// **'樱花粉笺画纸'**
  String get journalPassportRewardSakuraLabel;

  /// No description provided for @journalPassportRewardSakuraDesc.
  ///
  /// In zh, this message translates to:
  /// **'温柔横线信笺质感，适合春樱与轻旅记'**
  String get journalPassportRewardSakuraDesc;

  /// No description provided for @journalPassportFilterAria.
  ///
  /// In zh, this message translates to:
  /// **'贴纸状态筛选'**
  String get journalPassportFilterAria;

  /// No description provided for @journalPassportFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部 {count}'**
  String journalPassportFilterAll(int count);

  /// No description provided for @journalPassportFilterClaimable.
  ///
  /// In zh, this message translates to:
  /// **'待揭 {count}'**
  String journalPassportFilterClaimable(int count);

  /// No description provided for @journalPassportFilterClaimed.
  ///
  /// In zh, this message translates to:
  /// **'已收 {count}'**
  String journalPassportFilterClaimed(int count);

  /// No description provided for @journalPassportFilterLocked.
  ///
  /// In zh, this message translates to:
  /// **'未解 {count}'**
  String journalPassportFilterLocked(int count);

  /// No description provided for @journalPassportEmptyFilter.
  ///
  /// In zh, this message translates to:
  /// **'当前分类暂无贴纸'**
  String get journalPassportEmptyFilter;

  /// No description provided for @journalPassportShowAll.
  ///
  /// In zh, this message translates to:
  /// **'显示全部'**
  String get journalPassportShowAll;

  /// No description provided for @journalPassportTapToReveal.
  ///
  /// In zh, this message translates to:
  /// **'点击揭开'**
  String get journalPassportTapToReveal;

  /// No description provided for @journalPassportCollected.
  ///
  /// In zh, this message translates to:
  /// **'已收录'**
  String get journalPassportCollected;

  /// No description provided for @journalPassportStatsCompact.
  ///
  /// In zh, this message translates to:
  /// **'{hours}h · {km}km · {journals}篇'**
  String journalPassportStatsCompact(String hours, String km, int journals);

  /// No description provided for @journalPassportPreviousPage.
  ///
  /// In zh, this message translates to:
  /// **'上一页'**
  String get journalPassportPreviousPage;

  /// No description provided for @journalPassportNextPage.
  ///
  /// In zh, this message translates to:
  /// **'下一页'**
  String get journalPassportNextPage;

  /// No description provided for @mapPinCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String mapPinCount(int count);

  /// No description provided for @mapPinDistance.
  ///
  /// In zh, this message translates to:
  /// **'{km} km'**
  String mapPinDistance(String km);

  /// No description provided for @mapPinSemantics.
  ///
  /// In zh, this message translates to:
  /// **'查看 {name} 的 {count} 条徒步路线'**
  String mapPinSemantics(String name, int count);

  /// No description provided for @mapAttributionLabel.
  ///
  /// In zh, this message translates to:
  /// **'地图数据来源'**
  String get mapAttributionLabel;

  /// No description provided for @roamEntryTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游模式'**
  String get roamEntryTitle;

  /// No description provided for @roamPlacesSection.
  ///
  /// In zh, this message translates to:
  /// **'漫游地点'**
  String get roamPlacesSection;

  /// No description provided for @roamPlaceCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个地点'**
  String roamPlaceCount(int count);

  /// No description provided for @roamStart.
  ///
  /// In zh, this message translates to:
  /// **'开始漫游'**
  String get roamStart;

  /// No description provided for @roamDurationMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String roamDurationMinutes(int minutes);

  /// No description provided for @roamNoDestinationHint.
  ///
  /// In zh, this message translates to:
  /// **'无目的地 · 沿真实街道漫游'**
  String get roamNoDestinationHint;

  /// No description provided for @roamPlaceBestTime.
  ///
  /// In zh, this message translates to:
  /// **'最佳时段：{time}'**
  String roamPlaceBestTime(String time);

  /// No description provided for @roamPlaceDurationRange.
  ///
  /// In zh, this message translates to:
  /// **'预计 {min}–{max} 分钟'**
  String roamPlaceDurationRange(int min, int max);

  /// No description provided for @roamTargetDistance.
  ///
  /// In zh, this message translates to:
  /// **'目标里程约 {km} km'**
  String roamTargetDistance(String km);

  /// No description provided for @roamTimerHintCountdown.
  ///
  /// In zh, this message translates to:
  /// **'设定 5–90 分钟，到点结束'**
  String get roamTimerHintCountdown;

  /// No description provided for @roamTimerHintCountup.
  ///
  /// In zh, this message translates to:
  /// **'正计时，上限 90 分钟'**
  String get roamTimerHintCountup;

  /// No description provided for @roamTimerHintPomodoro.
  ///
  /// In zh, this message translates to:
  /// **'专注 10–60 分钟，按番茄节奏休息'**
  String get roamTimerHintPomodoro;

  /// No description provided for @roamCountupCap.
  ///
  /// In zh, this message translates to:
  /// **'正计时 · 上限 90 分钟'**
  String get roamCountupCap;

  /// No description provided for @roamDepartureTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游出发配置'**
  String get roamDepartureTitle;

  /// No description provided for @roamPlaceSheetClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭地点卡'**
  String get roamPlaceSheetClose;

  /// No description provided for @roamPlaceDurationLabel.
  ///
  /// In zh, this message translates to:
  /// **'漫游时长'**
  String get roamPlaceDurationLabel;

  /// No description provided for @roamPlaceTagsLabel.
  ///
  /// In zh, this message translates to:
  /// **'标签'**
  String get roamPlaceTagsLabel;

  /// No description provided for @roamPlaceCardSemantics.
  ///
  /// In zh, this message translates to:
  /// **'漫游地点 {name}，{region}'**
  String roamPlaceCardSemantics(String name, String region);

  /// No description provided for @roamReady.
  ///
  /// In zh, this message translates to:
  /// **'准备漫游'**
  String get roamReady;

  /// No description provided for @roamFocusTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游中'**
  String get roamFocusTitle;

  /// No description provided for @roamSessionPlaceholderTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游会话已就绪'**
  String get roamSessionPlaceholderTitle;

  /// No description provided for @roamSessionPlaceholderBody.
  ///
  /// In zh, this message translates to:
  /// **'漫游专注页将在下一批次接入；路线与路过点已生成。'**
  String get roamSessionPlaceholderBody;

  /// No description provided for @roamSessionClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭漫游会话'**
  String get roamSessionClose;

  /// No description provided for @roamSessionEncounters.
  ///
  /// In zh, this message translates to:
  /// **'沿途路过 {count} 处'**
  String roamSessionEncounters(int count);

  /// No description provided for @roamGraphLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'漫游数据加载失败'**
  String get roamGraphLoadFailed;

  /// No description provided for @roamRouteMissing.
  ///
  /// In zh, this message translates to:
  /// **'未找到漫游地点'**
  String get roamRouteMissing;

  /// No description provided for @roamPoiCategoryCafe.
  ///
  /// In zh, this message translates to:
  /// **'咖啡'**
  String get roamPoiCategoryCafe;

  /// No description provided for @roamPoiCategoryBakery.
  ///
  /// In zh, this message translates to:
  /// **'面包'**
  String get roamPoiCategoryBakery;

  /// No description provided for @roamPoiCategoryBookshop.
  ///
  /// In zh, this message translates to:
  /// **'书店'**
  String get roamPoiCategoryBookshop;

  /// No description provided for @roamPoiCategorySight.
  ///
  /// In zh, this message translates to:
  /// **'风景'**
  String get roamPoiCategorySight;

  /// No description provided for @roamPoiCategoryHeritage.
  ///
  /// In zh, this message translates to:
  /// **'老建筑'**
  String get roamPoiCategoryHeritage;

  /// No description provided for @roamPoiCategoryMuseum.
  ///
  /// In zh, this message translates to:
  /// **'博物馆'**
  String get roamPoiCategoryMuseum;

  /// No description provided for @roamPoiCategoryPark.
  ///
  /// In zh, this message translates to:
  /// **'公园'**
  String get roamPoiCategoryPark;

  /// No description provided for @roamPoiCategoryFood.
  ///
  /// In zh, this message translates to:
  /// **'小馆子'**
  String get roamPoiCategoryFood;

  /// No description provided for @roamPoiCategoryBar.
  ///
  /// In zh, this message translates to:
  /// **'小酒馆'**
  String get roamPoiCategoryBar;

  /// No description provided for @roamPoiCategorySweets.
  ///
  /// In zh, this message translates to:
  /// **'甜品'**
  String get roamPoiCategorySweets;

  /// No description provided for @roamPoiCategoryShop.
  ///
  /// In zh, this message translates to:
  /// **'小店'**
  String get roamPoiCategoryShop;

  /// No description provided for @roamPoiCategoryCulture.
  ///
  /// In zh, this message translates to:
  /// **'剧场'**
  String get roamPoiCategoryCulture;

  /// No description provided for @roamPlaceParisName.
  ///
  /// In zh, this message translates to:
  /// **'巴黎'**
  String get roamPlaceParisName;

  /// No description provided for @roamPlaceParisEnglishName.
  ///
  /// In zh, this message translates to:
  /// **'Paris'**
  String get roamPlaceParisEnglishName;

  /// No description provided for @roamPlaceParisRegion.
  ///
  /// In zh, this message translates to:
  /// **'玛黑区 · 塞纳河左岸'**
  String get roamPlaceParisRegion;

  /// No description provided for @roamPlaceParisBlurb.
  ///
  /// In zh, this message translates to:
  /// **'沿着玛黑区的小巷和塞纳河岸慢慢走，咖啡店、旧书店和桥上的风会自己出现。'**
  String get roamPlaceParisBlurb;

  /// No description provided for @roamPlaceParisTags.
  ///
  /// In zh, this message translates to:
  /// **'咖啡 · 书店 · 河岸'**
  String get roamPlaceParisTags;

  /// No description provided for @roamPlaceParisBestTime.
  ///
  /// In zh, this message translates to:
  /// **'清晨或傍晚'**
  String get roamPlaceParisBestTime;

  /// No description provided for @roamPlaceKyotoName.
  ///
  /// In zh, this message translates to:
  /// **'京都'**
  String get roamPlaceKyotoName;

  /// No description provided for @roamPlaceKyotoEnglishName.
  ///
  /// In zh, this message translates to:
  /// **'Kyoto'**
  String get roamPlaceKyotoEnglishName;

  /// No description provided for @roamPlaceKyotoRegion.
  ///
  /// In zh, this message translates to:
  /// **'祇园 · 东山'**
  String get roamPlaceKyotoRegion;

  /// No description provided for @roamPlaceKyotoBlurb.
  ///
  /// In zh, this message translates to:
  /// **'从祇园的石板路拐进东山的巷子，茶屋、寺院和旧书店藏在每一个转角。'**
  String get roamPlaceKyotoBlurb;

  /// No description provided for @roamPlaceKyotoTags.
  ///
  /// In zh, this message translates to:
  /// **'古街 · 茶屋 · 寺院'**
  String get roamPlaceKyotoTags;

  /// No description provided for @roamPlaceKyotoBestTime.
  ///
  /// In zh, this message translates to:
  /// **'清晨或黄昏'**
  String get roamPlaceKyotoBestTime;

  /// No description provided for @roamPlaceGulangyuName.
  ///
  /// In zh, this message translates to:
  /// **'鼓浪屿'**
  String get roamPlaceGulangyuName;

  /// No description provided for @roamPlaceGulangyuEnglishName.
  ///
  /// In zh, this message translates to:
  /// **'Gulangyu'**
  String get roamPlaceGulangyuEnglishName;

  /// No description provided for @roamPlaceGulangyuRegion.
  ///
  /// In zh, this message translates to:
  /// **'厦门 · 鼓浪屿'**
  String get roamPlaceGulangyuRegion;

  /// No description provided for @roamPlaceGulangyuBlurb.
  ///
  /// In zh, this message translates to:
  /// **'没有汽车的岛上，沿着老别墅和海边的小路走，书店、咖啡馆和琴声会陪你一段。'**
  String get roamPlaceGulangyuBlurb;

  /// No description provided for @roamPlaceGulangyuTags.
  ///
  /// In zh, this message translates to:
  /// **'海岛 · 老别墅 · 咖啡馆'**
  String get roamPlaceGulangyuTags;

  /// No description provided for @roamPlaceGulangyuBestTime.
  ///
  /// In zh, this message translates to:
  /// **'上午或傍晚'**
  String get roamPlaceGulangyuBestTime;

  /// No description provided for @roamWalkedKm.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {distance}'**
  String roamWalkedKm(String distance);

  /// No description provided for @roamPaused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停漫游'**
  String get roamPaused;

  /// No description provided for @roamPausedHint.
  ///
  /// In zh, this message translates to:
  /// **'计时与脚步已停住，点击继续按钮接着走'**
  String get roamPausedHint;

  /// No description provided for @roamEndConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'结束这次漫游？'**
  String get roamEndConfirmTitle;

  /// No description provided for @roamEndConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {minutes} 分钟 · {distance}，结束后会记录这次漫游。'**
  String roamEndConfirmMessage(int minutes, String distance);

  /// No description provided for @roamContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续漫游'**
  String get roamContinue;

  /// No description provided for @roamEndConfirm.
  ///
  /// In zh, this message translates to:
  /// **'结束漫游'**
  String get roamEndConfirm;

  /// No description provided for @roamTargetReached.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {minutes} 分钟'**
  String roamTargetReached(int minutes);

  /// No description provided for @roamTargetPrompt.
  ///
  /// In zh, this message translates to:
  /// **'时间到了，想继续走一会儿，还是现在就结束？'**
  String get roamTargetPrompt;

  /// No description provided for @roamWeatherFallback.
  ///
  /// In zh, this message translates to:
  /// **'街角的风正好'**
  String get roamWeatherFallback;

  /// No description provided for @roamSettleTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游结束'**
  String get roamSettleTitle;

  /// No description provided for @roamSettleSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{place} · 漫无目的地走了一会儿'**
  String roamSettleSubtitle(String place);

  /// No description provided for @roamSettleDuration.
  ///
  /// In zh, this message translates to:
  /// **'专注 {minutes} 分钟'**
  String roamSettleDuration(int minutes);

  /// No description provided for @roamSettleEncounters.
  ///
  /// In zh, this message translates to:
  /// **'路过 {count} 处'**
  String roamSettleEncounters(int count);

  /// No description provided for @roamSettleBackHome.
  ///
  /// In zh, this message translates to:
  /// **'返回首页'**
  String get roamSettleBackHome;

  /// No description provided for @encounterToastTitle.
  ///
  /// In zh, this message translates to:
  /// **'路过 · {name}'**
  String encounterToastTitle(String name);

  /// No description provided for @encounterToastSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{line}'**
  String encounterToastSubtitle(String line);

  /// No description provided for @roamShortCafe.
  ///
  /// In zh, this message translates to:
  /// **'咖啡香飘了出来'**
  String get roamShortCafe;

  /// No description provided for @roamShortBakery.
  ///
  /// In zh, this message translates to:
  /// **'刚出炉的面包香'**
  String get roamShortBakery;

  /// No description provided for @roamShortBookshop.
  ///
  /// In zh, this message translates to:
  /// **'橱窗里摆着旧书'**
  String get roamShortBookshop;

  /// No description provided for @roamShortSight.
  ///
  /// In zh, this message translates to:
  /// **'这里的风景值得停一停'**
  String get roamShortSight;

  /// No description provided for @roamShortHeritage.
  ///
  /// In zh, this message translates to:
  /// **'老建筑在街角静静站着'**
  String get roamShortHeritage;

  /// No description provided for @roamShortMuseum.
  ///
  /// In zh, this message translates to:
  /// **'博物馆的门廊很安静'**
  String get roamShortMuseum;

  /// No description provided for @roamShortPark.
  ///
  /// In zh, this message translates to:
  /// **'树影里透下一点光'**
  String get roamShortPark;

  /// No description provided for @roamShortFood.
  ///
  /// In zh, this message translates to:
  /// **'小馆子里飘出饭菜香'**
  String get roamShortFood;

  /// No description provided for @roamShortBar.
  ///
  /// In zh, this message translates to:
  /// **'小酒馆的灯亮着'**
  String get roamShortBar;

  /// No description provided for @roamShortSweets.
  ///
  /// In zh, this message translates to:
  /// **'橱窗里的甜点很诱人'**
  String get roamShortSweets;

  /// No description provided for @roamShortShop.
  ///
  /// In zh, this message translates to:
  /// **'小店门口摆着些小物'**
  String get roamShortShop;

  /// No description provided for @roamShortCulture.
  ///
  /// In zh, this message translates to:
  /// **'剧场门口贴着海报'**
  String get roamShortCulture;

  /// No description provided for @roamJournalTitle.
  ///
  /// In zh, this message translates to:
  /// **'{place} · 漫无目的地走了一会儿'**
  String roamJournalTitle(String place);

  /// No description provided for @roamJournalOpening.
  ///
  /// In zh, this message translates to:
  /// **'没有目的地，也没有要赶的路。{timeOfDay}从{place}出发，沿着小巷慢慢走。'**
  String roamJournalOpening(String timeOfDay, String place);

  /// No description provided for @roamJournalClosing1.
  ///
  /// In zh, this message translates to:
  /// **'原来不赶路的时候，{place}会把细节还给你。'**
  String roamJournalClosing1(String place);

  /// No description provided for @roamJournalClosing2.
  ///
  /// In zh, this message translates to:
  /// **'走着走着，{timeOfDay}的风就慢了下来。'**
  String roamJournalClosing2(String timeOfDay);

  /// No description provided for @roamJournalClosing3.
  ///
  /// In zh, this message translates to:
  /// **'下次还想在{weather}里这样走一段。'**
  String roamJournalClosing3(String weather);

  /// No description provided for @roamJournalClosing4.
  ///
  /// In zh, this message translates to:
  /// **'不赶路的时候，连转角都变得温柔。'**
  String get roamJournalClosing4;

  /// No description provided for @roamJournalNoEncounters.
  ///
  /// In zh, this message translates to:
  /// **'这次没有特别记下什么，只是慢慢走了一段。'**
  String get roamJournalNoEncounters;

  /// No description provided for @roamJournalHighlightsTitle.
  ///
  /// In zh, this message translates to:
  /// **'沿途路过'**
  String get roamJournalHighlightsTitle;

  /// No description provided for @roamJournalRouteDistance.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {km} 公里'**
  String roamJournalRouteDistance(String km);

  /// No description provided for @roamJournalTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {km} 公里 · 路过 {count} 处'**
  String roamJournalTotalDistance(String km, int count);

  /// No description provided for @roamJournalTicketTitle.
  ///
  /// In zh, this message translates to:
  /// **'{region} · 漫游'**
  String roamJournalTicketTitle(String region);

  /// No description provided for @roamJournalTimeMorning.
  ///
  /// In zh, this message translates to:
  /// **'清晨'**
  String get roamJournalTimeMorning;

  /// No description provided for @roamJournalTimeAfternoon.
  ///
  /// In zh, this message translates to:
  /// **'午后'**
  String get roamJournalTimeAfternoon;

  /// No description provided for @roamJournalTimeEvening.
  ///
  /// In zh, this message translates to:
  /// **'傍晚'**
  String get roamJournalTimeEvening;

  /// No description provided for @roamJournalTimeNight.
  ///
  /// In zh, this message translates to:
  /// **'夜里'**
  String get roamJournalTimeNight;

  /// No description provided for @roamJournalWeatherDefault.
  ///
  /// In zh, this message translates to:
  /// **'微风'**
  String get roamJournalWeatherDefault;

  /// No description provided for @roamJournalEncounterCafe.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。|路过「{name}」，推门进去点了杯热咖啡，坐在窗边发了会儿呆。|路过「{name}」，咖啡豆的香气一路跟着我走了好远。'**
  String roamJournalEncounterCafe(String name);

  /// No description provided for @roamJournalEncounterBakery.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，刚出炉的面包香让人挪不动脚。|路过「{name}」，买了一只可颂，边走边吃。|路过「{name}」，橱窗里的面包还冒着热气。'**
  String roamJournalEncounterBakery(String name);

  /// No description provided for @roamJournalEncounterBookshop.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，在门口翻了几页书，记下了下次要来的书名。|路过「{name}」，旧书页的味道让人放慢了脚步。|路过「{name}」，忍不住进去逛了一圈，出来时天光都软了。'**
  String roamJournalEncounterBookshop(String name);

  /// No description provided for @roamJournalEncounterSight.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，站了一会儿，把眼前的风景记在心里。|路过「{name}」，风把衣角吹起来，忍不住多看了两眼。|路过「{name}」，光线正好，连呼吸都慢了下来。'**
  String roamJournalEncounterSight(String name);

  /// No description provided for @roamJournalEncounterHeritage.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，抬头看了看老建筑的窗檐。|路过「{name}」，墙上的光影让人停了停。|路过「{name}」，想象着这里曾经的样子。'**
  String roamJournalEncounterHeritage(String name);

  /// No description provided for @roamJournalEncounterMuseum.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，在门口看了看展讯，记下了下次要来的展览。|路过「{name}」，石阶和门廊都透着安静。|路过「{name}」，在台阶上坐了一会儿。'**
  String roamJournalEncounterMuseum(String name);

  /// No description provided for @roamJournalEncounterPark.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，树影落在小路上，走得很轻。|路过「{name}」，在长椅上歇了歇脚。|路过「{name}」，风里带着草木的味道。'**
  String roamJournalEncounterPark(String name);

  /// No description provided for @roamJournalEncounterFood.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，饭菜的香气从窗口飘出来。|路过「{name}」，门口的小黑板写着今日菜单。|路过「{name}」，忍不住放慢了脚步。'**
  String roamJournalEncounterFood(String name);

  /// No description provided for @roamJournalEncounterBar.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，门口的灯已经亮起来了。|路过「{name}」，听见里面传来轻轻的笑声。|路过「{name}」，记下了下次想来的时间。'**
  String roamJournalEncounterBar(String name);

  /// No description provided for @roamJournalEncounterSweets.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，橱窗里的甜点让人停下脚步。|路过「{name}」，买了一小块蛋糕，甜味留在舌尖。|路过「{name}」，空气里都是奶油香。'**
  String roamJournalEncounterSweets(String name);

  /// No description provided for @roamJournalEncounterShop.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，橱窗里的小物件让人看了好一会儿。|路过「{name}」，推门进去逛了逛。|路过「{name}」，门口的风铃响了一声。'**
  String roamJournalEncounterShop(String name);

  /// No description provided for @roamJournalEncounterCulture.
  ///
  /// In zh, this message translates to:
  /// **'路过「{name}」，门口的海报写着今晚的演出。|路过「{name}」，想象着幕布拉开的样子。|路过「{name}」，在台阶上站了一会儿。'**
  String roamJournalEncounterCulture(String name);

  /// No description provided for @roamSettlementTitle.
  ///
  /// In zh, this message translates to:
  /// **'{place} · 漫游结算'**
  String roamSettlementTitle(String place);

  /// No description provided for @roamSettlementSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游结算'**
  String get roamSettlementSubtitle;

  /// No description provided for @roamSettlementEncounters.
  ///
  /// In zh, this message translates to:
  /// **'沿途路过'**
  String get roamSettlementEncounters;

  /// No description provided for @roamSettlementEncounterCount.
  ///
  /// In zh, this message translates to:
  /// **'路过 {count} 处'**
  String roamSettlementEncounterCount(int count);

  /// No description provided for @roamSettlementAgain.
  ///
  /// In zh, this message translates to:
  /// **'再漫游一次'**
  String get roamSettlementAgain;

  /// No description provided for @roamSettlementViewJournal.
  ///
  /// In zh, this message translates to:
  /// **'查看手账'**
  String get roamSettlementViewJournal;

  /// No description provided for @roamSettlementBackHome.
  ///
  /// In zh, this message translates to:
  /// **'返回首页'**
  String get roamSettlementBackHome;

  /// No description provided for @roamSettlementWalked.
  ///
  /// In zh, this message translates to:
  /// **'已漫游里程'**
  String get roamSettlementWalked;

  /// No description provided for @roamSettlementFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注时长'**
  String get roamSettlementFocus;

  /// No description provided for @roamSettlementNoEncounters.
  ///
  /// In zh, this message translates to:
  /// **'这次没有特别记下什么，只是慢慢走了一段。'**
  String get roamSettlementNoEncounters;

  /// No description provided for @roamSettlementJournalPreviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'漫游手记'**
  String get roamSettlementJournalPreviewTitle;

  /// No description provided for @roamSettlementShareText.
  ///
  /// In zh, this message translates to:
  /// **'我在{place}漫无目的地走了一会儿，路过 {count} 处风景。'**
  String roamSettlementShareText(String place, int count);

  /// No description provided for @roamSettlementPosterTitle.
  ///
  /// In zh, this message translates to:
  /// **'在 {place} 漫游'**
  String roamSettlementPosterTitle(String place);

  /// No description provided for @roamSettlementPosterMeta.
  ///
  /// In zh, this message translates to:
  /// **'无目的地 · 沿真实街道漫游'**
  String get roamSettlementPosterMeta;

  /// No description provided for @roamSettlementPosterWalked.
  ///
  /// In zh, this message translates to:
  /// **'已漫游 {km} km'**
  String roamSettlementPosterWalked(String km);

  /// No description provided for @roamSettlementPosterEncounters.
  ///
  /// In zh, this message translates to:
  /// **'路过 {count} 处'**
  String roamSettlementPosterEncounters(int count);

  /// No description provided for @roamSettlementPosterFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注 {minutes} 分钟'**
  String roamSettlementPosterFocus(int minutes);

  /// No description provided for @journeyWhisperTitle.
  ///
  /// In zh, this message translates to:
  /// **'此刻在路上'**
  String get journeyWhisperTitle;

  /// No description provided for @journeyWhisperSummaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'这一路'**
  String get journeyWhisperSummaryTitle;

  /// No description provided for @journeyWhisperSummaryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这一路还没有留下感受。'**
  String get journeyWhisperSummaryEmpty;

  /// No description provided for @exploreWorldNowTitle.
  ///
  /// In zh, this message translates to:
  /// **'远方此刻'**
  String get exploreWorldNowTitle;

  /// No description provided for @exploreWorldNowExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开'**
  String get exploreWorldNowExpand;

  /// No description provided for @exploreWorldNowCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get exploreWorldNowCollapse;

  /// No description provided for @exploreWorldNowEmpty.
  ///
  /// In zh, this message translates to:
  /// **'世界正在安静地运转。'**
  String get exploreWorldNowEmpty;

  /// No description provided for @worldNowSeasonTag.
  ///
  /// In zh, this message translates to:
  /// **'时令'**
  String get worldNowSeasonTag;

  /// No description provided for @worldNowLocalTime.
  ///
  /// In zh, this message translates to:
  /// **'当地时间'**
  String get worldNowLocalTime;

  /// No description provided for @worldNowSourcePrefix.
  ///
  /// In zh, this message translates to:
  /// **'口径：'**
  String get worldNowSourcePrefix;

  /// No description provided for @postcardEntry.
  ///
  /// In zh, this message translates to:
  /// **'世界明信片'**
  String get postcardEntry;

  /// No description provided for @postcardBackTitle.
  ///
  /// In zh, this message translates to:
  /// **'写给抵达时的自己'**
  String get postcardBackTitle;

  /// No description provided for @postcardBackHint.
  ///
  /// In zh, this message translates to:
  /// **'选一句想说的话，也可以自己写。'**
  String get postcardBackHint;

  /// No description provided for @postcardBackPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'写一句给此刻的自己…'**
  String get postcardBackPlaceholder;

  /// No description provided for @postcardBackEmpty.
  ///
  /// In zh, this message translates to:
  /// **'不写也 OK'**
  String get postcardBackEmpty;

  /// No description provided for @postcardBackShuffle.
  ///
  /// In zh, this message translates to:
  /// **'换一批'**
  String get postcardBackShuffle;

  /// No description provided for @postcardSave.
  ///
  /// In zh, this message translates to:
  /// **'保存明信片'**
  String get postcardSave;

  /// No description provided for @postcardShare.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get postcardShare;

  /// No description provided for @postcardClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get postcardClose;

  /// No description provided for @postcardNotYet.
  ///
  /// In zh, this message translates to:
  /// **'这条路线的世界明信片会在下一次抵达时出现。'**
  String get postcardNotYet;

  /// No description provided for @postcardAlready.
  ///
  /// In zh, this message translates to:
  /// **'这次没有新的世界明信片，继续走，下一张正在路上。'**
  String get postcardAlready;

  /// No description provided for @postcardSeasonNote.
  ///
  /// In zh, this message translates to:
  /// **'时令 · 非实时'**
  String get postcardSeasonNote;

  /// No description provided for @postcardStampValue.
  ///
  /// In zh, this message translates to:
  /// **'0.25°'**
  String get postcardStampValue;

  /// No description provided for @postcardStampAlt.
  ///
  /// In zh, this message translates to:
  /// **'1 MIN = 100 M'**
  String get postcardStampAlt;

  /// No description provided for @postcardBackLabel.
  ///
  /// In zh, this message translates to:
  /// **'背面寄语'**
  String get postcardBackLabel;

  /// No description provided for @postcardWorldNowLabel.
  ///
  /// In zh, this message translates to:
  /// **'世界此刻'**
  String get postcardWorldNowLabel;

  /// No description provided for @postcardSwitchToShare.
  ///
  /// In zh, this message translates to:
  /// **'分享卡'**
  String get postcardSwitchToShare;

  /// No description provided for @postcardSwitchToWorld.
  ///
  /// In zh, this message translates to:
  /// **'世界明信片'**
  String get postcardSwitchToWorld;

  /// No description provided for @aspirationsTitle.
  ///
  /// In zh, this message translates to:
  /// **'心愿'**
  String get aspirationsTitle;

  /// No description provided for @aspirationsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'想去的地方 · 想做的事'**
  String get aspirationsSubtitle;

  /// No description provided for @aspirationsAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加心愿'**
  String get aspirationsAdd;

  /// No description provided for @aspirationsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有心愿。写下一个想去的地方，或一件想做成的事。'**
  String get aspirationsEmpty;

  /// No description provided for @aspirationKindPlace.
  ///
  /// In zh, this message translates to:
  /// **'想去的地方'**
  String get aspirationKindPlace;

  /// No description provided for @aspirationKindEvent.
  ///
  /// In zh, this message translates to:
  /// **'想做的事'**
  String get aspirationKindEvent;

  /// No description provided for @aspirationPlaceLabel.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get aspirationPlaceLabel;

  /// No description provided for @aspirationPlaceCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义名称'**
  String get aspirationPlaceCustom;

  /// No description provided for @aspirationPlaceCustomHint.
  ///
  /// In zh, this message translates to:
  /// **'比如：外婆家的老槐树'**
  String get aspirationPlaceCustomHint;

  /// No description provided for @aspirationEventTitleLabel.
  ///
  /// In zh, this message translates to:
  /// **'想做成什么'**
  String get aspirationEventTitleLabel;

  /// No description provided for @aspirationEventTitleHint.
  ///
  /// In zh, this message translates to:
  /// **'比如：跑完一次半马'**
  String get aspirationEventTitleHint;

  /// No description provided for @aspirationTargetDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标日期（可选）'**
  String get aspirationTargetDateLabel;

  /// No description provided for @aspirationTargetDateHint.
  ///
  /// In zh, this message translates to:
  /// **'YYYY-MM-DD'**
  String get aspirationTargetDateHint;

  /// No description provided for @aspirationTargetKmLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标里程 km（可选）'**
  String get aspirationTargetKmLabel;

  /// No description provided for @aspirationTargetFocusLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标专注分钟（可选）'**
  String get aspirationTargetFocusLabel;

  /// No description provided for @aspirationNoteLabel.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get aspirationNoteLabel;

  /// No description provided for @aspirationNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'为什么想去 / 想做成'**
  String get aspirationNoteHint;

  /// No description provided for @aspirationSave.
  ///
  /// In zh, this message translates to:
  /// **'保存心愿'**
  String get aspirationSave;

  /// No description provided for @aspirationEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get aspirationEdit;

  /// No description provided for @aspirationDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get aspirationDelete;

  /// No description provided for @aspirationDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这个心愿？'**
  String get aspirationDeleteTitle;

  /// No description provided for @aspirationDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后，为它记录的未来信也会一起删除。'**
  String get aspirationDeleteMessage;

  /// No description provided for @aspirationMarkAchieved.
  ///
  /// In zh, this message translates to:
  /// **'做到了'**
  String get aspirationMarkAchieved;

  /// No description provided for @aspirationMarkArrived.
  ///
  /// In zh, this message translates to:
  /// **'已抵达'**
  String get aspirationMarkArrived;

  /// No description provided for @aspirationAchievedPlace.
  ///
  /// In zh, this message translates to:
  /// **'已抵达 · {date}'**
  String aspirationAchievedPlace(String date);

  /// No description provided for @aspirationAchievedEvent.
  ///
  /// In zh, this message translates to:
  /// **'已做到 · {date}'**
  String aspirationAchievedEvent(String date);

  /// No description provided for @aspirationDaysPlace.
  ///
  /// In zh, this message translates to:
  /// **'距离去见你还有 {days} 天 · 已为它走了 {km} km'**
  String aspirationDaysPlace(int days, String km);

  /// No description provided for @aspirationDaysEvent.
  ///
  /// In zh, this message translates to:
  /// **'距离 {title} 还有 {days} 天 · 已为它专注了 {hours}'**
  String aspirationDaysEvent(String title, int days, String hours);

  /// No description provided for @aspirationNoDateKm.
  ///
  /// In zh, this message translates to:
  /// **'已为它走了 {km} km'**
  String aspirationNoDateKm(String km);

  /// No description provided for @aspirationNoDateFocus.
  ///
  /// In zh, this message translates to:
  /// **'已为它专注了 {hours}'**
  String aspirationNoDateFocus(String hours);

  /// No description provided for @aspirationDaysOnly.
  ///
  /// In zh, this message translates to:
  /// **'还有 {days} 天'**
  String aspirationDaysOnly(int days);

  /// No description provided for @aspirationHomeTitle.
  ///
  /// In zh, this message translates to:
  /// **'心愿'**
  String get aspirationHomeTitle;

  /// No description provided for @aspirationHomeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'写下一个想去的地方，或一件想做成的事'**
  String get aspirationHomeEmpty;

  /// No description provided for @aspirationHomeOpen.
  ///
  /// In zh, this message translates to:
  /// **'查看心愿'**
  String get aspirationHomeOpen;

  /// No description provided for @aspirationFutureLetterLabel.
  ///
  /// In zh, this message translates to:
  /// **'写给做到那天的自己（可选）'**
  String get aspirationFutureLetterLabel;

  /// No description provided for @aspirationFutureLetterHint.
  ///
  /// In zh, this message translates to:
  /// **'做到那天，想对现在的自己说什么？'**
  String get aspirationFutureLetterHint;

  /// No description provided for @aspirationFutureLetterSealed.
  ///
  /// In zh, this message translates to:
  /// **'这封信已封存，做到那天才会打开。'**
  String get aspirationFutureLetterSealed;

  /// No description provided for @aspirationFutureLetterEcho.
  ///
  /// In zh, this message translates to:
  /// **'这是你当时写下的'**
  String get aspirationFutureLetterEcho;

  /// No description provided for @aspirationFutureLetterOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开这封信'**
  String get aspirationFutureLetterOpen;

  /// No description provided for @aspirationFutureLetterDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除这封信'**
  String get aspirationFutureLetterDelete;

  /// No description provided for @aspirationFutureLetterDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这封信？'**
  String get aspirationFutureLetterDeleteTitle;

  /// No description provided for @aspirationFutureLetterDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get aspirationFutureLetterDeleteMessage;

  /// No description provided for @aspirationFutureLetterSaved.
  ///
  /// In zh, this message translates to:
  /// **'信已封存，等做到那天再打开。'**
  String get aspirationFutureLetterSaved;

  /// No description provided for @aspirationSaved.
  ///
  /// In zh, this message translates to:
  /// **'心愿已保存'**
  String get aspirationSaved;

  /// No description provided for @aspirationAchievedToast.
  ///
  /// In zh, this message translates to:
  /// **'又做到了一件想做的事'**
  String get aspirationAchievedToast;

  /// No description provided for @aspirationArrivedToast.
  ///
  /// In zh, this message translates to:
  /// **'抵达了想去的地方'**
  String get aspirationArrivedToast;

  /// No description provided for @futureLettersTitle.
  ///
  /// In zh, this message translates to:
  /// **'写给未来的自己'**
  String get futureLettersTitle;

  /// No description provided for @futureLettersEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有写给未来的信。'**
  String get futureLettersEmpty;

  /// No description provided for @futureLetterLockedUntil.
  ///
  /// In zh, this message translates to:
  /// **'{date} 解锁'**
  String futureLetterLockedUntil(String date);

  /// No description provided for @futureLetterLocked.
  ///
  /// In zh, this message translates to:
  /// **'还没到打开的时候'**
  String get futureLetterLocked;

  /// No description provided for @futureLetterOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get futureLetterOpen;

  /// No description provided for @futureLetterOpened.
  ///
  /// In zh, this message translates to:
  /// **'已读'**
  String get futureLetterOpened;

  /// No description provided for @futureLetterWriteTitle.
  ///
  /// In zh, this message translates to:
  /// **'写给做到那天的自己'**
  String get futureLetterWriteTitle;

  /// No description provided for @futureLetterWriteHint.
  ///
  /// In zh, this message translates to:
  /// **'做到那天，想对现在的自己说什么？'**
  String get futureLetterWriteHint;

  /// No description provided for @futureLetterWriteSave.
  ///
  /// In zh, this message translates to:
  /// **'封存这封信'**
  String get futureLetterWriteSave;

  /// No description provided for @futureLetterWriteSaved.
  ///
  /// In zh, this message translates to:
  /// **'信已封存'**
  String get futureLetterWriteSaved;

  /// No description provided for @futureLetterWriteEntry.
  ///
  /// In zh, this message translates to:
  /// **'写一句话给做到那天的自己'**
  String get futureLetterWriteEntry;

  /// No description provided for @futureLetterWriteEntrySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'封存后不可修改，做到那天再打开'**
  String get futureLetterWriteEntrySubtitle;

  /// No description provided for @futureLetterWriteAction.
  ///
  /// In zh, this message translates to:
  /// **'写一封'**
  String get futureLetterWriteAction;

  /// No description provided for @futureLetterRouteLinked.
  ///
  /// In zh, this message translates to:
  /// **'写给这条路线完成时的自己'**
  String get futureLetterRouteLinked;

  /// No description provided for @futureLetterDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get futureLetterDelete;

  /// No description provided for @futureLetterDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这封信？'**
  String get futureLetterDeleteTitle;

  /// No description provided for @futureLetterDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get futureLetterDeleteMessage;

  /// No description provided for @futureLetterDeliverAtLabel.
  ///
  /// In zh, this message translates to:
  /// **'解锁日期（可选）'**
  String get futureLetterDeliverAtLabel;

  /// No description provided for @futureLetterDeliverAtHint.
  ///
  /// In zh, this message translates to:
  /// **'YYYY-MM-DD'**
  String get futureLetterDeliverAtHint;

  /// No description provided for @futureLetterBodyLabel.
  ///
  /// In zh, this message translates to:
  /// **'信的内容'**
  String get futureLetterBodyLabel;

  /// No description provided for @futureLetterBodyHint.
  ///
  /// In zh, this message translates to:
  /// **'写给做到那天的自己…'**
  String get futureLetterBodyHint;

  /// No description provided for @futureLetterBodyRequired.
  ///
  /// In zh, this message translates to:
  /// **'写点什么再封存吧'**
  String get futureLetterBodyRequired;

  /// No description provided for @futureLetterTooLong.
  ///
  /// In zh, this message translates to:
  /// **'最多 200 字'**
  String get futureLetterTooLong;

  /// No description provided for @futureLetterOpenedToast.
  ///
  /// In zh, this message translates to:
  /// **'这是你当时写下的'**
  String get futureLetterOpenedToast;

  /// No description provided for @worldMailboxTitle.
  ///
  /// In zh, this message translates to:
  /// **'世界信箱'**
  String get worldMailboxTitle;

  /// No description provided for @worldMailboxSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{count} 张明信片'**
  String worldMailboxSubtitle(int count);

  /// No description provided for @worldMailboxEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有收到世界明信片。完成一条路线，第一张就会寄到。'**
  String get worldMailboxEmpty;

  /// No description provided for @worldMailboxFirstBadge.
  ///
  /// In zh, this message translates to:
  /// **'首次收到'**
  String get worldMailboxFirstBadge;

  /// No description provided for @worldMailboxFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get worldMailboxFilterAll;

  /// No description provided for @worldMailboxFilterPlace.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get worldMailboxFilterPlace;

  /// No description provided for @worldMailboxFilterSeason.
  ///
  /// In zh, this message translates to:
  /// **'季节'**
  String get worldMailboxFilterSeason;

  /// No description provided for @worldMailboxSeasonSpring.
  ///
  /// In zh, this message translates to:
  /// **'春'**
  String get worldMailboxSeasonSpring;

  /// No description provided for @worldMailboxSeasonSummer.
  ///
  /// In zh, this message translates to:
  /// **'夏'**
  String get worldMailboxSeasonSummer;

  /// No description provided for @worldMailboxSeasonAutumn.
  ///
  /// In zh, this message translates to:
  /// **'秋'**
  String get worldMailboxSeasonAutumn;

  /// No description provided for @worldMailboxSeasonWinter.
  ///
  /// In zh, this message translates to:
  /// **'冬'**
  String get worldMailboxSeasonWinter;

  /// No description provided for @worldMailboxLandscape.
  ///
  /// In zh, this message translates to:
  /// **'横版 3:2'**
  String get worldMailboxLandscape;

  /// No description provided for @worldMailboxPortrait.
  ///
  /// In zh, this message translates to:
  /// **'竖版 3:4'**
  String get worldMailboxPortrait;

  /// No description provided for @worldMailboxDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除明信片'**
  String get worldMailboxDelete;

  /// No description provided for @worldMailboxDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这张明信片？'**
  String get worldMailboxDeleteTitle;

  /// No description provided for @worldMailboxDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get worldMailboxDeleteMessage;

  /// No description provided for @worldMailboxSaved.
  ///
  /// In zh, this message translates to:
  /// **'明信片已保存'**
  String get worldMailboxSaved;

  /// No description provided for @worldMailboxNoteSaved.
  ///
  /// In zh, this message translates to:
  /// **'寄语已保存'**
  String get worldMailboxNoteSaved;

  /// No description provided for @worldMailboxBack.
  ///
  /// In zh, this message translates to:
  /// **'返回世界信箱'**
  String get worldMailboxBack;

  /// No description provided for @worldMailboxDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'世界明信片'**
  String get worldMailboxDetailTitle;

  /// No description provided for @worldMailboxShareText.
  ///
  /// In zh, this message translates to:
  /// **'我在 FocusTrail 收到一张来自{place}的世界明信片。'**
  String worldMailboxShareText(String place);

  /// No description provided for @worldMailboxAchievementFirst.
  ///
  /// In zh, this message translates to:
  /// **'收到第一张世界明信片'**
  String get worldMailboxAchievementFirst;

  /// No description provided for @worldMailboxAchievementSeasons.
  ///
  /// In zh, this message translates to:
  /// **'集齐四季'**
  String get worldMailboxAchievementSeasons;

  /// No description provided for @worldMailboxAchievementSeasonsProgress.
  ///
  /// In zh, this message translates to:
  /// **'已收集 {count}/4 个季节'**
  String worldMailboxAchievementSeasonsProgress(int count);

  /// No description provided for @worldMailboxEntry.
  ///
  /// In zh, this message translates to:
  /// **'世界信箱'**
  String get worldMailboxEntry;

  /// No description provided for @settlementJourneyWhispersTitle.
  ///
  /// In zh, this message translates to:
  /// **'这一路'**
  String get settlementJourneyWhispersTitle;

  /// No description provided for @settlementJourneyWhispersEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这一路还没有留下感受。'**
  String get settlementJourneyWhispersEmpty;

  /// No description provided for @settlementFutureLetterTitle.
  ///
  /// In zh, this message translates to:
  /// **'写给做到那天的自己'**
  String get settlementFutureLetterTitle;

  /// No description provided for @settlementFutureLetterEcho.
  ///
  /// In zh, this message translates to:
  /// **'这是你当时写下的'**
  String get settlementFutureLetterEcho;

  /// No description provided for @worldNowMonthlyTitle.
  ///
  /// In zh, this message translates to:
  /// **'世界时令志'**
  String get worldNowMonthlyTitle;

  /// No description provided for @worldNowMonthlySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{month} 月 · 时令'**
  String worldNowMonthlySubtitle(int month);

  /// No description provided for @worldNowMonthlyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个月世界很安静。'**
  String get worldNowMonthlyEmpty;

  /// No description provided for @journeyReportWorldEchoTitle.
  ///
  /// In zh, this message translates to:
  /// **'这段时间世界发生了什么'**
  String get journeyReportWorldEchoTitle;

  /// No description provided for @journeyReportWorldEchoEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这段时间世界很安静。'**
  String get journeyReportWorldEchoEmpty;

  /// No description provided for @postcardPickWhisper.
  ///
  /// In zh, this message translates to:
  /// **'选一条路途感受'**
  String get postcardPickWhisper;

  /// No description provided for @postcardWhisperNone.
  ///
  /// In zh, this message translates to:
  /// **'不选'**
  String get postcardWhisperNone;

  /// No description provided for @onboardingThreePanelDesk.
  ///
  /// In zh, this message translates to:
  /// **'书桌'**
  String get onboardingThreePanelDesk;

  /// No description provided for @onboardingThreePanelWindow.
  ///
  /// In zh, this message translates to:
  /// **'窗外'**
  String get onboardingThreePanelWindow;

  /// No description provided for @onboardingThreePanelEarth.
  ///
  /// In zh, this message translates to:
  /// **'地球'**
  String get onboardingThreePanelEarth;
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
