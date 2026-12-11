import 'dart:math' as math;

import '../../domain/models/enums.dart';
import '../../domain/models/party.dart';
import 'party_source.dart';

/// 机器人队友配置（第一期本地假数据）。
class RobotTeammateSpec {
  const RobotTeammateSpec({
    required this.memberId,
    required this.nickname,
    required this.avatarId,
    this.status = TeammateStatus.focusing,
    this.metersPerMinute = 100,
    this.isReady = true,
    this.joinedAt,
  });

  final String memberId;
  final String nickname;
  final String avatarId;
  final TeammateStatus status;

  /// 与 [kMetersPerFocusMinute] 保持一致（100 米/分钟）。
  final double metersPerMinute;
  final bool isReady;

  /// 中途加入时刻；为 null 表示开场即在队。
  final DateTime? joinedAt;
}

/// 演示用默认机器人队友（阿岚休息 / 小野专注 / 阿澈离线）。
const List<RobotTeammateSpec> kDefaultRobotTeammates = <RobotTeammateSpec>[
  RobotTeammateSpec(
    memberId: 'bot-alan',
    // i18n-ignore: demo 内容，P3 内容层
    nickname: '阿岚',
    avatarId: 'mid',
    status: TeammateStatus.resting,
  ),
  RobotTeammateSpec(
    memberId: 'bot-xiaoye',
    // i18n-ignore: demo 内容，P3 内容层
    nickname: '小野',
    avatarId: 'soft',
    status: TeammateStatus.focusing,
  ),
  RobotTeammateSpec(
    memberId: 'bot-ache',
    // i18n-ignore: demo 内容，P3 内容层
    nickname: '阿澈',
    avatarId: 'plain',
    status: TeammateStatus.offline,
  ),
];

/// 机器人运行态：在配置之上叠加「当前状态从何时开始 + 切换时已跑里程」。
class _RobotRuntime {
  _RobotRuntime(this.spec) : status = spec.status;

  final RobotTeammateSpec spec;
  TeammateStatus status;
  DateTime? statusChangedAt;
  double baseRunWalkedMeters = 0;

  DateTime? get joinedAt => spec.joinedAt;
}

/// 第一期内存假数据源：一个房间 + 若干机器人队友，里程按时间匀速推进。
///
/// 不联网、不落库、App 运行期间有效；重启即清空（本地原型可接受）。
class LocalPartySource implements PartySource {
  LocalPartySource({
    List<RobotTeammateSpec> robots = const <RobotTeammateSpec>[],
    double routeDistanceMeters = 0,
  }) : _defaultRobots = robots,
       _routeDistanceMeters = routeDistanceMeters;

  /// 演示房间：队长「山行者」+ 阿岚（休息）/ 小野（专注）/ 阿澈（离线）。
  factory LocalPartySource.demo({
    String routeId = 'wugongshan-classic',
    double routeDistanceMeters = 24600,
    // i18n-ignore: demo 内容，P3 内容层
    String hostNickname = '山行者',
    String hostAvatarId = 'dark',
    PartyGoal? goal = const PartyGoal.duration(45),
    int maxMembers = 4,
    String inviteCode = 'WUGONG',
    DateTime? now,
  }) {
    final LocalPartySource source = LocalPartySource(
      robots: kDefaultRobotTeammates,
      routeDistanceMeters: routeDistanceMeters,
    );
    source.createRoom(
      routeId: routeId,
      hostNickname: hostNickname,
      hostAvatarId: hostAvatarId,
      routeDistanceMeters: routeDistanceMeters,
      goal: goal,
      maxMembers: maxMembers,
      inviteCode: inviteCode,
      now: now,
    );
    return source;
  }

  final List<RobotTeammateSpec> _defaultRobots;

  PartyRoom? _room;
  List<PartyMember> _members = const <PartyMember>[];
  List<_RobotRuntime> _runtimes = const <_RobotRuntime>[];
  final Map<String, TeammateSnapshot> _lastSnapshots =
      <String, TeammateSnapshot>{};
  DateTime? _startedAt;
  DateTime? _finishedAt;
  double _routeDistanceMeters;
  double _selfRunWalkedMeters = 0;
  String _selfMemberId = kPartySelfMemberId;

  PartyRoom get _requireRoom {
    final PartyRoom? room = _room;
    if (room == null) {
      // i18n-ignore: 内部异常消息
      throw StateError('房间尚未创建，请先调用 createRoom');
    }
    return room;
  }

