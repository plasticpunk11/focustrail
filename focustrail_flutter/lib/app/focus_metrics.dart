import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/models/focus_session.dart';
import '../domain/services/trek_progress_engine.dart';

/// 每个本地日历日的真实有效专注分钟（跨午夜会话按规则拆分）。
final Provider<Map<String, int>> dailyFocusMinutesProvider =
    Provider<Map<String, int>>((ref) {
      final List<FocusSession> sessions =
          ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
      return const TrekProgressEngine().deriveDailyMinutes(sessions);
    });
