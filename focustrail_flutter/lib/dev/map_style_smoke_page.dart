import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme/design_tokens.dart';
import '../core/theme/layout.dart';
import '../core/theme/text_styles.dart';

/// 地图样式冒烟页：验证 4 份 asset 样式能被 MapLibre 原生/Web 正确加载，
/// 并用 `getLayerIds` 检查关键图层是否存活。
///
/// Phase 0 验收用；Phase 4 起由 `shared/map/trail_map.dart` 取代。
class MapStyleSmokePage extends StatefulWidget {
  const MapStyleSmokePage({super.key, this.initialVariant});

  /// 可选初始样式；Web 冒烟可用 `?variant=nav_dark` 指定。
  final String? initialVariant;

  @override
  State<MapStyleSmokePage> createState() => _MapStyleSmokePageState();
}

class _MapStyleSmokePageState extends State<MapStyleSmokePage> {
  static const List<String> _variants = <String>[
    'storybook_light',
    'soft_dark',
    'soft_light',
    'nav_dark',
    'nav_light',
  ];

  static const CameraPosition _camera = CameraPosition(
    target: LatLng(27.458, 114.171), // 武功山
    zoom: 12.4,
  );

  /// 专注模式验证点：城市中心，zoom 15 可看到 building-3d 拉伸。
  static const CameraPosition _cityCamera = CameraPosition(
    target: LatLng(31.2304, 121.4737), // 上海
    zoom: 15,
    tilt: 62,
  );

  int _index = 0;
  MapLibreMapController? _controller;
  List<String> _layerIds = const <String>[];
  // i18n-ignore: 仅开发预览页，不进 ARB
  String _status = '等待样式加载…';
  bool _passed = false;

  @override
  void initState() {
    super.initState();
    final String? requested =
        widget.initialVariant ?? Uri.base.queryParameters['variant'];
    final int found = _variants.indexOf(requested ?? 'storybook_light');
    _index = found < 0 ? 0 : found;
  }

  String get _variant => _variants[_index];

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool nav = _variant.startsWith('nav_');

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          MapLibreMap(
            key: ValueKey<String>('map-$_variant'),
            styleString: 'assets/mapstyles/$_variant.json',
            initialCameraPosition: nav ? _cityCamera : _camera,
            compassEnabled: false,
            trackCameraPosition: false,
            onMapCreated: (MapLibreMapController controller) {
              _controller = controller;
            },
            onStyleLoadedCallback: _onStyleLoaded,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                  child: _InfoPanel(
                    variant: _variant,
                    status: _status,
                    passed: _passed,
                    layerIds: _layerIds,
                    onSelect: (String variant) {
                      setState(() {
                        _index = _variants.indexOf(variant);
                        _layerIds = const <String>[];
                        // i18n-ignore: 仅开发预览页，不进 ARB
                        _status = '等待样式加载…';
                        _passed = false;
                        _controller = null;
                      });
                    },
                    onClose: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onStyleLoaded() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null) {
      return;
    }
    try {
      final List<String> ids = (await controller.getLayerIds())
          .whereType<String>()
          .toList();
      if (!mounted) {
        return;
      }
      // Storybook 用连字符 id（water-fill / park-fill / road-*），
      // 旧家族用下划线，两类都认。
      final bool hasWater = ids.contains('water') || ids.contains('water-fill');
      final bool hasPark = ids.contains('park') || ids.contains('park-fill');
      final bool hasRoad = ids.any(
        (String id) => id.startsWith('road_') || id.startsWith('road-'),
      );
      final bool hasBuilding =
          ids.contains('building') ||
          ids.contains('building-3d') ||
          ids.contains('building-footprint');
      final bool hasPlace = ids.any(
        (String id) => id.startsWith('label_') || id.startsWith('label-'),
      );
      final bool passed =
          hasWater && hasPark && hasRoad && hasBuilding && hasPlace;
      debugPrint(
        '[map-smoke] $_variant layers=${ids.length} '
        'water=$hasWater park=$hasPark road=$hasRoad building=$hasBuilding place=$hasPlace',
      );
      setState(() {
        _layerIds = ids;
        _passed = passed;
        _status = passed
            // i18n-ignore: 仅开发预览页，不进 ARB
            ? '通过 · ${ids.length} 层（water / park / road / building / place）'
            // i18n-ignore: 仅开发预览页，不进 ARB
            : '未通过：water=$hasWater park=$hasPark road=$hasRoad '
                  'building=$hasBuilding place=$hasPlace';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        // i18n-ignore: 仅开发预览页，不进 ARB
        _status = 'getLayerIds 失败：$error';
        _passed = false;
      });
    }
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.variant,
    required this.status,
    required this.passed,
    required this.layerIds,
    required this.onSelect,
    required this.onClose,
  });

  final String variant;
  final String status;
  final bool passed;
  final List<String> layerIds;
  final ValueChanged<String> onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Color accent = passed
        ? const Color(0xFF4E9A6A)
        : const Color(0xFFB0664A);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  // i18n-ignore: 仅开发预览页，不进 ARB
                  '地图样式冒烟',
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onClose,
                behavior: HitTestBehavior.opaque,
                child: AppIcon(
                  const KubaiLineIcon(KubaiLineIcons.x),
                  size: 18,
                  color: tokens.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final String item in _MapStyleSmokePageState._variants)
                _VariantChip(
                  label: item,
                  selected: item == variant,
                  tokens: tokens,
                  onTap: () => onSelect(item),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status,
                  style: AppTextStyles.sans(
                    size: 12,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (layerIds.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              '${layerIds.take(14).join(' · ')}${layerIds.length > 14 ? ' …' : ''}',
              style: AppTextStyles.mono(size: 10, color: tokens.textMuted),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? tokens.ctaBg : tokens.hairline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            color: selected ? tokens.ctaInk : tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
