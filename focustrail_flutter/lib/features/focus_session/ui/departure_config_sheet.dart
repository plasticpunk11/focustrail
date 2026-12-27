import 'dart:async';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/services/pending_schedule_departure.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/view_swap.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/future_letter.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import 'widgets/departure/departure_future_letter_sheet.dart';
import 'widgets/departure/departure_shared.dart';
import 'widgets/departure/departure_tag_section.dart';
import 'widgets/departure/departure_timer_step.dart';
import 'widgets/departure/departure_wizard_controls.dart';

class DepartureConfigSheet extends ConsumerStatefulWidget {
  const DepartureConfigSheet({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<DepartureConfigSheet> createState() =>
      _DepartureConfigSheetState();
}

class _DepartureConfigSheetState extends ConsumerState<DepartureConfigSheet> {
  final TextEditingController _newTagController = TextEditingController();

  Timer? _countdownTimer;
  int? _countdown;
  TimerMode? _timerMode;
  String? _tagId;
  String? _planOccurrenceId;
  int _durationMinutes = 45;
  int _pomoPeriod = 25;
  bool? _focusModeSync;
  int _speedMultiplier = 1;
  bool _addingTag = false;
  bool _launching = false;

  int _step = 0;
  int _stepDirection = 0;
  bool _devExpanded = false;

  @override
  void initState() {
    super.initState();
    final PendingScheduleDeparture? pending = ref.read(
      pendingScheduleDepartureProvider,
    );
    if (pending != null) {
      ref.read(pendingScheduleDepartureProvider.notifier).state = null;
      if (pending.isFresh(DateTime.now())) {
        _durationMinutes = pending.durationMinutes.clamp(5, 240).toInt();
        _tagId = pending.tagId;
        _planOccurrenceId = pending.planOccurrenceId;
        // 带时长出发默认用倒计时，保证预填时长可见、可直接出发。
        _timerMode = TimerMode.countdown;
      }
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _newTagController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_step >= 1) return;
    setState(() {
      _stepDirection = 1;
      _step += 1;
    });
  }

  void _goBack() {
    if (_step <= 0) return;
    setState(() {
      _stepDirection = -1;
      _step -= 1;
    });
  }

  UserSettings get _settings =>
      ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();

  TimerMode get _mode =>
      _timerMode ??
      ref.read(appStateProvider).valueOrNull?.lastTimerMode ??
      TimerMode.countdown;

  bool get _sync => _focusModeSync ?? _settings.focusModeSync;

  List<FocusTag> get _tags => ref.watch(selectableFocusTagsProvider);

  String get _selectedTagId {
    final String? last =
        _tagId ?? ref.read(appStateProvider).valueOrNull?.lastTagId;
    for (final FocusTag tag in _tags) {
      if (tag.id == last) return tag.id;
    }
    return _tags.isEmpty ? 'tag-work' : _tags.first.id;
  }

  void _selectTimerMode(TimerMode mode) => setState(() => _timerMode = mode);

  Future<void> _createTag() async {
    final String clean = _newTagController.text.trim();
    if (clean.isEmpty) return;
    final FocusTag created = await ref
        .read(focusStoreProvider)
        .addFocusTag(clean);
    if (!mounted) return;
    setState(() {
      _tagId = created.id;
      _addingTag = false;
      _newTagController.clear();
    });
  }

  Future<void> _deleteTag(FocusTag tag) async {
    await ref.read(focusStoreProvider).deleteFocusTag(tag.id);
    if (!mounted) return;
    if (_selectedTagId == tag.id) {
      final List<FocusTag> remaining = _tags
          .where((FocusTag t) => t.id != tag.id)
          .toList(growable: false);
      setState(() {
        _tagId = remaining.isEmpty ? 'tag-work' : remaining.first.id;
      });
    }
  }

  void _startCountdown() {
    if (_launching || _countdown != null) return;
    if (!_tags.any((FocusTag t) => t.id == _selectedTagId)) return;
    setState(() => _countdown = 3);
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 700), (
      Timer timer,
    ) {
      final int next = (_countdown ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        if (mounted) {
          unawaited(_launch());
        }
        return;
      }
      if (mounted) setState(() => _countdown = next);
    });
  }

