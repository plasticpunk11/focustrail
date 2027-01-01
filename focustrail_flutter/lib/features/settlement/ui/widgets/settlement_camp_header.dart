import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结算页顶部：打卡图标 + 「抵达/休整 + 标签」 + 路线名。
class SettlementCampHeader extends StatelessWidget {
  const SettlementCampHeader({
    super.key,
    required this.justFinished,
    required this.sessionTag,
    required this.routeName,
    required this.tokens,
  });

  final bool justFinished;
  final String sessionTag;
  final String routeName;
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
            const KubaiLineIcon(KubaiLineIcons.circleCheck),
            size: 24,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.settlementCampHeader(
            justFinished ? l10n.settlementArrived : l10n.settlementCampRested,
            sessionTag,
          ),
          style: AppTextStyles.sans(
            size: 11,
            letterSpacing: 1.2,
            color: tokens.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          routeName,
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
