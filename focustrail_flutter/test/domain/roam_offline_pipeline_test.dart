import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_composer.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_copy.dart';
import 'package:focustrail_flutter/domain/services/roam_walk_generator.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/l10n/roam_journal_copy_l10n.dart';

import '../support/roam_fixtures.dart';

void main() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  final Map<String, RoamGraph> graphs = <String, RoamGraph>{
    for (final RoamPlace place in places)
      place.id: loadRoamGraphFromDisk(place),
  };
  final RoamJournalCopy copy = roamJournalCopy(
    lookupAppLocalizations(const Locale('zh')),
  );
  const RoamWalkGenerator generator = RoamWalkGenerator();
  const RoamJournalComposer composer = RoamJournalComposer();

  test('离线生成 5/30/90 分钟路线并合成手账（真实资产，无网络）', () {
    final Stopwatch total = Stopwatch()..start();
    for (final RoamPlace place in places) {
      final RoamGraph graph = graphs[place.id]!;
      for (final int minutes in <int>[5, 30, 90]) {
        final double targetM = minutes * 100 * 1.2;
        final Stopwatch stopwatch = Stopwatch()..start();
        final RoamRoute route = generator.generate(
          place: place,
          graph: graph,
          seed: 'offline-$minutes',
          targetM: targetM,
        );
        stopwatch.stop();
        expect(
          stopwatch.elapsedMilliseconds,
          lessThan(5000),
          reason: '${place.id} $minutes 分钟路线生成过慢',
        );
        expect(route.coordinates.length, greaterThanOrEqualTo(2));
        expect(route.distanceM, greaterThanOrEqualTo(targetM));
        expect(
          route.encounters,
          isNotEmpty,
          reason: '${place.id} $minutes 分钟路线应有路过',
        );

        final List<RoamEncounter> encounters = route.encounters
            .map(
              (RoamEncounterSeed seed) => RoamEncounter(
                poiId: seed.poiId,
                name: seed.name,
                category: seed.category,
                atM: seed.atM,
                atSeconds: seed.atM / 100 * 60,
                triggeredAt: DateTime.utc(2026, 12, 27, 2),
              ),
            )
            .toList(growable: false);
        final RoamSession session = RoamSession(
          id: 'offline-${place.id}-$minutes',
          routeId: route.id,
          placeId: place.id,
          seed: route.seed,
          graphVersion: route.graphVersion,
          algorithmVersion: route.algorithmVersion,
          startedAt: DateTime(2026, 12, 27, 9).toUtc().toIso8601String(),
          endedAt: DateTime(2026, 12, 27, 9, minutes).toUtc().toIso8601String(),
          distanceM: route.distanceM,
          effectiveSeconds: minutes * 60,
          durationMinutes: minutes,
          timerMode: 'countdown',
          encounters: encounters,
          routeSnapshotJson: jsonEncode(route.toJson()),
        );
        final RoamJournalDraft draft = composer.compose(
          place: place,
          session: session,
          copy: copy,
          placeName: place.name,
        );
        expect(draft.title, contains(place.name));
        expect(draft.opening, isNot(contains('{')));
        expect(draft.encounterLines, isNotEmpty);
        expect(draft.encounterLines.first, isNot(contains('{')));
        expect(draft.routeCoordinates.length, route.coordinates.length);
      }
    }
    total.stop();
    expect(total.elapsedMilliseconds, lessThan(30000));
  });
}
