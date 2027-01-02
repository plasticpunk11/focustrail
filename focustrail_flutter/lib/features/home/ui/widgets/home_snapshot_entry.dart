import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/layout.dart';
import '../../../../domain/models/active_focus_snapshot.dart';
import '../../../../domain/models/route.dart';
import 'home_snapshot_card.dart';

/// 首页未结算恢复入口：带 20px 横向留白的快照卡。
class HomeSnapshotEntry extends StatelessWidget {
  const HomeSnapshotEntry({
    super.key,
    required this.snapshot,
    required this.route,
    required this.onDiscard,
    required this.onResume,
  });

  final ActiveFocusSnapshot snapshot;
  final Route route;
  final VoidCallback onDiscard;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: HomeSnapshotCard(
        snapshot: snapshot,
        route: route,
        onDiscard: onDiscard,
        onResume: onResume,
      ),
    );
  }
}
