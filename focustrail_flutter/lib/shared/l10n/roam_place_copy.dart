import '../../domain/models/roam_place.dart';
import '../../l10n/generated/app_localizations.dart';

/// 漫游地点的本地化策展文案（名称 / 英文名 / 区域 / 简介 / 标签 / 最佳时段）。
///
/// 13 个策展地点按 id 查 ARB；未知地点（测试夹具/未来扩展）回退 `RoamPlace` 字段。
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
    case 'matera':
      return RoamPlaceCopy(
        name: l10n.roamPlaceMateraName,
        englishName: l10n.roamPlaceMateraEnglishName,
        region: l10n.roamPlaceMateraRegion,
        blurb: l10n.roamPlaceMateraBlurb,
        tags: _splitTags(l10n.roamPlaceMateraTags),
        bestTime: l10n.roamPlaceMateraBestTime,
      );
    case 'cesky-krumlov':
      return RoamPlaceCopy(
        name: l10n.roamPlaceCeskyKrumlovName,
        englishName: l10n.roamPlaceCeskyKrumlovEnglishName,
        region: l10n.roamPlaceCeskyKrumlovRegion,
        blurb: l10n.roamPlaceCeskyKrumlovBlurb,
        tags: _splitTags(l10n.roamPlaceCeskyKrumlovTags),
        bestTime: l10n.roamPlaceCeskyKrumlovBestTime,
      );
    case 'tbilisi':
      return RoamPlaceCopy(
        name: l10n.roamPlaceTbilisiName,
        englishName: l10n.roamPlaceTbilisiEnglishName,
        region: l10n.roamPlaceTbilisiRegion,
        blurb: l10n.roamPlaceTbilisiBlurb,
        tags: _splitTags(l10n.roamPlaceTbilisiTags),
        bestTime: l10n.roamPlaceTbilisiBestTime,
      );
    case 'hoi-an':
      return RoamPlaceCopy(
        name: l10n.roamPlaceHoiAnName,
        englishName: l10n.roamPlaceHoiAnEnglishName,
        region: l10n.roamPlaceHoiAnRegion,
        blurb: l10n.roamPlaceHoiAnBlurb,
        tags: _splitTags(l10n.roamPlaceHoiAnTags),
        bestTime: l10n.roamPlaceHoiAnBestTime,
      );
    case 'old-havana':
      return RoamPlaceCopy(
        name: l10n.roamPlaceOldHavanaName,
        englishName: l10n.roamPlaceOldHavanaEnglishName,
        region: l10n.roamPlaceOldHavanaRegion,
        blurb: l10n.roamPlaceOldHavanaBlurb,
        tags: _splitTags(l10n.roamPlaceOldHavanaTags),
        bestTime: l10n.roamPlaceOldHavanaBestTime,
      );
    case 'chefchaouen':
      return RoamPlaceCopy(
        name: l10n.roamPlaceChefchaouenName,
        englishName: l10n.roamPlaceChefchaouenEnglishName,
        region: l10n.roamPlaceChefchaouenRegion,
        blurb: l10n.roamPlaceChefchaouenBlurb,
        tags: _splitTags(l10n.roamPlaceChefchaouenTags),
        bestTime: l10n.roamPlaceChefchaouenBestTime,
      );
    case 'bo-kaap':
      return RoamPlaceCopy(
        name: l10n.roamPlaceBoKaapName,
        englishName: l10n.roamPlaceBoKaapEnglishName,
        region: l10n.roamPlaceBoKaapRegion,
        blurb: l10n.roamPlaceBoKaapBlurb,
        tags: _splitTags(l10n.roamPlaceBoKaapTags),
        bestTime: l10n.roamPlaceBoKaapBestTime,
      );
    case 'kanazawa':
      return RoamPlaceCopy(
        name: l10n.roamPlaceKanazawaName,
        englishName: l10n.roamPlaceKanazawaEnglishName,
        region: l10n.roamPlaceKanazawaRegion,
        blurb: l10n.roamPlaceKanazawaBlurb,
        tags: _splitTags(l10n.roamPlaceKanazawaTags),
        bestTime: l10n.roamPlaceKanazawaBestTime,
      );
    case 'luang-prabang':
      return RoamPlaceCopy(
        name: l10n.roamPlaceLuangPrabangName,
        englishName: l10n.roamPlaceLuangPrabangEnglishName,
        region: l10n.roamPlaceLuangPrabangRegion,
        blurb: l10n.roamPlaceLuangPrabangBlurb,
        tags: _splitTags(l10n.roamPlaceLuangPrabangTags),
        bestTime: l10n.roamPlaceLuangPrabangBestTime,
      );
    case 'valparaiso':
      return RoamPlaceCopy(
        name: l10n.roamPlaceValparaisoName,
        englishName: l10n.roamPlaceValparaisoEnglishName,
        region: l10n.roamPlaceValparaisoRegion,
        blurb: l10n.roamPlaceValparaisoBlurb,
        tags: _splitTags(l10n.roamPlaceValparaisoTags),
        bestTime: l10n.roamPlaceValparaisoBestTime,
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
