import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_layout_engine.dart';

import '../helpers/journal_generation_test_copy.dart';

/// T2 对拍：wandernote TS 排版引擎（Math.random 被 mulberry32 同种子替换）
/// 与 Dart 移植版逐字段一致。元素 id 因 JS toString(36) 不可复刻，按约定剔除。
void main() {
  final Map<String, dynamic> fixture =
      jsonDecode(
            File(
              'test/domain/fixtures/journal_layout_golden.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  List<TripData> getTrips() => (fixture['trips'] as List<Object?>)
      .map(
        (Object? e) => TripData.fromJson(
          (e as Map<Object?, Object?>).cast<String, dynamic>(),
        ),
      )
      .toList(growable: false);

  Map<String, dynamic> withoutId(Map<String, dynamic> json) {
    final Map<String, dynamic> copy = Map<String, dynamic>.from(json);
    copy.remove('id');
    return copy;
  }

  List<Map<String, dynamic>> rawList(Object? raw) => (raw as List<Object?>)
      .map((Object? e) => (e as Map<Object?, Object?>).cast<String, dynamic>())
      .toList();

  /// fixture 中的元素已剔除随机 id，反序列化时补占位 id。
  Map<String, dynamic> withId(Map<String, dynamic> json) =>
      Map<String, dynamic>.from(json)..putIfAbsent('id', () => 'fixture');

  void expectSameJson(Object? actual, Object? expected, String label) {
    // equals matcher 自带路径化 diff（298 vs 298.0 经 num == 相等）。
    expect(actual, equals(expected), reason: '黄金参照不一致: $label');
  }

  group('journal layout engine 黄金对拍', () {
    test('整页版式 90 组合逐字段一致 + JSON 往返稳定', () {
      final List<TripData> trips = getTrips();
      expect(trips.length, 3, reason: '黄金参照应含 3 条源 trip');

      for (final Map<String, dynamic> c in rawList(fixture['layout'])) {
        final String label =
            '${c['tripId']} × ${c['templateId']} × v${c['variant']}';
        final TripData trip = trips.firstWhere(
          (TripData t) => t.id == c['tripId'],
        );
        final math.Random rng = Mulberry32(c['seed'] as int);
        final List<JournalElement> elements = generateJournalLayoutElements(
          trip,
          JournalTemplateId.fromWire(c['templateId'] as String),
          randomizeVariation: false,
          styleVariant: c['variant'] as int,
          rng: rng,
          copy: journalTestCopy,
        );
        expectSameJson(
          elements.map((JournalElement e) => withoutId(e.toJson())).toList(),
          c['elements'],
          label,
        );

        // JSON 往返：fromJson(toJson) 与原元素深度相等（含 id）。
        for (final JournalElement e in elements) {
          final JournalElement roundTrip = JournalElement.fromJson(e.toJson());
          expect(roundTrip == e, isTrue, reason: 'JSON 往返失真: $label');
        }
      }
    });

    test('变体主题查表一致', () {
      for (final Map<String, dynamic> t in rawList(fixture['themes'])) {
        final JournalVariantTheme theme = getJournalTemplateVariantTheme(
          JournalTemplateId.fromWire(t['templateId'] as String),
          t['variant'] as int,
        );
        expect(
          theme.paperStyle.wire,
          t['paperStyle'],
          reason: '${t['templateId']} v${t['variant']}',
        );
        expect(
          theme.fontStyle.wire,
          t['fontStyle'],
          reason: '${t['templateId']} v${t['variant']}',
        );
        // 展示名已改为 ARB key，由 UI 层翻译；算法只校验纸张/字体契约。
        expect(
          theme.label,
          startsWith('journalVar'),
          reason: '${t['templateId']} v${t['variant']}',
        );
      }
    });

    test('内容抽取 28 组一致（含 fallback header）', () {
      final List<TripData> trips = getTrips();
      for (final Map<String, dynamic> c in rawList(fixture['bags'])) {
        final int inputLen = (c['input'] as List<Object?>).length;
        final String label = 'bag($inputLen elements)';
        final TripData fallback = trips.first;
        final math.Random rng = Mulberry32((c['seed'] as int?) ?? 0);
        final JournalExtractedContentBag bag =
            extractJournalContentFromElements(
              // fixture 的 input 已剔除随机 id，反序列化补占位 id（不影响按类型提取）。
              rawList(c['input'])
                  .map(
                    (Map<String, dynamic> m) =>
                        Map<String, dynamic>.from(m)
                          ..putIfAbsent('id', () => 'fixture'),
                  )
                  .map(JournalElement.fromJson)
                  .toList(),
              fallback,
              rng: rng,
            );
        final Map<String, dynamic> expected =
            (c['bag'] as Map<Object?, Object?>).cast<String, dynamic>();
        expectSameJson(
          <String, dynamic>{
            'header': withoutId(bag.header.toJson()),
            'map': bag.map == null ? null : withoutId(bag.map!.toJson()),
            'photos': bag.photos
                .map((JournalPhotoElement e) => withoutId(e.toJson()))
                .toList(),
            'textBlocks': bag.textBlocks
                .map((JournalElement e) => withoutId(e.toJson()))
                .toList(),
            'tickets': bag.tickets
                .map((JournalTicketElement e) => withoutId(e.toJson()))
                .toList(),
            'stamps': bag.stamps
                .map((JournalStampElement e) => withoutId(e.toJson()))
                .toList(),
            'doodles': bag.doodles
                .map((JournalDoodleElement e) => withoutId(e.toJson()))
                .toList(),
          },
          expected,
          label,
        );
      }
    });

    test('多元混排 composeAdaptiveLayout 18 组一致（含对拍盲区锁定）', () {
      // bag 输入直接从 fixture 构造（脚本侧含 0 图/空 textBlocks/meta='' 等 variant）。
      JournalExtractedContentBag bagFromFixture(Map<String, dynamic> bagJson) {
        return JournalExtractedContentBag(
          header:
              JournalElement.fromJson(
                    withId(
                      (bagJson['header'] as Map<Object?, Object?>)
                          .cast<String, dynamic>(),
                    ),
                  )
                  as JournalHeaderElement,
          map: bagJson['map'] == null
              ? null
              : JournalElement.fromJson(
                      withId(
                        (bagJson['map'] as Map<Object?, Object?>)
                            .cast<String, dynamic>(),
                      ),
                    )
                    as JournalMapElement,
          photos: rawList(bagJson['photos'])
              .map(
                (m) =>
                    JournalElement.fromJson(withId(m)) as JournalPhotoElement,
              )
              .toList(),
          textBlocks: rawList(
            bagJson['textBlocks'],
          ).map(JournalElement.fromJson).toList(),
          tickets: rawList(bagJson['tickets'])
              .map(
                (m) =>
                    JournalElement.fromJson(withId(m)) as JournalTicketElement,
              )
              .toList(),
          stamps: rawList(bagJson['stamps'])
              .map(
                (m) =>
                    JournalElement.fromJson(withId(m)) as JournalStampElement,
              )
              .toList(),
          doodles: rawList(bagJson['doodles'])
              .map(
                (m) =>
                    JournalElement.fromJson(withId(m)) as JournalDoodleElement,
              )
              .toList(),
        );
      }

      for (final Map<String, dynamic> c in rawList(fixture['compose'])) {
        final String label = 'compose ${c['note']}';
        final JournalExtractedContentBag bag = bagFromFixture(
          (c['bag'] as Map<Object?, Object?>).cast<String, dynamic>(),
        );
        final math.Random rng = Mulberry32(c['seed'] as int);
        final List<JournalElement> composed = composeAdaptiveJournalLayout(
          bag,
          JournalTemplateId.fromWire(c['tpl'] as String),
          randomizeVariation: true,
          rng: rng,
        );
        expectSameJson(
          composed.map((JournalElement e) => withoutId(e.toJson())).toList(),
          c['elements'],
          label,
        );
      }
    });

    test('整页版式 randomizeVariation=true 90 组合一致', () {
      final List<TripData> trips = getTrips();
      for (final Map<String, dynamic> c in rawList(fixture['layoutRandom'])) {
        final String label =
            'random ${c['tripId']} × ${c['templateId']} × v${c['variant']}';
        final TripData trip = trips.firstWhere(
          (TripData t) => t.id == c['tripId'],
        );
        final math.Random rng = Mulberry32(c['seed'] as int);
        final List<JournalElement> elements = generateJournalLayoutElements(
          trip,
          JournalTemplateId.fromWire(c['templateId'] as String),
          randomizeVariation: true,
          styleVariant: c['variant'] as int,
          rng: rng,
          copy: journalTestCopy,
        );
        expectSameJson(
          elements.map((JournalElement e) => withoutId(e.toJson())).toList(),
          c['elements'],
          label,
        );
      }
    });

    test('反相似洗牌 18 组一致', () {
      for (final Map<String, dynamic> c in rawList(fixture['shuffles'])) {
        final math.Random rng = Mulberry32(c['seed'] as int);
        final JournalHighContrastPick pick = pickHighContrastJournalTemplate(
          JournalTemplateId.fromWire(c['current'] as String),
          recentHistory: (c['recent'] as List<Object?>)
              .map((Object? e) => JournalTemplateId.fromWire(e as String))
              .toList(),
          rng: rng,
        );
        final Map<String, dynamic> expected =
            (c['pick'] as Map<Object?, Object?>).cast<String, dynamic>();
        expect(
          pick.template.id.wire,
          expected['template'],
          reason: 'shuffle ${c['current']}',
        );
        expect(
          pick.paperStyle.wire,
          expected['paperStyle'],
          reason: 'shuffle ${c['current']}',
        );
        expect(
          pick.fontStyle.wire,
          expected['fontStyle'],
          reason: 'shuffle ${c['current']}',
        );
        expect(
          pick.styleVariant,
          expected['styleVariant'],
          reason: 'shuffle ${c['current']}',
        );
      }
    });

    test('pickNextTemplate 9 组一致', () {
      for (final Map<String, dynamic> c in rawList(fixture['next'])) {
        final math.Random rng = Mulberry32(c['seed'] as int);
        final JournalTemplateId picked = pickNextJournalTemplate(
          JournalTemplateId.fromWire(c['current'] as String),
          rng: rng,
        );
        expect(picked.wire, c['pick'], reason: 'next ${c['current']}');
      }
    });

    test('随机纸张/字体连抽一致', () {
      for (final Map<String, dynamic> p in rawList(fixture['papers'])) {
        final math.Random rng = Mulberry32(p['seed'] as int);
        final List<JournalPaperStyle> values = List<JournalPaperStyle>.generate(
          12,
          (_) => pickRandomJournalPaper(rng: rng),
        );
        expect(
          values.map((JournalPaperStyle e) => e.wire).toList(),
          p['values'],
        );
      }
      for (final Map<String, dynamic> f in rawList(fixture['fonts'])) {
        final math.Random rng = Mulberry32(f['seed'] as int);
        final List<JournalFontStyle> values = List<JournalFontStyle>.generate(
          12,
          (_) => pickRandomJournalFont(rng: rng),
        );
        expect(
          values.map((JournalFontStyle e) => e.wire).toList(),
          f['values'],
        );
      }
    });

    test('蓝图与混排预设与源一致（防手抄漂移）', () {
      expect(kJournalLayoutTemplates.length, 9);
      expect(
        kJournalLayoutTemplates
            .map((JournalTemplateBlueprint t) => t.id.wire)
            .toList(),
        <String>[
          'route-guide',
          'field-atlas',
          'editorial-spread',
          'minimal-gallery',
          'film-darkroom',
          'vintage-postcard',
          'polaroid-mosaic',
          'quad-scrapbook',
          'timeline-notes',
        ],
      );
      expect(
        kJournalDiverseMixPresets
            .map((JournalDiverseMixPreset p) => p.id)
            .toList(),
        <String>['mix-1p-3t', 'mix-2p-map', 'mix-3p-2t', 'mix-4p-1t'],
      );
      expect(
        normalizeJournalTemplateId(JournalTemplateId.postcardCutout),
        JournalTemplateId.vintagePostcard,
      );
    });
  });
}
