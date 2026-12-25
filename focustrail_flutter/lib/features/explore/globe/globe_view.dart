import 'package:flutter/widgets.dart';

import 'globe_controller.dart';
import 'globe_renderer.dart';
import 'globe_scene.dart';

/// B1–B3 球体与空间层 POC 视图：同参对拍用，尚未接入探索页（A5 由 `ExploreMapShell` 承接）。
///
/// 绘制顺序见 [GlobeScene]：深空 → 行星带远半 → 地球 → 国界/海岸 → 云 → 大气
/// → 极光 → 行星带近半/尘粒 → 标签 → Bloom → 暗角。
class GlobePocView extends StatefulWidget {
  const GlobePocView({
    super.key,
    this.autoRotate = false,
    this.frozenTime,
    this.camera,
    this.lightingMode = GlobeLightingMode.fusion,
    this.showDebug = false,
    this.showSpace = true,
    this.showBorders = true,
    this.showLabels = true,
    this.showClouds = true,
    this.showAurora = true,
    this.showRings = true,
    this.showBloom = true,
    this.cloudOpacity = 0.90,
    this.textureTier,
  });

  final bool autoRotate;
  final double? frozenTime;
  final GlobeCamera? camera;
  final GlobeLightingMode lightingMode;
  final bool showDebug;
  final bool showSpace;

  /// A5：NE 50m 国界/海岸线（POC 对拍默认开）。
  final bool showBorders;

  /// A5：大洲/大洋标签（POC 用英文占位，产品文案走 l10n）。
  final bool showLabels;

  final bool showClouds;
  final bool showAurora;
  final bool showRings;

  /// A2 离屏 Bloom（只作用于自发光层）；低配可关。
  final bool showBloom;
  final double cloudOpacity;

  /// POC 测试视角可强制纹理档；为空时按设备自动分档（A1）。
  final GlobeTextureTier? textureTier;

  @override
  State<GlobePocView> createState() => _GlobePocViewState();
}

class _GlobePocViewState extends State<GlobePocView> {
  late final GlobeController _controller;

  static const Map<String, String> _pocLabels = <String, String>{
    'asia': 'ASIA',
    'europe': 'EUROPE',
    'africa': 'AFRICA',
    'northAmerica': 'NORTH AMERICA',
    'southAmerica': 'SOUTH AMERICA',
    'oceania': 'OCEANIA',
    'antarctica': 'ANTARCTICA',
    'pacific': 'PACIFIC',
    'atlantic': 'ATLANTIC',
    'indian': 'INDIAN OCEAN',
  };

  @override
  void initState() {
    super.initState();
    _controller = GlobeController(
      camera: widget.camera,
      autoRotate: widget.autoRotate,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GlobeScene(
            controller: _controller,
            lightingMode: widget.lightingMode,
            frozenTime: widget.frozenTime,
            interactive: true,
            showSpace: widget.showSpace,
            showBorders: widget.showBorders,
            showLabels: widget.showLabels,
            showClouds: widget.showClouds,
            showAurora: widget.showAurora,
            showRings: widget.showRings,
            showBloom: widget.showBloom,
            cloudOpacity: widget.cloudOpacity,
            textureTier: widget.textureTier,
            labels: _pocLabels,
          ),
        ),
        if (widget.showDebug)
          Positioned(
            left: 12,
            top: 12,
            child: ListenableBuilder(
              listenable: _controller,
              builder: (BuildContext context, Widget? child) => Text(
                'lat ${_controller.camera.lat.toStringAsFixed(1)} '
                'lon ${_controller.camera.lon.toStringAsFixed(1)} '
                'd ${_controller.camera.distance.toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }
}
