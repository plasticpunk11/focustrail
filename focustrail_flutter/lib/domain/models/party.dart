import 'enums.dart';
import 'equality.dart';

/// 一场结伴徒步所处的阶段。
/// 房间阶段：等待 → 进行中 → 已结束。
///
/// 倒计时是等待厅的 UI 局部状态，不是房间阶段；原先的 `countdown` 值
/// 从未被数据源使用（A3-party-02）。
enum PartyStatus { waiting, running, finished }

/// 队伍目标类型：共同专注时长 / 共同里程。
enum PartyGoalKind { duration, distance }

/// 队友当前状态（纯陪伴：只用灰度/线型区分，不靠颜色）。
enum TeammateStatus { focusing, resting, arrived, offline, joined }

/// 队伍共同目标（可选）。
class PartyGoal {
  const PartyGoal.duration(this.targetMinutes)
    : kind = PartyGoalKind.duration,
      targetKm = 0;

  const PartyGoal.distance(this.targetKm)
    : kind = PartyGoalKind.distance,
      targetMinutes = 0;

  final PartyGoalKind kind;

  /// `kind == duration` 时有效（分钟）。
  final int targetMinutes;

  /// `kind == distance` 时有效（公里）。
  final double targetKm;

  int get targetSeconds => targetMinutes * 60;

  /// 队长中途改目标：只替换当前类型对应的值。
  PartyGoal copyWith({int? targetMinutes, double? targetKm}) =>
      kind == PartyGoalKind.duration
      ? PartyGoal.duration(targetMinutes ?? this.targetMinutes)
      : PartyGoal.distance(targetKm ?? this.targetKm);

  @override
  bool operator ==(Object other) =>
      other is PartyGoal &&
      other.kind == kind &&
      other.targetMinutes == targetMinutes &&
      other.targetKm == targetKm;

  @override
  int get hashCode => deepHash(<Object?>[kind, targetMinutes, targetKm]);
}

/// 队伍成员（本机或队友，身份信息不随时间变化）。
class PartyMember {
  const PartyMember({
    required this.memberId,
    required this.nickname,
    required this.avatarId,
    required this.isHost,
    this.isReady = false,
  });

  final String memberId;
  final String nickname;

  /// 预设黑白徒步小人变体：`dark` / `mid` / `soft` / `plain`。
  final String avatarId;
  final bool isHost;
  final bool isReady;

  PartyMember copyWith({
    String? memberId,
    String? nickname,
    String? avatarId,
    bool? isHost,
    bool? isReady,
  }) => PartyMember(
    memberId: memberId ?? this.memberId,
    nickname: nickname ?? this.nickname,
    avatarId: avatarId ?? this.avatarId,
    isHost: isHost ?? this.isHost,
    isReady: isReady ?? this.isReady,
  );

  @override
  bool operator ==(Object other) =>
      other is PartyMember &&
      other.memberId == memberId &&
      other.nickname == nickname &&
      other.avatarId == avatarId &&
      other.isHost == isHost &&
      other.isReady == isReady;

  @override
  int get hashCode =>
      deepHash(<Object?>[memberId, nickname, avatarId, isHost, isReady]);
}

/// 队友的实时快照（不含自己；自己的里程由本机专注引擎给）。
class TeammateSnapshot {
  const TeammateSnapshot({
    required this.memberId,
    required this.runWalkedMeters,
    required this.status,
    this.updatedAt,
  });

  final String memberId;

  /// 【本场】累计里程，从 0 起，决定地图位置。
  final double runWalkedMeters;
  final TeammateStatus status;
  final DateTime? updatedAt;

  bool get isOnline => status != TeammateStatus.offline;

  /// 本场已专注分钟（按 100 米/分钟反推）。
  double get runMinutes => runWalkedMeters / kMetersPerFocusMinute;

  TeammateSnapshot copyWith({
    String? memberId,
    double? runWalkedMeters,
    TeammateStatus? status,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) => TeammateSnapshot(
    memberId: memberId ?? this.memberId,
    runWalkedMeters: runWalkedMeters ?? this.runWalkedMeters,
    status: status ?? this.status,
    updatedAt: clearUpdatedAt ? null : (updatedAt ?? this.updatedAt),
  );

  @override
  bool operator ==(Object other) =>
      other is TeammateSnapshot &&
      other.memberId == memberId &&
      other.runWalkedMeters == runWalkedMeters &&
      other.status == status &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      deepHash(<Object?>[memberId, runWalkedMeters, status, updatedAt]);
}

/// 队伍房间（一场结伴徒步 = 一个房间）。
class PartyRoom {
  const PartyRoom({
    required this.id,
    required this.inviteCode,
    required this.routeId,
    required this.hostMemberId,
    this.goal,
    this.maxMembers = 4,
    this.allowLateJoin = true,
    this.status = PartyStatus.waiting,
    required this.createdAt,
  });

