import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';

/// 单页导出的逻辑尺寸。RepaintBoundary 以 2.5 倍像素渲染。
const double kJournalExportPixelRatio = 2.5;

Future<Uint8List> captureJournalCanvas(
  GlobalKey boundaryKey, {
  double pixelRatio = kJournalExportPixelRatio,
}) async {
  final BuildContext? context = boundaryKey.currentContext;
  if (context == null) {
    throw const JournalExportException('Canvas boundary is not mounted');
  }
  final RenderObject? renderObject = context.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw const JournalExportException(
      'Canvas boundary is not a RepaintBoundary',
    );
  }
  await _waitForImages(context);
  final RenderRepaintBoundary boundary = renderObject;
  final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (data == null) throw const JournalExportException('PNG encode failed');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// 导出前等待当前画布中的 route 图片完成解码；失败图片由画布的 errorBuilder
/// 提供合法替代内容，因此这里只等待 ImageStream，不让单张坏图拖垮整本导出。
Future<void> _waitForImages(BuildContext context) async {
  final Element? root = context is Element ? context : null;
  if (root == null) {
    await SchedulerBinding.instance.endOfFrame;
    return;
  }
  final List<Element> imageElements = <Element>[];
  void visit(Element element) {
    if (element.widget is Image) imageElements.add(element);
    element.visitChildren(visit);
  }

  root.visitChildren(visit);
  for (final Element imageElement in imageElements) {
    final Image image = imageElement.widget as Image;
    try {
      await precacheImage(
        image.image,
        imageElement,
      ).timeout(const Duration(seconds: 8));
    } on Object {
      // 坏图由 errorBuilder 显示路线 alt；不阻塞其余页面导出。
    }
  }
  await SchedulerBinding.instance.endOfFrame;
}

class JournalBookPageCaption {
  const JournalBookPageCaption({
    required this.title,
    required this.route,
    required this.pageLabel,
  });

  final String title;
  final String route;
  final String pageLabel;
}

/// 整本长图：先把每页按 1 倍离屏渲染成图片，再纵向合成，避免同时挂载
/// N 个 2.5x RepaintBoundary。页间留白与标题由调用方提供本地化文本。
Future<Uint8List> composeJournalBookPng({
  required List<ui.Image> pageImages,
  required String title,
  required String subtitle,
  List<JournalBookPageCaption> pageCaptions = const <JournalBookPageCaption>[],
  double pageWidth = 420,
  double gap = 28,
  double padding = 32,
}) async {
  const double headerHeight = 110;
  const double captionHeight = 54;
  final double width = pageWidth + padding * 2;
  final double height =
      headerHeight +
      padding +
      pageImages.fold<double>(
        0,
        (double sum, ui.Image image) =>
            sum + image.height + captionHeight + gap,
      ) +
      padding;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Paint bg = Paint()..color = const Color(0xFFF2F0EA);
  canvas.drawRect(Rect.fromLTWH(0, 0, width, height), bg);

  final ui.Paragraph titleParagraph = _paragraph(
    title,
    fontSize: 28,
    color: const Color(0xFF1F2924),
    maxWidth: width - padding * 2,
  );
  titleParagraph.layout(ui.ParagraphConstraints(width: width - padding * 2));
  canvas.drawParagraph(titleParagraph, Offset(padding, padding));
  final ui.Paragraph subtitleParagraph = _paragraph(
    subtitle,
    fontSize: 13,
    color: const Color(0xFF6A6962),
    maxWidth: width - padding * 2,
  );
  subtitleParagraph.layout(ui.ParagraphConstraints(width: width - padding * 2));
  canvas.drawParagraph(subtitleParagraph, Offset(padding, padding + 44));

  double y = headerHeight;
  for (int index = 0; index < pageImages.length; index++) {
    final ui.Image image = pageImages[index];
    final double scale = pageWidth / image.width;
    final JournalBookPageCaption? caption = index < pageCaptions.length
        ? pageCaptions[index]
        : null;
    if (caption != null) {
      final ui.Paragraph titleParagraph = _paragraph(
        caption.title,
        fontSize: 15,
        color: const Color(0xFF1F2924),
        maxWidth: pageWidth - 72,
      );
      titleParagraph.layout(ui.ParagraphConstraints(width: pageWidth - 72));
      canvas.drawParagraph(titleParagraph, Offset(padding, y));
      final ui.Paragraph routeParagraph = _paragraph(
        caption.route,
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF6A6962),
        maxWidth: pageWidth - 72,
      );
      routeParagraph.layout(ui.ParagraphConstraints(width: pageWidth - 72));
      canvas.drawParagraph(routeParagraph, Offset(padding, y + 23));
      final ui.Paragraph pageParagraph = _paragraph(
        caption.pageLabel,
        fontSize: 10,
        color: const Color(0xFF6A6962),
        maxWidth: 64,
        textAlign: TextAlign.right,
      );
      pageParagraph.layout(const ui.ParagraphConstraints(width: 64));
      canvas.drawParagraph(
        pageParagraph,
        Offset(padding + pageWidth - 64, y + 6),
      );
    }
    y += captionHeight;
    final Rect dest = Rect.fromLTWH(
      padding,
      y,
      pageWidth,
      image.height * scale,
    );
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dest,
      Paint()..filterQuality = FilterQuality.high,
    );
    y += dest.height + gap;
  }
  final ui.Picture picture = recorder.endRecording();
  final ui.Image result = await picture.toImage(width.round(), height.round());
  try {
    final ByteData? data = await result.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (data == null) throw const JournalExportException('PNG encode failed');
    return data.buffer.asUint8List();
  } finally {
    result.dispose();
    picture.dispose();
  }
}

ui.Paragraph _paragraph(
  String text, {
  required double fontSize,
  required Color color,
  required double maxWidth,
  FontWeight fontWeight = FontWeight.w600,
  TextAlign textAlign = TextAlign.left,
}) {
  final ui.ParagraphBuilder builder = ui.ParagraphBuilder(
    ui.ParagraphStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: 'NotoSerifSC',
      textAlign: textAlign,
      maxLines: 1,
      ellipsis: '…',
    ),
  )..pushStyle(ui.TextStyle(color: color, fontSize: fontSize));
  builder.addText(text);
  return builder.build();
}

class JournalExportException implements Exception {
  const JournalExportException(this.message);
  final String message;
}

/// 离屏单页尺寸，供整本导出使用。
Size journalExportLogicalSize(SavedJournalPage page) =>
    const Size(kJournalCanvasWidth, kJournalCanvasHeight);
