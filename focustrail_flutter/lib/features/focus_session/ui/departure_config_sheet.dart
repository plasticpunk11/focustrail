import 'dart:async';

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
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
  (channel: AmbientSoundChannel.wind, label: '山风', icon: Icons.air),
  (channel: AmbientSoundChannel.stream, label: '溪流', icon: Icons.waves),
  (
    channel: AmbientSoundChannel.campfire,
    label: '营火',
    icon: Icons.local_fire_department,
  ),
  (channel: AmbientSoundChannel.rain, label: '细雨', icon: Icons.grain),
];

/// 出发配置（全屏页，对齐 `DepartureConfigSheet.tsx`）。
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
        child: const Center(child: CircularProgressIndicator()),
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
          Column(
            children: <Widget>[
              _Header(title: '出发配置', onBack: _close),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                  children: <Widget>[
                    _RouteRecap(route: route),
                    const SizedBox(height: 24),
                    _sectionLabel(tokens, Icons.sell_outlined, '专注事务标签'),
                    Row(
                      children: <Widget>[
                        const Spacer(),
                        TextButton(
                          onPressed: () =>
                              setState(() => _addingTag = !_addingTag),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            foregroundColor: tokens.inkMuted,
                            textStyle: AppTextStyles.sans(size: 11),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(Icons.add, size: 14),
                              const SizedBox(width: 3),
                              Text(_addingTag ? '取消' : '新建标签'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_addingTag) ...<Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _newTagController,
                              maxLength: 10,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (String _) => _createTag(),
                              style: AppTextStyles.sans(size: 12),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: '输入标签名（如：论文修改）',
                                hintStyle: AppTextStyles.sans(
                                  size: 12,
                                  color: tokens.inkMuted,
                                ),
                                filled: true,
                                fillColor: tokens.bgSurface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: tokens.hairline,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: tokens.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 40,
                            child: FilledButton(
                              onPressed: _createTag,
                              style: FilledButton.styleFrom(
                                backgroundColor: tokens.ctaBg,
                                foregroundColor: tokens.ctaInk,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                '添加',
                                style: AppTextStyles.sans(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: tokens.ctaInk,
                                ),
                              ),
                            ),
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
                            onDelete: tag.isCustom
                                ? () => _deleteTag(tag)
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        _sectionLabel(tokens, Icons.timer_outlined, '计时模式'),
                        const Spacer(),
                        if (_mode == TimerMode.countdown)
                          Text(
                            '$_durationMinutes 分钟',
                            style: AppTextStyles.mono(
                              size: 14,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _SegmentedTimerMode(
                      mode: _mode,
                      onChanged: _selectTimerMode,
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
                                  onTap: () => setState(
                                    () => _durationMinutes = minutes,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      SliderTheme(
                        data: _sliderTheme(tokens),
                        child: Slider(
                          value: _durationMinutes.toDouble(),
                          min: 5,
                          max: 240,
                          divisions: 47,
                          onChanged: (double value) {
                            final int next = (value / 5).round() * 5;
                            setState(
                              () =>
                                  _durationMinutes = next.clamp(5, 240).toInt(),
                            );
                          },
                        ),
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
                    _sectionLabel(tokens, Icons.route_outlined, '行进换算档位'),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        for (final ({
                              ConvertRate rate,
                              String label,
                              String desc,
                            })
                            option
                            in <
                              ({ConvertRate rate, String label, String desc})
                            >[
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
                                tokens: tokens,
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
                        _sectionLabel(
                          tokens,
                          Icons.volume_up_outlined,
                          '多轨白噪音混音',
                        ),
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
                                tokens: tokens,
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
                                tokens: tokens,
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
                            tokens: tokens,
                          ),
                          Divider(height: 1, color: tokens.hairline),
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
              _BottomLaunchBar(onLaunch: _startCountdown, tokens: tokens),
            ],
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
                          color: Colors.white,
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

  SliderThemeData _sliderTheme(DesignTokens tokens) {
    return SliderTheme.of(context).copyWith(
      activeTrackColor: tokens.inkPrimary,
      inactiveTrackColor: tokens.bgElevated,
      thumbColor: tokens.inkPrimary,
      overlayColor: tokens.inkPrimary.withValues(alpha: 0.12),
      trackHeight: 3,
      showValueIndicator: ShowValueIndicator.never,
    );
  }

  void _close() {
    _audio.stop();
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<DepartureConfigOverlay>();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return SafeArea(
      bottom: false,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: tokens.hairline)),
        ),
        child: Row(
          children: <Widget>[
            InkResponse(
              onTap: onBack,
              radius: 22,
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.arrow_back_ios_new, size: 18),
              ),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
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
    return Material(
      color: selected ? tokens.ctaBg : tokens.bgSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : tokens.hairline,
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
                  onTap: onDelete,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.close,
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
      ),
    );
  }
}

class _SegmentedTimerMode extends StatelessWidget {
  const _SegmentedTimerMode({required this.mode, required this.onChanged});

  final TimerMode mode;
  final ValueChanged<TimerMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SegmentButton(
              label: '倒计时（目标冲刺）',
              selected: mode == TimerMode.countdown,
              onTap: () => onChanged(TimerMode.countdown),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentButton(
              label: '正计时（自由心流）',
              selected: mode == TimerMode.countup,
              onTap: () => onChanged(TimerMode.countup),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Material(
      color: selected ? tokens.ctaBg : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: selected ? tokens.ctaInk : tokens.inkMuted,
            ),
          ),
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
    return Material(
      color: selected ? tokens.ctaBg : tokens.bgSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : tokens.hairline,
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
    required this.tokens,
  });

  final String label;
  final String desc;
  final bool selected;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.ctaBg : tokens.bgSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Colors.transparent : tokens.hairline,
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
    required this.tokens,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? tokens.ctaBg : tokens.bgSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? Colors.transparent : tokens.hairline,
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
      ),
    );
  }
}

class _ChannelMixRow extends StatelessWidget {
  const _ChannelMixRow({
    required this.label,
    required this.level,
    required this.onChanged,
    required this.tokens,
  });

  final String label;
  final double level;
  final ValueChanged<double> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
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
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: tokens.inkPrimary,
              inactiveTrackColor: tokens.bgElevated,
              thumbColor: tokens.inkPrimary,
              trackHeight: 3,
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              value: level.clamp(0.1, 1.0).toDouble(),
              min: 0.1,
              max: 1,
              divisions: 18,
              onChanged: onChanged,
            ),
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
    required this.tokens,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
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
                Text(
                  title,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _AppSwitch(value: value, onChanged: onChanged, tokens: tokens),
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
                    Icon(Icons.bolt, size: 14, color: tokens.inkPrimary),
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
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tokens.hairline),
            ),
            child: Row(
              children: <Widget>[
                _SpeedOption(
                  label: '1×',
                  selected: value == 1,
                  onTap: () => onChanged(1),
                  tokens: tokens,
                ),
                _SpeedOption(
                  label: '60×',
                  selected: value == 60,
                  onTap: () => onChanged(60),
                  tokens: tokens,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedOption extends StatelessWidget {
  const _SpeedOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: selected ? tokens.ctaBg : Colors.transparent,
        child: Text(
          label,
          style: AppTextStyles.mono(
            size: 11,
            color: selected ? tokens.ctaInk : tokens.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _AppSwitch extends StatelessWidget {
  const _AppSwitch({
    required this.value,
    required this.onChanged,
    required this.tokens,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 44,
          height: 24,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? tokens.ctaBg : tokens.bgElevated,
            borderRadius: BorderRadius.circular(999),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: value ? tokens.ctaInk : tokens.inkMuted,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomLaunchBar extends StatelessWidget {
  const _BottomLaunchBar({required this.onLaunch, required this.tokens});

  final VoidCallback onLaunch;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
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
      child: FilledButton(
        onPressed: onLaunch,
        style: FilledButton.styleFrom(
          backgroundColor: tokens.ctaBg,
          foregroundColor: tokens.ctaInk,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTextStyles.sans(size: 14, weight: FontWeight.w600),
        ),
        child: const Text('出发'),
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
            TextButton(onPressed: onBack, child: const Text('返回')),
          ],
        ),
      ),
    );
  }
}
