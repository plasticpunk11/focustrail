import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/route.dart';

/// 商店持久化动作集合。
///
/// 解锁单路线、激活 Pro Demo、恢复购买全部走这里，view 只负责展示与 toast。
final Provider<StoreActions> storeActionsProvider = Provider<StoreActions>(
  (ref) => StoreActions(ref),
);

class StoreActions {
  const StoreActions(this._ref);

  final Ref _ref;

  Future<void> unlockRoute(String routeId) =>
      _ref.read(focusStoreProvider).unlockRoute(routeId);

  Future<void> activateProDemo(TrailCatalog catalog) => _ref
      .read(focusStoreProvider)
      .activateProDemo(
        catalog.routes.map((Route route) => route.id).toList(growable: false),
      );

  Future<int> restorePurchases() =>
      _ref.read(focusStoreProvider).restorePurchases();
}
