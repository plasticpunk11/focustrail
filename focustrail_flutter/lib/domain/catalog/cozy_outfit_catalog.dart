import '../models/cozy_outfit.dart';

/// 装扮目录：只保留稳定 id 与配色。
///
/// 展示名在 UI 层按 id 查 ARB（见 `features/cozyroom/ui/cozy_catalog_l10n.dart`，
/// 多语言计划 D1/D6）。
const List<CozyOutfitOption> cozyHats = <CozyOutfitOption>[
  CozyOutfitOption(
    id: 'none',
    primaryArgb: 0xFFE2E8F0,
    secondaryArgb: 0xFFE2E8F0,
  ),
  CozyOutfitOption(
    id: 'beanie_coral',
    primaryArgb: 0xFFEA580C,
    secondaryArgb: 0xFFC2410C,
  ),
  CozyOutfitOption(
    id: 'cap_sky',
    primaryArgb: 0xFF38BDF8,
    secondaryArgb: 0xFF0284C7,
  ),
  CozyOutfitOption(
    id: 'crown_gold',
    primaryArgb: 0xFFFBBF24,
    secondaryArgb: 0xFFD97706,
  ),
  CozyOutfitOption(
    id: 'beret_mint',
    primaryArgb: 0xFF34D399,
    secondaryArgb: 0xFF059669,
  ),
];
const List<CozyOutfitOption> cozyHairs = <CozyOutfitOption>[
  CozyOutfitOption(
    id: 'bob_brown',
    primaryArgb: 0xFF6B4423,
    secondaryArgb: 0xFF6B4423,
  ),
  CozyOutfitOption(
    id: 'sunny_blonde',
    primaryArgb: 0xFFF59E0B,
    secondaryArgb: 0xFFF59E0B,
  ),
  CozyOutfitOption(
    id: 'ink_black',
    primaryArgb: 0xFF1E293B,
    secondaryArgb: 0xFF1E293B,
  ),
  CozyOutfitOption(
    id: 'berry_pink',
    primaryArgb: 0xFFF472B6,
    secondaryArgb: 0xFFF472B6,
  ),
];
const List<CozyOutfitOption> cozyTops = <CozyOutfitOption>[
  CozyOutfitOption(
    id: 'coral',
    primaryArgb: 0xFFEA580C,
    secondaryArgb: 0xFFC2410C,
  ),
  CozyOutfitOption(
    id: 'sky',
    primaryArgb: 0xFF38BDF8,
    secondaryArgb: 0xFF0284C7,
  ),
  CozyOutfitOption(
    id: 'sunny',
    primaryArgb: 0xFFFBBF24,
    secondaryArgb: 0xFFD97706,
  ),
  CozyOutfitOption(
    id: 'mint',
    primaryArgb: 0xFF34D399,
    secondaryArgb: 0xFF059669,
  ),
  CozyOutfitOption(
    id: 'lavender',
    primaryArgb: 0xFFA78BFA,
    secondaryArgb: 0xFF7C3AED,
  ),
];
const List<CozyOutfitOption> cozyBottoms = <CozyOutfitOption>[
  CozyOutfitOption(
    id: 'denim',
    primaryArgb: 0xFF2563EB,
    secondaryArgb: 0xFF1D4ED8,
  ),
  CozyOutfitOption(
    id: 'charcoal',
    primaryArgb: 0xFF334155,
    secondaryArgb: 0xFF1E293B,
  ),
  CozyOutfitOption(
    id: 'khaki',
    primaryArgb: 0xFFD97706,
    secondaryArgb: 0xFFB45309,
  ),
  CozyOutfitOption(
    id: 'cream',
    primaryArgb: 0xFFE2E8F0,
    secondaryArgb: 0xFFCBD5E1,
  ),
];
