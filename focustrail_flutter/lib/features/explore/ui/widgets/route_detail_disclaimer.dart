import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 行前提示：数据驱动的免责声明 + 高海拔风险行（规格 §3.2G）。
class RouteDetailDisclaimer extends StatelessWidget {
  const RouteDetailDisclaimer({
    super.key,
    required this.route,
    required this.tokens,
    required this.maxEle,
  });

  final Route route;
  final DesignTokens tokens;
  final double maxEle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 数据驱动的高海拔风险行（规格 §3.2G）：最高 ele ≥ 5000 才追加。
    final String notice = maxEle >= 5000
        ? '${route.disclaimer}\n'
              '${l10n.exploreAltitudeRisk(maxEle.round())}'
        : route.disclaimer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: KubaiLineIcon(
              KubaiLineIcons.info,
              size: 16,
              color: tokens.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              l10n.explorePreTripNotice(notice),
              style: AppTextStyles.caption(
                color: tokens.textMuted,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
