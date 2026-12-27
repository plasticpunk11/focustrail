import 'equality.dart';
import 'focus_session.dart';
import 'journal_entry.dart';
import 'journey_whisper.dart';
import 'milestone.dart';
import 'roam_session.dart';
import 'route.dart';
import 'trip_photo.dart';

/// 一次专注结算的完整结果（UI 结算页数据源）。
class SettlementResult {
  const SettlementResult({
    required this.session,
    required this.route,
    required this.prevWalkedMeters,
    required this.newWalkedMeters,
    required this.newlyHitMilestones,
    required this.newlyGeneratedJournals,
    required this.newlyCapturedPhotos,
    required this.justFinished,
    required this.overflowMeters,
    this.roamSession,
    this.journeyWhispers = const <JourneyWhisper>[],
  });

  final FocusSession session;
  final Route route;
  final double prevWalkedMeters;
  final double newWalkedMeters;
  final List<Milestone> newlyHitMilestones;
  final List<JournalEntry> newlyGeneratedJournals;
  final List<TripPhoto> newlyCapturedPhotos;
  final bool justFinished;
  final double overflowMeters;

  /// 漫游结算时写入的 `roam_sessions` 记录（M4 结算/手账/统计消费）。
  final RoamSession? roamSession;

  /// 本次专注出现的「此刻在路上」第一人称感受（结算「这一路」/ 明信片消费）。
  final List<JourneyWhisper> journeyWhispers;

  @override
  bool operator ==(Object other) =>
      other is SettlementResult &&
      other.session == session &&
      other.route == route &&
      other.prevWalkedMeters == prevWalkedMeters &&
      other.newWalkedMeters == newWalkedMeters &&
      deepListEquals<Milestone>(other.newlyHitMilestones, newlyHitMilestones) &&
      deepListEquals<JournalEntry>(
        other.newlyGeneratedJournals,
        newlyGeneratedJournals,
      ) &&
      deepListEquals<TripPhoto>(
        other.newlyCapturedPhotos,
        newlyCapturedPhotos,
      ) &&
      other.justFinished == justFinished &&
      other.overflowMeters == overflowMeters &&
      other.roamSession == roamSession &&
      deepListEquals<JourneyWhisper>(other.journeyWhispers, journeyWhispers);

  @override
  int get hashCode => deepHash(<Object?>[
    session,
    route,
    prevWalkedMeters,
    newWalkedMeters,
    newlyHitMilestones,
    newlyGeneratedJournals,
    newlyCapturedPhotos,
    justFinished,
    overflowMeters,
    roamSession,
    journeyWhispers,
  ]);
}
