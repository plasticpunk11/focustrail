import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/world_now.dart';
import 'package:focustrail_flutter/domain/models/world_postcard_record.dart';
import 'package:focustrail_flutter/domain/services/world_now_engine.dart';
import 'package:focustrail_flutter/features/journal/ui/world_mailbox_overlay.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

WorldPostcardData _samplePostcard(TrailCatalog catalog) {
  final Route route = catalog.routes.first;
  final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
  for (int month = 1; month <= 12; month += 1) {
    for (int hour = 0; hour < 24; hour += 1) {
      final WorldPostcardData? data = engine.postcardFor(
        completedAt: DateTime(2026, month, 15, hour),
        effectiveSeconds: 1500,
        route: route,
        completionCount: 1,
      );
      if (data != null) return data;
    }
  }
  throw StateError('no sample postcard');
}

final Uint8List _pixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

Future<Uint8List> _fakeRender({
  required WorldPostcardData data,
  required WorldNowCatalog catalog,
  required Route route,
  String? backNote,
  AppLocalizations? l10n,
  bool landscape = false,
}) async => _pixelPng;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('世界信箱：列表 / 详情 / 横版切换 / 寄语编辑 / 删除', (WidgetTester tester) async {
    final TrailCatalog catalog = loadFullCatalogFromDisk();
    final WorldPostcardData data = _samplePostcard(catalog);
    final AppHarness harness = await pumpSeededApp(
      tester,
      overrides: <Override>[
        catalogProvider.overrideWith((Ref ref) async => catalog),
        worldMailboxPostcardRendererProvider.overrideWithValue(_fakeRender),
      ],
    );
    final WorldPostcardRecord record = WorldPostcardRecord(
      id: 'world-test-1',
      routeId: data.routeId,
      trekId: 'trek-test',
      completionCount: 1,
      placeId: data.place.id,
      eventId: data.event?.id,
      effectiveSeconds: 1500,
      frontText: data.frontText,
      createdAt: data.completedAt.toUtc().toIso8601String(),
    );
    await harness.container.read(worldPostcardStoreProvider).upsert(record);

    final OverlayController overlay = harness.container.read(
      overlayControllerProvider.notifier,
    );
    overlay.open(const WorldMailboxOverlay());
    await tester.pumpAndSettle();

    expect(find.byType(WorldMailboxView), findsOneWidget);
    expect(find.text(data.place.name), findsWidgets);
    expect(find.text('首次收到'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('world-mailbox-item-world-test-1')),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await tester.tap(
        find.byKey(const ValueKey<String>('world-mailbox-item-world-test-1')),
      );
      await tester.pump();
      await Future<void>.delayed(const Duration(seconds: 1));
      await tester.pump();
    });
    await tester.pumpAndSettle();
    expect(find.text('世界明信片'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('world-mailbox-image-portrait')),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('world-mailbox-landscape')));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('world-mailbox-image-landscape')),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await tester.enterText(
        find.byKey(const Key('world-mailbox-note')),
        '云海刚好漫过山脊',
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    final List<WorldPostcardRecord> stored = await harness.container
        .read(worldPostcardStoreProvider)
        .getAll();
    expect(stored.single.note, '云海刚好漫过山脊');

    await tester.tap(find.byKey(const Key('world-mailbox-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除明信片').last);
    await tester.pumpAndSettle();
    expect(
      await harness.container.read(worldPostcardStoreProvider).getAll(),
      isEmpty,
    );
    expect(find.text('还没有收到世界明信片。完成一条路线，第一张就会寄到。'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
