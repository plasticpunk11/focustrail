import '../models/plan_occurrence_override.dart';

/// 单次日程例外的持久化契约（IO Drift / Web 内存）。
abstract interface class PlanOccurrenceStore {
  Stream<List<PlanOccurrenceOverride>> watchAll();

  Future<void> upsert(PlanOccurrenceOverride override);

  Future<void> delete(String itemId, String originalDate);

  Future<void> deleteForItem(String itemId);

  Future<void> deleteAll();
}
