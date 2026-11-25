import 'equality.dart';
import 'journal_entry.dart';
import 'trip_photo.dart';

/// 一次「拾光」：同一地点、同一时刻拍下的一张照片与一段手记。
///
/// 这是结算页使用的运行时视图，不落库；数据库仍分别保存 [JournalEntry]
/// 与 [TripPhoto]，通过 `sessionId + momentIndex` 关联。
class TrailMoment {
  const TrailMoment({
    required this.momentIndex,
    required this.routeId,
    required this.sessionId,
    required this.placeLabel,
    required this.elevationM,
    required this.timeLabel,
    required this.photo,
    required this.journal,
    this.isFirst = false,
  });

  final int momentIndex;
  final String routeId;
  final String sessionId;
  final String placeLabel;
  final double elevationM;
  final String timeLabel;
  final TripPhoto photo;
  final JournalEntry journal;

  /// 是否作为结算页「今日一页」的首图。
  final bool isFirst;

  @override
  bool operator ==(Object other) =>
      other is TrailMoment &&
      other.momentIndex == momentIndex &&
      other.routeId == routeId &&
      other.sessionId == sessionId &&
      other.placeLabel == placeLabel &&
      other.elevationM == elevationM &&
      other.timeLabel == timeLabel &&
      other.photo == photo &&
      other.journal == journal &&
      other.isFirst == isFirst;

  @override
  int get hashCode => deepHash(<Object?>[
    momentIndex,
    routeId,
    sessionId,
    placeLabel,
    elevationM,
    timeLabel,
    photo,
    journal,
    isFirst,
  ]);
}
