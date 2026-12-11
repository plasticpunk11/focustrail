import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/painting/party_poster_painter.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('结伴合影 PNG 为 720×960，满员 4 人可正常渲染', (WidgetTester tester) async {
    final TrailCatalog catalog = loadCatalogFromDisk();
    final Route route = catalog.routeById('wugongshan-classic')!;

    final List<PartyPosterMember> members = <PartyPosterMember>[
      const PartyPosterMember(
        nickname: '山行者',
        runMeters: 4200,
        isSelf: true,
        avatarId: 'dark',
        subtitle: '队长 · 全程在线',
      ),
      const PartyPosterMember(
        nickname: '阿岚',
        runMeters: 3600,
        isSelf: false,
        avatarId: 'mid',
        subtitle: '中途在路边歇了一会儿',
      ),
      const PartyPosterMember(
        nickname: '小野',
        runMeters: 3100,
        isSelf: false,
        avatarId: 'soft',
        subtitle: '一路专注',
      ),
      const PartyPosterMember(
        nickname: '阿澈',
        runMeters: 1500,
        isSelf: false,
        avatarId: 'plain',
        subtitle: '中途加入 · 从起点出发',
      ),
    ];

    final Uint8List? bytes = await tester.runAsync(
      () => renderPartyPosterPng(
        route: route,
        members: members,
        teamTotalMeters: 12400,
        partnerCount: 4,
        progressPct: 62.4,
        // 海报文案为绘制参数（painter 不持 l10n），测试直接传 zh 文案。
        heroLabel: '结伴合影 · PARTY TREK',
        metaText: '2026.12.03  ·  4 人同行  ·  12.4km',
        progressText: '队伍总里程 · 队伍进度 62.4%',
        walkedText: '今天，你们一起走了 12.4 km',
        failureText: '结伴合影生成失败',
        date: DateTime(2026, 12, 3),
      ),
    );
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(2000));

    final (int width, int height, int r, int g, int b) decoded = (await tester
        .runAsync(() async {
          final ui.Codec codec = await ui.instantiateImageCodec(bytes);
          final ui.FrameInfo frame = await codec.getNextFrame();
          final ByteData? data = await frame.image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final (int, int, int, int, int) result = (
            frame.image.width,
            frame.image.height,
            data!.getUint8(0),
            data.getUint8(1),
            data.getUint8(2),
          );
          frame.image.dispose();
          codec.dispose();
          return result;
        }))!;

    expect(decoded.$1, 720);
    expect(decoded.$2, 960);
    // 左上角为黑底 #0B0B0C。
    expect(decoded.$3, 11);
    expect(decoded.$4, 11);
    expect(decoded.$5, 12);
  });
}
