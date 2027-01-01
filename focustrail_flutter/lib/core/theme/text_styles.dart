import 'package:flutter/widgets.dart';

/// 打包进 assets 的字体族名（见 pubspec.yaml）。
///
/// B4 字体定稿：UI 拉丁 + 数字 / 计时统一使用 Allo（OFL 1.1，ROND=50 子集）；
/// `legacySans` 保留 Plus Jakarta Sans 作为一键回退（G2 前不删除）。
///
/// P5/D9：CJK 字体按语言子集化，同一段文案在 ja/zh_Hant/zh 下应命中不同字形。
/// 组装 `TextStyle` 时族名不变，靠 fallback **顺序**决定真正出字形的字体：
/// `ja` → JP 优先，`zh_Hant` → TC 优先，其余（含 en 与用户中文内容）→ SC 优先。
abstract final class AppFonts {
  static const String sans = 'Allo';
  static const String numeric = 'Allo';
  static const String legacySans = 'PlusJakartaSans';
  static const String serif = 'PlayfairDisplay';
  static const String mono = 'JetBrainsMono';

  static const String sansSc = 'NotoSansSC';
  static const String sansTc = 'NotoSansTC';
  static const String sansJp = 'NotoSansJP';
  static const String serifSc = 'NotoSerifSC';
  static const String serifTc = 'NotoSerifTC';
  static const String serifJp = 'NotoSerifJP';

  /// 当前 UI locale 对应的 CJK 字体链；默认简体（测试与未初始化时）。
  static List<String> _sansCjk = const <String>[sansSc];
  static List<String> _serifCjk = const <String>[serifSc];

  /// 当前 UI 是否为 CJK 语言（zh/ja/zh_Hant）。行高与按钮最小宽度据此分档。
  static bool _isCjk = true;
  static bool get isCjkLocale => _isCjk;

  static List<String> get sansCjkFallback => _sansCjk;
  static List<String> get serifCjkFallback => _serifCjk;

  /// 由 app 根在 locale 变化时调用，更新全局 CJK 字体链（D9 第 3 条）。
  ///
  /// 只改静态链而不改每个 `TextStyle` 的调用点：`features/**` 有数百处样式
  /// 构造，逐个传 locale 会把语言维度漏进所有 UI 代码。
  static void applyLocale(Locale? locale) {
    final String language = locale?.languageCode.toLowerCase() ?? 'zh';
    final String? script = locale?.scriptCode?.toUpperCase();
    final bool isHant =
        language == 'zh' &&
        (script == 'HANT' ||
            const <String>{'TW', 'HK', 'MO'}.contains(locale?.countryCode));
    _isCjk = language == 'zh' || language == 'ja';
    if (language == 'ja') {
      _sansCjk = const <String>[sansJp, sansSc];
      _serifCjk = const <String>[serifJp, serifSc];
    } else if (isHant) {
      _sansCjk = const <String>[sansTc, sansSc];
      _serifCjk = const <String>[serifTc, serifSc];
    } else {
      _sansCjk = const <String>[sansSc];
      _serifCjk = const <String>[serifSc];
    }
  }

  /// 测试隔离：恢复默认（简体、CJK）状态。
  ///
  /// `_isCjk` 等是进程级静态字段，上一个用例切到 en 后若不复位，下一个用例
  /// 会以非 CJK 行高运行。`test/flutter_test_config.dart` 在每个用例前调用。
  @visibleForTesting
  static void resetForTest() {
    _sansCjk = const <String>[sansSc];
    _serifCjk = const <String>[serifSc];
    _isCjk = true;
  }
}

/// 文本样式工厂（`docs/design.md` §3.2）。
///
/// 变量字体（Allo / Noto Sans SC / Playfair Display / JetBrains Mono 等）的粗细
/// 通过 `fontVariations` 的 `wght` 轴表达；`fontWeight` 同时保留给排版与无障碍语义。
/// Allo 同时设置 `opsz` 轴（9–32），近似 CSS `font-optical-sizing: auto`。
///
/// 语义入口：`display / headline / title / body / bodyLong / label / caption /
/// numeric`；`sans / editorial / mono` 为兼容工厂，B5–B17 逐屏收敛到语义入口。
///
/// P5-4：行高按语言分档（正文 CJK 1.6 / 拉丁 1.4，标题 CJK 1.5 / 拉丁 1.3）。
abstract final class AppTextStyles {
  /// 正文行高：CJK 字形更密，1.6 才不会显得挤；拉丁 1.4 已足够。
  static double get bodyHeight => AppFonts.isCjkLocale ? 1.6 : 1.4;

  /// 标题行高：CJK 字形方，1.5 比拉丁的 1.3 更平衡。
  static double get titleHeight => AppFonts.isCjkLocale ? 1.5 : 1.3;

  /// 长文行高（旅记正文 / Passport 引文 / 引导正文）。
  static double get longBodyHeight => AppFonts.isCjkLocale ? 1.75 : 1.6;

  /// 按钮最小宽度：英文标签更长，给到 104；CJK 88 即可。
  static double get minButtonWidth => AppFonts.isCjkLocale ? 88 : 104;

