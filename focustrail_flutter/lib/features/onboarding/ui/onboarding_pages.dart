import 'dart:ui' show ColorFilter, PathMetric;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'onboarding_theme.dart';
import 'onboarding_timeline.dart';
import 'widgets/onboarding_copy.dart';
import 'widgets/photo_print.dart';
import 'widgets/stamp_mark.dart';
import 'widgets/trail_line.dart';

part 'pages/cover_page.dart';
part 'pages/route_page.dart';
part 'pages/convert_page.dart';
part 'pages/grace_page.dart';
part 'pages/collect_page.dart';
part 'pages/privacy_page.dart';
part 'pages/begin_page.dart';

/// 引导页数量（封面 + 5 个卖点 + 开始）。
const int onbPageCount = 7;

/// 引导页用到的本地素材：进入引导时统一预载，避免翻到照片页才闪。
const List<String> onbImages = <String>[
  'assets/images/route_cover_mist-trail.jpg',
  'assets/images/route_cover_fuji-yoshida.jpg',
  'assets/images/route_cover_tour-du-mont-blanc.jpg',
  'assets/images/photo_ridge_sunrise_1795263782120.jpg',
  'assets/images/photo_canyon_stream_1795263782009.jpg',
];

/// 第 [index] 屏。
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.notifyRequested,
    required this.onRequestNotify,
  });

  final int index;
  final bool notifyRequested;
  final Future<void> Function() onRequestNotify;

  @override
  Widget build(BuildContext context) {
    return switch (index) {
      0 => const _CoverPage(),
      1 => const _RoutePage(),
      2 => const _ConvertPage(),
      3 => const _GracePage(),
      4 => const _CollectPage(),
      5 => const _PrivacyPage(),
      _ => _BeginPage(
        notifyRequested: notifyRequested,
        onRequestNotify: onRequestNotify,
      ),
    };
  }
}
