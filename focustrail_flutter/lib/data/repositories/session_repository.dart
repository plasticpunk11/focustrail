import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';

/// 专注会话仓库。
class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  Stream<List<FocusSession>> watchAll() =>
      (_db.select(_db.focusSessions)
            ..orderBy(<OrderClauseGenerator<$FocusSessionsTable>>[
              (t) =>
                  OrderingTerm(expression: t.endedAt, mode: OrderingMode.desc),
            ]))
          .watch()
          .map(_toModels);

  Future<List<FocusSession>> getAll() async {
    final List<FocusSessionRow> rows =
        await (_db.select(
              _db.focusSessions,
            )..orderBy(<OrderClauseGenerator<$FocusSessionsTable>>[
              (t) =>
                  OrderingTerm(expression: t.endedAt, mode: OrderingMode.desc),
            ]))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<List<FocusSession>> getForRoute(String routeId) async {
    final List<FocusSessionRow> rows = await (_db.select(
      _db.focusSessions,
    )..where((t) => t.routeId.equals(routeId))).get();
    return rows.map(_toModel).toList(growable: false);
  }

  /// 幂等写入：同一 id 重试（双击/竞态）不抛主键冲突、不回滚整个结算事务。
  Future<void> insert(FocusSession session) =>
      _db.into(_db.focusSessions).insertOnConflictUpdate(_toCompanion(session));

  Future<void> insertAll(List<FocusSession> sessions) async {
    if (sessions.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAll(_db.focusSessions, sessions.map(_toCompanion).toList());
    });
  }

  Future<void> replaceAll(List<FocusSession> sessions) async {
    await _db.transaction(() async {
      await _db.delete(_db.focusSessions).go();
      await insertAll(sessions);
    });
  }

  Future<void> clear() => _db.delete(_db.focusSessions).go();

  List<FocusSession> _toModels(List<FocusSessionRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  FocusSession _toModel(FocusSessionRow row) => FocusSession(
    id: row.id,
    trekId: row.trekId,
    routeId: row.routeId,
    startedAt: row.startedAt,
    endedAt: row.endedAt,
    effectiveSeconds: row.effectiveSeconds,
    metersEarned: row.metersEarned,
    pauseSeconds: row.pauseSeconds,
    distractSeconds: row.distractSeconds,
    distractCount: row.distractCount,
    convertRate:
        ConvertRate.fromWireOrNull(row.convertRate) ?? ConvertRate.rate100,
    tagId: row.tagId,
    planOccurrenceId: row.planOccurrenceId,
    timerMode: row.timerMode == null
        ? null
        : TimerMode.fromWireOrNull(row.timerMode!),
    plannedSeconds: row.plannedSeconds,
  );

  FocusSessionsCompanion _toCompanion(FocusSession s) =>
      FocusSessionsCompanion.insert(
        id: s.id,
        trekId: s.trekId,
        routeId: s.routeId,
        startedAt: s.startedAt,
        endedAt: s.endedAt,
        effectiveSeconds: s.effectiveSeconds,
        metersEarned: s.metersEarned,
        pauseSeconds: s.pauseSeconds,
        distractSeconds: s.distractSeconds,
        distractCount: s.distractCount,
        convertRate: s.convertRate.metersPerMinute,
        tagId: Value<String?>(s.tagId),
        planOccurrenceId: Value<String?>(s.planOccurrenceId),
        timerMode: Value<String?>(s.timerMode?.wire),
        plannedSeconds: Value<double?>(s.plannedSeconds),
      );
}
