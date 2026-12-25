import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/app_icon_button.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_achievements_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/export/journal_export.dart';
import 'package:focustrail_flutter/features/journal/ui/export/journal_export_gateway.dart';
import 'package:focustrail_flutter/features/journal/ui/export/journal_export_service.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

void main() {
  group('JournalExportService 计数边界', () {
    testWidgets('单页保存成功后 exportCount + 1', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final store = MemoryJournalStore();
        final gateway = _FakeExportGateway();
        final capturer = _FakeCapturer();
        final container = _exportContainer(store, gateway, capturer);
        final count = _waitForExportCount(container, 1);

        await container
            .read(journalExportServiceProvider)
            .exportCurrent(GlobalKey(), 'page-1');

        await count;
        expect(gateway.saveCalls, 1);
        expect(gateway.shareCalls, 0);
        expect(capturer.captureCalls, 1);
        expect(capturer.pixelRatios.single, kJournalExportPixelRatio);
        expect(gateway.saveNames.single, 'page-1');
        expect((await store.getCreativeStats()).exportCount, 1);
      });
    });

    testWidgets('捕获失败不保存、不计数', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final store = MemoryJournalStore();
        final gateway = _FakeExportGateway();
        final capturer = _FakeCapturer(captureError: StateError('capture'));
        final container = _exportContainer(store, gateway, capturer);

        await expectLater(
          container
              .read(journalExportServiceProvider)
              .exportCurrent(GlobalKey(), 'page-capture-failure'),
          throwsStateError,
        );

        expect(gateway.saveCalls, 0);
        expect(store.exportWrites, 0);
        expect((await store.getCreativeStats()).exportCount, 0);
        expect(container.read(journalAchievementStatsProvider).exportCount, 0);
      });
    });

    testWidgets('保存失败不计数', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final store = MemoryJournalStore();
        final gateway = _FakeExportGateway(saveError: StateError('gallery'));
        final capturer = _FakeCapturer();
        final container = _exportContainer(store, gateway, capturer);

        await expectLater(
          container
              .read(journalExportServiceProvider)
              .exportCurrent(GlobalKey(), 'page-save-failure'),
          throwsStateError,
        );

        expect(gateway.saveCalls, 1);
        expect(store.exportWrites, 0);
        expect((await store.getCreativeStats()).exportCount, 0);
        expect(container.read(journalAchievementStatsProvider).exportCount, 0);
      });
    });

    testWidgets('分享成功计数；用户取消不计数并抛出取消异常', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final store = MemoryJournalStore();
        final gateway = _FakeExportGateway();
        final capturer = _FakeCapturer();
        final container = _exportContainer(store, gateway, capturer);
        final service = container.read(journalExportServiceProvider);
        final count = _waitForExportCount(container, 1);

        await service.shareCurrent(GlobalKey(), 'page-share');
        await count;

        expect(gateway.shareCalls, 1);
        expect(gateway.saveCalls, 0);
        expect((await store.getCreativeStats()).exportCount, 1);

        final cancelledStore = MemoryJournalStore();
        final cancelledGateway = _FakeExportGateway(shared: false);
        final cancelledContainer = _exportContainer(
          cancelledStore,
          cancelledGateway,
          _FakeCapturer(),
        );

        await expectLater(
          cancelledContainer
              .read(journalExportServiceProvider)
              .shareCurrent(GlobalKey(), 'page-share-cancel'),
          throwsA(isA<JournalExportShareCancelled>()),
        );

        expect(cancelledGateway.shareCalls, 1);
        expect(cancelledStore.exportWrites, 0);
        expect((await cancelledStore.getCreativeStats()).exportCount, 0);
      });
    });

    testWidgets('整本合成保存成功计数；后续保存失败不再增加', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final ui.Image image = await createTestImage(
          width: 12,
          height: 18,
          cache: false,
        );
        addTearDown(image.dispose);
        final store = MemoryJournalStore();
        final gateway = _FakeExportGateway();
        final container = _exportContainer(store, gateway, _FakeCapturer());
        final service = container.read(journalExportServiceProvider);
        final count = _waitForExportCount(container, 1);

        await service.exportBook(
          <ui.Image>[image],
          '整本手账',
          '1 页',
          pageCaptions: const <JournalBookPageCaption>[
            JournalBookPageCaption(
              title: '武功山',
              route: '江西 · 萍乡',
              pageLabel: '1 / 1',
            ),
          ],
        );
        await count;

        expect(gateway.saveCalls, 1);
        expect(
          gateway.saveNames.single,
          startsWith('focustrail-journal-book-'),
        );
        expect(gateway.savedBytes.single, isNotEmpty);
        expect((await store.getCreativeStats()).exportCount, 1);

        gateway.saveError = StateError('gallery-book');
        await expectLater(
          service.exportBook(<ui.Image>[image], '整本手账', '1 页'),
          throwsStateError,
        );

        expect(gateway.saveCalls, 2);
        expect(store.exportWrites, 1);
        expect((await store.getCreativeStats()).exportCount, 1);
      });
    });
  });

  testWidgets('单枚贴纸 PNG 导出落盘且不计入导出成就', (WidgetTester tester) async {
    await tester.runAsync(() async {
      final store = MemoryJournalStore();
      final gateway = _FakeExportGateway();
      final container = _exportContainer(store, gateway, _FakeCapturer());

      await container
          .read(journalExportServiceProvider)
          .exportAssetPng(
            'assets/journal/stickers/ach-first-step.png',
            name: 'focustrail-sticker-ach-first-step',
          );

      expect(gateway.saveCalls, 1);
      expect(gateway.saveNames.single, 'focustrail-sticker-ach-first-step');
      expect(gateway.savedBytes.single, isNotEmpty);
      expect(store.exportWrites, 0);
      expect((await store.getCreativeStats()).exportCount, 0);
      expect(container.read(journalAchievementStatsProvider).exportCount, 0);
    });
  });

  testWidgets('导出中 UI busy 阻止单页重复调用和重复计数', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    final saveGate = Completer<void>();
    final gateway = _FakeExportGateway(saveGate: saveGate);
    final capturer = _FakeCapturer();
    final container = _exportContainer(store, gateway, capturer);
    await setJournalSurface(tester, size: const Size(430, 900));

    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final exportIcon = find.byIcon(LucideIcons.download);
    expect(exportIcon, findsOneWidget);

    // 不插入帧，模拟同一轮连续点击；页面 guard 与随后的 busy 都应拦住。
    await tester.tap(exportIcon);
    await tester.tap(exportIcon);
    await tester.pump();
    await tester.pump();
    expect(gateway.saveCalls, 1);
    final AppIconButton busyButton = tester.widget<AppIconButton>(
      find.widgetWithIcon(AppIconButton, LucideIcons.download),
    );
    expect(busyButton.onPressed, isNull);

    saveGate.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // busy 结束后也没有补跑第二次点击。
    expect(gateway.saveCalls, 1);
    expect(capturer.captureCalls, 1);
    expect(store.exportWrites, 1);
    expect((await store.getCreativeStats()).exportCount, 1);
    expect(tester.takeException(), isNull);

    // 清掉成功 Toast 的真实定时器，避免测试结束后仍有 pending timer。
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 500));
  });

  group('整本长图合成', () {
    testWidgets('合成 PNG 可解码，尺寸与页序正确', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final ui.Image first = await _solidImage(
          420,
          200,
          const Color(0xFFD02020),
        );
        final ui.Image second = await _solidImage(
          420,
          300,
          const Color(0xFF2030D0),
        );
        addTearDown(first.dispose);
        addTearDown(second.dispose);

        final Uint8List png = await composeJournalBookPng(
          pageImages: <ui.Image>[first, second],
          title: '拾光旅行总手账本',
          subtitle: '共 2 篇旅途记录',
          pageCaptions: const <JournalBookPageCaption>[
            JournalBookPageCaption(
              title: '第一页',
              route: '武功山经典穿越',
              pageLabel: '1 / 2',
            ),
            JournalBookPageCaption(
              title: '第二页',
              route: '京郊香八拉轻穿越',
              pageLabel: '2 / 2',
            ),
          ],
        );

        // 110 页头 + 上下各 32 留白 + 每页 54 标题行 + 28 页间距。
        const int expectedWidth = 484;
        const int expectedHeight =
            110 + 32 + (200 + 54 + 28) + (300 + 54 + 28) + 32;

        final ui.Codec codec = await ui.instantiateImageCodec(png);
        final ui.FrameInfo frame = await codec.getNextFrame();
        final ui.Image decoded = frame.image;
        addTearDown(decoded.dispose);
        codec.dispose();

        expect(decoded.width, expectedWidth);
        expect(decoded.height, expectedHeight);

        final ByteData raw = (await decoded.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        // 第 1 页中心在 164 + 100；第 2 页从 392 起，标题行后为 446，中心 +150。
        expect(_pixelAt(raw, expectedWidth, 242, 264), const Color(0xFFD02020));
        expect(_pixelAt(raw, expectedWidth, 242, 596), const Color(0xFF2030D0));
      });
    });

    testWidgets('空页列表也返回可解码 PNG', (WidgetTester tester) async {
      await tester.runAsync(() async {
        final Uint8List png = await composeJournalBookPng(
          pageImages: const <ui.Image>[],
          title: '拾光旅行总手账本',
          subtitle: '共 0 篇旅途记录',
        );

        final ui.Codec codec = await ui.instantiateImageCodec(png);
        final ui.FrameInfo frame = await codec.getNextFrame();
        addTearDown(frame.image.dispose);
        codec.dispose();

        expect(frame.image.width, 484);
        expect(frame.image.height, 110 + 32 + 32);
      });
    });
  });
}

