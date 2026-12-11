import 'dart:async';

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/overlay/overlay_controller.dart';
import '../../../core/services/pending_schedule_departure.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_scrubber.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/dashed_rounded_box.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 番茄周期 → 短歇分钟（对齐 design demo：15→3 / 25→5 / 50→10）。
int _pomoBreakMinutes(int focusMinutes) => switch (focusMinutes) {
  15 => 3,
  50 => 10,
  _ => 5,
};

String _timerModeHint(AppLocalizations l10n, TimerMode mode) => switch (mode) {
  TimerMode.countdown => l10n.focusSessionTimerHintCountdown,
  TimerMode.countup => l10n.focusSessionTimerHintCountup,
  TimerMode.pomodoro => l10n.focusSessionTimerHintPomodoro,
};

/// 出发配置（底部抽屉，视觉对齐 design-demo `#depart`）。
///
/// 抽屉盖在路线详情之上；表单精简为：路线摘要 → 专注事务标签 →
/// 计时模式（倒计时 / 正计时 / 番茄）→ 时长预设 → 开发者选项 → 出发。
/// 番茄会按「行军 - 短歇」循环并在每轮结束时进入长歇。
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

  void _goNext() => setState(() => _step = _step < 1 ? _step + 1 : _step);

  void _goBack() => setState(() => _step = _step > 0 ? _step - 1 : _step);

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
      pomodoroBreakMinutes: _pomoBreakMinutes(_pomoPeriod),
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
      return _MissingRoute(onBack: _close);
    }

    final List<FocusTag> tags = _tags;
    final String selectedTagId = _selectedTagId;
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double panelHeight = (screenHeight * 0.7).clamp(390.0, 720.0);

    return ColoredBox(
      color: const Color(0x00000000),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: GestureDetector(
              onTap: _close,
              behavior: HitTestBehavior.opaque,
              child: const ColoredBox(color: Color(0x00000000)),
            ),
          ),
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
                              child: _WizardDots(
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.04, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                        child: KeyedSubtree(
                          key: ValueKey<int>(_step),
                          child: _step == 0
                              ? _buildTimerStep(tokens, route)
                              : _buildTagStep(tokens, tags, selectedTagId),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: _WizardBottomBar(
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
      ),
    );
  }

  Widget _buildTimerStep(DesignTokens tokens, Route route) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        _RouteRecap(route: route),
        const SizedBox(height: 12),
        _PartyInviteRow(
          key: const Key('departure-party-invite'),
          onTap: () => ref
              .read(overlayControllerProvider.notifier)
              .open(PartyCreateOverlay(routeId: widget.routeId)),
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            _sectionLabel(
              tokens,
              LucideIcons.timer,
              l10n.focusSessionTimerMode,
            ),
            const Spacer(),
            if (_mode == TimerMode.countdown)
              Text(
                l10n.focusSessionDurationMinutes(_durationMinutes),
                key: const Key('departure-duration-label'),
                style: AppTextStyles.mono(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              )
            else if (_mode == TimerMode.pomodoro)
              Text(
                l10n.focusSessionPomoPerRound(_pomoPeriod),
                key: const Key('departure-pomo-label'),
                style: AppTextStyles.mono(
                  size: 13,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        AppSegmentedControl<TimerMode>(
          value: _mode,
          onChanged: _selectTimerMode,
          expand: true,
          options: <TimerMode, String>{
            TimerMode.countdown: l10n.focusSessionTimerCountdown,
            TimerMode.countup: l10n.focusSessionTimerCountup,
            TimerMode.pomodoro: l10n.focusSessionTimerPomodoro,
          },
          label: l10n.focusSessionTimerMode,
        ),
        const SizedBox(height: 8),
        Text(
          _timerModeHint(l10n, _mode),
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 8),
        if (_mode == TimerMode.countdown)
          _DurationScrubber(
            key: const Key('duration-scrubber'),
            min: 5,
            max: 240,
            step: 5,
            value: _durationMinutes,
            onChanged: (int minutes) =>
                setState(() => _durationMinutes = minutes),
          )
        else if (_mode == TimerMode.countup)
          _Panel(
            child: Text(
              l10n.focusSessionCountupDescription,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.6,
                color: tokens.inkMuted,
              ),
            ),
          )
        else ...<Widget>[
          _DurationScrubber(
            key: const Key('pomo-scrubber'),
            min: 10,
            max: 60,
            step: 5,
            value: _pomoPeriod,
            onChanged: (int minutes) => setState(() => _pomoPeriod = minutes),
          ),
          const SizedBox(height: 12),
          _PomoRhythm(
            tokens: tokens,
            focusMinutes: _pomoPeriod,
            breakMinutes: _pomoBreakMinutes(_pomoPeriod),
          ),
        ],
      ],
    );
  }

  Widget _buildTagStep(
    DesignTokens tokens,
    List<FocusTag> tags,
    String selectedTagId,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      children: <Widget>[
        Row(
          children: <Widget>[
            _sectionLabel(
              tokens,
              LucideIcons.tag,
              l10n.focusSessionTagsSection,
            ),
            const Spacer(),
            AppButton(
              key: const Key('departure-toggle-add-tag'),
              label: _addingTag ? l10n.commonCancel : l10n.focusSessionNewTag,
              variant: AppButtonVariant.ghost,
              height: 32,
              icon: _addingTag
                  ? const Icon(LucideIcons.x, size: 13)
                  : const Icon(LucideIcons.plus, size: 13),
              onPressed: () => setState(() => _addingTag = !_addingTag),
            ),
          ],
        ),
        if (_addingTag) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AppInput(
                  key: const Key('departure-new-tag-input'),
                  controller: _newTagController,
                  maxLength: 10,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (String _) => _createTag(),
                  placeholder: l10n.focusSessionTagPlaceholder,
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                key: const Key('departure-add-tag'),
                label: l10n.commonAdd,
                height: 40,
                onPressed: _createTag,
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        _TagSelector(
          tags: tags,
          selectedTagId: selectedTagId,
          onSelect: (FocusTag tag) => setState(() => _tagId = tag.id),
          onDelete: _deleteTag,
        ),
        const SizedBox(height: 20),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _devExpanded = !_devExpanded),
          child: Row(
            children: <Widget>[
              _sectionLabel(
                tokens,
                LucideIcons.blocks,
                l10n.focusSessionDeveloperOptions,
              ),
              const Spacer(),
              Icon(
                _devExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 16,
                color: tokens.inkMuted,
              ),
            ],
          ),
        ),
        if (_devExpanded) ...<Widget>[
          const SizedBox(height: 10),
          _Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: <Widget>[
                _ConfigSwitchRow(
                  title: l10n.focusSessionDistractionMonitor,
                  subtitle: _settings.graceSeconds <= 0
                      ? l10n.focusSessionDistractionOffHint
                      : l10n.focusSessionDistractionHint(
                          _settings.graceSeconds,
                        ),
                  value: _sync,
                  onChanged: (bool value) =>
                      setState(() => _focusModeSync = value),
                ),
                const AppSeparator(),
                _SpeedRow(
                  value: _speedMultiplier,
                  onChanged: (int value) =>
                      setState(() => _speedMultiplier = value),
                  tokens: tokens,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionLabel(DesignTokens tokens, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: tokens.inkSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<DepartureConfigOverlay>();
  }
}

class _RouteRecap extends StatelessWidget {
  const _RouteRecap({required this.route});

  final Route route;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          route.region,
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 4),
        Text(
          route.name,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.focusSessionRouteMeta(
            route.distanceKm.toStringAsFixed(1),
            route.difficulty,
            route.daysSuggested,
          ),
          style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
        ),
      ],
    );
  }
}

