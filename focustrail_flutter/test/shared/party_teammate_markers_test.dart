import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/party.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';

void main() {
  test('buildTeammateMarkers 按【本场】里程定位，自己层级最高', () {
    final List<LatLngPoint> coords = <LatLngPoint>[
      const LatLngPoint(lat: 0, lng: 0, ele: 0),
      const LatLngPoint(lat: 0, lng: 0.01, ele: 0),
    ];
    final CumulativeTrack track = buildCumulativeTrack(coords, 1.0);
    final double end = track.cumMeters.last;

    final List<TrailMarkerSpec> specs = buildTeammateMarkers(
      track: track,
      teammates: <TrailTeammate>[
        const TrailTeammate(
          memberId: 'self',
          nickname: '我',
          avatarId: 'dark',
          runWalkedMeters: 0,
          status: TeammateStatus.focusing,
          isSelf: true,
        ),
        TrailTeammate(
          memberId: 'bot-1',
          nickname: '阿岚',
          avatarId: 'mid',
          runWalkedMeters: end,
          status: TeammateStatus.resting,
        ),
      ],
    );

    expect(specs, hasLength(2));
    final TrailMarkerSpec self = specs.firstWhere(
      (TrailMarkerSpec s) => s.id == 'teammate-self',
    );
    final TrailMarkerSpec mate = specs.firstWhere(
      (TrailMarkerSpec s) => s.id == 'teammate-bot-1',
    );

    expect(self.kind, TrailMarkerKind.teammate);
    expect(self.isSelf, isTrue);
    expect(self.avatarId, 'dark');
    // 本场 0 米 → 起点。
    expect(self.point.lng, closeTo(0, 1e-6));
    // 自己永远在最上层。
    expect(self.zIndex, greaterThan(mate.zIndex));
    // 队友在终点且状态为休息。
    expect(mate.statusKey, 'resting');
    expect(mate.point.lng, closeTo(0.01, 1e-6));
  });

  test('队友按本场里程从 0 起，不叠加历史进度', () {
    final List<LatLngPoint> coords = <LatLngPoint>[
      const LatLngPoint(lat: 0, lng: 0, ele: 0),
      const LatLngPoint(lat: 0, lng: 0.02, ele: 0),
    ];
    final CumulativeTrack track = buildCumulativeTrack(coords, 2.0);

    final List<TrailMarkerSpec> specs = buildTeammateMarkers(
      track: track,
      teammates: const <TrailTeammate>[
        TrailTeammate(
          memberId: 'bot',
          nickname: '小野',
          avatarId: 'soft',
          runWalkedMeters: 0,
          status: TeammateStatus.focusing,
        ),
      ],
    );

    // 本场 0 米 → 从起点开始（即便历史已走完全程）。
    expect(specs.single.point.lng, closeTo(0, 1e-6));
  });
}
