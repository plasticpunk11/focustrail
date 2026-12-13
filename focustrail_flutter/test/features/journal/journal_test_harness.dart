import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_feedback.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/journal_memory_store.dart';

TrailCatalog? _catalog;

TrailCatalog journalTestCatalog() => _catalog ??= loadCatalogFromDisk();

List<Override> journalProviderOverrides(
  MemoryJournalStore store, {
  List<FocusSession> sessions = const <FocusSession>[],
}) => <Override>[
  journalStoreProvider.overrideWithValue(store),
  catalogLocaleProvider.overrideWithValue(const Locale('zh')),
  catalogProvider.overrideWith((Ref ref) async => journalTestCatalog()),
  sessionsProvider.overrideWith(
    (Ref ref) => Stream<List<FocusSession>>.value(sessions),
  ),
];

Widget journalTestApp(
  ProviderContainer container,
  Widget home, {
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

Future<void> setJournalSurface(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScaler.scale(1);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
