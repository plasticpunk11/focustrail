import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 漫游结算页顶部：脚印图标 + 「漫游结算 · 标签」 + 地点名。
class SettlementRoamHeader extends StatelessWidget {
  const SettlementRoamHeader({
    super.key,
    required this.placeName,
    required this.sessionTag,
    required this.tokens,
  });

  final String placeName;
  final String sessionTag;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: AppIcon(
            const KubaiLineIcon(KubaiLineIcons.footprints),
            size: 24,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.settlementCampHeader(l10n.roamSettlementSubtitle, sessionTag),
          key: const Key('roam-settle-title'),
          style: AppTextStyles.sans(
            size: 11,
            letterSpacing: 1.2,
            color: tokens.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          placeName,
          key: const Key('roam-settle-place-name'),
          textAlign: TextAlign.center,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
      ],
    );
  }
}
