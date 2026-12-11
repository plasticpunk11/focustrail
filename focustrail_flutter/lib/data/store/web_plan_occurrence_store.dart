import 'dart:async';

import '../../domain/models/plan_occurrence_override.dart';
import '../../domain/services/plan_occurrence_store.dart';

/// Web 预览使用的内存例外存储；刷新后重置。
class WebPlanOccurrenceStore implements PlanOccurrenceStore {
  final List<PlanOccurrenceOverride> _items = <PlanOccurrenceOverride>[];
  final StreamController<List<PlanOccurrenceOverride>> _controller =
      StreamController<List<PlanOccurrenceOverride>>.broadcast();

  void _emit() {
    _controller.add(List<PlanOccurrenceOverride>.unmodifiable(_items));
  }

  @override
  Stream<List<PlanOccurrenceOverride>> watchAll() async* {
    yield List<PlanOccurrenceOverride>.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<void> upsert(PlanOccurrenceOverride override) async {
    final int index = _items.indexWhere(
      (PlanOccurrenceOverride o) =>
          o.itemId == override.itemId &&
          o.originalDate == override.originalDate,
    );
    if (index < 0) {
      _items.add(override);
    } else {
      _items[index] = override;
    }
    _emit();
  }

  @override
  Future<void> delete(String itemId, String originalDate) async {
    _items.removeWhere(
      (PlanOccurrenceOverride o) =>
          o.itemId == itemId && o.originalDate == originalDate,
    );
    _emit();
  }

  @override
  Future<void> deleteForItem(String itemId) async {
    _items.removeWhere((PlanOccurrenceOverride o) => o.itemId == itemId);
    _emit();
  }

  @override
  Future<void> deleteAll() async {
    _items.clear();
    _emit();
  }

  Future<List<PlanOccurrenceOverride>> snapshot() async =>
      List<PlanOccurrenceOverride>.unmodifiable(_items);

  Future<void> reassignTag(String fromTagId, String fallbackTagId) async {
    for (int i = 0; i < _items.length; i += 1) {
      if (_items[i].tagId == fromTagId) {
        _items[i] = _items[i].copyWith(tagId: fallbackTagId);
      }
    }
    _emit();
  }
}
