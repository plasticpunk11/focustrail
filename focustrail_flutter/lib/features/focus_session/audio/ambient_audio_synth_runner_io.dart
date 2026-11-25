import 'dart:isolate';

import 'ambient_audio_synth.dart';

/// IO（移动端 / 测试 VM）：放到后台 isolate，避免首帧卡顿。
Future<AmbientPcmBundle> runAmbientSynth(AmbientAudioSynth synth) =>
    Isolate.run(synth.build);
