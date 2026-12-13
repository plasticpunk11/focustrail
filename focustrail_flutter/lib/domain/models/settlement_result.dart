import 'equality.dart';
import 'focus_session.dart';
import 'journal_entry.dart';
import 'milestone.dart';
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
      other.overflowMeters == overflowMeters;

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
  ]);
}
