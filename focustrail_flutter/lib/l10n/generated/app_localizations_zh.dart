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
  String get tabJournal => '旅记';

  @override
  String get journalHubTitle => '拾光旅记';

  @override
  String journalSectionPages(int count) {
    return '手账本 ($count)';
  }

  @override
  String get journalSectionAchievements => '成就';

  @override
  String get journalCreate => '创作';

  @override
  String get journalContinueDraft => '继续草稿';

  @override
  String get journalNewPage => '新建一页';

  @override
  String get journalEditPage => '编辑此页';

  @override
  String get journalDeletePage => '删除当前页';

  @override
  String get journalDeletePageTitle => '删除这页手账？';

  @override
  String get journalDeletePageMessage => '删除后无法恢复，已获得的成就与创作累计会保留。';

  @override
  String get journalSaving => '保存中';

  @override
  String get journalSave => '保存';

  @override
  String get journalSaved => '已收录至总手账本';

  @override
  String get journalSaveFailed => '保存失败，请重试';

  @override
  String get journalDraftSaveFailed => '草稿保存失败，请检查存储空间';

  @override
  String get journalDiscardTitle => '放弃未保存的修改？';

  @override
  String get journalDiscardMessage => '离开前可以先保存到总手账本；放弃后仍保留自动草稿直到下次保存。';

  @override
  String get journalDiscard => '放弃修改';

  @override
  String get journalContinueEditing => '继续编辑';

  @override
  String get journalUndo => '撤销';

  @override
  String get journalRedo => '重做';

  @override
  String get journalNoPages => '还没有已保存的手账页';

  @override
  String journalPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get journalPreviousPage => '上一页';

  @override
  String get journalNextPage => '下一页';

  @override
  String get journalToolTrip => '旅途';

  @override
  String get journalToolTemplate => '换版';

  @override
  String get journalToolSticker => '图贴';

  @override
  String get journalToolFrame => '相框';

  @override
  String get journalToolBrush => '画笔';

  @override
  String get journalToolStyle => '样式';

  @override
  String get journalSelectRoute => '选择旅途';

  @override
  String get journalRoutePending => '待出发';

  @override
  String get journalRemix => '随机整理';

  @override
  String get journalSameLayoutCycle => '同版换风';

  @override
  String journalStyleVariantCount(int current) {
    return '样式 $current/3';
  }

  @override
  String get journalGenreMapGuide => '导览地图';

  @override
  String get journalGenreEditorial => '杂志极简';

  @override
  String get journalGenreFilm => '胶片复古';

  @override
  String get journalGenreScrapbook => '手账拼贴';

  @override
  String journalPhotoCountUnit(int count) {
    return '$count图';
  }

  @override
  String get journalHasMapBadge => '地图';

  @override
  String get journalPaper => '纸张';

  @override
  String get journalFrame => '相框';

  @override
  String get journalRotateLeft => '向左旋转';

  @override
  String get journalRotateRight => '向右旋转';

  @override
  String get journalLayerUp => '图层上移';

  @override
  String get journalLayerDown => '图层下移';

  @override
  String get journalDeleteElement => '删除元素';

  @override
  String get journalEditText => '编辑文字';

  @override
  String get journalTextTitle => '标题';

  @override
  String get journalTextSubtitle => '副标题';

  @override
  String get journalTextBody => '正文';

  @override
  String get journalTextCaption => '文字内容';

  @override
  String get journalTextMeta => '小字 / 时间地点';

  @override
  String get journalHeading => '标题';

  @override
  String get journalOk => '完成';

  @override
  String get journalBrushPen => '普通笔';

  @override
  String get journalBrushHighlighter => '荧光笔';

  @override
  String get journalBrushUndo => '撤销上一笔';

  @override
  String get journalBrushClear => '清空笔迹';

  @override
  String get journalPhotos => '路线图片';

  @override
  String get journalRouteImageHint => '以下为路线资料图片，不是本次实拍';

  @override
  String get journalReplacePhoto => '替换照片';

  @override
  String get journalAddPhoto => '添加照片';

  @override
  String get journalLockedReward => '领取对应成就后解锁';

  @override
  String journalLockedRewardCondition(String title, String condition) {
    return '「$title」领取后解锁：$condition';
  }

  @override
  String get journalLoadingRoutes => '正在加载路线…';

  @override
  String get journalLoadFailed => '旅记加载失败';

  @override
  String journalCorruptedPages(int count) {
    return '有 $count 页数据损坏，已暂时跳过';
  }

  @override
  String get journalAchDomainFocus => '专注深度与时长';

  @override
  String get journalAchDomainRhythm => '节律与连续';

  @override
  String get journalAchDomainRoute => '路线与探索';

  @override
  String get journalAchDomainCollection => '收藏与手记';

  @override
  String get journalAchClaim => '领取';

  @override
  String get journalAchClaimed => '已收录';

  @override
  String get journalAchGoUse => '去使用';

  @override
  String journalAchProgress(String current, int target) {
    return '$current / $target';
  }

  @override
  String get journalTravelerRankTrail01 => '初踏山路旅人';

  @override
  String get journalTravelerRankVoyager06 => '山径拾光旅人';

  @override
  String get journalTravelerRankRanger12 => '深林漫游行者';

  @override
  String get journalTravelerRankSummit24 => '山海归途旅者';

  @override
  String get journalAchFirstStepTitle => '踏上山路';

  @override
  String get journalAchFirstStepDesc => '完成首次专注，开启属于你的山径之旅';

  @override
  String get journalAchTenHoursTitle => '十小时长路';

  @override
  String get journalAchTenHoursDesc => '累计有效专注时长达到 600 分钟';

  @override
  String get journalAchZeroDistractTitle => '止水心境';

  @override
  String get journalAchZeroDistractDesc => '完成 5 次全程零分心专注';

  @override
  String get journalAchFiftyMinutesTitle => '一气呵成';

  @override
  String get journalAchFiftyMinutesDesc => '单次有效专注达到 50 分钟';

  @override
  String get journalAchNinetyZenTitle => '深林独行';

  @override
  String get journalAchNinetyZenDesc => '同一次专注 ≥90 分钟且保持零分心';

  @override
  String get journalAchDayFourHoursTitle => '山中一日';

  @override
  String get journalAchDayFourHoursDesc => '单日累计有效专注达到 240 分钟';

  @override
  String get journalAchFiftySessionsTitle => '步履不停';

  @override
  String get journalAchFiftySessionsDesc => '累计完成 50 次专注行程';

  @override
  String get journalAchThreeDayStreakTitle => '三日不息';

  @override
  String get journalAchThreeDayStreakDesc => '历史最长连续 3 个自然日有专注记录';

  @override
  String get journalAchSevenDayStreakTitle => '七日山行';

  @override
  String get journalAchSevenDayStreakDesc => '历史最长连续 7 个自然日有专注记录';

  @override
  String get journalAchFiveDaysWeekTitle => '一周五程';

  @override
  String get journalAchFiveDaysWeekDesc => '任意连续 7 个自然日内有 5 天专注';

  @override
  String get journalAchDawnFocusTitle => '晨光启程';

  @override
  String get journalAchDawnFocusDesc => '在清晨 05:00–08:00 完成一次专注';

  @override
  String get journalAchNightFocusTitle => '星夜归途';

  @override
  String get journalAchNightFocusDesc => '在夜晚 22:00–02:00 完成一次专注';

  @override
  String get journalAchFirstFinishTitle => '初次抵达';

  @override
  String get journalAchFirstFinishDesc => '走完第 1 条真实徒步路线';

  @override
  String get journalAchThreePeaksTitle => '山脊漫游者';

  @override
  String get journalAchThreePeaksDesc => '走完 3 条不同路线，或为 3 条路线保存手账';

  @override
  String get journalAchHundredKmTitle => '百公里丈量';

  @override
  String get journalAchHundredKmDesc => '累计徒步里程达到 100 公里';

  @override
  String get journalAchRouteRevisitTitle => '故道重逢';

  @override
  String get journalAchRouteRevisitDesc => '同一条路线累计走完 5 次';

  @override
  String get journalAchRouteSingleRunTitle => '一气走完';

  @override
  String get journalAchRouteSingleRunDesc => '单场专注换算里程达到该路线全程';

  @override
  String get journalAchFiveRoutesTitle => '五径通幽';

  @override
  String get journalAchFiveRoutesDesc => '走完 5 条不同的徒步路线';

  @override
  String get journalAchThousandKmTitle => '千里之行';

  @override
  String get journalAchThousandKmDesc => '累计徒步里程达到 1000 公里';

  @override
  String get journalAchTenStrokesTitle => '落笔成痕';

  @override
  String get journalAchTenStrokesDesc => '在创作台累计留下 10 条画笔笔迹';

  @override
  String get journalAchThreeExportsTitle => '寄出山页';

  @override
  String get journalAchThreeExportsDesc => '成功导出 3 次手账图片';

  @override
  String get journalAchFirstJournalTitle => '提笔时刻';

  @override
  String get journalAchFirstJournalDesc => '保存第 1 篇手账至总手账本';

  @override
  String get journalAchTenJournalsTitle => '山中日记';

  @override
  String get journalAchTenJournalsDesc => '累计保存 10 篇手账';

  @override
  String get journalAchTenPhotosTitle => '光影拾遗';

  @override
  String get journalAchTenPhotosDesc => '当前手账页中累计收录 10 张照片';

  @override
  String get journalExportBook => '导出整本长图';

  @override
  String get journalExportSuccess => '手账图片已保存';

  @override
  String get journalExportFailed => '导出失败，请重试';

  @override
  String get journalExporting => '正在导出…';

  @override
  String get journalBookExportTitle => '拾光旅行总手账本';

  @override
  String journalBookExportSubtitle(int count) {
    return '共 $count 篇旅途记录';
  }

  @override
  String get journalGenHighlightsTitle => '看点';

  @override
  String get journalGenHike => '徒步';

  @override
  String get journalGenSlowNote => '注意补给，慢慢走~';

  @override
  String journalGenWeatherSlowNote(String weather) {
    return '$weather，慢慢走~';
  }

  @override
  String journalGenRouteDistance(String km, int elevation) {
    return '$km 公里 · $elevation 米爬升';
  }

  @override
  String journalGenBestSeason(String season) {
    return '最佳季节：$season';
  }

  @override
  String journalGenTotalDistance(String km, int elevation) {
    return '全程 $km 公里，累计爬升 $elevation 米';
  }

  @override
  String journalGenViaMilestones(String milestones) {
    return '途经$milestones';
  }

  @override
  String get journalGenMilestoneSeparator => '、';

  @override
  String journalGenDifficultyCaption(int difficulty, String km, int elevation) {
    return '难度 $difficulty/5 · $km 公里 · 爬升 $elevation 米。';
  }

  @override
  String journalGenFallbackQuote(int days, String theme) {
    return '$days 天 · $theme，值得慢慢走。';
  }

  @override
  String journalGenFieldAtlasDay(String distance) {
    return '行迹路线 · $distance';
  }

  @override
  String get journalGenNightEdition => 'NIGHT EDITION · 夜间特刊';

  @override
  String get journalGenTravelEssay => 'TRAVEL ESSAY · 旅途随笔';

  @override
  String journalGenTimelineDay(String day, String date) {
    return '第 $day 天 · $date';
  }

  @override
  String get journalTplRouteGuide => '路线导览版';

  @override
  String get journalTplRouteGuideDesc => '路线图 + 双图 + 看点提示';

  @override
  String get journalTplFieldAtlas => '田野手绘志';

  @override
  String get journalTplFieldAtlasDesc => '大地图 + 1图 + 时刻日程';

  @override
  String get journalTplEditorial => '杂志双栏画报';

  @override
  String get journalTplEditorialDesc => '大画幅 + 长随笔 · 无贴纸';

  @override
  String get journalTplGallery => '极简画廊三联';

  @override
  String get journalTplGalleryDesc => '3图留白网格 · 极简短句';

  @override
  String get journalTplFilm => '暗房35mm胶片';

  @override
  String get journalTplFilmDesc => '暗黑底片 + 3连胶卷 + 票根';

  @override
  String get journalTplPostcard => '航空明信片';

  @override
  String get journalTplPostcardDesc => '邮票明信片 + 牛皮纸短札';

  @override
  String get journalTplPolaroid => '拍立得拼贴';

  @override
  String get journalTplPolaroidDesc => '3图错落 + 便利贴 + 小星星';

  @override
  String get journalTplQuad => '四格照片墙';

  @override
  String get journalTplQuadDesc => '4图混搭框 + 车票 + 涂鸦';

  @override
  String get journalTplTimeline => '慢时光日程本';

  @override
  String get journalTplTimelineDesc => '时间轴 + 双图 + 随手批注';

  @override
  String get journalMix1p => '1图·长文画报';

  @override
  String get journalMix1pDesc => '单张主图配刊物长随笔';

  @override
  String get journalMix2p => '2图·路线攻略';

  @override
  String get journalMix2pDesc => '手绘地图配双图与看点';

  @override
  String get journalMix3p => '3图·轻便签风';

  @override
  String get journalMix3pDesc => '三图拼贴配便签与车票';

  @override
  String get journalMix4p => '4图·四格照片墙';

  @override
  String get journalMix4pDesc => '四张同程瞬间搭精简短句';

  @override
  String get journalVarMintJournal => '浅青手账';

  @override
  String get journalVarKraftRetro => '牛皮复古';

  @override
  String get journalVarSageGuide => '松绿导览';

  @override
  String get journalVarSageAtlas => '松绿图志';

  @override
  String get journalVarCreamMirror => '暖米镜像';

  @override
  String get journalVarNewsNotes => '报刊手记';

  @override
  String get journalVarNewsDay => '报刊白昼';

  @override
  String get journalVarDarkIssue => '暗夜特刊';

  @override
  String get journalVarLinenGrid => '素白方格';

  @override
  String get journalVarWhiteGallery => '素白展陈';

  @override
  String get journalVarDarkGallery => '暗黑画廊';

  @override
  String get journalVarNewsInstant => '暖纸拍立得';

  @override
  String get journalVarDarkRoom => '暗房黑底';

  @override
  String get journalVarKraftProof => '牛皮小样';

  @override
  String get journalVarWhitePrint => '素白印相';

  @override
  String get journalVarKraftAir => '牛皮航空';

  @override
  String get journalVarCreamMail => '暖米邮札';

  @override
  String get journalVarMintBreeze => '浅青海风';

  @override
  String get journalVarCreamCollage => '暖米拼贴';

  @override
  String get journalVarMintMirror => '浅青镜像';

  @override
  String get journalVarKraftMail => '牛皮邮札';

  @override
  String get journalVarCreamQuad => '暖米四格';

  @override
  String get journalVarDarkWall => '暗房胶片墙';

  @override
  String get journalVarSageMix => '松绿混搭';

  @override
  String get journalVarMintSchedule => '浅青日程';

  @override
  String get journalVarCreamSymmetry => '暖米对称';

  @override
  String get journalVarNewsDocumentary => '报刊纪实';

  @override
  String get journalPaperMintDots => '薄荷点阵';

  @override
  String get journalPaperCreamDots => '暖米点阵';

  @override
  String get journalPaperKraftDots => '牛皮点阵';

  @override
  String get journalPaperLinenGrid => '亚麻方格';

  @override
  String get journalPaperDarkFilm => '暗房黑';

  @override
  String get journalPaperSageMatte => '鼠尾草';

  @override
  String get journalPaperNewsprint => '旧报纸';

  @override
  String get journalPaperParchmentMap => '羊皮地图';

  @override
  String get journalPaperCyanotypeStar => '蓝晒星夜';

  @override
  String get journalPaperSakuraLetter => '樱花信笺';

  @override
  String get journalFontHandwriting => '手写';

  @override
  String get journalFontLiterary => '文学';

  @override
  String get journalFontPlayful => '童趣';

  @override
  String get journalFontRetro => '复古';

  @override
  String get journalFramePolaroid => '拍立得';

  @override
  String get journalFrameWashiTape => '和纸胶带';

  @override
  String get journalFrameRoundClip => '圆形裁切';

  @override
  String get journalFrameDieCut => '模切白边';

  @override
  String get journalFrameFilmStrip => '电影胶片';

  @override
  String get journalFramePostcard => '航空明信片';

  @override
  String get journalFrameEditorialMat => '杂志衬边';

  @override
  String get journalTapeYellowDots => '黄点胶带';

  @override
  String get journalTapeBlueStripes => '蓝条纹';

  @override
  String get journalTapeSageKraft => '鼠尾草';

  @override
  String get journalTapeCrimsonGingham => '红格纹';

  @override
  String get journalDoodleHeart => '爱心';

  @override
  String get journalDoodleStar => '星星';

  @override
  String get journalDoodleArrow => '箭头';

  @override
  String get journalDoodleCompass => '指南针';

  @override
  String get journalDoodleSpark => '闪光';

  @override
  String get journalDoodlePin => '定位';

  @override
  String get journalDoodleWaxSeal => '火漆印';

  @override
  String get journalDoodleBoardingPass => '登机牌';

  @override
  String get journalDoodleDaisy => '雏菊';

  @override
  String get journalDoodlePostPigeon => '信鸽';

  @override
  String get journalDoodleStarOrbit => '星轨';

  @override
  String get journalExportPng => '导出当前页';

  @override
  String get journalBrushWidthFine => '细';

  @override
  String get journalBrushWidthMedium => '中';

  @override
  String get journalBrushWidthBold => '粗';

  @override
  String get tabArchive => '足迹';

  @override
  String get focusDefaultTagName => '专注';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '已完成 $minutes 分钟专注，点击结算或继续前行。';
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
  String explorePaceMain(int meters) {
    return '专注 1 分钟，前进 $meters 米';
  }

  @override
  String get explorePaceSub => '可分多次完成 · 进度自动保存';

  @override
  String exploreBestSeason(String season) {
    return '最佳季节：$season';
  }

  @override
  String get exploreTrailPreview => '路线轨迹';

  @override
  String exploreMilestonesCount(int count) {
    return '沿途里程碑（$count）';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '封面照片：$credit';
  }

  @override
  String exploreFocusCost(String duration) {
    return '需专注 $duration';
  }

  @override
  String exploreGainAndMax(int max) {
    return '累计爬升 · 最高 $max m';
  }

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
  String get exploreGoUnlock => '解锁路线';

  @override
  String get exploreYouAreHere => '你在这里';

  @override
  String exploreProfileSemantics(String walked, String total, int max) {
    return '海拔剖面，已走 $walked / 共 $total，最高 $max 米';
  }

  @override
  String get exploreYourJourney => '你的旅程';

  @override
  String exploreNextStopFocus(String name, String duration) {
    return '下一站 $name · 还需专注 $duration';
  }

  @override
  String exploreFocusRemaining(String duration) {
    return '还需专注 $duration';
  }

  @override
  String get exploreFinished => '完走';

  @override
  String exploreFinishedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '完走 · $dateString';
  }

  @override
  String get exploreFocusTotalLabel => '累计专注';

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
  String exploreAltitudeRisk(int ele) {
    return '最高点 $ele m，有高原反应风险；真实徒步请预留海拔适应时间。';
  }

  @override
  String get exploreUnlockPro => 'Pro 会员免费解锁';

  @override
  String exploreUnlockPrice(String price) {
    return '解锁此路线 ¥$price';
  }

  @override
  String get exploreHikeAgain => '重走此路线';

  @override
  String exploreResumeFromCheckpoint(String distance) {
    return '继续徒步 · 已走 $distance';
  }

  @override
  String get exploreStartFromHere => '开始徒步此路线';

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
  String get settlementContinueSouvenir => '打开旅记看看这趟旅程';

  @override
  String get settlementBackHome => '回到首页';

  @override
  String get settlementAgain => '再来一次';

  @override
  String get settlementGenerateShareCard => '生成分享卡';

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
    return '$range · $duration · $count 段';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '$date专注记录';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count 段专注';
  }

  @override
  String get archiveEmptyStartTitle => '从第一段专注开始';

  @override
  String get archiveEmptyStartDescription => '完成专注后，这里会记录你的时长趋势、节律与长期坚持。';

  @override
  String get archiveEmptyRangeDescription => '换个时间范围，或从一段专注开始。';

  @override
  String get archiveStartFocus => '开始专注';

  @override
  String get archiveClearTagFilter => '清除筛选';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '周';

  @override
  String get archiveRangeMonth => '月';

  @override
  String archivePeriodFocus(String period) {
    return '$period专注';
  }

  @override
  String get archiveTodayFocus => '今日专注';

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '$days 个活跃日 · $count 段专注';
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
  String get archiveNoPreviousComparison => '暂无同期对比';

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
  String archiveHoursSubtitle(int count) {
    return '按开始时间统计 · 基于 $count 段专注，仅作回顾参考';
  }

  @override
  String archiveHourLabel(int hour) {
    return '$hour时';
  }

  @override
  String get archiveTrendTitle => '专注节奏';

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
  String get archiveTagTitle => '时间去向';

  @override
  String get archiveTagStudy => '学业备考';

  @override
  String get archiveTagRead => '阅读研习';

  @override
  String get archiveTagWrite => '写作创作';

  @override
  String get archiveTagSubtitle => '点击标签只看这一类';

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
  String archiveBackToCurrent(String period) {
    return '回到$period';
  }

  @override
  String get archiveBackToThisWeek => '回到本周';

  @override
  String get archiveCurrentToday => '今天';

  @override
  String get archiveCurrentWeek => '本周';

  @override
  String get archiveCurrentMonth => '本月';

  @override
  String get archivePeriodSemantics => '浏览粒度';

  @override
  String get archiveCustomPeriodTab => '自定义';

  @override
  String archivePeriodDot(String period, String range) {
    return '$period · $range';
  }

  @override
  String get archivePreviousPeriod => '上一周期';

  @override
  String get archiveNextPeriod => '下一周期';

  @override
  String get archiveOpenDatePicker => '选择日期范围';

  @override
  String get archiveWeekdayMondayFull => '周一';

  @override
  String get archiveWeekdayTuesdayFull => '周二';

  @override
  String get archiveWeekdayWednesdayFull => '周三';

  @override
  String get archiveWeekdayThursdayFull => '周四';

  @override
  String get archiveWeekdayFridayFull => '周五';

  @override
  String get archiveWeekdaySaturdayFull => '周六';

  @override
  String get archiveWeekdaySundayFull => '周日';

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
    return '共 $count 天';
  }

  @override
  String get archivePickerDayTitle => '选择日期';

  @override
  String get archivePickerWeekTitle => '选择一周';

  @override
  String get archivePickerMonthTitle => '选择月份';

  @override
  String get archivePickerRangeTitle => '选择日期区间';

  @override
  String get archivePickerPrevMonth => '上个月';

  @override
  String get archivePickerNextMonth => '下个月';

  @override
  String get archivePickerPrevYear => '上一年';

  @override
  String get archivePickerNextYear => '下一年';

  @override
  String get archivePickerToday => '今天';

  @override
  String get archivePickerThisWeek => '本周';

  @override
  String get archivePickerThisMonth => '本月';

  @override
  String get archivePickerLast7Days => '最近 7 天';

  @override
  String get archivePickerLast30Days => '最近 30 天';

  @override
  String get archivePickerReselect => '重选';

  @override
  String get archivePickerMaxDaysHint => '最多选择 366 天';

  @override
  String get archivePickerMinDaysHint => '只看一天请用「日」';

  @override
  String archivePickerConfirmDays(int count) {
    return '查看这 $count 天';
  }

  @override
  String archivePickerDaySemantics(String date, String weekday) {
    return '$date $weekday';
  }

  @override
  String archivePickerWeekRangeSemantics(String range) {
    return '选择 $range 整周';
  }

  @override
  String archivePickerDisabledSemantics(String date) {
    return '$date 不可选择';
  }

  @override
  String archivePickerSelectedStartSemantics(String date) {
    return '开始日期 $date';
  }

  @override
  String archivePickerSelectedEndSemantics(String date) {
    return '结束日期 $date';
  }

  @override
  String archivePickerInRangeSemantics(String date) {
    return '区间内日期 $date';
  }

  @override
  String archiveComparePrefix(String previous) {
    return '较$previous';
  }

  @override
  String archiveCompareSame(String previous) {
    return '与$previous持平';
  }

  @override
  String get archivePreviousYesterdaySameTime => '昨日同时段';

  @override
  String get archivePreviousDay => '前一日';

  @override
  String get archivePreviousWeekSameTime => '上周同期';

  @override
  String get archivePreviousWeek => '前一周';

  @override
  String get archivePreviousMonthSameTime => '上月同期';

  @override
  String get archivePreviousMonth => '前一月';

  @override
  String archivePreviousDays(int count) {
    return '前 $count 天';
  }

  @override
  String archiveHeroInsight(String label, String window) {
    return '$label最投入，常在 $window 开始专注';
  }

  @override
  String archiveHeroInsightToday(String range, String window) {
    return '今天 $range 最投入，常在 $window 开始专注';
  }

  @override
  String archiveHeroInsightNoWindow(String label) {
    return '$label最投入';
  }

  @override
  String archiveHeroInsightEmptyWindow(String window) {
    return '常在 $window 开始专注';
  }

  @override
  String archiveViewTheseRecords(int count) {
    return '查看这 $count 段记录';
  }

  @override
  String get archiveHeroZeroDistraction => '零分心场次';

  @override
  String archiveHeroRatio(int clean, int total) {
    return '$clean / $total 段';
  }

  @override
  String archiveTrendMetaPeak(String label, int minutes) {
    return '$label最投入 · $minutes 分钟';
  }

  @override
  String archiveTrendMetaPeakWeek(String label, int minutes) {
    return '$label是本周峰值 · $minutes 分钟';
  }

  @override
  String archiveTrendMetaPeakMonth(String label, int minutes) {
    return '$label是本月峰值 · $minutes 分钟';
  }

  @override
  String archiveTrendMetaSelected(String label, int minutes, int count) {
    return '$label · $minutes 分钟 · $count 段专注';
  }

  @override
  String archiveTagFilteredSubtitle(String tag) {
    return '已筛选「$tag」· 再点一次取消';
  }

  @override
  String archiveFilterBanner(String tag) {
    return '只看「$tag」';
  }

  @override
  String archiveHoursEnough(String window) {
    return '常在 $window 开始专注';
  }

  @override
  String get archiveHoursNotEnough => '记录还不多，先不急着总结节律';

  @override
  String get archiveHeatmapSectionTitle => '长期坚持';

  @override
  String get archiveHeatmapSectionSubtitle => '截至所选周期';

  @override
  String archiveHeatmapSubtitleUntil(String date) {
    return '截至 $date 的近 16 周 · 每格代表一天';
  }

  @override
  String archiveHeatmapFilteredPrefix(String tag) {
    return '仅看「$tag」· ';
  }

  @override
  String get archiveHeatmapDetailNoRecords => '这一天没有专注记录';

  @override
  String archiveHeatmapDetail(String date, int minutes, int count) {
    return '$date · $minutes 分钟 · $count 段专注';
  }

  @override
  String get archiveHeatmapViewDayRecords => '查看记录';

  @override
  String archiveHeatCellDisabledSemantics(String date) {
    return '$date 不可查看';
  }

  @override
  String get archiveFirstRunValue1 => '看清每段专注花在哪里';

  @override
  String get archiveFirstRunValue2 => '回看任意一天、一周或一月';

  @override
  String get archiveFirstRunValue3 => '用坚持日历记录长期积累';

  @override
  String archiveEmptyRangeTitle(String period) {
    return '$period还没有专注记录';
  }

  @override
  String get archiveEmptyCustomTitle => '所选区间还没有专注记录';

  @override
  String archiveEmptyFilteredTitle(String tag) {
    return '这个区间没有「$tag」的记录';
  }

  @override
  String get archiveViewLatestRecords => '查看最近记录';

  @override
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  ) {
    return '$date $weekday · $duration · $count 段';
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
  String get storeTitle => '山野商店';

  @override
  String get storeFreeModeTitle => '全部路线免费开放';

  @override
  String get storeFreeModeBody => '当前版本不含内购，全部路线与 Pro 权益免费体验。';

  @override
  String get storeFreeModeBadge => '免费版';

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
  String get settingsClearAllMessage => '确认清空全部旅程数据？';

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
  String get onboardingCoverTitle => '少一点喧嚣，\n多一步山野。';

  @override
  String get onboardingCoverBody => '一本会随你走路的手记。每一次专注，都是路上的一页。';

  @override
  String get onboardingCoverFootnote => '无需注册 · 不采集位置';

  @override
  String get onboardingCoverVolume => '第一卷';

  @override
  String get onboardingCoverCta => '翻开第一页';

  @override
  String get onboardingRouteKicker => '选路';

  @override
  String get onboardingRouteTitle => '先选一条\n真实的路';

  @override
  String get onboardingRouteBody => '武功山、富士山、TMB——路线来自真实轨迹，不是虚拟风景。';

  @override
  String get onboardingRouteChip => '真实轨迹';

  @override
  String get onboardingRouteMistName => '武功山';

  @override
  String get onboardingRouteMistMeta => '龙山村 · 江西';

  @override
  String get onboardingRouteFujiName => '富士山';

  @override
  String get onboardingRouteFujiMeta => '吉田线 · 日本';

  @override
  String get onboardingRouteTmbName => '环勃朗峰';

  @override
  String get onboardingRouteTmbMeta => 'TMB · 法国';

  @override
  String get onboardingConvertKicker => '换算';

  @override
  String get onboardingConvertTitle => '一分钟，\n一百米';

  @override
  String get onboardingConvertBody => '专注时，旅者沿着真实路线前进。25 分钟，就是 2.50 公里。';

  @override
  String get onboardingConvertClockLabel => '专注时长';

  @override
  String get onboardingConvertDistanceLabel => '行进距离';

  @override
  String get onboardingConvertNote => '1 分钟 = 100 米 · 地球转过 0.25°';

  @override
  String get onboardingGraceKicker => '宽限';

  @override
  String get onboardingGraceTitle => '离开一下\n进度还在';

  @override
  String get onboardingGraceBody => '20 秒内切出不记分心；中途停下也会保存断点，下次从原地继续。';

  @override
  String get onboardingGraceLive => '专注中';

  @override
  String get onboardingGraceRoute => '武功山 · 发云界';

  @override
  String onboardingGraceAway(int seconds) {
    return '已切出 ${seconds}s';
  }

  @override
  String onboardingGraceProgress(int percent) {
    return '已走 $percent%';
  }

  @override
  String onboardingGraceRemaining(String distance) {
    return '距终点 $distance km';
  }

  @override
  String get onboardingCollectKicker => '收录';

  @override
  String get onboardingCollectTitle => '走过的路\n会留下来';

  @override
  String get onboardingCollectBody => '照片、奇遇与纪念品，自动收进这一卷手记。';

  @override
  String get onboardingCollectCaption => '日出 · 发云界';

  @override
  String get onboardingCollectTagPhoto => '照片';

  @override
  String get onboardingCollectTagEncounter => '奇遇';

  @override
  String get onboardingCollectTagKeepsake => '纪念品';

  @override
  String get onboardingCollectStamp => '纪念';

  @override
  String get onboardingPrivacyKicker => '隐私';

  @override
  String get onboardingPrivacyTitle => '只记路程\n不记你的位置';

  @override
  String get onboardingPrivacyBody => '不请求定位、不需要账号，所有记录只留在这台设备上。';

  @override
  String get onboardingPrivacyStart => '起点';

  @override
  String get onboardingPrivacyEnd => '终点';

  @override
  String get onboardingPrivacyPoint1Title => '零位置采集';

  @override
  String get onboardingPrivacyPoint1Body => '不请求定位权限，行进只由专注时长驱动';

  @override
  String get onboardingPrivacyPoint2Title => '无需账号';

  @override
  String get onboardingPrivacyPoint2Body => '打开就能走，没有注册和登录';

  @override
  String get onboardingPrivacyPoint3Title => '仅存本机';

  @override
  String get onboardingPrivacyPoint3Body => '记录留在这台设备上，不上传';

  @override
  String get onboardingBeginKicker => '开始';

  @override
  String get onboardingBeginTitle => '第一段旅程\n从这里开始';

  @override
  String get onboardingBeginBody => '我们已经为你翻开第一页。只差你走出第一步。';

  @override
  String get onboardingBeginFootnote => '可在「设置 · 重看引导」再次查看';

  @override
  String onboardingBeginEntry(String distance) {
    return '今天，我走了 $distance 公里。';
  }

  @override
  String get onboardingBeginSign => '第一卷 · 第 1 页';

  @override
  String get onboardingBeginStamp => '第一卷';

  @override
  String get onboardingBeginNotifyTitle => '专注结束时提醒我';

  @override
  String get onboardingBeginNotifyBody => '仅本地提醒，可随时关闭';

  @override
  String get onboardingBeginCta => '开始第一段旅程';

  @override
  String get onboardingBackSemantics => '返回上一页';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingSkipSemantics => '跳过引导';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingNotifySemantics => '开启专注结束通知';

  @override
  String get onboardingNotifyDenied => '未获得通知权限，可稍后在系统设置中开启';

  @override
  String get onboardingInitFailedRetry => '初始化失败，请重试';

  @override
  String get settingsReplayConfirmTitle => '重看首次引导？';

  @override
  String get settingsReplayConfirmMessage => '将回到引导页重新走一遍流程，已有数据不受影响。';

  @override
  String onboardingPageSemantics(int page) {
    return '第 $page 页';
  }

  @override
  String get onboardingPreparing => '正在准备…';

  @override
  String get commonSaveFailed => '保存失败，请重试';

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
  String get partyWaitingCodeCopied => '邀请码已复制';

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
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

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
  String planReminderTitle(String tag) {
    return '🌿 该出发了 · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分钟，点按开始专注。';
  }

  @override
  String focusMomentWhisper(String place) {
    return '在$place停了一会儿 · 拍下一张，记了几行（结束后可看）';
  }

  @override
  String get galleryPermissionDenied => '未获得相册保存权限';

  @override
  String get partyRobotAlan => '阿岚';

  @override
  String get partyRobotXiaoye => '小野';

  @override
  String get partyRobotAche => '阿澈';

  @override
  String get partyWaitingShareReady => '已生成分享链接';

  @override
  String get motionOverlayRouteDetail => '路线详情';

  @override
  String get motionOverlayDeparture => '出发配置';

  @override
  String get motionOverlayFocusSession => '专注中';

  @override
  String get motionOverlayPartyWaiting => '等待厅';

  @override
  String get motionOverlaySettlement => '专注结算';

  @override
  String get motionOverlayPartySettle => '结伴合影';

  @override
  String get exploreGlobeLightingLabel => '昼夜模式';

  @override
  String get exploreGlobeLightingDay => '日间';

  @override
  String get exploreGlobeLightingFusion => '融合';

  @override
  String get exploreGlobeLightingNight => '夜间';

  @override
  String get exploreGlobeBackToGlobal => '回到全球';

  @override
  String get exploreGlobeLabelAsia => '亚洲';

  @override
  String get exploreGlobeLabelEurope => '欧洲';

  @override
  String get exploreGlobeLabelAfrica => '非洲';

  @override
  String get exploreGlobeLabelNorthAmerica => '北美洲';

  @override
  String get exploreGlobeLabelSouthAmerica => '南美洲';

  @override
  String get exploreGlobeLabelOceania => '大洋洲';

  @override
  String get exploreGlobeLabelAntarctica => '南极洲';

  @override
  String get exploreGlobeLabelPacific => '太平洋';

  @override
  String get exploreGlobeLabelAtlantic => '大西洋';

  @override
  String get exploreGlobeLabelIndian => '印度洋';

  @override
  String get archiveDevMockTitle => '模拟数据';

  @override
  String get archiveDevMockHint => '仅调试可见 · 不写入数据库';

  @override
  String archiveDevMockActive(int count) {
    return '已填充 $count 条模拟记录';
  }

  @override
  String get archiveDevMockFill => '填充模拟数据';

  @override
  String get archiveDevMockClear => '一键清除';

  @override
  String get journalPassportCoverTitle => '专注山径贴纸集';

  @override
  String journalPassportCoverSubtitle(String rank, int claimed, int total) {
    return '$rank · 已点亮 $claimed / $total 枚';
  }

  @override
  String get journalPassportStatsTitle => '山行足迹记录';

  @override
  String journalPassportStatsLine(String hours, String km, int journals) {
    return '专注 ${hours}h · 徒步 $km km · 手记 $journals 篇';
  }

  @override
  String journalPassportClaimableReminder(int count) {
    return '有 $count 枚山径贴纸已达标可揭开';
  }

  @override
  String get journalPassportGoReveal => '去揭开';

  @override
  String journalPassportDirectoryTitle(int total) {
    return '$total 枚贴纸页码目录';
  }

  @override
  String get journalPassportDirectoryHint => '点击行翻至对应内页';

  @override
  String get journalPassportDirectoryUnlockTag => '· 可解锁';

  @override
  String get journalPassportFooterMotto => '记录走过的路，而非考核自己';

  @override
  String get journalPassportCoverLabel => '扉页';

  @override
  String journalPassportCoverPageCounter(String total, String label) {
    return '01 / $total · $label';
  }

  @override
  String get journalPassportChapter1Code => 'DOMAIN A · 01';

  @override
  String get journalPassportChapter1Short => '专注深度';

  @override
  String get journalPassportChapter1Title => '启程与心境';

  @override
  String get journalPassportChapter1Note => '专注本身就是旅行，慢慢走也很好。';

  @override
  String get journalPassportChapter2Code => 'DOMAIN A & B';

  @override
  String get journalPassportChapter2Short => '深林初行';

  @override
  String get journalPassportChapter2Title => '深林与步履';

  @override
  String get journalPassportChapter2Note => '穿过林间光影，每一步都算数。';

  @override
  String get journalPassportChapter3Code => 'DOMAIN B · 02';

  @override
  String get journalPassportChapter3Short => '节律晨昏';

  @override
  String get journalPassportChapter3Title => '晨昏与节律';

  @override
  String get journalPassportChapter3Note => '保持松弛而持久的节律，不赶时间。';

  @override
  String get journalPassportChapter4Code => 'DOMAIN C · 03';

  @override
  String get journalPassportChapter4Short => '路线探索';

  @override
  String get journalPassportChapter4Title => '山脊与里程';

  @override
  String get journalPassportChapter4Note => '翻过山脊，每一条小径都有回响。';

  @override
  String get journalPassportChapter5Code => 'DOMAIN C & D';

  @override
  String get journalPassportChapter5Short => '远行奇遇';

  @override
  String get journalPassportChapter5Title => '远方与奇遇';

  @override
  String get journalPassportChapter5Note => '偶遇山间信件，记下不期而遇的惊喜。';

  @override
  String get journalPassportChapter6Code => 'DOMAIN D · 04';

  @override
  String get journalPassportChapter6Short => '收藏手记';

  @override
  String get journalPassportChapter6Title => '行囊与拾光';

  @override
  String get journalPassportChapter6Note => '把走过的山径与光影，温柔收进册页。';

  @override
  String get journalPassportTapToUnlock => '点击解锁贴纸';

  @override
  String journalPassportPageCounter(String page, String total) {
    return '$page / $total';
  }

  @override
  String get journalPassportActionCover => '扉页目录';

  @override
  String journalPassportActionPending(int count) {
    return '待解锁 ($count)';
  }

  @override
  String get journalPassportActionStudio => '去创作台';

  @override
  String get journalPassportActionSavePage => '存此页';

  @override
  String get journalPassportActionSaving => '导出中';

  @override
  String get journalPassportDetailLockedHint => '达成条件后可揭开彩色贴纸';

  @override
  String get journalPassportDetailHint => '滑动贴纸可体验 3D 视差、闪光与反光';

  @override
  String journalPassportDetailProgress(
    String current,
    int target,
    String unit,
  ) {
    return '当前进度：$current / $target $unit';
  }

  @override
  String journalPassportClaimedOn(String date) {
    return '已收录 $date';
  }

  @override
  String journalPassportRewardTitle(String label) {
    return '附赠：$label';
  }

  @override
  String get journalPassportClaimReveal => '揭开贴纸并收录';

  @override
  String get journalPassportGoJournal => '去记录手账';

  @override
  String get journalPassportUseReward => '去创作台使用';

  @override
  String get journalPassportExportSticker => '导出单图 PNG';

  @override
  String journalPassportStickerExported(String title) {
    return '已导出透明底贴纸「$title.png」';
  }

  @override
  String get journalPassportCloseDetail => '关闭详情';

  @override
  String get journalPassportRewardPaper => '画纸';

  @override
  String get journalPassportRewardSticker => '贴纸';

  @override
  String journalPassportClaimSuccess(String title) {
    return '已揭开并收录「$title」';
  }

  @override
  String get journalPassportRhythmFirstDay => '首日';

  @override
  String get journalPassportRhythmFirstWeek => '首周';

  @override
  String get journalPassportRhythmFirstMonth => '首月';

  @override
  String get journalPassportRhythmMidTerm => '中期';

  @override
  String get journalPassportRhythmLongTerm => '长线';

  @override
  String get journalPassportUnitSessions => '次专注';

  @override
  String get journalPassportUnitMinutes => '分钟';

  @override
  String get journalPassportUnitZeroDistractSessions => '次零分心';

  @override
  String get journalPassportUnitDays => '天';

  @override
  String get journalPassportUnitDawnSessions => '次晨行';

  @override
  String get journalPassportUnitNightSessions => '次夜行';

  @override
  String get journalPassportUnitRoutes => '条路线';

  @override
  String get journalPassportUnitKilometers => '公里';

  @override
  String get journalPassportUnitRevisits => '次重访';

  @override
  String get journalPassportUnitRouteRuns => '次走完';

  @override
  String get journalPassportUnitStrokes => '条笔迹';

  @override
  String get journalPassportUnitExports => '次导出';

  @override
  String get journalPassportUnitJournalPages => '篇手账';

  @override
  String get journalPassportUnitPhotos => '张照片';

  @override
  String get journalPassportRewardDaisyLabel => '手绘小雏菊贴纸';

  @override
  String get journalPassportRewardDaisyDesc => '明快暖黄花蕊的小雏菊插画贴纸，可在创作台使用';

  @override
  String get journalPassportRewardCyanotypeLabel => '星空蓝晒画纸';

  @override
  String get journalPassportRewardCyanotypeDesc => '深普鲁士蓝显影星点底纹，配金墨文字';

  @override
  String get journalPassportRewardBoardingPassLabel => '登机牌存根贴纸';

  @override
  String get journalPassportRewardBoardingPassDesc => '经典航班撕角存根，增添旅途叙事感';

  @override
  String get journalPassportRewardParchmentLabel => '羊皮航海图画纸';

  @override
  String get journalPassportRewardParchmentDesc => '带有经纬网格与羊皮肌理的限定底纸';

  @override
  String get journalPassportRewardStarOrbitLabel => '金色星轨徽章贴纸';

  @override
  String get journalPassportRewardStarOrbitDesc => '星环与赤色星点徽章，点亮压轴手账';

  @override
  String get journalPassportRewardPostPigeonLabel => '复古邮戳信鸽贴纸';

  @override
  String get journalPassportRewardPostPigeonDesc => '衔着航空信封的森林绿线描邮鸽贴纸';

  @override
  String get journalPassportRewardWaxSealLabel => '火漆蜡封贴纸';

  @override
  String get journalPassportRewardWaxSealDesc => '朱红复古火漆印章，可贴在手账边角';

  @override
  String get journalPassportRewardSakuraLabel => '樱花粉笺画纸';

  @override
  String get journalPassportRewardSakuraDesc => '温柔横线信笺质感，适合春樱与轻旅记';

  @override
  String get journalPassportFilterAria => '贴纸状态筛选';

  @override
  String journalPassportFilterAll(int count) {
    return '全部 $count';
  }

  @override
  String journalPassportFilterClaimable(int count) {
    return '待揭 $count';
  }

  @override
  String journalPassportFilterClaimed(int count) {
    return '已收 $count';
  }

  @override
  String journalPassportFilterLocked(int count) {
    return '未解 $count';
  }

  @override
  String get journalPassportEmptyFilter => '当前分类暂无贴纸';

  @override
  String get journalPassportShowAll => '显示全部';

  @override
  String get journalPassportTapToReveal => '点击揭开';

  @override
  String get journalPassportCollected => '已收录';

  @override
  String journalPassportStatsCompact(String hours, String km, int journals) {
    return '${hours}h · ${km}km · $journals篇';
  }

  @override
  String get journalPassportPreviousPage => '上一页';

  @override
  String get journalPassportNextPage => '下一页';

  @override
  String mapPinCount(int count) {
    return '$count 条';
  }

  @override
  String mapPinDistance(String km) {
    return '$km km';
  }

  @override
  String mapPinSemantics(String name, int count) {
    return '查看 $name 的 $count 条徒步路线';
  }

  @override
  String get mapAttributionLabel => '地图数据来源';

  @override
  String get roamEntryTitle => '漫游模式';

  @override
  String get roamPlacesSection => '漫游地点';

  @override
  String roamPlaceCount(int count) {
    return '$count 个地点';
  }

  @override
  String get roamStart => '开始漫游';

  @override
  String roamDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get roamNoDestinationHint => '无目的地 · 沿真实街道漫游';

  @override
  String roamPlaceBestTime(String time) {
    return '最佳时段：$time';
  }

  @override
  String roamPlaceDurationRange(int min, int max) {
    return '预计 $min–$max 分钟';
  }

  @override
  String roamTargetDistance(String km) {
    return '目标里程约 $km km';
  }

  @override
  String get roamTimerHintCountdown => '设定 5–90 分钟，到点结束';

  @override
  String get roamTimerHintCountup => '正计时，上限 90 分钟';

  @override
  String get roamTimerHintPomodoro => '专注 10–60 分钟，按番茄节奏休息';

  @override
  String get roamCountupCap => '正计时 · 上限 90 分钟';

  @override
  String get roamDepartureTitle => '漫游出发配置';

  @override
  String get roamPlaceSheetClose => '关闭地点卡';

  @override
  String get roamPlaceDurationLabel => '漫游时长';

  @override
  String get roamPlaceTagsLabel => '标签';

  @override
  String roamPlaceCardSemantics(String name, String region) {
    return '漫游地点 $name，$region';
  }

  @override
  String get roamReady => '准备漫游';

  @override
  String get roamFocusTitle => '漫游中';

  @override
  String get roamSessionPlaceholderTitle => '漫游会话已就绪';

  @override
  String get roamSessionPlaceholderBody => '漫游专注页将在下一批次接入；路线与路过点已生成。';

  @override
  String get roamSessionClose => '关闭漫游会话';

  @override
  String roamSessionEncounters(int count) {
    return '沿途路过 $count 处';
  }

  @override
  String get roamGraphLoadFailed => '漫游数据加载失败';

  @override
  String get roamRouteMissing => '未找到漫游地点';

  @override
  String get roamPoiCategoryCafe => '咖啡';

  @override
  String get roamPoiCategoryBakery => '面包';

  @override
  String get roamPoiCategoryBookshop => '书店';

  @override
  String get roamPoiCategorySight => '风景';

  @override
  String get roamPoiCategoryHeritage => '老建筑';

  @override
  String get roamPoiCategoryMuseum => '博物馆';

  @override
  String get roamPoiCategoryPark => '公园';

  @override
  String get roamPoiCategoryFood => '小馆子';

  @override
  String get roamPoiCategoryBar => '小酒馆';

  @override
  String get roamPoiCategorySweets => '甜品';

  @override
  String get roamPoiCategoryShop => '小店';

  @override
  String get roamPoiCategoryCulture => '剧场';

  @override
  String get roamPlaceParisName => '巴黎';

  @override
  String get roamPlaceParisEnglishName => 'Paris';

  @override
  String get roamPlaceParisRegion => '玛黑区 · 塞纳河左岸';

  @override
  String get roamPlaceParisBlurb => '沿着玛黑区的小巷和塞纳河岸慢慢走，咖啡店、旧书店和桥上的风会自己出现。';

  @override
  String get roamPlaceParisTags => '咖啡 · 书店 · 河岸';

  @override
  String get roamPlaceParisBestTime => '清晨或傍晚';

  @override
  String get roamPlaceKyotoName => '京都';

  @override
  String get roamPlaceKyotoEnglishName => 'Kyoto';

  @override
  String get roamPlaceKyotoRegion => '祇园 · 东山';

  @override
  String get roamPlaceKyotoBlurb => '从祇园的石板路拐进东山的巷子，茶屋、寺院和旧书店藏在每一个转角。';

  @override
  String get roamPlaceKyotoTags => '古街 · 茶屋 · 寺院';

  @override
  String get roamPlaceKyotoBestTime => '清晨或黄昏';

  @override
  String get roamPlaceGulangyuName => '鼓浪屿';

  @override
  String get roamPlaceGulangyuEnglishName => 'Gulangyu';

  @override
  String get roamPlaceGulangyuRegion => '厦门 · 鼓浪屿';

  @override
  String get roamPlaceGulangyuBlurb => '没有汽车的岛上，沿着老别墅和海边的小路走，书店、咖啡馆和琴声会陪你一段。';

  @override
  String get roamPlaceGulangyuTags => '海岛 · 老别墅 · 咖啡馆';

  @override
  String get roamPlaceGulangyuBestTime => '上午或傍晚';

  @override
  String roamWalkedKm(String distance) {
    return '已漫游 $distance';
  }

  @override
  String get roamPaused => '已暂停漫游';

  @override
  String get roamPausedHint => '计时与脚步已停住，点击继续按钮接着走';

  @override
  String get roamEndConfirmTitle => '结束这次漫游？';

  @override
  String roamEndConfirmMessage(int minutes, String distance) {
    return '已漫游 $minutes 分钟 · $distance，结束后会记录这次漫游。';
  }

  @override
  String get roamContinue => '继续漫游';

  @override
  String get roamEndConfirm => '结束漫游';

  @override
  String roamTargetReached(int minutes) {
    return '已漫游 $minutes 分钟';
  }

  @override
  String get roamTargetPrompt => '时间到了，想继续走一会儿，还是现在就结束？';

  @override
  String get roamWeatherFallback => '街角的风正好';

  @override
  String get roamSettleTitle => '漫游结束';

  @override
  String roamSettleSubtitle(String place) {
    return '$place · 漫无目的地走了一会儿';
  }

  @override
  String roamSettleDuration(int minutes) {
    return '专注 $minutes 分钟';
  }

  @override
  String roamSettleEncounters(int count) {
    return '路过 $count 处';
  }

  @override
  String get roamSettleBackHome => '返回首页';

  @override
  String encounterToastTitle(String name) {
    return '路过 · $name';
  }

  @override
  String encounterToastSubtitle(String line) {
    return '$line';
  }

  @override
  String get roamShortCafe => '咖啡香飘了出来';

  @override
  String get roamShortBakery => '刚出炉的面包香';

  @override
  String get roamShortBookshop => '橱窗里摆着旧书';

  @override
  String get roamShortSight => '这里的风景值得停一停';

  @override
  String get roamShortHeritage => '老建筑在街角静静站着';

  @override
  String get roamShortMuseum => '博物馆的门廊很安静';

  @override
  String get roamShortPark => '树影里透下一点光';

  @override
  String get roamShortFood => '小馆子里飘出饭菜香';

  @override
  String get roamShortBar => '小酒馆的灯亮着';

  @override
  String get roamShortSweets => '橱窗里的甜点很诱人';

  @override
  String get roamShortShop => '小店门口摆着些小物';

  @override
  String get roamShortCulture => '剧场门口贴着海报';

  @override
  String roamJournalTitle(String place) {
    return '$place · 漫无目的地走了一会儿';
  }

  @override
  String roamJournalOpening(String timeOfDay, String place) {
    return '没有目的地，也没有要赶的路。$timeOfDay从$place出发，沿着小巷慢慢走。';
  }

  @override
  String roamJournalClosing1(String place) {
    return '原来不赶路的时候，$place会把细节还给你。';
  }

  @override
  String roamJournalClosing2(String timeOfDay) {
    return '走着走着，$timeOfDay的风就慢了下来。';
  }

  @override
  String roamJournalClosing3(String weather) {
    return '下次还想在$weather里这样走一段。';
  }

  @override
  String get roamJournalClosing4 => '不赶路的时候，连转角都变得温柔。';

  @override
  String get roamJournalNoEncounters => '这次没有特别记下什么，只是慢慢走了一段。';

  @override
  String get roamJournalHighlightsTitle => '沿途路过';

  @override
  String roamJournalRouteDistance(String km) {
    return '已漫游 $km 公里';
  }

  @override
  String roamJournalTotalDistance(String km, int count) {
    return '已漫游 $km 公里 · 路过 $count 处';
  }

  @override
  String roamJournalTicketTitle(String region) {
    return '$region · 漫游';
  }

  @override
  String get roamJournalTimeMorning => '清晨';

  @override
  String get roamJournalTimeAfternoon => '午后';

  @override
  String get roamJournalTimeEvening => '傍晚';

  @override
  String get roamJournalTimeNight => '夜里';

  @override
  String get roamJournalWeatherDefault => '微风';

  @override
  String roamJournalEncounterCafe(String name) {
    return '路过「$name」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。|路过「$name」，推门进去点了杯热咖啡，坐在窗边发了会儿呆。|路过「$name」，咖啡豆的香气一路跟着我走了好远。';
  }

  @override
  String roamJournalEncounterBakery(String name) {
    return '路过「$name」，刚出炉的面包香让人挪不动脚。|路过「$name」，买了一只可颂，边走边吃。|路过「$name」，橱窗里的面包还冒着热气。';
  }

  @override
  String roamJournalEncounterBookshop(String name) {
    return '路过「$name」，在门口翻了几页书，记下了下次要来的书名。|路过「$name」，旧书页的味道让人放慢了脚步。|路过「$name」，忍不住进去逛了一圈，出来时天光都软了。';
  }

  @override
  String roamJournalEncounterSight(String name) {
    return '路过「$name」，站了一会儿，把眼前的风景记在心里。|路过「$name」，风把衣角吹起来，忍不住多看了两眼。|路过「$name」，光线正好，连呼吸都慢了下来。';
  }

  @override
  String roamJournalEncounterHeritage(String name) {
    return '路过「$name」，抬头看了看老建筑的窗檐。|路过「$name」，墙上的光影让人停了停。|路过「$name」，想象着这里曾经的样子。';
  }

  @override
  String roamJournalEncounterMuseum(String name) {
    return '路过「$name」，在门口看了看展讯，记下了下次要来的展览。|路过「$name」，石阶和门廊都透着安静。|路过「$name」，在台阶上坐了一会儿。';
  }

  @override
  String roamJournalEncounterPark(String name) {
    return '路过「$name」，树影落在小路上，走得很轻。|路过「$name」，在长椅上歇了歇脚。|路过「$name」，风里带着草木的味道。';
  }

  @override
  String roamJournalEncounterFood(String name) {
    return '路过「$name」，饭菜的香气从窗口飘出来。|路过「$name」，门口的小黑板写着今日菜单。|路过「$name」，忍不住放慢了脚步。';
  }

  @override
  String roamJournalEncounterBar(String name) {
    return '路过「$name」，门口的灯已经亮起来了。|路过「$name」，听见里面传来轻轻的笑声。|路过「$name」，记下了下次想来的时间。';
  }

  @override
  String roamJournalEncounterSweets(String name) {
    return '路过「$name」，橱窗里的甜点让人停下脚步。|路过「$name」，买了一小块蛋糕，甜味留在舌尖。|路过「$name」，空气里都是奶油香。';
  }

  @override
  String roamJournalEncounterShop(String name) {
    return '路过「$name」，橱窗里的小物件让人看了好一会儿。|路过「$name」，推门进去逛了逛。|路过「$name」，门口的风铃响了一声。';
  }

  @override
  String roamJournalEncounterCulture(String name) {
    return '路过「$name」，门口的海报写着今晚的演出。|路过「$name」，想象着幕布拉开的样子。|路过「$name」，在台阶上站了一会儿。';
  }

  @override
  String roamSettlementTitle(String place) {
    return '$place · 漫游结算';
  }

  @override
  String get roamSettlementSubtitle => '漫游结算';

  @override
  String get roamSettlementEncounters => '沿途路过';

  @override
  String roamSettlementEncounterCount(int count) {
    return '路过 $count 处';
  }

  @override
  String get roamSettlementAgain => '再漫游一次';

  @override
  String get roamSettlementViewJournal => '查看手账';

  @override
  String get roamSettlementBackHome => '返回首页';

  @override
  String get roamSettlementWalked => '已漫游里程';

  @override
  String get roamSettlementFocus => '专注时长';

  @override
  String get roamSettlementNoEncounters => '这次没有特别记下什么，只是慢慢走了一段。';

  @override
  String get roamSettlementJournalPreviewTitle => '漫游手记';

  @override
  String roamSettlementShareText(String place, int count) {
    return '我在$place漫无目的地走了一会儿，路过 $count 处风景。';
  }

  @override
  String roamSettlementPosterTitle(String place) {
    return '在 $place 漫游';
  }

  @override
  String get roamSettlementPosterMeta => '无目的地 · 沿真实街道漫游';

  @override
  String roamSettlementPosterWalked(String km) {
    return '已漫游 $km km';
  }

  @override
  String roamSettlementPosterEncounters(int count) {
    return '路过 $count 处';
  }

  @override
  String roamSettlementPosterFocus(int minutes) {
    return '专注 $minutes 分钟';
  }

  @override
  String get journeyWhisperTitle => '此刻在路上';

  @override
  String get journeyWhisperSummaryTitle => '这一路';

  @override
  String get journeyWhisperSummaryEmpty => '这一路还没有留下感受。';

  @override
  String get exploreWorldNowTitle => '远方此刻';

  @override
  String get exploreWorldNowExpand => '展开';

  @override
  String get exploreWorldNowCollapse => '收起';

  @override
  String get exploreWorldNowEmpty => '世界正在安静地运转。';

  @override
  String get worldNowSeasonTag => '时令';

  @override
  String get worldNowLocalTime => '当地时间';

  @override
  String get worldNowSourcePrefix => '口径：';

  @override
  String get postcardEntry => '世界明信片';

  @override
  String get postcardBackTitle => '写给抵达时的自己';

  @override
  String get postcardBackHint => '选一句想说的话，也可以自己写。';

  @override
  String get postcardBackPlaceholder => '写一句给此刻的自己…';

  @override
  String get postcardBackEmpty => '不写也 OK';

  @override
  String get postcardBackShuffle => '换一批';

  @override
  String get postcardSave => '保存明信片';

  @override
  String get postcardShare => '分享';

  @override
  String get postcardClose => '关闭';

  @override
  String get postcardNotYet => '这条路线的世界明信片会在下一次抵达时出现。';

  @override
  String get postcardAlready => '这次没有新的世界明信片，继续走，下一张正在路上。';

  @override
  String get postcardSeasonNote => '时令 · 非实时';

  @override
  String get postcardStampValue => '0.25°';

  @override
  String get postcardStampAlt => '1 MIN = 100 M';

  @override
  String get postcardBackLabel => '背面寄语';

  @override
  String get postcardWorldNowLabel => '世界此刻';

  @override
  String get postcardSwitchToShare => '分享卡';

  @override
  String get postcardSwitchToWorld => '世界明信片';

  @override
  String get aspirationsTitle => '心愿';

  @override
  String get aspirationsSubtitle => '想去的地方 · 想做的事';

  @override
  String get aspirationsAdd => '添加心愿';

  @override
  String get aspirationsEmpty => '还没有心愿。写下一个想去的地方，或一件想做成的事。';

  @override
  String get aspirationKindPlace => '想去的地方';

  @override
  String get aspirationKindEvent => '想做的事';

  @override
  String get aspirationPlaceLabel => '地点';

  @override
  String get aspirationPlaceCustom => '自定义名称';

  @override
  String get aspirationPlaceCustomHint => '比如：外婆家的老槐树';

  @override
  String get aspirationEventTitleLabel => '想做成什么';

  @override
  String get aspirationEventTitleHint => '比如：跑完一次半马';

  @override
  String get aspirationTargetDateLabel => '目标日期（可选）';

  @override
  String get aspirationTargetDateHint => 'YYYY-MM-DD';

  @override
  String get aspirationTargetKmLabel => '目标里程 km（可选）';

  @override
  String get aspirationTargetFocusLabel => '目标专注分钟（可选）';

  @override
  String get aspirationNoteLabel => '备注（可选）';

  @override
  String get aspirationNoteHint => '为什么想去 / 想做成';

  @override
  String get aspirationSave => '保存心愿';

  @override
  String get aspirationEdit => '编辑';

  @override
  String get aspirationDelete => '删除';

  @override
  String get aspirationDeleteTitle => '删除这个心愿？';

  @override
  String get aspirationDeleteMessage => '删除后，为它记录的未来信也会一起删除。';

  @override
  String get aspirationMarkAchieved => '做到了';

  @override
  String get aspirationMarkArrived => '已抵达';

  @override
  String aspirationAchievedPlace(String date) {
    return '已抵达 · $date';
  }

  @override
  String aspirationAchievedEvent(String date) {
    return '已做到 · $date';
  }

  @override
  String aspirationDaysPlace(int days, String km) {
    return '距离去见你还有 $days 天 · 已为它走了 $km km';
  }

  @override
  String aspirationDaysEvent(String title, int days, String hours) {
    return '距离 $title 还有 $days 天 · 已为它专注了 $hours';
  }

  @override
  String aspirationNoDateKm(String km) {
    return '已为它走了 $km km';
  }

  @override
  String aspirationNoDateFocus(String hours) {
    return '已为它专注了 $hours';
  }

  @override
  String aspirationDaysOnly(int days) {
    return '还有 $days 天';
  }

  @override
  String get aspirationHomeTitle => '心愿';

  @override
  String get aspirationHomeEmpty => '写下一个想去的地方，或一件想做成的事';

  @override
  String get aspirationHomeOpen => '查看心愿';

  @override
  String get aspirationFutureLetterLabel => '写给做到那天的自己（可选）';

  @override
  String get aspirationFutureLetterHint => '做到那天，想对现在的自己说什么？';

  @override
  String get aspirationFutureLetterSealed => '这封信已封存，做到那天才会打开。';

  @override
  String get aspirationFutureLetterEcho => '这是你当时写下的';

  @override
  String get aspirationFutureLetterOpen => '打开这封信';

  @override
  String get aspirationFutureLetterDelete => '删除这封信';

  @override
  String get aspirationFutureLetterDeleteTitle => '删除这封信？';

  @override
  String get aspirationFutureLetterDeleteMessage => '删除后无法恢复。';

  @override
  String get aspirationFutureLetterSaved => '信已封存，等做到那天再打开。';

  @override
  String get aspirationSaved => '心愿已保存';

  @override
  String get aspirationAchievedToast => '又做到了一件想做的事';

  @override
  String get aspirationArrivedToast => '抵达了想去的地方';

  @override
  String get futureLettersTitle => '写给未来的自己';

  @override
  String get futureLettersEmpty => '还没有写给未来的信。';

  @override
  String futureLetterLockedUntil(String date) {
    return '$date 解锁';
  }

  @override
  String get futureLetterLocked => '还没到打开的时候';

  @override
  String get futureLetterOpen => '打开';

  @override
  String get futureLetterOpened => '已读';

  @override
  String get futureLetterWriteTitle => '写给做到那天的自己';

  @override
  String get futureLetterWriteHint => '做到那天，想对现在的自己说什么？';

  @override
  String get futureLetterWriteSave => '封存这封信';

  @override
  String get futureLetterWriteSaved => '信已封存';

  @override
  String get futureLetterWriteEntry => '写一句话给做到那天的自己';

  @override
  String get futureLetterWriteEntrySubtitle => '封存后不可修改，做到那天再打开';

  @override
  String get futureLetterWriteAction => '写一封';

  @override
  String get futureLetterRouteLinked => '写给这条路线完成时的自己';

  @override
  String get futureLetterDelete => '删除';

  @override
  String get futureLetterDeleteTitle => '删除这封信？';

  @override
  String get futureLetterDeleteMessage => '删除后无法恢复。';

  @override
  String get futureLetterDeliverAtLabel => '解锁日期（可选）';

  @override
  String get futureLetterDeliverAtHint => 'YYYY-MM-DD';

  @override
  String get futureLetterBodyLabel => '信的内容';

  @override
  String get futureLetterBodyHint => '写给做到那天的自己…';

  @override
  String get futureLetterBodyRequired => '写点什么再封存吧';

  @override
  String get futureLetterTooLong => '最多 200 字';

  @override
  String get futureLetterOpenedToast => '这是你当时写下的';

  @override
  String get worldMailboxTitle => '世界信箱';

  @override
  String worldMailboxSubtitle(int count) {
    return '$count 张明信片';
  }

  @override
  String get worldMailboxEmpty => '还没有收到世界明信片。完成一条路线，第一张就会寄到。';

  @override
  String get worldMailboxFirstBadge => '首次收到';

  @override
  String get worldMailboxFilterAll => '全部';

  @override
  String get worldMailboxFilterPlace => '地点';

  @override
  String get worldMailboxFilterSeason => '季节';

  @override
  String get worldMailboxSeasonSpring => '春';

  @override
  String get worldMailboxSeasonSummer => '夏';

  @override
  String get worldMailboxSeasonAutumn => '秋';

  @override
  String get worldMailboxSeasonWinter => '冬';

  @override
  String get worldMailboxLandscape => '横版 3:2';

  @override
  String get worldMailboxPortrait => '竖版 3:4';

  @override
  String get worldMailboxDelete => '删除明信片';

  @override
  String get worldMailboxDeleteTitle => '删除这张明信片？';

  @override
  String get worldMailboxDeleteMessage => '删除后无法恢复。';

  @override
  String get worldMailboxSaved => '明信片已保存';

  @override
  String get worldMailboxNoteSaved => '寄语已保存';

  @override
  String get worldMailboxBack => '返回世界信箱';

  @override
  String get worldMailboxDetailTitle => '世界明信片';

  @override
  String worldMailboxShareText(String place) {
    return '我在 FocusTrail 收到一张来自$place的世界明信片。';
  }

  @override
  String get worldMailboxAchievementFirst => '收到第一张世界明信片';

  @override
  String get worldMailboxAchievementSeasons => '集齐四季';

  @override
  String worldMailboxAchievementSeasonsProgress(int count) {
    return '已收集 $count/4 个季节';
  }

  @override
  String get worldMailboxEntry => '世界信箱';

  @override
  String get settlementJourneyWhispersTitle => '这一路';

  @override
  String get settlementJourneyWhispersEmpty => '这一路还没有留下感受。';

  @override
  String get settlementFutureLetterTitle => '写给做到那天的自己';

  @override
  String get settlementFutureLetterEcho => '这是你当时写下的';

  @override
  String get worldNowMonthlyTitle => '世界时令志';

  @override
  String worldNowMonthlySubtitle(int month) {
    return '$month 月 · 时令';
  }

  @override
  String get worldNowMonthlyEmpty => '这个月世界很安静。';

  @override
  String get journeyReportWorldEchoTitle => '这段时间世界发生了什么';

  @override
  String get journeyReportWorldEchoEmpty => '这段时间世界很安静。';

  @override
  String get postcardPickWhisper => '选一条路途感受';

  @override
  String get postcardWhisperNone => '不选';

  @override
  String get onboardingThreePanelDesk => '书桌';

  @override
  String get onboardingThreePanelWindow => '窗外';

  @override
  String get onboardingThreePanelEarth => '地球';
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
  String get tabJournal => '旅記';

  @override
  String get journalHubTitle => '拾光旅記';

  @override
  String journalSectionPages(int count) {
    return '手帳本 ($count)';
  }

  @override
  String get journalSectionAchievements => '成就';

  @override
  String get journalCreate => '創作';

  @override
  String get journalContinueDraft => '繼續草稿';

  @override
  String get journalNewPage => '新建一頁';

  @override
  String get journalEditPage => '編輯此頁';

  @override
  String get journalDeletePage => '刪除當前頁';

  @override
  String get journalDeletePageTitle => '刪除這頁手帳？';

  @override
  String get journalDeletePageMessage => '刪除後無法復原，已獲得的成就與創作累計會保留。';

  @override
  String get journalSaving => '儲存中';

  @override
  String get journalSave => '儲存';

  @override
  String get journalSaved => '已收錄至總手帳本';

  @override
  String get journalSaveFailed => '儲存失敗，請重試';

  @override
  String get journalDraftSaveFailed => '草稿儲存失敗，請檢查儲存空間';

  @override
  String get journalDiscardTitle => '放棄未儲存的修改？';

  @override
  String get journalDiscardMessage => '離開前可以先儲存到總手帳本；放棄後仍保留自動草稿直到下次儲存。';

  @override
  String get journalDiscard => '放棄修改';

  @override
  String get journalContinueEditing => '繼續編輯';

  @override
  String get journalUndo => '復原';

  @override
  String get journalRedo => '重做';

  @override
  String get journalNoPages => '還沒有已儲存的手帳頁';

  @override
  String journalPageCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get journalPreviousPage => '上一頁';

  @override
  String get journalNextPage => '下一頁';

  @override
  String get journalToolTrip => '旅途';

  @override
  String get journalToolTemplate => '換版';

  @override
  String get journalToolSticker => '圖貼';

  @override
  String get journalToolFrame => '相框';

  @override
  String get journalToolBrush => '畫筆';

  @override
  String get journalToolStyle => '樣式';

  @override
  String get journalSelectRoute => '選擇旅途';

  @override
  String get journalRoutePending => '待出發';

  @override
  String get journalRemix => '隨機整理';

  @override
  String get journalSameLayoutCycle => '同版換風';

  @override
  String journalStyleVariantCount(int current) {
    return '樣式 $current/3';
  }

  @override
  String get journalGenreMapGuide => '導覽地圖';

  @override
  String get journalGenreEditorial => '雜誌極簡';

  @override
  String get journalGenreFilm => '膠片復古';

  @override
  String get journalGenreScrapbook => '手帳拼貼';

  @override
  String journalPhotoCountUnit(int count) {
    return '$count圖';
  }

  @override
  String get journalHasMapBadge => '地圖';

  @override
  String get journalPaper => '紙張';

  @override
  String get journalFrame => '相框';

  @override
  String get journalRotateLeft => '向左旋轉';

  @override
  String get journalRotateRight => '向右旋轉';

  @override
  String get journalLayerUp => '圖層上移';

  @override
  String get journalLayerDown => '圖層下移';

  @override
  String get journalDeleteElement => '刪除元素';

  @override
  String get journalEditText => '編輯文字';

  @override
  String get journalTextTitle => '標題';

  @override
  String get journalTextSubtitle => '副標題';

  @override
  String get journalTextBody => '正文';

  @override
  String get journalTextCaption => '文字內容';

  @override
  String get journalTextMeta => '小字 / 時間地點';

  @override
  String get journalHeading => '標題';

  @override
  String get journalOk => '完成';

  @override
  String get journalBrushPen => '普通筆';

  @override
  String get journalBrushHighlighter => '螢光筆';

  @override
  String get journalBrushUndo => '復原上一筆';

  @override
  String get journalBrushClear => '清空筆跡';

  @override
  String get journalPhotos => '路線圖片';

  @override
  String get journalRouteImageHint => '以下為路線資料圖片，不是本次實拍';

  @override
  String get journalReplacePhoto => '替換照片';

  @override
  String get journalAddPhoto => '新增照片';

  @override
  String get journalLockedReward => '領取對應成就後解鎖';

  @override
  String journalLockedRewardCondition(String title, String condition) {
    return '「$title」領取後解鎖：$condition';
  }

  @override
  String get journalLoadingRoutes => '正在載入路線…';

  @override
  String get journalLoadFailed => '旅記載入失敗';

  @override
  String journalCorruptedPages(int count) {
    return '有 $count 頁資料損壞，已暫時跳過';
  }

  @override
  String get journalAchDomainFocus => '專注深度與時長';

  @override
  String get journalAchDomainRhythm => '節律與連續';

  @override
  String get journalAchDomainRoute => '路線與探索';

  @override
  String get journalAchDomainCollection => '收藏與手記';

  @override
  String get journalAchClaim => '領取';

  @override
  String get journalAchClaimed => '已收錄';

  @override
  String get journalAchGoUse => '去使用';

  @override
  String journalAchProgress(String current, int target) {
    return '$current / $target';
  }

  @override
  String get journalTravelerRankTrail01 => '初踏山路旅人';

  @override
  String get journalTravelerRankVoyager06 => '山徑拾光旅人';

  @override
  String get journalTravelerRankRanger12 => '深林漫游行者';

  @override
  String get journalTravelerRankSummit24 => '山海歸途旅者';

  @override
  String get journalAchFirstStepTitle => '踏上山路';

  @override
  String get journalAchFirstStepDesc => '完成首次專注，開啟屬於你的山徑之旅';

  @override
  String get journalAchTenHoursTitle => '十小時長路';

  @override
  String get journalAchTenHoursDesc => '累計有效專注時長達到 600 分鐘';

  @override
  String get journalAchZeroDistractTitle => '止水心境';

  @override
  String get journalAchZeroDistractDesc => '完成 5 次全程零分心專注';

  @override
  String get journalAchFiftyMinutesTitle => '一氣呵成';

  @override
  String get journalAchFiftyMinutesDesc => '單次有效專注達到 50 分鐘';

  @override
  String get journalAchNinetyZenTitle => '深林獨行';

  @override
  String get journalAchNinetyZenDesc => '同一次專注 ≥90 分鐘且保持零分心';

  @override
  String get journalAchDayFourHoursTitle => '山中一日';

  @override
  String get journalAchDayFourHoursDesc => '單日累計有效專注達到 240 分鐘';

  @override
  String get journalAchFiftySessionsTitle => '步履不停';

  @override
  String get journalAchFiftySessionsDesc => '累計完成 50 次專注行程';

  @override
  String get journalAchThreeDayStreakTitle => '三日不息';

  @override
  String get journalAchThreeDayStreakDesc => '歷史最長連續 3 個自然日有專注記錄';

  @override
  String get journalAchSevenDayStreakTitle => '七日山行';

  @override
  String get journalAchSevenDayStreakDesc => '歷史最長連續 7 個自然日有專注記錄';

  @override
  String get journalAchFiveDaysWeekTitle => '一周五程';

  @override
  String get journalAchFiveDaysWeekDesc => '任意連續 7 個自然日內有 5 天專注';

  @override
  String get journalAchDawnFocusTitle => '晨光啟程';

  @override
  String get journalAchDawnFocusDesc => '在清晨 05:00–08:00 完成一次專注';

  @override
  String get journalAchNightFocusTitle => '星夜歸途';

  @override
  String get journalAchNightFocusDesc => '在夜晚 22:00–02:00 完成一次專注';

  @override
  String get journalAchFirstFinishTitle => '初次抵達';

  @override
  String get journalAchFirstFinishDesc => '走完第 1 條真實徒步路線';

  @override
  String get journalAchThreePeaksTitle => '山脊漫游者';

  @override
  String get journalAchThreePeaksDesc => '走完 3 條不同路線，或為 3 條路線保存手帳';

  @override
  String get journalAchHundredKmTitle => '百公里丈量';

  @override
  String get journalAchHundredKmDesc => '累計徒步里程達到 100 公里';

  @override
  String get journalAchRouteRevisitTitle => '故道重逢';

  @override
  String get journalAchRouteRevisitDesc => '同一條路線累計走完 5 次';

  @override
  String get journalAchRouteSingleRunTitle => '一氣走完';

  @override
  String get journalAchRouteSingleRunDesc => '單場專注換算里程達到該路線全程';

  @override
  String get journalAchFiveRoutesTitle => '五徑通幽';

  @override
  String get journalAchFiveRoutesDesc => '走完 5 條不同的徒步路線';

  @override
  String get journalAchThousandKmTitle => '千里之行';

  @override
  String get journalAchThousandKmDesc => '累計徒步里程達到 1000 公里';

  @override
  String get journalAchTenStrokesTitle => '落筆成痕';

  @override
  String get journalAchTenStrokesDesc => '在創作台累計留下 10 條畫筆筆跡';

  @override
  String get journalAchThreeExportsTitle => '寄出山頁';

  @override
  String get journalAchThreeExportsDesc => '成功匯出 3 次手帳圖片';

  @override
  String get journalAchFirstJournalTitle => '提筆時刻';

  @override
  String get journalAchFirstJournalDesc => '保存第 1 篇手帳至總手帳本';

  @override
  String get journalAchTenJournalsTitle => '山中日記';

  @override
  String get journalAchTenJournalsDesc => '累計保存 10 篇手帳';

  @override
  String get journalAchTenPhotosTitle => '光影拾遺';

  @override
  String get journalAchTenPhotosDesc => '當前手帳頁中累計收錄 10 張照片';

  @override
  String get journalExportBook => '匯出整本長圖';

  @override
  String get journalExportSuccess => '手帳圖片已儲存';

  @override
  String get journalExportFailed => '匯出失敗，請重試';

  @override
  String get journalExporting => '正在匯出…';

  @override
  String get journalBookExportTitle => '拾光旅行總手帳本';

  @override
  String journalBookExportSubtitle(int count) {
    return '共 $count 篇旅途記錄';
  }

  @override
  String get journalGenHighlightsTitle => '看點';

  @override
  String get journalGenHike => '健行';

  @override
  String get journalGenSlowNote => '注意補給，慢慢走～';

  @override
  String journalGenWeatherSlowNote(String weather) {
    return '$weather，慢慢走～';
  }

  @override
  String journalGenRouteDistance(String km, int elevation) {
    return '$km 公里 · $elevation 公尺爬升';
  }

  @override
  String journalGenBestSeason(String season) {
    return '最佳季節：$season';
  }

  @override
  String journalGenTotalDistance(String km, int elevation) {
    return '全程 $km 公里，累計爬升 $elevation 公尺';
  }

  @override
  String journalGenViaMilestones(String milestones) {
    return '途經$milestones';
  }

  @override
  String get journalGenMilestoneSeparator => '、';

  @override
  String journalGenDifficultyCaption(int difficulty, String km, int elevation) {
    return '難度 $difficulty/5 · $km 公里 · 爬升 $elevation 公尺。';
  }

  @override
  String journalGenFallbackQuote(int days, String theme) {
    return '$days 天 · $theme，值得慢慢走。';
  }

  @override
  String journalGenFieldAtlasDay(String distance) {
    return '行跡路線 · $distance';
  }

  @override
  String get journalGenNightEdition => 'NIGHT EDITION · 夜間特刊';

  @override
  String get journalGenTravelEssay => 'TRAVEL ESSAY · 旅途隨筆';

  @override
  String journalGenTimelineDay(String day, String date) {
    return '第 $day 天 · $date';
  }

  @override
  String get journalTplRouteGuide => '路線導覽版';

  @override
  String get journalTplRouteGuideDesc => '路線圖＋雙圖＋看點提示';

  @override
  String get journalTplFieldAtlas => '田野手繪誌';

  @override
  String get journalTplFieldAtlasDesc => '大地圖＋1圖＋時刻日程';

  @override
  String get journalTplEditorial => '雜誌雙欄畫報';

  @override
  String get journalTplEditorialDesc => '大畫幅＋長隨筆 · 無貼紙';

  @override
  String get journalTplGallery => '極簡畫廊三聯';

  @override
  String get journalTplGalleryDesc => '3圖留白網格 · 極簡短句';

  @override
  String get journalTplFilm => '暗房35mm底片';

  @override
  String get journalTplFilmDesc => '暗黑底片＋3連膠卷＋票根';

  @override
  String get journalTplPostcard => '航空明信片';

  @override
  String get journalTplPostcardDesc => '郵票明信片＋牛皮紙短札';

  @override
  String get journalTplPolaroid => '拍立得拼貼';

  @override
  String get journalTplPolaroidDesc => '3圖錯落＋便利貼＋小星星';

  @override
  String get journalTplQuad => '四格照片牆';

  @override
  String get journalTplQuadDesc => '4圖混搭框＋車票＋塗鴉';

  @override
  String get journalTplTimeline => '慢時光日程本';

  @override
  String get journalTplTimelineDesc => '時間軸＋雙圖＋隨手批註';

  @override
  String get journalMix1p => '1圖·長文畫報';

  @override
  String get journalMix1pDesc => '單張主圖配刊物長隨筆';

  @override
  String get journalMix2p => '2圖·路線攻略';

  @override
  String get journalMix2pDesc => '手繪地圖配雙圖與看點';

  @override
  String get journalMix3p => '3圖·輕便簽風';

  @override
  String get journalMix3pDesc => '三圖拼貼配便簽與車票';

  @override
  String get journalMix4p => '4圖·四格照片牆';

  @override
  String get journalMix4pDesc => '四張同程瞬間搭精簡短句';

  @override
  String get journalVarMintJournal => '淺青手帳';

  @override
  String get journalVarKraftRetro => '牛皮復古';

  @override
  String get journalVarSageGuide => '松綠導覽';

  @override
  String get journalVarSageAtlas => '松綠圖誌';

  @override
  String get journalVarCreamMirror => '暖米鏡像';

  @override
  String get journalVarNewsNotes => '報刊手記';

  @override
  String get journalVarNewsDay => '報刊白晝';

  @override
  String get journalVarDarkIssue => '暗夜特刊';

  @override
  String get journalVarLinenGrid => '素白方格';

  @override
  String get journalVarWhiteGallery => '素白展陳';

  @override
  String get journalVarDarkGallery => '暗黑畫廊';

  @override
  String get journalVarNewsInstant => '暖紙拍立得';

  @override
  String get journalVarDarkRoom => '暗房黑底';

  @override
  String get journalVarKraftProof => '牛皮小樣';

  @override
  String get journalVarWhitePrint => '素白印相';

  @override
  String get journalVarKraftAir => '牛皮航空';

  @override
  String get journalVarCreamMail => '暖米郵札';

  @override
  String get journalVarMintBreeze => '淺青海風';

  @override
  String get journalVarCreamCollage => '暖米拼貼';

  @override
  String get journalVarMintMirror => '淺青鏡像';

  @override
  String get journalVarKraftMail => '牛皮郵札';

  @override
  String get journalVarCreamQuad => '暖米四格';

  @override
  String get journalVarDarkWall => '暗房膠片牆';

  @override
  String get journalVarSageMix => '松綠混搭';

  @override
  String get journalVarMintSchedule => '淺青日程';

  @override
  String get journalVarCreamSymmetry => '暖米對稱';

  @override
  String get journalVarNewsDocumentary => '報刊紀實';

  @override
  String get journalPaperMintDots => '薄荷點陣';

  @override
  String get journalPaperCreamDots => '暖米點陣';

  @override
  String get journalPaperKraftDots => '牛皮點陣';

  @override
  String get journalPaperLinenGrid => '亞麻方格';

  @override
  String get journalPaperDarkFilm => '暗房黑';

  @override
  String get journalPaperSageMatte => '鼠尾草';

  @override
  String get journalPaperNewsprint => '舊報紙';

  @override
  String get journalPaperParchmentMap => '羊皮地圖';

  @override
  String get journalPaperCyanotypeStar => '藍曬星夜';

  @override
  String get journalPaperSakuraLetter => '櫻花信箋';

  @override
  String get journalFontHandwriting => '手寫';

  @override
  String get journalFontLiterary => '文學';

  @override
  String get journalFontPlayful => '童趣';

  @override
  String get journalFontRetro => '復古';

  @override
  String get journalFramePolaroid => '拍立得';

  @override
  String get journalFrameWashiTape => '和紙膠帶';

  @override
  String get journalFrameRoundClip => '圓形裁切';

  @override
  String get journalFrameDieCut => '模切白邊';

  @override
  String get journalFrameFilmStrip => '電影膠片';

  @override
  String get journalFramePostcard => '航空明信片';

  @override
  String get journalFrameEditorialMat => '雜誌襯邊';

  @override
  String get journalTapeYellowDots => '黃點膠帶';

  @override
  String get journalTapeBlueStripes => '藍條紋';

  @override
  String get journalTapeSageKraft => '鼠尾草';

  @override
  String get journalTapeCrimsonGingham => '紅格紋';

  @override
  String get journalDoodleHeart => '愛心';

  @override
  String get journalDoodleStar => '星星';

  @override
  String get journalDoodleArrow => '箭頭';

  @override
  String get journalDoodleCompass => '指南針';

  @override
  String get journalDoodleSpark => '閃光';

  @override
  String get journalDoodlePin => '定位';

  @override
  String get journalDoodleWaxSeal => '火漆印';

  @override
  String get journalDoodleBoardingPass => '登機牌';

  @override
  String get journalDoodleDaisy => '雛菊';

  @override
  String get journalDoodlePostPigeon => '信鴿';

  @override
  String get journalDoodleStarOrbit => '星軌';

  @override
  String get journalExportPng => '匯出當前頁';

  @override
  String get journalBrushWidthFine => '細';

  @override
  String get journalBrushWidthMedium => '中';

  @override
  String get journalBrushWidthBold => '粗';

  @override
  String get tabArchive => '足跡';

  @override
  String get focusDefaultTagName => '專注';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '已完成 $minutes 分鐘專注，點擊結算或繼續前行。';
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
  String explorePaceMain(int meters) {
    return '專注 1 分鐘，前進 $meters 公尺';
  }

  @override
  String get explorePaceSub => '可分多次完成 · 進度自動儲存';

  @override
  String exploreBestSeason(String season) {
    return '最佳季節：$season';
  }

  @override
  String get exploreTrailPreview => '路線軌跡';

  @override
  String exploreMilestonesCount(int count) {
    return '沿途里程碑（$count）';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '封面照片：$credit';
  }

  @override
  String exploreFocusCost(String duration) {
    return '需專注 $duration';
  }

  @override
  String exploreGainAndMax(int max) {
    return '累計爬升 · 最高 $max m';
  }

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
  String get exploreGoUnlock => '解鎖路線';

  @override
  String get exploreYouAreHere => '你在這裡';

  @override
  String exploreProfileSemantics(String walked, String total, int max) {
    return '海拔剖面，已走 $walked / 共 $total，最高 $max 米';
  }

  @override
  String get exploreYourJourney => '你的旅程';

  @override
  String exploreNextStopFocus(String name, String duration) {
    return '下一站 $name · 還需專注 $duration';
  }

  @override
  String exploreFocusRemaining(String duration) {
    return '還需專注 $duration';
  }

  @override
  String get exploreFinished => '完走';

  @override
  String exploreFinishedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '完走 · $dateString';
  }

  @override
  String get exploreFocusTotalLabel => '累計專注';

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
  String exploreAltitudeRisk(int ele) {
    return '最高點 $ele m，有高原反應風險；真實徒步請預留海拔適應時間。';
  }

  @override
  String get exploreUnlockPro => 'Pro 會員免費解鎖';

  @override
  String exploreUnlockPrice(String price) {
    return '解鎖此路線 ¥$price';
  }

  @override
  String get exploreHikeAgain => '重走此路線';

  @override
  String exploreResumeFromCheckpoint(String distance) {
    return '繼續徒步 · 已走 $distance';
  }

  @override
  String get exploreStartFromHere => '開始徒步此路線';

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
  String get settlementContinueSouvenir => '打開旅記看看這趟旅程';

  @override
  String get settlementBackHome => '回到首頁';

  @override
  String get settlementAgain => '再來一次';

  @override
  String get settlementGenerateShareCard => '生成分享卡';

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
    return '$range · $duration · $count 段';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '$date專注記錄';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '$duration · $count 段專注';
  }

  @override
  String get archiveEmptyStartTitle => '從第一段專注開始';

  @override
  String get archiveEmptyStartDescription => '完成專注後，這裡會記錄你的時長趨勢、節律與長期堅持。';

  @override
  String get archiveEmptyRangeDescription => '換個時間範圍，或從一段專注開始。';

  @override
  String get archiveStartFocus => '開始專注';

  @override
  String get archiveClearTagFilter => '清除篩選';

  @override
  String get archiveRangeDay => '日';

  @override
  String get archiveRangeWeek => '週';

  @override
  String get archiveRangeMonth => '月';

  @override
  String archivePeriodFocus(String period) {
    return '$period專注';
  }

  @override
  String get archiveTodayFocus => '今日專注';

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '$days 個活躍日 · $count 段專注';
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
  String get archiveNoPreviousComparison => '尚無同期比較';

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
  String archiveHoursSubtitle(int count) {
    return '按開始時間統計 · 基於 $count 段專注，僅作回顧參考';
  }

  @override
  String archiveHourLabel(int hour) {
    return '$hour時';
  }

  @override
  String get archiveTrendTitle => '專注節奏';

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
  String get archiveTagTitle => '時間去向';

  @override
  String get archiveTagStudy => '學業備考';

  @override
  String get archiveTagRead => '閱讀研習';

  @override
  String get archiveTagWrite => '寫作創作';

  @override
  String get archiveTagSubtitle => '點擊標籤只看這一類';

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
  String archiveBackToCurrent(String period) {
    return '回到$period';
  }

  @override
  String get archiveBackToThisWeek => '回到本週';

  @override
  String get archiveCurrentToday => '今天';

  @override
  String get archiveCurrentWeek => '本週';

  @override
  String get archiveCurrentMonth => '本月';

  @override
  String get archivePeriodSemantics => '瀏覽粒度';

  @override
  String get archiveCustomPeriodTab => '自訂';

  @override
  String archivePeriodDot(String period, String range) {
    return '$period · $range';
  }

  @override
  String get archivePreviousPeriod => '上一週期';

  @override
  String get archiveNextPeriod => '下一週期';

  @override
  String get archiveOpenDatePicker => '選擇日期範圍';

  @override
  String get archiveWeekdayMondayFull => '週一';

  @override
  String get archiveWeekdayTuesdayFull => '週二';

  @override
  String get archiveWeekdayWednesdayFull => '週三';

  @override
  String get archiveWeekdayThursdayFull => '週四';

  @override
  String get archiveWeekdayFridayFull => '週五';

  @override
  String get archiveWeekdaySaturdayFull => '週六';

  @override
  String get archiveWeekdaySundayFull => '週日';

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
    return '共 $count 天';
  }

  @override
  String get archivePickerDayTitle => '選擇日期';

  @override
  String get archivePickerWeekTitle => '選擇一週';

  @override
  String get archivePickerMonthTitle => '選擇月份';

  @override
  String get archivePickerRangeTitle => '選擇日期區間';

  @override
  String get archivePickerPrevMonth => '上個月';

  @override
  String get archivePickerNextMonth => '下個月';

  @override
  String get archivePickerPrevYear => '上一年';

  @override
  String get archivePickerNextYear => '下一年';

  @override
  String get archivePickerToday => '今天';

  @override
  String get archivePickerThisWeek => '本週';

  @override
  String get archivePickerThisMonth => '本月';

  @override
  String get archivePickerLast7Days => '最近 7 天';

  @override
  String get archivePickerLast30Days => '最近 30 天';

  @override
  String get archivePickerReselect => '重選';

  @override
  String get archivePickerMaxDaysHint => '最多選擇 366 天';

  @override
  String get archivePickerMinDaysHint => '只看一天請用「日」';

  @override
  String archivePickerConfirmDays(int count) {
    return '查看這 $count 天';
  }

  @override
  String archivePickerDaySemantics(String date, String weekday) {
    return '$date $weekday';
  }

  @override
  String archivePickerWeekRangeSemantics(String range) {
    return '選擇 $range 整週';
  }

  @override
  String archivePickerDisabledSemantics(String date) {
    return '$date 不可選擇';
  }

  @override
  String archivePickerSelectedStartSemantics(String date) {
    return '開始日期 $date';
  }

  @override
  String archivePickerSelectedEndSemantics(String date) {
    return '結束日期 $date';
  }

  @override
  String archivePickerInRangeSemantics(String date) {
    return '區間內日期 $date';
  }

  @override
  String archiveComparePrefix(String previous) {
    return '較$previous';
  }

  @override
  String archiveCompareSame(String previous) {
    return '與$previous持平';
  }

  @override
  String get archivePreviousYesterdaySameTime => '昨日同時段';

  @override
  String get archivePreviousDay => '前一日';

  @override
  String get archivePreviousWeekSameTime => '上週同期';

  @override
  String get archivePreviousWeek => '前一週';

  @override
  String get archivePreviousMonthSameTime => '上月同期';

  @override
  String get archivePreviousMonth => '前一月';

  @override
  String archivePreviousDays(int count) {
    return '前 $count 天';
  }

  @override
  String archiveHeroInsight(String label, String window) {
    return '$label最投入，常在 $window 開始專注';
  }

  @override
  String archiveHeroInsightToday(String range, String window) {
    return '今天 $range 最投入，常在 $window 開始專注';
  }

  @override
  String archiveHeroInsightNoWindow(String label) {
    return '$label最投入';
  }

  @override
  String archiveHeroInsightEmptyWindow(String window) {
    return '常在 $window 開始專注';
  }

  @override
  String archiveViewTheseRecords(int count) {
    return '查看這 $count 段記錄';
  }

  @override
  String get archiveHeroZeroDistraction => '零分心場次';

  @override
  String archiveHeroRatio(int clean, int total) {
    return '$clean / $total 段';
  }

  @override
  String archiveTrendMetaPeak(String label, int minutes) {
    return '$label最投入 · $minutes 分鐘';
  }

  @override
  String archiveTrendMetaPeakWeek(String label, int minutes) {
    return '$label是本週峰值 · $minutes 分鐘';
  }

  @override
  String archiveTrendMetaPeakMonth(String label, int minutes) {
    return '$label是本月的峰值 · $minutes 分鐘';
  }

  @override
  String archiveTrendMetaSelected(String label, int minutes, int count) {
    return '$label · $minutes 分鐘 · $count 段專注';
  }

  @override
  String archiveTagFilteredSubtitle(String tag) {
    return '已篩選「$tag」· 再點一次取消';
  }

  @override
  String archiveFilterBanner(String tag) {
    return '只看「$tag」';
  }

  @override
  String archiveHoursEnough(String window) {
    return '常在 $window 開始專注';
  }

  @override
  String get archiveHoursNotEnough => '記錄還不多，先不急著總結節律';

  @override
  String get archiveHeatmapSectionTitle => '長期堅持';

  @override
  String get archiveHeatmapSectionSubtitle => '截至所選週期';

  @override
  String archiveHeatmapSubtitleUntil(String date) {
    return '截至 $date 的近 16 週 · 每格代表一天';
  }

  @override
  String archiveHeatmapFilteredPrefix(String tag) {
    return '僅看「$tag」· ';
  }

  @override
  String get archiveHeatmapDetailNoRecords => '這一天沒有專注記錄';

  @override
  String archiveHeatmapDetail(String date, int minutes, int count) {
    return '$date · $minutes 分鐘 · $count 段專注';
  }

  @override
  String get archiveHeatmapViewDayRecords => '查看記錄';

  @override
  String archiveHeatCellDisabledSemantics(String date) {
    return '$date 不可查看';
  }

  @override
  String get archiveFirstRunValue1 => '看清每段專注花在哪裡';

  @override
  String get archiveFirstRunValue2 => '回看任意一天、一週或一月';

  @override
  String get archiveFirstRunValue3 => '用堅持日曆記錄長期積累';

  @override
  String archiveEmptyRangeTitle(String period) {
    return '$period還沒有專注記錄';
  }

  @override
  String get archiveEmptyCustomTitle => '所選區間還沒有專注記錄';

  @override
  String archiveEmptyFilteredTitle(String tag) {
    return '這個區間沒有「$tag」的記錄';
  }

  @override
  String get archiveViewLatestRecords => '查看最近記錄';

  @override
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  ) {
    return '$date $weekday · $duration · $count 段';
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
  String get storeTitle => '山野商店';

  @override
  String get storeFreeModeTitle => '全部路線免費開放';

  @override
  String get storeFreeModeBody => '目前版本不含內購，全部路線與 Pro 權益免費體驗。';

  @override
  String get storeFreeModeBadge => '免費版';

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
  String get settingsClearAllMessage => '確認清除全部旅程資料？';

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
  String get onboardingCoverTitle => '少一點喧囂，\n多一步山野。';

  @override
  String get onboardingCoverBody => '一本會隨你走路的手記。每一次專注，都是路上的一頁。';

  @override
  String get onboardingCoverFootnote => '無需註冊 · 不蒐集位置';

  @override
  String get onboardingCoverVolume => '第一卷';

  @override
  String get onboardingCoverCta => '翻開第一頁';

  @override
  String get onboardingRouteKicker => '選路';

  @override
  String get onboardingRouteTitle => '先選一條\n真實的路';

  @override
  String get onboardingRouteBody => '武功山、富士山、TMB——路線來自真實軌跡，不是虛擬風景。';

  @override
  String get onboardingRouteChip => '真實軌跡';

  @override
  String get onboardingRouteMistName => '武功山';

  @override
  String get onboardingRouteMistMeta => '龍山村 · 江西';

  @override
  String get onboardingRouteFujiName => '富士山';

  @override
  String get onboardingRouteFujiMeta => '吉田線 · 日本';

  @override
  String get onboardingRouteTmbName => '環白朗峰';

  @override
  String get onboardingRouteTmbMeta => 'TMB · 法國';

  @override
  String get onboardingConvertKicker => '換算';

  @override
  String get onboardingConvertTitle => '一分鐘，\n一百公尺';

  @override
  String get onboardingConvertBody => '專注時，旅者沿著真實路線前進。25 分鐘，就是 2.50 公里。';

  @override
  String get onboardingConvertClockLabel => '專注時長';

  @override
  String get onboardingConvertDistanceLabel => '行進距離';

  @override
  String get onboardingConvertNote => '1 分鐘 = 100 公尺 · 地球轉過 0.25°';

  @override
  String get onboardingGraceKicker => '寬限';

  @override
  String get onboardingGraceTitle => '離開一下\n進度還在';

  @override
  String get onboardingGraceBody => '20 秒內切出不記分心；中途停下也會儲存斷點，下次從原地繼續。';

  @override
  String get onboardingGraceLive => '專注中';

  @override
  String get onboardingGraceRoute => '武功山 · 發雲界';

  @override
  String onboardingGraceAway(int seconds) {
    return '已切出 ${seconds}s';
  }

  @override
  String onboardingGraceProgress(int percent) {
    return '已走 $percent%';
  }

  @override
  String onboardingGraceRemaining(String distance) {
    return '距終點 $distance km';
  }

  @override
  String get onboardingCollectKicker => '收錄';

  @override
  String get onboardingCollectTitle => '走過的路\n會留下來';

  @override
  String get onboardingCollectBody => '照片、奇遇與紀念品，自動收進這一卷手記。';

  @override
  String get onboardingCollectCaption => '日出 · 發雲界';

  @override
  String get onboardingCollectTagPhoto => '照片';

  @override
  String get onboardingCollectTagEncounter => '奇遇';

  @override
  String get onboardingCollectTagKeepsake => '紀念品';

  @override
  String get onboardingCollectStamp => '紀念';

  @override
  String get onboardingPrivacyKicker => '隱私';

  @override
  String get onboardingPrivacyTitle => '只記路程\n不記你的位置';

  @override
  String get onboardingPrivacyBody => '不請求定位、不需要帳號，所有記錄只留在這台裝置上。';

  @override
  String get onboardingPrivacyStart => '起點';

  @override
  String get onboardingPrivacyEnd => '終點';

  @override
  String get onboardingPrivacyPoint1Title => '零位置蒐集';

  @override
  String get onboardingPrivacyPoint1Body => '不請求定位權限，行進只由專注時長驅動';

  @override
  String get onboardingPrivacyPoint2Title => '無需帳號';

  @override
  String get onboardingPrivacyPoint2Body => '打開就能走，沒有註冊和登入';

  @override
  String get onboardingPrivacyPoint3Title => '僅存本機';

  @override
  String get onboardingPrivacyPoint3Body => '記錄留在這台裝置上，不上傳';

  @override
  String get onboardingBeginKicker => '開始';

  @override
  String get onboardingBeginTitle => '第一段旅程\n從這裡開始';

  @override
  String get onboardingBeginBody => '我們已經為你翻開第一頁。只差你走出第一步。';

  @override
  String get onboardingBeginFootnote => '可在「設定 · 重看引導」再次查看';

  @override
  String onboardingBeginEntry(String distance) {
    return '今天，我走了 $distance 公里。';
  }

  @override
  String get onboardingBeginSign => '第一卷 · 第 1 頁';

  @override
  String get onboardingBeginStamp => '第一卷';

  @override
  String get onboardingBeginNotifyTitle => '專注結束時提醒我';

  @override
  String get onboardingBeginNotifyBody => '僅本機提醒，可隨時關閉';

  @override
  String get onboardingBeginCta => '開始第一段旅程';

  @override
  String get onboardingBackSemantics => '返回上一頁';

  @override
  String get onboardingContinue => '繼續';

  @override
  String get onboardingSkipSemantics => '跳過引導';

  @override
  String get onboardingSkip => '跳過';

  @override
  String get onboardingNotifySemantics => '開啟專注結束通知';

  @override
  String get onboardingNotifyDenied => '未取得通知權限，可稍後在系統設定中開啟';

  @override
  String get onboardingInitFailedRetry => '初始化失敗，請重試';

  @override
  String get settingsReplayConfirmTitle => '重看首次引導？';

  @override
  String get settingsReplayConfirmMessage => '將回到引導頁重新走一遍流程，既有資料不受影響。';

  @override
  String onboardingPageSemantics(int page) {
    return '第 $page 頁';
  }

  @override
  String get onboardingPreparing => '正在準備…';

  @override
  String get commonSaveFailed => '儲存失敗，請重試';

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
  String get partyWaitingCodeCopied => '邀請碼已複製';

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
  String posterDateYmd(int year, int month, int day) {
    return '$year年$month月$day日';
  }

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
  String planReminderTitle(String tag) {
    return '🌿 該出發了 · $tag';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '$tag · $minutes 分鐘，點按開始專注。';
  }

  @override
  String focusMomentWhisper(String place) {
    return '在$place停了一會兒 · 拍下一張，記了幾行（結束後可看）';
  }

  @override
  String get galleryPermissionDenied => '未取得相簿儲存權限';

  @override
  String get partyRobotAlan => '阿藍';

  @override
  String get partyRobotXiaoye => '小野';

  @override
  String get partyRobotAche => '阿澈';

  @override
  String get partyWaitingShareReady => '已產生分享連結';

  @override
  String get motionOverlayRouteDetail => '路線詳情';

  @override
  String get motionOverlayDeparture => '出發設定';

  @override
  String get motionOverlayFocusSession => '專注中';

  @override
  String get motionOverlayPartyWaiting => '等待廳';

  @override
  String get motionOverlaySettlement => '專注結算';

  @override
  String get motionOverlayPartySettle => '結伴合影';

  @override
  String get exploreGlobeLightingLabel => '晝夜模式';

  @override
  String get exploreGlobeLightingDay => '日間';

  @override
  String get exploreGlobeLightingFusion => '融合';

  @override
  String get exploreGlobeLightingNight => '夜間';

  @override
  String get exploreGlobeBackToGlobal => '回到全球';

  @override
  String get exploreGlobeLabelAsia => '亞洲';

  @override
  String get exploreGlobeLabelEurope => '歐洲';

  @override
  String get exploreGlobeLabelAfrica => '非洲';

  @override
  String get exploreGlobeLabelNorthAmerica => '北美洲';

  @override
  String get exploreGlobeLabelSouthAmerica => '南美洲';

  @override
  String get exploreGlobeLabelOceania => '大洋洲';

  @override
  String get exploreGlobeLabelAntarctica => '南極洲';

  @override
  String get exploreGlobeLabelPacific => '太平洋';

  @override
  String get exploreGlobeLabelAtlantic => '大西洋';

  @override
  String get exploreGlobeLabelIndian => '印度洋';

  @override
  String get archiveDevMockTitle => '模擬資料';

  @override
  String get archiveDevMockHint => '僅偵錯可見 · 不寫入資料庫';

  @override
  String archiveDevMockActive(int count) {
    return '已填入 $count 筆模擬記錄';
  }

  @override
  String get archiveDevMockFill => '填入模擬資料';

  @override
  String get archiveDevMockClear => '一鍵清除';

  @override
  String get journalPassportCoverTitle => '專注山徑貼紙集';

  @override
  String journalPassportCoverSubtitle(String rank, int claimed, int total) {
    return '$rank · 已點亮 $claimed / $total 枚';
  }

  @override
  String get journalPassportStatsTitle => '山行足跡紀錄';

  @override
  String journalPassportStatsLine(String hours, String km, int journals) {
    return '專注 ${hours}h · 徒步 $km km · 手記 $journals 篇';
  }

  @override
  String journalPassportClaimableReminder(int count) {
    return '有 $count 枚山徑貼紙已達標可揭開';
  }

  @override
  String get journalPassportGoReveal => '去揭開';

  @override
  String journalPassportDirectoryTitle(int total) {
    return '$total 枚貼紙頁碼目錄';
  }

  @override
  String get journalPassportDirectoryHint => '點按列翻至對應內頁';

  @override
  String get journalPassportDirectoryUnlockTag => '· 可解鎖';

  @override
  String get journalPassportFooterMotto => '記錄走過的路，而非考核自己';

  @override
  String get journalPassportCoverLabel => '扉頁';

  @override
  String journalPassportCoverPageCounter(String total, String label) {
    return '01 / $total · $label';
  }

  @override
  String get journalPassportChapter1Code => 'DOMAIN A · 01';

  @override
  String get journalPassportChapter1Short => '專注深度';

  @override
  String get journalPassportChapter1Title => '啟程與心境';

  @override
  String get journalPassportChapter1Note => '專注本身就是旅行，慢慢走也很好。';

  @override
  String get journalPassportChapter2Code => 'DOMAIN A & B';

  @override
  String get journalPassportChapter2Short => '深林初行';

  @override
  String get journalPassportChapter2Title => '深林與步履';

  @override
  String get journalPassportChapter2Note => '穿過林間光影，每一步都算數。';

  @override
  String get journalPassportChapter3Code => 'DOMAIN B · 02';

  @override
  String get journalPassportChapter3Short => '節律晨昏';

  @override
  String get journalPassportChapter3Title => '晨昏與節律';

  @override
  String get journalPassportChapter3Note => '保持鬆弛而持久的節律，不趕時間。';

  @override
  String get journalPassportChapter4Code => 'DOMAIN C · 03';

  @override
  String get journalPassportChapter4Short => '路線探索';

  @override
  String get journalPassportChapter4Title => '山脊與里程';

  @override
  String get journalPassportChapter4Note => '翻過山脊，每一條小徑都有迴響。';

  @override
  String get journalPassportChapter5Code => 'DOMAIN C & D';

  @override
  String get journalPassportChapter5Short => '遠行奇遇';

  @override
  String get journalPassportChapter5Title => '遠方與奇遇';

  @override
  String get journalPassportChapter5Note => '偶遇山間信件，記下不期而遇的驚喜。';

  @override
  String get journalPassportChapter6Code => 'DOMAIN D · 04';

  @override
  String get journalPassportChapter6Short => '收藏手記';

  @override
  String get journalPassportChapter6Title => '行囊與拾光';

  @override
  String get journalPassportChapter6Note => '把走過的山徑與光影，溫柔收進冊頁。';

  @override
  String get journalPassportTapToUnlock => '點按解鎖貼紙';

  @override
  String journalPassportPageCounter(String page, String total) {
    return '$page / $total';
  }

  @override
  String get journalPassportActionCover => '扉頁目錄';

  @override
  String journalPassportActionPending(int count) {
    return '待解鎖 ($count)';
  }

  @override
  String get journalPassportActionStudio => '去創作台';

  @override
  String get journalPassportActionSavePage => '儲存此頁';

  @override
  String get journalPassportActionSaving => '匯出中';

  @override
  String get journalPassportDetailLockedHint => '達成條件後可揭開彩色貼紙';

  @override
  String get journalPassportDetailHint => '滑動貼紙可體驗 3D 視差、閃光與反光';

  @override
  String journalPassportDetailProgress(
    String current,
    int target,
    String unit,
  ) {
    return '目前進度：$current / $target $unit';
  }

  @override
  String journalPassportClaimedOn(String date) {
    return '已收錄 $date';
  }

  @override
  String journalPassportRewardTitle(String label) {
    return '附贈：$label';
  }

  @override
  String get journalPassportClaimReveal => '揭開貼紙並收錄';

  @override
  String get journalPassportGoJournal => '去記錄手帳';

  @override
  String get journalPassportUseReward => '去創作台使用';

  @override
  String get journalPassportExportSticker => '匯出單圖 PNG';

  @override
  String journalPassportStickerExported(String title) {
    return '已匯出透明底貼紙「$title.png」';
  }

  @override
  String get journalPassportCloseDetail => '關閉詳情';

  @override
  String get journalPassportRewardPaper => '畫紙';

  @override
  String get journalPassportRewardSticker => '貼紙';

  @override
  String journalPassportClaimSuccess(String title) {
    return '已揭開並收錄「$title」';
  }

  @override
  String get journalPassportRhythmFirstDay => '首日';

  @override
  String get journalPassportRhythmFirstWeek => '首週';

  @override
  String get journalPassportRhythmFirstMonth => '首月';

  @override
  String get journalPassportRhythmMidTerm => '中期';

  @override
  String get journalPassportRhythmLongTerm => '長線';

  @override
  String get journalPassportUnitSessions => '次專注';

  @override
  String get journalPassportUnitMinutes => '分鐘';

  @override
  String get journalPassportUnitZeroDistractSessions => '次零分心';

  @override
  String get journalPassportUnitDays => '天';

  @override
  String get journalPassportUnitDawnSessions => '次晨行';

  @override
  String get journalPassportUnitNightSessions => '次夜行';

  @override
  String get journalPassportUnitRoutes => '條路線';

  @override
  String get journalPassportUnitKilometers => '公里';

  @override
  String get journalPassportUnitRevisits => '次重訪';

  @override
  String get journalPassportUnitRouteRuns => '次走完';

  @override
  String get journalPassportUnitStrokes => '條筆跡';

  @override
  String get journalPassportUnitExports => '次匯出';

  @override
  String get journalPassportUnitJournalPages => '篇手帳';

  @override
  String get journalPassportUnitPhotos => '張照片';

  @override
  String get journalPassportRewardDaisyLabel => '手繪小雛菊貼紙';

  @override
  String get journalPassportRewardDaisyDesc => '明快暖黃花蕊的小雛菊插畫貼紙，可在創作台使用';

  @override
  String get journalPassportRewardCyanotypeLabel => '星空藍曬畫紙';

  @override
  String get journalPassportRewardCyanotypeDesc => '深普魯士藍顯影星點底紋，配金墨文字';

  @override
  String get journalPassportRewardBoardingPassLabel => '登機牌存根貼紙';

  @override
  String get journalPassportRewardBoardingPassDesc => '經典航班撕角存根，增添旅途敘事感';

  @override
  String get journalPassportRewardParchmentLabel => '羊皮航海圖畫紙';

  @override
  String get journalPassportRewardParchmentDesc => '帶有經緯網格與羊皮肌理的限定底紙';

  @override
  String get journalPassportRewardStarOrbitLabel => '金色星軌徽章貼紙';

  @override
  String get journalPassportRewardStarOrbitDesc => '星環與赤色星點徽章，點亮壓軸手帳';

  @override
  String get journalPassportRewardPostPigeonLabel => '復古郵戳信鴿貼紙';

  @override
  String get journalPassportRewardPostPigeonDesc => '銜著航空信封的森林綠線描郵鴿貼紙';

  @override
  String get journalPassportRewardWaxSealLabel => '火漆蠟封貼紙';

  @override
  String get journalPassportRewardWaxSealDesc => '朱紅復古火漆印章，可貼在手帳邊角';

  @override
  String get journalPassportRewardSakuraLabel => '櫻花粉箋畫紙';

  @override
  String get journalPassportRewardSakuraDesc => '溫柔橫線信箋質感，適合春櫻與輕旅記';

  @override
  String get journalPassportFilterAria => '貼紙狀態篩選';

  @override
  String journalPassportFilterAll(int count) {
    return '全部 $count';
  }

  @override
  String journalPassportFilterClaimable(int count) {
    return '待揭 $count';
  }

  @override
  String journalPassportFilterClaimed(int count) {
    return '已收 $count';
  }

  @override
  String journalPassportFilterLocked(int count) {
    return '未解 $count';
  }

  @override
  String get journalPassportEmptyFilter => '目前分類暫無貼紙';

  @override
  String get journalPassportShowAll => '顯示全部';

  @override
  String get journalPassportTapToReveal => '點擊揭開';

  @override
  String get journalPassportCollected => '已收錄';

  @override
  String journalPassportStatsCompact(String hours, String km, int journals) {
    return '${hours}h · ${km}km · $journals篇';
  }

  @override
  String get journalPassportPreviousPage => '上一頁';

  @override
  String get journalPassportNextPage => '下一頁';

  @override
  String mapPinCount(int count) {
    return '$count 條';
  }

  @override
  String mapPinDistance(String km) {
    return '$km km';
  }

  @override
  String mapPinSemantics(String name, int count) {
    return '查看 $name 的 $count 條徒步路線';
  }

  @override
  String get mapAttributionLabel => '地圖資料來源';

  @override
  String get roamEntryTitle => '漫遊模式';

  @override
  String get roamPlacesSection => '漫遊地點';

  @override
  String roamPlaceCount(int count) {
    return '$count 個地點';
  }

  @override
  String get roamStart => '開始漫遊';

  @override
  String roamDurationMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get roamNoDestinationHint => '無目的地 · 沿真實街道漫遊';

  @override
  String roamPlaceBestTime(String time) {
    return '最佳時段：$time';
  }

  @override
  String roamPlaceDurationRange(int min, int max) {
    return '預計 $min–$max 分鐘';
  }

  @override
  String roamTargetDistance(String km) {
    return '目標里程約 $km km';
  }

  @override
  String get roamTimerHintCountdown => '設定 5–90 分鐘，到點結束';

  @override
  String get roamTimerHintCountup => '正計時，上限 90 分鐘';

  @override
  String get roamTimerHintPomodoro => '專注 10–60 分鐘，按番茄節奏休息';

  @override
  String get roamCountupCap => '正計時 · 上限 90 分鐘';

  @override
  String get roamDepartureTitle => '漫遊出發設定';

  @override
  String get roamPlaceSheetClose => '關閉地點卡';

  @override
  String get roamPlaceDurationLabel => '漫遊時長';

  @override
  String get roamPlaceTagsLabel => '標籤';

  @override
  String roamPlaceCardSemantics(String name, String region) {
    return '漫遊地點 $name，$region';
  }

  @override
  String get roamReady => '準備漫遊';

  @override
  String get roamFocusTitle => '漫遊中';

  @override
  String get roamSessionPlaceholderTitle => '漫遊會話已就緒';

  @override
  String get roamSessionPlaceholderBody => '漫遊專注頁將在下一批次接入；路線與路過點已生成。';

  @override
  String get roamSessionClose => '關閉漫遊會話';

  @override
  String roamSessionEncounters(int count) {
    return '沿途路過 $count 處';
  }

  @override
  String get roamGraphLoadFailed => '漫遊資料載入失敗';

  @override
  String get roamRouteMissing => '找不到漫遊地點';

  @override
  String get roamPoiCategoryCafe => '咖啡';

  @override
  String get roamPoiCategoryBakery => '麵包';

  @override
  String get roamPoiCategoryBookshop => '書店';

  @override
  String get roamPoiCategorySight => '風景';

  @override
  String get roamPoiCategoryHeritage => '老建築';

  @override
  String get roamPoiCategoryMuseum => '博物館';

  @override
  String get roamPoiCategoryPark => '公園';

  @override
  String get roamPoiCategoryFood => '小館子';

  @override
  String get roamPoiCategoryBar => '小酒館';

  @override
  String get roamPoiCategorySweets => '甜品';

  @override
  String get roamPoiCategoryShop => '小店';

  @override
  String get roamPoiCategoryCulture => '劇場';

  @override
  String get roamPlaceParisName => '巴黎';

  @override
  String get roamPlaceParisEnglishName => 'Paris';

  @override
  String get roamPlaceParisRegion => '瑪黑區 · 塞納河左岸';

  @override
  String get roamPlaceParisBlurb => '沿著瑪黑區的小巷和塞納河岸慢慢走，咖啡店、舊書店和橋上的風會自己出現。';

  @override
  String get roamPlaceParisTags => '咖啡 · 書店 · 河岸';

  @override
  String get roamPlaceParisBestTime => '清晨或傍晚';

  @override
  String get roamPlaceKyotoName => '京都';

  @override
  String get roamPlaceKyotoEnglishName => 'Kyoto';

  @override
  String get roamPlaceKyotoRegion => '祇園 · 東山';

  @override
  String get roamPlaceKyotoBlurb => '從祇園的石板路拐進東山的巷子，茶屋、寺院和舊書店藏在每一個轉角。';

  @override
  String get roamPlaceKyotoTags => '古街 · 茶屋 · 寺院';

  @override
  String get roamPlaceKyotoBestTime => '清晨或黃昏';

  @override
  String get roamPlaceGulangyuName => '鼓浪嶼';

  @override
  String get roamPlaceGulangyuEnglishName => 'Gulangyu';

  @override
  String get roamPlaceGulangyuRegion => '廈門 · 鼓浪嶼';

  @override
  String get roamPlaceGulangyuBlurb => '沒有汽車的島上，沿著老別墅和海邊的小路走，書店、咖啡館和琴聲會陪你一段。';

  @override
  String get roamPlaceGulangyuTags => '海島 · 老別墅 · 咖啡館';

  @override
  String get roamPlaceGulangyuBestTime => '上午或傍晚';

  @override
  String roamWalkedKm(String distance) {
    return '已漫遊 $distance';
  }

  @override
  String get roamPaused => '已暫停漫遊';

  @override
  String get roamPausedHint => '計時與腳步已停住，點擊繼續按鈕接著走';

  @override
  String get roamEndConfirmTitle => '結束這次漫遊？';

  @override
  String roamEndConfirmMessage(int minutes, String distance) {
    return '已漫遊 $minutes 分鐘 · $distance，結束後會記錄這次漫遊。';
  }

  @override
  String get roamContinue => '繼續漫遊';

  @override
  String get roamEndConfirm => '結束漫遊';

  @override
  String roamTargetReached(int minutes) {
    return '已漫遊 $minutes 分鐘';
  }

  @override
  String get roamTargetPrompt => '時間到了，想繼續走一會兒，還是現在就結束？';

  @override
  String get roamWeatherFallback => '街角的風正好';

  @override
  String get roamSettleTitle => '漫遊結束';

  @override
  String roamSettleSubtitle(String place) {
    return '$place · 漫無目的地走了一會兒';
  }

  @override
  String roamSettleDuration(int minutes) {
    return '專注 $minutes 分鐘';
  }

  @override
  String roamSettleEncounters(int count) {
    return '路過 $count 處';
  }

  @override
  String get roamSettleBackHome => '返回首頁';

  @override
  String encounterToastTitle(String name) {
    return '路過 · $name';
  }

  @override
  String encounterToastSubtitle(String line) {
    return '$line';
  }

  @override
  String get roamShortCafe => '咖啡香飄了出來';

  @override
  String get roamShortBakery => '剛出爐的麵包香';

  @override
  String get roamShortBookshop => '櫥窗裡擺著舊書';

  @override
  String get roamShortSight => '這裡的風景值得停一停';

  @override
  String get roamShortHeritage => '老建築在街角靜靜站著';

  @override
  String get roamShortMuseum => '博物館的門廊很安靜';

  @override
  String get roamShortPark => '樹影裡透下一點光';

  @override
  String get roamShortFood => '小館子裡飄出飯菜香';

  @override
  String get roamShortBar => '小酒館的燈亮著';

  @override
  String get roamShortSweets => '櫥窗裡的甜點很誘人';

  @override
  String get roamShortShop => '小店門口擺著些小物';

  @override
  String get roamShortCulture => '劇場門口貼著海報';

  @override
  String roamJournalTitle(String place) {
    return '$place · 漫無目的地走了一會兒';
  }

  @override
  String roamJournalOpening(String timeOfDay, String place) {
    return '沒有目的地，也沒有要趕的路。$timeOfDay從$place出發，沿著小巷慢慢走。';
  }

  @override
  String roamJournalClosing1(String place) {
    return '原來不趕路的時候，$place會把細節還給你。';
  }

  @override
  String roamJournalClosing2(String timeOfDay) {
    return '走著走著，$timeOfDay的風就慢了下來。';
  }

  @override
  String roamJournalClosing3(String weather) {
    return '下次還想在$weather裡這樣走一段。';
  }

  @override
  String get roamJournalClosing4 => '不趕路的時候，連轉角都變得溫柔。';

  @override
  String get roamJournalNoEncounters => '這次沒有特別記下什麼，只是慢慢走了一段。';

  @override
  String get roamJournalHighlightsTitle => '沿途路過';

  @override
  String roamJournalRouteDistance(String km) {
    return '已漫遊 $km 公里';
  }

  @override
  String roamJournalTotalDistance(String km, int count) {
    return '已漫遊 $km 公里 · 路過 $count 處';
  }

  @override
  String roamJournalTicketTitle(String region) {
    return '$region · 漫遊';
  }

  @override
  String get roamJournalTimeMorning => '清晨';

  @override
  String get roamJournalTimeAfternoon => '午後';

  @override
  String get roamJournalTimeEvening => '傍晚';

  @override
  String get roamJournalTimeNight => '夜裡';

  @override
  String get roamJournalWeatherDefault => '微風';

  @override
  String roamJournalEncounterCafe(String name) {
    return '路過「$name」，咖啡香從門縫裡飄出來，忍不住停下喝了一杯。|路過「$name」，推門進去點了杯熱咖啡，坐在窗邊發了會兒呆。|路過「$name」，咖啡豆的香氣一路跟著我走了好遠。';
  }

  @override
  String roamJournalEncounterBakery(String name) {
    return '路過「$name」，剛出爐的麵包香讓人挪不動腳。|路過「$name」，買了一隻可頌，邊走邊吃。|路過「$name」，櫥窗裡的麵包還冒著熱氣。';
  }

  @override
  String roamJournalEncounterBookshop(String name) {
    return '路過「$name」，在門口翻了幾頁書，記下了下次要來的書名。|路過「$name」，舊書頁的味道讓人放慢了腳步。|路過「$name」，忍不住進去逛了一圈，出來時天光都軟了。';
  }

  @override
  String roamJournalEncounterSight(String name) {
    return '路過「$name」，站了一會兒，把眼前的風景記在心裡。|路過「$name」，風把衣角吹起來，忍不住多看了兩眼。|路過「$name」，光線正好，連呼吸都慢了下來。';
  }

  @override
  String roamJournalEncounterHeritage(String name) {
    return '路過「$name」，抬頭看了看老建築的窗簷。|路過「$name」，牆上的光影讓人停了停。|路過「$name」，想像著這裡曾經的樣子。';
  }

  @override
  String roamJournalEncounterMuseum(String name) {
    return '路過「$name」，在門口看了看展訊，記下了下次要來的展覽。|路過「$name」，石階和門廊都透著安靜。|路過「$name」，在台階上坐了一會兒。';
  }

  @override
  String roamJournalEncounterPark(String name) {
    return '路過「$name」，樹影落在小路上，走得很輕。|路過「$name」，在長椅上歇了歇腳。|路過「$name」，風裡帶著草木的味道。';
  }

  @override
  String roamJournalEncounterFood(String name) {
    return '路過「$name」，飯菜的香氣從窗口飄出來。|路過「$name」，門口的小黑板寫著今日菜單。|路過「$name」，忍不住放慢了腳步。';
  }

  @override
  String roamJournalEncounterBar(String name) {
    return '路過「$name」，門口的燈已經亮起來了。|路過「$name」，聽見裡面傳來輕輕的笑聲。|路過「$name」，記下了下次想來的時間。';
  }

  @override
  String roamJournalEncounterSweets(String name) {
    return '路過「$name」，櫥窗裡的甜點讓人停下腳步。|路過「$name」，買了一小塊蛋糕，甜味留在舌尖。|路過「$name」，空氣裡都是奶油香。';
  }

  @override
  String roamJournalEncounterShop(String name) {
    return '路過「$name」，櫥窗裡的小物件讓人看了好一會兒。|路過「$name」，推門進去逛了逛。|路過「$name」，門口的風鈴響了一聲。';
  }

  @override
  String roamJournalEncounterCulture(String name) {
    return '路過「$name」，門口的看板寫著今晚的演出。|路過「$name」，想像著幕布拉開的樣子。|路過「$name」，在台階上站了一會兒。';
  }

  @override
  String roamSettlementTitle(String place) {
    return '$place · 漫遊結算';
  }

  @override
  String get roamSettlementSubtitle => '漫遊結算';

  @override
  String get roamSettlementEncounters => '沿途路過';

  @override
  String roamSettlementEncounterCount(int count) {
    return '路過 $count 處';
  }

  @override
  String get roamSettlementAgain => '再漫遊一次';

  @override
  String get roamSettlementViewJournal => '查看手帳';

  @override
  String get roamSettlementBackHome => '返回首頁';

  @override
  String get roamSettlementWalked => '已漫遊里程';

  @override
  String get roamSettlementFocus => '專注時長';

  @override
  String get roamSettlementNoEncounters => '這次沒有特別記下什麼，只是慢慢走了一段。';

  @override
  String get roamSettlementJournalPreviewTitle => '漫遊手記';

  @override
  String roamSettlementShareText(String place, int count) {
    return '我在$place漫無目的地走了一會兒，路過 $count 處風景。';
  }

  @override
  String roamSettlementPosterTitle(String place) {
    return '在 $place 漫遊';
  }

  @override
  String get roamSettlementPosterMeta => '無目的地 · 沿真實街道漫遊';

  @override
  String roamSettlementPosterWalked(String km) {
    return '已漫遊 $km km';
  }

  @override
  String roamSettlementPosterEncounters(int count) {
    return '路過 $count 處';
  }

  @override
  String roamSettlementPosterFocus(int minutes) {
    return '專注 $minutes 分鐘';
  }

  @override
  String get journeyWhisperTitle => '此刻在路上';

  @override
  String get journeyWhisperSummaryTitle => '這一路';

  @override
  String get journeyWhisperSummaryEmpty => '這一路還沒有留下感受。';

  @override
  String get exploreWorldNowTitle => '遠方此刻';

  @override
  String get exploreWorldNowExpand => '展開';

  @override
  String get exploreWorldNowCollapse => '收起';

  @override
  String get exploreWorldNowEmpty => '世界正在安靜地運轉。';

  @override
  String get worldNowSeasonTag => '時令';

  @override
  String get worldNowLocalTime => '當地時間';

  @override
  String get worldNowSourcePrefix => '口徑：';

  @override
  String get postcardEntry => '世界明信片';

  @override
  String get postcardBackTitle => '寫給抵達時的自己';

  @override
  String get postcardBackHint => '選一句想說的話，也可以自己寫。';

  @override
  String get postcardBackPlaceholder => '寫一句給此刻的自己…';

  @override
  String get postcardBackEmpty => '不寫也 OK';

  @override
  String get postcardBackShuffle => '換一批';

  @override
  String get postcardSave => '儲存明信片';

  @override
  String get postcardShare => '分享';

  @override
  String get postcardClose => '關閉';

  @override
  String get postcardNotYet => '這條路線的世界明信片會在下一次抵達時出現。';

  @override
  String get postcardAlready => '這次沒有新的世界明信片，繼續走，下一張正在路上。';

  @override
  String get postcardSeasonNote => '時令 · 非即時';

  @override
  String get postcardStampValue => '0.25°';

  @override
  String get postcardStampAlt => '1 MIN = 100 M';

  @override
  String get postcardBackLabel => '背面寄語';

  @override
  String get postcardWorldNowLabel => '世界此刻';

  @override
  String get postcardSwitchToShare => '分享卡';

  @override
  String get postcardSwitchToWorld => '世界明信片';

  @override
  String get aspirationsTitle => '心願';

  @override
  String get aspirationsSubtitle => '想去的地方 · 想做的事';

  @override
  String get aspirationsAdd => '新增心願';

  @override
  String get aspirationsEmpty => '還沒有心願。寫下一個想去的地方，或一件想做成的事。';

  @override
  String get aspirationKindPlace => '想去的地方';

  @override
  String get aspirationKindEvent => '想做的事';

  @override
  String get aspirationPlaceLabel => '地點';

  @override
  String get aspirationPlaceCustom => '自訂名稱';

  @override
  String get aspirationPlaceCustomHint => '例如：外婆家的老槐樹';

  @override
  String get aspirationEventTitleLabel => '想做成什麼';

  @override
  String get aspirationEventTitleHint => '例如：跑完一次半馬';

  @override
  String get aspirationTargetDateLabel => '目標日期（可選）';

  @override
  String get aspirationTargetDateHint => 'YYYY-MM-DD';

  @override
  String get aspirationTargetKmLabel => '目標里程 km（可選）';

  @override
  String get aspirationTargetFocusLabel => '目標專注分鐘（可選）';

  @override
  String get aspirationNoteLabel => '備註（可選）';

  @override
  String get aspirationNoteHint => '為什麼想去 / 想做成';

  @override
  String get aspirationSave => '儲存心願';

  @override
  String get aspirationEdit => '編輯';

  @override
  String get aspirationDelete => '刪除';

  @override
  String get aspirationDeleteTitle => '刪除這個心願？';

  @override
  String get aspirationDeleteMessage => '刪除後，為它記錄的未來信也會一起刪除。';

  @override
  String get aspirationMarkAchieved => '做到了';

  @override
  String get aspirationMarkArrived => '已抵達';

  @override
  String aspirationAchievedPlace(String date) {
    return '已抵達 · $date';
  }

  @override
  String aspirationAchievedEvent(String date) {
    return '已做到 · $date';
  }

  @override
  String aspirationDaysPlace(int days, String km) {
    return '距離去見你還有 $days 天 · 已為它走了 $km km';
  }

  @override
  String aspirationDaysEvent(String title, int days, String hours) {
    return '距離 $title 還有 $days 天 · 已為它專注了 $hours';
  }

  @override
  String aspirationNoDateKm(String km) {
    return '已為它走了 $km km';
  }

  @override
  String aspirationNoDateFocus(String hours) {
    return '已為它專注了 $hours';
  }

  @override
  String aspirationDaysOnly(int days) {
    return '還有 $days 天';
  }

  @override
  String get aspirationHomeTitle => '心願';

  @override
  String get aspirationHomeEmpty => '寫下一個想去的地方，或一件想做成的事';

  @override
  String get aspirationHomeOpen => '查看心願';

  @override
  String get aspirationFutureLetterLabel => '寫給做到那天的自己（可選）';

  @override
  String get aspirationFutureLetterHint => '做到那天，想對現在的自己說什麼？';

  @override
  String get aspirationFutureLetterSealed => '這封信已封存，做到那天才會打開。';

  @override
  String get aspirationFutureLetterEcho => '這是你當時寫下的';

  @override
  String get aspirationFutureLetterOpen => '打開這封信';

  @override
  String get aspirationFutureLetterDelete => '刪除這封信';

  @override
  String get aspirationFutureLetterDeleteTitle => '刪除這封信？';

  @override
  String get aspirationFutureLetterDeleteMessage => '刪除後無法復原。';

  @override
  String get aspirationFutureLetterSaved => '信已封存，等做到那天再打開。';

  @override
  String get aspirationSaved => '心願已儲存';

  @override
  String get aspirationAchievedToast => '又做到了一件想做的事';

  @override
  String get aspirationArrivedToast => '抵達了想去的地方';

  @override
  String get futureLettersTitle => '寫給未來的自己';

  @override
  String get futureLettersEmpty => '還沒有寫給未來的信。';

  @override
  String futureLetterLockedUntil(String date) {
    return '$date 解鎖';
  }

  @override
  String get futureLetterLocked => '還沒到打開的時候';

  @override
  String get futureLetterOpen => '打開';

  @override
  String get futureLetterOpened => '已讀';

  @override
  String get futureLetterWriteTitle => '寫給做到那天的自己';

  @override
  String get futureLetterWriteHint => '做到那天，想對現在的自己說什麼？';

  @override
  String get futureLetterWriteSave => '封存這封信';

  @override
  String get futureLetterWriteSaved => '信已封存';

  @override
  String get futureLetterWriteEntry => '寫一句話給做到那天的自己';

  @override
  String get futureLetterWriteEntrySubtitle => '封存後不可修改，做到那天再打開';

  @override
  String get futureLetterWriteAction => '寫一封';

  @override
  String get futureLetterRouteLinked => '寫給這條路線完成時的自己';

  @override
  String get futureLetterDelete => '刪除';

  @override
  String get futureLetterDeleteTitle => '刪除這封信？';

  @override
  String get futureLetterDeleteMessage => '刪除後無法復原。';

  @override
  String get futureLetterDeliverAtLabel => '解鎖日期（可選）';

  @override
  String get futureLetterDeliverAtHint => 'YYYY-MM-DD';

  @override
  String get futureLetterBodyLabel => '信的內容';

  @override
  String get futureLetterBodyHint => '寫給做到那天的自己…';

  @override
  String get futureLetterBodyRequired => '寫點什麼再封存吧';

  @override
  String get futureLetterTooLong => '最多 200 字';

  @override
  String get futureLetterOpenedToast => '這是你當時寫下的';

  @override
  String get worldMailboxTitle => '世界信箱';

  @override
  String worldMailboxSubtitle(int count) {
    return '$count 張明信片';
  }

  @override
  String get worldMailboxEmpty => '還沒有收到世界明信片。完成一條路線，第一張就會寄到。';

  @override
  String get worldMailboxFirstBadge => '首次收到';

  @override
  String get worldMailboxFilterAll => '全部';

  @override
  String get worldMailboxFilterPlace => '地點';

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
  String get worldMailboxLandscape => '橫版 3:2';

  @override
  String get worldMailboxPortrait => '直版 3:4';

  @override
  String get worldMailboxDelete => '刪除明信片';

  @override
  String get worldMailboxDeleteTitle => '刪除這張明信片？';

  @override
  String get worldMailboxDeleteMessage => '刪除後無法復原。';

  @override
  String get worldMailboxSaved => '明信片已儲存';

  @override
  String get worldMailboxNoteSaved => '寄語已儲存';

  @override
  String get worldMailboxBack => '返回世界信箱';

  @override
  String get worldMailboxDetailTitle => '世界明信片';

  @override
  String worldMailboxShareText(String place) {
    return '我在 FocusTrail 收到一張來自$place的世界明信片。';
  }

  @override
  String get worldMailboxAchievementFirst => '收到第一張世界明信片';

  @override
  String get worldMailboxAchievementSeasons => '集齊四季';

  @override
  String worldMailboxAchievementSeasonsProgress(int count) {
    return '已收集 $count/4 個季節';
  }

  @override
  String get worldMailboxEntry => '世界信箱';

  @override
  String get settlementJourneyWhispersTitle => '這一路';

  @override
  String get settlementJourneyWhispersEmpty => '這一路還沒有留下感受。';

  @override
  String get settlementFutureLetterTitle => '寫給做到那天的自己';

  @override
  String get settlementFutureLetterEcho => '這是你當時寫下的';

  @override
  String get worldNowMonthlyTitle => '世界時令誌';

  @override
  String worldNowMonthlySubtitle(int month) {
    return '$month 月 · 時令';
  }

  @override
  String get worldNowMonthlyEmpty => '這個月世界很安靜。';

  @override
  String get journeyReportWorldEchoTitle => '這段時間世界發生了什麼';

  @override
  String get journeyReportWorldEchoEmpty => '這段時間世界很安靜。';

  @override
  String get postcardPickWhisper => '選一條路途感受';

  @override
  String get postcardWhisperNone => '不選';

  @override
  String get onboardingThreePanelDesk => '書桌';

  @override
  String get onboardingThreePanelWindow => '窗外';

  @override
  String get onboardingThreePanelEarth => '地球';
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
  String get tabJournal => '⟦旅记·⟧';

  @override
  String get journalHubTitle => '⟦拾光旅记·⟧';

  @override
  String journalSectionPages(int count) {
    return '⟦手账本 ($count)·····⟧';
  }

  @override
  String get journalSectionAchievements => '⟦成就·⟧';

  @override
  String get journalCreate => '⟦创作·⟧';

  @override
  String get journalContinueDraft => '⟦继续草稿·⟧';

  @override
  String get journalNewPage => '⟦新建一页·⟧';

  @override
  String get journalEditPage => '⟦编辑此页·⟧';

  @override
  String get journalDeletePage => '⟦删除当前页··⟧';

  @override
  String get journalDeletePageTitle => '⟦删除这页手账？··⟧';

  @override
  String get journalDeletePageMessage => '⟦删除后无法恢复，已获得的成就与创作累计会保留。········⟧';

  @override
  String get journalSaving => '⟦保存中·⟧';

  @override
  String get journalSave => '⟦保存·⟧';

  @override
  String get journalSaved => '⟦已收录至总手账本···⟧';

  @override
  String get journalSaveFailed => '⟦保存失败，请重试···⟧';

  @override
  String get journalDraftSaveFailed => '⟦草稿保存失败，请检查存储空间·····⟧';

  @override
  String get journalDiscardTitle => '⟦放弃未保存的修改？···⟧';

  @override
  String get journalDiscardMessage =>
      '⟦离开前可以先保存到总手账本；放弃后仍保留自动草稿直到下次保存。···········⟧';

  @override
  String get journalDiscard => '⟦放弃修改·⟧';

  @override
  String get journalContinueEditing => '⟦继续编辑·⟧';

  @override
  String get journalUndo => '⟦撤销·⟧';

  @override
  String get journalRedo => '⟦重做·⟧';

  @override
  String get journalNoPages => '⟦还没有已保存的手账页····⟧';

  @override
  String journalPageCounter(int current, int total) {
    return '⟦$current / $total·······⟧';
  }

  @override
  String get journalPreviousPage => '⟦上一页·⟧';

  @override
  String get journalNextPage => '⟦下一页·⟧';

  @override
  String get journalToolTrip => '⟦旅途·⟧';

  @override
  String get journalToolTemplate => '⟦换版·⟧';

  @override
  String get journalToolSticker => '⟦图贴·⟧';

  @override
  String get journalToolFrame => '⟦相框·⟧';

  @override
  String get journalToolBrush => '⟦画笔·⟧';

  @override
  String get journalToolStyle => '⟦样式·⟧';

  @override
  String get journalSelectRoute => '⟦选择旅途·⟧';

  @override
  String get journalRoutePending => '⟦待出发·⟧';

  @override
  String get journalRemix => '⟦随机整理·⟧';

  @override
  String get journalSameLayoutCycle => '⟦同版换风·⟧';

  @override
  String journalStyleVariantCount(int current) {
    return '⟦样式 $current/3·····⟧';
  }

  @override
  String get journalGenreMapGuide => '⟦导览地图·⟧';

  @override
  String get journalGenreEditorial => '⟦杂志极简·⟧';

  @override
  String get journalGenreFilm => '⟦胶片复古·⟧';

  @override
  String get journalGenreScrapbook => '⟦手账拼贴·⟧';

  @override
  String journalPhotoCountUnit(int count) {
    return '⟦$count图···⟧';
  }

  @override
  String get journalHasMapBadge => '⟦地图·⟧';

  @override
  String get journalPaper => '⟦纸张·⟧';

  @override
  String get journalFrame => '⟦相框·⟧';

  @override
  String get journalRotateLeft => '⟦向左旋转·⟧';

  @override
  String get journalRotateRight => '⟦向右旋转·⟧';

  @override
  String get journalLayerUp => '⟦图层上移·⟧';

  @override
  String get journalLayerDown => '⟦图层下移·⟧';

  @override
  String get journalDeleteElement => '⟦删除元素·⟧';

  @override
  String get journalEditText => '⟦编辑文字·⟧';

  @override
  String get journalTextTitle => '⟦标题·⟧';

  @override
  String get journalTextSubtitle => '⟦副标题·⟧';

  @override
  String get journalTextBody => '⟦正文·⟧';

  @override
  String get journalTextCaption => '⟦文字内容·⟧';

  @override
  String get journalTextMeta => '⟦小字 / 时间地点···⟧';

  @override
  String get journalHeading => '⟦标题·⟧';

  @override
  String get journalOk => '⟦完成·⟧';

  @override
  String get journalBrushPen => '⟦普通笔·⟧';

  @override
  String get journalBrushHighlighter => '⟦荧光笔·⟧';

  @override
  String get journalBrushUndo => '⟦撤销上一笔··⟧';

  @override
  String get journalBrushClear => '⟦清空笔迹·⟧';

  @override
  String get journalPhotos => '⟦路线图片·⟧';

  @override
  String get journalRouteImageHint => '⟦以下为路线资料图片，不是本次实拍······⟧';

  @override
  String get journalReplacePhoto => '⟦替换照片·⟧';

  @override
  String get journalAddPhoto => '⟦添加照片·⟧';

  @override
  String get journalLockedReward => '⟦领取对应成就后解锁···⟧';

  @override
  String journalLockedRewardCondition(String title, String condition) {
    return '⟦「$title」领取后解锁：$condition·········⟧';
  }

  @override
  String get journalLoadingRoutes => '⟦正在加载路线…··⟧';

  @override
  String get journalLoadFailed => '⟦旅记加载失败··⟧';

  @override
  String journalCorruptedPages(int count) {
    return '⟦有 $count 页数据损坏，已暂时跳过·······⟧';
  }

  @override
  String get journalAchDomainFocus => '⟦专注深度与时长··⟧';

  @override
  String get journalAchDomainRhythm => '⟦节律与连续··⟧';

  @override
  String get journalAchDomainRoute => '⟦路线与探索··⟧';

  @override
  String get journalAchDomainCollection => '⟦收藏与手记··⟧';

  @override
  String get journalAchClaim => '⟦领取·⟧';

  @override
  String get journalAchClaimed => '⟦已收录·⟧';

  @override
  String get journalAchGoUse => '⟦去使用·⟧';

  @override
  String journalAchProgress(String current, int target) {
    return '⟦$current / $target·······⟧';
  }

  @override
  String get journalTravelerRankTrail01 => '⟦初踏山路旅人··⟧';

  @override
  String get journalTravelerRankVoyager06 => '⟦山径拾光旅人··⟧';

  @override
  String get journalTravelerRankRanger12 => '⟦深林漫游行者··⟧';

  @override
  String get journalTravelerRankSummit24 => '⟦山海归途旅者··⟧';

  @override
  String get journalAchFirstStepTitle => '⟦踏上山路·⟧';

  @override
  String get journalAchFirstStepDesc => '⟦完成首次专注，开启属于你的山径之旅······⟧';

  @override
  String get journalAchTenHoursTitle => '⟦十小时长路··⟧';

  @override
  String get journalAchTenHoursDesc => '⟦累计有效专注时长达到 600 分钟······⟧';

  @override
  String get journalAchZeroDistractTitle => '⟦止水心境·⟧';

  @override
  String get journalAchZeroDistractDesc => '⟦完成 5 次全程零分心专注·····⟧';

  @override
  String get journalAchFiftyMinutesTitle => '⟦一气呵成·⟧';

  @override
  String get journalAchFiftyMinutesDesc => '⟦单次有效专注达到 50 分钟·····⟧';

  @override
  String get journalAchNinetyZenTitle => '⟦深林独行·⟧';

  @override
  String get journalAchNinetyZenDesc => '⟦同一次专注 ≥90 分钟且保持零分心······⟧';

  @override
  String get journalAchDayFourHoursTitle => '⟦山中一日·⟧';

  @override
  String get journalAchDayFourHoursDesc => '⟦单日累计有效专注达到 240 分钟······⟧';

  @override
  String get journalAchFiftySessionsTitle => '⟦步履不停·⟧';

  @override
  String get journalAchFiftySessionsDesc => '⟦累计完成 50 次专注行程·····⟧';

  @override
  String get journalAchThreeDayStreakTitle => '⟦三日不息·⟧';

  @override
  String get journalAchThreeDayStreakDesc => '⟦历史最长连续 3 个自然日有专注记录······⟧';

  @override
  String get journalAchSevenDayStreakTitle => '⟦七日山行·⟧';

  @override
  String get journalAchSevenDayStreakDesc => '⟦历史最长连续 7 个自然日有专注记录······⟧';

  @override
  String get journalAchFiveDaysWeekTitle => '⟦一周五程·⟧';

  @override
  String get journalAchFiveDaysWeekDesc => '⟦任意连续 7 个自然日内有 5 天专注·······⟧';

  @override
  String get journalAchDawnFocusTitle => '⟦晨光启程·⟧';

  @override
  String get journalAchDawnFocusDesc => '⟦在清晨 05:00–08:00 完成一次专注········⟧';

  @override
  String get journalAchNightFocusTitle => '⟦星夜归途·⟧';

  @override
  String get journalAchNightFocusDesc => '⟦在夜晚 22:00–02:00 完成一次专注········⟧';

  @override
  String get journalAchFirstFinishTitle => '⟦初次抵达·⟧';

  @override
  String get journalAchFirstFinishDesc => '⟦走完第 1 条真实徒步路线·····⟧';

  @override
  String get journalAchThreePeaksTitle => '⟦山脊漫游者··⟧';

  @override
  String get journalAchThreePeaksDesc => '⟦走完 3 条不同路线，或为 3 条路线保存手账········⟧';

  @override
  String get journalAchHundredKmTitle => '⟦百公里丈量··⟧';

  @override
  String get journalAchHundredKmDesc => '⟦累计徒步里程达到 100 公里·····⟧';

  @override
  String get journalAchRouteRevisitTitle => '⟦故道重逢·⟧';

  @override
  String get journalAchRouteRevisitDesc => '⟦同一条路线累计走完 5 次·····⟧';

  @override
  String get journalAchRouteSingleRunTitle => '⟦一气走完·⟧';

  @override
  String get journalAchRouteSingleRunDesc => '⟦单场专注换算里程达到该路线全程·····⟧';

  @override
  String get journalAchFiveRoutesTitle => '⟦五径通幽·⟧';

  @override
  String get journalAchFiveRoutesDesc => '⟦走完 5 条不同的徒步路线·····⟧';

  @override
  String get journalAchThousandKmTitle => '⟦千里之行·⟧';

  @override
  String get journalAchThousandKmDesc => '⟦累计徒步里程达到 1000 公里······⟧';

  @override
  String get journalAchTenStrokesTitle => '⟦落笔成痕·⟧';

  @override
  String get journalAchTenStrokesDesc => '⟦在创作台累计留下 10 条画笔笔迹······⟧';

  @override
  String get journalAchThreeExportsTitle => '⟦寄出山页·⟧';

  @override
  String get journalAchThreeExportsDesc => '⟦成功导出 3 次手账图片····⟧';

  @override
  String get journalAchFirstJournalTitle => '⟦提笔时刻·⟧';

  @override
  String get journalAchFirstJournalDesc => '⟦保存第 1 篇手账至总手账本·····⟧';

  @override
  String get journalAchTenJournalsTitle => '⟦山中日记·⟧';

  @override
  String get journalAchTenJournalsDesc => '⟦累计保存 10 篇手账····⟧';

  @override
  String get journalAchTenPhotosTitle => '⟦光影拾遗·⟧';

  @override
  String get journalAchTenPhotosDesc => '⟦当前手账页中累计收录 10 张照片······⟧';

  @override
  String get journalExportBook => '⟦导出整本长图··⟧';

  @override
  String get journalExportSuccess => '⟦手账图片已保存··⟧';

  @override
  String get journalExportFailed => '⟦导出失败，请重试···⟧';

  @override
  String get journalExporting => '⟦正在导出…··⟧';

  @override
  String get journalBookExportTitle => '⟦拾光旅行总手账本···⟧';

  @override
  String journalBookExportSubtitle(int count) {
    return '⟦共 $count 篇旅途记录·····⟧';
  }

  @override
  String get journalGenHighlightsTitle => '⟦看点·⟧';

  @override
  String get journalGenHike => '⟦徒步·⟧';

  @override
  String get journalGenSlowNote => '⟦注意补给，慢慢走~···⟧';

  @override
  String journalGenWeatherSlowNote(String weather) {
    return '⟦$weather，慢慢走~·····⟧';
  }

  @override
  String journalGenRouteDistance(String km, int elevation) {
    return '⟦$km 公里 · $elevation 米爬升·········⟧';
  }

  @override
  String journalGenBestSeason(String season) {
    return '⟦最佳季节：$season·····⟧';
  }

  @override
  String journalGenTotalDistance(String km, int elevation) {
    return '⟦全程 $km 公里，累计爬升 $elevation 米··········⟧';
  }

  @override
  String journalGenViaMilestones(String milestones) {
    return '⟦途经$milestones·····⟧';
  }

  @override
  String get journalGenMilestoneSeparator => '⟦、⟧';

  @override
  String journalGenDifficultyCaption(int difficulty, String km, int elevation) {
    return '⟦难度 $difficulty/5 · $km 公里 · 爬升 $elevation 米。················⟧';
  }

  @override
  String journalGenFallbackQuote(int days, String theme) {
    return '⟦$days 天 · $theme，值得慢慢走。·········⟧';
  }

  @override
  String journalGenFieldAtlasDay(String distance) {
    return '⟦行迹路线 · $distance······⟧';
  }

  @override
  String get journalGenNightEdition => '⟦ÑÍGHT ÉDÍTÍÓÑ · 夜间特刊·······⟧';

  @override
  String get journalGenTravelEssay => '⟦TRÁVÉL ÉŠŠÁÝ · 旅途随笔·······⟧';

  @override
  String journalGenTimelineDay(String day, String date) {
    return '⟦第 $day 天 · $date······⟧';
  }

  @override
  String get journalTplRouteGuide => '⟦路线导览版··⟧';

  @override
  String get journalTplRouteGuideDesc => '⟦路线图 + 双图 + 看点提示·····⟧';

  @override
  String get journalTplFieldAtlas => '⟦田野手绘志··⟧';

  @override
  String get journalTplFieldAtlasDesc => '⟦大地图 + 1图 + 时刻日程·····⟧';

  @override
  String get journalTplEditorial => '⟦杂志双栏画报··⟧';

  @override
  String get journalTplEditorialDesc => '⟦大画幅 + 长随笔 · 无贴纸·····⟧';

  @override
  String get journalTplGallery => '⟦极简画廊三联··⟧';

  @override
  String get journalTplGalleryDesc => '⟦3图留白网格 · 极简短句·····⟧';

  @override
  String get journalTplFilm => '⟦暗房35mm胶片···⟧';

  @override
  String get journalTplFilmDesc => '⟦暗黑底片 + 3连胶卷 + 票根······⟧';

  @override
  String get journalTplPostcard => '⟦航空明信片··⟧';

  @override
  String get journalTplPostcardDesc => '⟦邮票明信片 + 牛皮纸短札·····⟧';

  @override
  String get journalTplPolaroid => '⟦拍立得拼贴··⟧';

  @override
  String get journalTplPolaroidDesc => '⟦3图错落 + 便利贴 + 小星星······⟧';

  @override
  String get journalTplQuad => '⟦四格照片墙··⟧';

  @override
  String get journalTplQuadDesc => '⟦4图混搭框 + 车票 + 涂鸦·····⟧';

  @override
  String get journalTplTimeline => '⟦慢时光日程本··⟧';

  @override
  String get journalTplTimelineDesc => '⟦时间轴 + 双图 + 随手批注·····⟧';

  @override
  String get journalMix1p => '⟦1图·长文画报··⟧';

  @override
  String get journalMix1pDesc => '⟦单张主图配刊物长随笔····⟧';

  @override
  String get journalMix2p => '⟦2图·路线攻略··⟧';

  @override
  String get journalMix2pDesc => '⟦手绘地图配双图与看点····⟧';

  @override
  String get journalMix3p => '⟦3图·轻便签风··⟧';

  @override
  String get journalMix3pDesc => '⟦三图拼贴配便签与车票····⟧';

  @override
  String get journalMix4p => '⟦4图·四格照片墙···⟧';

  @override
  String get journalMix4pDesc => '⟦四张同程瞬间搭精简短句····⟧';

  @override
  String get journalVarMintJournal => '⟦浅青手账·⟧';

  @override
  String get journalVarKraftRetro => '⟦牛皮复古·⟧';

  @override
  String get journalVarSageGuide => '⟦松绿导览·⟧';

  @override
  String get journalVarSageAtlas => '⟦松绿图志·⟧';

  @override
  String get journalVarCreamMirror => '⟦暖米镜像·⟧';

  @override
  String get journalVarNewsNotes => '⟦报刊手记·⟧';

  @override
  String get journalVarNewsDay => '⟦报刊白昼·⟧';

  @override
  String get journalVarDarkIssue => '⟦暗夜特刊·⟧';

  @override
  String get journalVarLinenGrid => '⟦素白方格·⟧';

  @override
  String get journalVarWhiteGallery => '⟦素白展陈·⟧';

  @override
  String get journalVarDarkGallery => '⟦暗黑画廊·⟧';

  @override
  String get journalVarNewsInstant => '⟦暖纸拍立得··⟧';

  @override
  String get journalVarDarkRoom => '⟦暗房黑底·⟧';

  @override
  String get journalVarKraftProof => '⟦牛皮小样·⟧';

  @override
  String get journalVarWhitePrint => '⟦素白印相·⟧';

  @override
  String get journalVarKraftAir => '⟦牛皮航空·⟧';

  @override
  String get journalVarCreamMail => '⟦暖米邮札·⟧';

  @override
  String get journalVarMintBreeze => '⟦浅青海风·⟧';

  @override
  String get journalVarCreamCollage => '⟦暖米拼贴·⟧';

  @override
  String get journalVarMintMirror => '⟦浅青镜像·⟧';

  @override
  String get journalVarKraftMail => '⟦牛皮邮札·⟧';

  @override
  String get journalVarCreamQuad => '⟦暖米四格·⟧';

  @override
  String get journalVarDarkWall => '⟦暗房胶片墙··⟧';

  @override
  String get journalVarSageMix => '⟦松绿混搭·⟧';

  @override
  String get journalVarMintSchedule => '⟦浅青日程·⟧';

  @override
  String get journalVarCreamSymmetry => '⟦暖米对称·⟧';

  @override
  String get journalVarNewsDocumentary => '⟦报刊纪实·⟧';

  @override
  String get journalPaperMintDots => '⟦薄荷点阵·⟧';

  @override
  String get journalPaperCreamDots => '⟦暖米点阵·⟧';

  @override
  String get journalPaperKraftDots => '⟦牛皮点阵·⟧';

  @override
  String get journalPaperLinenGrid => '⟦亚麻方格·⟧';

  @override
  String get journalPaperDarkFilm => '⟦暗房黑·⟧';

  @override
  String get journalPaperSageMatte => '⟦鼠尾草·⟧';

  @override
  String get journalPaperNewsprint => '⟦旧报纸·⟧';

  @override
  String get journalPaperParchmentMap => '⟦羊皮地图·⟧';

  @override
  String get journalPaperCyanotypeStar => '⟦蓝晒星夜·⟧';

  @override
  String get journalPaperSakuraLetter => '⟦樱花信笺·⟧';

  @override
  String get journalFontHandwriting => '⟦手写·⟧';

  @override
  String get journalFontLiterary => '⟦文学·⟧';

  @override
  String get journalFontPlayful => '⟦童趣·⟧';

  @override
  String get journalFontRetro => '⟦复古·⟧';

  @override
  String get journalFramePolaroid => '⟦拍立得·⟧';

  @override
  String get journalFrameWashiTape => '⟦和纸胶带·⟧';

  @override
  String get journalFrameRoundClip => '⟦圆形裁切·⟧';

  @override
  String get journalFrameDieCut => '⟦模切白边·⟧';

  @override
  String get journalFrameFilmStrip => '⟦电影胶片·⟧';

  @override
  String get journalFramePostcard => '⟦航空明信片··⟧';

  @override
  String get journalFrameEditorialMat => '⟦杂志衬边·⟧';

  @override
  String get journalTapeYellowDots => '⟦黄点胶带·⟧';

  @override
  String get journalTapeBlueStripes => '⟦蓝条纹·⟧';

  @override
  String get journalTapeSageKraft => '⟦鼠尾草·⟧';

  @override
  String get journalTapeCrimsonGingham => '⟦红格纹·⟧';

  @override
  String get journalDoodleHeart => '⟦爱心·⟧';

  @override
  String get journalDoodleStar => '⟦星星·⟧';

  @override
  String get journalDoodleArrow => '⟦箭头·⟧';

  @override
  String get journalDoodleCompass => '⟦指南针·⟧';

  @override
  String get journalDoodleSpark => '⟦闪光·⟧';

  @override
  String get journalDoodlePin => '⟦定位·⟧';

  @override
  String get journalDoodleWaxSeal => '⟦火漆印·⟧';

  @override
  String get journalDoodleBoardingPass => '⟦登机牌·⟧';

  @override
  String get journalDoodleDaisy => '⟦雏菊·⟧';

  @override
  String get journalDoodlePostPigeon => '⟦信鸽·⟧';

  @override
  String get journalDoodleStarOrbit => '⟦星轨·⟧';

  @override
  String get journalExportPng => '⟦导出当前页··⟧';

  @override
  String get journalBrushWidthFine => '⟦细⟧';

  @override
  String get journalBrushWidthMedium => '⟦中⟧';

  @override
  String get journalBrushWidthBold => '⟦粗⟧';

  @override
  String get tabArchive => '⟦足迹·⟧';

  @override
  String get focusDefaultTagName => '⟦专注·⟧';

  @override
  String notificationFocusTargetBody(int minutes) {
    return '⟦已完成 $minutes 分钟专注，点击结算或继续前行。··········⟧';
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
  String explorePaceMain(int meters) {
    return '⟦专注 1 分钟，前进 $meters 米·······⟧';
  }

  @override
  String get explorePaceSub => '⟦可分多次完成 · 进度自动保存·····⟧';

  @override
  String exploreBestSeason(String season) {
    return '⟦最佳季节：$season·····⟧';
  }

  @override
  String get exploreTrailPreview => '⟦路线轨迹·⟧';

  @override
  String exploreMilestonesCount(int count) {
    return '⟦沿途里程碑（$count）·····⟧';
  }

  @override
  String exploreCoverCredit(String credit) {
    return '⟦封面照片：$credit·····⟧';
  }

  @override
  String exploreFocusCost(String duration) {
    return '⟦需专注 $duration·····⟧';
  }

  @override
  String exploreGainAndMax(int max) {
    return '⟦累计爬升 · 最高 $max m······⟧';
  }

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
  String get exploreGoUnlock => '⟦解锁路线·⟧';

  @override
  String get exploreYouAreHere => '⟦你在这里·⟧';

  @override
  String exploreProfileSemantics(String walked, String total, int max) {
    return '⟦海拔剖面，已走 $walked / 共 $total，最高 $max 米··············⟧';
  }

  @override
  String get exploreYourJourney => '⟦你的旅程·⟧';

  @override
  String exploreNextStopFocus(String name, String duration) {
    return '⟦下一站 $name · 还需专注 $duration··········⟧';
  }

  @override
  String exploreFocusRemaining(String duration) {
    return '⟦还需专注 $duration·····⟧';
  }

  @override
  String get exploreFinished => '⟦完走·⟧';

  @override
  String exploreFinishedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦完走 · $dateString····⟧';
  }

  @override
  String get exploreFocusTotalLabel => '⟦累计专注·⟧';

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
  String exploreAltitudeRisk(int ele) {
    return '⟦最高点 $ele m，有高原反应风险；真实徒步请预留海拔适应时间。············⟧';
  }

  @override
  String get exploreUnlockPro => '⟦Pró 会员免费解锁····⟧';

  @override
  String exploreUnlockPrice(String price) {
    return '⟦解锁此路线 ¥$price·····⟧';
  }

  @override
  String get exploreHikeAgain => '⟦重走此路线··⟧';

  @override
  String exploreResumeFromCheckpoint(String distance) {
    return '⟦继续徒步 · 已走 $distance·······⟧';
  }

  @override
  String get exploreStartFromHere => '⟦开始徒步此路线··⟧';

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
  String get settlementContinueSouvenir => '⟦打开旅记看看这趟旅程····⟧';

  @override
  String get settlementBackHome => '⟦回到首页·⟧';

  @override
  String get settlementAgain => '⟦再来一次·⟧';

  @override
  String get settlementGenerateShareCard => '⟦生成分享卡··⟧';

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
    return '⟦$range · $duration · $count 段···········⟧';
  }

  @override
  String archiveDayRecordsTitle(String date) {
    return '⟦$date专注记录····⟧';
  }

  @override
  String archiveDayRecordsSubtitle(String duration, int count) {
    return '⟦$duration · $count 段专注········⟧';
  }

  @override
  String get archiveEmptyStartTitle => '⟦从第一段专注开始···⟧';

  @override
  String get archiveEmptyStartDescription =>
      '⟦完成专注后，这里会记录你的时长趋势、节律与长期坚持。·········⟧';

  @override
  String get archiveEmptyRangeDescription => '⟦换个时间范围，或从一段专注开始。······⟧';

  @override
  String get archiveStartFocus => '⟦开始专注·⟧';

  @override
  String get archiveClearTagFilter => '⟦清除筛选·⟧';

  @override
  String get archiveRangeDay => '⟦日⟧';

  @override
  String get archiveRangeWeek => '⟦周⟧';

  @override
  String get archiveRangeMonth => '⟦月⟧';

  @override
  String archivePeriodFocus(String period) {
    return '⟦$period专注····⟧';
  }

  @override
  String get archiveTodayFocus => '⟦今日专注·⟧';

  @override
  String archiveActiveDaysSessions(int days, int count) {
    return '⟦$days 个活跃日 · $count 段专注·········⟧';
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
  String get archiveNoPreviousComparison => '⟦暂无同期对比··⟧';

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
  String get archiveLess => '⟦少⟧';

  @override
  String get archiveMore => '⟦多⟧';

  @override
  String archiveHeatCellTagSemantics(String date, int minutes, String tag) {
    return '⟦$date 专注 $minutes 分钟，主要标签「$tag」············⟧';
  }

  @override
  String archiveHeatCellSemantics(String date, int minutes) {
    return '⟦$date 专注 $minutes 分钟········⟧';
  }

  @override
  String get archiveHoursTitle => '⟦专注时段·⟧';

  @override
  String archiveHoursSubtitle(int count) {
    return '⟦按开始时间统计 · 基于 $count 段专注，仅作回顾参考···········⟧';
  }

  @override
  String archiveHourLabel(int hour) {
    return '⟦$hour时··⟧';
  }

  @override
  String get archiveTrendTitle => '⟦专注节奏·⟧';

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
  String get archiveTagTitle => '⟦时间去向·⟧';

  @override
  String get archiveTagStudy => '⟦学业备考·⟧';

  @override
  String get archiveTagRead => '⟦阅读研习·⟧';

  @override
  String get archiveTagWrite => '⟦写作创作·⟧';

  @override
  String get archiveTagSubtitle => '⟦点击标签只看这一类···⟧';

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
  String archiveBackToCurrent(String period) {
    return '⟦回到$period····⟧';
  }

  @override
  String get archiveBackToThisWeek => '⟦回到本周·⟧';

  @override
  String get archiveCurrentToday => '⟦今天·⟧';

  @override
  String get archiveCurrentWeek => '⟦本周·⟧';

  @override
  String get archiveCurrentMonth => '⟦本月·⟧';

  @override
  String get archivePeriodSemantics => '⟦浏览粒度·⟧';

  @override
  String get archiveCustomPeriodTab => '⟦自定义·⟧';

  @override
  String archivePeriodDot(String period, String range) {
    return '⟦$period · $range······⟧';
  }

  @override
  String get archivePreviousPeriod => '⟦上一周期·⟧';

  @override
  String get archiveNextPeriod => '⟦下一周期·⟧';

  @override
  String get archiveOpenDatePicker => '⟦选择日期范围··⟧';

  @override
  String get archiveWeekdayMondayFull => '⟦周一·⟧';

  @override
  String get archiveWeekdayTuesdayFull => '⟦周二·⟧';

  @override
  String get archiveWeekdayWednesdayFull => '⟦周三·⟧';

  @override
  String get archiveWeekdayThursdayFull => '⟦周四·⟧';

  @override
  String get archiveWeekdayFridayFull => '⟦周五·⟧';

  @override
  String get archiveWeekdaySaturdayFull => '⟦周六·⟧';

  @override
  String get archiveWeekdaySundayFull => '⟦周日·⟧';

  @override
  String archiveYearMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String archiveFullDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '⟦$dateString··⟧';
  }

  @override
  String archiveDayOnly(int day) {
    return '⟦$day日··⟧';
  }

  @override
  String archiveDayRange(String start, String end) {
    return '⟦$start—$end·····⟧';
  }

  @override
  String archiveShortMonthDay(int month, int day) {
    return '⟦$month/$day·····⟧';
  }

  @override
  String archiveCustomRangeDays(int count) {
    return '⟦共 $count 天····⟧';
  }

  @override
  String get archivePickerDayTitle => '⟦选择日期·⟧';

  @override
  String get archivePickerWeekTitle => '⟦选择一周·⟧';

  @override
  String get archivePickerMonthTitle => '⟦选择月份·⟧';

  @override
  String get archivePickerRangeTitle => '⟦选择日期区间··⟧';

  @override
  String get archivePickerPrevMonth => '⟦上个月·⟧';

  @override
  String get archivePickerNextMonth => '⟦下个月·⟧';

  @override
  String get archivePickerPrevYear => '⟦上一年·⟧';

  @override
  String get archivePickerNextYear => '⟦下一年·⟧';

  @override
  String get archivePickerToday => '⟦今天·⟧';

  @override
  String get archivePickerThisWeek => '⟦本周·⟧';

  @override
  String get archivePickerThisMonth => '⟦本月·⟧';

  @override
  String get archivePickerLast7Days => '⟦最近 7 天··⟧';

  @override
  String get archivePickerLast30Days => '⟦最近 30 天··⟧';

  @override
  String get archivePickerReselect => '⟦重选·⟧';

  @override
  String get archivePickerMaxDaysHint => '⟦最多选择 366 天····⟧';

  @override
  String get archivePickerMinDaysHint => '⟦只看一天请用「日」···⟧';

  @override
  String archivePickerConfirmDays(int count) {
    return '⟦查看这 $count 天·····⟧';
  }

  @override
  String archivePickerDaySemantics(String date, String weekday) {
    return '⟦$date $weekday······⟧';
  }

  @override
  String archivePickerWeekRangeSemantics(String range) {
    return '⟦选择 $range 整周·····⟧';
  }

  @override
  String archivePickerDisabledSemantics(String date) {
    return '⟦$date 不可选择····⟧';
  }

  @override
  String archivePickerSelectedStartSemantics(String date) {
    return '⟦开始日期 $date····⟧';
  }

  @override
  String archivePickerSelectedEndSemantics(String date) {
    return '⟦结束日期 $date····⟧';
  }

  @override
  String archivePickerInRangeSemantics(String date) {
    return '⟦区间内日期 $date····⟧';
  }

  @override
  String archiveComparePrefix(String previous) {
    return '⟦较$previous····⟧';
  }

  @override
  String archiveCompareSame(String previous) {
    return '⟦与$previous持平·····⟧';
  }

  @override
  String get archivePreviousYesterdaySameTime => '⟦昨日同时段··⟧';

  @override
  String get archivePreviousDay => '⟦前一日·⟧';

  @override
  String get archivePreviousWeekSameTime => '⟦上周同期·⟧';

  @override
  String get archivePreviousWeek => '⟦前一周·⟧';

  @override
  String get archivePreviousMonthSameTime => '⟦上月同期·⟧';

  @override
  String get archivePreviousMonth => '⟦前一月·⟧';

  @override
  String archivePreviousDays(int count) {
    return '⟦前 $count 天····⟧';
  }

  @override
  String archiveHeroInsight(String label, String window) {
    return '⟦$label最投入，常在 $window 开始专注·········⟧';
  }

  @override
  String archiveHeroInsightToday(String range, String window) {
    return '⟦今天 $range 最投入，常在 $window 开始专注···········⟧';
  }

  @override
  String archiveHeroInsightNoWindow(String label) {
    return '⟦$label最投入····⟧';
  }

  @override
  String archiveHeroInsightEmptyWindow(String window) {
    return '⟦常在 $window 开始专注······⟧';
  }

  @override
  String archiveViewTheseRecords(int count) {
    return '⟦查看这 $count 段记录·····⟧';
  }

  @override
  String get archiveHeroZeroDistraction => '⟦零分心场次··⟧';

  @override
  String archiveHeroRatio(int clean, int total) {
    return '⟦$clean / $total 段·······⟧';
  }

  @override
  String archiveTrendMetaPeak(String label, int minutes) {
    return '⟦$label最投入 · $minutes 分钟·········⟧';
  }

  @override
  String archiveTrendMetaPeakWeek(String label, int minutes) {
    return '⟦$label是本周峰值 · $minutes 分钟·········⟧';
  }

  @override
  String archiveTrendMetaPeakMonth(String label, int minutes) {
    return '⟦$label是本月峰值 · $minutes 分钟·········⟧';
  }

  @override
  String archiveTrendMetaSelected(String label, int minutes, int count) {
    return '⟦$label · $minutes 分钟 · $count 段专注·············⟧';
  }

  @override
  String archiveTagFilteredSubtitle(String tag) {
    return '⟦已筛选「$tag」· 再点一次取消······⟧';
  }

  @override
  String archiveFilterBanner(String tag) {
    return '⟦只看「$tag」···⟧';
  }

  @override
  String archiveHoursEnough(String window) {
    return '⟦常在 $window 开始专注······⟧';
  }

  @override
  String get archiveHoursNotEnough => '⟦记录还不多，先不急着总结节律·····⟧';

  @override
  String get archiveHeatmapSectionTitle => '⟦长期坚持·⟧';

  @override
  String get archiveHeatmapSectionSubtitle => '⟦截至所选周期··⟧';

  @override
  String archiveHeatmapSubtitleUntil(String date) {
    return '⟦截至 $date 的近 16 周 · 每格代表一天·········⟧';
  }

  @override
  String archiveHeatmapFilteredPrefix(String tag) {
    return '⟦仅看「$tag」· ····⟧';
  }

  @override
  String get archiveHeatmapDetailNoRecords => '⟦这一天没有专注记录···⟧';

  @override
  String archiveHeatmapDetail(String date, int minutes, int count) {
    return '⟦$date · $minutes 分钟 · $count 段专注············⟧';
  }

  @override
  String get archiveHeatmapViewDayRecords => '⟦查看记录·⟧';

  @override
  String archiveHeatCellDisabledSemantics(String date) {
    return '⟦$date 不可查看····⟧';
  }

  @override
  String get archiveFirstRunValue1 => '⟦看清每段专注花在哪里····⟧';

  @override
  String get archiveFirstRunValue2 => '⟦回看任意一天、一周或一月····⟧';

  @override
  String get archiveFirstRunValue3 => '⟦用坚持日历记录长期积累····⟧';

  @override
  String archiveEmptyRangeTitle(String period) {
    return '⟦$period还没有专注记录·····⟧';
  }

  @override
  String get archiveEmptyCustomTitle => '⟦所选区间还没有专注记录····⟧';

  @override
  String archiveEmptyFilteredTitle(String tag) {
    return '⟦这个区间没有「$tag」的记录······⟧';
  }

  @override
  String get archiveViewLatestRecords => '⟦查看最近记录··⟧';

  @override
  String archiveRecordDayTotal(
    String date,
    String weekday,
    String duration,
    int count,
  ) {
    return '⟦$date $weekday · $duration · $count 段··············⟧';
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
  String get storeTitle => '⟦山野商店·⟧';

  @override
  String get storeFreeModeTitle => '⟦全部路线免费开放···⟧';

  @override
  String get storeFreeModeBody => '⟦当前版本不含内购，全部路线与 Pró 权益免费体验。·········⟧';

  @override
  String get storeFreeModeBadge => '⟦免费版·⟧';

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
  String get storePriceTbd => '⟦价格待定·⟧';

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
      '⟦未获得通知权限，提醒无法送达。请到系统设置中允许通知。·········⟧';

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
  String get settingsClearAllMessage => '⟦确认清空全部旅程数据？····⟧';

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
  String get onboardingCoverTitle => '⟦少一点喧嚣，\n多一步山野。·····⟧';

  @override
  String get onboardingCoverBody => '⟦一本会随你走路的手记。每一次专注，都是路上的一页。·········⟧';

  @override
  String get onboardingCoverFootnote => '⟦无需注册 · 不采集位置····⟧';

  @override
  String get onboardingCoverVolume => '⟦第一卷·⟧';

  @override
  String get onboardingCoverCta => '⟦翻开第一页··⟧';

  @override
  String get onboardingRouteKicker => '⟦选路·⟧';

  @override
  String get onboardingRouteTitle => '⟦先选一条\n真实的路···⟧';

  @override
  String get onboardingRouteBody => '⟦武功山、富士山、TMB——路线来自真实轨迹，不是虚拟风景。··········⟧';

  @override
  String get onboardingRouteChip => '⟦真实轨迹·⟧';

  @override
  String get onboardingRouteMistName => '⟦武功山·⟧';

  @override
  String get onboardingRouteMistMeta => '⟦龙山村 · 江西···⟧';

  @override
  String get onboardingRouteFujiName => '⟦富士山·⟧';

  @override
  String get onboardingRouteFujiMeta => '⟦吉田线 · 日本···⟧';

  @override
  String get onboardingRouteTmbName => '⟦环勃朗峰·⟧';

  @override
  String get onboardingRouteTmbMeta => '⟦TMB · 法国···⟧';

  @override
  String get onboardingConvertKicker => '⟦换算·⟧';

  @override
  String get onboardingConvertTitle => '⟦一分钟，\n一百米···⟧';

  @override
  String get onboardingConvertBody =>
      '⟦专注时，旅者沿着真实路线前进。25 分钟，就是 2.50 公里。···········⟧';

  @override
  String get onboardingConvertClockLabel => '⟦专注时长·⟧';

  @override
  String get onboardingConvertDistanceLabel => '⟦行进距离·⟧';

  @override
  String get onboardingConvertNote => '⟦1 分钟 = 100 米 · 地球转过 0.25°·········⟧';

  @override
  String get onboardingGraceKicker => '⟦宽限·⟧';

  @override
  String get onboardingGraceTitle => '⟦离开一下\n进度还在···⟧';

  @override
  String get onboardingGraceBody =>
      '⟦20 秒内切出不记分心；中途停下也会保存断点，下次从原地继续。···········⟧';

  @override
  String get onboardingGraceLive => '⟦专注中·⟧';

  @override
  String get onboardingGraceRoute => '⟦武功山 · 发云界···⟧';

  @override
  String onboardingGraceAway(int seconds) {
    return '⟦已切出 $secondsš·····⟧';
  }

  @override
  String onboardingGraceProgress(int percent) {
    return '⟦已走 $percent%·····⟧';
  }

  @override
  String onboardingGraceRemaining(String distance) {
    return '⟦距终点 $distance km······⟧';
  }

  @override
  String get onboardingCollectKicker => '⟦收录·⟧';

  @override
  String get onboardingCollectTitle => '⟦走过的路\n会留下来···⟧';

  @override
  String get onboardingCollectBody => '⟦照片、奇遇与纪念品，自动收进这一卷手记。·······⟧';

  @override
  String get onboardingCollectCaption => '⟦日出 · 发云界···⟧';

  @override
  String get onboardingCollectTagPhoto => '⟦照片·⟧';

  @override
  String get onboardingCollectTagEncounter => '⟦奇遇·⟧';

  @override
  String get onboardingCollectTagKeepsake => '⟦纪念品·⟧';

  @override
  String get onboardingCollectStamp => '⟦纪念·⟧';

  @override
  String get onboardingPrivacyKicker => '⟦隐私·⟧';

  @override
  String get onboardingPrivacyTitle => '⟦只记路程\n不记你的位置····⟧';

  @override
  String get onboardingPrivacyBody => '⟦不请求定位、不需要账号，所有记录只留在这台设备上。·········⟧';

  @override
  String get onboardingPrivacyStart => '⟦起点·⟧';

  @override
  String get onboardingPrivacyEnd => '⟦终点·⟧';

  @override
  String get onboardingPrivacyPoint1Title => '⟦零位置采集··⟧';

  @override
  String get onboardingPrivacyPoint1Body => '⟦不请求定位权限，行进只由专注时长驱动······⟧';

  @override
  String get onboardingPrivacyPoint2Title => '⟦无需账号·⟧';

  @override
  String get onboardingPrivacyPoint2Body => '⟦打开就能走，没有注册和登录·····⟧';

  @override
  String get onboardingPrivacyPoint3Title => '⟦仅存本机·⟧';

  @override
  String get onboardingPrivacyPoint3Body => '⟦记录留在这台设备上，不上传·····⟧';

  @override
  String get onboardingBeginKicker => '⟦开始·⟧';

  @override
  String get onboardingBeginTitle => '⟦第一段旅程\n从这里开始····⟧';

  @override
  String get onboardingBeginBody => '⟦我们已经为你翻开第一页。只差你走出第一步。·······⟧';

  @override
  String get onboardingBeginFootnote => '⟦可在「设置 · 重看引导」再次查看······⟧';

  @override
  String onboardingBeginEntry(String distance) {
    return '⟦今天，我走了 $distance 公里。·······⟧';
  }

  @override
  String get onboardingBeginSign => '⟦第一卷 · 第 1 页····⟧';

  @override
  String get onboardingBeginStamp => '⟦第一卷·⟧';

  @override
  String get onboardingBeginNotifyTitle => '⟦专注结束时提醒我···⟧';

  @override
  String get onboardingBeginNotifyBody => '⟦仅本地提醒，可随时关闭····⟧';

  @override
  String get onboardingBeginCta => '⟦开始第一段旅程··⟧';

  @override
  String get onboardingBackSemantics => '⟦返回上一页··⟧';

  @override
  String get onboardingContinue => '⟦继续·⟧';

  @override
  String get onboardingSkipSemantics => '⟦跳过引导·⟧';

  @override
  String get onboardingSkip => '⟦跳过·⟧';

  @override
  String get onboardingNotifySemantics => '⟦开启专注结束通知···⟧';

  @override
  String get onboardingNotifyDenied => '⟦未获得通知权限，可稍后在系统设置中开启·······⟧';

  @override
  String get onboardingInitFailedRetry => '⟦初始化失败，请重试···⟧';

  @override
  String get settingsReplayConfirmTitle => '⟦重看首次引导？··⟧';

  @override
  String get settingsReplayConfirmMessage =>
      '⟦将回到引导页重新走一遍流程，已有数据不受影响。········⟧';

  @override
  String onboardingPageSemantics(int page) {
    return '⟦第 $page 页····⟧';
  }

  @override
  String get onboardingPreparing => '⟦正在准备…··⟧';

  @override
  String get commonSaveFailed => '⟦保存失败，请重试···⟧';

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
    return '⟦次日 $time···⟧';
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
  String get partyWaitingCodeCopied => '⟦邀请码已复制··⟧';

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
  String posterDateYmd(int year, int month, int day) {
    return '⟦$year年$month月$day日·······⟧';
  }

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
  String planReminderTitle(String tag) {
    return '⟦🌿 该出发了 · $tag·····⟧';
  }

  @override
  String planReminderBody(String tag, int minutes) {
    return '⟦$tag · $minutes 分钟，点按开始专注。··········⟧';
  }

  @override
  String focusMomentWhisper(String place) {
    return '⟦在$place停了一会儿 · 拍下一张，记了几行（结束后可看）···········⟧';
  }

  @override
  String get galleryPermissionDenied => '⟦未获得相册保存权限···⟧';

  @override
  String get partyRobotAlan => '⟦阿岚·⟧';

  @override
  String get partyRobotXiaoye => '⟦小野·⟧';

  @override
  String get partyRobotAche => '⟦阿澈·⟧';

  @override
  String get partyWaitingShareReady => '⟦已生成分享链接··⟧';

  @override
  String get motionOverlayRouteDetail => '⟦路线详情·⟧';

  @override
  String get motionOverlayDeparture => '⟦出发配置·⟧';

  @override
  String get motionOverlayFocusSession => '⟦专注中·⟧';

  @override
  String get motionOverlayPartyWaiting => '⟦等待厅·⟧';

  @override
  String get motionOverlaySettlement => '⟦专注结算·⟧';

  @override
  String get motionOverlayPartySettle => '⟦结伴合影·⟧';

  @override
  String get exploreGlobeLightingLabel => '⟦昼夜模式·⟧';

  @override
  String get exploreGlobeLightingDay => '⟦日间·⟧';

  @override
  String get exploreGlobeLightingFusion => '⟦融合·⟧';

  @override
  String get exploreGlobeLightingNight => '⟦夜间·⟧';

  @override
  String get exploreGlobeBackToGlobal => '⟦回到全球·⟧';

  @override
  String get exploreGlobeLabelAsia => '⟦亚洲·⟧';

  @override
  String get exploreGlobeLabelEurope => '⟦欧洲·⟧';

  @override
  String get exploreGlobeLabelAfrica => '⟦非洲·⟧';

  @override
  String get exploreGlobeLabelNorthAmerica => '⟦北美洲·⟧';

  @override
  String get exploreGlobeLabelSouthAmerica => '⟦南美洲·⟧';

  @override
  String get exploreGlobeLabelOceania => '⟦大洋洲·⟧';

  @override
  String get exploreGlobeLabelAntarctica => '⟦南极洲·⟧';

  @override
  String get exploreGlobeLabelPacific => '⟦太平洋·⟧';

  @override
  String get exploreGlobeLabelAtlantic => '⟦大西洋·⟧';

  @override
  String get exploreGlobeLabelIndian => '⟦印度洋·⟧';

  @override
  String get archiveDevMockTitle => '⟦模拟数据·⟧';

  @override
  String get archiveDevMockHint => '⟦仅调试可见 · 不写入数据库·····⟧';

  @override
  String archiveDevMockActive(int count) {
    return '⟦已填充 $count 条模拟记录······⟧';
  }

  @override
  String get archiveDevMockFill => '⟦填充模拟数据··⟧';

  @override
  String get archiveDevMockClear => '⟦一键清除·⟧';

  @override
  String get journalPassportCoverTitle => '⟦专注山径贴纸集··⟧';

  @override
  String journalPassportCoverSubtitle(String rank, int claimed, int total) {
    return '⟦$rank · 已点亮 $claimed / $total 枚············⟧';
  }

  @override
  String get journalPassportStatsTitle => '⟦山行足迹记录··⟧';

  @override
  String journalPassportStatsLine(String hours, String km, int journals) {
    return '⟦专注 ${hours}h · 徒步 $km km · 手记 $journals 篇···············⟧';
  }

  @override
  String journalPassportClaimableReminder(int count) {
    return '⟦有 $count 枚山径贴纸已达标可揭开·······⟧';
  }

  @override
  String get journalPassportGoReveal => '⟦去揭开·⟧';

  @override
  String journalPassportDirectoryTitle(int total) {
    return '⟦$total 枚贴纸页码目录·····⟧';
  }

  @override
  String get journalPassportDirectoryHint => '⟦点击行翻至对应内页···⟧';

  @override
  String get journalPassportDirectoryUnlockTag => '⟦· 可解锁··⟧';

  @override
  String get journalPassportFooterMotto => '⟦记录走过的路，而非考核自己·····⟧';

  @override
  String get journalPassportCoverLabel => '⟦扉页·⟧';

  @override
  String journalPassportCoverPageCounter(String total, String label) {
    return '⟦01 / $total · $label········⟧';
  }

  @override
  String get journalPassportChapter1Code => '⟦DÓMÁÍÑ Á · 01·····⟧';

  @override
  String get journalPassportChapter1Short => '⟦专注深度·⟧';

  @override
  String get journalPassportChapter1Title => '⟦启程与心境··⟧';

  @override
  String get journalPassportChapter1Note => '⟦专注本身就是旅行，慢慢走也很好。······⟧';

  @override
  String get journalPassportChapter2Code => '⟦DÓMÁÍÑ Á & B····⟧';

  @override
  String get journalPassportChapter2Short => '⟦深林初行·⟧';

  @override
  String get journalPassportChapter2Title => '⟦深林与步履··⟧';

  @override
  String get journalPassportChapter2Note => '⟦穿过林间光影，每一步都算数。·····⟧';

  @override
  String get journalPassportChapter3Code => '⟦DÓMÁÍÑ B · 02·····⟧';

  @override
  String get journalPassportChapter3Short => '⟦节律晨昏·⟧';

  @override
  String get journalPassportChapter3Title => '⟦晨昏与节律··⟧';

  @override
  String get journalPassportChapter3Note => '⟦保持松弛而持久的节律，不赶时间。······⟧';

  @override
  String get journalPassportChapter4Code => '⟦DÓMÁÍÑ Ç · 03·····⟧';

  @override
  String get journalPassportChapter4Short => '⟦路线探索·⟧';

  @override
  String get journalPassportChapter4Title => '⟦山脊与里程··⟧';

  @override
  String get journalPassportChapter4Note => '⟦翻过山脊，每一条小径都有回响。·····⟧';

  @override
  String get journalPassportChapter5Code => '⟦DÓMÁÍÑ Ç & D····⟧';

  @override
  String get journalPassportChapter5Short => '⟦远行奇遇·⟧';

  @override
  String get journalPassportChapter5Title => '⟦远方与奇遇··⟧';

  @override
  String get journalPassportChapter5Note => '⟦偶遇山间信件，记下不期而遇的惊喜。······⟧';

  @override
  String get journalPassportChapter6Code => '⟦DÓMÁÍÑ D · 04·····⟧';

  @override
  String get journalPassportChapter6Short => '⟦收藏手记·⟧';

  @override
  String get journalPassportChapter6Title => '⟦行囊与拾光··⟧';

  @override
  String get journalPassportChapter6Note => '⟦把走过的山径与光影，温柔收进册页。······⟧';

  @override
  String get journalPassportTapToUnlock => '⟦点击解锁贴纸··⟧';

  @override
  String journalPassportPageCounter(String page, String total) {
    return '⟦$page / $total······⟧';
  }

  @override
  String get journalPassportActionCover => '⟦扉页目录·⟧';

  @override
  String journalPassportActionPending(int count) {
    return '⟦待解锁 ($count)·····⟧';
  }

  @override
  String get journalPassportActionStudio => '⟦去创作台·⟧';

  @override
  String get journalPassportActionSavePage => '⟦存此页·⟧';

  @override
  String get journalPassportActionSaving => '⟦导出中·⟧';

  @override
  String get journalPassportDetailLockedHint => '⟦达成条件后可揭开彩色贴纸····⟧';

  @override
  String get journalPassportDetailHint => '⟦滑动贴纸可体验 3D 视差、闪光与反光·······⟧';

  @override
  String journalPassportDetailProgress(
    String current,
    int target,
    String unit,
  ) {
    return '⟦当前进度：$current / $target $unit···········⟧';
  }

  @override
  String journalPassportClaimedOn(String date) {
    return '⟦已收录 $date····⟧';
  }

  @override
  String journalPassportRewardTitle(String label) {
    return '⟦附赠：$label····⟧';
  }

  @override
  String get journalPassportClaimReveal => '⟦揭开贴纸并收录··⟧';

  @override
  String get journalPassportGoJournal => '⟦去记录手账··⟧';

  @override
  String get journalPassportUseReward => '⟦去创作台使用··⟧';

  @override
  String get journalPassportExportSticker => '⟦导出单图 PÑG···⟧';

  @override
  String journalPassportStickerExported(String title) {
    return '⟦已导出透明底贴纸「$title.pñg」·······⟧';
  }

  @override
  String get journalPassportCloseDetail => '⟦关闭详情·⟧';

  @override
  String get journalPassportRewardPaper => '⟦画纸·⟧';

  @override
  String get journalPassportRewardSticker => '⟦贴纸·⟧';

  @override
  String journalPassportClaimSuccess(String title) {
    return '⟦已揭开并收录「$title」·····⟧';
  }

  @override
  String get journalPassportRhythmFirstDay => '⟦首日·⟧';

  @override
  String get journalPassportRhythmFirstWeek => '⟦首周·⟧';

  @override
  String get journalPassportRhythmFirstMonth => '⟦首月·⟧';

  @override
  String get journalPassportRhythmMidTerm => '⟦中期·⟧';

  @override
  String get journalPassportRhythmLongTerm => '⟦长线·⟧';

  @override
  String get journalPassportUnitSessions => '⟦次专注·⟧';

  @override
  String get journalPassportUnitMinutes => '⟦分钟·⟧';

  @override
  String get journalPassportUnitZeroDistractSessions => '⟦次零分心·⟧';

  @override
  String get journalPassportUnitDays => '⟦天⟧';

  @override
  String get journalPassportUnitDawnSessions => '⟦次晨行·⟧';

  @override
  String get journalPassportUnitNightSessions => '⟦次夜行·⟧';

  @override
  String get journalPassportUnitRoutes => '⟦条路线·⟧';

  @override
  String get journalPassportUnitKilometers => '⟦公里·⟧';

  @override
  String get journalPassportUnitRevisits => '⟦次重访·⟧';

  @override
  String get journalPassportUnitRouteRuns => '⟦次走完·⟧';

  @override
  String get journalPassportUnitStrokes => '⟦条笔迹·⟧';

  @override
  String get journalPassportUnitExports => '⟦次导出·⟧';

  @override
  String get journalPassportUnitJournalPages => '⟦篇手账·⟧';

  @override
  String get journalPassportUnitPhotos => '⟦张照片·⟧';

  @override
  String get journalPassportRewardDaisyLabel => '⟦手绘小雏菊贴纸··⟧';

  @override
  String get journalPassportRewardDaisyDesc =>
      '⟦明快暖黄花蕊的小雏菊插画贴纸，可在创作台使用········⟧';

  @override
  String get journalPassportRewardCyanotypeLabel => '⟦星空蓝晒画纸··⟧';

  @override
  String get journalPassportRewardCyanotypeDesc => '⟦深普鲁士蓝显影星点底纹，配金墨文字······⟧';

  @override
  String get journalPassportRewardBoardingPassLabel => '⟦登机牌存根贴纸··⟧';

  @override
  String get journalPassportRewardBoardingPassDesc =>
      '⟦经典航班撕角存根，增添旅途叙事感······⟧';

  @override
  String get journalPassportRewardParchmentLabel => '⟦羊皮航海图画纸··⟧';

  @override
  String get journalPassportRewardParchmentDesc => '⟦带有经纬网格与羊皮肌理的限定底纸······⟧';

  @override
  String get journalPassportRewardStarOrbitLabel => '⟦金色星轨徽章贴纸···⟧';

  @override
  String get journalPassportRewardStarOrbitDesc => '⟦星环与赤色星点徽章，点亮压轴手账······⟧';

  @override
  String get journalPassportRewardPostPigeonLabel => '⟦复古邮戳信鸽贴纸···⟧';

  @override
  String get journalPassportRewardPostPigeonDesc => '⟦衔着航空信封的森林绿线描邮鸽贴纸······⟧';

  @override
  String get journalPassportRewardWaxSealLabel => '⟦火漆蜡封贴纸··⟧';

  @override
  String get journalPassportRewardWaxSealDesc => '⟦朱红复古火漆印章，可贴在手账边角······⟧';

  @override
  String get journalPassportRewardSakuraLabel => '⟦樱花粉笺画纸··⟧';

  @override
  String get journalPassportRewardSakuraDesc => '⟦温柔横线信笺质感，适合春樱与轻旅记······⟧';

  @override
  String get journalPassportFilterAria => '⟦贴纸状态筛选··⟧';

  @override
  String journalPassportFilterAll(int count) {
    return '⟦全部 $count····⟧';
  }

  @override
  String journalPassportFilterClaimable(int count) {
    return '⟦待揭 $count····⟧';
  }

  @override
  String journalPassportFilterClaimed(int count) {
    return '⟦已收 $count····⟧';
  }

  @override
  String journalPassportFilterLocked(int count) {
    return '⟦未解 $count····⟧';
  }

  @override
  String get journalPassportEmptyFilter => '⟦当前分类暂无贴纸···⟧';

  @override
  String get journalPassportShowAll => '⟦显示全部·⟧';

  @override
  String get journalPassportTapToReveal => '⟦点击揭开·⟧';

  @override
  String get journalPassportCollected => '⟦已收录·⟧';

  @override
  String journalPassportStatsCompact(String hours, String km, int journals) {
    return '⟦${hours}h · ${km}km · $journals篇···········⟧';
  }

  @override
  String get journalPassportPreviousPage => '⟦上一页·⟧';

  @override
  String get journalPassportNextPage => '⟦下一页·⟧';

  @override
  String mapPinCount(int count) {
    return '⟦$count 条···⟧';
  }

  @override
  String mapPinDistance(String km) {
    return '⟦$km km··⟧';
  }

  @override
  String mapPinSemantics(String name, int count) {
    return '⟦查看 $name 的 $count 条徒步路线·········⟧';
  }

  @override
  String get mapAttributionLabel => '⟦地图数据来源··⟧';

  @override
  String get roamEntryTitle => '⟦漫游模式·⟧';

  @override
  String get roamPlacesSection => '⟦漫游地点·⟧';

  @override
  String roamPlaceCount(int count) {
    return '⟦$count 个地点····⟧';
  }

  @override
  String get roamStart => '⟦开始漫游·⟧';

  @override
  String roamDurationMinutes(int minutes) {
    return '⟦$minutes 分钟····⟧';
  }

  @override
  String get roamNoDestinationHint => '⟦无目的地 · 沿真实街道漫游·····⟧';

  @override
  String roamPlaceBestTime(String time) {
    return '⟦最佳时段：$time····⟧';
  }

  @override
  String roamPlaceDurationRange(int min, int max) {
    return '⟦预计 $min–$max 分钟······⟧';
  }

  @override
  String roamTargetDistance(String km) {
    return '⟦目标里程约 $km km·····⟧';
  }

  @override
  String get roamTimerHintCountdown => '⟦设定 5–90 分钟，到点结束·····⟧';

  @override
  String get roamTimerHintCountup => '⟦正计时，上限 90 分钟····⟧';

  @override
  String get roamTimerHintPomodoro => '⟦专注 10–60 分钟，按番茄节奏休息·······⟧';

  @override
  String get roamCountupCap => '⟦正计时 · 上限 90 分钟·····⟧';

  @override
  String get roamDepartureTitle => '⟦漫游出发配置··⟧';

  @override
  String get roamPlaceSheetClose => '⟦关闭地点卡··⟧';

  @override
  String get roamPlaceDurationLabel => '⟦漫游时长·⟧';

  @override
  String get roamPlaceTagsLabel => '⟦标签·⟧';

  @override
  String roamPlaceCardSemantics(String name, String region) {
    return '⟦漫游地点 $name，$region·······⟧';
  }

  @override
  String get roamReady => '⟦准备漫游·⟧';

  @override
  String get roamFocusTitle => '⟦漫游中·⟧';

  @override
  String get roamSessionPlaceholderTitle => '⟦漫游会话已就绪··⟧';

  @override
  String get roamSessionPlaceholderBody => '⟦漫游专注页将在下一批次接入；路线与路过点已生成。········⟧';

  @override
  String get roamSessionClose => '⟦关闭漫游会话··⟧';

  @override
  String roamSessionEncounters(int count) {
    return '⟦沿途路过 $count 处·····⟧';
  }

  @override
  String get roamGraphLoadFailed => '⟦漫游数据加载失败···⟧';

  @override
  String get roamRouteMissing => '⟦未找到漫游地点··⟧';

  @override
  String get roamPoiCategoryCafe => '⟦咖啡·⟧';

  @override
  String get roamPoiCategoryBakery => '⟦面包·⟧';

  @override
  String get roamPoiCategoryBookshop => '⟦书店·⟧';

  @override
  String get roamPoiCategorySight => '⟦风景·⟧';

  @override
  String get roamPoiCategoryHeritage => '⟦老建筑·⟧';

  @override
  String get roamPoiCategoryMuseum => '⟦博物馆·⟧';

  @override
  String get roamPoiCategoryPark => '⟦公园·⟧';

  @override
  String get roamPoiCategoryFood => '⟦小馆子·⟧';

  @override
  String get roamPoiCategoryBar => '⟦小酒馆·⟧';

  @override
  String get roamPoiCategorySweets => '⟦甜品·⟧';

  @override
  String get roamPoiCategoryShop => '⟦小店·⟧';

  @override
  String get roamPoiCategoryCulture => '⟦剧场·⟧';

  @override
  String get roamPlaceParisName => '⟦巴黎·⟧';

  @override
  String get roamPlaceParisEnglishName => '⟦Páríš··⟧';

  @override
  String get roamPlaceParisRegion => '⟦玛黑区 · 塞纳河左岸····⟧';

  @override
  String get roamPlaceParisBlurb =>
      '⟦沿着玛黑区的小巷和塞纳河岸慢慢走，咖啡店、旧书店和桥上的风会自己出现。············⟧';

  @override
  String get roamPlaceParisTags => '⟦咖啡 · 书店 · 河岸····⟧';

  @override
  String get roamPlaceParisBestTime => '⟦清晨或傍晚··⟧';

  @override
  String get roamPlaceKyotoName => '⟦京都·⟧';

  @override
  String get roamPlaceKyotoEnglishName => '⟦Kýótó··⟧';

  @override
  String get roamPlaceKyotoRegion => '⟦祇园 · 东山··⟧';

  @override
  String get roamPlaceKyotoBlurb =>
      '⟦从祇园的石板路拐进东山的巷子，茶屋、寺院和旧书店藏在每一个转角。···········⟧';

  @override
  String get roamPlaceKyotoTags => '⟦古街 · 茶屋 · 寺院····⟧';

  @override
  String get roamPlaceKyotoBestTime => '⟦清晨或黄昏··⟧';

  @override
  String get roamPlaceGulangyuName => '⟦鼓浪屿·⟧';

  @override
  String get roamPlaceGulangyuEnglishName => '⟦Gúláñgýú···⟧';

  @override
  String get roamPlaceGulangyuRegion => '⟦厦门 · 鼓浪屿···⟧';

  @override
  String get roamPlaceGulangyuBlurb =>
      '⟦没有汽车的岛上，沿着老别墅和海边的小路走，书店、咖啡馆和琴声会陪你一段。·············⟧';

  @override
  String get roamPlaceGulangyuTags => '⟦海岛 · 老别墅 · 咖啡馆·····⟧';

  @override
  String get roamPlaceGulangyuBestTime => '⟦上午或傍晚··⟧';

  @override
  String roamWalkedKm(String distance) {
    return '⟦已漫游 $distance·····⟧';
  }

  @override
  String get roamPaused => '⟦已暂停漫游··⟧';

  @override
  String get roamPausedHint => '⟦计时与脚步已停住，点击继续按钮接着走······⟧';

  @override
  String get roamEndConfirmTitle => '⟦结束这次漫游？··⟧';

  @override
  String roamEndConfirmMessage(int minutes, String distance) {
    return '⟦已漫游 $minutes 分钟 · $distance，结束后会记录这次漫游。··············⟧';
  }

  @override
  String get roamContinue => '⟦继续漫游·⟧';

  @override
  String get roamEndConfirm => '⟦结束漫游·⟧';

  @override
  String roamTargetReached(int minutes) {
    return '⟦已漫游 $minutes 分钟······⟧';
  }

  @override
  String get roamTargetPrompt => '⟦时间到了，想继续走一会儿，还是现在就结束？·······⟧';

  @override
  String get roamWeatherFallback => '⟦街角的风正好··⟧';

  @override
  String get roamSettleTitle => '⟦漫游结束·⟧';

  @override
  String roamSettleSubtitle(String place) {
    return '⟦$place · 漫无目的地走了一会儿·······⟧';
  }

  @override
  String roamSettleDuration(int minutes) {
    return '⟦专注 $minutes 分钟·····⟧';
  }

  @override
  String roamSettleEncounters(int count) {
    return '⟦路过 $count 处····⟧';
  }

  @override
  String get roamSettleBackHome => '⟦返回首页·⟧';

  @override
  String encounterToastTitle(String name) {
    return '⟦路过 · $name····⟧';
  }

  @override
  String encounterToastSubtitle(String line) {
    return '⟦$line··⟧';
  }

  @override
  String get roamShortCafe => '⟦咖啡香飘了出来··⟧';

  @override
  String get roamShortBakery => '⟦刚出炉的面包香··⟧';

  @override
  String get roamShortBookshop => '⟦橱窗里摆着旧书··⟧';

  @override
  String get roamShortSight => '⟦这里的风景值得停一停····⟧';

  @override
  String get roamShortHeritage => '⟦老建筑在街角静静站着····⟧';

  @override
  String get roamShortMuseum => '⟦博物馆的门廊很安静···⟧';

  @override
  String get roamShortPark => '⟦树影里透下一点光···⟧';

  @override
  String get roamShortFood => '⟦小馆子里飘出饭菜香···⟧';

  @override
  String get roamShortBar => '⟦小酒馆的灯亮着··⟧';

  @override
  String get roamShortSweets => '⟦橱窗里的甜点很诱人···⟧';

  @override
  String get roamShortShop => '⟦小店门口摆着些小物···⟧';

  @override
  String get roamShortCulture => '⟦剧场门口贴着海报···⟧';

  @override
  String roamJournalTitle(String place) {
    return '⟦$place · 漫无目的地走了一会儿·······⟧';
  }

  @override
  String roamJournalOpening(String timeOfDay, String place) {
    return '⟦没有目的地，也没有要赶的路。$timeOfDay从$place出发，沿着小巷慢慢走。···············⟧';
  }

  @override
  String roamJournalClosing1(String place) {
    return '⟦原来不赶路的时候，$place会把细节还给你。········⟧';
  }

  @override
  String roamJournalClosing2(String timeOfDay) {
    return '⟦走着走着，$timeOfDay的风就慢了下来。········⟧';
  }

  @override
  String roamJournalClosing3(String weather) {
    return '⟦下次还想在$weather里这样走一段。·······⟧';
  }

  @override
  String get roamJournalClosing4 => '⟦不赶路的时候，连转角都变得温柔。······⟧';

  @override
  String get roamJournalNoEncounters => '⟦这次没有特别记下什么，只是慢慢走了一段。·······⟧';

  @override
  String get roamJournalHighlightsTitle => '⟦沿途路过·⟧';

  @override
  String roamJournalRouteDistance(String km) {
    return '⟦已漫游 $km 公里····⟧';
  }

  @override
  String roamJournalTotalDistance(String km, int count) {
    return '⟦已漫游 $km 公里 · 路过 $count 处·········⟧';
  }

  @override
  String roamJournalTicketTitle(String region) {
    return '⟦$region · 漫游·····⟧';
  }

  @override
  String get roamJournalTimeMorning => '⟦清晨·⟧';

  @override
  String get roamJournalTimeAfternoon => '⟦午后·⟧';

  @override
  String get roamJournalTimeEvening => '⟦傍晚·⟧';

  @override
  String get roamJournalTimeNight => '⟦夜里·⟧';

  @override
  String get roamJournalWeatherDefault => '⟦微风·⟧';

  @override
  String roamJournalEncounterCafe(String name) {
    return '⟦路过「$name」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。|路过「$name」，推门进去点了杯热咖啡，坐在窗边发了会儿呆。|路过「$name」，咖啡豆的香气一路跟着我走了好远。·································⟧';
  }

  @override
  String roamJournalEncounterBakery(String name) {
    return '⟦路过「$name」，刚出炉的面包香让人挪不动脚。|路过「$name」，买了一只可颂，边走边吃。|路过「$name」，橱窗里的面包还冒着热气。··························⟧';
  }

  @override
  String roamJournalEncounterBookshop(String name) {
    return '⟦路过「$name」，在门口翻了几页书，记下了下次要来的书名。|路过「$name」，旧书页的味道让人放慢了脚步。|路过「$name」，忍不住进去逛了一圈，出来时天光都软了。·······························⟧';
  }

  @override
  String roamJournalEncounterSight(String name) {
    return '⟦路过「$name」，站了一会儿，把眼前的风景记在心里。|路过「$name」，风把衣角吹起来，忍不住多看了两眼。|路过「$name」，光线正好，连呼吸都慢了下来。·····························⟧';
  }

  @override
  String roamJournalEncounterHeritage(String name) {
    return '⟦路过「$name」，抬头看了看老建筑的窗檐。|路过「$name」，墙上的光影让人停了停。|路过「$name」，想象着这里曾经的样子。························⟧';
  }

  @override
  String roamJournalEncounterMuseum(String name) {
    return '⟦路过「$name」，在门口看了看展讯，记下了下次要来的展览。|路过「$name」，石阶和门廊都透着安静。|路过「$name」，在台阶上坐了一会儿。···························⟧';
  }

  @override
  String roamJournalEncounterPark(String name) {
    return '⟦路过「$name」，树影落在小路上，走得很轻。|路过「$name」，在长椅上歇了歇脚。|路过「$name」，风里带着草木的味道。·······················⟧';
  }

  @override
  String roamJournalEncounterFood(String name) {
    return '⟦路过「$name」，饭菜的香气从窗口飘出来。|路过「$name」，门口的小黑板写着今日菜单。|路过「$name」，忍不住放慢了脚步。························⟧';
  }

  @override
  String roamJournalEncounterBar(String name) {
    return '⟦路过「$name」，门口的灯已经亮起来了。|路过「$name」，听见里面传来轻轻的笑声。|路过「$name」，记下了下次想来的时间。························⟧';
  }

  @override
  String roamJournalEncounterSweets(String name) {
    return '⟦路过「$name」，橱窗里的甜点让人停下脚步。|路过「$name」，买了一小块蛋糕，甜味留在舌尖。|路过「$name」，空气里都是奶油香。·························⟧';
  }

  @override
  String roamJournalEncounterShop(String name) {
    return '⟦路过「$name」，橱窗里的小物件让人看了好一会儿。|路过「$name」，推门进去逛了逛。|路过「$name」，门口的风铃响了一声。························⟧';
  }

  @override
  String roamJournalEncounterCulture(String name) {
    return '⟦路过「$name」，门口的海报写着今晚的演出。|路过「$name」，想象着幕布拉开的样子。|路过「$name」，在台阶上站了一会儿。························⟧';
  }

  @override
  String roamSettlementTitle(String place) {
    return '⟦$place · 漫游结算·····⟧';
  }

  @override
  String get roamSettlementSubtitle => '⟦漫游结算·⟧';

  @override
  String get roamSettlementEncounters => '⟦沿途路过·⟧';

  @override
  String roamSettlementEncounterCount(int count) {
    return '⟦路过 $count 处····⟧';
  }

  @override
  String get roamSettlementAgain => '⟦再漫游一次··⟧';

  @override
  String get roamSettlementViewJournal => '⟦查看手账·⟧';

  @override
  String get roamSettlementBackHome => '⟦返回首页·⟧';

  @override
  String get roamSettlementWalked => '⟦已漫游里程··⟧';

  @override
  String get roamSettlementFocus => '⟦专注时长·⟧';

  @override
  String get roamSettlementNoEncounters => '⟦这次没有特别记下什么，只是慢慢走了一段。·······⟧';

  @override
  String get roamSettlementJournalPreviewTitle => '⟦漫游手记·⟧';

  @override
  String roamSettlementShareText(String place, int count) {
    return '⟦我在$place漫无目的地走了一会儿，路过 $count 处风景。············⟧';
  }

  @override
  String roamSettlementPosterTitle(String place) {
    return '⟦在 $place 漫游····⟧';
  }

  @override
  String get roamSettlementPosterMeta => '⟦无目的地 · 沿真实街道漫游·····⟧';

  @override
  String roamSettlementPosterWalked(String km) {
    return '⟦已漫游 $km km····⟧';
  }

  @override
  String roamSettlementPosterEncounters(int count) {
    return '⟦路过 $count 处····⟧';
  }

  @override
  String roamSettlementPosterFocus(int minutes) {
    return '⟦专注 $minutes 分钟·····⟧';
  }

  @override
  String get journeyWhisperTitle => '⟦此刻在路上··⟧';

  @override
  String get journeyWhisperSummaryTitle => '⟦这一路·⟧';

  @override
  String get journeyWhisperSummaryEmpty => '⟦这一路还没有留下感受。····⟧';

  @override
  String get exploreWorldNowTitle => '⟦远方此刻·⟧';

  @override
  String get exploreWorldNowExpand => '⟦展开·⟧';

  @override
  String get exploreWorldNowCollapse => '⟦收起·⟧';

  @override
  String get exploreWorldNowEmpty => '⟦世界正在安静地运转。····⟧';

  @override
  String get worldNowSeasonTag => '⟦时令·⟧';

  @override
  String get worldNowLocalTime => '⟦当地时间·⟧';

  @override
  String get worldNowSourcePrefix => '⟦口径：·⟧';

  @override
  String get postcardEntry => '⟦世界明信片··⟧';

  @override
  String get postcardBackTitle => '⟦写给抵达时的自己···⟧';

  @override
  String get postcardBackHint => '⟦选一句想说的话，也可以自己写。·····⟧';

  @override
  String get postcardBackPlaceholder => '⟦写一句给此刻的自己…····⟧';

  @override
  String get postcardBackEmpty => '⟦不写也 ÓK··⟧';

  @override
  String get postcardBackShuffle => '⟦换一批·⟧';

  @override
  String get postcardSave => '⟦保存明信片··⟧';

  @override
  String get postcardShare => '⟦分享·⟧';

  @override
  String get postcardClose => '⟦关闭·⟧';

  @override
  String get postcardNotYet => '⟦这条路线的世界明信片会在下一次抵达时出现。·······⟧';

  @override
  String get postcardAlready => '⟦这次没有新的世界明信片，继续走，下一张正在路上。········⟧';

  @override
  String get postcardSeasonNote => '⟦时令 · 非实时···⟧';

  @override
  String get postcardStampValue => '⟦0.25°··⟧';

  @override
  String get postcardStampAlt => '⟦1 MÍÑ = 100 M·····⟧';

  @override
  String get postcardBackLabel => '⟦背面寄语·⟧';

  @override
  String get postcardWorldNowLabel => '⟦世界此刻·⟧';

  @override
  String get postcardSwitchToShare => '⟦分享卡·⟧';

  @override
  String get postcardSwitchToWorld => '⟦世界明信片··⟧';

  @override
  String get aspirationsTitle => '⟦心愿·⟧';

  @override
  String get aspirationsSubtitle => '⟦想去的地方 · 想做的事····⟧';

  @override
  String get aspirationsAdd => '⟦添加心愿·⟧';

  @override
  String get aspirationsEmpty => '⟦还没有心愿。写下一个想去的地方，或一件想做成的事。·········⟧';

  @override
  String get aspirationKindPlace => '⟦想去的地方··⟧';

  @override
  String get aspirationKindEvent => '⟦想做的事·⟧';

  @override
  String get aspirationPlaceLabel => '⟦地点·⟧';

  @override
  String get aspirationPlaceCustom => '⟦自定义名称··⟧';

  @override
  String get aspirationPlaceCustomHint => '⟦比如：外婆家的老槐树····⟧';

  @override
  String get aspirationEventTitleLabel => '⟦想做成什么··⟧';

  @override
  String get aspirationEventTitleHint => '⟦比如：跑完一次半马···⟧';

  @override
  String get aspirationTargetDateLabel => '⟦目标日期（可选）···⟧';

  @override
  String get aspirationTargetDateHint => '⟦ÝÝÝÝ-MM-DD····⟧';

  @override
  String get aspirationTargetKmLabel => '⟦目标里程 km（可选）····⟧';

  @override
  String get aspirationTargetFocusLabel => '⟦目标专注分钟（可选）····⟧';

  @override
  String get aspirationNoteLabel => '⟦备注（可选）··⟧';

  @override
  String get aspirationNoteHint => '⟦为什么想去 / 想做成····⟧';

  @override
  String get aspirationSave => '⟦保存心愿·⟧';

  @override
  String get aspirationEdit => '⟦编辑·⟧';

  @override
  String get aspirationDelete => '⟦删除·⟧';

  @override
  String get aspirationDeleteTitle => '⟦删除这个心愿？··⟧';

  @override
  String get aspirationDeleteMessage => '⟦删除后，为它记录的未来信也会一起删除。·······⟧';

  @override
  String get aspirationMarkAchieved => '⟦做到了·⟧';

  @override
  String get aspirationMarkArrived => '⟦已抵达·⟧';

  @override
  String aspirationAchievedPlace(String date) {
    return '⟦已抵达 · $date····⟧';
  }

  @override
  String aspirationAchievedEvent(String date) {
    return '⟦已做到 · $date····⟧';
  }

  @override
  String aspirationDaysPlace(int days, String km) {
    return '⟦距离去见你还有 $days 天 · 已为它走了 $km km···········⟧';
  }

  @override
  String aspirationDaysEvent(String title, int days, String hours) {
    return '⟦距离 $title 还有 $days 天 · 已为它专注了 $hours··············⟧';
  }

  @override
  String aspirationNoDateKm(String km) {
    return '⟦已为它走了 $km km·····⟧';
  }

  @override
  String aspirationNoDateFocus(String hours) {
    return '⟦已为它专注了 $hours·····⟧';
  }

  @override
  String aspirationDaysOnly(int days) {
    return '⟦还有 $days 天····⟧';
  }

  @override
  String get aspirationHomeTitle => '⟦心愿·⟧';

  @override
  String get aspirationHomeEmpty => '⟦写下一个想去的地方，或一件想做成的事······⟧';

  @override
  String get aspirationHomeOpen => '⟦查看心愿·⟧';

  @override
  String get aspirationFutureLetterLabel => '⟦写给做到那天的自己（可选）·····⟧';

  @override
  String get aspirationFutureLetterHint => '⟦做到那天，想对现在的自己说什么？······⟧';

  @override
  String get aspirationFutureLetterSealed => '⟦这封信已封存，做到那天才会打开。······⟧';

  @override
  String get aspirationFutureLetterEcho => '⟦这是你当时写下的···⟧';

  @override
  String get aspirationFutureLetterOpen => '⟦打开这封信··⟧';

  @override
  String get aspirationFutureLetterDelete => '⟦删除这封信··⟧';

  @override
  String get aspirationFutureLetterDeleteTitle => '⟦删除这封信？··⟧';

  @override
  String get aspirationFutureLetterDeleteMessage => '⟦删除后无法恢复。···⟧';

  @override
  String get aspirationFutureLetterSaved => '⟦信已封存，等做到那天再打开。·····⟧';

  @override
  String get aspirationSaved => '⟦心愿已保存··⟧';

  @override
  String get aspirationAchievedToast => '⟦又做到了一件想做的事····⟧';

  @override
  String get aspirationArrivedToast => '⟦抵达了想去的地方···⟧';

  @override
  String get futureLettersTitle => '⟦写给未来的自己··⟧';

  @override
  String get futureLettersEmpty => '⟦还没有写给未来的信。····⟧';

  @override
  String futureLetterLockedUntil(String date) {
    return '⟦$date 解锁···⟧';
  }

  @override
  String get futureLetterLocked => '⟦还没到打开的时候···⟧';

  @override
  String get futureLetterOpen => '⟦打开·⟧';

  @override
  String get futureLetterOpened => '⟦已读·⟧';

  @override
  String get futureLetterWriteTitle => '⟦写给做到那天的自己···⟧';

  @override
  String get futureLetterWriteHint => '⟦做到那天，想对现在的自己说什么？······⟧';

  @override
  String get futureLetterWriteSave => '⟦封存这封信··⟧';

  @override
  String get futureLetterWriteSaved => '⟦信已封存·⟧';

  @override
  String get futureLetterWriteEntry => '⟦写一句话给做到那天的自己····⟧';

  @override
  String get futureLetterWriteEntrySubtitle => '⟦封存后不可修改，做到那天再打开·····⟧';

  @override
  String get futureLetterWriteAction => '⟦写一封·⟧';

  @override
  String get futureLetterRouteLinked => '⟦写给这条路线完成时的自己····⟧';

  @override
  String get futureLetterDelete => '⟦删除·⟧';

  @override
  String get futureLetterDeleteTitle => '⟦删除这封信？··⟧';

  @override
  String get futureLetterDeleteMessage => '⟦删除后无法恢复。···⟧';

  @override
  String get futureLetterDeliverAtLabel => '⟦解锁日期（可选）···⟧';

  @override
  String get futureLetterDeliverAtHint => '⟦ÝÝÝÝ-MM-DD····⟧';

  @override
  String get futureLetterBodyLabel => '⟦信的内容·⟧';

  @override
  String get futureLetterBodyHint => '⟦写给做到那天的自己…····⟧';

  @override
  String get futureLetterBodyRequired => '⟦写点什么再封存吧···⟧';

  @override
  String get futureLetterTooLong => '⟦最多 200 字···⟧';

  @override
  String get futureLetterOpenedToast => '⟦这是你当时写下的···⟧';

  @override
  String get worldMailboxTitle => '⟦世界信箱·⟧';

  @override
  String worldMailboxSubtitle(int count) {
    return '⟦$count 张明信片····⟧';
  }

  @override
  String get worldMailboxEmpty => '⟦还没有收到世界明信片。完成一条路线，第一张就会寄到。·········⟧';

  @override
  String get worldMailboxFirstBadge => '⟦首次收到·⟧';

  @override
  String get worldMailboxFilterAll => '⟦全部·⟧';

  @override
  String get worldMailboxFilterPlace => '⟦地点·⟧';

  @override
  String get worldMailboxFilterSeason => '⟦季节·⟧';

  @override
  String get worldMailboxSeasonSpring => '⟦春⟧';

  @override
  String get worldMailboxSeasonSummer => '⟦夏⟧';

  @override
  String get worldMailboxSeasonAutumn => '⟦秋⟧';

  @override
  String get worldMailboxSeasonWinter => '⟦冬⟧';

  @override
  String get worldMailboxLandscape => '⟦横版 3:2··⟧';

  @override
  String get worldMailboxPortrait => '⟦竖版 3:4··⟧';

  @override
  String get worldMailboxDelete => '⟦删除明信片··⟧';

  @override
  String get worldMailboxDeleteTitle => '⟦删除这张明信片？···⟧';

  @override
  String get worldMailboxDeleteMessage => '⟦删除后无法恢复。···⟧';

  @override
  String get worldMailboxSaved => '⟦明信片已保存··⟧';

  @override
  String get worldMailboxNoteSaved => '⟦寄语已保存··⟧';

  @override
  String get worldMailboxBack => '⟦返回世界信箱··⟧';

  @override
  String get worldMailboxDetailTitle => '⟦世界明信片··⟧';

  @override
  String worldMailboxShareText(String place) {
    return '⟦我在 FóçúšTráíl 收到一张来自$place的世界明信片。············⟧';
  }

  @override
  String get worldMailboxAchievementFirst => '⟦收到第一张世界明信片····⟧';

  @override
  String get worldMailboxAchievementSeasons => '⟦集齐四季·⟧';

  @override
  String worldMailboxAchievementSeasonsProgress(int count) {
    return '⟦已收集 $count/4 个季节······⟧';
  }

  @override
  String get worldMailboxEntry => '⟦世界信箱·⟧';

  @override
  String get settlementJourneyWhispersTitle => '⟦这一路·⟧';

  @override
  String get settlementJourneyWhispersEmpty => '⟦这一路还没有留下感受。····⟧';

  @override
  String get settlementFutureLetterTitle => '⟦写给做到那天的自己···⟧';

  @override
  String get settlementFutureLetterEcho => '⟦这是你当时写下的···⟧';

  @override
  String get worldNowMonthlyTitle => '⟦世界时令志··⟧';

  @override
  String worldNowMonthlySubtitle(int month) {
    return '⟦$month 月 · 时令·····⟧';
  }

  @override
  String get worldNowMonthlyEmpty => '⟦这个月世界很安静。···⟧';

  @override
  String get journeyReportWorldEchoTitle => '⟦这段时间世界发生了什么····⟧';

  @override
  String get journeyReportWorldEchoEmpty => '⟦这段时间世界很安静。····⟧';

  @override
  String get postcardPickWhisper => '⟦选一条路途感受··⟧';

  @override
  String get postcardWhisperNone => '⟦不选·⟧';

  @override
  String get onboardingThreePanelDesk => '⟦书桌·⟧';

  @override
  String get onboardingThreePanelWindow => '⟦窗外·⟧';

  @override
  String get onboardingThreePanelEarth => '⟦地球·⟧';
}
