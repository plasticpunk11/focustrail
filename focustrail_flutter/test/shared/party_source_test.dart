import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/party.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/party/local_party_source.dart';

final DateTime _t0 = DateTime(2026, 12, 3, 10);
final AppLocalizations _l10n = lookupAppLocalizations(const Locale('zh'));

LocalPartySource _sourceWithRobots(
  List<RobotTeammateSpec> robots, {
  PartyGoal? goal,
  double routeMeters = 10000,
  int? maxMembers,
}) {
  final LocalPartySource source = LocalPartySource(
    robots: robots,
    routeDistanceMeters: routeMeters,
  );
  source.createRoom(
    routeId: 'wugongshan-classic',
    hostNickname: '山行者',
    hostAvatarId: 'dark',
    routeDistanceMeters: routeMeters,
    goal: goal,
    maxMembers: maxMembers ?? (robots.length + 1),
    now: _t0,
  );
  return source;
}

LocalPartySource _focusingSource({
  PartyGoal? goal,
  double routeMeters = 10000,
  int robotCount = 3,
  int? maxMembers,
}) => _sourceWithRobots(
  List<RobotTeammateSpec>.generate(
    robotCount,
    (int i) => RobotTeammateSpec(
      memberId: 'bot-$i',
      nickname: '队友$i',
      avatarId: 'mid',
      status: TeammateStatus.focusing,
    ),
  ),
  goal: goal,
  routeMeters: routeMeters,
  maxMembers: maxMembers,
);

