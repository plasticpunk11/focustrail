import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/clock.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_scrubber.dart';
import '../../../../core/widgets/bottom_nav.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_block.dart';
import '../../controller/schedule_controller.dart';

const List<String> _wd = <String>['一', '二', '三', '四', '五', '六', '日'];

String _fmt(int minute) {
  final int h = (minute ~/ 60) % 24;
  final int m = minute % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String _dur(int min) {
  final int h = min ~/ 60;
  final int m = min % 60;
  return m == 0 ? '$h:00' : '$h:${m.toString().padLeft(2, '0')}';
}

int _nextStartMinute(DateTime now) {
  int h = now.hour + 1;
  if (h < 6) h = 6;
  if (h > 23) h = 23;
  return h * 60;
}

/// 课表编辑抽屉（内联浮层，挂在课表页 Stack 上）。
class ScheduleEditorSheet extends ConsumerStatefulWidget {
  const ScheduleEditorSheet({
    super.key,
    required this.request,
    this.onDepart,
  });

  final ScheduleEditorRequest request;

  /// 从该条目「出发」：预填时长/标签并跳探索页选路线（由课表页注入）。
  final void Function(PlanBlock block)? onDepart;

  @override
  ConsumerState<ScheduleEditorSheet> createState() => _ScheduleEditorSheetState();
}

class _ScheduleEditorSheetState extends ConsumerState<ScheduleEditorSheet> {
  late bool _isPlan;
  late int _startMinute;
  late int _duration;
  late String? _tagId;
  late Set<int> _days;
  late final String? _groupId;
  bool _scopeGroup = true;
  bool _showConflict = false;
  String? _error;

  PlanBlock? get _editing => widget.request.block;
  bool get _isGroupEdit => _groupId != null && _days.length > 1;
  bool get _isEditing => _editing != null;

  @override
  void initState() {
    super.initState();
    final PlanBlock? b = widget.request.block;
    final DateTime now = ref.read(clockProvider)();
    _isPlan = b?.isPlan ?? true;
    _startMinute = b?.startMinute ?? _nextStartMinute(now);
    _duration = b?.durationMinutes ?? 45;
    _tagId = b?.tagId;
    _groupId = b?.groupId;
    if (b == null) {
      _days = <int>{widget.request.initialWeekday};
    } else if (b.groupId != null) {
      final List<PlanBlock> all =
          ref.read(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
      _days = <int>{
        for (final PlanBlock x in all)
          if (x.groupId == b.groupId) x.weekday,
      };
      if (_days.isEmpty) _days = <int>{b.weekday};
    } else {
      _days = <int>{b.weekday};
    }
  }

  void _close() => ref.read(scheduleEditorProvider.notifier).state = null;

  int get _endMinute => _startMinute + _duration;

  List<PlanBlock> _conflicts() {
    if (!_isPlan) return const <PlanBlock>[];
    final List<PlanBlock> all =
        ref.read(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
    final List<PlanBlock> hits = <PlanBlock>[];
    for (final PlanBlock b in all) {
      if (!b.isPlan || b.startMinute == null) continue;
      if (!_days.contains(b.weekday)) continue;
      if (b.id == _editing?.id) continue;
      if (_groupId != null && b.groupId == _groupId) continue;
      final int bEnd = b.startMinute! + b.durationMinutes;
      if (_startMinute < bEnd && b.startMinute! < _endMinute) hits.add(b);
    }
    return hits;
  }

  Future<void> _save() async {
    if (_days.isEmpty) {
      setState(() => _error = '至少选择一天');
      return;
    }
    final PlanBlockKind kind = _isPlan ? PlanBlockKind.plan : PlanBlockKind.free;
    final int? start = _isPlan ? _startMinute : null;
    if (_isPlan && _endMinute > 1440) {
      setState(() => _error = '结束时间超过 24:00，请缩短时长或提前开始');
      return;
    }
    if (_conflicts().isNotEmpty && !_showConflict) {
      setState(() {
        _showConflict = true;
        _error = '与同一天的已有安排时段重叠';
      });
      return;
    }

    final int nowMicros = DateTime.now().microsecondsSinceEpoch;
    final String iso = DateTime.now().toUtc().toIso8601String();
    final List<int> days = _days.toList()..sort();
    final String? tag = _tagId;
    final String? groupId = _groupId;
    final PlanBlock? editing = _editing;

    try {
      if (editing == null) {
        final String? newGroup = days.length > 1 ? 'g$nowMicros' : null;
        final List<PlanBlock> blocks = <PlanBlock>[
          for (int i = 0; i < days.length; i++)
            PlanBlock(
              id: 'b$nowMicros-$i',
              kind: kind,
              weekday: days[i],
              startMinute: start,
              durationMinutes: _duration,
              tagId: tag,
              groupId: newGroup,
              createdAt: iso,
            ),
        ];
        await ref.read(focusStoreProvider).upsertPlanBlocks(blocks);
      } else if (groupId != null && !_scopeGroup) {
        await ref.read(focusStoreProvider).deletePlanBlock(editing.id);
        await ref.read(focusStoreProvider).upsertPlanBlock(
          PlanBlock(
            id: 'b$nowMicros',
            kind: kind,
            weekday: editing.weekday,
            startMinute: start,
            durationMinutes: _duration,
            tagId: tag,
            createdAt: iso,
            done: editing.done,
          ),
        );
      } else if (groupId != null) {
        final Map<int, bool> doneByWeekday = <int, bool>{
          for (final PlanBlock x
              in ref.read(planBlocksProvider).valueOrNull ??
                  const <PlanBlock>[])
            if (x.groupId == groupId) x.weekday: x.done,
        };
        final List<PlanBlock> blocks = <PlanBlock>[
          for (int i = 0; i < days.length; i++)
            PlanBlock(
              id: 'b$nowMicros-$i',
              kind: kind,
              weekday: days[i],
              startMinute: start,
              durationMinutes: _duration,
              tagId: tag,
              groupId: groupId,
              createdAt: iso,
              done: doneByWeekday[days[i]] ?? false,
            ),
        ];
        await ref
            .read(focusStoreProvider)
            .replacePlanBlockGroup(groupId, blocks);
      } else if (days.length > 1) {
        // 编辑独立条目并多选天数 → 转为重复组：删旧、建新组。
        final String newGroup = 'g$nowMicros';
        await ref.read(focusStoreProvider).deletePlanBlock(editing.id);
        await ref.read(focusStoreProvider).upsertPlanBlocks(<PlanBlock>[
          for (int i = 0; i < days.length; i++)
            PlanBlock(
              id: 'b$nowMicros-$i',
              kind: kind,
              weekday: days[i],
              startMinute: start,
              durationMinutes: _duration,
              tagId: tag,
              groupId: newGroup,
              createdAt: iso,
            ),
        ]);
      } else {
        await ref.read(focusStoreProvider).upsertPlanBlock(
          editing.copyWith(
            kind: kind,
            weekday: days.first,
            startMinute: start,
            clearStartMinute: !_isPlan,
            durationMinutes: _duration,
            tagId: tag,
            clearTagId: tag == null,
          ),
        );
      }
      _close();
    } on Object catch (e) {
      setState(() => _error = '保存失败：$e');
    }
  }

  void _depart() {
    final PlanBlock? base = _editing;
    if (base == null) return;
    final List<int> days = _days.toList()..sort();
    final PlanBlock block = base.copyWith(
      kind: _isPlan ? PlanBlockKind.plan : PlanBlockKind.free,
      weekday: days.isEmpty ? base.weekday : days.first,
      startMinute: _isPlan ? _startMinute : null,
      clearStartMinute: !_isPlan,
      durationMinutes: _duration,
      tagId: _tagId,
      clearTagId: _tagId == null,
    );
    widget.onDepart?.call(block);
  }

  Future<void> _delete() async {
    final PlanBlock? editing = _editing;
    if (editing == null) return;
    final List<PlanBlock> all =
        ref.read(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
    final List<PlanBlock> removed = editing.groupId != null
        ? all
              .where((PlanBlock b) => b.groupId == editing.groupId)
              .toList(growable: false)
        : <PlanBlock>[editing];
    if (editing.groupId != null) {
      await ref.read(focusStoreProvider).deletePlanBlockGroup(editing.groupId!);
    } else {
      await ref.read(focusStoreProvider).deletePlanBlock(editing.id);
    }
    ref.read(scheduleUndoProvider.notifier).state = ScheduleUndo(removed);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final double screenH = MediaQuery.sizeOf(context).height;
    final double panelH = (screenH * 0.86).clamp(420.0, 760.0);

    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            onTap: _close,
            behavior: HitTestBehavior.opaque,
            child: const ColoredBox(color: Color(0x66000000)),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              height: panelH,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              child: SafeArea(
                top: false,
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 14, 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _isEditing ? '编辑专注条目' : '新建专注条目',
                              style: AppTextStyles.editorial(
                                size: 20,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _close,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                LucideIcons.x,
                                size: 20,
                                color: tokens.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        children: <Widget>[
                          _label(tokens, '专注事务标签'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (final FocusTag tag in tags)
                                _Chip(
                                  tokens: tokens,
                                  label: tag.name,
                                  selected: _tagId == tag.id,
                                  onTap: () => setState(
                                    () => _tagId = _tagId == tag.id ? null : tag.id,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _label(tokens, '时间方式'),
                          const SizedBox(height: 8),
                          _Segment(
                            tokens: tokens,
                            left: '定时提醒',
                            right: '自由目标',
                            leftSelected: _isPlan,
                            onLeft: () => setState(() => _isPlan = true),
                            onRight: () => setState(() => _isPlan = false),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isPlan
                                ? '到点轻提醒，跟着课表走。'
                                : '不设时间，只记录时长；到点不提醒，想做就做。',
                            style: AppTextStyles.sans(
                              size: 11.5,
                              color: tokens.inkMuted,
                            ),
                          ),
                          if (_isPlan) ...<Widget>[
                            const SizedBox(height: 16),
                            _label(tokens, '开始时刻'),
                            AppScrubber(
                              key: const Key('schedule-start-scrubber'),
                              min: 360,
                              max: 1425,
                              step: 15,
                              majorEvery: 60,
                              value: _startMinute,
                              valueKey: const Key('schedule-start-value'),
                              rulerKey: const Key('schedule-start-ruler'),
                              format: _fmt,
                              suffixBuilder: (int v) =>
                                  '→ ${_fmt(v + _duration)}',
                              onChanged: (int v) =>
                                  setState(() => _startMinute = v),
                            ),
                          ],
                          const SizedBox(height: 16),
                          _label(tokens, '专注时长'),
                          AppScrubber(
                            key: const Key('schedule-duration-scrubber'),
                            min: 5,
                            max: 240,
                            step: 5,
                            majorEvery: 30,
                            value: _duration,
                            valueKey: const Key('schedule-duration-value'),
                            rulerKey: const Key('schedule-duration-ruler'),
                            unitLabel: '小时:分钟',
                            format: _dur,
                            onChanged: (int v) => setState(() => _duration = v),
                          ),
                          const SizedBox(height: 16),
                          _label(tokens, '重复到这些天'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (int d = 1; d <= 7; d++)
                                _Chip(
                                  tokens: tokens,
                                  label: '周${_wd[d - 1]}',
                                  selected: _days.contains(d),
                                  onTap: () => setState(() {
                                    if (_days.contains(d)) {
                                      _days.remove(d);
                                    } else {
                                      _days.add(d);
                                    }
                                  }),
                                ),
                            ],
                          ),
                          if (_isGroupEdit) ...<Widget>[
                            const SizedBox(height: 20),
                            _label(tokens, '改动范围'),
                            const SizedBox(height: 8),
                            _Segment(
                              tokens: tokens,
                              left: '整组一起改',
                              right: '仅改这一天',
                              leftSelected: _scopeGroup,
                              onLeft: () => setState(() => _scopeGroup = true),
                              onRight: () => setState(() => _scopeGroup = false),
                            ),
                          ],
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: AppTextStyles.sans(
                                size: 11.5,
                                color: const Color(0xFFB23B3B),
                              ),
                            ),
                            if (_showConflict)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: _ActionText(
                                  tokens: tokens,
                                  label: '仍然保存',
                                  onTap: _save,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    if (_isEditing)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: GestureDetector(
                          key: const ValueKey<String>('schedule-editor-depart'),
                          onTap: _depart,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tokens.bgElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '预填时长与标签，去选路线出发',
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        12 + BottomNav.reservedHeight(context),
                      ),
                      child: Row(
                        children: <Widget>[
                          if (_isEditing)
                            Expanded(
                              child: GestureDetector(
                                key: const ValueKey<String>(
                                  'schedule-editor-delete',
                                ),
                                onTap: _delete,
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: tokens.hairline),
                                  ),
                                  child: Text(
                                    '删除',
                                    style: AppTextStyles.sans(
                                      size: 13,
                                      weight: FontWeight.w600,
                                      color: tokens.inkSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_isEditing) const SizedBox(width: 10),
                          Expanded(
                            flex: _isEditing ? 2 : 1,
                            child: GestureDetector(
                              key: const ValueKey<String>('schedule-editor-save'),
                              onTap: _save,
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: tokens.ctaBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  _isPlan ? '保存提醒' : '记下目标',
                                  style: AppTextStyles.sans(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: tokens.ctaInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

  Widget _label(DesignTokens tokens, String text) => Text(
    text,
    style: AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      color: tokens.inkSecondary,
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? tokens.ctaBg : tokens.hairline,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 12.5,
            weight: FontWeight.w600,
            color: selected ? tokens.ctaInk : tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.tokens,
    required this.left,
    required this.right,
    required this.leftSelected,
    required this.onLeft,
    required this.onRight,
  });

  final DesignTokens tokens;
  final String left;
  final String right;
  final bool leftSelected;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: <Widget>[
          _seg(left, leftSelected, onLeft),
          _seg(right, !leftSelected, onRight),
        ],
      ),
    );
  }

  Widget _seg(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 13,
              weight: FontWeight.w600,
              color: selected ? tokens.inkPrimary : tokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionText extends StatelessWidget {
  const _ActionText({
    required this.tokens,
    required this.label,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(
        label,
        style: AppTextStyles.sans(
          size: 12,
          weight: FontWeight.w600,
          color: tokens.inkPrimary,
        ),
      ),
    );
  }
}