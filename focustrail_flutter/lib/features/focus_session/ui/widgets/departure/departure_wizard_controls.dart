import 'package:flutter/widgets.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/layout.dart';
import '../../../../../core/theme/motion_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/generated/app_localizations.dart';

class DepartureWizardDots extends StatelessWidget {
  const DepartureWizardDots({
    super.key,
    required this.tokens,
    required this.count,
    required this.index,
  });

  final DesignTokens tokens;
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final Duration duration = reduced ? Duration.zero : MotionTokens.segment;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              curve: MotionTokens.easeOutStrong,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index
                    ? tokens.textPrimary
                    : tokens.textMuted.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
        ],
      ),
    );
  }
}

class DepartureWizardBottomBar extends StatelessWidget {
  const DepartureWizardBottomBar({
    super.key,
    required this.step,
    required this.onNext,
    required this.onBack,
    required this.onLaunch,
  });

  final int step;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onLaunch;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.surfaceDefault.withValues(alpha: 0),
            tokens.surfaceDefault,
            tokens.surfaceDefault,
          ],
        ),
      ),
      child: step == 0
          ? AppButton(
              key: const Key('departure-next'),
              label: l10n.commonNext,
              expand: true,
              onPressed: onNext,
            )
          : Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    key: const Key('departure-back'),
                    label: l10n.commonPrevious,
                    variant: AppButtonVariant.outline,
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    key: const Key('departure-launch'),
                    label: l10n.focusSessionDepart,
                    expand: true,
                    onPressed: onLaunch,
                  ),
                ),
              ],
            ),
    );
  }
}

class DepartureMissingRoute extends StatelessWidget {
  const DepartureMissingRoute({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: tokens.surfaceCanvas,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.focusSessionRouteMissing,
              style: AppTextStyles.body(color: tokens.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              key: const Key('departure-missing-back'),
              label: l10n.commonBack,
              variant: AppButtonVariant.ghost,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
