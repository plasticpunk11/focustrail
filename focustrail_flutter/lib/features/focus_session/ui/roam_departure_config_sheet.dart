import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/glass_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../../core/widgets/view_swap.dart';
import '../../../data/providers.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/roam_catalog.dart';
import '../../../domain/models/roam_graph.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session_spec.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/roam_session_planner.dart';
import '../../../domain/support/roam_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/overlay/overlay_controller.dart';
import 'widgets/departure/departure_shared.dart';
import 'widgets/departure/departure_tag_section.dart';
import 'widgets/departure/departure_wizard_controls.dart';
import 'widgets/departure/roam_departure_timer_step.dart';

/// 漫游出发配置：复用现有出发配置的计时/时长/事务标签/防分心/音景字段，
/// 去掉路线进度与终点语义；地点摘要卡显示「地点名 + 区域 + 无目的地」。
///
/// 点击出发后生成 `RoamSessionSpec`（经 `RoamRouteResolver` 合成 Route）并打开
/// `RoamSessionOverlay`（M2 占位，M3 替换为漫游专注页）。
class RoamDepartureConfigSheet extends ConsumerStatefulWidget {
  const RoamDepartureConfigSheet({
    super.key,
    required this.placeId,
    this.initialDurationMinutes = 15,
    this.initialTimerMode = TimerMode.countdown,
    this.initialPomoPeriod = 25,
  });

  final String placeId;
  final int initialDurationMinutes;
  final TimerMode initialTimerMode;
  final int initialPomoPeriod;

  @override
  ConsumerState<RoamDepartureConfigSheet> createState() =>
      _RoamDepartureConfigSheetState();
}

class _RoamDepartureConfigSheetState
    extends ConsumerState<RoamDepartureConfigSheet> {
  final TextEditingController _newTagController = TextEditingController();

  Timer? _countdownTimer;
  int? _countdown;
  late TimerMode _timerMode;
  late int _durationMinutes;
  late int _pomoPeriod;
  String? _tagId;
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
    _timerMode = widget.initialTimerMode;
    _durationMinutes = widget.initialDurationMinutes.clamp(
      kRoamMinMinutes,
      kRoamMaxMinutes,
    );
    _pomoPeriod = widget.initialPomoPeriod.clamp(
      kRoamPomodoroMinMinutes,
      kRoamPomodoroMaxMinutes,
    );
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

  TimerMode get _mode => _timerMode;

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
    final RoamCatalog? roamCatalog = ref.read(roamCatalogProvider).valueOrNull;
    final RoamPlace? place = roamCatalog?.placeById(widget.placeId);
    final RoamGraph? graph = roamCatalog?.graphFor(widget.placeId);
    if (place == null || graph == null) {
      _launching = false;
      if (mounted) setState(() => _countdown = null);
      return;
    }

    final DepartureConfig config = DepartureConfig(
      durationMinutes: _mode == TimerMode.countup
          ? kRoamCountupCapMinutes
          : _durationMinutes,
      timerMode: _mode,
      tagId: _selectedTagId,
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: _sync,
      demoSpeedMultiplier: _speedMultiplier,
      pomodoroFocusMinutes: _pomoPeriod,
      pomodoroBreakMinutes: pomoBreakMinutes(_pomoPeriod),
      pomodoroCycles: 4,
      pomodoroLongBreakMinutes: 15,
    );

    final String seed = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final RoamSessionSpec spec;
    try {
      spec = const RoamSessionPlanner().plan(
        place: place,
        graph: graph,
        config: config,
        seed: seed,
      );
    } catch (_) {
      _launching = false;
      if (mounted) setState(() => _countdown = null);
      return;
    }

    await ref
        .read(focusStoreProvider)
        .setLastDeparturePrefs(_selectedTagId, _mode);
    if (!mounted) return;

    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay
      ..closeIfContains<RoamDepartureConfigOverlay>()
      ..open(RoamSessionOverlay(spec: spec));
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<RoamCatalog> roamState = ref.watch(roamCatalogProvider);
    final RoamCatalog? roamCatalog = roamState.valueOrNull;
    final RoamPlace? place = roamCatalog?.placeById(widget.placeId);

    if (roamState.isLoading) {
      return Semantics(
        label: l10n.commonLoading,
        liveRegion: true,
        child: const Center(child: AppSpinner(size: 22)),
      );
    }
    if (place == null) {
      return DepartureMissingRoute(onBack: _close);
    }

    final List<FocusTag> tags = _tags;
    final String selectedTagId = _selectedTagId;
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double panelHeight = (screenHeight * 0.7).clamp(390.0, 720.0);
    final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);

    return Stack(
      children: <Widget>[
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: SizedBox(
              height: panelHeight,
              child: GlassSurface(
                variant: GlassVariant.thick,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
                showShadow: true,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 6),
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tokens.textMuted.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                      child: Row(
                        children: <Widget>[
                          const SizedBox(width: 44),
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
                            key: const Key('roam-departure-close'),
                            icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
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
                              ? RoamDepartureTimerStep(
                                  place: place,
                                  mode: _mode,
                                  durationMinutes: _durationMinutes,
                                  pomoPeriod: _pomoPeriod,
                                  onTimerModeChanged: _selectTimerMode,
                                  onDurationChanged: (int minutes) => setState(
                                    () => _durationMinutes = minutes,
                                  ),
                                  onPomoPeriodChanged: (int minutes) =>
                                      setState(() => _pomoPeriod = minutes),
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
        ),
        if (_countdown != null)
          Positioned.fill(
            child: ColoredBox(
              color: tokens.photoScrim.withValues(alpha: 0.92),
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.roamReady,
                        style: AppTextStyles.label(
                          size: 12,
                          letterSpacing: 2.4,
                          color: tokens.textOnMedia.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        '${_countdown ?? 0}',
                        style: AppTextStyles.numeric(
                          size: 72,
                          weight: FontWeight.w800,
                          color: tokens.textOnMedia,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        copy.name,
                        style: AppTextStyles.editorial(
                          size: 18,
                          color: tokens.textOnMedia.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<RoamDepartureConfigOverlay>();
  }
}
