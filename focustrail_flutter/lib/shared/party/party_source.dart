import '../../domain/models/party.dart';

/// 本机成员的固定 id（第一期本机即队长）。
const String kPartySelfMemberId = 'self';

/// 组队数据源门面：第一期 `LocalPartySource`（内存），第二期可换真联机实现。
///
/// UI 只认 [PartyState]，不关心数据真假。方法均返回最新状态，方便控制器
/// 直接 `state = result`。
abstract interface class PartySource {
  /// 创建房间并进入等待态。
  ///
  /// [routeDistanceMeters] 省略时沿用数据源构造时的路线长度。
  PartyState createRoom({
    required String routeId,
    required String hostNickname,
    required String hostAvatarId,
    double? routeDistanceMeters,
    PartyGoal? goal,
    int maxMembers = 4,

    /// 初始机器人数量；省略时默认填满（maxMembers-1）。
    /// 等待厅要展示空位/邀请位时可传更小值。
    int? initialRobotCount,
    String inviteCode = 'WUGONG',
    DateTime? now,
  });

  /// 当前状态（按给定时钟推进机器人里程）。
  PartyState stateAt(DateTime now);

  /// 更新本机【本场】里程（由本机专注引擎提供；仅 running 有效）。
  PartyState updateSelfMeters(double runWalkedMeters, DateTime now);

  /// 设置某成员准备状态。
  PartyState setReady(String memberId, bool isReady, DateTime now);

  /// 设置某队友实时状态（休息 / 离线 / 刚加入 / 专注 / 抵达）。
  ///
  /// 切换那一刻的已跑里程会被冻结为该状态的基准，后续按新状态推进。
  PartyState setTeammateStatus(
    String memberId,
    TeammateStatus status,
    DateTime now,
  );

  /// 中途加入。房间已满或成员重复时原样返回当前状态（可用 `state.isFull` 判断）。
  PartyState addMember({
    required String memberId,
    required String nickname,
    required String avatarId,
    DateTime? now,
  });

  /// 移出成员（不允许移出自己 / 队长）。
  PartyState removeMember(String memberId, DateTime now);

  /// 全员出发。
  PartyState start(DateTime now);

  /// 结束本场。
  PartyState finish(DateTime now);
}
