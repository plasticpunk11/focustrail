import 'equality.dart';

/// 专注中「此刻在路上」的一条第一人称路途感受。
class JourneyWhisper {
  const JourneyWhisper({
    required this.text,
    required this.place,
    required this.weather,
    required this.daypart,
    required this.segmentIndex,
    required this.at,
  });

  final String text;
  final String place;
  final String weather;
  final String daypart;
  final int segmentIndex;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is JourneyWhisper &&
      other.text == text &&
      other.place == place &&
      other.weather == weather &&
      other.daypart == daypart &&
      other.segmentIndex == segmentIndex &&
      other.at == at;

  @override
  int get hashCode =>
      deepHash(<Object?>[text, place, weather, daypart, segmentIndex, at]);
}

/// 本次专注出现的路途感受日志（不连续重复；供「这一路」/ 手账 / 明信片消费）。
class JourneyWhisperLog {
  final List<JourneyWhisper> _entries = <JourneyWhisper>[];

  List<JourneyWhisper> get entries =>
      List<JourneyWhisper>.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  bool get isNotEmpty => _entries.isNotEmpty;

  /// 追加一条；与上一条文本相同则忽略（不连续重复）。
  void add(JourneyWhisper whisper) {
    if (_entries.isNotEmpty && _entries.last.text == whisper.text) return;
    _entries.add(whisper);
  }

  void clear() => _entries.clear();

  /// 最近 [count] 条（按出现顺序）。
  List<JourneyWhisper> recent(int count) {
    if (count <= 0) return const <JourneyWhisper>[];
    if (_entries.length <= count) {
      return List<JourneyWhisper>.unmodifiable(_entries);
    }
    return List<JourneyWhisper>.unmodifiable(
      _entries.sublist(_entries.length - count),
    );
  }
}
