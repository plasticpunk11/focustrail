import 'package:flutter/widgets.dart' hide Route;

import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/route.dart';
import 'trail_layers.dart';

/// Web / 非 io 平台的桩实现：`webview_flutter` 不支持 Web，故 Web 构建不引入它。
///
/// Web 端专注页始终走 `TrailMap(mode: focus)` 原生地图（`_useWebView` 恒 false），
/// 本组件不会被实例化；此桩仅为满足条件导入的类型一致性。
class FocusTerrainWebView extends StatelessWidget {
  const FocusTerrainWebView({
    super.key,
    required this.route,
    required this.walkedMeters,
    required this.paused,
    required this.theme,
    required this.quality,
    this.landmarks = const <TrailLandmark>[],
    this.teammates = const <TrailTeammate>[],
    this.onReady,
    this.onUnavailable,
    this.onTap,
  });

  final Route route;
  final double walkedMeters;
  final bool paused;
  final AppThemeMode theme;
  final AnimationQuality quality;
  final List<TrailLandmark> landmarks;
  final List<TrailTeammate> teammates;
  final VoidCallback? onReady;
  final ValueChanged<String>? onUnavailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
