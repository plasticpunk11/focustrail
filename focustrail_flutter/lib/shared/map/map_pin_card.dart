import 'package:flutter/widgets.dart';

import '../../core/theme/text_styles.dart';
import 'style_registry.dart';

/// 探索页 Polaroid 照片 Pin 卡（2D 平面与 3D 地球共用一套版式）。
///
/// 对齐参考 `DestinationPinCard.tsx`：
/// - 白色相纸 `padding 3`、圆角 9、1px 边框；
/// - 照片默认 46×46、选中 54×54、圆角 6，兜底渐变 `#83c8dc → #84c561 → #ebe3ba`；
/// - 选中描边 `#fbbf24`（amber-400/95）+ 更深阴影；
/// - 11px semibold 短名 + 11px 右侧 meta；底部 9×9 菱形指针；
/// - 多条路线时右上叠一张 `rotate(4deg)` 的 `#f3f0e5` 底卡，并显示 `N 条`。
///
/// 与参考的差异（已记录在 A7）：卡片宽度按 2–4 字短名放宽到 66（参考
/// `max-w-[38px]`），因为中文路线短名放不进 38px。
///
/// B9（B0 A3）：去掉 1.3× 文本缩放钳制；200% 字号下短名与 meta 改为上下排布，
/// 卡宽随字号放宽，保证地图浮层文字可读且不破版。
class MapPinCard extends StatelessWidget {
  const MapPinCard({
    super.key,
    required this.label,
    required this.meta,
    required this.imageAsset,
    this.count = 1,
    this.countLabel,
    this.selected = false,
    this.opacity = 1.0,
    this.semanticsLabel,
    this.onTap,
  });

  /// 短名（2–4 字，已本地化）。
  final String label;

  /// 右侧 meta：单卡显示里程（`12.4 km`），簇卡显示 `N 条`。
  final String meta;

  final String imageAsset;

  /// 簇内路线数（>1 时画叠卡）。
  final int count;

  /// 簇卡数量文案（缺省用 [meta]）。
  final String? countLabel;

  final bool selected;
  final double opacity;
  final String? semanticsLabel;
  final VoidCallback? onTap;

  static const double _cardWidth = 66;
  static const double _baseMaxCardWidth = 104;
  static const MapSurfaceTokens _surface = MapSurfaceTokens.storybook;

  /// 给定文本缩放下的最大卡宽（供 2D / 3D 贴边钳制复用）。
  static double maxCardWidthFor(double textScale) =>
      textScale > 1.3 ? _baseMaxCardWidth * textScale : _baseMaxCardWidth;

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final double photo = selected ? 54 : 46;
    final Widget card = _card(context, photo: photo, dpr: dpr);
    final Widget faded = opacity >= 0.999
        ? card
        : Opacity(opacity: opacity.clamp(0.0, 1.0), child: card);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: faded,
      ),
    );
  }

  Widget _card(
    BuildContext context, {
    required double photo,
    required double dpr,
  }) {
    final int cacheWidth = (photo * dpr * 2).round();
    final Widget photoBox = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: photo,
        height: photo,
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          errorBuilder: (BuildContext context, Object error, StackTrace? _) {
            return const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    StorybookMapPalette.pinFallbackTop,
                    StorybookMapPalette.pinFallbackMid,
                    StorybookMapPalette.pinFallbackBottom,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    final TextStyle labelStyle = AppTextStyles.label(
      size: 11,
      height: 1.15,
      color: _surface.ink,
    );
    final TextStyle metaStyle = AppTextStyles.caption(
      size: 11,
      height: 1.15,
      color: _surface.inkMuted,
    );
    final TextScaler scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final double textScale = scaler.scale(1);
    final bool stacked = textScale > 1.3;
    final double labelW = _measure(label, labelStyle, scaler);
    final double metaW = meta.isEmpty ? 0 : _measure(meta, metaStyle, scaler);
    final double maxCardWidth = maxCardWidthFor(textScale);
    final double textWidth = stacked
        ? (labelW > metaW ? labelW : metaW)
        : labelW + (meta.isEmpty ? 0 : 2 + metaW);
    final double cardWidth = (textWidth + 12).clamp(_cardWidth, maxCardWidth);
    final double avail = cardWidth - 8;

    final Widget textBlock;
    if (stacked) {
      textBlock = SizedBox(
        width: avail,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
            if (meta.isNotEmpty) ...<Widget>[
              const SizedBox(height: 1),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: metaStyle,
              ),
            ],
          ],
        ),
      );
    } else {
      final double shrink = textWidth > avail ? avail / textWidth : 1.0;
      textBlock = SizedBox(
        width: avail,
        child: Row(
          children: <Widget>[
            SizedBox(
              width: labelW * shrink,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: labelStyle,
              ),
            ),
            if (meta.isNotEmpty)
              SizedBox(
                width: metaW * shrink,
                child: Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Text(
                    meta,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: metaStyle,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final Widget polaroid = Container(
      width: cardWidth,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _surface.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: selected ? _surface.accent : _surface.hairline,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _surface.shadow.withValues(alpha: selected ? 0.45 : 0.18),
            blurRadius: selected ? 28 : 16,
            offset: Offset(0, selected ? 10 : 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          photoBox,
          const SizedBox(height: 2),
          SizedBox(width: cardWidth - 6, child: textBlock),
        ],
      ),
    );

    final Widget stack = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: <Widget>[
        if (count > 1)
          Transform.rotate(
            angle: 4 * 3.141592653589793 / 180,
            child: Container(
              width: cardWidth,
              height: photo + 20,
              decoration: BoxDecoration(
                color: _surface.surfaceStrong,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: _surface.hairline),
              ),
            ),
          ),
        polaroid,
        if (count > 1)
          Positioned(
            top: -7,
            right: -7,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: _surface.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _surface.hairline),
              ),
              child: Text(
                countLabel ?? meta,
                style: AppTextStyles.badge(color: _surface.ink),
              ),
            ),
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        stack,
        // 底部菱形指针：旋转 45°，与卡片同底色/描边，-mt 5px 效果。
        Transform.translate(
          offset: const Offset(0, -4),
          child: Transform.rotate(
            angle: 3.141592653589793 / 4,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: _surface.surface,
                border: Border.all(
                  color: selected ? _surface.accent : _surface.hairline,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _surface.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _measure(String text, TextStyle style, TextScaler scaler) {
    final (String, TextStyle, double) key = (text, style, scaler.scale(10));
    final double? cached = _measureCache[key];
    if (cached != null) return cached;
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    if (_measureCache.length >= _measureCacheMax) _measureCache.clear();
    _measureCache[key] = width;
    return width;
  }

  /// 文本宽度缓存：同一 (文案, 样式, 缩放) 只 layout 一次。2D Pin 与 3D
  /// 地球 Pin 共用（3D 层在 1.2 已按 routeId 缓存整张卡，这里是第二道保险）。
  static final Map<(String, TextStyle, double), double> _measureCache =
      <(String, TextStyle, double), double>{};
  static const int _measureCacheMax = 256;
}
