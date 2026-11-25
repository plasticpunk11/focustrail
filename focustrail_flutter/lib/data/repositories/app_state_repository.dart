import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';

/// 单行应用状态仓库（引导、Pro、streak、偏好、专注快照）。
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

  Future<void> save(AppStateData state) => (_db.update(
    _db.appState,
  )..where((t) => t.id.equals(1))).write(_toCompanion(state));

  /// 读-改-写（单行状态）。
  Future<AppStateData> update(
    AppStateData Function(AppStateData current) transform,
  ) async {
    final AppStateData current = await get();
    final AppStateData next = transform(current);
    await save(next);
    return next;
  }

  Future<void> setHasSeenOnboarding(bool value) =>
      update((AppStateData s) => s.copyWith(hasSeenOnboarding: value));

  Future<void> setPro(bool value) =>
      update((AppStateData s) => s.copyWith(isPro: value));

  Future<void> setLastDeparturePrefs(String tagId, TimerMode timerMode) =>
      update(
        (AppStateData s) =>
            s.copyWith(lastTagId: tagId, lastTimerMode: timerMode),
      );

  Future<void> saveSnapshot(ActiveFocusSnapshot snapshot) =>
      update((AppStateData s) => s.copyWith(activeFocusSnapshot: snapshot));

  Future<void> clearSnapshot() =>
      update((AppStateData s) => s.copyWith(clearActiveFocusSnapshot: true));

  AppStateData _toModel(AppStateRow row) {
    final String? raw = row.activeFocusSnapshot;
    return AppStateData(
      hasSeenOnboarding: row.hasSeenOnboarding,
      isPro: row.isPro,
      streakDays: row.streakDays,
      lastActiveDate: row.lastActiveDate,
      lastTagId: row.lastTagId,
      lastTimerMode: TimerMode.fromWire(row.lastTimerMode),
      activeFocusSnapshot: raw == null
          ? null
          : ActiveFocusSnapshot.fromJson(
              jsonDecode(raw) as Map<String, dynamic>,
            ),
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
  );
}
