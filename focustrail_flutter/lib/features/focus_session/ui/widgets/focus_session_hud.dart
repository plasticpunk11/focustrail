import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/glass_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 暂停态地图去饱和遮罩（§5 L2）：保留空间感，只把颜色抽走。
class FocusSessionPauseMask extends StatelessWidget {
  const FocusSessionPauseMask({super.key, required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool solid =
        GlassTokens.resolveQuality(context) == GlassQuality.solid;
    final Widget child = solid
        ? ColoredBox(color: tokens.surfaceScrim)
        : BackdropFilter(
            filter: ui.ImageFilter.matrix(
              _kDesaturateMatrix,
              filterQuality: ui.FilterQuality.low,
            ),
            child: const SizedBox.expand(),
          );
    return Positioned.fill(child: ExcludeSemantics(child: child));
  }
}

/// 暂停卡：不透明 `surface.default` + 24 圆角 + 标题 + 继续主按钮。
class FocusSessionPauseCard extends StatelessWidget {
  const FocusSessionPauseCard({
    super.key,
    required this.tokens,
    required this.onResume,
    this.roam = false,
  });

  final DesignTokens tokens;
  final VoidCallback onResume;

  /// 漫游模式：使用漫游暂停文案。
  final bool roam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final Widget card = Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        decoration: BoxDecoration(
          color: tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: tokens.borderHairline),
          boxShadow: AppShadows.md(tokens),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              roam ? l10n.roamPaused : l10n.focusSessionPausedTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.title(color: tokens.textPrimary),
            ),
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              key: const Key('focus-toggle-pause'),
              label: l10n.focusSessionResume,
              height: 48,
              autofocus: true,
              icon: AppIcon(
                const KubaiLineIcon(KubaiLineIcons.play),
                size: 18,
                color: tokens.textOnCta,
              ),
              expand: true,
              onPressed: onResume,
            ),
          ],
        ),
      ),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: reduced ? MotionTokens.reducedFade : MotionTokens.release,
      curve: reduced ? MotionTokens.linear : MotionTokens.easeSpring,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: reduced ? 1 : 0.96 + 0.04 * value,
            child: child,
          ),
        );
      },
      child: card,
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
