import '../../../../shared/painting/party_poster_painter.dart';

class PartySettleSummary {
  const PartySettleSummary({
    required this.posterMembers,
    required this.rows,
    required this.teamTotalMeters,
    required this.partnerCount,
    required this.progressPct,
    required this.avgFocusMinutes,
  });

  final List<PartyPosterMember> posterMembers;
  final List<PartyMemberRowData> rows;
  final double teamTotalMeters;
  final int partnerCount;
  final double progressPct;
  final int avgFocusMinutes;
}

class PartyMemberRowData {
  const PartyMemberRowData({
    required this.nickname,
    required this.subtitle,
    required this.avatarId,
    required this.isSelf,
    required this.runMeters,
  });

  final String nickname;
  final String subtitle;
  final String avatarId;
  final bool isSelf;
  final double runMeters;
}
