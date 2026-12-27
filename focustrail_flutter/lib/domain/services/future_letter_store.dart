import '../models/future_letter.dart';

/// 未来信本地存储接口（IO 落 drift；Web 内存态）。
abstract interface class FutureLetterStore {
  Stream<List<FutureLetter>> watchAll();

  Future<List<FutureLetter>> getAll();

  Future<void> upsert(FutureLetter letter);

  Future<void> delete(String id);
}
