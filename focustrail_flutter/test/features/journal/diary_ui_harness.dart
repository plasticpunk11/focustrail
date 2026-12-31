import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_mock_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_feedback.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 日记 / 明信片 widget 测试夹具：完整目录（含 dayparts / 通用叙事）+
/// 漫游目录 + 可控 sessions / roamSessions，覆写 `diaryBookProvider` 的全部依赖。
///
/// 与 `diary_providers_test.dart` 同源，避免 widget 测试落到真实 stream provider。
TrailCatalog loadDiaryTestCatalog() {
  final Object? routes = jsonDecode(
    File('assets/data/routes.json').readAsStringSync(),
  );
  final Object? focusTags = jsonDecode(
    File('assets/data/focus_tags.json').readAsStringSync(),
  );
  final Object? narratives = jsonDecode(
    File('assets/data/narrative_segments.json').readAsStringSync(),
  );
  final Object? landmarks = jsonDecode(
    File('assets/data/trail_landmarks.json').readAsStringSync(),
  );
  final Object? dayparts = jsonDecode(
    File('assets/data/dayparts.json').readAsStringSync(),
  );
  final Object? generic = jsonDecode(
    File('assets/data/narrative_generic.json').readAsStringSync(),
  );
  return TrailCatalog.fromJson(
    routesJson: (routes! as List<dynamic>).cast<Object?>(),
    encountersJson: focusTags! as Map<String, dynamic>,
    narrativesJson: narratives! as Map<String, dynamic>,
    landmarksJson: landmarks! as Map<String, dynamic>,
    daypartsJson: dayparts! as Map<String, dynamic>,
    genericJson: generic! as Map<String, dynamic>,
  );
}

RoamCatalog loadDiaryTestRoamCatalog() {
  final List<Object?> raw =
      jsonDecode(File('assets/data/roam/places.json').readAsStringSync())
          as List<Object?>;
  final List<RoamPlace> places = raw
      .map(
        (Object? e) => RoamPlace.fromJson((e! as Map).cast<String, dynamic>()),
      )
      .toList(growable: false);
  return RoamCatalog(places: places, graphs: const <String, RoamGraph>{});
}

final TrailCatalog diaryTestCatalog = loadDiaryTestCatalog();
final RoamCatalog diaryTestRoamCatalog = loadDiaryTestRoamCatalog();

FocusSession diaryHike({
  required String id,
  String routeId = 'wugongshan-classic',
  required DateTime startedLocal,
  required DateTime endedLocal,
  double effectiveSeconds = 1800,
  double metersEarned = 4200,
  String? tagId,
}) => FocusSession(
  id: id,
  trekId: 'trek-$id',
  routeId: routeId,
  startedAt: startedLocal.toUtc().toIso8601String(),
  endedAt: endedLocal.toUtc().toIso8601String(),
  effectiveSeconds: effectiveSeconds,
  metersEarned: metersEarned,
  pauseSeconds: 0,
  distractSeconds: 0,
  distractCount: 0,
  convertRate: ConvertRate.rate100,
  tagId: tagId,
);

RoamSession diaryRoam({
  String id = 'roam-1',
  String placeId = 'kyoto',
  required DateTime startedLocal,
  required DateTime endedLocal,
  double effectiveSeconds = 1800,
  double distanceM = 2600,
  int durationMinutes = 30,
  List<RoamEncounter> encounters = const <RoamEncounter>[],
  String? sessionId,
}) => RoamSession(
  id: id,
  routeId: 'roam:$placeId:seed-a',
  placeId: placeId,
  seed: 'seed-a',
  startedAt: startedLocal.toUtc().toIso8601String(),
  endedAt: endedLocal.toUtc().toIso8601String(),
  distanceM: distanceM,
  effectiveSeconds: effectiveSeconds,
  durationMinutes: durationMinutes,
  timerMode: 'countdown',
  encounters: encounters,
  sessionId: sessionId,
);

FocusTag diaryTag({
  String id = 'tag-read',
  String name = '阅读',
  TagColorKey colorKey = TagColorKey.cobalt,
}) => FocusTag(
  id: id,
  name: name,
  iconKey: FocusTagIcon.book,
  colorKey: colorKey,
);

RoamEncounter diaryEncounter({
  String poiId = 'poi-cafe',
  String name = '街角咖啡',
  RoamPoiCategory category = RoamPoiCategory.cafe,
  double atM = 600,
}) => RoamEncounter(
  poiId: poiId,
  name: name,
  category: category,
  atM: atM,
  atSeconds: atM / 5,
  triggeredAt: DateTime.utc(2026, 12, 20, 9),
);

/// 覆盖 `diaryBookProvider` 全部依赖的容器。
ProviderContainer diaryTestContainer({
  List<FocusSession> sessions = const <FocusSession>[],
  List<RoamSession> roamSessions = const <RoamSession>[],
  Locale locale = const Locale('zh'),
  Future<TrailCatalog>? catalogFuture,
  Stream<List<FocusSession>>? sessionsStream,
  List<FocusTag> focusTags = const <FocusTag>[],
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      catalogLocaleProvider.overrideWithValue(locale),
      catalogProvider.overrideWith(
        (Ref ref) async =>
            catalogFuture != null ? await catalogFuture : diaryTestCatalog,
      ),
      sessionsProvider.overrideWith(
        (Ref ref) =>
            sessionsStream ?? Stream<List<FocusSession>>.value(sessions),
      ),
      roamSessionsProvider.overrideWith(
        (Ref ref) => Stream<List<RoamSession>>.value(roamSessions),
      ),
      roamCatalogProvider.overrideWith((Ref ref) async => diaryTestRoamCatalog),
      focusTagsProvider.overrideWith(
        (Ref ref) => Stream<List<FocusTag>>.value(focusTags),
      ),
      journalDevToolsEnabledProvider.overrideWithValue(false),
    ],
  );
  return container;
}

/// 等 `diaryBookProvider` 的三个异步依赖就绪后再同步读取。
///
/// `diaryBookProvider` 在 catalog 未加载或 sessions/roamSessions 尚无值时返回
/// `DiaryBook.empty`；测试若直接同步读取，需要先等这三个 provider 完成。
Future<void> settleDiaryProviders(ProviderContainer container) async {
  await container.read(catalogProvider.future);
  await container.read(sessionsProvider.future);
  await container.read(roamSessionsProvider.future);
}

/// 测试根：`DesignTokensScope` + `JournalFeedbackHost`（与 `journalTestApp` 一致，
/// 但不依赖 `journalStoreProvider`）。
Widget diaryTestShell({
  required ProviderContainer container,
  required Widget home,
  Locale locale = const Locale('zh'),
  Brightness brightness = Brightness.light,
}) {
  final theme = brightness == Brightness.dark
      ? AppShadTheme.dark
      : AppShadTheme.light;
  final tokens = brightness == Brightness.dark
      ? DesignTokens.dark
      : DesignTokens.light;
  AppFonts.applyLocale(locale);
  return UncontrolledProviderScope(
    container: container,
    child: ShadApp(
      locale: locale,
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => DesignTokensScope(
        tokens: tokens,
        child: JournalFeedbackHost(child: child ?? const SizedBox.shrink()),
      ),
      home: home,
    ),
  );
}
