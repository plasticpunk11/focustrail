import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

void main() {
  late ProviderContainer container;
  late OverlayController controller;

  setUp(() {
    container = ProviderContainer();
    controller = container.read(overlayControllerProvider.notifier);
  });

  tearDown(() => container.dispose());

  List<Type> stackTypes() => container
      .read(overlayControllerProvider)
      .layers
      .map((o) => o.runtimeType)
      .toList();

  test('open：同类型只保留一个并置顶', () {
    controller.open(const RouteDetailOverlay(routeId: 'a'));
    controller.open(const SettingsOverlay());
    controller.open(const RouteDetailOverlay(routeId: 'b'));

    final List<AppOverlay> layers = container
        .read(overlayControllerProvider)
        .layers;
    expect(layers, hasLength(2));
    expect(layers.last, isA<RouteDetailOverlay>());
    expect((layers.last as RouteDetailOverlay).routeId, 'b');
    expect(layers.first, isA<SettingsOverlay>());
  });

  test('closeTop 返回是否关闭，并保持栈顺序', () {
    expect(controller.closeTop(), isFalse);
    controller.open(const SettingsOverlay());
    controller.open(const StoreOverlay());
    expect(controller.closeTop(), isTrue);
    expect(stackTypes(), <Type>[SettingsOverlay]);
    expect(
      container.read(overlayControllerProvider).top,
      isA<SettingsOverlay>(),
    );
  });

  test('closeIfContains 移除全部同型', () {
    controller.open(const StoreOverlay());
    controller.open(const SettingsOverlay());
    expect(controller.closeIfContains<SettingsOverlay>(), isTrue);
    expect(stackTypes(), <Type>[StoreOverlay]);
    expect(controller.closeIfContains<SettingsOverlay>(), isFalse);
  });

  test('close 只移除指定实例，closeAll 清空', () {
    const RouteDetailOverlay detail = RouteDetailOverlay(routeId: 'a');
    controller.open(detail);
    controller.open(const SettingsOverlay());
    controller.close(detail);
    expect(stackTypes(), <Type>[SettingsOverlay]);
    controller.closeAll();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
  });
}
