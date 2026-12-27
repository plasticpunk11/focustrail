import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';

/// 漫游会话仓库（`roam_sessions`，schema v13）。
class RoamSessionRepository {
  RoamSessionRepository(this._db);

  final AppDatabase _db;

  Stream<List<RoamSession>> watchAll() =>
      (_db.select(_db.roamSessions)
            ..orderBy(<OrderClauseGenerator<$RoamSessionsTable>>[
              (t) =>
                  OrderingTerm(expression: t.endedAt, mode: OrderingMode.desc),
            ]))
          .watch()
          .map(_toModels);

  Future<List<RoamSession>> getAll() async {
    final List<RoamSessionRow> rows =
        await (_db.select(
              _db.roamSessions,
            )..orderBy(<OrderClauseGenerator<$RoamSessionsTable>>[
              (t) =>
                  OrderingTerm(expression: t.endedAt, mode: OrderingMode.desc),
            ]))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  /// 幂等写入：同一 id 重试不抛主键冲突。
  Future<void> upsert(RoamSession session) =>
      _db.into(_db.roamSessions).insertOnConflictUpdate(_toCompanion(session));

  Future<void> clear() => _db.delete(_db.roamSessions).go();

  List<RoamSession> _toModels(List<RoamSessionRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  RoamSession _toModel(RoamSessionRow row) => RoamSession(
    id: row.id,
    routeId: row.routeId,
    placeId: row.placeId,
    seed: row.seed,
    graphVersion: row.graphVersion,
    algorithmVersion: row.algorithmVersion,
    startedAt: row.startedAt,
    endedAt: row.endedAt,
    distanceM: row.distanceM,
    effectiveSeconds: row.effectiveSeconds,
    durationMinutes: row.durationMinutes,
    timerMode: row.timerMode,
    encounters: _decodeEncounters(row.encountersJson),
    journalPageId: row.journalPageId,
    trekId: row.trekId,
    sessionId: row.sessionId,
    routeSnapshotJson: row.routeSnapshotJson,
  );

  RoamSessionsCompanion _toCompanion(RoamSession s) =>
      RoamSessionsCompanion.insert(
        id: s.id,
        routeId: s.routeId,
        placeId: s.placeId,
        seed: s.seed,
        graphVersion: Value<String?>(s.graphVersion),
        algorithmVersion: Value<String?>(s.algorithmVersion),
        startedAt: s.startedAt,
        endedAt: s.endedAt,
        distanceM: s.distanceM,
        effectiveSeconds: s.effectiveSeconds,
        durationMinutes: s.durationMinutes,
        timerMode: s.timerMode,
        encountersJson: Value<String>(
          jsonEncode(
            s.encounters.map((RoamEncounter e) => e.toJson()).toList(),
          ),
        ),
        journalPageId: Value<String?>(s.journalPageId),
        trekId: Value<String?>(s.trekId),
        sessionId: Value<String?>(s.sessionId),
        routeSnapshotJson: Value<String?>(s.routeSnapshotJson),
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );

  List<RoamEncounter> _decodeEncounters(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<Object?, Object?>>()
            .map(
              (Map<Object?, Object?> e) =>
                  RoamEncounter.fromJson(e.cast<String, dynamic>()),
            )
            .toList(growable: false);
      }
    } on Object {
      // 脏数据回退为空列表。
    }
    return const <RoamEncounter>[];
  }
}
