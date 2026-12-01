import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';

/// 基地 HUD / 场景所需的聚合数值（迁移计划附录 C.7）。
///
/// 全部由 Provider 从数据库流 + 目录派生，UI 不自行计算业务口径。
class CabinStats {
  const CabinStats({
    required this.journalCount,
    required this.photoCount,
    required this.souvenirCount,
    required this.encounterCount,
    required this.completedCount,
    required this.totalFocusSeconds,
    required this.unlockedPropKeys,
  });

  const CabinStats.empty()
    : journalCount = 0,
      photoCount = 0,
      souvenirCount = 0,
      encounterCount = 0,
      completedCount = 0,
      totalFocusSeconds = 0,
      unlockedPropKeys = const <CabinPropKey>{};

  /// 日记本条目数（书桌徽标）。
  final int journalCount;

  /// 足迹照片数（照片墙徽标）。
  final int photoCount;

  /// 已获得纪念品数（陈列柜徽标 + 陈列件数）。
  final int souvenirCount;

  /// 已解锁奇遇数（明信片架徽标 + 卡片数）。
  final int encounterCount;

  /// 已完成旅程数（地图桌徽标 + 旗帜数）。
  final int completedCount;

  /// 全部会话的有效时长合计（秒）。
  final double totalFocusSeconds;

  /// 已解锁奇遇映射出的摆件集合（去重）。
  final Set<CabinPropKey> unlockedPropKeys;

  int get totalFocusHours => (totalFocusSeconds / 3600).floor();

  /// `completed>=5 → 3`，`>=2 → 2`，否则 `1`。
  int get baseTier => baseTierFor(completedCount);

  /// `hours>=100 → 3`，`>=10 → 2`，否则 `1`。
  int get fireLevel => fireLevelFor(totalFocusHours);

  /// 陈列柜可见件数：`min(7, max(2, souvenir+1))`。
  int get cabinetItems => math.min(7, math.max(2, souvenirCount + 1));

  /// 地图桌旗帜：`min(5, max(2, completed+1))`。
  int get flagCount => math.min(5, math.max(2, completedCount + 1));

  /// 明信片架卡片：`min(4, max(1, encounter))`。
  int get postcardCount => math.min(4, math.max(1, encounterCount));

  static int baseTierFor(int completedCount) =>
      completedCount >= 5 ? 3 : (completedCount >= 2 ? 2 : 1);

  static int fireLevelFor(int totalHours) =>
      totalHours >= 100 ? 3 : (totalHours >= 10 ? 2 : 1);

  /// 徽标文案：无徽标的物件（沙发 / 壁炉）返回 null。
  String? badgeText(CabinBadge badge) => switch (badge) {
    CabinBadge.journal => '$journalCount',
    CabinBadge.souvenir => '$souvenirCount',
    CabinBadge.photo => '$photoCount',
    CabinBadge.footprint => '$completedCount',
    CabinBadge.encounter => '$encounterCount',
    CabinBadge.none => null,
  };

  /// 带徽标的计数（Dock 使用；无徽标时为 null）。
  int? countFor(CabinBadge badge) => switch (badge) {
    CabinBadge.journal => journalCount,
    CabinBadge.souvenir => souvenirCount,
    CabinBadge.photo => photoCount,
    CabinBadge.footprint => completedCount,
    CabinBadge.encounter => encounterCount,
    CabinBadge.none => null,
  };
}

/// 基地物件徽标类型（与 Web `OBJECT_LABELS.badgeKey` 一致）。
enum CabinBadge { journal, souvenir, photo, footprint, encounter, none }

/// 基地聚合数据：treks / sessions / 日记 / 照片 / 奇遇 / 纪念品。
final Provider<CabinStats> cabinStatsProvider = Provider<CabinStats>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  final List<JournalEntry> journals =
      ref.watch(journalEntriesProvider).valueOrNull ?? const <JournalEntry>[];
  final List<TripPhoto> photos =
      ref.watch(tripPhotosProvider).valueOrNull ?? const <TripPhoto>[];
  final List<UnlockedEncounter> encounters =
      ref.watch(unlockedEncountersProvider).valueOrNull ??
      const <UnlockedEncounter>[];
  final Set<String> souvenirs =
      ref.watch(souvenirIdsProvider).valueOrNull ?? const <String>{};
  final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;

  final Set<String> unlockedIds = <String>{
    for (final UnlockedEncounter encounter in encounters) encounter.encounterId,
  };
  final Set<CabinPropKey> propKeys = <CabinPropKey>{};
  if (catalog != null) {
    for (final TrailEncounter encounter in catalog.encounters) {
      if (unlockedIds.contains(encounter.id)) {
        propKeys.add(encounter.cabinPropKey);
      }
    }
  }

  return CabinStats(
    journalCount: journals.length,
    photoCount: photos.length,
    souvenirCount: souvenirs.length,
    encounterCount: encounters.length,
    completedCount: treks
        .where((Trek trek) => trek.status == TrekStatus.finished)
        .length,
    totalFocusSeconds: sessions.fold<double>(
      0,
      (double sum, FocusSession session) => sum + session.effectiveSeconds,
    ),
    unlockedPropKeys: Set<CabinPropKey>.unmodifiable(propKeys),
  );
});

/// 物件标签显隐（对齐 Web 的 `showLabels`，默认开启）。
class CabinLabelsController extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final NotifierProvider<CabinLabelsController, bool> cabinShowLabelsProvider =
    NotifierProvider<CabinLabelsController, bool>(CabinLabelsController.new);

/// 本地小时（视图层每 60 秒 `ref.invalidate` 刷新一次，与 Web 的
/// `setInterval(60_000)` 一致；定时器由页面持有，便于测试与销毁）。
///
/// 使用注入的 [clockProvider]，保证单测可控。
final Provider<int> cabinHourProvider = Provider<int>(
  (ref) => ref.watch(clockProvider)().hour,
);

/// `hour >= 18 || hour < 6` 为星夜。
final Provider<bool> cabinIsNightProvider = Provider<bool>(
  (ref) => isNightHour(ref.watch(cabinHourProvider)),
);

bool isNightHour(int hour) => hour >= 18 || hour < 6;
