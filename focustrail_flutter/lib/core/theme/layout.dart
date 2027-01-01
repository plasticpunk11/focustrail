/// 布局常量与间距 / 圆角 / 阴影 / 描边 token（`docs/design.md` §3.4）。
///
/// Web 端用 `max-w-[430px]` 约束内容宽度；Flutter 侧同一数值散落在
/// 页面骨架、Sheet、详情抽屉等多处，集中到这里避免「改一次设计改 13 处」。
library;

import 'package:flutter/widgets.dart';

import 'design_tokens.dart';

/// 内容最大宽度（Web `max-w-[430px]`）。
const double kAppMaxWidth = 430;

/// 普通底部 Sheet 的最大高度比例。
const double kSheetHeightRatio = 0.9;

/// 编辑器类 Sheet（固定底栏 + 内部滚动）的高度比例。
///
/// 该值同时决定 `ShadSheet` 的 `maxHeight` 与内容 `SizedBox` 的高度，
/// 避免出现「约束 0.92、内容 0.8」这种永远不生效的死配置。
const double kSheetFrameHeightRatio = 0.8;

/// 间距尺度 `space.*`（§3.4.1）：禁止新增 6 / 10 / 14 / 18 / 22 等非尺度值。
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s7 = 32;

  /// 页面默认水平边距。
  static const double page = 16;

  /// 编辑 / 引导页水平边距。
  static const double pageWide = 20;
}

/// 圆角尺度 `radius.*`（§3.4.2）：由 25 档收敛为 5 档。
abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

/// 描边与焦点环宽度（§3.4.3）。
abstract final class AppBorders {
  static const double hairline = 1;
  static const double focus = 2;
  static const double focusOffset = 2;
}

/// 阴影 token `shadow.*`（§3.4.3）；暗色只保留微弱层次，不使用彩色阴影。
abstract final class AppShadows {
  static const List<BoxShadow> _lightSm = <BoxShadow>[
    BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> _darkSm = <BoxShadow>[
    BoxShadow(color: Color(0x3D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> _lightMd = <BoxShadow>[
    BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> _darkMd = <BoxShadow>[
    BoxShadow(color: Color(0x5C000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> _lightGlass = <BoxShadow>[
    BoxShadow(color: Color(0x14000000), blurRadius: 34, offset: Offset(0, 12)),
  ];
  static const List<BoxShadow> _darkGlass = <BoxShadow>[
    BoxShadow(color: Color(0x6B000000), blurRadius: 34, offset: Offset(0, 12)),
  ];

  static List<BoxShadow> sm(DesignTokens tokens) =>
      tokens.isDark ? _darkSm : _lightSm;
  static List<BoxShadow> md(DesignTokens tokens) =>
      tokens.isDark ? _darkMd : _lightMd;
  static List<BoxShadow> glass(DesignTokens tokens) =>
      tokens.isDark ? _darkGlass : _lightGlass;
}