class _PartyInviteRow extends StatelessWidget {
  const _PartyInviteRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DashedRoundedBox(
        radius: 14,
        color: tokens.inkMuted.withValues(alpha: 0.5),
        fill: tokens.bgElevated.withValues(alpha: 0.35),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                LucideIcons.userPlus,
                size: 16,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.focusSessionInviteTitle,
                    style: AppTextStyles.sans(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.focusSessionInviteSubtitle,
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            Text(
              l10n.focusSessionInvite,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              LucideIcons.chevronRight,
              size: 13,
              color: tokens.inkSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PomoRhythm extends StatelessWidget {
  const _PomoRhythm({
    required this.tokens,
    required this.focusMinutes,
    required this.breakMinutes,
  });

  final DesignTokens tokens;
  final int focusMinutes;
  final int breakMinutes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _rhythmChip(tokens, l10n.focusSessionPomoFocus(focusMinutes)),
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
              _rhythmChip(tokens, l10n.focusSessionPomoBreak(breakMinutes)),
              Text(
                l10n.focusSessionPomoRounds(4),
                style: AppTextStyles.mono(size: 10.5, color: tokens.inkMuted),
              ),
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
              _rhythmChip(
                tokens,
                l10n.focusSessionPomoLongBreak(15),
                accent: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.focusSessionPomoExplanation,
            style: AppTextStyles.sans(
              size: 11,
              height: 1.5,
              color: tokens.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rhythmChip(DesignTokens tokens, String text, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? tokens.ctaBg : tokens.bgElevated,
        borderRadius: BorderRadius.circular(10),
        border: accent ? null : Border.all(color: tokens.hairline),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono(
          size: 11.5,
          weight: FontWeight.w600,
          color: accent ? tokens.ctaInk : tokens.inkPrimary,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: child,
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.tag,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  final FocusTag tag;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: selected
          ? l10n.focusSessionTagSelected(tag.name)
          : tag.name,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0x00000000) : tokens.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              tag.name,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: selected ? tokens.ctaInk : tokens.inkSecondary,
              ),
            ),
            if (onDelete != null)
              GestureDetector(
                key: Key('departure-tag-delete-${tag.id}'),
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    LucideIcons.x,
                    size: 13,
                    color: selected
                        ? tokens.ctaInk.withValues(alpha: 0.65)
                        : tokens.inkMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TagSelector extends StatefulWidget {
  const _TagSelector({
    required this.tags,
    required this.selectedTagId,
    required this.onSelect,
    required this.onDelete,
  });

  final List<FocusTag> tags;
  final String selectedTagId;
  final ValueChanged<FocusTag> onSelect;
  final ValueChanged<FocusTag> onDelete;

  @override
  State<_TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<_TagSelector> {
  bool _expanded = false;

  static const double _runSpacing = 8;
  static const double _gap = 8;

  double _measure(String text, TextStyle style, {double extra = 0}) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width + extra;
  }

  double _chipWidth(FocusTag tag) => _measure(
    tag.name,
    AppTextStyles.sans(size: 12, weight: FontWeight.w600),
    extra: 24 + (tag.isCustom ? 17 : 0),
  );

  double _moreWidth(AppLocalizations l10n, int rest) => _measure(
    l10n.focusSessionMoreTags(rest),
    AppTextStyles.sans(size: 12, weight: FontWeight.w600),
    extra: 24,
  );

  int _rowsFor(List<double> widths, double maxWidth) {
    double line = 0;
    int rows = 1;
    for (final double w in widths) {
      if (line == 0) {
        line = w;
        continue;
      }
      if (line + _gap + w <= maxWidth) {
        line += _gap + w;
      } else {
        rows += 1;
        line = w;
        if (rows > 2) return rows;
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FocusTag> tags = widget.tags;
    if (tags.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final List<double> widths = <double>[
          for (final FocusTag tag in tags) _chipWidth(tag),
        ];
        final bool fitsTwoRows =
            maxWidth <= 0 || _rowsFor(widths, maxWidth) <= 2;

        if (_expanded || fitsTwoRows) {
          return Wrap(
            spacing: _gap,
            runSpacing: _runSpacing,
            children: <Widget>[
              for (final FocusTag tag in tags) _chip(tag),
              if (_expanded && !fitsTwoRows)
                _MoreChip(
                  label: l10n.commonCollapse,
                  onTap: () => setState(() => _expanded = false),
                ),
            ],
          );
        }

        int displayCount = 0;
        for (int i = tags.length; i >= 0; i--) {
          final int rest = tags.length - i;
          final List<double> candidate = <double>[
            ...widths.sublist(0, i),
            _moreWidth(l10n, rest),
          ];
          if (_rowsFor(candidate, maxWidth) <= 2) {
            displayCount = i;
            break;
          }
        }
        final int rest = tags.length - displayCount;
        return Wrap(
          spacing: _gap,
          runSpacing: _runSpacing,
          children: <Widget>[
            for (final FocusTag tag in tags.take(displayCount)) _chip(tag),
            _MoreChip(
              label: l10n.focusSessionMoreTags(rest),
              onTap: () => setState(() => _expanded = true),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(FocusTag tag) => _TagChip(
    tag: tag,
    selected: tag.id == widget.selectedTagId,
    onTap: () => widget.onSelect(tag),
    onDelete: tag.isCustom ? () => widget.onDelete(tag) : null,
  );
}

class _MoreChip extends StatelessWidget {
  const _MoreChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.hairline),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _DurationScrubber extends StatelessWidget {
  const _DurationScrubber({
    super.key,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.onChanged,
  });

  final int min;
  final int max;
  final int step;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppScrubber(
      min: min,
      max: max,
      step: step,
      majorEvery: 30,
      value: value,
      onChanged: onChanged,
      unitLabel: l10n.focusSessionHoursMinutes,
      valueKey: const Key('duration-scrubber-value'),
      rulerKey: const Key('duration-scrubber-ruler'),
    );
  }
}

class _ConfigSwitchRow extends StatelessWidget {
  const _ConfigSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: context.tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: context.tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppSwitch(
            label: title,
            value: value,
            showLabel: false,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SpeedRow extends StatelessWidget {
  const _SpeedRow({
    required this.value,
    required this.onChanged,
    required this.tokens,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(LucideIcons.zap, size: 14, color: tokens.inkPrimary),
                    const SizedBox(width: 4),
                    Text(
                      l10n.focusSessionDemoSpeedTitle,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.focusSessionDemoSpeedDescription,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppSegmentedControl<int>(
            value: value,
            onChanged: onChanged,
            options: const <int, String>{1: '1×', 60: '60×'},
            label: l10n.focusSessionDemoSpeedTitle,
          ),
        ],
      ),
    );
  }
}

class _WizardDots extends StatelessWidget {
  const _WizardDots({
    required this.tokens,
    required this.count,
    required this.index,
  });

  final DesignTokens tokens;
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index
                  ? tokens.inkPrimary
                  : tokens.inkMuted.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}

class _WizardBottomBar extends StatelessWidget {
  const _WizardBottomBar({
    required this.step,
    required this.onNext,
    required this.onBack,
    required this.onLaunch,
  });

  final int step;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onLaunch;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.bgSurface.withValues(alpha: 0),
            tokens.bgSurface,
            tokens.bgSurface,
          ],
        ),
      ),
      child: step == 0
          ? AppButton(
              key: const Key('departure-next'),
              label: l10n.commonNext,
              expand: true,
              onPressed: onNext,
            )
          : Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    key: const Key('departure-back'),
                    label: l10n.commonPrevious,
                    variant: AppButtonVariant.outline,
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    key: const Key('departure-launch'),
                    label: l10n.focusSessionDepart,
                    expand: true,
                    onPressed: onLaunch,
                  ),
                ),
              ],
            ),
    );
  }
}

class _MissingRoute extends StatelessWidget {
  const _MissingRoute({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: tokens.bgCanvas,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.focusSessionRouteMissing,
              style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
            ),
            const SizedBox(height: 12),
            AppButton(
              key: const Key('departure-missing-back'),
              label: l10n.commonBack,
              variant: AppButtonVariant.ghost,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
