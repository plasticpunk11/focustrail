import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/journal_store.dart';

/// 设置页持久化动作集合。
///
/// 把 `FocusStore` 调用从 view 中收口，view 只保留展示与本地瞬态状态
/// （导出中 / 恢复中），便于单测与后续复用。
final Provider<SettingsActions> settingsActionsProvider =
    Provider<SettingsActions>((ref) => SettingsActions(ref));

class SettingsActions {
  const SettingsActions(this._ref);

  final Ref _ref;

  Future<void> update(UserSettings Function(UserSettings current) transform) =>
      _ref.read(focusStoreProvider).updateSettings(transform);

  /// 主题切换（底图随主题自动切换，无需联动样式字段）。
  Future<void> setTheme(AppThemeMode theme) =>
      update((UserSettings current) => current.copyWith(theme: theme));

  Future<void> replayOnboarding() =>
      _ref.read(focusStoreProvider).setHasSeenOnboarding(false);

  Future<int> restorePurchases() =>
      _ref.read(focusStoreProvider).restorePurchases();

  Future<void> resetDemoData() => _ref.read(focusStoreProvider).resetDemoData();

  Future<void> clearAllData() async {
    final JournalStore journal = _ref.read(journalStoreProvider);
    await _ref.read(focusStoreProvider).clearAllData();
    // IO 的白名单清表已包含旅记；Web 内存实现需要显式清空。
    await journal.clearAll();
  }
}
