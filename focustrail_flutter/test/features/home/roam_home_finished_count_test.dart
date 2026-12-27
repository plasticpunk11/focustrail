import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/features/home/ui/widgets/home_achievements_row.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

Trek _trek({required String id, required String routeId}) => Trek(
  id: id,
  routeId: routeId,
  status: TrekStatus.finished,
  walkedMeters: 1200,
  focusSecondsTotal: 900,
  distractionCount: 0,
  abandonCount: 0,
  startedAt: '2026-12-27T02:00:00.000Z',
  updatedAt: '2026-12-27T02:15:00.000Z',
  finishedAt: '2026-12-27T02:15:00.000Z',
  hitMilestoneIndices: const <int>[],
);

void main() {
  setUpAll(configureTestSqlite);

  testWidgets('首页完成路线数过滤 roam:，总里程仍计入漫游', (WidgetTester tester) async {
    await pumpSeededApp(
      tester,
      overrides: <Override>[
        treksProvider.overrideWith(
          (Ref ref) => Stream<List<Trek>>.value(<Trek>[
            _trek(id: 'trek-official', routeId: 'wugongshan-classic'),
            _trek(id: 'trek-roam', routeId: 'roam:test:seed-a'),
          ]),
        ),
      ],
    );

    final HomeAchievementsRow row = tester.widget<HomeAchievementsRow>(
      find.byType(HomeAchievementsRow),
    );
    expect(row.finishedCount, 1);
    expect(row.totalWalkedKm, closeTo(2.4, 1e-6));
  });
}
