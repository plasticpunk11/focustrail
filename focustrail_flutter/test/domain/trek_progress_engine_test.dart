import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';

import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/trek_progress_engine.dart';

import '../helpers/catalog_fixture.dart';

Trek trek({
  required String id,
  required String routeId,
  required TrekStatus status,
  double walked = 0,
  String? finishedAt,
}) => Trek(
  id: id,
  routeId: routeId,
  status: status,
  walkedMeters: walked,
  focusSecondsTotal: 0,
  distractionCount: 0,
  abandonCount: 0,
  startedAt: '2026-11-01T09:00:00.000Z',
  updatedAt: finishedAt ?? '2026-11-02T09:00:00.000Z',
  finishedAt: finishedAt,
  hitMilestoneIndices: const <int>[0],
);

void main() {
  const TrekProgressEngine engine = TrekProgressEngine();
  final TrailCatalog catalog = loadCatalogFromDisk();
  final DateTime now = DateTime(2026, 11, 21, 10);

  group('TrekProgressEngine 选择 / 搁置上限', () {
    final Trek active = trek(
      id: 'active-wugong',
      routeId: 'wugongshan-classic',
      status: TrekStatus.active,
    );
    final List<Trek> threePaused = <Trek>[
      active,
      trek(id: 'p1', routeId: 'fuji-yoshida', status: TrekStatus.paused),
      trek(id: 'p2', routeId: 'camino-sarria', status: TrekStatus.paused),
      trek(id: 'p3', routeId: 'kailash-kora', status: TrekStatus.paused),
    ];

    test('免费版 3 条搁置后拒绝新路线并标记上限（IAP 开启）', () {
      final TrekSelectionResult result = engine.selectOrResumeRoute(
        treks: threePaused,
        routeId: 'xiangshan-loop',
        isPro: false,
        now: now,
        iapEnabled: true,
      );
      expect(result.ok, isFalse);
      expect(result.pausedLimitReached, isTrue);
      expect(result.treks, same(threePaused));
    });

    test('默认免费策略：无 3 条搁置上限', () {
      final TrekSelectionResult result = engine.selectOrResumeRoute(
        treks: threePaused,
        routeId: 'xiangshan-loop',
        isPro: false,
        now: now,
      );
      expect(result.ok, isTrue);
      expect(result.pausedLimitReached, isFalse);
      expect(
        result.treks
            .firstWhere((Trek t) => t.routeId == 'xiangshan-loop')
            .status,
        TrekStatus.active,
      );
    });

    test('Pro 可无限搁置', () {
      final TrekSelectionResult result = engine.selectOrResumeRoute(
        treks: threePaused,
        routeId: 'xiangshan-loop',
        isPro: true,
        now: now,
      );
      expect(result.ok, isTrue);
      expect(
        result.treks.where((Trek t) => t.status == TrekStatus.active),
        hasLength(1),
      );
      expect(
        result.treks.firstWhere((Trek t) => t.routeId == 'xiangshan-loop').id,
        'trek-${now.millisecondsSinceEpoch}',
      );
    });

    test('目标已有 paused 记录时直接恢复（不受上限影响）', () {
      final TrekSelectionResult result = engine.selectOrResumeRoute(
        treks: threePaused,
        routeId: 'fuji-yoshida',
        isPro: false,
        now: now,
      );
      expect(result.ok, isTrue);
      final Trek fuji = result.treks.firstWhere(
        (Trek t) => t.routeId == 'fuji-yoshida',
      );
      expect(fuji.status, TrekStatus.active);
      final Trek wugong = result.treks.firstWhere(
        (Trek t) => t.routeId == 'wugongshan-classic',
      );
      expect(wugong.status, TrekStatus.paused);
    });

    test('新路线创建 hit=[0] 的 0 里程 trek', () {
      final TrekSelectionResult result = engine.selectOrResumeRoute(
        treks: <Trek>[active],
        routeId: 'everest-ebc',
        isPro: true,
        now: now,
      );
      final Trek created = result.treks.first;
      expect(created.routeId, 'everest-ebc');
      expect(created.status, TrekStatus.active);
      expect(created.walkedMeters, 0);
      expect(created.hitMilestoneIndices, <int>[0]);
    });

    test('重走已完成路线：原 active 置 paused，新建 0 里程', () {
      final List<Trek> updated = engine.restartCompletedRoute(
        treks: <Trek>[active],
        routeId: 'xiangshan-loop',
        now: now,
      );
      expect(updated.first.routeId, 'xiangshan-loop');
      expect(updated.first.status, TrekStatus.active);
      expect(updated.first.walkedMeters, 0);
      expect(
        updated.where((Trek t) => t.id == 'active-wugong').single.status,
        TrekStatus.paused,
      );
    });
  });

  group('TrekProgressEngine 命中 / 聚合', () {
    final Route route = catalog.requireRoute('wugongshan-classic');

    test('newlyHitMilestoneIndices 阈值含 -1 容差', () {
      expect(
        engine.newlyHitMilestoneIndices(
          route: route,
          prevHitIndices: const <int>{0},
          newWalkedMeters: route.milestones[1].km * 1000 - 1,
        ),
        <int>[1],
      );
      expect(
        engine.newlyHitMilestoneIndices(
          route: route,
          prevHitIndices: const <int>{0, 1},
          newWalkedMeters: route.milestones[2].km * 1000 - 2,
        ),
        isEmpty,
      );
      expect(
        engine.newlyHitMilestoneIndices(
          route: route,
          prevHitIndices: const <int>{0, 1},
          newWalkedMeters: route.milestones[2].km * 1000 - 1,
        ),
        <int>[2],
      );
    });

    test('聚合：总里程/总专注/完成排序', () {
      final List<Trek> treks = <Trek>[
        trek(
          id: 'a',
          routeId: 'wugongshan-classic',
          status: TrekStatus.finished,
          finishedAt: '2026-11-01T10:00:00.000Z',
        ),
        trek(
          id: 'b',
          routeId: 'xiangshan-loop',
          status: TrekStatus.finished,
          finishedAt: '2026-11-10T10:00:00.000Z',
        ),
        trek(
          id: 'c',
          routeId: 'fuji-yoshida',
          status: TrekStatus.active,
          walked: 100,
        ),
      ];
      expect(engine.totalWalkedMeters(treks), 100);
      expect(engine.completedTreks(treks).map((Trek t) => t.id), <String>[
        'b',
        'a',
      ]);
      expect(engine.pausedTreks(treks), isEmpty);
    });

    test('解锁判定（IAP 开启）：free / Pro / 已购', () {
      expect(
        engine.isRouteUnlocked(
          priceType: RoutePriceType.free,
          isPro: false,
          unlockedRouteIds: const <String>{},
          routeId: 'wugongshan-classic',
          iapEnabled: true,
        ),
        isTrue,
      );
      expect(
        engine.isRouteUnlocked(
          priceType: RoutePriceType.iap,
          isPro: false,
          unlockedRouteIds: <String>{'yubeng-trek'},
          routeId: 'yubeng-trek',
          iapEnabled: true,
        ),
        isTrue,
      );
      expect(
        engine.isRouteUnlocked(
          priceType: RoutePriceType.pro,
          isPro: true,
          unlockedRouteIds: const <String>{},
          routeId: 'everest-ebc',
          iapEnabled: true,
        ),
        isTrue,
      );
    });

    test('解锁判定（默认免费策略）：未购买也全部解锁', () {
      expect(
        engine.isRouteUnlocked(
          priceType: RoutePriceType.iap,
          isPro: false,
          unlockedRouteIds: const <String>{},
          routeId: 'yubeng-trek',
        ),
        isTrue,
      );
      expect(
        engine.isRouteUnlocked(
          priceType: RoutePriceType.pro,
          isPro: false,
          unlockedRouteIds: const <String>{},
          routeId: 'everest-ebc',
        ),
        isTrue,
      );
    });
  });
}
