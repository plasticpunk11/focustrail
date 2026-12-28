import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_rows.dart';
import 'settings_section_card.dart';

/// 设置页「DEMO ONLY」危险操作分区。
class SettingsDangerSection extends StatelessWidget {
  const SettingsDangerSection({
    super.key,
    required this.tokens,
    required this.onResetDemo,
    required this.onClearAll,
  });

  final DesignTokens tokens;
  final VoidCallback onResetDemo;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      label: l10n.settingsSectionDanger,
      meta: 'DEMO ONLY',
      tokens: tokens,
      child: SettingsCard(
        tokens: tokens,
        danger: true,
        children: <Widget>[
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.rotateCcw),
            title: l10n.settingsResetDemoTitle,
            subtitle: l10n.settingsResetDemoSubtitle,
            destructive: true,
            onTap: onResetDemo,
          ),
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.trash),
            title: l10n.settingsClearAllTitle,
            subtitle: l10n.settingsClearAllSubtitle,
            destructive: true,
            onTap: onClearAll,
          ),
        ],
      ),
    );
  }
}
