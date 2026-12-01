import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'overlay_controller.dart';

/// feature 打开覆盖层的唯一入口（迁移计划 §3.3 / §5.6）。
///
/// - `openPage`：打开全屏业务页面（由 OverlayHost 渲染）。
/// - `closeTop` / `close`：关闭栈顶 / 指定层。
///
/// 确认框属于短暂模态，不进入覆盖层栈；业务层直接使用 `showAppConfirm()`。
/// 业务层不再直接持有 OverlayController，保证单一状态源。
final Provider<OverlayAPI> overlayAPIProvider = Provider<OverlayAPI>((ref) {
  return OverlayAPI(ref);
});

class OverlayAPI {
  const OverlayAPI(this._ref);

  final Ref _ref;

  OverlayController get _controller =>
      _ref.read(overlayControllerProvider.notifier);

  void openPage(AppOverlay overlay) => _controller.open(overlay);

  void close(AppOverlay overlay) => _controller.close(overlay);

  void closeTop() => _controller.closeTop();

  void closeIfContains<T extends AppOverlay>() =>
      _controller.closeIfContains<T>();

  void closeAll() => _controller.closeAll();
}
