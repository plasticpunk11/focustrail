import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';

import '../../../../core/theme/text_styles.dart';
import '../onboarding_theme.dart';

/// 圆形纪念章：双圈细线 + 可选图标与等宽小字。
///
/// [press] 0→1 完成「按下」：从 1.3 倍缩放收到 1 倍，透明度同时落定，
/// 曲线带一点回弹（`Cubic(0.2, 1.2, 0.4, 1)`），和原型一致。
class StampMark extends StatelessWidget {
  const StampMark({
    super.key,
    required this.size,
    required this.press,
    this.icon,
    this.label,
    this.background,
  });

  final double size;
  final Animation<double> press;
  final Widget? icon;
  final String? label;

  /// 内圈底色（放在纸张上时用纸色，放在卡片上时用卡片色）。
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    final Color color = palette.accent;
    return AnimatedBuilder(
      animation: press,
      builder: (BuildContext context, Widget? child) {
        final double t = press.value.clamp(0.0, 1.0).toDouble();
        return Opacity(
          opacity: (t * 3).clamp(0.0, 1.0).toDouble() * 0.85,
          child: Transform.scale(
            scale: 1 + 0.3 * (1 - t),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.5),
              ),
              child: Center(
                child: Container(
                  width: size - 8,
                  height: size - 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: background,
                    border: Border.all(color: color),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (icon != null)
                        AppIcon(icon!, size: size * 0.3, color: color),
                      if (label != null)
                        Text(
                          label!,
                          style: AppTextStyles.mono(
                            size: size * 0.13,
                            height: 1.3,
                            letterSpacing: 1.2,
                            color: color,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
