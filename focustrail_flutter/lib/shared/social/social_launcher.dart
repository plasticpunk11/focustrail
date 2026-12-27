import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/social_platform.dart';
import '../../domain/services/social_link_builder.dart';

enum SocialLaunchResult { opened, failed }

typedef SocialUrlLaunch = Future<bool> Function(Uri uri);
typedef SocialUrlCanLaunch = Future<bool> Function(Uri uri);

/// 社交平台外跳：按平台策略执行 App/Universal Link → Web 兜底。
class SocialLauncher {
  SocialLauncher({
    SocialUrlLaunch? launch,
    SocialUrlCanLaunch? canLaunch,
    bool? isWeb,
    SocialDevicePlatform? devicePlatform,
  }) : _launch = launch ?? _defaultLaunch,
       _canLaunch = canLaunch ?? _defaultCanLaunch,
       _isWeb = isWeb ?? kIsWeb,
       _devicePlatform = devicePlatform ?? _defaultDevicePlatform();

  final SocialUrlLaunch _launch;
  final SocialUrlCanLaunch _canLaunch;
  final bool _isWeb;
  final SocialDevicePlatform _devicePlatform;

  static Future<bool> _defaultLaunch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  static Future<bool> _defaultCanLaunch(Uri uri) => canLaunchUrl(uri);

  static SocialDevicePlatform _defaultDevicePlatform() {
    if (kIsWeb) return SocialDevicePlatform.other;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => SocialDevicePlatform.ios,
      TargetPlatform.android => SocialDevicePlatform.android,
      _ => SocialDevicePlatform.other,
    };
  }

  Future<SocialLaunchResult> open(
    SocialPlatform platform,
    String keyword,
  ) async {
    if (_isWeb) {
      return await _tryLaunch(SocialLinkBuilder.buildWebUri(platform, keyword))
          ? SocialLaunchResult.opened
          : SocialLaunchResult.failed;
    }

    if (platform.launchStrategy == SocialLaunchStrategy.universalLink) {
      return await _tryLaunch(SocialLinkBuilder.buildWebUri(platform, keyword))
          ? SocialLaunchResult.opened
          : SocialLaunchResult.failed;
    }

    final Uri appUri = SocialLinkBuilder.buildAppUri(
      platform,
      keyword,
      device: _devicePlatform,
    );
    try {
      if (await _canLaunch(appUri) && await _tryLaunch(appUri)) {
        return SocialLaunchResult.opened;
      }
    } catch (_) {
      // 查询/唤起失败时继续走 Web 兜底。
    }

    return await _tryLaunch(SocialLinkBuilder.buildWebUri(platform, keyword))
        ? SocialLaunchResult.opened
        : SocialLaunchResult.failed;
  }

  Future<bool> _tryLaunch(Uri uri) async {
    try {
      return await _launch(uri);
    } catch (_) {
      return false;
    }
  }
}
