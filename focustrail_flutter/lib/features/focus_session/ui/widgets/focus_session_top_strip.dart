import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/glass_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 专注会话顶部玻璃路线胶囊（`glass.regular`）：返回 + 路线名/阶段 + 混音。
///
/// 右侧保留 demo 倍速胶囊（纯色表面，避免同屏第三层模糊）与更多菜单。
class FocusSessionTopStatusStrip extends StatelessWidget {
  const FocusSessionTopStatusStrip({
    super.key,
    required this.title,
    this.feeling,
    required this.sublabel,
    required this.speedMultiplier,
    required this.muted,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.onBack,
    required this.tokens,
  });

  /// 阶段文案（行军 / 漫游中 / 番茄阶段）。
  final String title;

  /// §3.9 跨段感受（「天气 · 短地名」）：非空时短暂替代阶段行。
  final String? feeling;

  /// 路线 / 地点名。
  final String sublabel;
  final int speedMultiplier;
  final bool muted;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final VoidCallback onBack;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final Duration switchDuration = reduced
        ? MotionTokens.reducedFade
        : MotionTokens.viewIn;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s3,
        AppSpacing.page,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: GlassSurface(
              variant: GlassVariant.regular,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              showShadow: true,
              padding: const EdgeInsets.all(6),
              child: Row(
                children: <Widget>[
                  AppIconButton(
                    key: const Key('focus-back'),
                    icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
                    label: l10n.commonBack,
                    size: 18,
                    onPressed: onBack,
                  ),
                  const SizedBox(width: AppSpacing.s1),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          sublabel,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label(color: tokens.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: tokens.statusSuccess,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: switchDuration,
                                reverseDuration: reduced
                                    ? MotionTokens.reducedFade
                                    : MotionTokens.viewOut,
                                child: feeling != null
                                    ? Text(
                                        feeling!,
                                        key: const ValueKey<String>('feeling'),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption(
                                          color: tokens.textPrimary.withValues(
                                            alpha: 0.80,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        title,
                                        key: const ValueKey<String>('phase'),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption(
                                          color: tokens.textPrimary.withValues(
                                            alpha: 0.80,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppIconButton(
                    key: const Key('focus-mixer-toggle'),
                    icon: muted
                        ? const KubaiLineIcon(KubaiLineIcons.volumeX)
                        : const KubaiLineIcon(KubaiLineIcons.volume2),
                    label: l10n.focusSessionMixer,
                    size: 18,
                    onPressed: onOpenMixer,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          FocusSessionSpeedPill(
            multiplier: speedMultiplier,
            onTap: onToggleSpeed,
            tokens: tokens,
          ),
          const SizedBox(width: AppSpacing.s1),
          AppIconButton(
            key: const Key('focus-more-toggle'),
            icon: const KubaiLineIcon(KubaiLineIcons.moreHorizontal),
            label: l10n.focusSessionMoreOptions,
            size: 18,
            variant: AppIconButtonVariant.outline,
            onPressed: onOpenMore,
          ),
        ],
      ),
    );
  }
}

/// Demo 倍速切换胶囊：纯色表面（不叠加第三层模糊），键盘可达。
class FocusSessionSpeedPill extends StatelessWidget {
  const FocusSessionSpeedPill({
    super.key,
    required this.multiplier,
    required this.onTap,
    required this.tokens,
  });

  final int multiplier;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool active = multiplier == 60;
    final Color fg = active ? tokens.actionPrimaryInk : tokens.textPrimary;
    return AppPressable(
      key: const Key('focus-speed-pill'),
      onTap: onTap,
      semanticsLabel: AppLocalizations.of(
        context,
      ).focusSessionSpeedSemantics(multiplier),
      excludeChildSemantics: true,
      pressedScale: 0.96,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? tokens.actionPrimary : tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: active ? tokens.actionPrimary : tokens.borderHairline,
          ),
          boxShadow: active ? null : AppShadows.sm(tokens),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(
              const KubaiDuotoneIcon(KubaiDuotoneIcons.zap),
              size: 16,
              color: fg,
            ),
            const SizedBox(width: AppSpacing.s1),
            Text('$multiplier×', style: AppTextStyles.numericSm(color: fg)),
          ],
        ),
      ),
    );
  }
}
