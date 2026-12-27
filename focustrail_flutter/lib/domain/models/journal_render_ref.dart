import 'dart:convert';

import 'roam_journal.dart';

/// 拾光重建引用（D5 / P4）：一段自动生成的拾光由
/// `(routeId, segmentIndex, momentIndex, contentVersion)` 唯一确定
/// （引擎确定性、无随机）。
///
/// 持久化在 `journal_entries.render_ref` / `trip_photos.render_ref`
/// （schema v9）。渲染规则（P4-3 三级）：
/// - `render_ref == null` → 历史快照，永用存储文本；
/// - `contentVersion` 与当前目录一致 → 用 composer 按当前语言重建；
/// - 不一致 → 内容改版，回退存储文本（快照）。
///
/// 漫游手账使用 `kind = 'roam'`，并在 [roam] 携带重建快照；重建时走
/// `RoamJournalComposer`，不依赖 `TrailCatalog`。
class JournalRenderRef {
  const JournalRenderRef({
    required this.kind,
    required this.routeId,
    required this.seg,
    required this.moment,
    required this.contentVersion,
    this.roam,
  });

  factory JournalRenderRef.fromJson(Map<String, dynamic> json) =>
      JournalRenderRef(
        kind: json['kind'] as String? ?? 'narrative',
        routeId: json['routeId'] as String? ?? '',
        seg: (json['seg'] as num?)?.toInt() ?? 0,
        moment: (json['moment'] as num?)?.toInt() ?? 0,
        contentVersion: json['contentVersion'] as String? ?? '',
        roam: _roamFromJson(json['roam']),
      );

  /// `narrative` = 路线专属叙事段；`generic` = 通用拾光模板（D8）；
  /// `roam` = 漫游手账（携带 [roam] 快照）。
  final String kind;
  final String routeId;
  final int seg;
  final int moment;
  final String contentVersion;

  /// 仅 `kind == 'roam'` 时存在。
  final RoamJournalSnapshot? roam;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'v': 1,
    'kind': kind,
    'routeId': routeId,
    'seg': seg,
    'moment': moment,
    'contentVersion': contentVersion,
    if (roam != null) 'roam': roam!.toJson(),
  };

  String encode() => jsonEncode(toJson());

  static JournalRenderRef? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? value = jsonDecode(raw);
      if (value is Map<String, dynamic>) {
        return JournalRenderRef.fromJson(value);
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  static RoamJournalSnapshot? _roamFromJson(Object? raw) {
    if (raw is Map<String, dynamic>) {
      return RoamJournalSnapshot.fromJson(raw);
    }
    if (raw is Map) {
      return RoamJournalSnapshot.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }
}
