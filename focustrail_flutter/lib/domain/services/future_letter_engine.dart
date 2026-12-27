import '../models/future_letter.dart';
import 'aspiration_engine.dart';

/// 未来信投递条件（纯 Dart、确定性）。
class FutureLetterEngine {
  const FutureLetterEngine();

  /// 是否可解锁阅读：
  /// - 已打开过的信不再重复投递；
  /// - 挂在心愿上的信：心愿达成时解锁；
  /// - 无归属信：按自设 `deliverAt` 日期解锁（未设日期则随时可读）。
  bool isDeliverable(
    FutureLetter letter, {
    required bool aspirationAchieved,
    required DateTime now,
  }) {
    if (letter.isOpened) return false;
    if (letter.aspirationId != null) return aspirationAchieved;
    final DateTime? deliverAt = AspirationEngine.parseDate(letter.deliverAt);
    if (deliverAt == null) return true;
    final DateTime today = DateTime(now.year, now.month, now.day);
    return !today.isBefore(deliverAt);
  }

  List<FutureLetter> deliverableLetters(
    List<FutureLetter> letters, {
    required bool Function(String aspirationId) isAspirationAchieved,
    required DateTime now,
  }) => letters
      .where(
        (FutureLetter letter) => isDeliverable(
          letter,
          aspirationAchieved:
              letter.aspirationId != null &&
              isAspirationAchieved(letter.aspirationId!),
          now: now,
        ),
      )
      .toList(growable: false);
}
