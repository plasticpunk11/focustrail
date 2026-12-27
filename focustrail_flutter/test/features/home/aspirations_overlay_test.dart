import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/features/home/ui/aspirations_overlay.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('心愿：添加事件型心愿 + 未来信封存 + 达成回显', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    final OverlayController overlay = harness.container.read(
      overlayControllerProvider.notifier,
    );
    overlay.open(const AspirationsOverlay());
    await tester.pumpAndSettle();

    expect(find.byType(AspirationsView), findsOneWidget);
    expect(find.text('还没有心愿。写下一个想去的地方，或一件想做成的事。'), findsOneWidget);

    await tester.tap(find.byKey(const Key('aspirations-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('想做的事').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('aspiration-event-title')),
      '跑完半马',
    );
    await tester.enterText(
      find.byKey(const Key('aspiration-future-letter')),
      '记得慢一点也没关系。',
    );
    await tester.tap(find.byKey(const Key('aspiration-save')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AspirationsView),
        matching: find.text('跑完半马'),
      ),
      findsOneWidget,
    );
    expect(find.text('这封信已封存，做到那天才会打开。'), findsOneWidget);

    await tester.tap(find.text('做到了'));
    await tester.pumpAndSettle();
    expect(find.text('这是你当时写下的'), findsOneWidget);
    expect(find.text('记得慢一点也没关系。'), findsOneWidget);

    overlay.closeIfContains<AspirationsOverlay>();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-aspiration-card')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-aspiration-card')),
        matching: find.text('跑完半马'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('home-aspiration-card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-aspiration-card')));
    await tester.pumpAndSettle();
    expect(find.byType(AspirationsView), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('心愿：地点型从世界地点选择并显示进度文案', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      overrides: <Override>[
        catalogProvider.overrideWith(
          (Ref ref) async => loadFullCatalogFromDisk(),
        ),
      ],
    );
    final OverlayController overlay = harness.container.read(
      overlayControllerProvider.notifier,
    );
    overlay.open(const AspirationsOverlay());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('aspirations-add')));
    await tester.pumpAndSettle();
    final String placeName =
        loadFullCatalogFromDisk().worldNow.worldPlaces.first.name;
    await tester.tap(find.text(placeName).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('aspiration-target-date')),
      '2027-01-15',
    );
    await tester.tap(find.byKey(const Key('aspiration-save')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AspirationsView),
        matching: find.text(placeName),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('距离去见你还有'), findsWidgets);
    expect(find.textContaining('已为它走了'), findsWidgets);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
