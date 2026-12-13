import 'package:flutter/foundation.dart';

import '../../../../shared/painting/export.dart';

/// 旅记导出的平台边界；测试可注入成功、失败或取消实现。
abstract interface class JournalExportGateway {
  const JournalExportGateway();

  Future<void> saveToGallery(Uint8List bytes, {required String name});

  /// 返回 false 表示用户取消了系统分享，不应计为成功导出。
  Future<bool> share(Uint8List bytes, {required String name});
}

class DefaultJournalExportGateway extends JournalExportGateway {
  const DefaultJournalExportGateway();

  @override
  Future<void> saveToGallery(Uint8List bytes, {required String name}) {
    if (kIsWeb) {
      // Gal 不支持 Web；share_plus 在不支持系统分享时会下载文件。
      return share(bytes, name: name).then((bool completed) {
        if (!completed) throw const JournalExportShareCancelled();
      });
    }
    return savePngToGallery(bytes, name: name);
  }

  @override
  Future<bool> share(Uint8List bytes, {required String name}) =>
      sharePng(bytes, name: name);
}

class JournalExportShareCancelled implements Exception {
  const JournalExportShareCancelled();
}