  @override
  PartyState createRoom({
    required String routeId,
    required String hostNickname,
    required String hostAvatarId,
    double? routeDistanceMeters,
    PartyGoal? goal,
    int maxMembers = 4,
    int? initialRobotCount,
    String inviteCode = 'WUGONG',
    DateTime? now,
  }) {
    final DateTime created = now ?? DateTime.now();
    final int cappedMax = maxMembers < 2
        ? 2
        : (maxMembers > 4 ? 4 : maxMembers);
    final double distance = routeDistanceMeters ?? _routeDistanceMeters;
    _routeDistanceMeters = distance < 0 ? 0 : distance;
    _selfMemberId = kPartySelfMemberId;
    _startedAt = null;
    _finishedAt = null;
    _selfRunWalkedMeters = 0;

    final int maxRobots = math.max(0, cappedMax - 1);
    final int requested = initialRobotCount ?? maxRobots;
    final int robotCount = math.min(
      _defaultRobots.length,
      requested < 0 ? 0 : (requested > maxRobots ? maxRobots : requested),
    );
    final List<RobotTeammateSpec> robots = _defaultRobots
        .take(robotCount)
        .toList(growable: false);
    _runtimes = List<_RobotRuntime>.unmodifiable(robots.map(_RobotRuntime.new));

    final List<PartyMember> members = <PartyMember>[
      PartyMember(
        memberId: _selfMemberId,
        nickname: hostNickname,
        avatarId: hostAvatarId,
        isHost: true,
        isReady: true,
      ),
      for (final RobotTeammateSpec robot in robots)
        PartyMember(
          memberId: robot.memberId,
          nickname: robot.nickname,
          avatarId: robot.avatarId,
          isHost: false,
          isReady: robot.isReady,
        ),
    ];
    _members = List<PartyMember>.unmodifiable(members);

    _room = PartyRoom(
      id: 'party-${created.millisecondsSinceEpoch}',
      inviteCode: inviteCode,
      routeId: routeId,
      hostMemberId: _selfMemberId,
      goal: goal,
      maxMembers: cappedMax,
      allowLateJoin: true,
      status: PartyStatus.waiting,
      createdAt: created,
    );
    return stateAt(created);
  }

  @override
  PartyState stateAt(DateTime now) {
    final PartyRoom room = _requireRoom;
    final DateTime? finishedAt = _finishedAt;
    final DateTime effectiveNow =
        (finishedAt != null && now.isAfter(finishedAt)) ? finishedAt : now;
    final DateTime? startedAt = _startedAt;
    final bool hasStarted =
        room.status == PartyStatus.running ||
        room.status == PartyStatus.finished;

    final List<TeammateSnapshot> teammates = <TeammateSnapshot>[];
    for (final _RobotRuntime runtime in _runtimes) {
      final double run = _runFor(
        runtime,
        effectiveNow: effectiveNow,
        startedAt: startedAt,
        hasStarted: hasStarted,
      );
      TeammateStatus visible = runtime.status;
      if (_routeDistanceMeters > 0 &&
          run >= _routeDistanceMeters &&
          _isMoving(runtime.status)) {
        visible = TeammateStatus.arrived;
      }
      // 里程/状态没变时复用上一份快照：`updatedAt` 每次取 now 会让
      // `PartyState ==` 恒假，watch 方每次轮询都全量重建（A3-party-06）。
      final TeammateSnapshot? previous = _lastSnapshots[runtime.spec.memberId];
      final TeammateSnapshot snapshot;
      if (previous != null &&
          previous.runWalkedMeters == run &&
          previous.status == visible) {
        snapshot = previous;
      } else {
        snapshot = TeammateSnapshot(
          memberId: runtime.spec.memberId,
          runWalkedMeters: run,
          status: visible,
          updatedAt: now,
        );
        _lastSnapshots[runtime.spec.memberId] = snapshot;
      }
      teammates.add(snapshot);
    }

    final List<TeammateSnapshot> unmodifiableTeammates =
        List<TeammateSnapshot>.unmodifiable(teammates);
    return PartyState(
      room: room,
      members: _members,
      teammates: unmodifiableTeammates,
      selfMemberId: _selfMemberId,
      selfRunWalkedMeters: _selfRunWalkedMeters,
      goalProgress: _goalProgress(unmodifiableTeammates),
    );
  }

  @override
  PartyState updateSelfMeters(double runWalkedMeters, DateTime now) {
    if (_requireRoom.status != PartyStatus.running) {
      return stateAt(now);
    }
    _selfRunWalkedMeters = runWalkedMeters
        .clamp(0.0, _routeDistanceMeters)
        .toDouble();
    return stateAt(now);
  }

  @override
  PartyState setReady(String memberId, bool isReady, DateTime now) {
    _members = List<PartyMember>.unmodifiable(
      _members.map(
        (PartyMember member) => member.memberId == memberId
            ? member.copyWith(isReady: isReady)
            : member,
      ),
    );
    return stateAt(now);
  }

  @override
  PartyState setTeammateStatus(
    String memberId,
    TeammateStatus status,
    DateTime now,
  ) {
    final PartyState current = stateAt(now);
    double run = 0;
    bool found = false;
    for (final TeammateSnapshot snapshot in current.teammates) {
      if (snapshot.memberId == memberId) {
        run = snapshot.runWalkedMeters;
        found = true;
        break;
      }
    }
    if (!found) return current;

    _runtimes = List<_RobotRuntime>.unmodifiable(
      _runtimes.map((_RobotRuntime runtime) {
        if (runtime.spec.memberId != memberId) return runtime;
        runtime.baseRunWalkedMeters = run;
        runtime.status = status;
        runtime.statusChangedAt = now;
        return runtime;
      }),
    );
    return stateAt(now);
  }