Future<ui.Image> _solidImage(int width, int height, Color color) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final ui.Picture picture = recorder.endRecording();
  try {
    return await picture.toImage(width, height);
  } finally {
    picture.dispose();
  }
}

Color _pixelAt(ByteData raw, int width, int x, int y) {
  final int offset = (y * width + x) * 4;
  return Color.fromARGB(
    raw.getUint8(offset + 3),
    raw.getUint8(offset),
    raw.getUint8(offset + 1),
    raw.getUint8(offset + 2),
  );
}

ProviderContainer _exportContainer(
  MemoryJournalStore store,
  JournalExportGateway gateway,
  _FakeCapturer capturer,
) {
  final container = ProviderContainer(
    overrides: <Override>[
      ...journalProviderOverrides(store),
      treksProvider.overrideWith(
        (Ref ref) => Stream<List<Trek>>.value(const <Trek>[]),
      ),
      journalExportServiceProvider.overrideWith(
        (Ref ref) => JournalExportService(
          ref,
          gateway: gateway,
          capturer: capturer.capture,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _waitForExportCount(ProviderContainer container, int expected) {
  return _waitForProviderValue<JournalAchievementStats>(
    container,
    journalAchievementStatsProvider,
    (JournalAchievementStats stats) => stats.exportCount == expected,
  );
}

Future<T> _waitForProviderValue<T>(
  ProviderContainer container,
  ProviderListenable<T> provider,
  bool Function(T value) matches,
) async {
  final completer = Completer<T>();
  late final ProviderSubscription<T> subscription;

  void check(T value) {
    if (!completer.isCompleted && matches(value)) completer.complete(value);
  }

  subscription = container.listen<T>(
    provider,
    (_, T next) => check(next),
    fireImmediately: true,
  );
  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    subscription.close();
  }
}

class _FakeCapturer {
  _FakeCapturer({this.captureError});

  final Object? captureError;
  int captureCalls = 0;
  final List<double> pixelRatios = <double>[];

  Future<Uint8List> capture(
    GlobalKey boundaryKey, {
    double pixelRatio = kJournalExportPixelRatio,
  }) async {
    captureCalls += 1;
    pixelRatios.add(pixelRatio);
    final Object? error = captureError;
    if (error != null) throw error;
    return Uint8List.fromList(const <int>[1, 2, 3, 4]);
  }
}

class _FakeExportGateway implements JournalExportGateway {
  _FakeExportGateway({this.shared = true, this.saveError, this.saveGate});

  final bool shared;
  Object? saveError;
  final Completer<void>? saveGate;

  int saveCalls = 0;
  int shareCalls = 0;
  final List<String> saveNames = <String>[];
  final List<String> shareNames = <String>[];
  final List<Uint8List> savedBytes = <Uint8List>[];

  @override
  Future<void> saveToGallery(Uint8List bytes, {required String name}) async {
    saveCalls += 1;
    saveNames.add(name);
    savedBytes.add(bytes);
    final Completer<void>? gate = saveGate;
    if (gate != null) await gate.future;
    final Object? error = saveError;
    if (error != null) throw error;
  }

  @override
  Future<bool> share(Uint8List bytes, {required String name}) async {
    shareCalls += 1;
    shareNames.add(name);
    return shared;
  }
}