  final String id;

  /// 6 位邀请码，展示用。
  final String inviteCode;
  final String routeId;
  final String hostMemberId;

  /// 可空：不设目标也能一起走。
  final PartyGoal? goal;
  final int maxMembers;
  final bool allowLateJoin;
  final PartyStatus status;
  final DateTime createdAt;

  PartyRoom copyWith({
    String? id,
    String? inviteCode,
    String? routeId,
    String? hostMemberId,
    PartyGoal? goal,
    bool clearGoal = false,
    int? maxMembers,
    bool? allowLateJoin,
    PartyStatus? status,
    DateTime? createdAt,
  }) => PartyRoom(
    id: id ?? this.id,
    inviteCode: inviteCode ?? this.inviteCode,
    routeId: routeId ?? this.routeId,
    hostMemberId: hostMemberId ?? this.hostMemberId,
    goal: clearGoal ? null : (goal ?? this.goal),
    maxMembers: maxMembers ?? this.maxMembers,
    allowLateJoin: allowLateJoin ?? this.allowLateJoin,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is PartyRoom &&
      other.id == id &&
      other.inviteCode == inviteCode &&
      other.routeId == routeId &&
      other.hostMemberId == hostMemberId &&
      other.goal == goal &&
      other.maxMembers == maxMembers &&
      other.allowLateJoin == allowLateJoin &&
      other.status == status &&
      other.createdAt == createdAt;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    inviteCode,
    routeId,
    hostMemberId,
    goal,
    maxMembers,
    allowLateJoin,
    status,
    createdAt,
  ]);
}

/// UI 汇总态：专注页与地图唯一消费的状态。
class PartyState {
  PartyState({
    required this.room,
    required List<PartyMember> members,
    required List<TeammateSnapshot> teammates,
    required this.selfMemberId,
    this.selfRunWalkedMeters = 0,
    this.goalProgress,
  }) : members = List<PartyMember>.unmodifiable(members),
       teammates = List<TeammateSnapshot>.unmodifiable(teammates);

  final PartyRoom room;
  final List<PartyMember> members;

  /// 不含自己。
  final List<TeammateSnapshot> teammates;
  final String selfMemberId;

  /// 本机【本场】里程，由本机专注引擎提供，从 0 起。
  final double selfRunWalkedMeters;

  /// 0..1；有目标时未开跑为 0；无目标为 null。
  final double? goalProgress;

  PartyMember? get selfMember {
    for (final PartyMember member in members) {
      if (member.memberId == selfMemberId) return member;
    }
    return null;
  }

  bool get isFull => members.length >= room.maxMembers;

  /// 全员已准备（等待厅「一起出发」按钮可用）。
  bool get allReady =>
      members.isNotEmpty && members.every((PartyMember m) => m.isReady);

  /// 队伍总里程 = 自己 + 所有队友（含离线成员保留的最后里程）。
  double get teamTotalMeters =>
      selfRunWalkedMeters +
      teammates.fold<double>(
        0,
        (double sum, TeammateSnapshot t) => sum + t.runWalkedMeters,
      );

  double get teamTotalKm => teamTotalMeters / 1000;

  List<TeammateSnapshot> get onlineTeammates => teammates
      .where((TeammateSnapshot t) => t.isOnline)
      .toList(growable: false);

  /// 在线人数（含自己）。
  int get onlineMemberCount =>
      (selfMember == null ? 0 : 1) + onlineTeammates.length;

  PartyState copyWith({
    PartyRoom? room,
    List<PartyMember>? members,
    List<TeammateSnapshot>? teammates,
    String? selfMemberId,
    double? selfRunWalkedMeters,
    double? goalProgress,
    bool clearGoalProgress = false,
  }) => PartyState(
    room: room ?? this.room,
    members: members ?? this.members,
    teammates: teammates ?? this.teammates,
    selfMemberId: selfMemberId ?? this.selfMemberId,
    selfRunWalkedMeters: selfRunWalkedMeters ?? this.selfRunWalkedMeters,
    goalProgress: clearGoalProgress
        ? null
        : (goalProgress ?? this.goalProgress),
  );

  @override
  bool operator ==(Object other) =>
      other is PartyState &&
      other.room == room &&
      deepListEquals<PartyMember>(other.members, members) &&
      deepListEquals<TeammateSnapshot>(other.teammates, teammates) &&
      other.selfMemberId == selfMemberId &&
      other.selfRunWalkedMeters == selfRunWalkedMeters &&
      other.goalProgress == goalProgress;

  @override
  int get hashCode => deepHash(<Object?>[
    room,
    members,
    teammates,
    selfMemberId,
    selfRunWalkedMeters,
    goalProgress,
  ]);
}
