import 'dart:async';

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/user_settings.dart';

const List<int> _presetDurations = <int>[25, 45, 60, 90, 120];
const List<int> _pomoPresets = <int>[15, 25, 50];

/// 番茄周期 → 短歇分钟（对齐 design demo：15→3 / 25→5 / 50→10）。
int _pomoBreakMinutes(int focusMinutes) => switch (focusMinutes) {
  15 => 3,
  50 => 10,
  _ => 5,
};

const Map<TimerMode, String> _timerModeHints = <TimerMode, String>{
  TimerMode.countdown: '设定目标时长，走完自动结算',
  TimerMode.countup: '不设目标，自由心流，随时停下结束',
  TimerMode.pomodoro: '按固定节奏行军与歇脚，循环推进',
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
  int _durationMinutes = 45;
  int _pomoPeriod = 25;
  bool? _focusModeSync;
  int _speedMultiplier = 1;
  bool _addingTag = false;
  bool _launching = false;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _newTagController.dispose();
    super.dispose();
  }

  UserSettings get _settings =>
      ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();

  TimerMode get _mode =>
      _timerMode ??
      ref.read(appStateProvider).valueOrNull?.lastTimerMode ??
      TimerMode.countdown;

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
              constraints: const BoxConstraints(maxWidth: 430),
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
                      padding: const EdgeInsets.fromLTRB(20, 2, 12, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(child: _RouteRecap(route: route)),
                          const SizedBox(width: 8),
                          AppIconButton(
                            key: const Key('departure-close'),
                            icon: LucideIcons.arrowLeft,
                            label: '关闭出发配置',
                            size: 20,
                            onPressed: _close,
                          ),
                        ],
                      ),
                    ),
                    Container(height: 1, color: tokens.hairline),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              _sectionLabel(
                                tokens,
                                LucideIcons.tag,
                                '专注事务标签',
                              ),
                              const Spacer(),
                              AppButton(
                                key: const Key('departure-toggle-add-tag'),
                                label: _addingTag ? '取消' : '新建标签',
                                variant: AppButtonVariant.ghost,
                                height: 32,
                                icon: _addingTag
                                    ? const Icon(LucideIcons.x, size: 13)
                                    : const Icon(LucideIcons.plus, size: 13),
                                onPressed: () =>
                                    setState(() => _addingTag = !_addingTag),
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
                          ],
                          const SizedBox(height: 8),
                          _TagSelector(
                            tags: tags,
                            selectedTagId: selectedTagId,
                            onSelect: (FocusTag tag) =>
                                setState(() => _tagId = tag.id),
                            onDelete: _deleteTag,
                          ),
                          const SizedBox(height: 16),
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
                                )
                              else if (_mode == TimerMode.pomodoro)
                                Text(
                                  '$_pomoPeriod 分钟 / 轮',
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
                            options: const <TimerMode, String>{
                              TimerMode.countdown: '倒计时',
                              TimerMode.countup: '正计时',
                              TimerMode.pomodoro: '番茄',
                            },
                            label: '计时模式',
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _timerModeHints[_mode] ?? '',
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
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
                          ] else if (_mode == TimerMode.countup)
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
                            )
                          else ...<Widget>[
                            Row(
                              children: <Widget>[
                                for (final int minutes in _pomoPresets)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: _DurationButton(
                                        minutes: minutes,
                                        selected: _pomoPeriod == minutes,
                                        onTap: () => setState(
                                          () => _pomoPeriod = minutes,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _PomoRhythm(
                              tokens: tokens,
                              focusMinutes: _pomoPeriod,
                              breakMinutes: _pomoBreakMinutes(_pomoPeriod),
                            ),
                          ],
                          const SizedBox(height: 16),
                          _sectionLabel(
                            tokens,
                            LucideIcons.blocks,
                            '开发者选项',
                          ),
                          const SizedBox(height: 10),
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
                    SafeArea(
                      top: false,
                      child: _BottomLaunchBar(onLaunch: _startCountdown),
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
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _rhythmChip(tokens, '行军 $focusMinutes 分'),
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
              _rhythmChip(tokens, '歇脚 $breakMinutes 分'),
              Text(
                '× 4 轮',
                style: AppTextStyles.mono(size: 10.5, color: tokens.inkMuted),
              ),
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
              _rhythmChip(tokens, '长歇 15 分', accent: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '完成一轮行军自动进入歇脚，歇脚期间计时暂停、不产生行进里程。',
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

  double _moreWidth(int rest) => _measure(
    '更多 +$rest',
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
                  label: '收起',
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
            _moreWidth(rest),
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
              label: '更多 +$rest',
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
