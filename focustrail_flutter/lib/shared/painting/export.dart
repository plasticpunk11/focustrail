import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

/// 保存 PNG 到相册（iOS 需要「仅添加照片」权限）。
Future<void> savePngToGallery(Uint8List bytes, {required String name}) async {
  if (!await Gal.hasPermission()) {
    final bool granted = await Gal.requestPermission();
    if (!granted) throw const GalleryPermissionDenied();
  }
  await Gal.putImageBytes(bytes, album: 'FocusTrail', name: name);
}

/// 调起系统分享面板分享 PNG。
Future<bool> sharePng(
  Uint8List bytes, {
  required String name,
  String? text,
}) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[
        XFile.fromData(bytes, mimeType: 'image/png', name: '$name.png'),
      ],
      text: text,
      downloadFallbackEnabled: true,
    ),
  );
  return result.status != ShareResultStatus.dismissed;
}

class GalleryPermissionDenied implements Exception {
  const GalleryPermissionDenied();

  @override
  String toString() =>
      // i18n-ignore: 内部异常消息（展示层用 collectionGalleryPermissionDenied）
      '未获得相册保存权限';
}

/// 分享文本（设置页「导出旅程记录 (JSON)」；移动端无浏览器下载）。
Future<void> shareText(String text, {String? subject}) async {
  await SharePlus.instance.share(ShareParams(text: text, subject: subject));
}
