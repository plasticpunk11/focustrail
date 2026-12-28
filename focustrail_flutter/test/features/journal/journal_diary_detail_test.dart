import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_detail_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('纸页内容：标题 / 日期 / 元信息 / 拾光 / 事实行 / 来源说明 / 固定页脚', (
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
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const DiaryDetailView(diaryId: 'diary-s-1'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 顶栏年月标题 + 页脚品牌。
    expect(find.text('2026年12月'), findsOneWidget);
    expect(find.text('旅记'), findsOneWidget);
    expect(find.text('这页由这次行程自动整理，图片为沿途示意图。'), findsOneWidget);
    expect(find.text('第 1 篇 / 共 1 篇'), findsOneWidget);
    // 事实行：时长 + 里程。
    expect(find.textContaining('1 小时 20 分'), findsOneWidget);
    expect(find.textContaining('4.10 km'), findsOneWidget);
  });

  testWidgets('顶栏 ⓘ 打开「关于这页内容」浮层并关闭', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const DiaryDetailView(diaryId: 'diary-s-1'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byKey(const ValueKey<String>('diary-topbar-info')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('关于这页内容'), findsOneWidget);
    expect(find.text('这页由这次行程自动整理，不能编辑。'), findsOneWidget);
    expect(find.text('行程数据'), findsOneWidget);
    expect(find.text('文字'), findsOneWidget);
    expect(find.text('图片'), findsOneWidget);
    expect(find.text('不能编辑'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('diary-info-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('关于这页内容'), findsNothing);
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

    // 最新一篇：下一篇禁用，上一篇可用。
    expect(find.text('第 2 篇 / 共 2 篇'), findsOneWidget);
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
    expect(find.text('第 1 篇 / 共 2 篇'), findsOneWidget);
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
