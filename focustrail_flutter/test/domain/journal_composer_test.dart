import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/journal_render_ref.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/journal_composer.dart';
import 'package:focustrail_flutter/domain/services/narrative_engine.dart';

import '../helpers/catalog_fixture.dart';

/// P4：renderRef 写入 / 三级渲染 / 版本回退。
void main() {
  final catalog = loadCatalogFromDisk();
  final Route route = catalog.requireRoute('wugongshan-classic');
  final NarrativeEngine engine = NarrativeEngine(catalog: catalog);
  final JournalComposer composer = JournalComposer(catalog: catalog);
  // 基线目录的 contentVersion 为空串（资产层由 tool/i18n.dart stamp 写入）。
  final String version = catalog.contentVersion;
  final DateTime anchor = DateTime.parse('2026-05-01T10:20:00Z');
  final String iso = anchor.toUtc().toIso8601String();

  final MomentOutputs outputs = engine.assembleMomentOutputs(
    route: route,
    pendingMoments: const <PendingMoment>[],
    focusTag: null,
    effectiveSeconds: 1800,
    sessionId: 'sess-composer',
    abandoned: false,
    now: anchor,
  );

  test('结算写入落 renderRef，且与当前 contentVersion 一致', () {
    expect(outputs.journals, isNotEmpty);
    expect(outputs.photos, isNotEmpty);
    for (final journal in outputs.journals) {
      final JournalRenderRef? ref = JournalRenderRef.decode(journal.renderRef);
      expect(ref, isNotNull);
      expect(ref!.contentVersion, version);
      expect(ref.routeId, route.id);
      expect(ref.kind, 'narrative');
    }
    for (final photo in outputs.photos) {
      expect(JournalRenderRef.decode(photo.renderRef), isNotNull);
    }
  });

  test('版本一致时按当前语言重建（快照被规范化）', () {
    final entry = outputs.journals.first.copyWith(
      title: '旧语言标题',
      content: '旧语言正文',
      locationLabel: '旧语言位置',
    );
    final localize = composer.localizeEntry(entry);
    expect(localize.title, isNot('旧语言标题'));
    expect(localize.content, isNot('旧语言正文'));
    expect(localize.locationLabel, contains(route.name));
    // 重建结果与写入时一致（同一 composer 规则）。
    expect(localize.content, outputs.journals.first.content);
  });

  test('contentVersion 不一致时回退存储快照', () {
    final entry = outputs.journals.first.copyWith(
      renderRef: JournalRenderRef(
        kind: 'narrative',
        routeId: route.id,
        seg: 0,
        moment: 0,
        contentVersion: 'stale-version',
      ).encode(),
      title: '快照标题',
      content: '快照正文',
    );
    final localize = composer.localizeEntry(entry);
    expect(localize.title, '快照标题');
    expect(localize.content, '快照正文');
  });

  test('历史数据（renderRef 为 null）永不变更', () {
    final entry = outputs.journals.first.copyWith(renderRef: null);
    final normalized = entry.copyWith(
      title: '历史标题',
      content: '历史正文',
      renderRef: '',
    );
    expect(composer.localizeEntry(normalized).title, '历史标题');
  });

  test('照片说明同样按版本重建，位置标签用国家名', () {
    final photo = outputs.photos.first.copyWith(
      caption: '旧说明',
      locationLabel: '旧位置',
    );
    final localize = composer.localizePhoto(photo);
    expect(localize.caption, isNot('旧说明'));
    expect(localize.caption, outputs.photos.first.caption);
    expect(localize.locationLabel, contains(route.country));
  });

  test('renderRef 损坏时安全回退', () {
    final entry = outputs.journals.first.copyWith(renderRef: '{not json');
    expect(composer.localizeEntry(entry).content, entry.content);
  });

  test('通用模板路线的 renderRef kind 为 generic', () {
    if (catalog.genericSegments.isEmpty) {
      // 夹具未加载 narrative_generic.json 时无法验证通用模板。
      return;
    }
    final Route generic = catalog.routes.firstWhere(
      (Route r) => catalog.narrativesFor(r.id).isEmpty,
      orElse: () => route,
    );
    if (catalog.narrativesFor(generic.id).isNotEmpty) return;
    final MomentOutputs out = engine.assembleMomentOutputs(
      route: generic,
      pendingMoments: <PendingMoment>[
        PendingMoment(
          id: 'm-1',
          segmentIndex: 0,
          momentIndex: 0,
          triggeredAtIso: iso,
          triggerMeters: 0,
          milestoneName: '',
          elevationM: 1000,
          weather: '',
          briefHint: '',
          kind: MomentKind.photo,
          triggerEffectiveSeconds: 600,
        ),
      ],
      focusTag: null,
      effectiveSeconds: 900,
      sessionId: 'sess-generic',
      abandoned: false,
      now: anchor,
    );
    expect(out.journals, isNotEmpty);
    final ref = JournalRenderRef.decode(out.journals.first.renderRef);
    expect(ref?.kind, 'generic');
  });

  test('自动手记追加本次第一人称路途感受', () {
    final MomentOutputs withWhisper = engine.assembleMomentOutputs(
      route: route,
      pendingMoments: const <PendingMoment>[],
      focusTag: null,
      effectiveSeconds: 1800,
      sessionId: 'sess-whisper',
      abandoned: false,
      now: anchor,
      whisper: '风从垭口吹过来，我把外套拉紧了一点。',
    );
    expect(withWhisper.journals, isNotEmpty);
    expect(withWhisper.journals.first.content, endsWith('风从垭口吹过来，我把外套拉紧了一点。'));
    expect(withWhisper.journals.first.content, contains('\n\n'));
  });
}