void main() {
  test('demo：1 房间 + 3 机器人，等待态总里程为 0', () {
    final LocalPartySource source = LocalPartySource.demo(_l10n, now: _t0);
    final PartyState state = source.stateAt(_t0);

    expect(state.room.inviteCode, 'WUGONG');
    expect(state.room.maxMembers, 4);
    expect(state.room.status, PartyStatus.waiting);
    expect(state.members, hasLength(4));
    expect(state.teammates, hasLength(3));
    expect(state.teamTotalMeters, 0);
    expect(state.goalProgress, 0);
    expect(state.isFull, isTrue);
  });

  test('开跑后机器人里程随时间推进（队友总里程可汇总）', () {
    final LocalPartySource source = _focusingSource(
      goal: const PartyGoal.duration(45),
    );
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 10)),
    );

    for (final TeammateSnapshot teammate in state.teammates) {
      expect(teammate.runWalkedMeters, closeTo(1000, 1e-6));
    }
    expect(state.teamTotalMeters, closeTo(3000, 1e-6));
  });

  test('本机里程并入队伍总里程与时长目标进度', () {
    final LocalPartySource source = _focusingSource(
      goal: const PartyGoal.duration(45),
    );
    source.start(_t0);
    final DateTime t10 = _t0.add(const Duration(minutes: 10));
    final PartyState state = source.updateSelfMeters(1000, t10);

    expect(state.selfRunWalkedMeters, 1000);
    expect(state.teamTotalMeters, closeTo(4000, 1e-6));
    expect(state.goalProgress, closeTo(10 / 45, 1e-6));
  });

  test('未开跑时更新本机里程被忽略', () {
    final LocalPartySource source = _focusingSource();
    final PartyState state = source.updateSelfMeters(500, _t0);

    expect(state.selfRunWalkedMeters, 0);
  });

  test('里程目标进度：中间值按比例，封顶 1', () {
    final LocalPartySource source = _focusingSource(
      goal: const PartyGoal.distance(8),
    );
    source.start(_t0);
    final DateTime t10 = _t0.add(const Duration(minutes: 10));
    final PartyState half = source.updateSelfMeters(1000, t10);

    expect(half.teamTotalMeters, closeTo(4000, 1e-6));
    expect(half.goalProgress, closeTo(0.5, 1e-6));

    final PartyState full = source.updateSelfMeters(9000, t10);
    expect(full.goalProgress, 1.0);
  });

  test('时长目标进度：排除离线成员', () {
    final LocalPartySource source = _sourceWithRobots(const <RobotTeammateSpec>[
      RobotTeammateSpec(
        memberId: 'on',
        nickname: '小野',
        avatarId: 'soft',
        status: TeammateStatus.focusing,
      ),
      RobotTeammateSpec(
        memberId: 'off',
        nickname: '阿澈',
        avatarId: 'plain',
        status: TeammateStatus.offline,
      ),
    ], goal: const PartyGoal.duration(45));
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 10)),
    );

    // 在线 = 自己(0) + 小野(10)，平均 5 分钟 / 45。
    expect(state.goalProgress, closeTo(5 / 45, 1e-6));
  });

  test('时长目标进度封顶 1', () {
    final LocalPartySource source = _focusingSource(
      goal: const PartyGoal.duration(5),
    );
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 30)),
    );
    expect(state.goalProgress, 1.0);
  });

  test('无目标时 goalProgress 为 null', () {
    final LocalPartySource source = _focusingSource();
    expect(source.stateAt(_t0).goalProgress, isNull);
  });

  test('里程封顶：队友与本机均不超过路线总里程', () {
    final LocalPartySource source = _focusingSource(routeMeters: 500);
    source.start(_t0);
    final DateTime t30 = _t0.add(const Duration(minutes: 30));
    final PartyState state = source.updateSelfMeters(9999, t30);

    for (final TeammateSnapshot teammate in state.teammates) {
      expect(teammate.runWalkedMeters, 500);
    }
    expect(state.selfRunWalkedMeters, 500);
  });

  test('结束后里程冻结，不再随时间增长', () {
    final LocalPartySource source = _focusingSource();
    source.start(_t0);
    source.finish(_t0.add(const Duration(minutes: 5)));

    final double atFinish = source
        .stateAt(_t0.add(const Duration(minutes: 5)))
        .teammates
        .first
        .runWalkedMeters;
    final double later = source
        .stateAt(_t0.add(const Duration(minutes: 30)))
        .teammates
        .first
        .runWalkedMeters;

    expect(atFinish, closeTo(500, 1e-6));
    expect(later, closeTo(atFinish, 1e-6));
  });

  test('休息 / 离线队友里程冻结', () {
    final LocalPartySource source = _sourceWithRobots(const <RobotTeammateSpec>[
      RobotTeammateSpec(
        memberId: 'rest',
        nickname: '阿岚',
        avatarId: 'mid',
        status: TeammateStatus.resting,
      ),
      RobotTeammateSpec(
        memberId: 'off',
        nickname: '阿澈',
        avatarId: 'plain',
        status: TeammateStatus.offline,
      ),
    ], routeMeters: 10000);
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 30)),
    );

    for (final TeammateSnapshot teammate in state.teammates) {
      expect(teammate.runWalkedMeters, 0);
    }
  });

  test('运行中切换队友状态：里程冻结 / 续走正确', () {
    final LocalPartySource source = _sourceWithRobots(const <RobotTeammateSpec>[
      RobotTeammateSpec(
        memberId: 'bot-a',
        nickname: '小野',
        avatarId: 'soft',
        status: TeammateStatus.focusing,
      ),
    ]);
    source.start(_t0);

    final DateTime t5 = _t0.add(const Duration(minutes: 5));
    final DateTime t10 = _t0.add(const Duration(minutes: 10));
    final DateTime t15 = _t0.add(const Duration(minutes: 15));

    expect(
      source.stateAt(t5).teammates.single.runWalkedMeters,
      closeTo(500, 1e-6),
    );
    source.setTeammateStatus('bot-a', TeammateStatus.resting, t5);
    expect(
      source.stateAt(t10).teammates.single.runWalkedMeters,
      closeTo(500, 1e-6),
    );
    source.setTeammateStatus('bot-a', TeammateStatus.focusing, t10);
    expect(
      source.stateAt(t15).teammates.single.runWalkedMeters,
      closeTo(1000, 1e-6),
    );
  });

  test('抵达终点后状态变为 arrived', () {
    final LocalPartySource source = _focusingSource(routeMeters: 500);
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 10)),
    );

    final TeammateSnapshot first = state.teammates.first;
    expect(first.runWalkedMeters, 500);
    expect(first.status, TeammateStatus.arrived);
  });

  test('中途加入：从加入时刻起算里程，状态为 joined', () {
    final LocalPartySource source = _focusingSource(
      robotCount: 2,
      maxMembers: 4,
    );
    source.start(_t0);
    source.addMember(
      memberId: 'bot-late',
      nickname: '阿澈',
      avatarId: 'plain',
      now: _t0.add(const Duration(minutes: 5)),
    );

    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 10)),
    );
    final TeammateSnapshot late = state.teammates.firstWhere(
      (TeammateSnapshot t) => t.memberId == 'bot-late',
    );

    expect(late.status, TeammateStatus.joined);
    expect(late.runWalkedMeters, closeTo(500, 1e-6));
    expect(state.members, hasLength(4));
  });

  test('开跑前加入的成员从开场起算', () {
    final LocalPartySource source = _focusingSource(
      robotCount: 1,
      maxMembers: 3,
    );
    source.addMember(
      memberId: 'bot-early',
      nickname: '阿岚',
      avatarId: 'mid',
      now: _t0,
    );
    source.start(_t0);
    final PartyState state = source.stateAt(
      _t0.add(const Duration(minutes: 10)),
    );
    final TeammateSnapshot early = state.teammates.firstWhere(
      (TeammateSnapshot t) => t.memberId == 'bot-early',
    );
    expect(early.runWalkedMeters, closeTo(1000, 1e-6));
  });

  test('满员时 addMember 不加人', () {
    final LocalPartySource source = LocalPartySource.demo(_l10n, now: _t0);
    final PartyState state = source.addMember(
      memberId: 'bot-extra',
      nickname: '多出来的人',
      avatarId: 'mid',
      now: _t0,
    );
    expect(state.members, hasLength(4));
    expect(state.isFull, isTrue);
  });

  test('准备状态可切换，且不能移出自己 / 队长', () {
    final LocalPartySource source = LocalPartySource.demo(_l10n, now: _t0);
    final String robotId = source.stateAt(_t0).teammates.first.memberId;
    final PartyState ready = source.setReady(robotId, false, _t0);
    expect(
      ready.members
          .firstWhere((PartyMember m) => m.memberId == robotId)
          .isReady,
      isFalse,
    );

    final PartyState afterRemoveSelf = source.removeMember('self', _t0);
    expect(afterRemoveSelf.selfMember, isNotNull);
  });
}
