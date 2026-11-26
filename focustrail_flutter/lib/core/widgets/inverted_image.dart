import 'package:flutter/widgets.dart';

import '../../app/theme/design_tokens.dart';

/// 暗色下可选反相（对齐 Web 的 `dark:invert dark:opacity-85`）。
///
/// Web 用 CSS filter 处理旧的黑白封面；彩色路线封面应传入
/// `invertInDark: false`，避免暗色模式出现负片效果。
/// Flutter 用 `ColorFilter.matrix` 复刻，并在暗色下把不透明度降到 0.85。
class InvertedImage extends StatelessWidget {
  const InvertedImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.invertInDark = true,
    this.cacheWidth,
    this.fallback,
  });

  final String assetPath;
  final BoxFit fit;
  final Alignment alignment;
  final bool invertInDark;
  final int? cacheWidth;
  final Widget? fallback;

  static const List<double> _invertMatrix = <double>[
    -1, 0, 0, 0, 255, //
    0, -1, 0, 0, 255, //
    0, 0, -1, 0, 255, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.tokens.isDark;
    Widget image = Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          fallback ??
          const SizedBox.expand(child: ColoredBox(color: Color(0x22111112))),
    );

    if (invertInDark && isDark) {
      image = Opacity(
        opacity: 0.85,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(_invertMatrix),
          child: image,
        ),
      );
    }
    return image;
  }
}
