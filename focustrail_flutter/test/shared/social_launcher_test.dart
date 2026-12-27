import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/social_platform.dart';
import 'package:focustrail_flutter/shared/social/social_launcher.dart';

void main() {
  group('SocialLauncher', () {
    test('schemeThenWeb：App 可用时只唤起 App', () async {
      final List<Uri> launched = <Uri>[];
      final List<Uri> checked = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.android,
        canLaunch: (Uri uri) async {
          checked.add(uri);
          return true;
        },
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.xiaohongshu,
        '武功山 徒步',
      );

      expect(result, SocialLaunchResult.opened);
      expect(checked, hasLength(1));
      expect(checked.single.scheme, 'xhsdiscover');
      expect(launched, hasLength(1));
      expect(launched.single.scheme, 'xhsdiscover');
    });

    test('schemeThenWeb：App 不可用时降级 Web', () async {
      final List<Uri> launched = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.android,
        canLaunch: (Uri uri) async => false,
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.douyin,
        '武功山 徒步',
      );

      expect(result, SocialLaunchResult.opened);
      expect(launched, hasLength(1));
      expect(launched.single.scheme, 'https');
      expect(launched.single.host, 'www.douyin.com');
    });

    test('schemeThenWeb：App 唤起失败时降级 Web', () async {
      final List<Uri> launched = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.android,
        canLaunch: (Uri uri) async => true,
        launch: (Uri uri) async {
          launched.add(uri);
          return uri.scheme == 'https';
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.bilibili,
        '黄山 徒步',
      );

      expect(result, SocialLaunchResult.opened);
      expect(launched.map((Uri u) => u.scheme), <String>['bilibili', 'https']);
    });

    test('schemeThenWeb：canLaunch 抛异常时降级 Web', () async {
      final List<Uri> launched = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.android,
        canLaunch: (Uri uri) async => throw StateError('boom'),
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.tiktok,
        'Kyoto walk',
      );

      expect(result, SocialLaunchResult.opened);
      expect(launched.single.scheme, 'https');
    });

    test('universalLink：Instagram 直接打开 HTTPS 话题页', () async {
      final List<Uri> launched = <Uri>[];
      final List<Uri> checked = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.ios,
        canLaunch: (Uri uri) async {
          checked.add(uri);
          return true;
        },
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.instagram,
        'wugongshan',
      );

      expect(result, SocialLaunchResult.opened);
      expect(checked, isEmpty);
      expect(
        launched.single.toString(),
        'https://www.instagram.com/explore/tags/wugongshan/',
      );
    });

    test('Web 端跳过 App 深链，直接打开 Web', () async {
      final List<Uri> launched = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: true,
        canLaunch: (Uri uri) async => true,
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.xiaohongshu,
        '武功山 徒步',
      );

      expect(result, SocialLaunchResult.opened);
      expect(launched.single.scheme, 'https');
      expect(launched.single.host, 'www.xiaohongshu.com');
    });

    test('全部路径失败时返回 failed', () async {
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.android,
        canLaunch: (Uri uri) async => false,
        launch: (Uri uri) async => false,
      );

      final SocialLaunchResult result = await launcher.open(
        SocialPlatform.youtube,
        'Yosemite',
      );

      expect(result, SocialLaunchResult.failed);
    });

    test('iOS TikTok 使用 tiktok:// scheme', () async {
      final List<Uri> launched = <Uri>[];
      final SocialLauncher launcher = SocialLauncher(
        isWeb: false,
        devicePlatform: SocialDevicePlatform.ios,
        canLaunch: (Uri uri) async => true,
        launch: (Uri uri) async {
          launched.add(uri);
          return true;
        },
      );

      await launcher.open(SocialPlatform.tiktok, 'Kyoto walk');

      expect(launched.single.scheme, 'tiktok');
    });
  });
}
