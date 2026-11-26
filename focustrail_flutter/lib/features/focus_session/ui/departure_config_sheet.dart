import 'dart:async';

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_slider.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../audio/ambient_audio_service.dart';

const List<int> _presetDurations = <int>[25, 45, 60, 90, 120];

const List<({AmbientSoundChannel channel, String label, IconData icon})>
_soundChannels = <({AmbientSoundChannel channel, String label, IconData icon})>[
  (channel: AmbientSoundChannel.wind, label: '山风', icon: LucideIcons.wind),
  (channel: AmbientSoundChannel.stream, label: '溪流', icon: LucideIcons.waves),
  (channel: AmbientSoundChannel.campfire, label: '营火', icon: LucideIcons.flame),
  (
    channel: AmbientSoundChannel.rain,
    label: '细雨',
    icon: LucideIcons.cloudDrizzle,
  ),
];

/// 出发配置（全屏页，对齐 `DepartureConfigSheet.tsx`）。
///
/// P7 迁移说明：页面骨架统一为 [FullscreenPage]，输入/按钮/滑块/
/// 分段/开关走 core 薄封装，图标统一 Lucide；路线摘要、白噪音面板
/// 与倒计时遮罩保持自定义视觉。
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
  int _durationMinutes = 25;
  ConvertRate? _convertRate;
  AmbientMixLevels _ambientMix = const AmbientMixLevels();
  bool? _focusModeSync;
  int _speedMultiplier = 1;
  bool _addingTag = false;
  bool _launching = false;
  late final AmbientAudioService _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(ambientAudioProvider);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _newTagController.dispose();
    // 启动会话时把音频交给 FocusSessionController，避免这里 stop 抢在
    // 会话 build 的 setMix 之后执行。
    if (!_launching) _audio.stop();
    super.dispose();
  }

  UserSettings get _settings =>
      ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();

  TimerMode get _mode =>
      _timerMode ??
      ref.read(appStateProvider).valueOrNull?.lastTimerMode ??
      TimerMode.countdown;

  ConvertRate get _rate => _convertRate ?? _settings.convertRate;

  bool get _sync => _focusModeSync ?? _settings.focusModeSync;

  List<FocusTag> get _tags =>
      ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];

  String get _selectedTagId {
    final String? last =
        _tagId ?? ref.read(appStateProvider).valueOrNull?.lastTagId;
    for (final FocusTag tag in _tags) {
      if (tag.id == last) return tag.id;
    }
    return _tags.isEmpty ? 'tag-work' : _tags.first.id;
  }

  void _selectTimerMode(TimerMode mode) => setState(() => _timerMode = mode);

  void _selectRate(ConvertRate rate) {
    setState(() => _convertRate = rate);
    unawaited(
      ref
          .read(focusStoreProvider)
          .updateSettings((UserSettings s) => s.copyWith(convertRate: rate)),
    );
  }

  void _toggleSoundChannel(AmbientSoundChannel channel) {
    final double current = _ambientMix.levelFor(channel);
    final AmbientMixLevels next = _ambientMix.withChannel(
      channel,
      current > 0.05 ? 0 : 0.75,
    );
    setState(() => _ambientMix = next);
    _audio.setMix(next);
  }

  void _setChannelLevel(AmbientSoundChannel channel, double level) {
    final AmbientMixLevels next = _ambientMix.withChannel(channel, level);
    setState(() => _ambientMix = next);
    _audio.setMix(next);
  }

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
      _launching = false;
      return;
    }

    final DepartureConfig config = DepartureConfig(
      durationMinutes: _mode == TimerMode.countup ? 240 : _durationMinutes,
      timerMode: _mode,
      tagId: _selectedTagId,
      convertRate: _rate,
      ambientSound: _primaryChannel(),
      ambientMix: _ambientMix,
      focusModeSync: _sync,
      demoSpeedMultiplier: _speedMultiplier,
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

  AmbientSoundType _primaryChannel() {
    for (final ({AmbientSoundChannel channel, String label, IconData icon}) c
        in _soundChannels) {
      if (_ambientMix.levelFor(c.channel) > 0.05) {
        return switch (c.channel) {
          AmbientSoundChannel.wind => AmbientSoundType.wind,
          AmbientSoundChannel.stream => AmbientSoundType.stream,
          AmbientSoundChannel.campfire => AmbientSoundType.campfire,
          AmbientSoundChannel.rain => AmbientSoundType.rain,
        };
      }
    }
    return AmbientSoundType.none;
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final Route? route = catalogState.valueOrNull?.routeById(widget.routeId);
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];

    if (catalogState.isLoading) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 22)),
      );
    }
    if (route == null) {
      return _MissingRoute(onBack: _close);
    }

    final Trek? currentTrek = _currentTrek(treks, route.id);
    final double walkedMeters = currentTrek?.walkedMeters ?? 0;
    final double projectedMeters = _mode == TimerMode.countdown
        ? _durationMinutes * _rate.metersPerMinute.toDouble()
        : 60 * _rate.metersPerMinute.toDouble();
    final double projectedTotal =
        walkedMeters + projectedMeters > route.totalMeters
        ? route.totalMeters
        : walkedMeters + projectedMeters;
    final double remainingMeters = _remaining(route, walkedMeters);

    final List<FocusTag> tags = _tags;
    final String selectedTagId = _selectedTagId;
    final List<({AmbientSoundChannel channel, String label, IconData icon})>
    activeChannels =
        <({AmbientSoundChannel channel, String label, IconData icon})>[
          for (final ({
                AmbientSoundChannel channel,
                String label,
                IconData icon,
              })
              c
              in _soundChannels)
            if (_ambientMix.levelFor(c.channel) > 0.05) c,
        ];

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          FullscreenPage(
            title: '出发配置',
            onClose: _close,
            bottomBar: _BottomLaunchBar(onLaunch: _startCountdown),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: <Widget>[
                _RouteRecap(route: route),
                const SizedBox(height: 24),
                _sectionLabel(tokens, LucideIcons.tag, '专注事务标签'),
                Row(
                  children: <Widget>[
                    const Spacer(),
                    AppButton(
                      key: const Key('departure-toggle-add-tag'),
                      label: _addingTag ? '取消' : '新建标签',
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
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppInput(
                          key: const Key('departure-new-tag-input'),
                          controller: _newTagController,
                          maxLength: 10,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (String _) => _createTag(),
                          placeholder: '输入标签名（如：论文修改）',
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        key: const Key('departure-add-tag'),
                        label: '添加',
                        height: 40,
                        onPressed: _createTag,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final FocusTag tag in tags)
                      _TagChip(
                        tag: tag,
                        selected: tag.id == selectedTagId,
                        onTap: () => setState(() => _tagId = tag.id),
                        onDelete: tag.isCustom ? () => _deleteTag(tag) : null,
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    _sectionLabel(tokens, LucideIcons.timer, '计时模式'),
                    const Spacer(),
                    if (_mode == TimerMode.countdown)
                      Text(
                        '$_durationMinutes 分钟',
                        key: const Key('departure-duration-label'),
                        style: AppTextStyles.mono(
                          size: 14,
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
                  options: const <TimerMode, String>{
                    TimerMode.countdown: '倒计时（目标冲刺）',
                    TimerMode.countup: '正计时（自由心流）',
                  },
                  label: '计时模式',
                ),
                const SizedBox(height: 12),
                if (_mode == TimerMode.countdown) ...<Widget>[
                  Row(
                    children: <Widget>[
                      for (final int minutes in _presetDurations)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _DurationButton(
                              minutes: minutes,
                              selected: _durationMinutes == minutes,
                              onTap: () =>
                                  setState(() => _durationMinutes = minutes),
                            ),
                          ),
                        ),
                    ],
                  ),
                  AppSlider(
                    key: const Key('departure-duration-slider'),
                    value: _durationMinutes.toDouble(),
                    min: 5,
                    max: 240,
                    divisions: 47,
                    semanticsLabel: '专注时长，分钟',
                    onChanged: (double value) {
                      final int next = (value / 5).round() * 5;
                      setState(
                        () => _durationMinutes = next.clamp(5, 240).toInt(),
                      );
                    },
                  ),
                ] else
                  _Panel(
                    child: Text(
                      '从 00:00 开始自由向上计时（单次上限 240 分钟），'
                      '不被倒计时闹钟打断心流，随时点击「结束专注」按实际时长结算里程。',
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                _sectionLabel(tokens, LucideIcons.route, '行进换算档位'),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    for (final ({ConvertRate rate, String label, String desc})
                        option
                        in <({ConvertRate rate, String label, String desc})>[
                          (
                            rate: ConvertRate.rate50,
                            label: '慢速',
                            desc: '50m / 分',
                          ),
                          (
                            rate: ConvertRate.rate100,
                            label: '标准',
                            desc: '100m / 分',
                          ),
                          (
                            rate: ConvertRate.rate200,
                            label: '挑战',
                            desc: '200m / 分',
                          ),
                        ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _RateCard(
                            label: option.label,
                            desc: option.desc,
                            selected: _rate == option.rate,
                            onTap: () => _selectRate(option.rate),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            _mode == TimerMode.countdown
                                ? '本次预计行进'
                                : '每 60 分钟预计行进',
                            style: AppTextStyles.sans(
                              size: 12,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatDistance(projectedMeters),
                            style: AppTextStyles.mono(
                              size: 16,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _projectionCopy(
                          route: route,
                          walkedMeters: walkedMeters,
                          projectedTotal: projectedTotal,
                          mode: _mode,
                        ),
                        style: AppTextStyles.sans(
                          size: 12,
                          height: 1.5,
                          color: tokens.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '剩余 ${formatDistance(remainingMeters)}',
                        style: AppTextStyles.sans(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    _sectionLabel(tokens, LucideIcons.volume2, '多轨白噪音混音'),
                    const Spacer(),
                    Text(
                      activeChannels.isEmpty
                          ? '可叠加试听'
                          : '已开启 ${activeChannels.length} 轨',
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    for (final ({
                          AmbientSoundChannel channel,
                          String label,
                          IconData icon,
                        })
                        c
                        in _soundChannels)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _SoundButton(
                            label: c.label,
                            icon: c.icon,
                            active: _ambientMix.levelFor(c.channel) > 0.05,
                            onTap: () => _toggleSoundChannel(c.channel),
                          ),
                        ),
                      ),
                  ],
                ),
                if (activeChannels.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  _Panel(
                    child: Column(
                      children: <Widget>[
                        for (final ({
                              AmbientSoundChannel channel,
                              String label,
                              IconData icon,
                            })
                            c
                            in activeChannels)
                          _ChannelMixRow(
                            label: c.label,
                            level: _ambientMix.levelFor(c.channel),
                            onChanged: (double level) =>
                                _setChannelLevel(c.channel, level),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: <Widget>[
                      _ConfigSwitchRow(
                        title: '专注防分心监测',
                        subtitle:
                            '切出超过 ${_settings.graceSeconds <= 0 ? '关闭' : _settings.graceSeconds} 秒将温和暂停计时',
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
                        '准备踏上山路',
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

  double _remaining(Route route, double walkedMeters) {
    final double remaining = route.totalMeters - walkedMeters;
    return remaining < 0 ? 0 : remaining;
  }

  String _projectionCopy({
    required Route route,
    required double walkedMeters,
    required double projectedTotal,
    required TimerMode mode,
  }) {
    Milestone? targetMilestone;
    Milestone? nextMilestone;
    for (final Milestone m in route.milestones) {
      final double threshold = m.km * 1000;
      if (threshold > walkedMeters + 1 && threshold <= projectedTotal + 1) {
        targetMilestone ??= m;
      }
      if (threshold > walkedMeters + 1) {
        nextMilestone ??= m;
      }
    }

    if (mode == TimerMode.countdown) {
      if (targetMilestone != null) {
        return '预计本程可抵达里程碑「${targetMilestone.name}」并触发沿途奇遇';
      }
      if (nextMilestone != null) {
        return '距下一地标「${nextMilestone.name}」还差 '
            '${formatDistance(_positive(nextMilestone.km * 1000 - walkedMeters))}';
      }
      return '本程将直接冲刺终点';
    }
    if (nextMilestone != null) {
      return '距下一奇遇地标「${nextMilestone.name}」还差 '
          '${formatDistance(_positive(nextMilestone.km * 1000 - walkedMeters))}';
    }
    return '冲刺最后路段，即将抵达终点';
  }

  double _positive(double value) => value < 0 ? 0 : value;

  Trek? _currentTrek(List<Trek> treks, String routeId) {
    Trek? paused;
    for (final Trek trek in treks) {
      if (trek.routeId != routeId || trek.status == TrekStatus.finished) {
        continue;
      }
      if (trek.status == TrekStatus.active) return trek;
      paused ??= trek;
    }
    return paused;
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
    _audio.stop();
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
          '${route.distanceKm.toStringAsFixed(1)} km · 难度 ${route.difficulty} · '
          '建议 ${route.daysSuggested} 天',
          style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
        ),
      ],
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
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: '${tag.name}${selected ? '，已选中' : ''}',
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

class _DurationButton extends StatelessWidget {
  const _DurationButton({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: '预设 $minutes 分钟',
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0x00000000) : tokens.hairline,
          ),
        ),
        child: Text(
          '${minutes}m',
          style: AppTextStyles.mono(
            size: 12,
            weight: FontWeight.w600,
            color: selected ? tokens.ctaInk : tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({
    required this.label,
    required this.desc,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return AppActionSurface(
      onTap: onTap,
      radius: 16,
      semanticsLabel: '$label，$desc',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0x00000000) : tokens.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: selected ? tokens.ctaInk : tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: AppTextStyles.mono(
                size: 11,
                color: selected
                    ? tokens.ctaInk.withValues(alpha: 0.8)
                    : tokens.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundButton extends StatelessWidget {
  const _SoundButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: '$label${active ? '，已开启' : '，未开启'}',
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: active ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? const Color(0x00000000) : tokens.hairline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 14,
              color: active ? tokens.ctaInk : tokens.inkSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: active ? tokens.ctaInk : tokens.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelMixRow extends StatelessWidget {
  const _ChannelMixRow({
    required this.label,
    required this.level,
    required this.onChanged,
  });

  final String label;
  final double level;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
        ),
        Expanded(
          child: AppSlider(
            value: level.clamp(0.1, 1.0).toDouble(),
            min: 0.1,
            max: 1,
            divisions: 18,
            semanticsLabel: '$label 音量，百分比',
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '${(level * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
          ),
        ),
      ],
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
                      'Demo 行进倍速体验',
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
                  '开启 60× 后 1 秒等于 1 分钟，便于快速体验里程碑奇遇',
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
            label: 'Demo 行进倍速体验',
          ),
        ],
      ),
    );
  }
}

class _BottomLaunchBar extends StatelessWidget {
  const _BottomLaunchBar({required this.onLaunch});

  final VoidCallback onLaunch;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.bgCanvas.withValues(alpha: 0),
            tokens.bgCanvas,
            tokens.bgCanvas,
          ],
        ),
      ),
      child: AppButton(
        key: const Key('departure-launch'),
        label: '出发',
        expand: true,
        onPressed: onLaunch,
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
    return ColoredBox(
      color: tokens.bgCanvas,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '路线不存在或已下架',
              style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
            ),
            const SizedBox(height: 12),
            AppButton(
              key: const Key('departure-missing-back'),
              label: '返回',
              variant: AppButtonVariant.ghost,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}
