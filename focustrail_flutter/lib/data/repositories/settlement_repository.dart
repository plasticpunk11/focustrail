import '../../domain/models/encounter.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/journal_entry.dart';
import '../../domain/models/trek.dart';
import '../../domain/models/trip_photo.dart';
import '../database/app_database.dart';
import 'app_state_repository.dart';
import 'encounter_repository.dart';
import 'journal_repository.dart';
import 'photo_repository.dart';
import 'session_repository.dart';
import 'trek_repository.dart';
import 'unlock_repository.dart';

/// 结算事务：会话 / trek / 日记 / 照片 / 奇遇 / 纪念品 / streak 一次落库。
///
/// 全部在一个 drift transaction 内完成，避免「会话已写入但 trek 未更新」的中间态。
class SettlementRepository {
  SettlementRepository(this._db);

  final AppDatabase _db;

  Future<void> apply({
    required Trek trek,
    required FocusSession session,
    required List<JournalEntry> journals,
    required List<TripPhoto> photos,
    required List<UnlockedEncounter> encounters,
    required String? souvenirId,
    required int streakDays,
    required String lastActiveDate,
  }) async {
    await _db.transaction(() async {
      final TrekRepository treks = TrekRepository(_db);
      await treks.upsert(trek);

      await SessionRepository(_db).insert(session);

      if (journals.isNotEmpty) {
        await JournalRepository(_db).insertAll(journals);
      }
      if (photos.isNotEmpty) {
        await PhotoRepository(_db).insertAll(photos);
      }
      if (encounters.isNotEmpty) {
        await EncounterRepository(_db).insertAll(encounters);
      }
      if (souvenirId != null) {
        await UnlockRepository(_db).addSouvenirIds(<String>[souvenirId]);
      }

      await AppStateRepository(_db).update(
        (current) => current.copyWith(
          streakDays: streakDays,
          lastActiveDate: lastActiveDate,
          clearActiveFocusSnapshot: true,
        ),
      );
    });
  }
}
