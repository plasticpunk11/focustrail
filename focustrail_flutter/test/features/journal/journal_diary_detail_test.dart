import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/controller/diary_providers.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_detail_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('详情内容：顶栏「日记」+ 页码 / 日志行 / 标题 / 专注行 / 地点里程 / 来源说明 / 固定页脚', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
          metersEarned: 4100,
        ),
      ],
    );
    addTearDown(container.dispose);
    await settleDiaryProviders(container);
    final DiaryEntry entry = container.read(diaryBookProvider).entries.first;
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const DiaryDetailView(diaryId: 'diary-s-1'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 顶栏：居中「日记」+ 右侧页码；页脚：品牌 + 第 N 篇。
    expect(find.text('日记'), findsNWidgets(2));
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('第 1 篇 / 共 1 篇'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('diary-topbar-info')),
      findsNothing,
    );

    // 日志行 / 标题 / 专注行 / 事实。
    expect(find.text('2026年12月26日 周六'), findsOneWidget);
    expect(find.text('徒步'), findsOneWidget);
    expect(find.text('09:20'), findsWidgets);
    expect(find.text(entry.title), findsOneWidget);
    expect(find.text('专注 1 小时 20 分'), findsOneWidget);
    expect(find.text('4.10 km'), findsOneWidget);
    expect(find.textContaining('武功山'), findsWidgets);
    expect(find.text('这页由这次行程自动整理，图片为沿途示意图。'), findsOneWidget);
    // 详情不显示路迹条，也不在正文内嵌小图（图片只在画廊里）。
    expect(find.textContaining('路迹'), findsNothing);
    expect(find.byKey(const ValueKey<String>('diary-gallery')), findsOneWidget);
  });

  testWidgets('图片画廊与全屏预览：页码 / 切换 / 关闭', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
          metersEarned: 4100,
        ),
      ],
    );
    addTearDown(container.dispose);
    await settleDiaryProviders(container);
    final DiaryEntry entry = container.read(diaryBookProvider).entries.first;
    final int total = entry.imageUrls.length;
    expect(total, greaterThan(1));

    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const DiaryDetailView(diaryId: 'diary-s-1'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('diary-gallery-counter')),
        matching: find.text('1 / $total'),
      ),
      findsOneWidget,
    );

    // 点第一张照片印打开全屏预览。
    await tester.tap(
      find.byKey(const ValueKey<String>('diary-gallery-photo-0')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final Finder preview = find.byKey(
      const ValueKey<String>('diary-photo-preview'),
    );
    expect(preview, findsOneWidget);
    expect(
      find.descendant(of: preview, matching: find.text('1 / $total')),
      findsOneWidget,
    );

    // 下一张箭头。
    await tester.tap(
      find.byKey(const ValueKey<String>('diary-photo-preview-next')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(of: preview, matching: find.text('2 / $total')),
      findsOneWidget,
    );

    // 左右滑动切换。
    await tester.drag(
      find.byKey(const ValueKey<String>('diary-photo-preview-pages')),
      const Offset(-320, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.descendant(of: preview, matching: find.text('3 / $total')),
      findsOneWidget,
    );

    // 关闭预览回到详情。
    await tester.tap(
      find.byKey(const ValueKey<String>('diary-photo-preview-close')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(preview, findsNothing);
    expect(find.byType(DiaryDetailView), findsOneWidget);
  });

  testWidgets('单图日记：画廊 1 / 1，仍可打开预览', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-short',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 8, 15),
          effectiveSeconds: 900,
          metersEarned: 800,
        ),
      ],
    );
    addTearDown(container.dispose);
    await settleDiaryProviders(container);
    final DiaryEntry entry = container.read(diaryBookProvider).entries.first;
    expect(entry.imageUrls.length, 1);

    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const DiaryDetailView(diaryId: 'diary-s-short'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('diary-gallery-counter')),
        matching: find.text('1 / 1'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('diary-gallery-photo-0')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey<String>('diary-photo-preview')),
      findsOneWidget,
    );
  });

  testWidgets('翻页经 OverlayHost 原位替换：上一篇/下一篇与禁用态', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
        ),
        diaryHike(
          id: 's-2',
          startedLocal: DateTime(2026, 12, 10, 7, 30),
          endedLocal: DateTime(2026, 12, 10, 8, 15),
          effectiveSeconds: 2700,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(container: container, home: const OverlayHost()),
    );
    await tester.pump();

    container
        .read(overlayControllerProvider.notifier)
        .open(const DiaryDetailOverlay(diaryId: 'diary-s-1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 最新一篇：第 1 篇，下一篇禁用，上一篇可用。
    expect(find.text('第 1 篇 / 共 2 篇'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('diary-pager-next')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      container.read(overlayControllerProvider).top,
      isA<DiaryDetailOverlay>().having(
        (DiaryDetailOverlay o) => o.diaryId,
        'diaryId',
        'diary-s-1',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('diary-pager-prev')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('第 2 篇 / 共 2 篇'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    final AppOverlay? top = container.read(overlayControllerProvider).top;
    expect(
      top,
      isA<DiaryDetailOverlay>().having(
        (DiaryDetailOverlay o) => o.diaryId,
        'diaryId',
        'diary-s-2',
      ),
    );

    // 关闭顶栏 → 栈清空。
    await tester.tap(find.byKey(const ValueKey<String>('diary-topbar-back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
  });
}
