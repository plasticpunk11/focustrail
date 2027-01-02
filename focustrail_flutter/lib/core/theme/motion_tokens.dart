import 'package:flutter/widgets.dart';

/// 动效 token：按「频率 → 目的 → 属性 → 曲线/时长」的顺序定值（`docs/design.md` §3.8）。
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

  /// 释放回弹（按钮 / 分段 / 开关）；可打断。
  static const Duration release = Duration(milliseconds: 220);

  /// Tab 切换：新页立即以不透明底层就位，旧页在上层淡出。
  ///
  /// 旧做法两页同时渐隐 / 渐显，中途只合成约 50% 不透明度（会闪画布底色）；
  /// 只让旧页在已不透明的新页上淡出，合成恒为 1。
  static const Duration tabOut = Duration(milliseconds: 180);

  /// Tab 内容交叉淡入 + 8dp 上移。
  static const Duration tabContent = Duration(milliseconds: 180);

  /// Tab 内容入场位移（逻辑像素）：自 +8dp 上移到 0。
  static const double tabRise = 8;

  /// 底栏单胶囊滑动 / 槽位宽度。
  static const Duration capsule = Duration(milliseconds: 220);

  /// 底栏选中图标 pop（easeSpring，仅一次回弹）。
  static const Duration iconPop = Duration(milliseconds: 280);

  /// 分段控件的选中底色（B3 v5：120 → 160）。
  static const Duration segment = Duration(milliseconds: 160);

  /// 开关滑块（120 → 180）。
  static const Duration toggle = Duration(milliseconds: 180);

  /// 步进数值上滚淡入 / 数值变更。
  static const Duration valueRoll = Duration(milliseconds: 180);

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

  /// 详情页推入 / 返回（iOS / Android 统一基调）。
  static const Duration pagePush = Duration(milliseconds: 320);
  static const Duration pagePop = Duration(milliseconds: 260);

  /// 叙事：引导落位 / 卡片落位（仅引导 / 旅记叙事）。
  static const Duration settle = Duration(milliseconds: 460);

  /// 叙事：照片从模糊到清晰。
  static const Duration develop = Duration(milliseconds: 1200);

  /// 叙事：轨迹线 / 刻度 / 数字生长。
  static const Duration grow = Duration(milliseconds: 1600);

  /// 叙事：可领取贴纸呼吸 / 旅者点（循环，离屏暂停）。
  static const Duration breathe = Duration(milliseconds: 2400);

  /// 叙事：可领取星芒 / 贴纸呼吸。
  static const Duration stickerSparkle = Duration(milliseconds: 800);
  static const Duration stickerBreathe = Duration(milliseconds: 2400);

  /// 叙事：印章 / 完成盖章（仅一次）。
  static const Duration stamp = Duration(milliseconds: 420);

  /// 叙事：明信片翻面。
  static const Duration flip = Duration(milliseconds: 500);

  /// 地图相机移动 / fitBounds 聚焦。
  static const Duration mapCamera = Duration(milliseconds: 550);
  static const Duration mapFocus = Duration(milliseconds: 750);

  /// 线性淡入淡出（减弱动效 / 透明度变化）。
  static const Curve linear = Curves.linear;

  /// 强 ease-out：位移、形变（胶囊、模态、页内滑动）。
  static const Curve easeOutStrong = Cubic(0.23, 1, 0.32, 1);

  /// 强 ease-in-out：屏幕上的几何展开。
  static const Curve easeInOutStrong = Cubic(0.77, 0, 0.175, 1);

  /// iOS 抽屉 / 模态曲线。
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0, 1);

  /// 层级下钻（Cupertino 实测曲线；只压时长，不换性格）。
  static const Curve easePage = Curves.fastEaseInToSlowEaseOut;

  /// 按压缩放：快而稳，不拖泥带水。
  static const Curve easePress = Cubic(0.3, 0, 0.2, 1);

  /// 释放回弹 / 开关 / 图标 pop（过冲 ≤1.32，仅一次回弹）。
  static const Curve easeSpring = Cubic(0.34, 1.32, 0.64, 1);

  /// 引导落位（仅叙事）。
  static const Curve easeSettle = Cubic(0.22, 0.9, 0.28, 1);

  /// 盖章 / 贴纸弹跳（仅叙事；过冲 ≤1.2）。
  static const Curve easeStamp = Cubic(0.2, 1.2, 0.4, 1);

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

  /// 当前是否开启「减弱动效」。
  static bool reducedMotionOf(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// 按 `disableAnimations` 选择时长：减弱动效时退化为淡入 / 终态。
  static Duration adaptive(
    BuildContext context,
    Duration normal, {
    Duration? reduced,
  }) {
    if (!reducedMotionOf(context)) return normal;
    return reduced ?? reducedFade;
  }
}
