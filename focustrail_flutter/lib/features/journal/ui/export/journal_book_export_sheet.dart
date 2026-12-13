import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../canvas/journal_canvas.dart';
import '../journal_feedback.dart';
import 'journal_export.dart';

/// 整本导出的离屏宿主。每页只在当前帧构建并截图，随后释放图片。
class JournalBookExporter extends StatefulWidget {
  const JournalBookExporter({
    super.key,
    required this.pages,
    required this.onComplete,
    this.onFailure,
  });

  final List<SavedJournalPage> pages;
  final void Function(List<ui.Image> images) onComplete;
  final VoidCallback? onFailure;

  @override
  State<JournalBookExporter> createState() => _JournalBookExporterState();
}

class _JournalBookExporterState extends State<JournalBookExporter> {
  final GlobalKey _key = GlobalKey();
  int _index = 0;
  final List<ui.Image> _images = <ui.Image>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _captureNext());
  }

  Future<void> _captureNext() async {
    if (!mounted) return;
    try {
      final bytes = await captureJournalCanvas(_key, pixelRatio: 1);
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      _images.add(frame.image);
      if (!mounted) return;
      if (_index + 1 < widget.pages.length) {
        setState(() => _index++);
        WidgetsBinding.instance.addPostFrameCallback((_) => _captureNext());
      } else {
        widget.onComplete(List<ui.Image>.unmodifiable(_images));
      }
    } on Object {
      for (final ui.Image image in _images) {
        image.dispose();
      }
      _images.clear();
      if (mounted) {
        showJournalFeedback(
          context,
          message: AppLocalizations.of(context).journalExportFailed,
          destructive: true,
        );
        widget.onFailure?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final SavedJournalPage page = widget.pages[_index];
    return Positioned(
      left: -10000,
      top: 0,
      width: kJournalCanvasWidth,
      height: kJournalCanvasHeight,
      child: RepaintBoundary(
        key: _key,
        child: JournalCanvas(
          trip: page.trip,
          paperStyle: page.paperStyle,
          fontStyle: page.fontStyle,
          elements: page.elements,
          strokes: page.strokes,
          showSelection: false,
        ),
      ),
    );
  }
}

/// 整本导出进度按钮；实际图片合成由 Hub 层协调。
class JournalExportBusyButton extends StatelessWidget {
  const JournalExportBusyButton({
    super.key,
    required this.busy,
    this.onPressed,
  });
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppButton(
      label: busy ? l10n.journalExporting : l10n.journalExportBook,
      onPressed: onPressed,
      isBusy: busy,
      labelColor: context.tokens.ctaInk,
    );
  }
}
