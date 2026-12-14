// T2c 样例验收：输出 3 条代表路线的 TripData 派生结果（有叙事段×2 + 兜底×1）。
// 运行：dart run tools/journal_trip_sample.dart
import 'dart:convert';
import 'dart:io';

import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/journal_trip_factory.dart';

import '../test/helpers/journal_generation_test_copy.dart';

const List<String> kSampleRouteIds = <String>[
  'wugongshan-classic',
  'camino-frances',
  'tre-cime',
];

void main() {
  final List<dynamic> routeList =
      jsonDecode(File('assets/data/routes.json').readAsStringSync())
          as List<dynamic>;
  final Map<String, dynamic> narrativesRaw =
      jsonDecode(File('assets/data/narrative_segments.json').readAsStringSync())
          as Map<String, dynamic>;
  final Map<String, dynamic> narratives =
      (narrativesRaw['narratives'] as Map<String, dynamic>)
          .cast<String, dynamic>();

  for (final String id in kSampleRouteIds) {
    final Map<String, dynamic> raw =
        (routeList.singleWhere(
                  (dynamic r) => (r as Map<Object?, Object?>)['id'] == id,
                )
                as Map<Object?, Object?>)
            .cast<String, dynamic>();
    final Route route = Route.fromJson(raw);
    final List<NarrativeSegment> segments =
        ((narratives[id] as List<dynamic>?) ?? <dynamic>[])
            .map(
              (dynamic e) => NarrativeSegment.fromJson(
                (e as Map<Object?, Object?>).cast<String, dynamic>(),
              ),
            )
            .toList();

    final TripData trip = buildJournalTripData(
      route,
      segments: segments,
      history: JournalTripHistory(
        sessionCount: 2,
        lastSessionEndedAt: DateTime(2026, 12, 10),
      ),
      copy: journalTestCopy,
    );

    stdout.writeln('════════════════════════════════════════════');
    stdout.writeln('路线: $id（叙事段 ${segments.length} 段，模拟已走 2 次）');
    final Map<String, dynamic> json = trip.toJson();
    for (final String key in <String>[
      'title',
      'location',
      'regionTag',
      'coordinates',
      'weatherNote',
      'dayNumber',
      'dateLabel',
      'stampMain',
      'stampSub',
      'routeDistance',
      'highlightsTitle',
      'highlights',
      'editorialHeading',
      'editorialProse',
      'minimalCaption',
      'stickyQuote',
      'tornNote',
      'ticketTitle',
      'ticketNo',
    ]) {
      stdout.writeln('$key: ${jsonEncode(json[key])}');
    }
    stdout.writeln('schedule:');
    for (final Map<String, dynamic> item
        in (json['schedule'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      stdout.writeln('  ${item['time']} | ${item['title']} | ${item['sub']}');
    }
    stdout.writeln('photos:');
    for (final Map<String, dynamic> p
        in (json['photos'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      stdout.writeln('  [${p['aspect']}] ${p['src']} | ${p['caption']}');
    }
    stdout.writeln('routeStops:');
    for (final Map<String, dynamic> s
        in (json['routeStops'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      stdout.writeln(
        '  #${s['num']} ${s['name']} @(${s['x']},${s['y']}) ${s['labelSide']}',
      );
    }
  }
}
