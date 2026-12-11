import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;

import '../../../domain/catalog/cozy_furniture_catalog.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../ui/cozy_furniture_l10n.dart';

/// 场景交互状态；接入 store 时由数据流驱动，未接入时保留纯内存预览。
class CozyRoomController extends ChangeNotifier {
  CozyRoomController({
    CozyProfile profile = const CozyProfile(),
    List<CozyFurnitureItem> furniture = defaultCozyFurniture,
    this.store,
    AppLocalizations Function()? l10n,
  }) : _profile = profile,
       _furniture = List<CozyFurnitureItem>.of(furniture),
       _l10n = l10n ?? _defaultL10n {
    _watchStore();
  }

  /// 反馈文案按交互瞬间的语言求值；无 BuildContext 的调用方（测试、预览）
  /// 回落到简体中文。
  static AppLocalizations _defaultL10n() =>
      lookupAppLocalizations(const Locale('zh'));

  CozyRoomStore? store;
  CozyProfile _profile;
  final AppLocalizations Function() _l10n;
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
  Timer? _feedbackTimer;

  /// 反馈气泡停留时长（与 `CozyRoomMotion.feedback` 一致；controller 不依赖
  /// scene 层，故在此单独声明）。
  static const Duration _feedbackDuration = Duration(milliseconds: 1200);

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
        feedback('character', _l10n().cozyRoomProfileLoadFailed);
      },
    );
    _furnitureSubscription = source.watchFurniture().listen(
      (List<CozyFurnitureItem> value) {
        _furniture = List<CozyFurnitureItem>.of(value);
        _notify();
      },
      onError: (Object _, StackTrace _) {
        feedback('character', _l10n().cozyRoomFurnitureLoadFailed);
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _feedbackTimer?.cancel();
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
      final CozyFurnitureItem? item = _item(id);
      final AppLocalizations l10n = _l10n();
      feedback(
        id,
        l10n.cozyRoomSelected(
          item == null
              ? l10n.cozyFurnitureFallback
              : cozyFurnitureTypeName(l10n, item.type),
        ),
      );
    }
  }

  void tapFurniture(CozyFurnitureItem item) {
    if (_isBuildMode) {
      selectFurniture(item.id);
      return;
    }
    final AppLocalizations l10n = _l10n();
    switch (item.type) {
      case CozyFurnitureType.wardrobe:
        feedback(item.id, l10n.cozyFeedbackWardrobe);
      case CozyFurnitureType.drawer:
        feedback(item.id, l10n.cozyFeedbackDrawer);
      case CozyFurnitureType.deskDiary:
        feedback(item.id, l10n.cozyFeedbackDiary);
      case CozyFurnitureType.lamp:
        unawaited(_toggleLamp(item));
      case CozyFurnitureType.bed:
        feedback(item.id, l10n.cozyFeedbackBed);
      case CozyFurnitureType.plant:
        feedback(item.id, l10n.cozyFeedbackPlant);
      case CozyFurnitureType.rug:
        feedback(item.id, l10n.cozyFeedbackRug);
    }
  }

  void tapCharacter() {
    if (_isBuildMode) return;
    final AppLocalizations l10n = _l10n();
    final List<String> lines = <String>[
      l10n.cozyCharacterLineHappy,
      l10n.cozyCharacterLineOutfit,
      l10n.cozyCharacterLineDiary,
    ];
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
      feedback(id, _l10n().cozyFeedbackActionFailed);
      return;
    }
    if (result == CozyMoveResult.moved && store == null) {
      _furniture = _furniture
          .map((item) => item.id == id ? item.copyWith(gx: gx, gy: gy) : item)
          .toList();
    }
    final AppLocalizations l10n = _l10n();
    switch (result) {
      case CozyMoveResult.moved:
        feedback(id, l10n.cozyFeedbackMoved);
      case CozyMoveResult.outOfBounds:
        feedback(id, l10n.cozyFeedbackOutOfBounds);
      case CozyMoveResult.occupied:
        feedback(id, l10n.cozyFeedbackOccupied);
      case CozyMoveResult.notFound:
        feedback(id, l10n.cozyFeedbackNotFound);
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
    if (persisted) feedback(id, _l10n().cozyFeedbackFlipped);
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
    if (persisted) feedback('character', _l10n().cozyFeedbackLayoutReset);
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
    final AppLocalizations l10n = _l10n();
    feedback(
      item.id,
      nextActive ? l10n.cozyFeedbackLampOn : l10n.cozyFeedbackLampOff,
    );
  }

  Future<bool> _persist(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (_) {
      feedback('character', _l10n().cozyFeedbackActionFailed);
      return false;
    }
  }

  void resetCamera() {
    _cameraResetSignal += 1;
    _notify();
  }

  /// 反馈气泡的自动清除统一在这里调度。
  ///
  /// 之前只有触摸手势路径挂 Timer，Semantics / 键盘激活路径永不调度清除，
  /// 读屏用户会看到永久停留的气泡（A3-cozy-03）。
  void feedback(String targetId, String label) {
    _animatingTargetId = targetId;
    _feedbackLabel = label;
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(_feedbackDuration, clearFeedback);
    _notify();
  }

  void clearFeedback() {
    _feedbackTimer?.cancel();
    _feedbackTimer = null;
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
