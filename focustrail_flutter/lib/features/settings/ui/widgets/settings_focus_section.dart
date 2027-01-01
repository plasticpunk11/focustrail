import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_controls.dart';
import 'settings_rows.dart';
import 'settings_section_card.dart';

/// 设置页「专注」分区：每日目标、切出宽限期、专注模式与屏幕常亮。
class SettingsFocusSection extends StatelessWidget {
  const SettingsFocusSection({
    super.key,
    required this.tokens,
    required this.settings,
    required this.onUpdate,
  });

  final DesignTokens tokens;
  final UserSettings settings;
  final Future<void> Function(UserSettings Function(UserSettings)) onUpdate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      label: l10n.settingsSectionFocus,
      tokens: tokens,
      child: SettingsCard(
        tokens: tokens,
        children: <Widget>[
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.target),
            title: l10n.settingsDailyGoalTitle,
            trailing: SettingsStepper(
              tokens: tokens,
              value: l10n.settingsDailyGoalValue(settings.dailyGoalMinutes),
              onDecrement: settings.dailyGoalMinutes <= 15
                  ? null
                  : () => onUpdate(
                      (UserSettings c) => c.copyWith(
                        dailyGoalMinutes: (c.dailyGoalMinutes - 15).clamp(
                          15,
                          240,
                        ),
                      ),
                    ),
              onIncrement: settings.dailyGoalMinutes >= 240
                  ? null
                  : () => onUpdate(
                      (UserSettings c) => c.copyWith(
                        dailyGoalMinutes: (c.dailyGoalMinutes + 15).clamp(
                          15,
                          240,
                        ),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SettingsRowIcon(
                  tokens: tokens,
                  icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.timer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.settingsGraceTitle,
                        style: AppTextStyles.label(color: tokens.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.settingsGraceSubtitle,
                        style: AppTextStyles.caption(color: tokens.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SettingsSubBlock(
            child: AppSegmentedControl<int>(
              label: l10n.settingsGraceTitle,
              expand: true,
              value: settings.graceSeconds,
              onChanged: (int seconds) => onUpdate(
                (UserSettings c) => c.copyWith(graceSeconds: seconds),
              ),
              options: <int, String>{
                10: l10n.settingsGraceSeconds(10),
                20: l10n.settingsGraceSeconds(20),
                60: l10n.settingsGraceSeconds(60),
                0: l10n.settingsGraceOff,
              },
            ),
          ),
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.eyeOff),
            title: l10n.settingsDistractionTitle,
            trailing: AppSwitch(
              label: l10n.settingsDistractionTitle,
              showLabel: false,
              value: settings.focusModeSync,
              onChanged: (bool v) =>
                  onUpdate((UserSettings c) => c.copyWith(focusModeSync: v)),
            ),
          ),
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.sun),
            title: l10n.settingsScreenOnTitle,
            trailing: AppSwitch(
              label: l10n.settingsScreenOnTitle,
              showLabel: false,
              value: settings.screenAlwaysOn,
              onChanged: (bool v) =>
                  onUpdate((UserSettings c) => c.copyWith(screenAlwaysOn: v)),
            ),
          ),
        ],
      ),
    );
  }
}
