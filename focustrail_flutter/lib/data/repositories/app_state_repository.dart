import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/support/date_key.dart';

/// 单行应用状态仓库（引导、Pro、streak、偏好、专注快照、课表抑制）。
///
/// `app_state` 只有一行，却被专注快照（每 5 s）、日程出发、结算 streak、
/// 引导、商店等多个入口并发写。因此写路径一律走**字段级 UPDATE**
/// （`UPDATE app_state SET col = ?`）：不读整行、不做整行覆盖，
/// 不同字段的并发写在 SQL 层天然不冲突（跨实例、跨 isolate 都成立）。
class AppStateRepository {
  AppStateRepository(this._db);

  final AppDatabase _db;

  Stream<AppStateData> watch() =>
      (_db.select(_db.appState)..limit(1)).watchSingle().map(_toModel);

  Future<AppStateData> get() async {
    final AppStateRow row = await (_db.select(
      _db.appState,
    )..limit(1)).getSingle();
    return _toModel(row);
  }

  Future<void> _write(AppStateCompanion companion) async {
    await (_db.update(
      _db.appState,
    )..where((t) => t.id.equals(1))).write(companion);
  }

  Future<void> save(AppStateData state) => _write(_toCompanion(state));

  /// 读-改-写。仅用于「读多列 → 算 → 写多列」的复合更新（streak 等），
  /// 并放进事务避免与其他写交错；单字段写请用下面的意图化 setter。
  Future<AppStateData> update(
    AppStateData Function(AppStateData current) transform,
  ) async {
    return _db.transaction(() async {
      final AppStateData current = await get();
      final AppStateData next = transform(current);
      await save(next);
      return next;
    });
  }

  Future<void> setHasSeenOnboarding(bool value) =>
      _write(AppStateCompanion(hasSeenOnboarding: Value<bool>(value)));

  Future<void> setPro(bool value) =>
      _write(AppStateCompanion(isPro: Value<bool>(value)));

  Future<void> setSeededAt(String? iso) =>
      _write(AppStateCompanion(seededAt: Value<String?>(iso)));

  Future<void> setLastDeparturePrefs(String tagId, TimerMode timerMode) =>
      _write(
        AppStateCompanion(
          lastTagId: Value<String>(tagId),
          lastTimerMode: Value<String>(timerMode.wire),
        ),
      );

  Future<void> saveSnapshot(ActiveFocusSnapshot snapshot) => _write(
    AppStateCompanion(
      activeFocusSnapshot: Value<String?>(jsonEncode(snapshot.toJson())),
    ),
  );

  Future<void> clearSnapshot() => _write(
    const AppStateCompanion(activeFocusSnapshot: Value<String?>(null)),
  );

  /// 结算写入：streak + 活跃日期 + 清空快照（一次 UPDATE，不读整行）。
  Future<void> setStreak({
    required int streakDays,
    required String lastActiveDate,
    bool clearSnapshot = false,
  }) => _write(
    AppStateCompanion(
      streakDays: Value<int>(streakDays),
      lastActiveDate: Value<String>(lastActiveDate),
      activeFocusSnapshot: clearSnapshot
          ? const Value<String?>(null)
          : const Value<String?>.absent(),
    ),
  );

  /// 标记某课表条目「当天已出发」，并顺带清理非当天的旧记录。
  ///
  /// 读一次 `plan_started_json` 只为清理旧日期，写回只更新这一列。
  Future<void> markPlanStarted(String itemId, {DateTime? now}) async {
    final AppStateData state = await get();
    final String today = dateKey((now ?? DateTime.now()).toLocal());
    final Map<String, String> next = <String, String>{
      for (final MapEntry<String, String> e in state.planStarted.entries)
        if (e.value == today) e.key: e.value,
    };
    next[itemId] = today;
    await _write(
      AppStateCompanion(planStartedJson: Value<String>(jsonEncode(next))),
    );
  }

  /// 重置用户状态字段（清空数据 / 重建演示时用）；权益与首启标记不由这里处理。
  Future<void> resetUserState({
    bool hasSeenOnboarding = true,
    int streakDays = 0,
    String lastActiveDate = '',
    String lastTagId = 'tag-work',
    TimerMode lastTimerMode = TimerMode.countdown,
  }) => _write(
    AppStateCompanion(
      hasSeenOnboarding: Value<bool>(hasSeenOnboarding),
      streakDays: Value<int>(streakDays),
      lastActiveDate: Value<String>(lastActiveDate),
      lastTagId: Value<String>(lastTagId),
      lastTimerMode: Value<String>(lastTimerMode.wire),
      activeFocusSnapshot: const Value<String?>(null),
      planStartedJson: const Value<String>('{}'),
    ),
  );

  AppStateData _toModel(AppStateRow row) {
    final String? raw = row.activeFocusSnapshot;
    return AppStateData(
      hasSeenOnboarding: row.hasSeenOnboarding,
      isPro: row.isPro,
      streakDays: row.streakDays,
      lastActiveDate: row.lastActiveDate,
      lastTagId: row.lastTagId,
      lastTimerMode:
          TimerMode.fromWireOrNull(row.lastTimerMode) ?? TimerMode.countdown,
      activeFocusSnapshot: raw == null
          ? null
          : ActiveFocusSnapshot.fromJson(
              jsonDecode(raw) as Map<String, dynamic>,
            ),
      planStarted: _decodePlanStarted(row.planStartedJson),
      seededAt: row.seededAt,
    );
  }

  AppStateCompanion _toCompanion(AppStateData state) => AppStateCompanion(
    hasSeenOnboarding: Value<bool>(state.hasSeenOnboarding),
    isPro: Value<bool>(state.isPro),
    streakDays: Value<int>(state.streakDays),
    lastActiveDate: Value<String>(state.lastActiveDate),
    lastTagId: Value<String>(state.lastTagId),
    lastTimerMode: Value<String>(state.lastTimerMode.wire),
    activeFocusSnapshot: Value<String?>(
      state.activeFocusSnapshot == null
          ? null
          : jsonEncode(state.activeFocusSnapshot!.toJson()),
    ),
    planStartedJson: Value<String>(jsonEncode(state.planStarted)),
    seededAt: Value<String?>(state.seededAt),
  );

  Map<String, String> _decodePlanStarted(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) {
        return <String, String>{
          for (final MapEntry<dynamic, dynamic> e in decoded.entries)
            '${e.key}': '${e.value}',
        };
      }
    } on Object {
      // 脏数据回退为空。
    }
    return const <String, String>{};
  }
}
