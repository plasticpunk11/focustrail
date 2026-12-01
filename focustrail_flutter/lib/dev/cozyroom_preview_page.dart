import 'package:flutter/widgets.dart';

import '../app/overlay_host.dart';
import '../core/widgets/fullscreen_page.dart';
import '../features/cozyroom/scene/iso_room_canvas.dart';
import '../features/cozyroom/ui/cozy_room_base_view.dart';

/// CozyRoom 阶段 6/7 开发预览：不注册生产路由，使用正式 CozyRoom Provider。
class CozyRoomPreviewPage extends StatelessWidget {
  const CozyRoomPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        FullscreenPage(
          title: 'CozyRoom 场景预览',
          subtitle: '阶段 6/7 · 完整卧室功能与只读合并展示',
          onClose: () => Navigator.of(context).maybePop(),
          child: const ColoredBox(
            color: Color(0xFFFFFFFF),
            child: CozyRoomBaseView(),
          ),
        ),
        const Positioned.fill(child: OverlayHost()),
      ],
    );
  }
}

/// 无页面骨架的纯场景入口，供 320 / 390 / 430dp 对拍使用。
class CozyRoomBarePreview extends StatelessWidget {
  const CozyRoomBarePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(color: Color(0xFFFFFFFF), child: CozyRoomSceneView()),
    );
  }
}
