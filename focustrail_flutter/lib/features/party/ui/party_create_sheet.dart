import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';

import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../shared/party/party_controller.dart';
import 'party_widgets.dart';

enum _GoalChoice { none, duration, distance }

/// 创建房间（半屏抽屉，视觉对齐 design-demo `#party-create`）。
///
/// 复用出发配置抽屉的语言：路线摘要 → 共同目标（可选）→ 同行人数 → 说明。
class PartyCreateSheet extends ConsumerStatefulWidget {
  const PartyCreateSheet({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<PartyCreateSheet> createState() => _PartyCreateSheetState();
}

class _PartyCreateSheetState extends ConsumerState<PartyCreateSheet> {
  _GoalChoice _goal = _GoalChoice.none;
  int _size = 4;

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<PartyCreateOverlay>();
  }

  PartyGoal? get _partyGoal => switch (_goal) {
    _GoalChoice.none => null,
    _GoalChoice.duration => const PartyGoal.duration(45),
    _GoalChoice.distance => const PartyGoal.distance(5),
  };

  void _create(Route route) {
    final String nickname =
        ref.read(settingsProvider).valueOrNull?.nickname ?? '山行者';
    ref
        .read(partyControllerProvider.notifier)
        .createRoom(
          routeId: route.id,
          routeDistanceMeters: route.totalMeters,
          hostNickname: nickname,
          hostAvatarId: 'dark',
          goal: _partyGoal,
          maxMembers: _size,
          initialRobotCount: math.max(0, _size - 2),
          inviteCode: 'WUGONG',
        );
    ref
        .read(overlayControllerProvider.notifier)
      ..closeIfContains<PartyCreateOverlay>()
      ..closeIfContains<DepartureConfigOverlay>()
      ..open(const PartyWaitingOverlay());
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

    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double panelHeight = (screenHeight * 0.8).clamp(440.0, 900.0);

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
                      padding: const EdgeInsets.fromLTRB(22, 2, 8, 2),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Party Trek',
                                  style: AppTextStyles.mono(
                                    size: 9.5,
                                    letterSpacing: 2,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '结伴徒步',
                                  style: AppTextStyles.sans(
                                    size: 19,
                                    weight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                    color: tokens.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppIconButton(
                            key: const Key('party-create-close'),
                            icon: LucideIcons.x,
                            label: '关闭创建房间',
                            size: 20,
                            onPressed: _close,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: route == null
                          ? _MissingRoute(onBack: _close)
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                              children: <Widget>[
                                _RouteRecap(route: route),
                                const SizedBox(height: 22),
                                PartySectionLabel(
                                  icon: LucideIcons.circleDashed,
                                  label: '共同目标',
                                  trailing: Text(
                                    '（可选）',
                                    style: AppTextStyles.sans(
                                      size: 11,
                                      color: tokens.inkMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                PartyGoalSegment(
                                  key: const Key('party-goal-seg'),
                                  labels: const <String>['不设目标', '专注时长', '同行里程'],
                                  selectedIndex: _goal.index,
                                  onChanged: (int index) => setState(
                                    () => _goal = _GoalChoice.values[index],
                                  ),
                                ),
                                if (_goal != _GoalChoice.none) ...<Widget>[
                                  const SizedBox(height: 12),
                                  _GoalValue(
                                    key: const Key('party-goal-value'),
                                    label: _goal == _GoalChoice.duration
                                        ? '目标专注时长'
                                        : '目标同行里程',
                                    value: _goal == _GoalChoice.duration
                                        ? '45 分钟'
                                        : '5 km',
                                  ),
                                ],
                                const SizedBox(height: 9),
                                Text(
                                  '有目标时全队共用一个目标；没有目标也能一起走。'
                                  '无论哪种，大家走的都是同一条路线。',
                                  style: AppTextStyles.sans(
                                    size: 11,
                                    height: 1.5,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                const PartySectionLabel(
                                  icon: LucideIcons.usersRound,
                                  label: '同行人数',
                                ),
                                const SizedBox(height: 10),
                                PartySizeSegment(
                                  key: const Key('party-size-seg'),
                                  sizes: const <int>[2, 3, 4],
                                  selected: _size,
                                  onChanged: (int value) =>
                                      setState(() => _size = value),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  '最多 $_size 人 · 还差 ${_size - 1} 位好友',
                                  style: AppTextStyles.sans(
                                    size: 11,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const _PartyNote(),
                              ],
                            ),
                    ),
                    SafeArea(
                      top: false,
                      child: Container(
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
                        child: AppButton(
                          key: const Key('party-create-submit'),
                          label: '创建房间并邀请',
                          expand: true,
                          onPressed: route == null ? null : () => _create(route),
                        ),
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
          '${route.distanceKm.toStringAsFixed(1)} km · 难度 ${route.difficulty} · 可重走',
          style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
        ),
      ],
    );
  }
}

class _GoalValue extends StatelessWidget {
  const _GoalValue({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.sans(size: 11.5, color: tokens.inkMuted),
          ),
          Text(
            value,
            style: AppTextStyles.mono(
              size: 22,
              weight: FontWeight.w600,
              letterSpacing: -0.2,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PartyNote extends StatelessWidget {
  const _PartyNote();

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    const List<String> rows = <String>[
      '所有人走同一条路线',
      '可中途加入，不惩罚掉队',
      '只共享进度，不露脸、不连麦',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(LucideIcons.check, size: 14, color: tokens.inkPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rows[i],
                    style: AppTextStyles.sans(
                      size: 11.5,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '路线不存在或已下架',
            style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(
            key: const Key('party-create-missing-back'),
            label: '返回',
            variant: AppButtonVariant.ghost,
            onPressed: onBack,
          ),
        ],
      ),
    );
  }
}