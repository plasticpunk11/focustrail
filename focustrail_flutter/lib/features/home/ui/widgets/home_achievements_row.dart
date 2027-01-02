import 'package:flutter/widgets.dart';

import '../../../../core/theme/layout.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_quote_achieve.dart';

/// 首页底部成就三格。
class HomeAchievementsRow extends StatelessWidget {
  const HomeAchievementsRow({
    super.key,
    required this.totalWalkedKm,
    required this.finishedCount,
    required this.routeCount,
  });

  final double totalWalkedKm;
  final int finishedCount;
  final int routeCount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        children: <Widget>[
          HomeAchieveCell(
            value: totalWalkedKm.toStringAsFixed(1),
            unit: l10n.homeDistanceUnit,
            label: l10n.homeTotalMileage,
          ),
          const SizedBox(width: AppSpacing.s2),
          HomeAchieveCell(
            value: '$finishedCount',
            unit: l10n.homeJourneyCountUnit,
            label: l10n.homeFinishedJourneys,
          ),
          const SizedBox(width: AppSpacing.s2),
          HomeAchieveCell(
            value: '$routeCount',
            unit: l10n.homeRouteCountUnit,
            label: l10n.homeExplorableRoutes,
          ),
        ],
      ),
    );
  }
}
