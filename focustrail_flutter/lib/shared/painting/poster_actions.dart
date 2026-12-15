import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'export.dart';

/// 一次海报动作所需的、与宿主状态相关的依赖。
///
/// 由宿主在每次动作开始时构造，保证 l10n / 数据取到的是当前值
/// （locale 切换或 result 更新后无需重建 State）。
class PosterActionSpec {
  const PosterActionSpec({required this.render, required this.messages});

  /// 渲染海报 PNG。solo / party 各自注入 painter 调用与参数。
  final Future<Uint8List> Function() render;

  /// 本次动作的本地化文案。
  final PosterMessages messages;
}

/// 海报动作的文案集合。
///
/// 失败文案是函数而非字符串：宿主可决定如何映射 [GalleryPermissionDenied]
/// 等异常（solo 的 generate/share 直接 toString、save 映射权限；
/// party 三处都映射），保持收敛前后文案逐字一致。
class PosterMessages {
  const PosterMessages({
    required this.generateFailed,
    required this.saveFailed,
    required this.shareFailed,
    required this.saved,
    required this.shareText,
  });

  final String Function(Object error) generateFailed;
  final String Function(Object error) saveFailed;
  final String Function(Object error) shareFailed;
  final String saved;
  final String shareText;
}

/// solo 结算页与 party 合影页共享的海报生成 / 保存 / 分享编排。
///
/// 被消除的是「busy 守卫 → 置忙 → try/catch/finally → toast」这段骨架
/// （原来两份各约 90 行）。差异通过 [PosterActionSpec] 注入：
/// - [PosterActionSpec.render]：不同 painter 与参数；
/// - [PosterMessages]：不同 l10n key 与错误映射；
/// - [fileNameBase]：不同文件名前缀。
///
/// busy / bytes 是宿主 State 的瞬态；每次变化通过 [onStateChanged] 触发一次
/// setState。初始状态恒为 busy=false、bytes=null，因此不改变任何 golden 截图。
class PosterActions {
  PosterActions({
    required this.fileNameBase,
    required this.specBuilder,
    required this.onStateChanged,
    required this.isMounted,
    required this.showMessage,
    Future<void> Function(Uint8List bytes, {required String name})? savePngFn,
    Future<bool> Function(
      Uint8List bytes, {
      required String name,
      String? text,
    })?
    sharePngFn,
  }) : _savePng = savePngFn ?? savePngToGallery,
       _sharePng = sharePngFn ?? sharePng;

  final String fileNameBase;
  final PosterActionSpec Function() specBuilder;
  final VoidCallback onStateChanged;
  final bool Function() isMounted;
  final void Function(String message, {bool destructive}) showMessage;

  final Future<void> Function(Uint8List bytes, {required String name}) _savePng;
  final Future<bool> Function(
    Uint8List bytes, {
    required String name,
    String? text,
  })
  _sharePng;

  bool busy = false;
  Uint8List? bytes;

  Future<void> generate() async {
    if (busy) return;
    final PosterActionSpec spec = specBuilder();
    _setBusy(true);
    try {
      final Uint8List rendered = await spec.render();
      if (!isMounted()) return;
      bytes = rendered;
      onStateChanged();
    } on Object catch (error) {
      showMessage(spec.messages.generateFailed(error));
    } finally {
      _setBusy(false);
    }
  }

  Future<void> save() async {
    final Uint8List? current = bytes;
    if (current == null || busy) return;
    final PosterActionSpec spec = specBuilder();
    _setBusy(true);
    try {
      await _savePng(
        current,
        name: '$fileNameBase-${DateTime.now().millisecondsSinceEpoch}',
      );
      showMessage(spec.messages.saved);
    } on Object catch (error) {
      showMessage(spec.messages.saveFailed(error));
    } finally {
      _setBusy(false);
    }
  }

  Future<void> share() async {
    final Uint8List? current = bytes;
    if (current == null || busy) return;
    final PosterActionSpec spec = specBuilder();
    _setBusy(true);
    try {
      await _sharePng(
        current,
        name: fileNameBase,
        text: spec.messages.shareText,
      );
    } on Object catch (error) {
      showMessage(spec.messages.shareFailed(error));
    } finally {
      _setBusy(false);
    }
  }

  void close() {
    if (bytes == null) return;
    bytes = null;
    onStateChanged();
  }

  void _setBusy(bool value) {
    busy = value;
    if (isMounted()) onStateChanged();
  }
}
