import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../data/providers.dart';
import '../../../dev/archive_mock_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';

/// 足迹页开发者工具开关：仅 debug 构建可见。
///
/// 测试 / 截图 harness 可覆盖为 `false`，避免开发浮层污染视觉基线。
final Provider<bool> archiveDevToolsEnabledProvider = Provider<bool>(
  (ref) => kDebugMode,
);

/// 足迹页模拟数据开关。
///
/// 只切内存覆盖层，不写数据库；关闭即恢复真实会话与标签。
class ArchiveMockController extends Notifier<bool> {
  @override
  bool build() => false;

  void fill() {
    if (!ref.read(archiveDevToolsEnabledProvider)) return;
    state = true;
  }

  void clear() {
    if (!state) return;
    state = false;
  }
}

final NotifierProvider<ArchiveMockController, bool> archiveMockEnabledProvider =
    NotifierProvider<ArchiveMockController, bool>(ArchiveMockController.new);

/// 当前启用的模拟会话；未启用时为空列表（不生成数据）。
final Provider<List<FocusSession>> archiveMockSessionsProvider =
    Provider<List<FocusSession>>((ref) {
      if (!ref.watch(archiveMockEnabledProvider)) {
        return const <FocusSession>[];
      }
      return ArchiveMockData.sessions(ref.watch(clockProvider)());
    });

/// 模拟模式使用的标签列表：优先真实标签 / 目录标签，最后用内置兜底。
final Provider<List<FocusTag>> archiveMockTagsProvider =
    Provider<List<FocusTag>>((ref) {
      final List<FocusTag> real =
          ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
      if (real.isNotEmpty) return real;
      final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
      final List<FocusTag> catalogTags =
          catalog?.focusTags ?? const <FocusTag>[];
      if (catalogTags.isNotEmpty) return catalogTags;
      return ArchiveMockData.fallbackTags;
    });

/// 足迹页实际读取的会话流：模拟开启时用内存数据覆盖，否则透传真实会话。
final Provider<AsyncValue<List<FocusSession>>> archiveSessionsProvider =
    Provider<AsyncValue<List<FocusSession>>>((ref) {
      if (ref.watch(archiveMockEnabledProvider)) {
        return AsyncData<List<FocusSession>>(
          ref.watch(archiveMockSessionsProvider),
        );
      }
      return ref.watch(sessionsProvider);
    });

/// 足迹页实际读取的标签流：模拟开启时用兜底标签覆盖，否则透传真实标签。
final Provider<AsyncValue<List<FocusTag>>> archiveTagsProvider =
    Provider<AsyncValue<List<FocusTag>>>((ref) {
      if (ref.watch(archiveMockEnabledProvider)) {
        return AsyncData<List<FocusTag>>(ref.watch(archiveMockTagsProvider));
      }
      return ref.watch(focusTagsProvider);
    });
