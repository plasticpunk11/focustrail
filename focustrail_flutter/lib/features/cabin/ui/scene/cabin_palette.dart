import 'package:flutter/material.dart';

/// 基地昼夜双调色板。
///
/// 色值取自 Web `utils/baseSceneBuilder.ts` + `BaseDiorama3D` 的
/// 日光 / 星夜两套材质与天空渐变，保证扁平化后仍神似原场景。
@immutable
class CabinPalette {
  const CabinPalette({
    required this.isNight,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.wall,
    required this.wallShade,
    required this.trim,
    required this.plinth,
    required this.floorBase,
    required this.floorPlank,
    required this.floorGroove,
    required this.floorSheen,
    required this.rugBase,
    required this.rugAccent,
    required this.woodMain,
    required this.woodLight,
    required this.woodDark,
    required this.stone,
    required this.cream,
    required this.sage,
    required this.sageLight,
    required this.coral,
    required this.teal,
    required this.yellow,
    required this.brass,
    required this.ink,
    required this.skyTop,
    required this.skyMid,
    required this.skyBottom,
    required this.peakBack,
    required this.peakMid,
    required this.peakFront,
    required this.grass,
    required this.celestial,
    required this.star,
    required this.windowGlow,
    required this.lampGlow,
    required this.fireGlow,
    required this.curtain,
    required this.photoSky,
  });

  final bool isNight;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color wall;
  final Color wallShade;
  final Color trim;
  final Color plinth;
  final Color floorBase;
  final Color floorPlank;
  final Color floorGroove;
  final Color floorSheen;
  final Color rugBase;
  final Color rugAccent;
  final Color woodMain;
  final Color woodLight;
  final Color woodDark;
  final Color stone;
  final Color cream;
  final Color sage;
  final Color sageLight;
  final Color coral;
  final Color teal;
  final Color yellow;
  final Color brass;
  final Color ink;
  final Color skyTop;
  final Color skyMid;
  final Color skyBottom;
  final Color peakBack;
  final Color peakMid;
  final Color peakFront;
  final Color grass;
  final Color celestial;
  final Color star;
  final Color windowGlow;
  final Color lampGlow;
  final Color fireGlow;
  final Color curtain;
  final List<Color> photoSky;

  static const CabinPalette day = CabinPalette(
    isNight: false,
    backgroundTop: Color(0xFFF7F1E6),
    backgroundBottom: Color(0xFFEADFCB),
    wall: Color(0xFFF4ECDD),
    wallShade: Color(0xFFE7DCC8),
    trim: Color(0xFFE5D7BE),
    plinth: Color(0xFFD9C6A7),
    floorBase: Color(0xFFDFB989),
    floorPlank: Color(0xFFE6C696),
    floorGroove: Color(0x338C6036),
    floorSheen: Color(0x33FFF1C9),
    rugBase: Color(0xFF588991),
    rugAccent: Color(0xFFCBE0DF),
    woodMain: Color(0xFFCE9056),
    woodLight: Color(0xFFE5B47E),
    woodDark: Color(0xFF8F5B34),
    stone: Color(0xFFC8C0B4),
    cream: Color(0xFFFAF3E5),
    sage: Color(0xFF7D9E54),
    sageLight: Color(0xFFA1BD66),
    coral: Color(0xFFE07458),
    teal: Color(0xFF4CA3B2),
    yellow: Color(0xFFF4C443),
    brass: Color(0xFFD9A84E),
    ink: Color(0xFF262932),
    skyTop: Color(0xFF78C3EE),
    skyMid: Color(0xFFBCE4FA),
    skyBottom: Color(0xFFEAF7FF),
    peakBack: Color(0xFF86AAB8),
    peakMid: Color(0xFF6C92A4),
    peakFront: Color(0xFF9AB8C4),
    grass: Color(0xFF7FA35C),
    celestial: Color(0xFFFFE27A),
    star: Color(0xFFFFF5D4),
    windowGlow: Color(0x38FFF1C9),
    lampGlow: Color(0x40FFD284),
    fireGlow: Color(0x55FF8E3C),
    curtain: Color(0xFF4CA3B2),
    photoSky: <Color>[
      Color(0xFF87C5DF),
      Color(0xFFF2A57C),
      Color(0xFF79A896),
      Color(0xFF5A78A8),
    ],
  );

  static const CabinPalette night = CabinPalette(
    isNight: true,
    backgroundTop: Color(0xFF1B2233),
    backgroundBottom: Color(0xFF101521),
    wall: Color(0xFF2B3242),
    wallShade: Color(0xFF232939),
    trim: Color(0xFF3B4459),
    plinth: Color(0xFF1C212D),
    floorBase: Color(0xFF6B4F36),
    floorPlank: Color(0xFF75583E),
    floorGroove: Color(0x551C120A),
    floorSheen: Color(0x1F6F94D8),
    rugBase: Color(0xFF344754),
    rugAccent: Color(0xFF6E8C96),
    woodMain: Color(0xFF875F3F),
    woodLight: Color(0xFFA57852),
    woodDark: Color(0xFF523826),
    stone: Color(0xFF5D667A),
    cream: Color(0xFFD2D7E2),
    sage: Color(0xFF5A7A42),
    sageLight: Color(0xFF759654),
    coral: Color(0xFFE07458),
    teal: Color(0xFF4CA3B2),
    yellow: Color(0xFFF4C443),
    brass: Color(0xFFD9A84E),
    ink: Color(0xFF161A24),
    skyTop: Color(0xFF0C1428),
    skyMid: Color(0xFF192A4A),
    skyBottom: Color(0xFF2A3D61),
    peakBack: Color(0xFF2A3B5C),
    peakMid: Color(0xFF22304D),
    peakFront: Color(0xFF314568),
    grass: Color(0xFF2D4842),
    celestial: Color(0xFFF7EBC0),
    star: Color(0xFFFFF5D4),
    windowGlow: Color(0x1F6F94D8),
    lampGlow: Color(0x66FFD284),
    fireGlow: Color(0x66FF8E3C),
    curtain: Color(0xFF3E7E8C),
    photoSky: <Color>[
      Color(0xFF4E6A82),
      Color(0xFF8A5B4C),
      Color(0xFF4E6E62),
      Color(0xFF3E5478),
    ],
  );

  static CabinPalette of({required bool isNight}) => isNight ? night : day;
}
