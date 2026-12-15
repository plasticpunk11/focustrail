import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_slider.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结束确认对话框：本次摘要 + 继续专注 / 确认扎营。
class FocusSessionEndConfirmDialog extends StatelessWidget {
  const FocusSessionEndConfirmDialog({
    super.key,
    required this.tagName,
    required this.effectiveSeconds,
    required this.sessionMeters,
    required this.onCancel,
    required this.onConfirm,
    required this.tokens,
  });

  final String tagName;
  final double effectiveSeconds;
  final double sessionMeters;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = math.max(1, (effectiveSeconds / 60).round()).toInt();
    return Positioned.fill(
      child: GestureDetector(
        onTap: onCancel,
        child: ColoredBox(
          color: const Color(0xFF000000).withValues(alpha: 0.65),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.focusSessionEndTitle,
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.focusSessionEndMessage(
                        tagName,
                        minutes,
                        formatTimerMmSs(effectiveSeconds),
                        formatDistance(sessionMeters),
                      ),
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: l10n.focusSessionContinueFocus,
                            variant: AppButtonVariant.outline,
                            height: 44,
                            expand: true,
                            onPressed: onCancel,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            key: const Key('focus-settle-confirm'),
                            label: l10n.focusSessionConfirmCamp,
                            height: 44,
                            expand: true,
                            onPressed: onConfirm,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 更多菜单（放弃抽屉）：滑杆到底触发放弃。
class FocusSessionMoreMenu extends StatelessWidget {
  const FocusSessionMoreMenu({
    super.key,
    required this.slide,
    required this.onSlide,
    required this.onClose,
    required this.tokens,
  });

  final double slide;
  final ValueChanged<double> onSlide;
  final VoidCallback onClose;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xFF000000).withValues(alpha: 0.65),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(top: BorderSide(color: tokens.hairline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tokens.hairline,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.focusSessionAbandonTitle,
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.focusSessionAbandonMessage,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Text(
                          l10n.focusSessionSlideToCamp,
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${slide.round()}%',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    AppSlider(
                      key: const Key('abandon-slide'),
                      value: slide,
                      min: 0,
                      max: 100,
                      semanticsLabel: l10n.focusSessionCampProgressSemantics,
                      onChanged: onSlide,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: l10n.focusSessionBackToFocus,
                      variant: AppButtonVariant.outline,
                      height: 44,
                      expand: true,
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
