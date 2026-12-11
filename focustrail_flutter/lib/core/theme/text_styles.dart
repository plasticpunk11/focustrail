import 'package:flutter/widgets.dart';

/// 打包进 assets 的字体族名（见 pubspec.yaml）。
///
/// P5/D9：CJK 字体按语言子集化，同一段文案在 ja/zh_Hant/zh 下应命中不同字形。
/// 组装 `TextStyle` 时族名不变，靠 fallback **顺序**决定真正出字形的字体：
/// `ja` → JP 优先，`zh_Hant` → TC 优先，其余（含 en 与用户中文内容）→ SC 优先。
abstract final class AppFonts {
  static const String sans = 'PlusJakartaSans';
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

/// 文本样式工厂。
///
/// 变量字体（Plus Jakarta Sans / Noto Sans SC / JetBrains Mono 等）的粗细通过
/// `fontVariations` 的 `wght` 轴表达；`fontWeight` 同时保留给排版与无障碍语义。
///
/// P5-4：行高按语言分档（CJK 1.6 / 拉丁 1.4）。显式传 `height` 的调用点保持
/// 原值（数字、徽标这类有版式约束的文本），只有用默认值的正文随之变化。
abstract final class AppTextStyles {
  /// 正文行高：CJK 字形更密，1.6 才不会显得挤；拉丁 1.4 已足够。
  static double get bodyHeight => AppFonts.isCjkLocale ? 1.6 : 1.4;

  /// 标题行高：CJK 字形方，1.5 比拉丁的 1.3 更平衡。
  static double get titleHeight => AppFonts.isCjkLocale ? 1.5 : 1.3;

  /// 按钮最小宽度：英文标签更长，给到 104；CJK 88 即可。
  static double get minButtonWidth => AppFonts.isCjkLocale ? 88 : 104;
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
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      height: height ?? bodyHeight,
      letterSpacing: letterSpacing,
      color: color,
      decoration: decoration,
    );
  }

  /// 编辑感衬线（标题、价格、引文）。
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

  /// 等宽表格数字（计时、里程、统计）。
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
}
