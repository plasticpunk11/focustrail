import 'package:flutter/foundation.dart' show immutable;

import '../../../../domain/models/journey_whisper.dart';
import '../../../../domain/models/narrative.dart';

/// 时间线日志中的一条「路途感受」。
///
/// 全部来自真实叙事资产（narrative_segments.json），不编造：
/// 时间 + 里程 + 天气·短地名 + 一句感受。
@immutable
class JourneyEntry {
  const JourneyEntry({
    required this.at,
    required this.walkedMeters,
    required this.weather,
    required this.place,
    required this.feeling,
  });

  final DateTime at;
  final double walkedMeters;
  final String weather;
  final String place;
  final String feeling;

  String get timeLabel =>
      '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';

  String get weatherPlace => '$weather · $place';
}

/// 微叙事状态：跨段检测 + 感受闪现 + 时间线日志（§3.9）。
///
/// 纯 UI 状态，不碰计时状态机。事件驱动：仅在跨越叙事段边界时触发一次，
/// 不轮询、不常驻。段索引复用 [NarrativeEngine.segmentIndexForProgress]
/// 的分档（0 / 25% / 55% / 85%）。
class JourneyFeelings {
  JourneyFeelings({required this.segments});

  final List<NarrativeSegment> segments;

  int _lastSegment = 0;
  final List<JourneyEntry> _entries = <JourneyEntry>[];
  final JourneyWhisperLog _whisperLog = JourneyWhisperLog();

  List<JourneyEntry> get entries => List<JourneyEntry>.unmodifiable(_entries);

  List<JourneyWhisper> get whispers => _whisperLog.entries;

  void addWhisper(JourneyWhisper whisper) => _whisperLog.add(whisper);

  /// 段索引分档（0 / 25% / 55% / 85%），与 NarrativeEngine
  /// .segmentIndexForProgress 保持一致（此处内联以避免依赖 catalog 实例）。
  static int _segmentIndex(double walkedMeters, double totalMeters) {
    final double ratio = totalMeters > 0 ? walkedMeters / totalMeters : 0;
    if (ratio < 0.25) return 0;
    if (ratio < 0.55) return 1;
    if (ratio < 0.85) return 2;
    return 3;
  }

  /// 恢复会话时用当前进度初始化基线，避免把已走过的段当成「刚跨过」。
  void seed(double walkedMeters, double totalMeters) {
    _lastSegment = _segmentIndex(walkedMeters, totalMeters);
  }

  /// 检测是否跨段。返回新段的感受条目（供 UI 闪现），未跨段返回 null。
  ///
  /// 首段（索引 0）在出发时不闪现——用户还没「走过」任何地方；
  /// 只有从 0→1、1→2、2→3 才算跨过一段。
  JourneyEntry? detect({
    required double walkedMeters,
    required double totalMeters,
    required DateTime now,
  }) {
    final int segment = _segmentIndex(walkedMeters, totalMeters);
    if (segment <= _lastSegment) return null;
    _lastSegment = segment;
    if (segment >= segments.length) return null;

    final NarrativeSegment seg = segments[segment];
    final String weather = seg.weatherPool.isEmpty ? '' : seg.weatherPool.first;
    final String place = _shortPlace(seg.placeLabel);
    final String feeling = seg.sensoryDetails.isEmpty
        ? ''
        : seg.sensoryDetails.first;
    final JourneyEntry entry = JourneyEntry(
      at: now,
      walkedMeters: walkedMeters,
      weather: weather,
      place: place,
      feeling: feeling,
    );
    _entries.add(entry);
    return entry;
  }

  /// 取短地名：全称（「过拉卡日 5060m 垭口」）在卡片里会截断，
  /// 只取第一个空格前的部分（「过拉卡日」）；无空格则原样返回。
  static String _shortPlace(String placeLabel) {
    final int cut = placeLabel.indexOf(' ');
    return cut > 0 ? placeLabel.substring(0, cut) : placeLabel;
  }
}
