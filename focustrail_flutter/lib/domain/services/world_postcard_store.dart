import '../models/world_postcard_record.dart';

/// 世界明信片记录本地存储接口（IO 落 drift；Web 内存态）。
abstract interface class WorldPostcardStore {
  Stream<List<WorldPostcardRecord>> watchAll();

  Future<List<WorldPostcardRecord>> getAll();

  Future<void> upsert(WorldPostcardRecord record);

  Future<void> delete(String id);
}
