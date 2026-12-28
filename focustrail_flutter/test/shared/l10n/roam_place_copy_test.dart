import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/l10n/roam_place_copy.dart';

import '../../support/roam_fixtures.dart';

void main() {
  test('13 个地点四语言文案齐全且标签按 · 拆分', () {
    final List<RoamPlace> places = loadRoamPlacesFromDisk();
    expect(places, hasLength(13));
    final List<Locale> locales = <Locale>[
      const Locale('zh'),
      const Locale('en'),
      const Locale('ja'),
      const Locale('zh', 'Hant'),
    ];
    for (final Locale locale in locales) {
      final AppLocalizations l10n = lookupAppLocalizations(locale);
      for (final RoamPlace place in places) {
        final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);
        expect(copy.name, isNotEmpty, reason: '${place.id} $locale name');
        expect(
          copy.englishName,
          isNotEmpty,
          reason: '${place.id} $locale englishName',
        );
        expect(copy.region, isNotEmpty, reason: '${place.id} $locale region');
        expect(copy.blurb, isNotEmpty, reason: '${place.id} $locale blurb');
        expect(copy.tags, isNotEmpty, reason: '${place.id} $locale tags');
        expect(
          copy.bestTime,
          isNotEmpty,
          reason: '${place.id} $locale bestTime',
        );
        expect(
          copy.tags.every((String tag) => tag.isNotEmpty),
          isTrue,
          reason: '${place.id} $locale tags split',
        );
      }
    }
  });
}
