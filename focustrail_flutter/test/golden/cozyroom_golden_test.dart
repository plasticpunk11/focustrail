@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/store/web_memory_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/sprite_catalog.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/collectibles_view.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/diary_view.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/wardrobe_view.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../helpers/catalog_fixture.dart';

const Size _surface = Size(390, 844);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TrailCatalog catalog = loadCatalogFromDisk();
  final Route route = catalog.routes.first;

  setUpAll(_loadAppFonts);

  testWidgets('CozyRoom 固定 idle 时间点', (WidgetTester tester) async {
    final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
    addTearDown(loader.dispose);
    final CozyRoomSpritePack sprites = (await tester.runAsync(loader.load))!;
    await _setSurface(tester);
    await tester.pumpWidget(
      _frame(
        RepaintBoundary(
          key: const ValueKey<String>('cozyroom-golden-idle'),
          child: CustomPaint(
            size: _surface,
            painter: CozyRoomScenePainter(sprites, idleBob: 0.12),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('cozyroom-golden-idle')),
      matchesGoldenFile('goldens/cozyroom_scene_idle.png'),
    );
  });

  testWidgets('CozyRoom 固定反馈弹跳时间点', (WidgetTester tester) async {
    final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
    addTearDown(loader.dispose);
    final CozyRoomSpritePack sprites = (await tester.runAsync(loader.load))!;
    await _setSurface(tester);
    await tester.pumpWidget(
      _frame(
        RepaintBoundary(
          key: const ValueKey<String>('cozyroom-golden-feedback'),
          child: CustomPaint(
            size: _surface,
            painter: CozyRoomScenePainter(
              sprites,
              animatingTargetId: 'wardrobe_main',
              feedbackLabel: '打开衣柜换装',
              bounceProgress: 0.42,
              idleBob: 0.08,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(const ValueKey<String>('cozyroom-golden-feedback')),
      matchesGoldenFile('goldens/cozyroom_scene_feedback.png'),
    );
  });

  testWidgets('衣柜页面', (WidgetTester tester) async {
    await _pumpPage(
      tester,
      const CozyWardrobeView(),
      'cozyroom-golden-wardrobe',
      catalog,
      route,
    );
    await expectLater(
      find.byKey(const ValueKey<String>('cozyroom-golden-wardrobe')),
      matchesGoldenFile('goldens/cozyroom_wardrobe.png'),
    );
  });

  testWidgets('收集品合并页面', (WidgetTester tester) async {
    await _pumpPage(
      tester,
      const CozyCollectiblesView(),
      'cozyroom-golden-collectibles',
      catalog,
      route,
    );
    await expectLater(
      find.byKey(const ValueKey<String>('cozyroom-golden-collectibles')),
      matchesGoldenFile('goldens/cozyroom_collectibles.png'),
    );
  });

  testWidgets('日记合并页面', (WidgetTester tester) async {
    await _pumpPage(
      tester,
      const CozyDiaryView(),
      'cozyroom-golden-diary',
      catalog,
      route,
    );
    await expectLater(
      find.byKey(const ValueKey<String>('cozyroom-golden-diary')),
      matchesGoldenFile('goldens/cozyroom_diary.png'),
    );
  });
}

Future<void> _pumpPage(
  WidgetTester tester,
  Widget page,
  String key,
  TrailCatalog catalog,
  Route route,
) async {
  await _setSurface(tester);
  final DateTime now = DateTime(2026, 11, 28, 10);
  final WebMemoryCozyRoomStore store = WebMemoryCozyRoomStore(clock: () => now);
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      cozyRoomStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(() => now),
      catalogProvider.overrideWith((ref) async => catalog),
      journalEntriesProvider.overrideWith(
        (ref) => Stream<List<JournalEntry>>.value(<JournalEntry>[
          JournalEntry(
            id: 'golden-trail',
            routeId: route.id,
            title: '山脊上的风',
            content: '走到山脊时，风把云雾吹开了一条缝。',
            mood: '沉静心流',
            weather: '晴朗微风',
            createdAt: DateTime(2026, 11, 28, 9).toIso8601String(),
          ),
        ]),
      ),
      souvenirIdsProvider.overrideWith(
        (ref) => Stream<Set<String>>.value(<String>{route.souvenir.id}),
      ),
      settingsProvider.overrideWith(
        (ref) => Stream<UserSettings>.value(
          UserSettings.defaults().copyWith(
            animationQuality: AnimationQuality.low,
          ),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() async {
    await store.ensureSeeded();
    await container.read(cozyProfileProvider.future);
    await container.read(cozyFurnitureProvider.future);
    await container.read(cozyUnlockedCollectibleIdsProvider.future);
    await container.read(cozyDiaryEntriesProvider.future);
    await container.read(journalEntriesProvider.future);
    await container.read(souvenirIdsProvider.future);
    await container.read(catalogProvider.future);
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const <Locale>[
          Locale('zh'),
          Locale('en'),
          Locale('ja'),
        ],
        theme: AppShadTheme.light,
        home: DesignTokensScope(
          tokens: DesignTokens.light,
          child: MediaQuery(
            data: const MediaQueryData(size: _surface),
            child: RepaintBoundary(key: ValueKey<String>(key), child: page),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _frame(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: Center(
      child: SizedBox(
        width: _surface.width,
        height: _surface.height,
        child: child,
      ),
    ),
  ),
);

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = _surface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _loadAppFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('PlusJakartaSans', <String>[
    'assets/fonts/PlusJakartaSans-Variable.ttf',
  ]);
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Subset.ttf']);
  await load('PlayfairDisplay', <String>[
    'assets/fonts/PlayfairDisplay-Variable.ttf',
    'assets/fonts/PlayfairDisplay-Italic-Variable.ttf',
  ]);
  await load('NotoSerifSC', <String>['assets/fonts/NotoSerifSC-Subset.ttf']);
  await load('JetBrainsMono', <String>[
    'assets/fonts/JetBrainsMono-Variable.ttf',
  ]);
}
