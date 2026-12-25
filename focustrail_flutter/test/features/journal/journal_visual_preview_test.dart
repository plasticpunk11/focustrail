@Tags(<String>['manual'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_layout_engine.dart';
import 'package:focustrail_flutter/features/journal/ui/canvas/journal_canvas.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/journal_generation_test_copy.dart';
import 'journal_canvas_test.dart';

void main() {
  testWidgets('输出 9 张模板视觉预览', (WidgetTester tester) async {
    const bool enabled = bool.fromEnvironment(
      'JOURNAL_PREVIEW',
      defaultValue: false,
    );
    if (!enabled) return;

    tester.view.physicalSize = const Size(480, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final trip = buildJournalTestTrip();
    await _loadFonts();

    for (final template in kJournalLayoutTemplates) {
      final elements = generateJournalLayoutElements(
        trip,
        template.id,
        styleVariant: 0,
        copy: journalTestCopy,
      );
      await tester.pumpWidget(
        ShadApp(
          theme: AppShadTheme.light,
          home: DesignTokensScope(
            tokens: DesignTokens.light,
            child: ColoredBox(
              color: const Color(0xFFF6F6F4),
              child: Center(
                child: JournalCanvas(
                  trip: trip,
                  paperStyle: template.defaultPaper,
                  fontStyle: template.defaultFont,
                  elements: elements,
                  strokes: const [],
                  showSelection: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      // 预览必须包含真实路线图片：widget 测试默认不加载图片，需逐个预解码。
      for (final Element element in find.byType(Image).evaluate()) {
        final Image widget = element.widget as Image;
        await tester.runAsync(() => precacheImage(widget.image, element));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        find.byType(JournalCanvas),
        matchesGoldenFile('journal-preview/${template.id.wire}.png'),
      );
    }
  });
}

Future<void> _loadFonts() async {
  const Map<String, String> families = <String, String>{
    'MaShanZheng': 'assets/journal/fonts/MaShanZheng.ttf',
    'NotoSerifSC': 'assets/journal/fonts/NotoSerifSC.ttf',
    'ZCOOLKuaiLe': 'assets/journal/fonts/ZCOOLKuaiLe.ttf',
    'ZCOOLXiaoWei': 'assets/journal/fonts/ZCOOLXiaoWei.ttf',
    'NotoSansSC': 'assets/fonts/NotoSansSC-Subset.ttf',
    'PlusJakartaSans': 'assets/fonts/PlusJakartaSans-Variable.ttf',
    'PlayfairDisplay': 'assets/fonts/PlayfairDisplay-Variable.ttf',
  };
  for (final MapEntry<String, String> entry in families.entries) {
    final File file = File(entry.value);
    final FontLoader loader = FontLoader(entry.key)
      ..addFont(
        Future<ByteData>.value(file.readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
}
