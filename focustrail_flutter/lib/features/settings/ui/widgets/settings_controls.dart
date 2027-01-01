import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 步进器：44×44 圆钮减 / 数值 / 44×44 圆钮加（B5 试点，关闭 B0 I1）。
class SettingsStepper extends StatelessWidget {
  const SettingsStepper({
    super.key,
    required this.tokens,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final DesignTokens tokens;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool reduced = MotionTokens.reducedMotionOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SettingsStepperButton(
          key: const Key('settings-goal-decrement'),
          tokens: tokens,
          icon: const KubaiLineIcon(KubaiLineIcons.minus),
          label: l10n.settingsDecrease,
          onTap: onDecrement,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
            child: AnimatedSwitcher(
              duration: reduced
                  ? MotionTokens.reducedFade
                  : MotionTokens.valueRoll,
              switchInCurve: MotionTokens.easeOutStrong,
              transitionBuilder: (Widget child, Animation<double> animation) {
                if (reduced) {
                  return FadeTransition(opacity: animation, child: child);
                }
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                value,
                key: ValueKey<String>(value),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTextStyles.numeric(
                  size: 16,
                  weight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ),
          ),
        ),
        SettingsStepperButton(
          key: const Key('settings-goal-increment'),
          tokens: tokens,
          icon: const KubaiLineIcon(KubaiLineIcons.plus),
          label: l10n.settingsIncrease,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

/// 44×44 步进按钮（视觉圆钮 44，热区 44）。
class SettingsStepperButton extends StatelessWidget {
  const SettingsStepperButton({
    super.key,
    required this.tokens,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final DesignTokens tokens;
  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: icon,
      label: label,
      size: 18,
      hitSize: 44,
      variant: AppIconButtonVariant.outline,
      onPressed: onTap,
    );
  }
}

/// 主题预览卡：缩略版式示意 + 名称 + 选中勾（E4 swatch 例外）。
class SettingsThemeCard extends StatelessWidget {
  const SettingsThemeCard({
    super.key,
    required this.tokens,
    required this.label,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color previewBg = dark
        ? const Color(0xFF171717)
        : const Color(0xFFF4F4F2);
    final List<Color> dots = dark
        ? const <Color>[Color(0xFFF5F5F3), Color(0xFFE5484D), Color(0xFF9BC7A9)]
        : const <Color>[
            Color(0xFF111112),
            Color(0xFFC42B32),
            Color(0xFF3F6B52),
          ];

    return AppPressable(
      onTap: onTap,
      semanticsLabel: label,
      semanticsSelected: selected,
      excludeChildSemantics: true,
      pressedScale: 0.97,
      child: AnimatedContainer(
        duration: MotionTokens.reducedMotionOf(context)
            ? Duration.zero
            : MotionTokens.segment,
        curve: MotionTokens.easeOutStrong,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.all(AppSpacing.s2),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: selected
                ? tokens.textPrimary
                : tokens.textPrimary.withValues(alpha: 0),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              height: 44,
              padding: const EdgeInsets.all(AppSpacing.s2),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: tokens.borderHairline),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < dots.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: AppSpacing.s1),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: dots[i],
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label(
                      size: 12,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                if (selected) ...<Widget>[
                  const SizedBox(width: AppSpacing.s1),
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.check),
                    size: 15,
                    color: tokens.textPrimary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
