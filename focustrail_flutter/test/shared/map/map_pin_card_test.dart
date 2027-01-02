import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/shared/map/map_pin_card.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(child: child),
);

void main() {
  testWidgets('单卡显示短名与 meta，点击触发选中', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _host(
        MapPinCard(
          label: '武功山',
          meta: '12 km',
          imageAsset: 'assets/images/__missing__.png',
          semanticsLabel: '查看武功山的 1 条徒步路线',
          onTap: () => taps += 1,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('武功山'), findsOneWidget);
    expect(find.text('12 km'), findsOneWidget);
    await tester.tap(find.byType(MapPinCard));
    expect(taps, 1);
  });

  testWidgets('簇卡显示叠卡与数量文案', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const MapPinCard(
          label: '多洛米蒂',
          meta: '3 条',
          count: 3,
          countLabel: '3 条',
          imageAsset: 'assets/images/__missing__.png',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('多洛米蒂'), findsOneWidget);
    expect(find.text('3 条'), findsNWidgets(2)); // badge + meta
  });

  testWidgets('语义：按钮 + 选中态 + ARB 文案', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const MapPinCard(
          label: '富士山',
          meta: '14 km',
          imageAsset: 'assets/images/__missing__.png',
          selected: true,
          semanticsLabel: '查看富士山的 1 条徒步路线',
        ),
      ),
    );
    await tester.pump();
    final Semantics semantics = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byType(MapPinCard),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(semantics.properties.label, '查看富士山的 1 条徒步路线');
    expect(semantics.properties.button, isTrue);
    expect(semantics.properties.selected, isTrue);
  });

  testWidgets('透明度按 3D 未选中规则衰减', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const MapPinCard(
          label: '黄山',
          meta: '8.0 km',
          imageAsset: 'assets/images/__missing__.png',
          opacity: 0.26,
        ),
      ),
    );
    await tester.pump();
    final Opacity opacity = tester.widget<Opacity>(
      find
          .descendant(
            of: find.byType(MapPinCard),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, closeTo(0.26, 1e-9));
  });

  testWidgets('B9 200% 字号：不钳制缩放、上下排布且不溢出', (WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _host(
        const MapPinCard(
          label: 'Mont Blanc',
          meta: '12 km',
          imageAsset: 'assets/images/__missing__.png',
          semanticsLabel: '查看 Mont Blanc 的 1 条徒步路线',
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final Text label = tester.widget<Text>(find.text('Mont Blanc'));
    expect(label.style?.fontSize, greaterThanOrEqualTo(11));
    final Size card = tester.getSize(find.byType(MapPinCard));
    expect(card.width, greaterThan(104));
    expect(card.height, greaterThan(90));
  });
}
