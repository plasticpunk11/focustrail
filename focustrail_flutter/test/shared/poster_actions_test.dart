import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/shared/painting/poster_actions.dart';

PosterMessages _messages() => const PosterMessages(
  generateFailed: _generateFailed,
  saveFailed: _saveFailed,
  shareFailed: _shareFailed,
  saved: 'saved-ok',
  shareText: 'share-text',
);

String _generateFailed(Object e) => 'gen-failed:$e';
String _saveFailed(Object e) => 'save-failed:$e';
String _shareFailed(Object e) => 'share-failed:$e';

void main() {
  final PosterMessages messages = _messages();

  final Uint8List png = Uint8List.fromList(const <int>[1, 2, 3, 4]);

  PosterActions buildActions({
    required Future<Uint8List> Function() render,
    required List<String> toasts,
    required List<String> savedNames,
    required List<String> sharedNames,
    required List<String?> sharedTexts,
    Object? saveError,
    Object? shareError,
    bool Function()? mounted,
  }) {
    return PosterActions(
      fileNameBase: 'focustrail-route-1',
      specBuilder: () => PosterActionSpec(render: render, messages: messages),
      onStateChanged: () {},
      isMounted: mounted ?? () => true,
      showMessage: (String message, {bool destructive = false}) =>
          toasts.add(message),
      savePngFn: (Uint8List bytes, {required String name}) async {
        if (saveError != null) throw saveError;
        savedNames.add(name);
      },
      sharePngFn:
          (Uint8List bytes, {required String name, String? text}) async {
            if (shareError != null) throw shareError;
            sharedNames.add(name);
            sharedTexts.add(text);
            return true;
          },
    );
  }

  group('PosterActions.generate', () {
    test('成功：写入 bytes、不弹 toast、busy 复位', () async {
      final List<String> toasts = <String>[];
      final List<String> saved = <String>[];
      final List<String> shared = <String>[];
      final List<String?> texts = <String?>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: saved,
        sharedNames: shared,
        sharedTexts: texts,
      );

      await actions.generate();

      expect(actions.bytes, same(png));
      expect(actions.busy, isFalse);
      expect(toasts, isEmpty);
    });

    test('失败：映射失败文案、bytes 保持空、busy 复位', () async {
      final List<String> toasts = <String>[];
      final PosterActions actions = buildActions(
        render: () async => throw StateError('boom'),
        toasts: toasts,
        savedNames: <String>[],
        sharedNames: <String>[],
        sharedTexts: <String?>[],
      );

      await actions.generate();

      expect(actions.bytes, isNull);
      expect(actions.busy, isFalse);
      expect(toasts, <String>['gen-failed:Bad state: boom']);
    });

    test('busy 期间重复触发被忽略', () async {
      int renderCount = 0;
      final List<String> toasts = <String>[];
      final PosterActions actions = buildActions(
        render: () async {
          renderCount += 1;
          return png;
        },
        toasts: toasts,
        savedNames: <String>[],
        sharedNames: <String>[],
        sharedTexts: <String?>[],
      );
      actions.busy = true;

      await actions.generate();

      expect(renderCount, 0);
      expect(actions.bytes, isNull);
    });
  });

  group('PosterActions.save / share', () {
    test('无 bytes 时 save 与 share 静默返回', () async {
      final List<String> toasts = <String>[];
      final List<String> saved = <String>[];
      final List<String> shared = <String>[];
      final List<String?> texts = <String?>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: saved,
        sharedNames: shared,
        sharedTexts: texts,
      );

      await actions.save();
      await actions.share();

      expect(saved, isEmpty);
      expect(shared, isEmpty);
      expect(toasts, isEmpty);
    });

    test('save：文件名带 base 前缀、成功提示 saved 文案', () async {
      final List<String> toasts = <String>[];
      final List<String> saved = <String>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: saved,
        sharedNames: <String>[],
        sharedTexts: <String?>[],
      );
      await actions.generate();

      await actions.save();

      expect(saved, hasLength(1));
      expect(saved.single, startsWith('focustrail-route-1-'));
      expect(toasts, <String>['saved-ok']);
      expect(actions.busy, isFalse);
    });

    test('save 失败：映射 saveFailed 文案', () async {
      final List<String> toasts = <String>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: <String>[],
        sharedNames: <String>[],
        sharedTexts: <String?>[],
        saveError: StateError('denied'),
      );
      await actions.generate();

      await actions.save();

      expect(toasts, <String>['save-failed:Bad state: denied']);
      expect(actions.busy, isFalse);
    });

    test('share：文件名等于 base、携带 shareText', () async {
      final List<String> toasts = <String>[];
      final List<String> shared = <String>[];
      final List<String?> texts = <String?>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: <String>[],
        sharedNames: shared,
        sharedTexts: texts,
      );
      await actions.generate();

      await actions.share();

      expect(shared, <String>['focustrail-route-1']);
      expect(texts, <String?>[messages.shareText]);
      expect(toasts, isEmpty);
      expect(actions.busy, isFalse);
    });

    test('share 失败：映射 shareFailed 文案', () async {
      final List<String> toasts = <String>[];
      final PosterActions actions = buildActions(
        render: () async => png,
        toasts: toasts,
        savedNames: <String>[],
        sharedNames: <String>[],
        sharedTexts: <String?>[],
        shareError: StateError('cancel'),
      );
      await actions.generate();

      await actions.share();

      expect(toasts, <String>['share-failed:Bad state: cancel']);
      expect(actions.busy, isFalse);
    });
  });

  test('close：清空 bytes', () async {
    final List<String> toasts = <String>[];
    final PosterActions actions = buildActions(
      render: () async => png,
      toasts: toasts,
      savedNames: <String>[],
      sharedNames: <String>[],
      sharedTexts: <String?>[],
    );
    await actions.generate();

    actions.close();

    expect(actions.bytes, isNull);
  });
}
