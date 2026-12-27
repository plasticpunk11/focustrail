import '../models/aspiration.dart';

/// 心愿本地存储接口（IO 落 drift；Web 内存态）。
abstract interface class AspirationStore {
  Stream<List<Aspiration>> watchAll();

  Future<List<Aspiration>> getAll();

  Future<void> upsert(Aspiration aspiration);

  Future<void> delete(String id);
}
