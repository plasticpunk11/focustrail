import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../domain/models/party.dart';
import 'local_party_source.dart';
import 'party_source.dart';

/// 组队数据源（第一期本地内存；测试与 Web 预览可覆盖）。
///
/// 数据源不读 Locale：机器人昵称由调用方（`party_create_sheet`）按当前
/// 语言解析后通过 `createRoom(robots: ...)` 注入，避免切换语言后沿用旧文案。
final Provider<PartySource> partySourceProvider = Provider<PartySource>((ref) {
  return LocalPartySource();
});

/// 独立组队控制器：只产出 `PartyState`，不接管本机专注计时。
///
/// 与 `FocusSessionController` 完全解耦：组队是本机专注之上的一层展示，
/// 本机里程由专注引擎通过 [updateSelfMeters] 注入。
class PartyController extends Notifier<PartyState?> {
  PartySource get _source => ref.read(partySourceProvider);

  DateTime _now([DateTime? now]) => now ?? ref.read(clockProvider)();

  PartyState _set(PartyState next) {
    state = next;
    return next;
  }

  void _requireActive() {
    if (state == null) {
      // i18n-ignore: 内部异常消息
      throw StateError('尚未创建房间，请先调用 createRoom');
    }
  }

  @override
  PartyState? build() => null;

  PartyState createRoom({
    required String routeId,
    required double routeDistanceMeters,
    required String hostNickname,
    String hostAvatarId = 'dark',
    PartyGoal? goal,
    int maxMembers = 4,
    int? initialRobotCount,
    List<RobotTeammateSpec>? robots,
    String inviteCode = 'WUGONG',
    DateTime? now,
  }) {
    return _set(
      _source.createRoom(
        routeId: routeId,
        routeDistanceMeters: routeDistanceMeters,
        hostNickname: hostNickname,
        hostAvatarId: hostAvatarId,
        goal: goal,
        maxMembers: maxMembers,
        initialRobotCount: initialRobotCount,
        robots: robots,
        inviteCode: inviteCode,
        now: _now(now),
      ),
    );
  }

  PartyState setReady(String memberId, bool isReady, {DateTime? now}) {
    _requireActive();
    return _set(_source.setReady(memberId, isReady, _now(now)));
  }

  PartyState setTeammateStatus(
    String memberId,
    TeammateStatus status, {
    DateTime? now,
  }) {
    _requireActive();
    return _set(_source.setTeammateStatus(memberId, status, _now(now)));
  }

  PartyState join({
    required String memberId,
    required String nickname,
    required String avatarId,
    DateTime? now,
  }) {
    _requireActive();
    return _set(
      _source.addMember(
        memberId: memberId,
        nickname: nickname,
        avatarId: avatarId,
        now: _now(now),
      ),
    );
  }

  PartyState removeMember(String memberId, {DateTime? now}) {
    _requireActive();
    return _set(_source.removeMember(memberId, _now(now)));
  }

  PartyState start({DateTime? now}) {
    _requireActive();
    return _set(_source.start(_now(now)));
  }

  PartyState tick({DateTime? now}) {
    _requireActive();
    return _set(_source.stateAt(_now(now)));
  }

  PartyState updateSelfMeters(double runWalkedMeters, {DateTime? now}) {
    _requireActive();
    return _set(_source.updateSelfMeters(runWalkedMeters, _now(now)));
  }

  PartyState finish({DateTime? now}) {
    _requireActive();
    return _set(_source.finish(_now(now)));
  }

  /// 清空当前房间（「再来一次」先 reset 再 createRoom）。
  void reset() {
    state = null;
    ref.invalidate(partySourceProvider);
  }
}

final NotifierProvider<PartyController, PartyState?> partyControllerProvider =
    NotifierProvider<PartyController, PartyState?>(PartyController.new);
