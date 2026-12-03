import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/party.dart';

PartyRoom _room({PartyGoal? goal}) => PartyRoom(
  id: 'p1',
  inviteCode: 'WUGONG',
  routeId: 'r1',
  hostMemberId: 'self',
  goal: goal,
  createdAt: DateTime(2026, 12, 3, 10),
);

PartyState _state({
  List<PartyMember>? members,
  List<TeammateSnapshot>? teammates,
  double selfRun = 0,
  double? goalProgress,
}) => PartyState(
  room: _room(),
  members:
      members ??
      const <PartyMember>[
        PartyMember(
          memberId: 'self',
          nickname: '山行者',
          avatarId: 'dark',
          isHost: true,
        ),
      ],
  teammates: teammates ?? const <TeammateSnapshot>[],
  selfMemberId: 'self',
  selfRunWalkedMeters: selfRun,
  goalProgress: goalProgress,
);

void main() {
  test('PartyGoal：时长 / 里程两种构造与 copyWith', () {
    const PartyGoal duration = PartyGoal.duration(45);
    expect(duration.kind, PartyGoalKind.duration);
    expect(duration.targetMinutes, 45);
    expect(duration.targetKm, 0);
    expect(duration.targetSeconds, 45 * 60);
    expect(duration.copyWith(targetMinutes: 60).targetMinutes, 60);
    expect(duration.copyWith(targetMinutes: 60).kind, PartyGoalKind.duration);

    const PartyGoal distance = PartyGoal.distance(5);
    expect(distance.kind, PartyGoalKind.distance);
    expect(distance.targetKm, 5);
    expect(distance.targetMinutes, 0);
    expect(distance.copyWith(targetKm: 8).targetKm, 8);
  });

  test('PartyMember copyWith 不改变原对象（不可变）', () {
    const PartyMember member = PartyMember(
      memberId: 'm1',
      nickname: '山行者',
      avatarId: 'dark',
      isHost: true,
    );
    final PartyMember ready = member.copyWith(isReady: true);

    expect(member.isReady, isFalse);
    expect(ready.isReady, isTrue);
    expect(ready.memberId, 'm1');
    expect(identical(member, ready), isFalse);
  });

  test('TeammateSnapshot：在线判断、分钟反推与清除 updatedAt', () {
    final TeammateSnapshot focusing = TeammateSnapshot(
      memberId: 'm1',
      runWalkedMeters: 4200,
      status: TeammateStatus.focusing,
      updatedAt: DateTime(2026, 12, 3, 10),
    );
    expect(focusing.isOnline, isTrue);
    expect(focusing.runMinutes, closeTo(42, 1e-9));
    expect(focusing.copyWith(clearUpdatedAt: true).updatedAt, isNull);

    const TeammateSnapshot offline = TeammateSnapshot(
      memberId: 'm2',
      runWalkedMeters: 1500,
      status: TeammateStatus.offline,
    );
    expect(offline.isOnline, isFalse);
    expect(offline.runMinutes, closeTo(15, 1e-9));
  });

  test('PartyRoom copyWith 可清除目标', () {
    final PartyRoom room = _room(goal: const PartyGoal.duration(45));
    expect(room.copyWith(clearGoal: true).goal, isNull);
    expect(room.copyWith(status: PartyStatus.running).goal, isNotNull);
  });

  test('PartyState：队伍总里程汇总、在线人数与满员判断', () {
    final PartyState state = _state(
      members: const <PartyMember>[
        PartyMember(
          memberId: 'self',
          nickname: '山行者',
          avatarId: 'dark',
          isHost: true,
        ),
        PartyMember(
          memberId: 'a',
          nickname: '阿岚',
          avatarId: 'mid',
          isHost: false,
        ),
        PartyMember(
          memberId: 'b',
          nickname: '小野',
          avatarId: 'soft',
          isHost: false,
        ),
        PartyMember(
          memberId: 'c',
          nickname: '阿澈',
          avatarId: 'plain',
          isHost: false,
        ),
      ],
      teammates: const <TeammateSnapshot>[
        TeammateSnapshot(
          memberId: 'a',
          runWalkedMeters: 3600,
          status: TeammateStatus.resting,
        ),
        TeammateSnapshot(
          memberId: 'b',
          runWalkedMeters: 3100,
          status: TeammateStatus.focusing,
        ),
        TeammateSnapshot(
          memberId: 'c',
          runWalkedMeters: 0,
          status: TeammateStatus.offline,
        ),
      ],
      selfRun: 4200,
    );

    expect(state.teamTotalMeters, closeTo(10900, 1e-9));
    expect(state.teamTotalKm, closeTo(10.9, 1e-9));
    expect(state.onlineTeammates, hasLength(2));
    expect(state.onlineMemberCount, 3);
    expect(state.selfMember?.nickname, '山行者');
    expect(state.isFull, isTrue);
    expect(state.allReady, isFalse);

    final PartyState updated = state.copyWith(selfRunWalkedMeters: 5000);
    expect(state.selfRunWalkedMeters, 4200);
    expect(updated.selfRunWalkedMeters, 5000);
    expect(updated.teamTotalMeters, closeTo(11700, 1e-9));
  });

  test('PartyState：selfMember 缺失时在线人数为 0', () {
    final PartyState state = PartyState(
      room: _room(),
      members: const <PartyMember>[],
      teammates: const <TeammateSnapshot>[],
      selfMemberId: 'missing',
    );
    expect(state.selfMember, isNull);
    expect(state.onlineMemberCount, 0);
  });

  test('PartyState 值相等，且成员顺序敏感', () {
    const PartyMember self = PartyMember(
      memberId: 'self',
      nickname: '山行者',
      avatarId: 'dark',
      isHost: true,
    );
    const PartyMember other = PartyMember(
      memberId: 'a',
      nickname: '阿岚',
      avatarId: 'mid',
      isHost: false,
    );

    expect(_state(), _state());
    expect(_state().hashCode, _state().hashCode);
    expect(
      _state(members: const <PartyMember>[self, other]),
      isNot(_state(members: const <PartyMember>[other, self])),
    );
    expect(_state(goalProgress: 0.5), isNot(_state()));
    expect(_state(goalProgress: 0.5).goalProgress, 0.5);
    expect(
      _state(goalProgress: 0.5).copyWith(clearGoalProgress: true),
      _state(),
    );
  });
}
