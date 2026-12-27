import '../models/catalog.dart';
import '../models/dayparts.dart';
import '../models/journey_whisper.dart';
import '../models/narrative.dart';

/// 专注页「此刻在路上」第一人称路途感受引擎（纯 Dart、确定性）。
class JourneyWhisperEngine {
  const JourneyWhisperEngine({required this.catalog});

  final TrailCatalog catalog;

  /// 不规则节奏间隔（秒）：约 30–180 秒不等，不固定间隔。
  static const List<int> intervals = <int>[
    37,
    52,
    83,
    41,
    120,
    68,
    95,
    44,
    150,
    73,
    110,
    58,
    90,
    65,
    135,
    48,
  ];

  /// 按累计间隔得到当前槽位；跨段时调用方传入新的 segmentIndex 即可换句。
  int slotFor({required double effectiveSeconds, required int segmentIndex}) {
    final int seconds = effectiveSeconds.floor();
    int acc = 0;
    int slot = 0;
    for (final int interval in intervals) {
      acc += interval;
      if (seconds < acc) return slot;
      slot += 1;
    }
    final int extra = seconds - acc;
    return slot + extra ~/ 90;
  }

  /// 取一条第一人称路途感受。
  ///
  /// 优先路线专属 `firstPersonLines[]`，不足时按天气 / 地形 / 时段 / 季节
  /// 从 `firstPersonPools[]` 兜底，再无内容时回退现有 `sensoryDetails`。
  JourneyWhisper? firstPersonLineFor({
    required String routeId,
    required int segmentIndex,
    required double effectiveSeconds,
    required DateTime now,
    required double elevationM,
    required int month,
    int? slot,
    String? previousText,
  }) {
    final List<NarrativeSegment> segments = catalog.narrativesFor(routeId);
    final NarrativeSegment? seg = segments.isEmpty
        ? null
        : (segmentIndex >= 0 && segmentIndex < segments.length
              ? segments[segmentIndex]
              : segments.first);
    final int effectiveSlot =
        slot ??
        slotFor(effectiveSeconds: effectiveSeconds, segmentIndex: segmentIndex);
    final String weather = _weatherFor(routeId, seg, elevationM, segmentIndex);
    final String daypart = catalog.dayparts.labelForHour(now.hour)?.label ?? '';
    final String place = seg == null ? '' : _shortPlace(seg.placeLabel);

    String? text;
    if (seg != null && seg.firstPersonLines.isNotEmpty) {
      text = _pick(seg.firstPersonLines, effectiveSlot, previousText);
    }
    if (text == null) {
      final FirstPersonPool? pool = _pickPool(
        weather: weather,
        daypart: daypart,
        elevationM: elevationM,
        month: month,
        segmentIndex: segmentIndex,
        slot: effectiveSlot,
      );
      if (pool != null && pool.lines.isNotEmpty) {
        text = _pick(
          pool.lines,
          effectiveSlot + segmentIndex + month,
          previousText,
        );
      }
    }
    if (text == null && seg != null && seg.sensoryDetails.isNotEmpty) {
      text = _pick(seg.sensoryDetails, effectiveSlot, previousText);
    }
    if (text == null) return null;
    return JourneyWhisper(
      text: text,
      place: place,
      weather: weather,
      daypart: daypart,
      segmentIndex: segmentIndex,
      at: now,
    );
  }

  String _weatherFor(
    String routeId,
    NarrativeSegment? seg,
    double elevationM,
    int segmentIndex,
  ) {
    if (seg != null && seg.weatherPool.isNotEmpty) return seg.weatherPool.first;
    return catalog.dayparts.routeWeatherFor(elevationM) ?? '';
  }

  FirstPersonPool? _pickPool({
    required String weather,
    required String daypart,
    required double elevationM,
    required int month,
    required int segmentIndex,
    required int slot,
  }) {
    final List<FirstPersonPool> pools = catalog.dayparts.firstPersonPools;
    if (pools.isEmpty) return null;
    final String haystack = '$weather $daypart';
    final Map<String, int> scores = <String, int>{
      'snow': _score(haystack, const <String>['雪', '冰', '寒', '霜', '极地']),
      'rain': _score(haystack, const <String>['雨', '湿', '梅雨', '雾']),
      'wind': _score(haystack, const <String>['风']),
      'forest': _score(haystack, const <String>[
        '森林',
        '林',
        '竹',
        '树',
        '草甸',
        '牧场',
        '苔藓',
      ]),
      'ridge': _score(haystack, const <String>[
        '山脊',
        '山',
        '峰',
        '垭口',
        '高寒',
        '雪山',
        '云海',
      ]),
      'stream': _score(haystack, const <String>['溪', '河', '湖', '水', '瀑', '泉']),
      'morning': _score(haystack, const <String>['清晨', '晨', '早', '朝']),
      'night': _score(haystack, const <String>['夜', '星', '月', '暮', '晚']),
      'animal': _score(haystack, const <String>[
        '小动物',
        '松鼠',
        '鸟',
        '羊',
        '鹿',
        '蝶',
      ]),
    };
    String? bestKind;
    int bestScore = 0;
    for (final MapEntry<String, int> entry in scores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        bestKind = entry.key;
      }
    }
    if (bestKind != null) {
      for (final FirstPersonPool pool in pools) {
        if (pool.kind == bestKind && pool.lines.isNotEmpty) return pool;
      }
    }
    final int fallback =
        (segmentIndex + month + elevationM.round() + slot).abs() % pools.length;
    return pools[fallback];
  }

  int _score(String haystack, List<String> keywords) {
    int score = 0;
    for (final String keyword in keywords) {
      if (haystack.contains(keyword)) score += 1;
    }
    return score;
  }

  String? _pick(List<String> lines, int index, String? previousText) {
    if (lines.isEmpty) return null;
    final int start = index.abs() % lines.length;
    for (int i = 0; i < lines.length; i += 1) {
      final String candidate = lines[(start + i) % lines.length];
      if (candidate != previousText) return candidate;
    }
    return lines[start];
  }

  static String _shortPlace(String placeLabel) {
    final int cut = placeLabel.indexOf(' ');
    return cut > 0 ? placeLabel.substring(0, cut) : placeLabel;
  }
}
