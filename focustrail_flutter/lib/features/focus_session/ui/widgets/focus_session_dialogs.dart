import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_slider.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'focus_session_journey.dart';

/// 结束确认对话框：本次摘要 + 继续专注 / 确认扎营。
class FocusSessionEndConfirmDialog extends StatelessWidget {
  const FocusSessionEndConfirmDialog({
    super.key,
    required this.tagName,
    required this.effectiveSeconds,
    required this.sessionMeters,
    this.journeyEntries = const <JourneyEntry>[],
    required this.onCancel,
    required this.onConfirm,
    required this.tokens,
    this.roam = false,
  });

  final String tagName;
  final double effectiveSeconds;
  final double sessionMeters;

  /// 漫游模式：使用「结束漫游 / 继续漫游」文案。
  final bool roam;

  /// §3.9 时间线日志：跨段时记下的真实感受，结束时按时间线回顾。
  final List<JourneyEntry> journeyEntries;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = math.max(1, (effectiveSeconds / 60).round()).toInt();
    return Positioned.fill(
      child: FocusScope(
        autofocus: true,
        child: GestureDetector(
          onTap: onCancel,
          child: ColoredBox(
            color: tokens.surfaceScrim,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s6,
                  vertical: AppSpacing.s6,
                ),
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    decoration: BoxDecoration(
                      color: tokens.surfaceDefault,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: tokens.borderHairline),
                      boxShadow: AppShadows.md(tokens),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          roam
                              ? l10n.roamEndConfirmTitle
                              : l10n.focusSessionEndTitle,
                          style: AppTextStyles.title(color: tokens.textPrimary),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          roam
                              ? l10n.roamEndConfirmMessage(
                                  minutes,
                                  formatDistance(sessionMeters),
                                )
                              : l10n.focusSessionEndMessage(
                                  tagName,
                                  minutes,
                                  formatTimerMmSs(effectiveSeconds),
                                  formatDistance(sessionMeters),
                                ),
                          style: AppTextStyles.body(
                            color: tokens.textSecondary,
                          ),
                        ),
                        if (journeyEntries.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            l10n.journalToolTrip,
                            style: AppTextStyles.label(
                              size: 12,
                              color: tokens.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 168),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  for (final JourneyEntry entry
                                      in journeyEntries)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.s3,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          SizedBox(
                                            width: 44,
                                            child: Text(
                                              entry.timeLabel,
                                              style: AppTextStyles.numericSm(
                                                color: tokens.textMuted,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.s2),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  '${entry.weatherPlace} · ${formatDistance(entry.walkedMeters)}',
                                                  style: AppTextStyles.label(
                                                    color: tokens.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  entry.feeling,
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.caption(
                                                    color: tokens.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s4),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: AppButton(
                                label: roam
                                    ? l10n.roamContinue
                                    : l10n.focusSessionContinueFocus,
                                variant: AppButtonVariant.outline,
                                height: 48,
                                expand: true,
                                autofocus: true,
                                onPressed: onCancel,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Expanded(
                              child: AppButton(
                                key: const Key('focus-settle-confirm'),
                                label: roam
                                    ? l10n.roamEndConfirm
                                    : l10n.focusSessionConfirmCamp,
                                height: 48,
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
      child: FocusScope(
        autofocus: true,
        child: GestureDetector(
          onTap: onClose,
          child: ColoredBox(
            color: tokens.surfaceScrim,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {},
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.9,
                  ),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.s5,
                      AppSpacing.s4,
                      AppSpacing.s5,
                      AppSpacing.s6 + MediaQuery.paddingOf(context).bottom,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surfaceDefault,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadii.lg),
                      ),
                      boxShadow: AppShadows.glass(tokens),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: tokens.textMuted.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            l10n.focusSessionAbandonTitle,
                            style: AppTextStyles.title(
                              color: tokens.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            l10n.focusSessionAbandonMessage,
                            style: AppTextStyles.body(
                              color: tokens.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  l10n.focusSessionSlideToCamp,
                                  style: AppTextStyles.caption(
                                    color: tokens.textMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Text(
                                '${slide.round()}%',
                                style: AppTextStyles.numericSm(
                                  color: tokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                          AppSlider(
                            key: const Key('abandon-slide'),
                            value: slide,
                            min: 0,
                            max: 100,
                            semanticsLabel:
                                l10n.focusSessionCampProgressSemantics,
                            onChanged: onSlide,
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          AppButton(
                            label: l10n.focusSessionBackToFocus,
                            variant: AppButtonVariant.outline,
                            height: 48,
                            expand: true,
                            autofocus: true,
                            onPressed: onClose,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
