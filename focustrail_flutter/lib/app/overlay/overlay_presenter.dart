import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../overlay_controller.dart';
import 'app_confirm.dart';

/// 监听覆盖层状态中的「短暂模态」类型，调用 shadcn 的 route 级 API 呈现，
/// 返回后同步 controller（迁移计划 §3.2 / §5.6）。
///
/// 全屏业务页面仍由 [OverlayHost] 渲染；本组件只处理 ConfirmOverlay，
/// 不把 ShadDialog 直接塞进 Stack。
class OverlayPresenter extends ConsumerStatefulWidget {
  const OverlayPresenter({super.key});

  @override
  ConsumerState<OverlayPresenter> createState() => _OverlayPresenterState();
}

class _OverlayPresenterState extends ConsumerState<OverlayPresenter> {
  ConfirmOverlay? _active;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(covariant OverlayPresenter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_showing) return;
    final AppOverlayState state = ref.read(overlayControllerProvider);
    final List<ConfirmOverlay> confirms = state.layers
        .whereType<ConfirmOverlay>()
        .toList();
    final ConfirmOverlay? next = confirms.isEmpty ? null : confirms.last;
    if (next == null || identical(next, _active)) return;

    setState(() => _active = next);
    _present(next);
  }

  Future<void> _present(ConfirmOverlay overlay) async {
    setState(() => _showing = true);
    // dialog 需要在下一帧挂载后显示，确保 context 已就绪。
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    final bool confirmed = await showAppConfirm(
      context: context,
      title: overlay.title,
      message: overlay.message,
      confirmLabel: overlay.confirmLabel,
      cancelLabel: overlay.cancelLabel,
      destructive: overlay.destructive,
    );

    overlay.completer?.complete(confirmed);
    if (!mounted) return;
    ref.read(overlayControllerProvider.notifier).close(overlay);
    setState(() {
      _active = null;
      _showing = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  Widget build(BuildContext context) {
    // 监听状态变化以触发 _sync（didUpdateWidget 不一定 fired）。
    ref.watch(overlayControllerProvider);
    return const SizedBox.shrink();
  }
}
