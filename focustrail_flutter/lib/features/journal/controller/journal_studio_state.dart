import '../../../domain/models/journal_models.dart';

/// 成就护照「去使用」奖励目标（创作台下线后仅保留该类型供成就页引用）。
class JournalRewardTarget {
  const JournalRewardTarget.paper(this.paper) : doodle = null;
  const JournalRewardTarget.doodle(this.doodle) : paper = null;

  final JournalPaperStyle? paper;
  final JournalDoodleKind? doodle;
}
