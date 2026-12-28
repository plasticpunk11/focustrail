import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_controls.dart';
import 'settings_rows.dart';
import 'settings_section_card.dart';

/// 设置页「课表与提醒」分区。
class SettingsScheduleSection extends StatelessWidget {
  const SettingsScheduleSection({
    super.key,
    required this.tokens,
    required this.settings,
    required this.onScheduleChanged,
  });

  final DesignTokens tokens;
  final UserSettings settings;
  final Future<void> Function(bool enabled) onScheduleChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      label: l10n.settingsSectionSchedule,
      meta: 'SCHEDULE',
      tokens: tokens,
      child: SettingsCard(
        tokens: tokens,
        children: <Widget>[
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.calendar),
            title: l10n.settingsReminderTitle,
            subtitle: l10n.settingsReminderSubtitle,
            trailing: SettingsSwitch(
              tokens: tokens,
              label: l10n.settingsReminderTitle,
              value: settings.scheduleEnabled,
              onChanged: (bool value) {
                onScheduleChanged(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}
