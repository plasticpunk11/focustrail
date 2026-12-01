class CozyOutfitOption {
  const CozyOutfitOption({
    required this.id,
    required this.label,
    required this.primaryArgb,
    required this.secondaryArgb,
  });

  final String id;
  final String label;
  final int primaryArgb;
  final int secondaryArgb;
}

class CozyOutfit {
  const CozyOutfit({
    this.hatId = 'none',
    this.hairId = 'bob_brown',
    this.topColorId = 'coral',
    this.bottomColorId = 'denim',
  });

  final String hatId;
  final String hairId;
  final String topColorId;
  final String bottomColorId;
}