  static List<FontVariation> _alloVariations(FontWeight weight, double size) {
    return <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
      FontVariation('opsz', size.clamp(9, 32).toDouble()),
    ];
  }

  /// 兼容工厂：UI 无衬线（B4 起拉丁走 Allo，CJK 走 Noto Sans 链）。
  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontFamily: AppFonts.sans,
      fontFamilyFallback: AppFonts.sansCjkFallback,
      fontSize: size,
      fontWeight: weight,
      fontVariations: _alloVariations(weight, size),
      height: height ?? bodyHeight,
      letterSpacing: letterSpacing,
      color: color,
      decoration: decoration,
    );
  }

  /// 兼容工厂：编辑感衬线（标题、引文、旅记展示）。
  static TextStyle editorial({
    double size = 20,
    FontWeight weight = FontWeight.w500,
    double? height,
    double? letterSpacing,
    Color? color,
    bool italic = false,
  }) {
    return TextStyle(
      fontFamily: AppFonts.serif,
      fontFamilyFallback: AppFonts.serifCjkFallback,
      fontSize: size,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      height: height ?? titleHeight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// 兼容工厂：等宽字体；B3 v5 起仅用于工作台技术标签 / 代码 / 导出元信息，
  /// 产品 UI 的数字与计时改用 [numeric]（Allo 700/800 + tabular）。
  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double height = 1.2,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: AppFonts.mono,
      fontFamilyFallback: AppFonts.sansCjkFallback,
      fontSize: size,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  /// 语义字阶 `display`：Playfair + Noto Serif，34 / 600。
  static TextStyle display({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 34,
  }) {
    return editorial(
      size: size,
      weight: FontWeight.w600,
      height: height ?? titleHeight,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : -0.4),
      color: color,
    );
  }

  /// 语义字阶 `headline`：Allo + Noto Sans，28 / 700。
  static TextStyle headline({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 28,
  }) {
    return sans(
      size: size,
      weight: FontWeight.w700,
      height: height ?? titleHeight,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : -0.3),
      color: color,
    );
  }

  /// 语义字阶 `title`：Allo + Noto Sans，20 / 600。
  static TextStyle title({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 20,
  }) {
    return sans(
      size: size,
      weight: FontWeight.w600,
      height: height ?? titleHeight,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : -0.2),
      color: color,
    );
  }

  /// 语义字阶 `body`：Allo + Noto Sans，15 / 400。
  static TextStyle body({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 15,
  }) {
    return sans(
      size: size,
      weight: FontWeight.w400,
      height: height ?? bodyHeight,
      letterSpacing: letterSpacing ?? 0,
      color: color,
    );
  }

  /// 长文正文：editorial 15 / 400，行高 CJK 1.75 / 拉丁 1.6。
  static TextStyle bodyLong({Color? color}) {
    return editorial(
      size: 15,
      weight: FontWeight.w400,
      height: longBodyHeight,
      letterSpacing: 0,
      color: color,
    );
  }

  /// 语义字阶 `label`：Allo + Noto Sans，14 / 600，行高 1.3。
  static TextStyle label({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 14,
  }) {
    return sans(
      size: size,
      weight: FontWeight.w600,
      height: height ?? 1.3,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : 0.1),
      color: color,
    );
  }

  /// 语义字阶 `caption`：Allo + Noto Sans，12 / 500，行高 1.4。
  static TextStyle caption({
    Color? color,
    double? height,
    double? letterSpacing,
    double size = 12,
  }) {
    return sans(
      size: size,
      weight: FontWeight.w500,
      height: height ?? 1.4,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : 0.2),
      color: color,
    );
  }

  /// 极短徽标（底栏角标 / 计数角标）：11 / 600；不得用于句子或按钮。
  static TextStyle badge({Color? color}) {
    return sans(size: 11, weight: FontWeight.w600, height: 1.2, color: color);
  }

  /// 语义字阶 `numeric`：Allo 700 + tabular figures（计时 / 统计 / 表格数字）。
  static TextStyle numeric({
    double size = 15,
    FontWeight weight = FontWeight.w700,
    double height = 1.2,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: AppFonts.numeric,
      fontFamilyFallback: AppFonts.sansCjkFallback,
      fontSize: size,
      fontWeight: weight,
      fontVariations: _alloVariations(weight, size),
      height: height,
      letterSpacing: letterSpacing ?? (AppFonts.isCjkLocale ? 0 : -0.1),
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static TextStyle numericSm({Color? color}) =>
      numeric(size: 13, weight: FontWeight.w700, color: color);

  static TextStyle numericMd({Color? color}) =>
      numeric(size: 15, weight: FontWeight.w700, color: color);

  static TextStyle numericLg({Color? color}) =>
      numeric(size: 24, weight: FontWeight.w800, color: color);

  static TextStyle numericXl({Color? color}) =>
      numeric(size: 34, weight: FontWeight.w800, color: color);

  static TextStyle numericTimer({Color? color}) => numeric(
    size: 64,
    weight: FontWeight.w800,
    height: 1.05,
    letterSpacing: -1.6,
    color: color,
  );
}
