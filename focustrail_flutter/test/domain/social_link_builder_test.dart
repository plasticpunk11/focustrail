import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/social_keywords.dart';
import 'package:focustrail_flutter/domain/models/social_platform.dart';
import 'package:focustrail_flutter/domain/services/social_link_builder.dart';

import '../helpers/catalog_fixture.dart';
import '../support/roam_fixtures.dart';

SocialKeywordsCatalog _loadKeywords() {
  final Map<String, dynamic> raw =
      jsonDecode(File('assets/data/social_keywords.json').readAsStringSync())
          as Map<String, dynamic>;
  return SocialKeywordsCatalog.fromJson(raw);
}

void main() {
  final SocialKeywordsCatalog keywords = _loadKeywords();

  group('关键词资产覆盖', () {
    test('全部路线都有 zh/en/hashtag 关键词', () {
      final catalog = loadCatalogFromDisk();
      for (final route in catalog.routes) {
        final SocialKeywordSet? set = keywords.forRoute(route.id);
        expect(set, isNotNull, reason: '缺少路线关键词: ${route.id}');
        expect(set!.zh?.trim(), isNotEmpty, reason: '${route.id} 缺少 zh');
        expect(set.en?.trim(), isNotEmpty, reason: '${route.id} 缺少 en');
        expect(
          set.hashtag?.trim(),
          isNotEmpty,
          reason: '${route.id} 缺少 hashtag',
        );
      }
    });

    test('全部漫游地点都有 zh/en/hashtag 关键词', () {
      for (final RoamPlace place in loadRoamPlacesFromDisk()) {
        final SocialKeywordSet? set = keywords.forPlace(place.id);
        expect(set, isNotNull, reason: '缺少地点关键词: ${place.id}');
        expect(set!.zh?.trim(), isNotEmpty, reason: '${place.id} 缺少 zh');
        expect(set.en?.trim(), isNotEmpty, reason: '${place.id} 缺少 en');
        expect(
          set.hashtag?.trim(),
          isNotEmpty,
          reason: '${place.id} 缺少 hashtag',
        );
      }
    });

    test('日本路线与京都配置了 ja', () {
      expect(keywords.forRoute('kumano-nakahechi')?.ja, isNotEmpty);
      expect(keywords.forRoute('nakasendo')?.ja, isNotEmpty);
      expect(keywords.forRoute('fuji-yoshida')?.ja, isNotEmpty);
      expect(keywords.forPlace('kyoto')?.ja, isNotEmpty);
    });
  });

  group('平台排序', () {
    test('国内目标：国内平台在前', () {
      expect(
        SocialLinkBuilder.orderedPlatforms(domestic: true),
        <SocialPlatform>[
          SocialPlatform.xiaohongshu,
          SocialPlatform.douyin,
          SocialPlatform.bilibili,
          SocialPlatform.instagram,
          SocialPlatform.tiktok,
          SocialPlatform.youtube,
        ],
      );
    });

    test('海外目标：海外平台在前', () {
      expect(
        SocialLinkBuilder.orderedPlatforms(domestic: false),
        <SocialPlatform>[
          SocialPlatform.instagram,
          SocialPlatform.tiktok,
          SocialPlatform.youtube,
          SocialPlatform.xiaohongshu,
          SocialPlatform.douyin,
          SocialPlatform.bilibili,
        ],
      );
    });
  });

  group('关键词选择', () {
    final catalog = loadCatalogFromDisk();
    final SocialTarget cnRoute = SocialTarget.fromRoute(
      catalog.requireRoute('wugongshan-classic'),
      keywords: keywords.forRoute('wugongshan-classic'),
    );
    final SocialTarget jpRoute = SocialTarget.fromRoute(
      catalog.requireRoute('kumano-nakahechi'),
      keywords: keywords.forRoute('kumano-nakahechi'),
    );

    test('国内平台用中文关键词', () {
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.xiaohongshu, cnRoute),
        '武功山 徒步',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.douyin, cnRoute),
        '武功山 徒步',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.bilibili, cnRoute),
        '武功山 徒步',
      );
    });

    test('海外平台：非日本路线用英文关键词', () {
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.youtube, cnRoute),
        'Wugongshan hiking',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.tiktok, cnRoute),
        'Wugongshan hiking',
      );
    });

    test('海外平台：日本路线优先用日文关键词', () {
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.youtube, jpRoute),
        '熊野古道 中辺路',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.tiktok, jpRoute),
        '熊野古道 中辺路',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.xiaohongshu, jpRoute),
        '熊野古道 中边路',
      );
    });

    test('Instagram 使用话题标签', () {
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.instagram, cnRoute),
        'wugongshan',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.instagram, jpRoute),
        'kumanokodo',
      );
    });

    test('缺失关键词时回退名称', () {
      const SocialTarget cn = SocialTarget(
        kind: SocialTargetKind.route,
        id: 'cn',
        name: '测试路线',
        englishName: 'Test Route',
        countryCode: 'CN',
      );
      const SocialTarget overseas = SocialTarget(
        kind: SocialTargetKind.route,
        id: 'os',
        name: '测试路线',
        englishName: 'Test Route',
        countryCode: 'FR',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.xiaohongshu, cn),
        '测试路线',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.youtube, overseas),
        'Test Route',
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.instagram, overseas),
        'testroute',
      );
    });

    test('hashtag 清洗前导 # 与空白', () {
      const SocialTarget target = SocialTarget(
        kind: SocialTargetKind.place,
        id: 'x',
        name: '测试',
        englishName: 'Test Place',
        countryCode: 'FR',
        keywords: SocialKeywordSet(hashtag: ' #Test Place '),
      );
      expect(
        SocialLinkBuilder.resolveKeyword(SocialPlatform.instagram, target),
        'TestPlace',
      );
    });
  });

  group('URI 构造', () {
    test('小红书 App 深链带编码关键词', () {
      final Uri uri = SocialLinkBuilder.buildAppUri(
        SocialPlatform.xiaohongshu,
        '武功山 徒步',
      );
      expect(uri.scheme, 'xhsdiscover');
      expect(uri.host, 'search');
      expect(uri.path, '/result');
      expect(uri.queryParameters['keyword'], '武功山 徒步');
    });

    test('抖音 Web 兜底路径带编码关键词', () {
      final Uri uri = SocialLinkBuilder.buildWebUri(
        SocialPlatform.douyin,
        '武功山 徒步',
      );
      expect(uri.toString(), startsWith('https://www.douyin.com/search/'));
      expect(uri.pathSegments.last, '武功山 徒步');
    });

    test('TikTok iOS/Android 使用不同 scheme', () {
      final Uri android = SocialLinkBuilder.buildAppUri(
        SocialPlatform.tiktok,
        'Kyoto walk',
        device: SocialDevicePlatform.android,
      );
      final Uri ios = SocialLinkBuilder.buildAppUri(
        SocialPlatform.tiktok,
        'Kyoto walk',
        device: SocialDevicePlatform.ios,
      );
      expect(android.scheme, 'snssdk1233');
      expect(ios.scheme, 'tiktok');
      expect(android.queryParameters['keyword'], 'Kyoto walk');
      expect(ios.queryParameters['keyword'], 'Kyoto walk');
    });

    test('Instagram 话题 Universal Link', () {
      final Uri uri = SocialLinkBuilder.buildWebUri(
        SocialPlatform.instagram,
        'wugongshan',
      );
      expect(
        uri.toString(),
        'https://www.instagram.com/explore/tags/wugongshan/',
      );
    });

    test('YouTube 搜索 Universal Link', () {
      final Uri uri = SocialLinkBuilder.buildWebUri(
        SocialPlatform.youtube,
        'Kumano Kodo',
      );
      expect(uri.host, 'www.youtube.com');
      expect(uri.path, '/results');
      expect(uri.queryParameters['search_query'], 'Kumano Kodo');
    });
  });
}
