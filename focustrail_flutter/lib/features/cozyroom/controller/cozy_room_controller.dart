import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/catalog/cozy_furniture_catalog.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';

/// 场景交互状态；接入 store 时由数据流驱动，未接入时保留纯内存预览。
class CozyRoomController extends ChangeNotifier {
  CozyRoomController({
    CozyProfile profile = const CozyProfile(),
    List<CozyFurnitureItem> furniture = defaultCozyFurniture,
    this.store,
  }) : _profile = profile,
       _furniture = List<CozyFurnitureItem>.of(furniture) {
    _watchStore();
  }

  CozyRoomStore? store;
  CozyProfile _profile;
  List<CozyFurnitureItem> _furniture;
  StreamSubscription<CozyProfile>? _profileSubscription;
  StreamSubscription<List<CozyFurnitureItem>>? _furnitureSubscription;
  bool _isBuildMode = false;
  String? _selectedFurnitureId;
  String? _animatingTargetId;
  String? _feedbackLabel;
  int _characterTapCount = 0;
  int _cameraResetSignal = 0;
  bool _disposed = false;

  CozyProfile get profile => _profile;
  List<CozyFurnitureItem> get furniture =>
      List<CozyFurnitureItem>.unmodifiable(_furniture);
  bool get isBuildMode => _isBuildMode;
  String? get selectedFurnitureId => _selectedFurnitureId;
  String? get animatingTargetId => _animatingTargetId;
  String? get feedbackLabel => _feedbackLabel;
  int get cameraResetSignal => _cameraResetSignal;

  void attachStore(CozyRoomStore? source) {
    if (identical(store, source)) return;
    _profileSubscription?.cancel();
    _furnitureSubscription?.cancel();
    _profileSubscription = null;
    _furnitureSubscription = null;
    store = source;
    _watchStore();
  }

  void _watchStore() {
    final CozyRoomStore? source = store;
    if (source == null) return;
    _profileSubscription = source.watchProfile().listen(
      (CozyProfile value) {
        _profile = value;
        _notify();
      },
      onError: (Object _, StackTrace _) {
        feedback('character', '卧室数据加载失败');
      },
    );
    _furnitureSubscription = source.watchFurniture().listen(
      (List<CozyFurnitureItem> value) {
        _furniture = List<CozyFurnitureItem>.of(value);
        _notify();
      },
      onError: (Object _, StackTrace _) {
        feedback('character', '家具数据加载失败');
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _profileSubscription?.cancel();
    _furnitureSubscription?.cancel();
    super.dispose();
  }

  void toggleBuildMode() {
    _isBuildMode = !_isBuildMode;
    _selectedFurnitureId = null;
    _feedbackLabel = null;
    _notify();
  }

  void selectFurniture(String id) {
    if (_isBuildMode) {
      _selectedFurnitureId = id;
      feedback(id, '已选中 ${_item(id)?.type.displayName ?? '家具'}');
    }
  }

  void tapFurniture(CozyFurnitureItem item) {
    if (_isBuildMode) {
      selectFurniture(item.id);
      return;
    }
    switch (item.type) {
      case CozyFurnitureType.wardrobe:
        feedback(item.id, '打开衣柜换装 ✨');
      case CozyFurnitureType.drawer:
        feedback(item.id, '翻看抽屉收集品 ✨');
      case CozyFurnitureType.deskDiary:
        feedback(item.id, '翻开日记本 ✎');
      case CozyFurnitureType.lamp:
        unawaited(_toggleLamp(item));
      case CozyFurnitureType.bed:
        feedback(item.id, '软绵绵的枕头~');
      case CozyFurnitureType.plant:
        feedback(item.id, '绿意生机盎然');
      case CozyFurnitureType.rug:
        feedback(item.id, '暖色几何地毯');
    }
  }

  void tapCharacter() {
    if (_isBuildMode) return;
    const List<String> lines = <String>['今天心情真不错！', '去衣柜换身新衣服吧', '记得写篇日记哦'];
    _characterTapCount += 1;
    feedback('character', lines[_characterTapCount % lines.length]);
  }

  Future<void> moveSelected(int gx, int gy) async {
    final String? id = _selectedFurnitureId;
    if (id == null) return;
    final CozyMoveResult result;
    try {
      result = store == null
          ? CozyRoomRules.canMove(_furniture, id, gx, gy)
          : await store!.moveFurniture(id, gx, gy);
    } catch (_) {
      feedback(id, '操作失败，请重试');
      return;
    }
    if (result == CozyMoveResult.moved && store == null) {
      _furniture = _furniture
          .map((item) => item.id == id ? item.copyWith(gx: gx, gy: gy) : item)
          .toList();
    }
    switch (result) {
      case CozyMoveResult.moved:
        feedback(id, '已移动位置');
      case CozyMoveResult.outOfBounds:
        feedback(id, '只能移动到房间网格内');
      case CozyMoveResult.occupied:
        feedback(id, '这里已有家具，请换一个位置');
      case CozyMoveResult.notFound:
        feedback(id, '未找到这件家具');
    }
    _notify();
  }

  Future<void> flipSelected() async {
    final String? id = _selectedFurnitureId;
    if (id == null) return;
    bool persisted = true;
    if (store != null) {
      persisted = await _persist(() => store!.flipFurniture(id));
    } else {
      _furniture = _furniture
          .map(
            (item) => item.id == id
                ? item.copyWith(orientation: 1 - item.orientation)
                : item,
          )
          .toList();
    }
    if (persisted) feedback(id, '已切换朝向');
    _notify();
  }

  Future<void> resetLayout() async {
    bool persisted = true;
    if (store != null) {
      persisted = await _persist(store!.resetLayout);
    } else {
      _furniture = List<CozyFurnitureItem>.of(defaultCozyFurniture);
    }
    _selectedFurnitureId = null;
    if (persisted) feedback('character', '已恢复默认布局');
    _notify();
  }

  Future<void> _toggleLamp(CozyFurnitureItem item) async {
    final bool nextActive = !item.isActive;
    if (store != null &&
        !await _persist(() => store!.toggleFurnitureActive(item.id))) {
      return;
    }
    if (store == null) {
      _furniture = _furniture
          .map(
            (value) => value.id == item.id
                ? value.copyWith(isActive: nextActive)
                : value,
          )
          .toList();
      _notify();
    }
    feedback(item.id, nextActive ? '暖光台灯已开启' : '暖光台灯已关闭');
  }

  Future<bool> _persist(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (_) {
      feedback('character', '操作失败，请重试');
      return false;
    }
  }

  void resetCamera() {
    _cameraResetSignal += 1;
    _notify();
  }

  void feedback(String targetId, String label) {
    _animatingTargetId = targetId;
    _feedbackLabel = label;
    _notify();
  }

  void clearFeedback() {
    if (_animatingTargetId == null && _feedbackLabel == null) return;
    _animatingTargetId = null;
    _feedbackLabel = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  CozyFurnitureItem? _item(String id) {
    for (final CozyFurnitureItem item in _furniture) {
      if (item.id == id) return item;
    }
    return null;
  }
}
