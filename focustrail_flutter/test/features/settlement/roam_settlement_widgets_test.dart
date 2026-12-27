import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/widgets/app_progress.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_composer.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_copy.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/roam_route_thumbnail.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/settlement_roam_bottom_actions.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/settlement_roam_encounter_list.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/settlement_roam_header.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/settlement_roam_journal_preview.dart';
import 'package:focustrail_flutter/features/settlement/ui/widgets/settlement_roam_stats_card.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget _wrap(Widget child) => ShadApp(
  locale: const Locale('zh'),
  theme: AppShadTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (BuildContext context, Widget? inner) => DesignTokensScope(
    tokens: DesignTokens.light,
    child: inner ?? const SizedBox.shrink(),
  ),
  home: child,
);

RoamEncounter _encounter({
  required String name,
  required RoamPoiCategory category,
  required double atM,
}) => RoamEncounter(
  poiId: name,
  name: name,
  category: category,
  atM: atM,
  atSeconds: atM / 100 * 60,
  triggeredAt: DateTime.utc(2026, 12, 27, 2, 2),
);

RoamJournalDraft _draft() => RoamJournalDraft(
  title: '巴黎 · 漫无目的地走了一会儿',
  opening: '没有目的地，也没有要赶的路。清晨从巴黎出发，沿着小巷慢慢走。',
  encounterLines: const <String>[
    '路过「Café de Flore」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。',
    '路过「Shakespeare and Company」，在门口翻了几页书。',
  ],
  closing: '原来不赶路的时候，巴黎会把细节还给你。',
  routeCoordinates: const <LatLngPoint>[
    LatLngPoint(lat: 48.8566, lng: 2.3522, ele: 0),
    LatLngPoint(lat: 48.857, lng: 2.353, ele: 0),
  ],
  encounters: <RoamEncounter>[
    _encounter(
      name: 'Café de Flore',
      category: RoamPoiCategory.cafe,
      atM: 200,
    ),
    _encounter(
      name: 'Shakespeare and Company',
      category: RoamPoiCategory.bookshop,
      atM: 600,
    ),
  ],
  distanceM: 1200,
  durationMinutes: 15,
  timeOfDay: RoamTimeOfDay.morning,
);

void main() {
  testWidgets('漫游结算头部与统计卡不显示进度条', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: <Widget>[
            SettlementRoamHeader(
              placeName: '巴黎',
              sessionTag: '静心探索',
              tokens: DesignTokens.light,
            ),
            SettlementRoamStatsCard(
              effectiveSeconds: 900,
              walkedMeters: 1200,
              encounterCount: 2,
              tokens: DesignTokens.light,
            ),
          ],
        ),
      ),
    );
    expect(find.text('漫游结算 · 静心探索'), findsOneWidget);
    expect(find.text('巴黎'), findsOneWidget);
    expect(find.text('专注时长'), findsOneWidget);
    expect(find.text('已漫游里程'), findsOneWidget);
    expect(find.text('路过 2 处'), findsOneWidget);
    expect(find.byType(AppProgress), findsNothing);
  });

  testWidgets('路过列表展示名称/类别/句子，空列表显示兜底句', (WidgetTester tester) async {
    final RoamJournalDraft draft = _draft();
    await tester.pumpWidget(
      _wrap(
        SettlementRoamEncounterList(
          encounters: draft.encounters,
          lines: draft.encounterLines,
          tokens: DesignTokens.light,
        ),
      ),
    );
    expect(find.text('沿途路过'), findsOneWidget);
    expect(find.text('Café de Flore'), findsOneWidget);
    expect(find.text('Shakespeare and Company'), findsOneWidget);
    expect(find.text('咖啡'), findsOneWidget);
    expect(find.text('书店'), findsOneWidget);
    expect(find.textContaining('咖啡香'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        const SettlementRoamEncounterList(
          encounters: <RoamEncounter>[],
          lines: <String>[],
          tokens: DesignTokens.light,
        ),
      ),
    );
    expect(find.text('这次没有特别记下什么，只是慢慢走了一段。'), findsOneWidget);
  });

  testWidgets('手账预览展示标题/开篇/路过/收尾与路线缩略图', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        SettlementRoamJournalPreview(
          draft: _draft(),
          tokens: DesignTokens.light,
        ),
      ),
    );
    expect(find.text('漫游手记'), findsOneWidget);
    expect(find.text('巴黎 · 漫无目的地走了一会儿'), findsOneWidget);
    expect(find.textContaining('没有目的地'), findsOneWidget);
    expect(find.textContaining('Café de Flore'), findsOneWidget);
    expect(find.textContaining('原来不赶路的时候'), findsOneWidget);
    expect(find.byType(RoamRouteThumbnail), findsOneWidget);
  });

  testWidgets('底部动作条四个按钮可点击', (WidgetTester tester) async {
    int replay = 0;
    int poster = 0;
    int journal = 0;
    int home = 0;
    await tester.pumpWidget(
      _wrap(
        SettlementRoamBottomActions(
          posterBusy: false,
          onReplay: () => replay += 1,
          onPoster: () async => poster += 1,
          onViewJournal: () => journal += 1,
          onBackHome: () => home += 1,
          tokens: DesignTokens.light,
        ),
      ),
    );
    await tester.tap(find.text('再漫游一次'));
    await tester.tap(find.text('生成分享卡'));
    await tester.tap(find.text('查看手账'));
    await tester.tap(find.text('返回首页'));
    await tester.pump();
    expect(replay, 1);
    expect(poster, 1);
    expect(journal, 1);
    expect(home, 1);
  });
}
