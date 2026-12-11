import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import 'map_runtime.dart';

/// 全局地图会话（迁移计划 §5 Phase 4-1 / 附录 C.8）。
///
/// 负责三件事：
/// 1. 首屏预热（Web 不预热）；
/// 2. 记录地图实例数量并在 debug 下提示多实例（单实例由各页面
///    `active` 条件保证：切 Tab / 打开全屏覆盖层即卸载平台视图）；
/// 3. 记忆每个 owner 的最后相机，重建地图时恢复位置。
class MapSession {
  MapSession._();

  static final MapSession instance = MapSession._();

  final Set<String> _mountedOwners = <String>{};
  final Map<String, CameraPosition> _cameras = <String, CameraPosition>{};
  bool _preWarmed = false;

  bool get preWarmed => _preWarmed;

  int get mountedCount => _mountedOwners.length;

  /// 首次进入探索页前预热原生地图（避免首帧黑屏）。
  Future<void> preWarm() async {
    if (_preWarmed || !mapRuntimeSupported) return;
    _preWarmed = true;
    try {
      await MapLibreMap.preWarm();
    } catch (error) {
      // i18n-ignore: 开发者日志
      debugPrint('[map-session] preWarm 失败（可忽略）: $error');
    }
  }

  void didMount(String ownerId) {
    if (_mountedOwners.isNotEmpty && !_mountedOwners.contains(ownerId)) {
      // 样式切换时新旧平台视图可能在同帧短暂共存；业务层已用 active 条件
      // 保证不出现两个可见地图（见附录 A）。
      // i18n-ignore: 开发者日志
      debugPrint('[map-session] 多实例告警: $ownerId 挂载时已有 $_mountedOwners');
    }
    _mountedOwners.add(ownerId);
  }

  void didUnmount(String ownerId) {
    _mountedOwners.remove(ownerId);
  }

  void rememberCamera(String ownerId, CameraPosition position) {
    _cameras[ownerId] = position;
  }

  CameraPosition? cameraFor(String ownerId) => _cameras[ownerId];

  @visibleForTesting
  void resetForTest() {
    _mountedOwners.clear();
    _cameras.clear();
    _preWarmed = false;
  }
}
