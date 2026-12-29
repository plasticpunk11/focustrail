import 'package:flutter_scene/build_hooks.dart';
import 'package:hooks/hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    buildTextures(
      buildInput: input,
      buildOutput: output,
      textures: [
        'assets/globe/earth_day_2k.webp',
        'assets/globe/earth_day_4k.webp',
        'assets/globe/earth_night_2k.jpg',
        'assets/globe/earth_night_4k.jpg',
        'assets/globe/earth_normal_2k.png',
        'assets/globe/earth_data_2k.png',
        'assets/globe/earth_dark_2k.jpg',
      ],
      contents: {
        'assets/globe/earth_normal_2k.png': TextureContent.normal,
        'assets/globe/earth_data_2k.png': TextureContent.data,
      },
    );
    buildScenes(buildInput: input, buildOutput: output);
    await buildMaterials(buildInput: input, buildOutput: output);
  });
}
