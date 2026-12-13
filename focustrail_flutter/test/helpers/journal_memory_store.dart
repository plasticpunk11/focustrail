import 'dart:async';

import 'package:focustrail_flutter/data/store/web_memory_journal_store.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_store.dart';

/// 测试仓库：默认使用与 Web 预览相同的内存实现，并允许注入写入失败。
class MemoryJournalStore implements JournalStore {
  final WebMemoryJournalStore _delegate = WebMemoryJournalStore();
  bool failDrafts = false;
  bool failSaves = false;
  int exportWrites = 0;
  Completer<void>? saveGate;
  Completer<void>? draftGate;
  Completer<void>? draftEntered;
  int draftWrites = 0;

  @override
  Future<bool> claimAchievement(String id, {DateTime? claimedAt}) =>
      _delegate.claimAchievement(id, claimedAt: claimedAt);

  @override
  Future<void> clearAll() => _delegate.clearAll();

  @override
  Future<void> clearDraft() => _delegate.clearDraft();

  @override
  Future<void> deletePage(String pageId) => _delegate.deletePage(pageId);

  @override
  Future<Map<String, DateTime>> getClaimedAchievements() =>
      _delegate.getClaimedAchievements();

  @override
  Future<JournalCreativeStats> getCreativeStats() =>
      _delegate.getCreativeStats();

  @override
  Future<JournalDraft?> getDraft() => _delegate.getDraft();

  @override
  Future<JournalPageBatch> getPages() => _delegate.getPages();

  @override
  Future<void> recordCreativeEvent(JournalCreativeEvent event) {
    if (event == JournalCreativeEvent.export) exportWrites++;
    return _delegate.recordCreativeEvent(event);
  }

  @override
  Future<void> recordTemplateUsed(
    JournalTemplateId template, {
    required bool remix,
  }) => _delegate.recordTemplateUsed(template, remix: remix);

  @override
  Future<SavedJournalPage> savePage(
    JournalEditorSnapshot editor, {
    String? pageId,
    DateTime? now,
  }) async {
    if (failSaves) throw StateError('injected save failure');
    final Completer<void>? gate = saveGate;
    if (gate != null) await gate.future;
    return _delegate.savePage(editor, pageId: pageId, now: now);
  }

  @override
  Future<void> saveDraft(JournalDraft draft) async {
    draftWrites++;
    draftEntered?.complete();
    draftEntered = null;
    final Completer<void>? gate = draftGate;
    if (gate != null) {
      draftGate = null;
      await gate.future;
    }
    if (failDrafts) throw StateError('injected draft failure');
    await _delegate.saveDraft(draft);
  }

  @override
  Stream<Map<String, DateTime>> watchClaimedAchievements() =>
      _delegate.watchClaimedAchievements();

  @override
  Stream<JournalCreativeStats> watchCreativeStats() =>
      _delegate.watchCreativeStats();

  @override
  Stream<JournalDraft?> watchDraft() => _delegate.watchDraft();

  @override
  Stream<JournalPageBatch> watchPages() => _delegate.watchPages();
}
