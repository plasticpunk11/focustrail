import '../../domain/models/roam_place.dart';
import '../../l10n/generated/app_localizations.dart';

/// 漫游地点的本地化策展文案（名称 / 英文名 / 区域 / 简介 / 标签 / 最佳时段）。
///
/// 首批 3 个地点按 id 查 ARB；未知地点（测试夹具/未来扩展）回退 `RoamPlace` 字段。
class RoamPlaceCopy {
  const RoamPlaceCopy({
    required this.name,
    required this.englishName,
    required this.region,
    required this.blurb,
    required this.tags,
    required this.bestTime,
  });

  final String name;
  final String englishName;
  final String region;
  final String blurb;
  final List<String> tags;
  final String bestTime;
}

RoamPlaceCopy roamPlaceCopy(AppLocalizations l10n, RoamPlace place) {
  switch (place.id) {
    case 'paris':
      return RoamPlaceCopy(
        name: l10n.roamPlaceParisName,
        englishName: l10n.roamPlaceParisEnglishName,
        region: l10n.roamPlaceParisRegion,
        blurb: l10n.roamPlaceParisBlurb,
        tags: _splitTags(l10n.roamPlaceParisTags),
        bestTime: l10n.roamPlaceParisBestTime,
      );
    case 'kyoto':
      return RoamPlaceCopy(
        name: l10n.roamPlaceKyotoName,
        englishName: l10n.roamPlaceKyotoEnglishName,
        region: l10n.roamPlaceKyotoRegion,
        blurb: l10n.roamPlaceKyotoBlurb,
        tags: _splitTags(l10n.roamPlaceKyotoTags),
        bestTime: l10n.roamPlaceKyotoBestTime,
      );
    case 'gulangyu':
      return RoamPlaceCopy(
        name: l10n.roamPlaceGulangyuName,
        englishName: l10n.roamPlaceGulangyuEnglishName,
        region: l10n.roamPlaceGulangyuRegion,
        blurb: l10n.roamPlaceGulangyuBlurb,
        tags: _splitTags(l10n.roamPlaceGulangyuTags),
        bestTime: l10n.roamPlaceGulangyuBestTime,
      );
    default:
      return RoamPlaceCopy(
        name: place.name,
        englishName: place.englishName,
        region: place.region,
        blurb: place.blurb,
        tags: place.tags,
        bestTime: place.bestTime,
      );
  }
}

List<String> _splitTags(String raw) => raw
    .split('·')
    .map((String part) => part.trim())
    .where((String part) => part.isNotEmpty)
    .toList(growable: false);
