import 'package:flutter/widgets.dart' hide Route;

import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import 'home_strips.dart';

/// 首页当前旅程入口：进行中显示进度条，否则显示开始探索。
class HomeJourneyEntry extends StatelessWidget {
  const HomeJourneyEntry({
    super.key,
    required this.activeTrek,
    required this.activeRoute,
    required this.nextMilestone,
    required this.progressPct,
    required this.onOpenActive,
    required this.onExplore,
  });

  final Trek? activeTrek;
  final Route? activeRoute;
  final Milestone? nextMilestone;
  final double progressPct;
  final VoidCallback onOpenActive;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: activeTrek != null && activeRoute != null
          ? HomeCurrentStrip(
              trek: activeTrek!,
              route: activeRoute!,
              nextMilestone: nextMilestone,
              progressPct: progressPct,
              onTap: onOpenActive,
            )
          : HomeStartStrip(onTap: onExplore),
    );
  }
}
