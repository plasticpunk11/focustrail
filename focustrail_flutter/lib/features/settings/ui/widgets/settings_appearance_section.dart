import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_controls.dart';
import 'settings_rows.dart';
import 'settings_section_card.dart';

/// 设置页「外观与体验」分区：语言、主题、底图与动画档位。
class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({
    super.key,
    required this.tokens,
    required this.settings,
    required this.languageLabel,
    required this.onPickLanguage,
    required this.onThemeSelected,
    required this.onUpdate,
  });

  final DesignTokens tokens;
  final UserSettings settings;
  final String languageLabel;
  final VoidCallback onPickLanguage;
  final ValueChanged<AppThemeMode> onThemeSelected;
  final Future<void> Function(UserSettings Function(UserSettings)) onUpdate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      label: l10n.settingsSectionAppearance,
      meta: 'APPEARANCE',
      tokens: tokens,
      child: SettingsCard(
        tokens: tokens,
        children: <Widget>[
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.languages),
            title: l10n.settingsLanguage,
            subtitle: l10n.settingsLanguageSubtitle,
            trailingLabel: languageLabel,
            onTap: onPickLanguage,
          ),
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.sun),
            title: l10n.settingsThemeTitle,
            subtitle: l10n.settingsThemeSubtitle,
          ),
          SettingsSubBlock(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SettingsThemeCard(
                    tokens: tokens,
                    label: l10n.settingsThemeLight,
                    dark: false,
                    selected: settings.theme == AppThemeMode.light,
                    onTap: () => onThemeSelected(AppThemeMode.light),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SettingsThemeCard(
                    tokens: tokens,
                    label: l10n.settingsThemeDark,
                    dark: true,
                    selected: settings.theme == AppThemeMode.dark,
                    onTap: () => onThemeSelected(AppThemeMode.dark),
                  ),
                ),
              ],
            ),
          ),
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.map),
            title: l10n.settingsMapTitle,
            subtitle: l10n.settingsMapSubtitle,
            trailing: Text(
              l10n.settingsMapFollowTheme,
              style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
            ),
          ),
          SettingsRow(
            tokens: tokens,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.sparkles),
            title: l10n.settingsAnimationTitle,
            subtitle: l10n.settingsAnimationSubtitle,
            trailing: SettingsSwitch(
              tokens: tokens,
              label: l10n.settingsAnimationTitle,
              value: settings.animationQuality == AnimationQuality.high,
              onChanged: (bool v) => onUpdate(
                (UserSettings c) => c.copyWith(
                  animationQuality: v
                      ? AnimationQuality.high
                      : AnimationQuality.low,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
