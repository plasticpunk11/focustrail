import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/services/journal_store.dart';
import 'journal_export.dart';
import 'journal_export_gateway.dart';

final Provider<JournalExportService> journalExportServiceProvider =
    Provider<JournalExportService>(JournalExportService.new);

/// 捕获函数可在 widget 测试中替换，避免依赖真实 GPU/相册。
typedef JournalCanvasCapturer =
    Future<Uint8List> Function(GlobalKey boundaryKey, {double pixelRatio});

class JournalExportService {
  const JournalExportService(
    this._ref, {
    JournalExportGateway gateway = const DefaultJournalExportGateway(),
    JournalCanvasCapturer capturer = captureJournalCanvas,
  }) : _gateway = gateway,
       _capture = capturer;

  final Ref _ref;
  final JournalExportGateway _gateway;
  final JournalCanvasCapturer _capture;

  Future<void> exportCurrent(GlobalKey boundaryKey, String name) async {
    final Uint8List bytes = await _capture(
      boundaryKey,
      pixelRatio: kJournalExportPixelRatio,
    );
    await _gateway.saveToGallery(bytes, name: name);
    await _recordSuccessOnce();
  }

  Future<void> shareCurrent(GlobalKey boundaryKey, String name) async {
    final Uint8List bytes = await _capture(
      boundaryKey,
      pixelRatio: kJournalExportPixelRatio,
    );
    final bool shared = await _gateway.share(bytes, name: name);
    if (!shared) throw const JournalExportShareCancelled();
    await _recordSuccessOnce();
  }

  /// 导出单枚贴纸 PNG：只落盘，不计入「导出」类成就（与目标原型一致）。
  Future<void> exportAssetPng(String assetPath, {required String name}) async {
    final ByteData data = await rootBundle.load(assetPath);
    await _gateway.saveToGallery(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      name: name,
    );
  }

  Future<void> exportBook(
    List<ui.Image> images,
    String title,
    String subtitle, {
    List<JournalBookPageCaption> pageCaptions =
        const <JournalBookPageCaption>[],
  }) async {
    final Uint8List bytes = await composeJournalBookPng(
      pageImages: images,
      title: title,
      subtitle: subtitle,
      pageCaptions: pageCaptions,
    );
    await _gateway.saveToGallery(
      bytes,
      name: 'focustrail-journal-book-${DateTime.now().millisecondsSinceEpoch}',
    );
    await _recordSuccessOnce();
  }

  Future<void> _recordSuccessOnce() => _ref
      .read(journalStoreProvider)
      .recordCreativeEvent(JournalCreativeEvent.export);
}
