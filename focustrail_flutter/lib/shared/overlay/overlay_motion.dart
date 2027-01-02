import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/motion_tokens.dart';
import '../../domain/models/roam_session.dart';
import '../../domain/models/roam_session_spec.dart';
import 'overlay_controller.dart';

/// 覆盖层按「与下层的关系」归类的运动语法。
enum OverlayMotion {
  /// 层级下钻：路线详情 / 报告 / 商店 / 设置（自右推入）。
  drill,

  /// 底部面板：出发配置 / 结伴创建（自底升起）。
  panel,

  /// 沉浸任务：专注 / 等待厅 / 创作台（自底升起，更重）。
  task,

  /// 任务收束：结算 / 结伴结算（覆盖淡入 + 小位移）。
  result,

  /// 仅淡入淡出（Onboarding 容器等）。
  fade,
}

OverlayMotion overlayMotionOf(AppOverlay overlay) => switch (overlay) {
  RouteDetailOverlay() ||
  TrekReportOverlay() ||
  StoreOverlay() ||
  SettingsOverlay() ||
  DiaryDetailOverlay() ||
  PostcardDetailOverlay() ||
  AchievementDetailOverlay() => OverlayMotion.drill,
  DepartureConfigOverlay() ||
  RoamDepartureConfigOverlay() ||
  PartyCreateOverlay() => OverlayMotion.panel,
  FocusSessionOverlay() ||
  RoamSessionOverlay() ||
  PartyWaitingOverlay() => OverlayMotion.task,
  SettlementOverlay() ||
  PartySettleOverlay() ||
  RoamSettleOverlay() => OverlayMotion.result,
};

/// 稳定的业务匹配键（帧复用 / 复活只看它，不作为 widget key）。
String overlayFrameKey(AppOverlay overlay) => switch (overlay) {
  RouteDetailOverlay(:final String routeId) => 'detail-$routeId',
  DepartureConfigOverlay(:final String routeId) => 'departure-$routeId',
  RoamDepartureConfigOverlay(:final String placeId) =>
    'roam-departure-$placeId',
  RoamSessionOverlay(:final RoamSessionSpec spec) =>
    'roam-session-${spec.routeId}',
  PartyCreateOverlay(:final String routeId) => 'party-create-$routeId',
  FocusSessionOverlay(:final String routeId, :final restoredSnapshot) =>
    'focus-$routeId-${restoredSnapshot?.savedAtMs ?? 0}',
  PartyWaitingOverlay() => 'party-waiting',
  SettlementOverlay(:final result) => 'settlement-${result.session.id}',
  PartySettleOverlay(:final result) => 'party-settle-${result.session.id}',
  RoamSettleOverlay(:final RoamSession session) => 'roam-settle-${session.id}',
  TrekReportOverlay(:final String trekId) => 'report-$trekId',
  StoreOverlay() => 'store',
  SettingsOverlay() => 'settings',
  DiaryDetailOverlay(:final String diaryId) => 'diary-$diaryId',
  PostcardDetailOverlay(:final String postcardId) => 'postcard-$postcardId',
  AchievementDetailOverlay(:final String achievementId) =>
    'achievement-$achievementId',
};

/// 下钻是否采用 Android FadeForwards 语法。
///
/// 平台判定用 `defaultTargetPlatform`（根是 `ShadApp`，没有 Material
/// `PageTransitionsTheme`）；Flutter Web 预览固定用 Cupertino 语法作为
/// 录屏对拍基准，因此 Web 上不走 Android 分支。
bool get useFadeForwardsDrill =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// 横向位移方向：LTR 为 +1，RTL 镜像为 −1。
double drillDirectionSign(TextDirection direction) =>
    direction == TextDirection.rtl ? -1 : 1;

/// iOS 全屏覆盖层 / 详情页的左边缘右滑返回手势（`docs/design.md` §3.9.1）。
///
/// 仅 iOS 原生启用；Web 预览与 Android 交给系统返回键 / 预测性返回。
bool get enableEdgeSwipeBack =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// 下钻时下层（Tab 壳或栈内上一层）的位移 / 透明度样式。
///
/// - iOS / Cupertino：视差 `translateX −sign × 0.30 × progress`，不压暗。
/// - Android FadeForwards：`translateX −sign × 0.25 × eased`，并在前
///   25% 进度内淡出（`Interval(0, 0.25)`）。
@immutable
class DrillLowerStyle {
  const DrillLowerStyle({required this.translationFraction, this.opacity = 1});

  /// 相对自身宽度的水平位移比例（已带方向符号）。
  final double translationFraction;

  /// 下层不透明度（iOS 恒为 1）。
  final double opacity;

  factory DrillLowerStyle.at(
    double progress, {
    required bool fadeForwards,
    TextDirection direction = TextDirection.ltr,
  }) {
    final double p = progress.clamp(0.0, 1.0).toDouble();
    final double sign = drillDirectionSign(direction);
    if (fadeForwards) {
      final double eased = Curves.easeInOutCubicEmphasized.transform(p);
      final double fadeOut = const Interval(0, 0.25).transform(p);
      return DrillLowerStyle(
        translationFraction: -sign * MotionTokens.fadeForwardsShift * eased,
        opacity: (1 - fadeOut).clamp(0.0, 1.0).toDouble(),
      );
    }
    return DrillLowerStyle(
      translationFraction: -sign * MotionTokens.drillParallax * p,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DrillLowerStyle &&
      other.translationFraction == translationFraction &&
      other.opacity == opacity;

  @override
  int get hashCode => Object.hash(translationFraction, opacity);
}
