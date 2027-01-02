import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/layout.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import 'home_strips.dart';

/// 首页当前旅程入口：仅在有进行中旅程时显示当前旅程条。
///
/// 无进行中旅程时首屏不再显示「开始一段旅程」独立卡：下方时令策展的
/// 线路卡与底栏「探索」已承担挑路线的入口，首屏直接露出线路。
class HomeJourneyEntry extends StatelessWidget {
  const HomeJourneyEntry({
    super.key,
    required this.activeTrek,
    required this.activeRoute,
    required this.nextMilestone,
    required this.progressPct,
    required this.onOpenActive,
  });

  final Trek activeTrek;
  final Route activeRoute;
  final Milestone? nextMilestone;
  final double progressPct;
  final VoidCallback onOpenActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: HomeCurrentStrip(
        trek: activeTrek,
        route: activeRoute,
        nextMilestone: nextMilestone,
        progressPct: progressPct,
        onTap: onOpenActive,
      ),
    );
  }
}