  @override
  PartyState addMember({
    required String memberId,
    required String nickname,
    required String avatarId,
    DateTime? now,
  }) {
    final DateTime at = now ?? DateTime.now();
    final PartyRoom room = _requireRoom;
    final bool duplicated = _members.any(
      (PartyMember member) => member.memberId == memberId,
    );
    if (duplicated || _members.length >= room.maxMembers) {
      return stateAt(at);
    }
    _members = List<PartyMember>.unmodifiable(<PartyMember>[
      ..._members,
      PartyMember(
        memberId: memberId,
        nickname: nickname,
        avatarId: avatarId,
        isHost: false,
        isReady: true,
      ),
    ]);
    final _RobotRuntime runtime = _RobotRuntime(
      RobotTeammateSpec(
        memberId: memberId,
        nickname: nickname,
        avatarId: avatarId,
        status: TeammateStatus.joined,
        joinedAt: at,
      ),
    );
    runtime.statusChangedAt = at;
    _runtimes = List<_RobotRuntime>.unmodifiable(<_RobotRuntime>[
      ..._runtimes,
      runtime,
    ]);
    return stateAt(at);
  }

  @override
  PartyState removeMember(String memberId, DateTime now) {
    final PartyRoom room = _requireRoom;
    if (memberId == _selfMemberId || memberId == room.hostMemberId) {
      return stateAt(now);
    }
    _members = List<PartyMember>.unmodifiable(
      _members.where((PartyMember member) => member.memberId != memberId),
    );
    _runtimes = List<_RobotRuntime>.unmodifiable(
      _runtimes.where(
        (_RobotRuntime runtime) => runtime.spec.memberId != memberId,
      ),
    );
    return stateAt(now);
  }

  @override
  PartyState start(DateTime now) {
    final PartyRoom room = _requireRoom;
    if (room.status != PartyStatus.waiting) {
      return stateAt(now);
    }
    _room = room.copyWith(status: PartyStatus.running);
    _startedAt = now;
    _finishedAt = null;
    for (final _RobotRuntime runtime in _runtimes) {
      runtime
        ..baseRunWalkedMeters = 0
        ..statusChangedAt = now;
    }
    return stateAt(now);
  }

  @override
  PartyState finish(DateTime now) {
    final PartyRoom room = _requireRoom;
    if (room.status != PartyStatus.running) {
      return stateAt(now);
    }
    _room = room.copyWith(status: PartyStatus.finished);
    _finishedAt = now;
    return stateAt(now);
  }

  double _runFor(
    _RobotRuntime runtime, {
    required DateTime effectiveNow,
    required DateTime? startedAt,
    required bool hasStarted,
  }) {
    if (!hasStarted || startedAt == null) return 0;
    final DateTime robotStart =
        (runtime.joinedAt != null && runtime.joinedAt!.isAfter(startedAt))
        ? runtime.joinedAt!
        : startedAt;
    double run = runtime.baseRunWalkedMeters;
    if (_isMoving(runtime.status)) {
      final DateTime from =
          (runtime.statusChangedAt != null &&
              runtime.statusChangedAt!.isAfter(robotStart))
          ? runtime.statusChangedAt!
          : robotStart;
      if (effectiveNow.isAfter(from)) {
        run +=
            runtime.spec.metersPerMinute *
            (effectiveNow.difference(from).inMilliseconds / 60000.0);
      }
    }
    return run.clamp(0.0, _routeDistanceMeters).toDouble();
  }

  bool _isMoving(TeammateStatus status) =>
      status == TeammateStatus.focusing || status == TeammateStatus.joined;

  /// 目标进度 0..1；无目标返回 null。
  ///
  /// - 里程目标：队伍总里程 / 目标里程。
  /// - 时长目标：在线成员（不含离线）本场平均有效专注分钟 / 目标分钟。
  double? _goalProgress(List<TeammateSnapshot> teammates) {
    final PartyGoal? goal = _requireRoom.goal;
    if (goal == null) return null;

    if (goal.kind == PartyGoalKind.distance) {
      final double targetMeters = goal.targetKm * 1000;
      if (targetMeters <= 0) return 0;
      final double total =
          _selfRunWalkedMeters +
          teammates.fold<double>(
            0,
            (double sum, TeammateSnapshot t) => sum + t.runWalkedMeters,
          );
      return (total / targetMeters).clamp(0.0, 1.0).toDouble();
    }

    final double targetMinutes = goal.targetMinutes.toDouble();
    if (targetMinutes <= 0) return 0;
    double minutesSum = _selfRunWalkedMeters / kMetersPerFocusMinute;
    int onlineCount = 1;
    for (final TeammateSnapshot teammate in teammates) {
      if (teammate.isOnline) {
        minutesSum += teammate.runMinutes;
        onlineCount += 1;
      }
    }
    final double averageMinutes = minutesSum / onlineCount;
    return (averageMinutes / targetMinutes).clamp(0.0, 1.0).toDouble();
  }
}
