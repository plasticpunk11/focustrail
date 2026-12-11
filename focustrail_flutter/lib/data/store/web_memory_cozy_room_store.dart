import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals, setEquals;

import '../../../domain/catalog/cozy_collectible_catalog.dart';
import '../../../domain/catalog/cozy_furniture_catalog.dart';
import '../../../domain/models/cozy_diary_entry.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/cozy_outfit.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';

/// Web 内存实现；串行化写操作，刷新 Provider 即重置。
class WebMemoryCozyRoomStore implements CozyRoomStore {
  WebMemoryCozyRoomStore({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final StreamController<CozyProfile> _profiles =
      StreamController<CozyProfile>.broadcast();
  final StreamController<List<CozyFurnitureItem>> _furnitureController =
      StreamController<List<CozyFurnitureItem>>.broadcast();
  final StreamController<Set<String>> _unlockedController =
      StreamController<Set<String>>.broadcast();
  final StreamController<List<CozyDiaryEntry>> _diaryController =
      StreamController<List<CozyDiaryEntry>>.broadcast();
  CozyProfile _profile = const CozyProfile(seedVersion: cozySeedVersion);
  List<CozyFurnitureItem> _furniture = List<CozyFurnitureItem>.of(
    defaultCozyFurniture,
  );
  final Set<String> _unlocked = Set<String>.of(initialCozyCollectibleIds);
  List<CozyDiaryEntry> _diaries = <CozyDiaryEntry>[];
  int _nextDiaryId = 1;
  bool _initialized = false;
  CozyProfile? _lastProfile;
  List<CozyFurnitureItem>? _lastFurniture;
  Set<String>? _lastUnlocked;
  List<CozyDiaryEntry>? _lastDiaries;
  Future<void> _queue = Future<void>.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final Future<T> next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  /// 只在对应数据真正变化时才向该条流广播。
  ///
  /// 此前任何写操作都会向 4 条流全量广播，改家具时 profile 也跟着刷，
  /// 与 IO 侧 drift 的表级 watch 粒度漂移（A3-cozy-07）。
  void _emit() {
    if (_lastProfile != _profile) {
      _lastProfile = _profile;
      _profiles.add(_profile);
    }
    if (!listEquals(_lastFurniture, _furniture)) {
      _lastFurniture = List<CozyFurnitureItem>.unmodifiable(_furniture);
      _furnitureController.add(_lastFurniture!);
    }
    if (!setEquals(_lastUnlocked, _unlocked)) {
      _lastUnlocked = Set<String>.unmodifiable(_unlocked);
      _unlockedController.add(_lastUnlocked!);
    }
    if (!listEquals(_lastDiaries, _diaries)) {
      _lastDiaries = List<CozyDiaryEntry>.unmodifiable(_diaries);
      _diaryController.add(_lastDiaries!);
    }
  }

  @override
  Future<void> ensureSeeded() async {
    if (_initialized) return;
    await _serial(() async {
      if (_initialized) return;
      final DateTime now = _clock();
      _diaries = <CozyDiaryEntry>[
        CozyDiaryEntry(
          id: _nextDiaryId++,
          title: '搬进新卧室的第一天', // i18n-ignore: demo 种子内容
          content:
              '把阳光窗边的书桌摆好了，衣柜和三层抽屉柜也整整齐齐放进斜 45° 的小天地。以后每天的灵感和心情都可以记在这里！', // i18n-ignore: demo 种子内容
          mood: '开心', // i18n-ignore: demo 种子内容
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        CozyDiaryEntry(
          id: _nextDiaryId++,
          title: '夜晚的暖黄台灯', // i18n-ignore: demo 种子内容
          content: '试着点亮床头台灯，低多边形的小角落瞬间变得安静又温暖。', // i18n-ignore: demo 种子内容
          mood: '平静', // i18n-ignore: demo 种子内容
          createdAt: now.subtract(const Duration(hours: 1)),
          updatedAt: now.subtract(const Duration(hours: 1)),
        ),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _initialized = true;
      _emit();
    });
  }

  @override
  Stream<CozyProfile> watchProfile() async* {
    await ensureSeeded();
    yield _profile;
    yield* _profiles.stream;
  }

  @override
  Stream<List<CozyFurnitureItem>> watchFurniture() async* {
    await ensureSeeded();
    yield List<CozyFurnitureItem>.unmodifiable(_furniture);
    yield* _furnitureController.stream;
  }

  @override
  Stream<Set<String>> watchUnlockedCollectibleIds() async* {
    await ensureSeeded();
    yield Set<String>.unmodifiable(_unlocked);
    yield* _unlockedController.stream;
  }

  @override
  Stream<List<CozyDiaryEntry>> watchDiaryEntries() async* {
    await ensureSeeded();
    yield List<CozyDiaryEntry>.unmodifiable(_diaries);
    yield* _diaryController.stream;
  }

  @override
  Future<CozyClaimResult> claimDailyBonus({required String today}) =>
      _serial(() async {
        final result = CozyRoomRules.dailyStatus(_profile, today);
        if (result == CozyClaimResult.claimed) {
          _profile = CozyRoomRules.claimDaily(_profile, today);
        }
        _emit();
        return result;
      });

  @override
  Future<CozyReward?> openChest() => _serial(() async {
    if (_profile.unopenedChests <= 0) return null;
    String? prize;
    for (final item in cozyCollectibles) {
      if (!_unlocked.contains(item.id)) {
        prize = item.id;
        break;
      }
    }
    _profile = CozyRoomRules.openChest(_profile);
    if (prize != null) _unlocked.add(prize);
    _emit();
    return CozyReward(coins: cozyChestCoins, collectibleId: prize);
  });

  @override
  Future<CozyUnlockResult> unlockCollectible(String id, {required int price}) =>
      _serial(() async {
        final result = CozyRoomRules.canUnlock(
          _profile,
          id,
          _unlocked,
          cozyCollectibles.map((item) => item.id),
          price: price,
        );
        if (result == CozyUnlockResult.unlocked) {
          _profile = _profile.copyWith(coins: _profile.coins - price);
          _unlocked.add(id);
          _emit();
        }
        return result;
      });

  @override
  Future<void> updateOutfit(CozyOutfit outfit) => _serial(() async {
    _profile = _profile.copyWith(
      hatId: outfit.hatId,
      hairId: outfit.hairId,
      topColorId: outfit.topColorId,
      bottomColorId: outfit.bottomColorId,
    );
    _emit();
  });

  @override
  Future<CozyMoveResult> moveFurniture(String id, int gx, int gy) => _serial(
    () async {
      final result = CozyRoomRules.canMove(_furniture, id, gx, gy);
      if (result == CozyMoveResult.moved) {
        _furniture = _furniture
            .map((item) => item.id == id ? item.copyWith(gx: gx, gy: gy) : item)
            .toList();
        _emit();
      }
      return result;
    },
  );

  @override
  Future<void> flipFurniture(String id) => _serial(() async {
    _furniture = _furniture
        .map(
          (item) => item.id == id
              ? item.copyWith(orientation: 1 - item.orientation)
              : item,
        )
        .toList();
    _emit();
  });

  @override
  Future<void> toggleFurnitureActive(String id) => _serial(() async {
    _furniture = _furniture
        .map(
          (item) =>
              item.id == id ? item.copyWith(isActive: !item.isActive) : item,
        )
        .toList();
    _emit();
  });

  @override
  Future<void> resetLayout() => _serial(() async {
    _furniture = List<CozyFurnitureItem>.of(defaultCozyFurniture);
    _emit();
  });

  @override
  Future<CozyDiaryEntry?> saveDiary({
    int? id,
    required String title,
    required String content,
    required String mood,
  }) => _serial(() async {
    final draft = CozyRoomRules.normalizeDiary(title, content);
    if (draft.content.isEmpty) return null;
    final DateTime now = _clock();
    if (id == null) {
      final entry = CozyDiaryEntry(
        id: _nextDiaryId++,
        title: draft.title,
        content: draft.content,
        mood: mood,
        createdAt: now,
        updatedAt: now,
      );
      _diaries = <CozyDiaryEntry>[entry, ..._diaries];
    } else {
      bool found = false;
      _diaries = _diaries.map((entry) {
        if (entry.id != id) return entry;
        found = true;
        return CozyDiaryEntry(
          id: entry.id,
          title: draft.title,
          content: draft.content,
          mood: mood,
          createdAt: entry.createdAt,
          updatedAt: now,
        );
      }).toList();
      if (!found) return null;
    }
    _emit();
    return _diaries.firstWhere((entry) => entry.id == (id ?? _nextDiaryId - 1));
  });

  @override
  Future<void> deleteDiary(int id) => _serial(() async {
    _diaries = _diaries.where((entry) => entry.id != id).toList();
    _emit();
  });
}
