import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/domain/models/party.dart';
import 'package:focustrail_flutter/shared/party/local_party_source.dart';
import 'package:focustrail_flutter/shared/party/party_controller.dart';

final DateTime _t0 = DateTime(2026, 12, 3, 10);
const double _routeMeters = 10000;

LocalPartySource _focusingSource({
  int robotCount = 3,
  double routeMeters = _routeMeters,
}) => LocalPartySource(
  robots: List<RobotTeammateSpec>.generate(
    robotCount,
    (int i) => RobotTeammateSpec(
      memberId: 'bot-$i',
      nickname: '队友$i',
      avatarId: 'mid',
      status: TeammateStatus.focusing,
    ),
  ),
  routeDistanceMeters: routeMeters,
);

ProviderContainer _container(
  LocalPartySource source, {
  DateTime Function()? clock,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      partySourceProvider.overrideWithValue(source),
      clockProvider.overrideWithValue(clock ?? () => _t0),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

PartyState _createRoom(
  PartyController controller, {
  PartyGoal? goal = const PartyGoal.duration(45),
  int maxMembers = 4,
  int? initialRobotCount,
}) => controller.createRoom(
  routeId: 'wugongshan-classic',
  routeDistanceMeters: _routeMeters,
  hostNickname: '山行者',
  goal: goal,
  maxMembers: maxMembers,
  initialRobotCount: initialRobotCount,
  now: _t0,
);

void main() {
  test('建房 → 准备 → 出发 → tick → 结束 状态迁移，且同步到 provider', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );

    expect(container.read(partyControllerProvider), isNull);

    PartyState state = _createRoom(controller);
    expect(container.read(partyControllerProvider), same(state));
    expect(state.room.status, PartyStatus.waiting);
    expect(state.members, hasLength(4));
    expect(state.teammates, hasLength(3));

    final String robotId = state.teammates.first.memberId;
    state = controller.setReady(robotId, false, now: _t0);
    expect(
      state.members
          .firstWhere((PartyMember m) => m.memberId == robotId)
          .isReady,
      isFalse,
    );
    expect(state.allReady, isFalse);

    state = controller.start(now: _t0);
    expect(state.room.status, PartyStatus.running);

    final DateTime t10 = _t0.add(const Duration(minutes: 10));
    state = controller.tick(now: t10);
    expect(state.teammates.first.runWalkedMeters, closeTo(1000, 1e-6));
    expect(container.read(partyControllerProvider), same(state));

    state = controller.finish(now: t10);
    expect(state.room.status, PartyStatus.finished);

    final PartyState frozen = controller.tick(
      now: _t0.add(const Duration(minutes: 30)),
    );
    expect(frozen.teammates.first.runWalkedMeters, closeTo(1000, 1e-6));
  });

  test('本机里程注入并驱动时长目标进度', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: const PartyGoal.duration(45));
    controller.start(now: _t0);

    final PartyState state = controller.updateSelfMeters(
      1000,
      now: _t0.add(const Duration(minutes: 10)),
    );

    expect(state.selfRunWalkedMeters, 1000);
    expect(state.teamTotalMeters, closeTo(4000, 1e-6));
    expect(state.goalProgress, closeTo(10 / 45, 1e-6));
  });

  test('无目标时 goalProgress 为 null', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: null);
    controller.start(now: _t0);

    final PartyState state = controller.tick(
      now: _t0.add(const Duration(minutes: 10)),
    );
    expect(state.goalProgress, isNull);
  });

  test('initialRobotCount 留空位：未满、可以中途加入', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );

    PartyState state = _createRoom(
      controller,
      goal: null,
      maxMembers: 4,
      initialRobotCount: 2,
    );
    expect(state.members, hasLength(3));
    expect(state.teammates, hasLength(2));
    expect(state.isFull, isFalse);
    expect(state.allReady, isTrue);

    state = controller.join(
      memberId: 'bot-late',
      nickname: '阿澈',
      avatarId: 'plain',
      now: _t0,
    );
    expect(state.members, hasLength(4));
    expect(state.isFull, isTrue);
  });

  test('满员时 controller.join 不加人', () {
    final ProviderContainer container = _container(
      _focusingSource(robotCount: 1),
    );
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: null, maxMembers: 2);

    final PartyState state = controller.join(
      memberId: 'bot-extra',
      nickname: '多出来的人',
      avatarId: 'mid',
      now: _t0,
    );
    expect(state.members, hasLength(2));
    expect(state.isFull, isTrue);
  });

  test('中途加入：controller.join 后从加入时刻起算', () {
    final ProviderContainer container = _container(
      _focusingSource(robotCount: 2),
    );
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: null, initialRobotCount: 1);
    controller.start(now: _t0);

    PartyState state = controller.join(
      memberId: 'bot-late',
      nickname: '阿澈',
      avatarId: 'plain',
      now: _t0.add(const Duration(minutes: 5)),
    );
    expect(state.members, hasLength(3));

    state = controller.tick(now: _t0.add(const Duration(minutes: 10)));
    final TeammateSnapshot late = state.teammates.firstWhere(
      (TeammateSnapshot t) => t.memberId == 'bot-late',
    );
    expect(late.status, TeammateStatus.joined);
    expect(late.runWalkedMeters, closeTo(500, 1e-6));
  });

  test('运行中切换队友状态由 controller 代理', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: null);
    controller.start(now: _t0);
    final String robotId = container
        .read(partyControllerProvider)!
        .teammates
        .first
        .memberId;

    final DateTime t5 = _t0.add(const Duration(minutes: 5));
    controller.setTeammateStatus(robotId, TeammateStatus.resting, now: t5);
    final PartyState state = controller.tick(
      now: _t0.add(const Duration(minutes: 10)),
    );

    expect(state.teammates.first.runWalkedMeters, closeTo(500, 1e-6));
    expect(state.teammates.first.status, TeammateStatus.resting);
  });

  test('未建房时 tick 抛出 StateError，reset 后回到 null 且不能 tick', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );

    expect(() => controller.tick(now: _t0), throwsStateError);

    _createRoom(controller);
    expect(container.read(partyControllerProvider), isNotNull);
    controller.reset();
    expect(container.read(partyControllerProvider), isNull);
    expect(() => controller.tick(now: _t0), throwsStateError);
  });

  test('reset 后再建房得到干净房间', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller);
    controller.start(now: _t0);
    controller.updateSelfMeters(
      1000,
      now: _t0.add(const Duration(minutes: 10)),
    );

    controller.reset();
    final PartyState fresh = _createRoom(controller);

    expect(fresh.room.status, PartyStatus.waiting);
    expect(fresh.teamTotalMeters, 0);
    expect(fresh.selfRunWalkedMeters, 0);
    expect(fresh.members, hasLength(4));
  });

  test('clockProvider 接线：不传 now 时使用注入时钟', () {
    late DateTime now = _t0;
    final ProviderContainer container = _container(
      _focusingSource(),
      clock: () => now,
    );
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller);
    controller.start(now: _t0);

    now = _t0.add(const Duration(minutes: 10));
    final PartyState state = controller.tick();

    expect(state.teammates.first.runWalkedMeters, closeTo(1000, 1e-6));
  });

  test('里程目标进度经 controller 更新本机里程后正确', () {
    final ProviderContainer container = _container(_focusingSource());
    final PartyController controller = container.read(
      partyControllerProvider.notifier,
    );
    _createRoom(controller, goal: const PartyGoal.distance(8));
    controller.start(now: _t0);

    final PartyState state = controller.updateSelfMeters(
      1000,
      now: _t0.add(const Duration(minutes: 10)),
    );

    expect(state.teamTotalMeters, closeTo(4000, 1e-6));
    expect(state.goalProgress, closeTo(0.5, 1e-6));
  });
}
