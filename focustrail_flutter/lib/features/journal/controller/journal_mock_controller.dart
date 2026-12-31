import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../data/providers.dart';
import '../../../dev/archive_mock_data.dart';
import '../../../domain/models/focus_session.dart';

/// 旅记页开发者工具开关：仅 debug 构建可见。
///
/// 测试 / 截图 harness 可覆盖为 `false`，避免开发浮层污染视觉基线。
final Provider<bool> journalDevToolsEnabledProvider = Provider<bool>(
  (ref) => kDebugMode,
);

/// 旅记页模拟数据开关。
///
/// 只切内存覆盖层，不写数据库；关闭即恢复真实会话。
class JournalMockController extends Notifier<bool> {
  @override
  bool build() => false;

  void fill() {
    if (!ref.read(journalDevToolsEnabledProvider)) return;
    state = true;
  }

  void clear() {
    if (!state) return;
    state = false;
  }
}

final NotifierProvider<JournalMockController, bool> journalMockEnabledProvider =
    NotifierProvider<JournalMockController, bool>(JournalMockController.new);

/// 旅记页模拟会话：与足迹页模拟数据同源（`ArchiveMockData`），
/// 未启用时为空列表（不生成数据）。
final Provider<List<FocusSession>> journalMockSessionsProvider =
    Provider<List<FocusSession>>((ref) {
      if (!ref.watch(journalMockEnabledProvider)) {
        return const <FocusSession>[];
      }
      return ArchiveMockData.sessions(ref.watch(clockProvider)());
    });

/// 旅记页实际读取的会话流：模拟开启时用内存数据覆盖，否则透传真实会话。
final Provider<AsyncValue<List<FocusSession>>> diarySessionsProvider =
    Provider<AsyncValue<List<FocusSession>>>((ref) {
      if (ref.watch(journalMockEnabledProvider)) {
        return AsyncData<List<FocusSession>>(
          ref.watch(journalMockSessionsProvider),
        );
      }
      return ref.watch(sessionsProvider);
    });
