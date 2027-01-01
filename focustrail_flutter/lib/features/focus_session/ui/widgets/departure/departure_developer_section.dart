import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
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
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggleExpanded,
          child: Row(
            children: <Widget>[
              DepartureSectionLabel(
                icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.blocks),
                label: l10n.focusSessionDeveloperOptions,
              ),
              const Spacer(),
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
        if (devExpanded) ...<Widget>[
          const SizedBox(height: 10),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: context.tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: context.tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
      padding: const EdgeInsets.symmetric(vertical: 14),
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
                      color: tokens.inkPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.focusSessionDemoSpeedTitle,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.focusSessionDemoSpeedDescription,
                  style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
