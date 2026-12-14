import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/journal_achievement_ids.dart';
import '../../domain/models/journal_models.dart';
import '../../domain/services/journal_store.dart';
import '../database/app_database.dart';

/// drift 上的旅记仓库。
///
/// 行内保留摘要列供排序/诊断，完整编辑数据以 tripSnapshotJson + elementsJson
/// + strokesJson 为准。读取时逐页隔离坏数据，避免单页 JSON 损坏拖垮整本手账。
class JournalRepository implements JournalStore {
  JournalRepository(this._db);

  static const String draftId = 'draft';
  static const int statsId = 1;

  final AppDatabase _db;

  @override
  Stream<JournalPageBatch> watchPages() =>
      _db.select(_db.journalPages).watch().map(_rowsToBatch);

  @override
  Future<JournalPageBatch> getPages() async =>
      _rowsToBatch(await _db.select(_db.journalPages).get());

  JournalPageBatch _rowsToBatch(List<JournalPageRow> rows) {
    final List<SavedJournalPage> pages = <SavedJournalPage>[];
    final List<String> corrupted = <String>[];
    for (final JournalPageRow row in rows) {
      try {
        pages.add(_pageFromRow(row));
      } on Object {
        corrupted.add(row.id);
      }
    }
    pages.sort((SavedJournalPage a, SavedJournalPage b) {
      final int byUpdated = b.updatedAt.compareTo(a.updatedAt);
      if (byUpdated != 0) return byUpdated;
      return b.id.compareTo(a.id);
    });
    return JournalPageBatch(pages: pages, corruptedPageIds: corrupted);
  }

  SavedJournalPage _pageFromRow(JournalPageRow row) {
    final TripData trip = _tripFromSnapshot(row.tripSnapshotJson);
    return SavedJournalPage(
      id: row.id,
      trip: trip,
      templateId: JournalTemplateId.fromWire(row.templateId),
      styleVariant: row.styleVariant,
      paperStyle: JournalPaperStyle.fromWire(row.paperStyle),
      fontStyle: JournalFontStyle.fromWire(row.fontStyle),
      elements: _elementsFromDb(row.elementsJson),
      strokes: _strokesFromDb(row.strokesJson),
      savedAt: _dateTimeFromMs(row.savedAtMs).toUtc().toIso8601String(),
      updatedAt: _dateTimeFromMs(row.updatedAtMs).toUtc().toIso8601String(),
    );
  }

