import 'dart:async';

import '../../domain/models/journal_achievement_ids.dart';
import '../../domain/models/journal_models.dart';
import '../../domain/services/journal_store.dart';

/// Web 预览用的内存旅记仓库。刷新即失，与现有 Web FocusStore 口径一致。
class WebMemoryJournalStore implements JournalStore {
  final Map<String, SavedJournalPage> _pages = <String, SavedJournalPage>{};
  final Map<String, DateTime> _claimed = <String, DateTime>{};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  JournalDraft? _draft;
  JournalCreativeStats _stats = const JournalCreativeStats();

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Stream<JournalPageBatch> watchPages() async* {
    yield await getPages();
    await for (final void _ in _changes.stream) {
      yield await getPages();
    }
  }

  @override
  Future<JournalPageBatch> getPages() async {
    final List<SavedJournalPage> pages = _pages.values.toList()
      ..sort((SavedJournalPage a, SavedJournalPage b) {
        final int byUpdated = b.updatedAt.compareTo(a.updatedAt);
        return byUpdated != 0 ? byUpdated : b.id.compareTo(a.id);
      });
    return JournalPageBatch(pages: pages);
  }

  @override
  Future<JournalDraft?> getDraft() async => _draft;

  @override
  Stream<JournalDraft?> watchDraft() async* {
    yield _draft;
    await for (final void _ in _changes.stream) {
      yield _draft;
    }
  }

  @override
  Future<void> saveDraft(JournalDraft draft) async {
    _draft = draft;
    _notify();
  }

  @override
  Future<void> clearDraft() async {
    _draft = null;
    _notify();
  }

  @override
  Future<SavedJournalPage> savePage(
    JournalEditorSnapshot editor, {
    String? pageId,
    DateTime? now,
  }) async {
    final DateTime timestamp = (now ?? DateTime.now()).toUtc();
    final String? id = pageId;
    final SavedJournalPage? existing = id == null ? null : _pages[id];
    final SavedJournalPage page = SavedJournalPage(
      id: id ?? 'page-${timestamp.microsecondsSinceEpoch}',
      trip: editor.trip,
      templateId: editor.templateId,
      styleVariant: editor.styleVariant,
      paperStyle: editor.paperStyle,
      fontStyle: editor.fontStyle,
      elements: editor.elements,
      strokes: editor.strokes,
      savedAt: existing?.savedAt ?? timestamp.toIso8601String(),
      updatedAt: timestamp.toIso8601String(),
    );
    _pages[page.id] = page;
    _notify();
    return page;
  }

  @override
  Future<void> deletePage(String pageId) async {
    _pages.remove(pageId);
    _notify();
  }

  @override
  Stream<JournalCreativeStats> watchCreativeStats() async* {
    yield _stats;
    await for (final void _ in _changes.stream) {
      yield _stats;
    }
  }

  @override
  Future<JournalCreativeStats> getCreativeStats() async => _stats;

  @override
  Future<void> recordTemplateUsed(
    JournalTemplateId template, {
    required bool remix,
  }) async {
    _stats = _stats.copyWith(
      remixCount: _stats.remixCount + (remix ? 1 : 0),
      usedTemplates: <JournalTemplateId>{
        ..._stats.usedTemplates,
        template,
      }.toList(growable: false),
    );
    _notify();
  }

  @override
  Future<void> recordCreativeEvent(JournalCreativeEvent event) async {
    _stats = switch (event) {
      JournalCreativeEvent.stroke => _stats.copyWith(
        strokeCountTotal: _stats.strokeCountTotal + 1,
      ),
      JournalCreativeEvent.sticker => _stats.copyWith(
        stickerAddCount: _stats.stickerAddCount + 1,
      ),
      JournalCreativeEvent.frame => _stats.copyWith(
        frameChangeCount: _stats.frameChangeCount + 1,
      ),
      JournalCreativeEvent.export => _stats.copyWith(
        exportCount: _stats.exportCount + 1,
      ),
    };
    _notify();
  }

  @override
  Stream<Map<String, DateTime>> watchClaimedAchievements() async* {
    yield _claimed;
    await for (final void _ in _changes.stream) {
      yield Map<String, DateTime>.unmodifiable(_claimed);
    }
  }

  @override
  Future<Map<String, DateTime>> getClaimedAchievements() async =>
      Map<String, DateTime>.unmodifiable(_claimed);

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
    if (_claimed.containsKey(achievementId)) return false;
    _claimed[achievementId] = (claimedAt ?? DateTime.now()).toUtc();
    _notify();
    return true;
  }

  @override
  Future<void> clearAll() async {
    _pages.clear();
    _claimed.clear();
    _draft = null;
    _stats = const JournalCreativeStats();
    _notify();
  }
}
