import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/layout.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_pressable.dart';
import '../../../../../core/widgets/app_segmented_control.dart';
import '../../../../../core/widgets/app_separator.dart';
import '../../../../../core/widgets/app_switch.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import 'departure_shared.dart';

/// 出发第 2 步的开发者/防分心区块（默认折叠）。
class DepartureDeveloperSection extends StatelessWidget {
  const DepartureDeveloperSection({
    super.key,
    required this.devExpanded,
    required this.graceSeconds,
    required this.focusModeSync,
    required this.speedMultiplier,
    required this.onToggleExpanded,
    required this.onFocusModeSyncChanged,
    required this.onSpeedMultiplierChanged,
  });

  final bool devExpanded;
  final int graceSeconds;
  final bool focusModeSync;
  final int speedMultiplier;
  final VoidCallback onToggleExpanded;
  final ValueChanged<bool> onFocusModeSyncChanged;
  final ValueChanged<int> onSpeedMultiplierChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppPressable(
          key: const Key('departure-toggle-dev'),
          onTap: onToggleExpanded,
          semanticsLabel: l10n.focusSessionDeveloperOptions,
          excludeChildSemantics: true,
          pressedScale: 0.98,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Row(
                    children: <Widget>[
                      AppIcon(
                        const KubaiDuotoneIcon(KubaiDuotoneIcons.blocks),
                        size: 14,
                        color: tokens.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.focusSessionDeveloperOptions,
                          style: AppTextStyles.label(
                            size: 12,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                AppIcon(
                  devExpanded
                      ? const KubaiLineIcon(KubaiLineIcons.chevronUp)
                      : const KubaiLineIcon(KubaiLineIcons.chevronDown),
                  size: 16,
                  color: tokens.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (devExpanded) ...<Widget>[
          const SizedBox(height: AppSpacing.s2),
          DeparturePanel(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: <Widget>[
                _ConfigSwitchRow(
                  title: l10n.focusSessionDistractionMonitor,
                  subtitle: graceSeconds <= 0
                      ? l10n.focusSessionDistractionOffHint
                      : l10n.focusSessionDistractionHint(graceSeconds),
                  value: focusModeSync,
                  onChanged: onFocusModeSyncChanged,
                ),
                const AppSeparator(),
                _SpeedRow(
                  value: speedMultiplier,
                  onChanged: onSpeedMultiplierChanged,
                  tokens: tokens,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ConfigSwitchRow extends StatelessWidget {
  const _ConfigSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.label(color: tokens.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          AppSwitch(
            label: title,
            value: value,
            showLabel: false,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SpeedRow extends StatelessWidget {
  const _SpeedRow({
    required this.value,
    required this.onChanged,
    required this.tokens,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    KubaiDuotoneIcon(
                      KubaiDuotoneIcons.zap,
                      size: 14,
                      color: tokens.textPrimary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        l10n.focusSessionDemoSpeedTitle,
                        style: AppTextStyles.label(color: tokens.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.focusSessionDemoSpeedDescription,
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          AppSegmentedControl<int>(
            value: value,
            onChanged: onChanged,
            options: const <int, String>{1: '1×', 60: '60×'},
            label: l10n.focusSessionDemoSpeedTitle,
          ),
        ],
      ),
    );
  }
}
