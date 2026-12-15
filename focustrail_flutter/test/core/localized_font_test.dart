import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/core/theme/text_styles.dart';

/// P5/D9：CJK 字体按 locale 选字形。
///
/// 单元断言只校验字体链顺序（真正的字形差异见同目录 golden 探针）。
void main() {
  test('applyLocale 决定 CJK fallback 顺序', () {
    AppFonts.applyLocale(const Locale('zh'));
    expect(AppFonts.sansCjkFallback, <String>[AppFonts.sansSc]);
    expect(AppFonts.serifCjkFallback, <String>[AppFonts.serifSc]);

    AppFonts.applyLocale(const Locale('ja'));
    expect(AppFonts.sansCjkFallback.first, AppFonts.sansJp);
    expect(AppFonts.sansCjkFallback, contains(AppFonts.sansSc));
    expect(AppFonts.serifCjkFallback.first, AppFonts.serifJp);

    AppFonts.applyLocale(
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    );
    expect(AppFonts.sansCjkFallback.first, AppFonts.sansTc);
    expect(AppFonts.serifCjkFallback.first, AppFonts.serifTc);

    // 无 script 的 zh_TW 也要走繁中字体。
    AppFonts.applyLocale(const Locale('zh', 'TW'));
    expect(AppFonts.sansCjkFallback.first, AppFonts.sansTc);

    AppFonts.applyLocale(const Locale('en'));
    expect(AppFonts.sansCjkFallback, <String>[AppFonts.sansSc]);
  });

  testWidgets('渲染三语字形探针', (WidgetTester tester) async {
    // toImage/toByteData 走真实引擎线程，必须放在 runAsync 里，否则假时钟会挂死。
    await tester.runAsync(() async {
      // flutter_test 默认只注册测试字体，必须显式加载 asset 字体才能比字形。
      for (final String family in <String>[
        AppFonts.sansSc,
        AppFonts.sansTc,
        AppFonts.sansJp,
      ]) {
        final FontLoader loader = FontLoader(family)
          ..addFont(rootBundle.load('assets/fonts/$family-Subset.ttf'));
        await loader.load();
      }
      // 探针 PNG 输出到 build/i18n（不入库）；目录可能未创建，先确保存在。
      await Directory('build/i18n').create(recursive: true);
      for (final MapEntry<String, Locale> entry in <String, Locale>{
        'zh': const Locale('zh'),
        'ja': const Locale('ja'),
        'zh_Hant': const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
        ),
      }.entries) {
        AppFonts.applyLocale(entry.value);
        final ui.PictureRecorder recorder = ui.PictureRecorder();
        final Canvas canvas = Canvas(recorder);
        final TextPainter painter = TextPainter(
          text: TextSpan(
            text: '骨直画門 直骨',
            style: AppTextStyles.sans(size: 64, color: const Color(0xFF000000)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 420, 120),
          Paint()..color = const Color(0xFFFFFFFF),
        );
        painter.paint(canvas, const Offset(12, 16));
        final ui.Image image = await recorder.endRecording().toImage(420, 120);
        final ByteData? bytes = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        await File(
          'build/i18n/glyph_probe_${entry.key}.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      }
    });
  });
}
