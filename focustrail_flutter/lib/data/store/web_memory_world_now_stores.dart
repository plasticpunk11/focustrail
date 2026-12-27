import 'dart:async';

import '../../domain/models/aspiration.dart';
import '../../domain/models/future_letter.dart';
import '../../domain/models/world_postcard_record.dart';
import '../../domain/services/aspiration_store.dart';
import '../../domain/services/future_letter_store.dart';
import '../../domain/services/world_postcard_store.dart';

/// Web 预览：心愿内存态存储（不持久化）。
class WebMemoryAspirationStore implements AspirationStore {
  final List<Aspiration> _items = <Aspiration>[];
  final StreamController<List<Aspiration>> _controller =
      StreamController<List<Aspiration>>.broadcast();

  @override
  Stream<List<Aspiration>> watchAll() async* {
    yield List<Aspiration>.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<Aspiration>> getAll() async =>
      List<Aspiration>.unmodifiable(_items);

  @override
  Future<void> upsert(Aspiration aspiration) async {
    final int index = _items.indexWhere(
      (Aspiration a) => a.id == aspiration.id,
    );
    if (index >= 0) {
      _items[index] = aspiration;
    } else {
      _items.add(aspiration);
    }
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((Aspiration a) => a.id == id);
    _emit();
  }

  void _emit() => _controller.add(List<Aspiration>.unmodifiable(_items));
}

/// Web 预览：未来信内存态存储（不持久化）。
class WebMemoryFutureLetterStore implements FutureLetterStore {
  final List<FutureLetter> _items = <FutureLetter>[];
  final StreamController<List<FutureLetter>> _controller =
      StreamController<List<FutureLetter>>.broadcast();

  @override
  Stream<List<FutureLetter>> watchAll() async* {
    yield List<FutureLetter>.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<FutureLetter>> getAll() async =>
      List<FutureLetter>.unmodifiable(_items);

  @override
  Future<void> upsert(FutureLetter letter) async {
    final int index = _items.indexWhere((FutureLetter l) => l.id == letter.id);
    if (index >= 0) {
      _items[index] = letter;
    } else {
      _items.add(letter);
    }
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((FutureLetter l) => l.id == id);
    _emit();
  }

  void _emit() => _controller.add(List<FutureLetter>.unmodifiable(_items));
}

/// Web 预览：世界明信片记录内存态存储（不持久化）。
class WebMemoryWorldPostcardStore implements WorldPostcardStore {
  final List<WorldPostcardRecord> _items = <WorldPostcardRecord>[];
  final StreamController<List<WorldPostcardRecord>> _controller =
      StreamController<List<WorldPostcardRecord>>.broadcast();

  @override
  Stream<List<WorldPostcardRecord>> watchAll() async* {
    yield List<WorldPostcardRecord>.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<WorldPostcardRecord>> getAll() async =>
      List<WorldPostcardRecord>.unmodifiable(_items);

  @override
  Future<void> upsert(WorldPostcardRecord record) async {
    final int index = _items.indexWhere(
      (WorldPostcardRecord r) => r.id == record.id,
    );
    if (index >= 0) {
      _items[index] = record;
    } else {
      _items.add(record);
    }
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((WorldPostcardRecord r) => r.id == id);
    _emit();
  }

  void _emit() =>
      _controller.add(List<WorldPostcardRecord>.unmodifiable(_items));
}
