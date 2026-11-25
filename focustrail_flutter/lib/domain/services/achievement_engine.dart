import 'dart:math' as math;

import '../models/achievement.dart';
import '../models/focus_session.dart';
import '../models/trek.dart';

/// 5 个成就进度计算（口径见附录 C.5）。
class AchievementEngine {
  const AchievementEngine();

  List<AchievementProgress> progress({
    required List<AchievementDef> definitions,
    required List<FocusSession> sessions,
    required List<Trek> completedTreks,
    required double totalFocusSeconds,
    required double totalWalkedMeters,
  }) {
    final int totalHours = totalFocusSeconds ~/ 3600;
    final int totalKm = totalWalkedMeters ~/ 1000;
    final int zeroDistractCount = sessions
        .where((FocusSession s) => s.distractCount == 0)
        .length;

    return definitions
        .map((AchievementDef definition) {
          int value = 0;
          switch (definition.id) {
            case 'ach-first-step':
              value = sessions.length;
            case 'ach-first-finish':
            case 'ach-three-peaks':
              value = completedTreks.length;
            case 'ach-ten-hours':
              value = totalHours;
            case 'ach-hundred-km':
              value = totalKm;
            case 'ach-zero-distract':
              value = zeroDistractCount;
            default:
              value = 0;
          }
          return AchievementProgress(
            id: definition.id,
            current: math.min(definition.target, value),
            target: definition.target,
            unlocked: value >= definition.target,
          );
        })
        .toList(growable: false);
  }
}
