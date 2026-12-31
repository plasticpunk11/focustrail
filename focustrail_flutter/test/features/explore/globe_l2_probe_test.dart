@Tags(<String>['manual'])
library;

import 'package:flutter_scene/scene.dart';
import 'package:flutter_test/flutter_test.dart';

/// L2 能力探针（V0）：确认 `flutter test` 是否具备 Flutter GPU/离屏渲染能力。
///
/// 结论（2026-12-30）：`flutter test` 没有 Impeller，`FlutterScene.ensureInitialized()`
/// 后仍报 “Flutter GPU requires the Impeller rendering backend”，因此 L2 光栅
/// 检查仍需运行页面（浏览器单层小视口）。
/// 若未来该测试开始通过（`isReadyToRender == true`），说明引擎支持测试内
/// 离屏渲染，应把 L2 改成纯 `flutter test` 的 golden。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('flutter test 内 GPU 上下文不可用（预期失败路径）', () async {
    Object? error;
    bool ready = false;
    try {
      FlutterScene.ensureInitialized();
      await Scene.initializeStaticResources();
      ready = Scene.isReadyToRender;
    } catch (e) {
      error = e;
    }
    // ignore: avoid_print
    print('L2 probe: ready=$ready error=$error');
    expect(ready, isFalse, reason: '若为 true，说明测试内可离屏渲染，应改用纯 Dart L2');
    expect(error, isNotNull);
  });
}
