import '../models/departure_config.dart';
import '../models/enums.dart';
import '../models/terrain_profile.dart';
import 'soundscape_mapping.dart';

/// 声景导演：把「沿线里程 + 阶段 + 天气/时段」转成目标混音，并负责防抖。
///
/// - 首次立即输出；同段内目标差异小于 [epsilon] 不切换；
/// - 跨段需越过 [hysteresisKm] 的滞回区且满足 [minDwell] 最小驻留；
/// - 进入休息返回营地篝火向量；离开休息立即恢复路况声景。
class SoundscapeDirector {
  SoundscapeDirector({
    this.mapping = const SoundscapeMapping(),
    this.minDwell = const Duration(seconds: 20),
    this.hysteresisKm = 0.05,
    this.epsilon = 0.08,
  });

  final SoundscapeMapping mapping;
  final Duration minDwell;
  final double hysteresisKm;
  final double epsilon;

  Map<AmbientSoundChannel, double>? _applied;
  DateTime? _lastApplyAt;
  bool? _lastBreak;
  int? _lastSegmentIndex;

  /// 返回需要应用的新混音；无需切换时返回 null。
  AmbientMixLevels? evaluate({
    required List<TerrainSegment> profile,
    required double meters,
    required bool isBreak,
    required DateTime now,
    bool isNight = false,
    bool isRainy = false,
  }) {
    if (isBreak) {
      final Map<AmbientSoundChannel, double> rest = _restWeights();
      if (_lastBreak == true && _diff(_applied, rest) < epsilon) return null;
      _commit(rest, now, true, null);
      return _toMix(rest);
    }

    final int index = _segmentIndex(profile, meters / 1000);
    if (index < 0) return null;
    final TerrainSegment segment = profile[index];
    final Map<AmbientSoundChannel, double> target = mapping.weightsFor(
      segment,
      isNight: isNight,
      isRainy: isRainy,
    );

    if (_applied == null) {
      _commit(target, now, false, index);
      return _toMix(target);
    }

    final bool fromBreak = _lastBreak == true;
    if (fromBreak) {
      _commit(target, now, false, index);
      return _toMix(target);
    }

    final bool segmentChanged = index != _lastSegmentIndex;
    if (segmentChanged && segment.startKm > 0) {
      if (meters / 1000 < segment.startKm + hysteresisKm) return null;
    }
    if (_diff(_applied, target) < epsilon) return null;
    if (_lastApplyAt != null && now.difference(_lastApplyAt!) < minDwell) {
      return null;
    }

    _commit(target, now, false, index);
    return _toMix(target);
  }

  void reset() {
    _applied = null;
    _lastApplyAt = null;
    _lastBreak = null;
    _lastSegmentIndex = null;
  }

  int _segmentIndex(List<TerrainSegment> profile, double km) {
    if (profile.isEmpty) return -1;
    for (int i = 0; i < profile.length; i += 1) {
      if (profile[i].containsKm(km)) return i;
    }
    if (km <= profile.first.startKm) return 0;
    return profile.length - 1;
  }

  Map<AmbientSoundChannel, double> _restWeights() {
    final Map<AmbientSoundChannel, double> w =
        <AmbientSoundChannel, double>{
          for (final AmbientSoundChannel c in AmbientSoundChannel.values) c: 0,
        };
    w[AmbientSoundChannel.campfire] = 0.8;
    w[AmbientSoundChannel.wind] = 0.2;
    return w;
  }

  double _diff(
    Map<AmbientSoundChannel, double>? a,
    Map<AmbientSoundChannel, double> b,
  ) {
    if (a == null) return 1;
    double max = 0;
    for (final AmbientSoundChannel c in AmbientSoundChannel.values) {
      final double d = ((a[c] ?? 0) - (b[c] ?? 0)).abs();
      if (d > max) max = d;
    }
    return max;
  }

  void _commit(
    Map<AmbientSoundChannel, double> weights,
    DateTime now,
    bool isBreak,
    int? segmentIndex,
  ) {
    _applied = Map<AmbientSoundChannel, double>.of(weights);
    _lastApplyAt = now;
    _lastBreak = isBreak;
    _lastSegmentIndex = segmentIndex;
  }

  AmbientMixLevels _toMix(Map<AmbientSoundChannel, double> w) =>
      AmbientMixLevels(
        wind: w[AmbientSoundChannel.wind] ?? 0,
        stream: w[AmbientSoundChannel.stream] ?? 0,
        campfire: w[AmbientSoundChannel.campfire] ?? 0,
        rain: w[AmbientSoundChannel.rain] ?? 0,
        birds: w[AmbientSoundChannel.birds] ?? 0,
        footsteps: w[AmbientSoundChannel.footsteps] ?? 0,
        leaves: w[AmbientSoundChannel.leaves] ?? 0,
      );
}