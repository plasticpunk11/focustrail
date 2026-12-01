import '../models/enums.dart';
import '../models/terrain_profile.dart';

/// 地形段 → 各环境声部权重（0..1），覆盖全部 9 个声部。
class SoundscapeMapping {
  const SoundscapeMapping();

  Map<AmbientSoundChannel, double> weightsFor(
    TerrainSegment segment, {
    bool isNight = false,
    bool isRainy = false,
  }) {
    final Map<AmbientSoundChannel, double> w =
        <AmbientSoundChannel, double>{
          for (final AmbientSoundChannel c in AmbientSoundChannel.values) c: 0,
        };

    w[AmbientSoundChannel.wind] = w[AmbientSoundChannel.wind]! + 0.2;
    if (segment.tags.contains(TerrainTag.snow) || segment.meanEle >= 3500) {
      w[AmbientSoundChannel.wind] = w[AmbientSoundChannel.wind]! + 0.5;
      w[AmbientSoundChannel.snowwind] =
          w[AmbientSoundChannel.snowwind]! + 0.6;
    } else if (segment.tags.contains(TerrainTag.alpine) ||
        segment.meanEle >= 2500) {
      w[AmbientSoundChannel.wind] = w[AmbientSoundChannel.wind]! + 0.3;
      w[AmbientSoundChannel.snowwind] =
          w[AmbientSoundChannel.snowwind]! + 0.25;
    }
    if (segment.tags.contains(TerrainTag.pass)) {
      w[AmbientSoundChannel.wind] = w[AmbientSoundChannel.wind]! + 0.5;
      w[AmbientSoundChannel.snowwind] =
          w[AmbientSoundChannel.snowwind]! + 0.3;
    }

    if (segment.tags.contains(TerrainTag.creek)) {
      w[AmbientSoundChannel.stream] =
          w[AmbientSoundChannel.stream]! + 0.7;
    }

    if (segment.tags.contains(TerrainTag.forest) ||
        segment.tags.contains(TerrainTag.meadow)) {
      w[AmbientSoundChannel.leaves] =
          w[AmbientSoundChannel.leaves]! + 0.5;
      if (isNight) {
        w[AmbientSoundChannel.crickets] =
            w[AmbientSoundChannel.crickets]! + 0.5;
      } else {
        w[AmbientSoundChannel.birds] =
            w[AmbientSoundChannel.birds]! + 0.25;
      }
    }

    if (segment.tags.contains(TerrainTag.scree) || segment.slope > 0.05) {
      w[AmbientSoundChannel.footsteps] =
          w[AmbientSoundChannel.footsteps]! + 0.5;
    }

    if (segment.tags.contains(TerrainTag.camp)) {
      w[AmbientSoundChannel.campfire] =
          w[AmbientSoundChannel.campfire]! + 0.7;
      w[AmbientSoundChannel.wind] = w[AmbientSoundChannel.wind]! - 0.2;
    }
    if (segment.tags.contains(TerrainTag.village)) {
      w[AmbientSoundChannel.campfire] =
          w[AmbientSoundChannel.campfire]! + 0.4;
    }

    if (isRainy) {
      w[AmbientSoundChannel.rain] = w[AmbientSoundChannel.rain]! + 0.6;
      w[AmbientSoundChannel.birds] =
          (w[AmbientSoundChannel.birds]! - 0.2).clamp(0.0, 1.0);
    }

    return <AmbientSoundChannel, double>{
      for (final MapEntry<AmbientSoundChannel, double> e in w.entries)
        e.key: e.value.clamp(0.0, 1.0),
    };
  }
}