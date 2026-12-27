import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/journey_whisper.dart';
import 'package:focustrail_flutter/features/focus_session/controller/focus_session_controller.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_presentation.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_sheet.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/catalog_fixture.dart';

Widget _wrap(Widget child) => ShadApp(
  locale: const Locale('zh'),
  theme: AppShadTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (BuildContext context, Widget? inner) => DesignTokensScope(
    tokens: DesignTokens.light,
    child: inner ?? const SizedBox.shrink(),
  ),
  home: child,
);

FocusSessionState _state({
  double effectiveSeconds = 0,
  double sessionMeters = 0,
  bool isPaused = false,
}) => FocusSessionState(
  effectiveSeconds: effectiveSeconds,
  sessionMeters: sessionMeters,
  pauseSeconds: 0,
  distractSeconds: 0,
  distractCount: 0,
  isPaused: isPaused,
  targetReached: false,
  overtimeAccepted: false,
  speedMultiplier: 1,
  ambientMix: const AmbientMixLevels(),
  soundMuted: false,
  tagName: '深度工作',
  pomodoroActive: false,
  pomodoroBreak: false,
  pomodoroPhaseLabel: '',
  pomodoroRemainingSeconds: 0,
  pomodoroRound: 0,
  pomodoroCycles: 0,
);

const DepartureConfig _config = DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 1,
);

void main() {
  final TrailCatalog catalog = loadFullCatalogFromDisk();
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('zh'));
  final DateTime now = DateTime(2026, 1, 15, 10, 30);

  FocusSessionPresentation presentation({
    double effectiveSeconds = 0,
    double sessionMeters = 0,
    bool isPaused = false,
    JourneyWhisper? previous,
  }) => FocusSessionPresentation.from(
    route: catalog.requireRoute('wugongshan-classic'),
    catalog: catalog,
    state: _state(
      effectiveSeconds: effectiveSeconds,
      sessionMeters: sessionMeters,
      isPaused: isPaused,
    ),
    treks: const [],
    config: _config,
    isParty: false,
    l10n: l10n,
    now: now,
    previousWhisper: previous,
  );

  test('专注页派生第一人称路途感受（路线专属优先）', () {
    final FocusSessionPresentation p = presentation();
    expect(p.journeyWhisper, isNotNull);
    expect(p.journeyWhisper!.text, isNotEmpty);
    expect(p.journeyWhisper!.segmentIndex, 0);
    expect(p.journeyWhisper!.place, '龙山村竹林石阶');
  });

  test('暂停时保留最后一条', () {
    final FocusSessionPresentation first = presentation();
    final JourneyWhisper previous = first.journeyWhisper!;
    final FocusSessionPresentation paused = presentation(
      effectiveSeconds: 120,
      isPaused: true,
      previous: previous,
    );
    expect(paused.journeyWhisper, previous);
  });

  test('不同槽位换句且不连续重复', () {
    final FocusSessionPresentation first = presentation();
    final FocusSessionPresentation next = presentation(
      effectiveSeconds: 40,
      previous: first.journeyWhisper,
    );
    expect(next.journeyWhisper, isNotNull);
    expect(next.journeyWhisper!.text, isNot(first.journeyWhisper!.text));
  });

  testWidgets('底部 whisper 槽渲染两行文本', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        FocusSessionSheet(
          taskLine: '深度工作 · 倒计时 25 分钟',
          timerText: '25:00',
          whisper: '我看见一只小松鼠从石阶边窜过。',
          progressPct: 0,
          sessionMeters: 0,
          remainingMeters: 24600,
          paused: false,
          onTogglePause: () {},
          onEnd: () {},
          bottomInset: 0,
          tokens: DesignTokens.light,
        ),
      ),
    );
    expect(find.text('我看见一只小松鼠从石阶边窜过。'), findsOneWidget);
  });
}
