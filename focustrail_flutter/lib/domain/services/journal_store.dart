import '../models/journal_models.dart';

/// 可累计的创作行为。导出只在真正成功后记录。
enum JournalCreativeEvent { stroke, sticker, frame, export }

/// 旅记持久化边界。IO 使用 drift，Web 预览使用内存实现。
abstract interface class JournalStore {
  Stream<JournalPageBatch> watchPages();

  Future<JournalPageBatch> getPages();

  Future<JournalDraft?> getDraft();

  Stream<JournalDraft?> watchDraft();

  Future<void> saveDraft(JournalDraft draft);

  Future<void> clearDraft();

  /// 新建或更新页面；更新时保留原 savedAt，并刷新 updatedAt。
  Future<SavedJournalPage> savePage(
    JournalEditorSnapshot editor, {
    String? pageId,
    DateTime? now,
  });

  Future<void> deletePage(String pageId);

  Stream<JournalCreativeStats> watchCreativeStats();

  Future<JournalCreativeStats> getCreativeStats();

  Future<void> recordTemplateUsed(
    JournalTemplateId template, {
    required bool remix,
  });

  Future<void> recordCreativeEvent(JournalCreativeEvent event);

  Stream<Map<String, DateTime>> watchClaimedAchievements();

  Future<Map<String, DateTime>> getClaimedAchievements();

  /// 合法 ID 才能写入；已存在时保留首次领取时间并返回 false。
  Future<bool> claimAchievement(String achievementId, {DateTime? claimedAt});

  Future<void> clearAll();
}
