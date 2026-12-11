import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';

/// 首页动作：UI 不直接写库，统一经这里（与 settings 的 SettingsActions 同构，
/// A3-home-04）。
class HomeActions {
  const HomeActions(this._ref);

  final Ref _ref;

  /// 放弃未结算快照（恢复卡上的「放弃」按钮）。
  Future<void> discardSnapshot() =>
      _ref.read(focusStoreProvider).clearSnapshot();
}

final Provider<HomeActions> homeActionsProvider = Provider<HomeActions>(
  HomeActions.new,
);
