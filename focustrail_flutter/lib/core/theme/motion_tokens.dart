import 'package:flutter/animation.dart';

/// 动效 token：按「频率 → 目的 → 属性 → 曲线/时长」的顺序定值。
///
/// 背景：Tab 切换是一天数十次的交互，按频率门禁只允许「近不可察」的过渡；
/// 目的是状态指示与防止跳变，不是表演。因此：
/// - 同级切换压在 180ms，页内换内容 160ms；
/// - 只动 opacity / transform，几何变化集中在一个元素（底栏胶囊）；
/// - 位移用强 ease-out，透明度用线性：强曲线会把 180ms 淡入压成 30ms 硬切。
///
/// 不引入动画库：Flutter 内置的 [AnimationController] + [Curves] 足够，
/// 且 implicit / 显式动画都能从当前值重定向，天然支持打断。
abstract final class MotionTokens {
  const MotionTokens._();

  /// 按压反馈：要有回音，但不能拖。
  static const Duration press = Duration(milliseconds: 100);

  /// Tab 切换：新页立即以不透明底层就位，旧页在上层淡出。
  ///
  /// 旧做法两页同时渐隐 / 渐显，中途只合成约 50% 不透明度（会闪画布底色）；
  /// 只让旧页在已不透明的新页上淡出，合成恒为 1。
  static const Duration tabOut = Duration(milliseconds: 180);

  /// 底栏胶囊 / 槽位宽度。
  static const Duration capsule = Duration(milliseconds: 180);

  /// 分段控件的选中底色（joined toggle：逐段切换，不做滑动胶囊）。
  static const Duration segment = Duration(milliseconds: 120);

  /// 页内旧内容退场。
  static const Duration viewOut = Duration(milliseconds: 100);

  /// 页内新内容入场。
  static const Duration viewIn = Duration(milliseconds: 160);

  /// 分段切换 / 就地替换的位移（逻辑像素）。
  static const double viewShift = 12;

  /// 方向化同容器切换：旧内容反向退场位移。
  static const double viewShiftOut = 4;

  /// 探索搜索面板入场（顶部 −8dp + 淡入）。
  static const Duration searchPanelIn = Duration(milliseconds: 180);

  /// Toast 进入。
  static const Duration toastIn = Duration(milliseconds: 180);

  /// 轻覆盖（确认框 / Toast）退场。
  static const Duration lightOut = Duration(milliseconds: 120);

  /// 整块底栏让位（拖动地图 / 展开搜索 / 全屏课表）。
  static const Duration chrome = Duration(milliseconds: 200);

  /// 选中项文字透明度：比几何慢半拍，避免文字在裁剪边缘闪一下。
  static const Duration label = Duration(milliseconds: 180);

  /// 创作台纵向模态。
  static const Duration modalIn = Duration(milliseconds: 340);
  static const Duration modalOut = Duration(milliseconds: 260);

  /// 全屏课表就地展开 / 收起。
  static const Duration expandIn = Duration(milliseconds: 260);
  static const Duration expandOut = Duration(milliseconds: 220);

  /// Sheet 升起 / 关闭。
  static const Duration sheetIn = Duration(milliseconds: 320);
  static const Duration sheetOut = Duration(milliseconds: 220);

  /// 遮罩淡入。
  static const Duration scrim = Duration(milliseconds: 200);

  /// 遮罩随面板退场淡出。
  static const Duration scrimOut = Duration(milliseconds: 180);

  /// 详情页推入 / 返回（iOS）。
  static const Duration pagePush = Duration(milliseconds: 320);
  static const Duration pagePop = Duration(milliseconds: 260);

  /// 强 ease-out：位移、形变（胶囊、模态、页内滑动）。
  static const Curve easeOutStrong = Cubic(0.23, 1, 0.32, 1);

  /// 强 ease-in-out：屏幕上的几何展开。
  static const Curve easeInOutStrong = Cubic(0.77, 0, 0.175, 1);

  /// iOS 抽屉 / 模态曲线。
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0, 1);

  /// 层级下钻（Cupertino 实测曲线；只压时长，不换性格）。
  static const Curve easePage = Curves.fastEaseInToSlowEaseOut;

  /// 下钻下层视差比例（P1）。
  static const double drillParallax = 0.30;

  /// Android FadeForwards 下钻（与 SDK 数值对齐，P1）。
  static const Duration fadeForwards = Duration(milliseconds: 450);
  static const double fadeForwardsShift = 0.25;

  /// 任务收束：结果层进场 320ms / 升 24dp，退场 180ms / 沉 16dp。
  static const Duration resultIn = Duration(milliseconds: 320);
  static const Duration resultOut = Duration(milliseconds: 180);
  static const double resultRise = 24;
  static const double resultFall = 16;

  /// 减弱动效：只去位移 / 视差 / 缩放，保留淡入淡出。
  static const Duration reducedFade = Duration(milliseconds: 120);
  static const Duration reducedFadeSlow = Duration(milliseconds: 150);
  static const Duration reducedFadeResult = Duration(milliseconds: 100);

  /// Onboarding 容器淡入淡出。
  static const Duration onboardingFade = Duration(milliseconds: 240);
}
