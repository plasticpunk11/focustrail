import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 用户资料卡：头像 + 昵称 + 账号状态 + 连接同步。
class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.tokens,
    required this.nickname,
    required this.accountText,
    required this.cloudConnected,
    required this.onSync,
  });

  final DesignTokens tokens;
  final String nickname;
  final String accountText;
  final bool cloudConnected;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final String initial = nickname.characters.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0B0B0C).withValues(alpha: 0.025),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              initial,
              style: AppTextStyles.sans(
                size: 18,
                weight: FontWeight.w700,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  nickname,
                  style: AppTextStyles.sans(
                    size: 15,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  accountText,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.45,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SettingsSyncButton(
            tokens: tokens,
            connected: cloudConnected,
            onTap: onSync,
          ),
        ],
      ),
    );
  }
}

class SettingsSyncButton extends StatelessWidget {
  const SettingsSyncButton({
    super.key,
    required this.tokens,
    required this.connected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final bool connected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String label = connected
        ? AppLocalizations.of(context).settingsSyncDisconnect
        : AppLocalizations.of(context).settingsSyncConnect;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: tokens.hairline),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
