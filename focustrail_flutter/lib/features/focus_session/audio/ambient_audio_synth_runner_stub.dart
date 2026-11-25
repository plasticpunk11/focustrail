import 'ambient_audio_synth.dart';

/// Web 预览没有独立 isolate 语义，直接合成（仅约数百毫秒，且不参与上架）。
Future<AmbientPcmBundle> runAmbientSynth(AmbientAudioSynth synth) async {
  await Future<void>.delayed(Duration.zero);
  return synth.build();
}
