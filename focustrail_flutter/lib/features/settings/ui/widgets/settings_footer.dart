import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

class SettingsFooter extends StatelessWidget {
  const SettingsFooter({super.key, required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppTextStyles.caption(color: tokens.textMuted),
        children: <InlineSpan>[
          TextSpan(
            text: 'FocusTrail Demo v1.2  ',
            style: AppTextStyles.label(size: 12, color: tokens.textSecondary),
          ),
          TextSpan(text: AppLocalizations.of(context).settingsFooterTagline),
        ],
      ),
    );
  }
}