  Future<void> _launch() async {
    if (_launching) return;
    _launching = true;
    final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
    final Route? route = catalog?.routeById(widget.routeId);
    if (route == null) {
      // 路线已下线：复位倒计时，否则全屏遮罩停在 1 且盖住关闭按钮，
      // 页面永久卡死（A3-focus-08）。
      _launching = false;
      if (mounted) setState(() => _countdown = null);
      return;
    }

    final DepartureConfig config = DepartureConfig(
      durationMinutes: _mode == TimerMode.countup ? 240 : _durationMinutes,
      timerMode: _mode,
      tagId: _selectedTagId,
      planOccurrenceId: _planOccurrenceId,
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: _sync,
      demoSpeedMultiplier: _speedMultiplier,
      pomodoroFocusMinutes: _pomoPeriod,
      pomodoroBreakMinutes: pomoBreakMinutes(_pomoPeriod),
      pomodoroCycles: 4,
      pomodoroLongBreakMinutes: 15,
    );

    await ref
        .read(focusStoreProvider)
        .setLastDeparturePrefs(_selectedTagId, _mode);
    if (!mounted) return;

    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay
      ..closeIfContains<DepartureConfigOverlay>()
      ..closeIfContains<RouteDetailOverlay>()
      ..open(FocusSessionOverlay(routeId: route.id, config: config));
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final Route? route = catalogState.valueOrNull?.routeById(widget.routeId);

    if (catalogState.isLoading) {
      return const ColoredBox(
        color: Color(0x00000000),
        child: Center(child: AppSpinner(size: 22)),
      );
    }
    if (route == null) {
      return DepartureMissingRoute(onBack: _close);
    }

    final List<FocusTag> tags = _tags;
    final String selectedTagId = _selectedTagId;
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double panelHeight = (screenHeight * 0.7).clamp(390.0, 720.0);

    // 遮罩由 OverlayStage 统一渲染（不随面板位移），这里只返回面板本体。
    return Stack(
      children: <Widget>[
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Container(
              height: panelHeight,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x2E000000),
                    blurRadius: 40,
                    offset: Offset(0, -12),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 9, bottom: 5),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.inkMuted.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                    child: Row(
                      children: <Widget>[
                        const SizedBox(width: 34),
                        Expanded(
                          child: Center(
                            child: DepartureWizardDots(
                              tokens: tokens,
                              count: 2,
                              index: _step,
                            ),
                          ),
                        ),
                        AppIconButton(
                          key: const Key('departure-close'),
                          icon: LucideIcons.arrowLeft,
                          label: l10n.focusSessionCloseDeparture,
                          size: 20,
                          onPressed: _close,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: DirectionalViewSwap(
                      direction: _stepDirection,
                      child: KeyedSubtree(
                        key: ValueKey<int>(_step),
                        child: _step == 0
                            ? DepartureTimerStep(
                                route: route,
                                mode: _mode,
                                durationMinutes: _durationMinutes,
                                pomoPeriod: _pomoPeriod,
                                onTimerModeChanged: _selectTimerMode,
                                onDurationChanged: (int minutes) =>
                                    setState(() => _durationMinutes = minutes),
                                onPomoPeriodChanged: (int minutes) =>
                                    setState(() => _pomoPeriod = minutes),
                                onPartyInvite: () => ref
                                    .read(overlayControllerProvider.notifier)
                                    .open(
                                      PartyCreateOverlay(
                                        routeId: widget.routeId,
                                      ),
                                    ),
                                onWriteFutureLetter: () => _writeFutureLetter(
                                  (ref
                                              .watch(futureLettersProvider)
                                              .valueOrNull ??
                                          const <FutureLetter>[])
                                      .any(
                                        (FutureLetter l) =>
                                            l.routeId == widget.routeId,
                                      ),
                                ),
                                futureLetterSealed:
                                    (ref
                                                .watch(futureLettersProvider)
                                                .valueOrNull ??
                                            const <FutureLetter>[])
                                        .any(
                                          (FutureLetter l) =>
                                              l.routeId == widget.routeId,
                                        ),
                              )
                            : DepartureTagStep(
                                tags: tags,
                                selectedTagId: selectedTagId,
                                addingTag: _addingTag,
                                newTagController: _newTagController,
                                devExpanded: _devExpanded,
                                graceSeconds: _settings.graceSeconds,
                                focusModeSync: _sync,
                                speedMultiplier: _speedMultiplier,
                                onToggleAddingTag: () =>
                                    setState(() => _addingTag = !_addingTag),
                                onCreateTag: _createTag,
                                onSelectTag: (FocusTag tag) =>
                                    setState(() => _tagId = tag.id),
                                onDeleteTag: _deleteTag,
                                onToggleDevExpanded: () => setState(
                                  () => _devExpanded = !_devExpanded,
                                ),
                                onFocusModeSyncChanged: (bool value) =>
                                    setState(() => _focusModeSync = value),
                                onSpeedMultiplierChanged: (int value) =>
                                    setState(() => _speedMultiplier = value),
                              ),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: DepartureWizardBottomBar(
                      step: _step,
                      onNext: _goNext,
                      onBack: _goBack,
                      onLaunch: _startCountdown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_countdown != null)
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0xEB0A0A0B),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.focusSessionReady,
                      style: AppTextStyles.sans(
                        size: 12,
                        letterSpacing: 2.4,
                        color: const Color(0x99FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${_countdown ?? 0}',
                      style: AppTextStyles.mono(
                        size: 72,
                        weight: FontWeight.w600,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      route.name,
                      style: AppTextStyles.editorial(
                        size: 18,
                        color: const Color(0xD9FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _writeFutureLetter(bool sealed) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (sealed) {
      showAppToast(context, message: l10n.aspirationFutureLetterSealed);
      return;
    }
    final String? body = await showAppSheet<String>(
      context,
      builder: (BuildContext sheetContext) =>
          const DepartureFutureLetterSheet(),
    );
    if (body == null || !mounted) return;
    final DateTime now = DateTime.now();
    final FutureLetter letter = FutureLetter(
      id: 'letter-route-${widget.routeId}-${now.microsecondsSinceEpoch}',
      routeId: widget.routeId,
      body: body,
      createdAt: now.toUtc().toIso8601String(),
    );
    await ref.read(futureLetterStoreProvider).upsert(letter);
    if (!mounted) return;
    showAppToast(context, message: l10n.futureLetterWriteSaved);
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<DepartureConfigOverlay>();
  }
}