  @override
  Future<SavedJournalPage> savePage(
    JournalEditorSnapshot editor, {
    String? pageId,
    DateTime? now,
  }) async {
    final DateTime timestamp = (now ?? DateTime.now()).toUtc();
    final int updatedMs = timestamp.millisecondsSinceEpoch;
    final String? id = pageId;
    int savedMs = updatedMs;
    if (id != null) {
      final JournalPageRow? existing = await (_db.select(
        _db.journalPages,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null) savedMs = existing.savedAtMs;
    }
    final String effectiveId = id ?? 'page-${timestamp.microsecondsSinceEpoch}';
    final SavedJournalPage page = SavedJournalPage(
      id: effectiveId,
      trip: editor.trip,
      templateId: editor.templateId,
      styleVariant: editor.styleVariant,
      paperStyle: editor.paperStyle,
      fontStyle: editor.fontStyle,
      elements: editor.elements,
      strokes: editor.strokes,
      savedAt: _dateTimeFromMs(savedMs).toUtc().toIso8601String(),
      updatedAt: timestamp.toIso8601String(),
    );
    await _db
        .into(_db.journalPages)
        .insertOnConflictUpdate(
          _pageCompanion(page, savedMs: savedMs, updatedMs: updatedMs),
        );
    return page;
  }

  JournalPagesCompanion _pageCompanion(
    SavedJournalPage page, {
    required int savedMs,
    required int updatedMs,
  }) => JournalPagesCompanion.insert(
    id: page.id,
    tripId: page.tripId,
    tripTitle: page.tripTitle,
    location: page.location,
    dateLabel: page.dateLabel,
    templateId: page.templateId.wire,
    styleVariant: Value<int>(page.styleVariant),
    tripSnapshotJson: Value<String>(jsonEncode(page.trip.toJson())),
    paperStyle: page.paperStyle.wire,
    fontStyle: page.fontStyle.wire,
    elementsJson: jsonEncode(
      page.elements.map((JournalElement e) => e.toJson()).toList(),
    ),
    strokesJson: jsonEncode(
      page.strokes.map((JournalBrushStroke e) => e.toJson()).toList(),
    ),
    savedAtMs: savedMs,
    updatedAtMs: updatedMs,
  );

  @override
  Future<void> deletePage(String pageId) =>
      (_db.delete(_db.journalPages)..where((t) => t.id.equals(pageId))).go();

  @override
  Future<JournalDraft?> getDraft() async {
    final JournalDraftRow? row = await (_db.select(
      _db.journalDraft,
    )..where((t) => t.id.equals(draftId))).getSingleOrNull();
    if (row == null) return null;
    try {
      return _draftFromRow(row);
    } on Object {
      // 草稿损坏时等同于没有可恢复草稿；保留行由下一次保存覆盖。
      return null;
    }
  }

  @override
  Stream<JournalDraft?> watchDraft() => _db
      .select(_db.journalDraft)
      .watchSingleOrNull()
      .map((JournalDraftRow? row) {
        if (row == null) return null;
        try {
          return _draftFromRow(row);
        } on Object {
          return null;
        }
      });

  JournalDraft _draftFromRow(JournalDraftRow row) {
    final TripData trip = _tripFromSnapshot(row.tripSnapshotJson);
    return JournalDraft(
      editor: JournalEditorSnapshot(
        trip: trip,
        templateId: JournalTemplateId.fromWire(row.templateId),
        styleVariant: row.styleVariant,
        paperStyle: JournalPaperStyle.fromWire(row.paperStyle),
        fontStyle: JournalFontStyle.fromWire(row.fontStyle),
        elements: _elementsFromDb(row.elementsJson),
        strokes: _strokesFromDb(row.strokesJson),
      ),
      editingPageId: row.editingPageId,
      isDirty: row.isDirty,
      updatedAt: _dateTimeFromMs(row.savedAtMs),
    );
  }

  @override
  Future<void> saveDraft(JournalDraft draft) async {
    final JournalEditorSnapshot editor = draft.editor;
    final int nowMs = draft.updatedAt.toUtc().millisecondsSinceEpoch;
    await _db
        .into(_db.journalDraft)
        .insertOnConflictUpdate(
          JournalDraftCompanion.insert(
            id: draftId,
            editingPageId: Value<String?>(draft.editingPageId),
            isDirty: Value<bool>(draft.isDirty),
            tripId: editor.tripId,
            tripSnapshotJson: Value<String>(jsonEncode(editor.trip.toJson())),
            templateId: editor.templateId.wire,
            styleVariant: editor.styleVariant,
            paperStyle: editor.paperStyle.wire,
            fontStyle: editor.fontStyle.wire,
            elementsJson: jsonEncode(
              editor.elements.map((JournalElement e) => e.toJson()).toList(),
            ),
            strokesJson: jsonEncode(
              editor.strokes.map((JournalBrushStroke e) => e.toJson()).toList(),
            ),
            savedAtMs: nowMs,
          ),
        );
  }

  @override
  Future<void> clearDraft() =>
      (_db.delete(_db.journalDraft)..where((t) => t.id.equals(draftId))).go();

  @override
  Stream<JournalCreativeStats> watchCreativeStats() => _db
      .select(_db.journalCreativeStats)
      .watch()
      .asyncMap((_) => getCreativeStats());

  @override
  Future<JournalCreativeStats> getCreativeStats() async {
    final JournalCreativeStatsRow? row = await (_db.select(
      _db.journalCreativeStats,
    )..where((t) => t.id.equals(statsId))).getSingleOrNull();
    if (row == null) return const JournalCreativeStats();
    List<JournalTemplateId> used = <JournalTemplateId>[];
    try {
      final Object? raw = jsonDecode(row.usedTemplateIdsJson);
      if (raw is List) {
        used = raw
            .whereType<String>()
            .map(JournalTemplateId.fromWire)
            .toSet()
            .toList(growable: false);
      }
    } on Object {
      // 模板累计损坏不影响其他创作计数。
    }
    return JournalCreativeStats(
      remixCount: row.remixCount,
      usedTemplates: used,
      strokeCountTotal: row.strokeCountTotal,
      stickerAddCount: row.stickerAddCount,
      frameChangeCount: row.frameChangeCount,
      exportCount: row.exportCount,
    );
  }

  Future<void> _ensureStatsRow() async {
    await _db
        .into(_db.journalCreativeStats)
        .insert(
          const JournalCreativeStatsCompanion(id: Value<int>(statsId)),
          mode: InsertMode.insertOrIgnore,
        );
  }

  @override
  Future<void> recordTemplateUsed(
    JournalTemplateId template, {
    required bool remix,
  }) async {
    await _db.transaction(() async {
      await _ensureStatsRow();
      final JournalCreativeStats current = await getCreativeStats();
      final Set<JournalTemplateId> used = current.usedTemplates.toSet()
        ..add(template);
      await (_db.update(
        _db.journalCreativeStats,
      )..where((t) => t.id.equals(statsId))).write(
        JournalCreativeStatsCompanion(
          remixCount: Value<int>(current.remixCount + (remix ? 1 : 0)),
          usedTemplateIdsJson: Value<String>(
            jsonEncode(used.map((JournalTemplateId e) => e.wire).toList()),
          ),
        ),
      );
    });
  }

  @override
  Future<void> recordCreativeEvent(JournalCreativeEvent event) async {
    await _db.transaction(() async {
      await _ensureStatsRow();
      final JournalCreativeStats current = await getCreativeStats();
      await (_db.update(
        _db.journalCreativeStats,
      )..where((t) => t.id.equals(statsId))).write(switch (event) {
        JournalCreativeEvent.stroke => JournalCreativeStatsCompanion(
          strokeCountTotal: Value<int>(current.strokeCountTotal + 1),
        ),
        JournalCreativeEvent.sticker => JournalCreativeStatsCompanion(
          stickerAddCount: Value<int>(current.stickerAddCount + 1),
        ),
        JournalCreativeEvent.frame => JournalCreativeStatsCompanion(
          frameChangeCount: Value<int>(current.frameChangeCount + 1),
        ),
        JournalCreativeEvent.export => JournalCreativeStatsCompanion(
          exportCount: Value<int>(current.exportCount + 1),
        ),
      });
    });
  }

  @override
  Stream<Map<String, DateTime>> watchClaimedAchievements() =>
      _db.select(_db.journalClaimedAchievements).watch().map(_claimedRowsToMap);

  @override
  Future<Map<String, DateTime>> getClaimedAchievements() async =>
      _claimedRowsToMap(await _db.select(_db.journalClaimedAchievements).get());

  Map<String, DateTime> _claimedRowsToMap(
    List<JournalClaimedAchievementRow> rows,
  ) => <String, DateTime>{
    for (final JournalClaimedAchievementRow row in rows)
      if (kJournalAchievementIdSet.contains(row.achievementId))
        row.achievementId: _dateTimeFromMs(row.claimedAtMs).toUtc(),
  };

  @override
  Future<bool> claimAchievement(
    String achievementId, {
    DateTime? claimedAt,
  }) async {
    if (!kJournalAchievementIdSet.contains(achievementId)) {
      throw ArgumentError.value(
        achievementId,
        'achievementId',
        '未知成就 ID', // i18n-ignore: 内部异常消息，数据层不面向终端用户
      );
    }
    final DateTime at = (claimedAt ?? DateTime.now()).toUtc();
    await _db
        .into(_db.journalClaimedAchievements)
        .insert(
          JournalClaimedAchievementsCompanion.insert(
            achievementId: achievementId,
            claimedAtMs: at.millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final JournalClaimedAchievementRow? row = await (_db.select(
      _db.journalClaimedAchievements,
    )..where((t) => t.achievementId.equals(achievementId))).getSingleOrNull();
    return row?.claimedAtMs == at.millisecondsSinceEpoch;
  }

  @override
  Future<void> clearAll() async {
    await _db.transaction(() async {
      await _db.delete(_db.journalPages).go();
      await _db.delete(_db.journalDraft).go();
      await _db.delete(_db.journalClaimedAchievements).go();
      await _db.delete(_db.journalCreativeStats).go();
    });
  }

  static List<JournalElement> _elementsFromDb(String raw) {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('elementsJson 不是数组'); // i18n-ignore
    }
    return journalElementsFromJson(decoded);
  }

  static List<JournalBrushStroke> _strokesFromDb(String raw) {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('strokesJson 不是数组'); // i18n-ignore
    }
    return journalStrokesFromJson(decoded);
  }

  static TripData _tripFromSnapshot(String? raw) {
    if (raw == null || raw.isEmpty) {
      throw const FormatException('缺少完整 TripData 快照'); // i18n-ignore
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return TripData.fromJson(decoded);
    if (decoded is Map) {
      return TripData.fromJson(Map<String, dynamic>.from(decoded));
    }
    throw const FormatException('TripData 快照不是对象'); // i18n-ignore
  }

  static DateTime _dateTimeFromMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
