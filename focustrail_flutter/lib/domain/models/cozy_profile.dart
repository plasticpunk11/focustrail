class CozyProfile {
  const CozyProfile({
    this.id = 1,
    this.coins = 2400,
    this.hatId = 'none',
    this.hairId = 'bob_brown',
    this.topColorId = 'coral',
    this.bottomColorId = 'denim',
    this.unopenedChests = 3,
    this.lastDailyBonusDate,
    this.seedVersion = 1,
  });

  final int id;
  final int coins;
  final String hatId;
  final String hairId;
  final String topColorId;
  final String bottomColorId;
  final int unopenedChests;
  final String? lastDailyBonusDate;
  final int seedVersion;

  CozyProfile copyWith({
    int? coins,
    String? hatId,
    String? hairId,
    String? topColorId,
    String? bottomColorId,
    int? unopenedChests,
    String? lastDailyBonusDate,
    bool clearLastDailyBonusDate = false,
    int? seedVersion,
  }) => CozyProfile(
    id: id,
    coins: coins ?? this.coins,
    hatId: hatId ?? this.hatId,
    hairId: hairId ?? this.hairId,
    topColorId: topColorId ?? this.topColorId,
    bottomColorId: bottomColorId ?? this.bottomColorId,
    unopenedChests: unopenedChests ?? this.unopenedChests,
    lastDailyBonusDate: clearLastDailyBonusDate
        ? null
        : (lastDailyBonusDate ?? this.lastDailyBonusDate),
    seedVersion: seedVersion ?? this.seedVersion,
  );
}
