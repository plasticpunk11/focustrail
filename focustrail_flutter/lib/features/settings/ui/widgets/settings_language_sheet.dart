import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/l10n/app_locale_pref.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_rows.dart';

/// 语言选择 Sheet：跟随系统 + 四种语言，选中即生效。
class SettingsLanguageSheet extends StatelessWidget {
  const SettingsLanguageSheet({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final AppLocalePref current;
  final ValueChanged<AppLocalePref> onSelected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    String label(AppLocalePref pref) => switch (pref) {
      AppLocalePref.system => l10n.settingsLanguageSystem,
      AppLocalePref.zh => l10n.settingsLanguageZh,
      AppLocalePref.en => l10n.settingsLanguageEn,
      AppLocalePref.ja => l10n.settingsLanguageJa,
      AppLocalePref.zhHant => l10n.settingsLanguageZhHant,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.settingsLanguage,
            style: AppTextStyles.sans(
              size: 16,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        for (final AppLocalePref pref in AppLocalePref.values)
          SettingsActionRow(
            tokens: tokens,
            icon: pref == current
                ? const KubaiLineIcon(KubaiLineIcons.check)
                : const KubaiLineIcon(KubaiLineIcons.languages),
            title: label(pref),
            subtitle: pref == AppLocalePref.system
                ? l10n.settingsLanguageFollowSystemHint
                : null,
            onTap: () => onSelected(pref),
          ),
      ],
    );
  }
}
