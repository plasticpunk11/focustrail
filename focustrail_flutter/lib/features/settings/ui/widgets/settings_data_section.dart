import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settings_rows.dart';
import 'settings_section_card.dart';

/// 设置页「数据与支持」分区：导出、恢复购买、重播引导与隐私说明。
class SettingsDataSection extends StatelessWidget {
  const SettingsDataSection({
    super.key,
    required this.tokens,
    required this.exporting,
    required this.restoring,
    required this.onExport,
    required this.onRestore,
    required this.onReplayOnboarding,
    required this.onShowPrivacy,
    this.showRestore = true,
  });

  final DesignTokens tokens;
  final bool exporting;
  final bool restoring;
  final VoidCallback onExport;
  final VoidCallback onRestore;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onShowPrivacy;

  /// 免费策略（ADR-0011）下隐藏「恢复购买」入口。
  final bool showRestore;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      label: l10n.settingsSectionData,
      meta: 'DATA',
      tokens: tokens,
      child: SettingsCard(
        tokens: tokens,
        children: <Widget>[
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.download),
            title: l10n.settingsExportTitle,
            subtitle: l10n.settingsExportSubtitle,
            trailingLabel: exporting
                ? l10n.settingsExportBusy
                : l10n.settingsExportAction,
            busy: exporting,
            onTap: exporting ? null : onExport,
          ),
          if (showRestore)
            SettingsActionRow(
              tokens: tokens,
              icon: const KubaiLineIcon(KubaiLineIcons.rotateCw),
              title: l10n.settingsRestoreTitle,
              subtitle: l10n.settingsRestoreSubtitle,
              trailingLabel: restoring
                  ? l10n.settingsRestoreBusy
                  : l10n.settingsRestoreAction,
              busy: restoring,
              onTap: restoring ? null : onRestore,
            ),
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.undo2),
            title: l10n.settingsReplayTitle,
            subtitle: l10n.settingsReplaySubtitle,
            trailingLabel: l10n.settingsViewAction,
            onTap: onReplayOnboarding,
          ),
          SettingsActionRow(
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.info),
            title: l10n.settingsPrivacyTitle,
            subtitle: l10n.settingsPrivacySubtitle,
            trailingLabel: l10n.settingsPrivacyAction,
            onTap: onShowPrivacy,
          ),
        ],
      ),
    );
  }
}
