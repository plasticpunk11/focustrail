import '../models/active_focus_snapshot.dart';
import '../models/departure_config.dart';
import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/focus_tag.dart';
import '../models/journey_whisper.dart';
import '../models/plan_item.dart';
import '../models/plan_occurrence_override.dart';
import '../models/roam_encounter.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import '../models/settlement_result.dart';
import '../models/trek.dart';
import '../models/user_settings.dart';
import 'trek_progress_engine.dart';

/// 漫游结算附加信息：无终点、不截断里程，落一条 `roam_sessions`。
class RoamSettlementInfo {
  const RoamSettlementInfo({
    required this.placeId,
    required this.seed,
    this.graphVersion,
    this.algorithmVersion,
    required this.encounters,
    required this.routeSnapshotJson,
    required this.walkedMeters,
  });

  final String placeId;
  final String seed;
  final String? graphVersion;
  final String? algorithmVersion;
  final List<RoamEncounter> encounters;
  final String routeSnapshotJson;
  final double walkedMeters;
}

/// 一次结算请求（UI → Store → Engine/Repository）。
class SettlementRequest {
  const SettlementRequest({
    required this.route,
    required this.config,
    required this.effectiveSeconds,
    this.sessionMeters,
    required this.pauseSeconds,
    required this.distractSeconds,
    required this.distractCount,
    required this.startedAtIso,
    this.abandoned = false,
    this.roam,
    this.journeyWhispers = const <JourneyWhisper>[],
  });

  final Route route;
  final DepartureConfig config;
  final double effectiveSeconds;

  /// 会话实际新增里程；旧档位快照恢复时用于保留迁移前累计。
  final double? sessionMeters;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;

  /// 会话开始时刻（ISO-8601，UTC）。
  final String startedAtIso;
  final bool abandoned;

  /// 非空表示本次为漫游会话（不自动完成路线、不截断里程、写 `roam_sessions`）。
  final RoamSettlementInfo? roam;

  /// 本次专注出现的「此刻在路上」第一人称感受。
  final List<JourneyWhisper> journeyWhispers;
}

/// Phase 3 专注闭环所需的持久化门面。
///
/// IO 平台落到 drift；Web 预览使用内存态实现（不持久化，迁移计划附录 A）。
/// 控制器只依赖本接口，不直接触碰数据库。
abstract interface class FocusStore {
  Stream<List<Trek>> watchTreks();

  Stream<List<FocusSession>> watchSessions();

  /// 漫游会话记录（`roam_sessions`；M4 结算/手账/统计消费）。
  Stream<List<RoamSession>> watchRoamSessions();

  Future<void> saveRoamSession(RoamSession session);

  Stream<List<FocusTag>> watchFocusTags();

  /// 局部更新设置。
  Future<void> updateSettings(
    UserSettings Function(UserSettings current) transform,
  );

  Future<FocusTag> addFocusTag(String name, {TagColorKey? colorKey});

  Future<void> updateFocusTag(FocusTag tag);

  /// 被历史数据引用时写 archivedAt 软删除；完全未引用时硬删除。
  Future<void> deleteFocusTag(String id);

  /// 记住上次出发偏好（标签与计时模式）。
  Future<void> setLastDeparturePrefs(String tagId, TimerMode timerMode);

  Future<void> saveSnapshot(ActiveFocusSnapshot snapshot);

  Future<void> clearSnapshot();

  /// 结算并落库；数值口径见迁移计划附录 C.1。
  Future<SettlementResult> settle(SettlementRequest request, {DateTime? now});

  /// 选择 / 恢复路线（免费版搁置上限见附录 C.4）。
  ///
  /// 拒绝时不改变 treks，返回 `reason` 供 UI 提示。
  Future<TrekSelectionResult> selectOrResumeRoute(
    String routeId, {
    required bool isPro,
    DateTime? now,
  });

  /// 重走已完成路线：现有 active 置 paused，新建 0 里程 trek。
  Future<List<Trek>> restartCompletedRoute(String routeId, {DateTime? now});

  /// 已解锁的付费路线 id（免费路线不在其中，与 Web `unlockedRouteIds` 一致）。
  Stream<Set<String>> watchUnlockedRouteIds();

  /// 单路线买断：写入 `unlocked_routes`。
  Future<void> unlockRoute(String routeId);

  /// Pro Demo：置 `isPro=true` 并解锁全部路线（对齐 Web `activateProDemo`）。
  Future<void> activateProDemo(List<String> allRouteIds);

  /// 恢复购买 Demo：返回已解锁路线数量（不改变状态）。
  Future<int> restorePurchases();

  Future<void> setHasSeenOnboarding(bool value);

  /// 重建 demo seed 并保持已看过引导（设置页「重置 demo 数据」）。
  Future<void> resetDemoData();

  /// 清空全部业务数据（移动端新增，用于空态走查）。
  Future<void> clearAllData();

  // ---------------------------------------------------------------------------
  // 日程条目（可重复）：一条规则表达多天。
  // ---------------------------------------------------------------------------

  Stream<List<PlanItem>> watchPlanItems();

  /// 标记某日程条目「当天已出发」，用于到点提醒抑制。
  Future<void> markPlanItemStarted(String itemId, {DateTime? now});

  Future<void> upsertPlanItem(PlanItem item);

  /// 原子保存系列 + 需要写入/删除的单次覆盖。
  Future<void> savePlanItem(
    PlanItem item, {
    List<PlanOccurrenceOverride> upsertOverrides =
        const <PlanOccurrenceOverride>[],
    List<String> deleteOverrideIds = const <String>[],
  });

  /// 「本次及以后」：同一事务内保存旧系列、新系列并迁移覆盖。
  Future<void> splitPlanItem({
    required PlanItem updatedOld,
    required PlanItem newItem,
    List<PlanOccurrenceOverride> upsertOverrides =
        const <PlanOccurrenceOverride>[],
    List<String> deleteOverrideIds = const <String>[],
  });

  /// 删除条目及其全部单次覆盖。
  Future<void> deletePlanItem(String id);

  /// 标签被删除 / 归档时，把条目与例外回退到剩余第一个标签。
  Future<void> clearPlanItemTag(String tagId);
}
