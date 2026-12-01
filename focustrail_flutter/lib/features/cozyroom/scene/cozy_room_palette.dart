import 'dart:ui';

/// CozyRoom 场景固定色板，不读取 FocusTrail 的明暗主题 token。
abstract final class CozyRoomPalette {
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color inkPrimary = Color(0xFF1E293B);
  static const Color shadow = Color(0x220F172A);
  static const Color characterShadow = Color(0x280F172A);
  static const Color skin = Color(0xFFFDE4CF);
  static const Color skinRight = Color(0xFFEBC6AE);
  static const Color skinTop = Color(0xFFFFF2E8);
  static const Color hair = Color(0xFF6B4423);
  static const Color top = Color(0xFFEA580C);
  static const Color topSecondary = Color(0xFFC2410C);
  static const Color bottom = Color(0xFF2563EB);
  static const Color bottomRight = Color(0xFF1D4ED8);
  static const Color cheek = Color(0xFFFCA5A5);
  static const Color floorGlowCenter = Color(0x44FDE047);
  static const Color floorGlowMiddle = Color(0x14FEF08A);
  static const Color lampGlowCenter = Color(0x50FDE047);
  static const Color lampGlowMiddle = Color(0x18FEF08A);
}
