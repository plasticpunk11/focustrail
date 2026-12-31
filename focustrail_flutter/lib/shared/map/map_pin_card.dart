import 'package:flutter/widgets.dart';

import '../../core/theme/text_styles.dart';

/// 探索页 Polaroid 照片 Pin 卡（2D 平面与 3D 地球共用一套版式）。
///
/// 对齐参考 `DestinationPinCard.tsx`：
/// - 白色相纸 `padding 3`、圆角 9、1px 边框；
/// - 照片默认 46×46、选中 54×54、圆角 6，兜底渐变 `#83c8dc → #84c561 → #ebe3ba`；
/// - 选中描边 `#fbbf24`（amber-400/95）+ 更深阴影；
/// - 10px semibold 短名 + 9px 右侧 meta；底部 9×9 菱形指针；
/// - 多条路线时右上叠一张 `rotate(4deg)` 的 `#f3f0e5` 底卡，并显示 `N 条`。
///
/// 与参考的差异（已记录在 A7）：卡片宽度按 2–4 字短名放宽到 66（参考
/// `max-w-[38px]`），因为中文路线短名放不进 38px。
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
  static const double _maxCardWidth = 104;
  static const Color _ink = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF94A3B8);
  static const Color _amber = Color(0xFFFBBF24);
  static const Color _paperBack = Color(0xFFF3F0E5);

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final double photo = selected ? 54 : 46;
    final Widget card = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: _card(context, photo: photo, dpr: dpr),
    );
    final Widget faded = opacity >= 0.999
        ? card
        : Opacity(opacity: opacity.clamp(0.0, 1.0), child: card);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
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
                    Color(0xFF83C8DC),
                    Color(0xFF84C561),
                    Color(0xFFEBE3BA),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    final TextStyle labelStyle = AppTextStyles.sans(
      size: 10,
      weight: FontWeight.w600,
      color: _ink,
    );
    final TextStyle metaStyle = AppTextStyles.sans(
      size: 9,
      weight: FontWeight.w500,
      color: _inkMuted,
    );
    // 卡宽随「短名 + meta」自适应（66–104）：中文短名 3–4 字 + `12.4 km`
    // 在固定 66 宽下会被截断成「拉拉…」「57」，这里按实测文本宽度放宽。
    final TextScaler scaler =
        MediaQuery.maybeTextScalerOf(context)?.clamp(maxScaleFactor: 1.3) ??
        TextScaler.noScaling;
    final double labelW = _measure(label, labelStyle, scaler);
    final double metaW = meta.isEmpty
        ? 0
        : 2 + _measure(meta, metaStyle, scaler);
    final double textWidth = labelW + metaW;
    final double cardWidth = (textWidth + 12).clamp(_cardWidth, _maxCardWidth);
    // 文字区宽 = 卡宽 - 8（留 2px 抗舍入）。未触顶时 labelW + metaW 一定放得下；
    // 只有触顶 104 才会按比例压缩并出现省略号。
    final double avail = cardWidth - 8;
    final double shrink = textWidth > avail ? avail / textWidth : 1.0;

    final Widget polaroid = Container(
      width: cardWidth,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: selected ? _amber : const Color(0x1F1E3040),
          width: selected ? 1.5 : 1,
        ),
        boxShadow: <BoxShadow>[
          if (selected)
            const BoxShadow(
              color: Color(0x73081220),
              blurRadius: 28,
              offset: Offset(0, 10),
            )
          else
            const BoxShadow(
              color: Color(0x331E3040),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          photoBox,
          const SizedBox(height: 2),
          SizedBox(
            width: cardWidth - 6,
            // 按实测文本宽度分配（不再用 3:2 flex，那会把「冈仁波齐」压成
            // 「冈仁…」）。Row 总宽固定为 avail，两段宽度之和恰好不溢出。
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
          ),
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
                color: _paperBack,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: const Color(0x1A1E3040)),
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
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x1F1E3040)),
              ),
              child: Text(
                countLabel ?? meta,
                style: AppTextStyles.sans(
                  size: 9,
                  weight: FontWeight.w600,
                  color: _ink,
                ),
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
                color: const Color(0xFFFFFFFF),
                border: Border.all(
                  color: selected ? _amber : const Color(0x1F1E3040),
                ),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x261E3040),
                    blurRadius: 4,
                    offset: Offset(0, 2),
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
