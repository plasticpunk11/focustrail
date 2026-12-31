import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/features/journal/controller/diary_providers.dart';
import 'package:focustrail_flutter/features/journal/ui/postcards/postcard_detail_view.dart';
import 'package:focustrail_flutter/features/journal/ui/postcards/postcard_gallery_view.dart';
import 'package:focustrail_flutter/features/journal/ui/postcards/postcard_paper.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

List<FocusSession> get _oneHike => <FocusSession>[
  diaryHike(
    id: 's-1',
    startedLocal: DateTime(2026, 12, 26, 8, 0),
    endedLocal: DateTime(2026, 12, 26, 9, 20),
    effectiveSeconds: 4800,
    metersEarned: 4100,
  ),
];

void main() {
  testWidgets('空态：说明 + 空提示 + 三个筛选计数为 0', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer();
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: PostcardGalleryView(onOpenPostcard: (DiaryPostcard p) {}),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('每完成一次徒步'), findsOneWidget);
    expect(find.text('全部 0'), findsOneWidget);
    expect(find.text('行程 0'), findsOneWidget);
    expect(find.text('路过 0'), findsOneWidget);
    expect(find.textContaining('还没有明信片'), findsOneWidget);
  });

  testWidgets('画廊：计数 / 筛选 / 点击打开', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _oneHike,
      roamSessions: <RoamSession>[
        diaryRoam(
          id: 'roam-1',
          startedLocal: DateTime(2026, 12, 20, 9),
          endedLocal: DateTime(2026, 12, 20, 9, 30),
          encounters: <RoamEncounter>[
            diaryEncounter(poiId: 'p1', name: '街角咖啡'),
            diaryEncounter(poiId: 'p2', name: '旧书店'),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    final List<String> opened = <String>[];
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: PostcardGalleryView(
          onOpenPostcard: (DiaryPostcard p) => opened.add(p.id),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('全部 3'), findsOneWidget);
    expect(find.text('行程 1'), findsOneWidget);
    expect(find.text('路过 2'), findsOneWidget);
    expect(find.text('街角咖啡'), findsOneWidget);
    expect(find.text('旧书店'), findsOneWidget);

    // 切到「行程」只剩 1 张。
    await tester.tap(
      find.byKey(const ValueKey<String>('postcard-filter-trip')),
    );
    await tester.pump();
    expect(find.text('旧书店'), findsNothing);
    expect(find.textContaining('武功山'), findsOneWidget);

    // 点击卡片打开。
    await tester.tap(find.byKey(const ValueKey<String>('postcard-filter-all')));
    await tester.pump();
    await tester.ensureVisible(find.text('街角咖啡'));
    await tester.tap(find.text('街角咖啡'));
    expect(opened, hasLength(1));
    expect(opened.single, contains('enc-p1'));
  });

  testWidgets('详情：翻面正反内容切换（含减弱动效直接切面），并可关闭', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(sessions: _oneHike);
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    int closes = 0;
    await settleDiaryProviders(container);
    final DiaryBook book = container.read(diaryBookProvider);
    final DiaryPostcard card = book.postcards.single;
    final String postcardId = card.id;
    final String quote = postcardMotivationQuote(
      lookupAppLocalizations(const Locale('zh')),
      card,
    );
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: PostcardDetailView(
          postcardId: postcardId,
          onClose: () => closes += 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('明信片'), findsOneWidget);
    expect(find.text('翻到背面'), findsOneWidget);
    expect(
      find.byKey(ValueKey<String>('postcard-face-$postcardId')),
      findsOneWidget,
    );
    expect(find.text(quote), findsOneWidget);
    expect(find.text(card.message), findsNothing);
    expect(find.byKey(const ValueKey<String>('postcard-next')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('postcard-flip')));
    await tester.pumpAndSettle();
    expect(find.text('翻回正面'), findsOneWidget);
    expect(find.text('未来的自己'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(find.text('行程'), findsOneWidget);
    expect(find.text(card.message), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('postcard-back')));
    expect(closes, 1);
  });

  testWidgets('详情：左右箭头切换上一张 / 下一张明信片并回到正面', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _oneHike,
      roamSessions: <RoamSession>[
        diaryRoam(
          id: 'roam-1',
          startedLocal: DateTime(2026, 12, 20, 9),
          endedLocal: DateTime(2026, 12, 20, 9, 30),
          encounters: <RoamEncounter>[
            diaryEncounter(poiId: 'p1', name: '街角咖啡', atM: 600),
            diaryEncounter(poiId: 'p2', name: '旧书店', atM: 1500),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await settleDiaryProviders(container);
    final List<DiaryPostcard> cards = container
        .read(diaryBookProvider)
        .postcards;
    expect(cards, hasLength(3));
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: PostcardDetailView(postcardId: cards.first.id),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byKey(ValueKey<String>('postcard-face-${cards[0].id}')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('postcard-next')));
    await tester.pump();
    expect(
      find.byKey(ValueKey<String>('postcard-face-${cards[1].id}')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('postcard-next')));
    await tester.pump();
    expect(
      find.byKey(ValueKey<String>('postcard-face-${cards[2].id}')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('postcard-prev')));
    await tester.pump();
    expect(
      find.byKey(ValueKey<String>('postcard-face-${cards[1].id}')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('postcard-flip')));
    await tester.pumpAndSettle();
    expect(find.text('翻回正面'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('postcard-next')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('postcard-flip')));
    await tester.pumpAndSettle();
    expect(find.text('翻到背面'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('postcard-next')), findsOneWidget);
  });

  test('正面短句池：字数受控、四语言各 12 句且按 ID 稳定选取', () async {
    final List<Locale> locales = <Locale>[
      const Locale('zh'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      const Locale('en'),
      const Locale('ja'),
    ];
    for (final Locale locale in locales) {
      final AppLocalizations l10n = lookupAppLocalizations(locale);
      final List<String> quotes = postcardMotivationQuotes(l10n);
      expect(quotes, hasLength(12));
      expect(quotes.toSet(), hasLength(12));
      final int maxChars = locale.languageCode == 'en' ? 50 : 13;
      for (final String quote in quotes) {
        expect(
          quote.runes.length,
          lessThanOrEqualTo(maxChars),
          reason: '$locale: $quote',
        );
      }
    }
    final ProviderContainer container = diaryTestContainer(sessions: _oneHike);
    addTearDown(container.dispose);
    await settleDiaryProviders(container);
    final DiaryPostcard card = container
        .read(diaryBookProvider)
        .postcards
        .single;
    final AppLocalizations zh = lookupAppLocalizations(const Locale('zh'));
    final String first = postcardMotivationQuote(zh, card);
    expect(postcardMotivationQuotes(zh), contains(first));
    expect(postcardMotivationQuote(zh, card), first);
  });

  testWidgets('减弱动效下翻面不做旋转（直接切面）', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(sessions: _oneHike);
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await settleDiaryProviders(container);
    final String postcardId = container
        .read(diaryBookProvider)
        .postcards
        .single
        .id;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: PostcardDetailView(postcardId: postcardId),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('翻到背面'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('postcard-flip')));
    await tester.pump();
    expect(find.text('翻回正面'), findsOneWidget);
    // 减弱动效时不做翻转：翻面子树内不应有带透视的 rotateY 矩阵。
    final Iterable<Transform> transforms = tester.widgetList<Transform>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('postcard-flip')),
        matching: find.byType(Transform),
      ),
    );
    expect(
      transforms.every((Transform t) => t.transform.storage[11] == 0),
      isTrue,
    );
    expect(find.text('未来的自己'), findsOneWidget);
  });

  testWidgets('经 OverlayHost 打开 / 关闭明信片详情', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(sessions: _oneHike);
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await settleDiaryProviders(container);
    final String postcardId = container
        .read(diaryBookProvider)
        .postcards
        .single
        .id;
    await tester.pumpWidget(
      diaryTestShell(container: container, home: const OverlayHost()),
    );
    await tester.pump();
    container
        .read(overlayControllerProvider.notifier)
        .open(PostcardDetailOverlay(postcardId: postcardId));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PostcardDetailView), findsOneWidget);
    expect(find.text('翻到背面'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('postcard-back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
  });
}
