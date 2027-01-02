import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/route.dart';

/// Hero 照片：干净无字，仅顶部 scrim 保护状态栏与返回键。
/// 入场 scale 1.05→1（一次性，仅 transform；规格 §5.1）。
class RouteDetailCoverPhoto extends StatelessWidget {
  const RouteDetailCoverPhoto({
    super.key,
    required this.route,
    required this.topInset,
    required this.scale,
  });

  final Route route;
  final double topInset;
  final Animation<double> scale;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return ClipRect(
      child: AnimatedBuilder(
        animation: scale,
        builder: (BuildContext context, Widget? child) {
          return Transform.scale(scale: scale.value, child: child);
        },
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            InvertedImage(
              assetPath: route.coverImage,
              cacheWidth: 1080,
              invertInDark: false,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topInset + 96,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      tokens.photoScrim.withValues(alpha: 0.35),
                      tokens.photoScrim.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
