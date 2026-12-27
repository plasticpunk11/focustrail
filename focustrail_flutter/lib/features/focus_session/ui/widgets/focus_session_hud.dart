import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 暂停态（§5 L2）：地图去饱和而非黑遮罩——空间感保留，只把颜色抽走，
/// 中央放一张小型状态卡。用户仍能看清「在哪 / 朝哪 / 还差多少」。
class FocusSessionPauseMask extends StatelessWidget {
  const FocusSessionPauseMask({
    super.key,
    required this.tokens,
    this.roam = false,
  });

  final DesignTokens tokens;

  /// 漫游模式：使用漫游暂停文案。
  final bool roam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Stack(
      children: <Widget>[
        // 去饱和：时间停了，地图退成灰纸（保留亮度/明暗层次），
        // 地形与轨迹轮廓仍在——只是「褪色」，不是被黑幕盖掉。
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.matrix(
              _kDesaturateMatrix,
              filterQuality: ui.FilterQuality.low,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            decoration: BoxDecoration(
              color: tokens.bgSurface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: tokens.bgSurface.withValues(alpha: 0.8),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF000000).withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  roam ? l10n.roamPaused : l10n.focusSessionPausedTitle,
                  style: AppTextStyles.editorial(
                    size: 17,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roam ? l10n.roamPausedHint : l10n.focusSessionPausedHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(
                    size: 12,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 去饱和矩阵（4×4，ImageFilter.matrix 要求 16 项）：RGB 按人眼亮度权重
/// 压成同一灰度，alpha 保留。暂停时地图「褪色成灰纸」但明暗层次与轨迹
/// 轮廓仍在（空间感不打断）。
final Float64List _kDesaturateMatrix = Float64List.fromList(<double>[
  0.2126, 0.7152, 0.0722, 0, //
  0.2126, 0.7152, 0.0722, 0, //
  0.2126, 0.7152, 0.0722, 0, //
  0, 0, 0, 1, //
]);
