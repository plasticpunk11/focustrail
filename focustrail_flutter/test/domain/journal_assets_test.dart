import 'dart:io';
import 'dart:typed_data' show Endian;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_sticker_assets.dart';

/// T3a/T3b：预烘焙贴纸与手写字体的资产完整性验证。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('journal 贴纸资产（预烘焙）', () {
    test('24 成就全部有 meta 且 PNG 可加载', () async {
      expect(kJournalStickerAssets.length, 24);
      final Set<String> assets = <String>{};
      for (final MapEntry<String, JournalStickerAssetMeta> entry
          in kJournalStickerAssets.entries) {
        final ByteData data = await rootBundle.load(entry.value.asset);
        expect(
          data.lengthInBytes,
          greaterThan(1000),
          reason: '${entry.key} PNG 过小',
        );
        // PNG 魔数：89 50 4E 47。
        expect(data.getUint8(0), 0x89, reason: '${entry.key} 非 PNG');
        expect(data.getUint8(1), 0x50, reason: '${entry.key} 非 PNG');
        assets.add(entry.value.asset);
      }
      expect(assets.length, 24, reason: '贴纸资产路径不得重复');
    });

    test('silhouettePath 为闭合轮廓（M...Z 且非空）', () {
      for (final MapEntry<String, JournalStickerAssetMeta> entry
          in kJournalStickerAssets.entries) {
        final String path = entry.value.silhouettePath;
        expect(path.startsWith('M'), isTrue, reason: '${entry.key} 轮廓缺 M');
        expect(path.contains('Z'), isTrue, reason: '${entry.key} 轮廓缺 Z');
        expect(entry.value.width, greaterThan(0));
        expect(entry.value.height, greaterThan(0));
      }
    });

    test('贴纸尺寸与 PNG 实际尺寸一致', () {
      for (final MapEntry<String, JournalStickerAssetMeta> entry
          in kJournalStickerAssets.entries) {
        final List<int> bytes = File(
          joinAsset(entry.value.asset),
        ).readAsBytesSync();
        // PNG IHDR: 宽高位于固定偏移（8 字节签名 + 4 长度 + 4 'IHDR' 后）。
        final int width =
            (bytes[16] << 24) |
            (bytes[17] << 16) |
            (bytes[18] << 8) |
            bytes[19];
        final int height =
            (bytes[20] << 24) |
            (bytes[21] << 16) |
            (bytes[22] << 8) |
            bytes[23];
        expect(width, entry.value.width, reason: '${entry.key} 宽不符');
        expect(height, entry.value.height, reason: '${entry.key} 高不符');
      }
    });
  });

  group('journal 手写字体（OFL 4 款）', () {
    const List<String> fontFiles = <String>[
      'assets/journal/fonts/MaShanZheng.ttf',
      'assets/journal/fonts/NotoSerifSC.ttf',
      'assets/journal/fonts/ZCOOLKuaiLe.ttf',
      'assets/journal/fonts/ZCOOLXiaoWei.ttf',
    ];

    test('4 款 ttf 均可加载且为完整版（非 latin 子集切片）', () async {
      for (final String file in fontFiles) {
        final ByteData data = await rootBundle.load(file);
        // 完整中文字体至少 1MB；10KB 级即子集切片，会导致正文缺字。
        expect(
          data.lengthInBytes,
          greaterThan(1024 * 1024),
          reason: '$file 疑似子集切片',
        );
        // ttf 魔数 0x00010000 或 'OTTO'。
        final int magic = data.getUint32(0, Endian.big);
        expect(
          magic == 0x00010000 || magic == 0x4F54544F,
          isTrue,
          reason: '$file 非合法字体文件',
        );
      }
    });

    test('字体可被 FontLoader 注册（dart:ui 可解析）', () async {
      for (final String file in fontFiles) {
        final ByteData data = await rootBundle.load(file);
        final FontLoader loader = FontLoader('journal-probe-$file');
        loader.addFont(Future<ByteData>.value(data));
        await loader.load();
      }
    });
  });
}

String joinAsset(String asset) => asset;
