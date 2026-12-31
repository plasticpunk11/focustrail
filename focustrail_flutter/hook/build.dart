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
        'assets/globe/earth_normal_1k.png',
        'assets/globe/earth_data_2k.png',
        'assets/globe/earth_data_1k.png',
        'assets/globe/earth_dark_2k.jpg',
        'assets/globe/earth_dark_1k.jpg',
        // 2.2：烘焙云场贴图（R=cumulus、G=cirrus；线性数据，不做 sRGB 解码）。
        'assets/globe/cloud_field_2k.png',
        // 2.1：烘焙深空静态色场（sRGB 编码的线性色，按 color 做 sRGB 加权 mip）。
        'assets/globe/space_field_1k.png',
      ],
      contents: {
        'assets/globe/earth_normal_2k.png': TextureContent.normal,
        'assets/globe/earth_normal_1k.png': TextureContent.normal,
        'assets/globe/earth_data_2k.png': TextureContent.data,
        'assets/globe/earth_data_1k.png': TextureContent.data,
        'assets/globe/cloud_field_2k.png': TextureContent.data,
        'assets/globe/space_field_1k.png': TextureContent.color,
      },
    );
    buildScenes(buildInput: input, buildOutput: output);
    await buildMaterials(buildInput: input, buildOutput: output);
    // B6：暗角改用 scene3d 内置 ResolvePass（按参考角落值标定 intensity），
    // 不再编译独立的全屏 PostEffect。
  });
}
