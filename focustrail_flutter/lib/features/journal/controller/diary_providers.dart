import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/diary.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/roam_catalog.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/services/diary_composer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_journal_copy_l10n.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import 'journal_mock_controller.dart';

/// 旅记日记本 / 明信片派生 Provider（读时派生，不落库、不写库）。
///
/// 聚合、排序、分组、明信片生成全部在 `domain/services` 的纯函数里完成；
/// 本文件只负责把数据层 Provider 与当前语言文案适配接起来。
/// 依赖入口：`lib/data/providers.dart`（sessions / roamSessions / catalog /
/// roamCatalog / catalogLocale）。

/// 当前语言的内容文案（与 `catalogProvider` 同一套 locale 解析规则）。
AppLocalizations _l10n(Ref ref) => lookupAppLocalizations(
  ref.watch(catalogLocaleProvider) ?? const ui.Locale('zh'),
);

/// 全部日记与明信片（`endedAt` 倒序；同路线「第 N 次来」已编号）。
///
/// - 目录尚未就绪（加载中或失败）时返回 [DiaryBook.empty]，由 UI 通过
///   [diaryLoadingProvider] / [diaryErrorProvider] 区分加载与失败；
/// - 任一数据源缺失只影响对应部分（局部失败不整页空白）；
/// - 切换内容语言时随 `catalogProvider` / `catalogLocaleProvider` 重建。
final Provider<DiaryBook> diaryBookProvider = Provider<DiaryBook>((ref) {
  final AppLocalizations l10n = _l10n(ref);
  final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
  final List<FocusSession> sessions =
      ref.watch(diarySessionsProvider).valueOrNull ?? const <FocusSession>[];
  final List<RoamSession> roamSessions =
      ref.watch(roamSessionsProvider).valueOrNull ?? const <RoamSession>[];
  final RoamCatalog? roamCatalog = ref.watch(roamCatalogProvider).valueOrNull;
  if (catalog == null) return DiaryBook.empty;
  final List<FocusTag> focusTags =
      ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
  final Map<String, FocusTag> tagsById = <String, FocusTag>{
    for (final FocusTag tag in focusTags) tag.id: tag,
  };
  return buildDiaryBook(
    sessions: sessions,
    roamSessions: roamSessions,
    catalog: catalog,
    roamCopy: roamJournalCopy(l10n),
    roamCatalog: roamCatalog,
    focusTagFor: (String? tagId) {
      final FocusTag? tag = tagId == null ? null : tagsById[tagId];
      if (tag == null) return null;
      return DiaryFocusTag(id: tag.id, name: tag.name, colorKey: tag.colorKey);
    },
    roamLabel: (RoamSession session) {
      final RoamPlace? place = roamCatalog?.placeById(session.placeId);
      if (place == null) {
        return DiaryPlaceLabel(name: session.placeId, region: '');
      }
      final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);
      return DiaryPlaceLabel(name: copy.name, region: copy.region);
    },
  );
});

/// `dateKey → 当天日记`（`endedAt` 倒序；时间流 / 日历索引）。
final Provider<Map<String, List<DiaryEntry>>> diaryByDateProvider =
    Provider<Map<String, List<DiaryEntry>>>((ref) {
      return ref.watch(diaryBookProvider).byDate;
    });

/// 全部明信片（日期倒序，同会话内路过在前）。
final Provider<List<DiaryPostcard>> diaryPostcardsProvider =
    Provider<List<DiaryPostcard>>((ref) {
      return ref.watch(diaryBookProvider).postcards;
    });

bool _awaitingFirstValue(AsyncValue<Object?> value) =>
    value.isLoading && !value.hasValue;

/// 派生所需数据源是否仍在等首值（加载态；已有旧值的刷新不算）。
final Provider<bool> diaryLoadingProvider = Provider<bool>((ref) {
  return _awaitingFirstValue(ref.watch(catalogProvider)) ||
      _awaitingFirstValue(ref.watch(diarySessionsProvider)) ||
      _awaitingFirstValue(ref.watch(roamSessionsProvider));
});

/// 派生所依赖数据源的第一个加载错误（加载中或无错误返回 null）。
final Provider<Object?> diaryErrorProvider = Provider<Object?>((ref) {
  final AsyncValue<TrailCatalog> catalog = ref.watch(catalogProvider);
  if (catalog.hasError) return catalog.error;
  final AsyncValue<List<FocusSession>> sessions = ref.watch(
    diarySessionsProvider,
  );
  if (sessions.hasError) return sessions.error;
  final AsyncValue<List<RoamSession>> roamSessions = ref.watch(
    roamSessionsProvider,
  );
  if (roamSessions.hasError) return roamSessions.error;
  return null;
});
