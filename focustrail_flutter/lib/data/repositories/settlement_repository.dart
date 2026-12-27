import '../../domain/models/focus_session.dart';
import '../../domain/models/roam_session.dart';
import '../../domain/models/trek.dart';
import '../database/app_database.dart';
import 'app_state_repository.dart';
import 'roam_session_repository.dart';
import 'session_repository.dart';
import 'trek_repository.dart';

/// 结算事务：会话 / trek / streak 一次落库。
///
/// 全部在一个 drift transaction 内完成，避免「会话已写入但 trek 未更新」的中间态。
class SettlementRepository {
  SettlementRepository(this._db);

  final AppDatabase _db;

  Future<void> apply({
    required Trek trek,
    required FocusSession session,
    required int streakDays,
    required String lastActiveDate,
    RoamSession? roamSession,
  }) async {
    await _db.transaction(() async {
      await TrekRepository(_db).upsert(trek);

      await SessionRepository(_db).insert(session);

      if (roamSession != null) {
        await RoamSessionRepository(_db).upsert(roamSession);
      }

      // 字段级 UPDATE：不整行覆盖，避免与其他并发写（快照/偏好）互相踩踏。
      await AppStateRepository(_db).setStreak(
        streakDays: streakDays,
        lastActiveDate: lastActiveDate,
        clearSnapshot: true,
      );
    });
  }
}
