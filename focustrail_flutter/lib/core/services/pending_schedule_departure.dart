import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 一次「从课表条目出发」的预填信息：选好路线后，出发配置据此预填时长与标签。
class PendingScheduleDeparture {
  const PendingScheduleDeparture({
    required this.blockId,
    required this.durationMinutes,
    required this.tagId,
    required this.createdAt,
  });

  final String blockId;
  final int durationMinutes;
  final String? tagId;
  final DateTime createdAt;

  /// 超过 10 分钟的预填视为过期，避免误用到后续普通出发。
  bool isFresh(DateTime now) =>
      now.difference(createdAt) < const Duration(minutes: 10);
}

/// 待消费的出发预填（null 表示无）。
final StateProvider<PendingScheduleDeparture?>
pendingScheduleDepartureProvider =
    StateProvider<PendingScheduleDeparture?>((ref) => null);