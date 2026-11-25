import 'ambient_audio_synth.dart';
import 'ambient_audio_synth_runner_stub.dart'
    if (dart.library.io) 'ambient_audio_synth_runner_io.dart';

/// 在后台 isolate 合成（IO 平台）；Web 预览退化为同步合成。
Future<AmbientPcmBundle> synthesizeAmbientPcmAsync({
  AmbientAudioSynth synth = const AmbientAudioSynth(),
}) => runAmbientSynth(synth);
