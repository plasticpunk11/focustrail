import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/dashed_rounded_box.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/party/party_controller.dart';
import 'party_widgets.dart';
import '../../../core/theme/layout.dart';

/// 邀请与等待厅（全屏覆盖层，视觉对齐 design-demo `#party-waiting`）。
class PartyWaitingView extends ConsumerStatefulWidget {
  const PartyWaitingView({super.key});

  @override
  ConsumerState<PartyWaitingView> createState() => _PartyWaitingViewState();
}

class _PartyWaitingViewState extends ConsumerState<PartyWaitingView> {
  Timer? _countdownTimer;
  Timer? _expiryTimer;
  int? _countdown;

  /// 等待厅没有超时路径：房间会永远停在 waiting（A3-party-02）。
  static const Duration _waitingTimeout = Duration(minutes: 30);

  @override
  void initState() {
    super.initState();
    _expiryTimer = Timer(_waitingTimeout, _expireRoom);
  }

  void _expireRoom() {
    if (!mounted) return;
    final PartyState? party = ref.read(partyControllerProvider);
    if (party == null || party.room.status != PartyStatus.waiting) return;
    ref.read(partyControllerProvider.notifier).reset();
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<PartyWaitingOverlay>();
    showAppToast(
      context,
      message: AppLocalizations.of(context).partyWaitingExpired,
      destructive: true,
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
  }

  void _back(String routeId) {
    ref.read(overlayControllerProvider.notifier)
      ..closeIfContains<PartyWaitingOverlay>()
      ..open(PartyCreateOverlay(routeId: routeId));
  }

  Future<void> _copyCode(BuildContext context, String code) async {
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } catch (_) {
      // 测试 / 无平台通道环境下忽略剪贴板写入失败。
    }
    if (context.mounted) {
      showAppToast(
        context,
        message: AppLocalizations.of(context).partyWaitingCodeCopied,
      );
    }
  }

  void _share(BuildContext context) {
    showAppToast(
      context,
      message: AppLocalizations.of(context).partyWaitingShareGenerated,
    );
  }

  void _startCountdown() {
    if (_countdown != null) return;
    setState(() => _countdown = 3);
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 700), (
      Timer timer,
    ) {
      final int next = (_countdown ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        _fire();
        return;
      }
      if (mounted) setState(() => _countdown = next);
    });
  }

  void _fire() {
    // 倒计时期间房间可能已被清空（返回 / 重置），此处兜底避免抛 StateError。
    if (ref.read(partyControllerProvider) == null) {
      return;
    }
    final PartyState started = ref
        .read(partyControllerProvider.notifier)
        .start();
    final PartyGoal? goal = started.room.goal;
    final int targetMinutes =
        goal != null && goal.kind == PartyGoalKind.duration
        ? goal.targetMinutes
        : 60;
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    // 用「上次使用的标签」而不是「任意第一个标签」：后者在标签被删空后
    // 会留下 `tag-work` 悬空引用（A3-party-04）。
    final String? lastTagId = ref.read(appStateProvider).valueOrNull?.lastTagId;
    final String tagId = tags.any((FocusTag tag) => tag.id == lastTagId)
        ? lastTagId!
        : tags.isNotEmpty
        ? tags.first.id
        : 'tag-work';
    final DepartureConfig config = DepartureConfig(
      durationMinutes: targetMinutes,
      timerMode: TimerMode.countup,
      tagId: tagId,
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: false,
      demoSpeedMultiplier: 1,
    );
    ref.read(overlayControllerProvider.notifier)
      ..closeIfContains<PartyWaitingOverlay>()
      ..closeIfContains<DepartureConfigOverlay>()
      ..open(
        FocusSessionOverlay(
          routeId: started.room.routeId,
          config: config,
          isParty: true,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final PartyState? state = ref.watch(partyControllerProvider);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;

    if (state == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.partyWaitingInvalid,
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                key: const Key('party-waiting-invalid-back'),
                label: l10n.commonBack,
                variant: AppButtonVariant.ghost,
                onPressed: () => ref
                    .read(overlayControllerProvider.notifier)
                    .closeIfContains<PartyWaitingOverlay>(),
              ),
            ],
          ),
        ),
      );
    }

    final Route? route = catalog?.routeById(state.room.routeId);
    final String code = state.room.inviteCode;
    final int readyCount = state.members
        .where((PartyMember m) => m.isReady)
        .length;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                child: Column(
                  children: <Widget>[
                    _TopBar(
                      onBack: () => _back(state.room.routeId),
                      onShare: () => _share(context),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _InviteCodeCard(
                              code: code,
                              onCopy: () => _copyCode(context, code),
                              onShare: () => _share(context),
                            ),
                            const SizedBox(height: 14),
                            _InviteTools(
                              onCopy: () => _copyCode(context, code),
                            ),
                            const SizedBox(height: 20),
                            PartySectionLabel(
                              icon: LucideIcons.usersRound,
                              label: l10n.partyWaitingMembersSection,
                              trailing: Text(
                                l10n.partyWaitingReadyCount(
                                  readyCount,
                                  state.room.maxMembers,
                                ),
                                style: AppTextStyles.sans(
                                  size: 11,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _MemberWall(
                              state: state,
                              onInvite: () => _copyCode(context, code),
                            ),
                            const SizedBox(height: 14),
                            _PlanCard(route: route, room: state.room),
                          ],
                        ),
                      ),
                    ),
                    _BottomBar(
                      enabled: state.allReady,
                      onStart: _startCountdown,
                      onInvite: () => _copyCode(context, code),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_countdown != null)
            Positioned.fill(
              child: _CountdownOverlay(
                count: _countdown ?? 0,
                routeName: route?.name ?? l10n.homePartyTitle,
              ),
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onShare});

  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const Key('party-waiting-back'),
            icon: LucideIcons.arrowLeft,
            label: AppLocalizations.of(context).partyWaitingBackToCreate,
            size: 20,
            onPressed: onBack,
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).homePartyTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(
                    size: 15,
                    weight: FontWeight.w700,
                    color: tokens.inkPrimary,
                  ),
                ),
                Text(
                  'PARTY TREK',
                  style: AppTextStyles.mono(
                    size: 8.5,
                    letterSpacing: 2,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            key: const Key('party-waiting-share'),
            icon: LucideIcons.share,
            label: AppLocalizations.of(context).partyWaitingShareInvite,
            size: 20,
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}

class _InviteCodeCard extends StatelessWidget {
  const _InviteCodeCard({
    required this.code,
    required this.onCopy,
    required this.onShare,
  });

  final String code;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: tokens.hairline),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.partyWaitingInviteCodeLabel,
            style: AppTextStyles.mono(
              size: 9.5,
              letterSpacing: 2,
              color: tokens.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              code,
              style: AppTextStyles.mono(
                size: 40,
                weight: FontWeight.w600,
                letterSpacing: 8,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.partyWaitingCodeHint,
            style: AppTextStyles.sans(size: 11.5, color: tokens.inkMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const Key('party-waiting-copy'),
                  label: l10n.partyWaitingCopyCode,
                  variant: AppButtonVariant.outline,
                  height: 44,
                  icon: const Icon(LucideIcons.copy, size: 15),
                  onPressed: onCopy,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppButton(
                  key: const Key('party-waiting-share-btn'),
                  label: l10n.partyWaitingShareLink,
                  height: 44,
                  icon: const Icon(LucideIcons.share, size: 15),
                  onPressed: onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InviteTools extends StatelessWidget {
  const _InviteTools({required this.onCopy});

  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            image: true,
            label: l10n.partyWaitingQrSemantics,
            child: Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.hairline),
              ),
              child: const CustomPaint(painter: _FakeQrPainter()),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.partyWaitingScanToJoin,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.partyWaitingGroupHint,
                  style: AppTextStyles.sans(
                    size: 11,
                    height: 1.45,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberWall extends StatelessWidget {
  const _MemberWall({required this.state, required this.onInvite});

  final PartyState state;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final int emptySlots = math.max(
      0,
      state.room.maxMembers - state.members.length,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double cardWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final PartyMember member in state.members)
              SizedBox(
                width: cardWidth,
                child: _MemberCard(
                  member: member,
                  isSelf: member.memberId == state.selfMemberId,
                ),
              ),
            for (int i = 0; i < emptySlots; i++)
              SizedBox(
                width: cardWidth,
                child: _EmptyMemberCard(onTap: onInvite),
              ),
          ],
        );
      },
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, required this.isSelf});

  final PartyMember member;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final String ready = member.isReady
        ? l10n.partyWaitingReady
        : l10n.partyWaitingNotReady;
    final String statusLine = member.isHost
        ? l10n.partyWaitingHostStatus(ready)
        : ready;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          PartyAvatar(
            avatarId: member.avatarId,
            size: 38,
            semanticsLabel: member.nickname,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  isSelf
                      ? AppLocalizations.of(
                          context,
                        ).partyMemberSelfName(member.nickname)
                      : member.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  statusLine,
                  style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          if (member.isReady)
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: tokens.inkPrimary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyMemberCard extends StatelessWidget {
  const _EmptyMemberCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: l10n.partyWaitingInviteSemantics,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DashedRoundedBox(
          radius: 16,
          fill: tokens.bgElevated.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              DashedRoundedBox(
                radius: 999,
                padding: const EdgeInsets.all(8),
                child: Icon(LucideIcons.plus, size: 18, color: tokens.inkMuted),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.partyWaitingWaitingFriend,
                      style: AppTextStyles.sans(
                        size: 12.5,
                        weight: FontWeight.w500,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.partyWaitingTapToInvite,
                      style: AppTextStyles.sans(
                        size: 10.5,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.route, required this.room});

  final Route? route;
  final PartyRoom room;

  String _goalText(AppLocalizations l10n) {
    final PartyGoal? goal = room.goal;
    if (goal == null) return l10n.partyWaitingGoalNone;
    if (goal.kind == PartyGoalKind.duration) {
      return l10n.partyWaitingGoalMinutes(goal.targetMinutes);
    }
    final double km = goal.targetKm;
    final String text = km == km.roundToDouble()
        ? km.toStringAsFixed(0)
        : km.toStringAsFixed(1);
    return l10n.partyWaitingGoalKm(text);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              LucideIcons.mountain,
              size: 18,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  route?.name ?? l10n.homePartyTitle,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.partyWaitingPlanMeta(_goalText(l10n)),
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.enabled,
    required this.onStart,
    required this.onInvite,
  });

  final bool enabled;
  final VoidCallback onStart;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            key: const Key('party-waiting-start'),
            label: l10n.partyWaitingStart,
            expand: true,
            icon: const Icon(LucideIcons.arrowRight, size: 16),
            onPressed: enabled ? onStart : null,
          ),
          const SizedBox(height: 8),
          AppButton(
            key: const Key('party-waiting-invite-more'),
            label: l10n.partyWaitingInviteMore,
            variant: AppButtonVariant.ghost,
            expand: true,
            onPressed: onInvite,
          ),
        ],
      ),
    );
  }
}

class _CountdownOverlay extends StatelessWidget {
  const _CountdownOverlay({required this.count, required this.routeName});

  final int count;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xEB0A0A0B),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              AppLocalizations.of(context).partyWaitingCountdownTitle,
              style: AppTextStyles.sans(
                size: 12,
                letterSpacing: 2.4,
                color: const Color(0x99FFFFFF),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                '$count',
                style: AppTextStyles.mono(
                  size: 72,
                  weight: FontWeight.w600,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              routeName,
              style: AppTextStyles.editorial(
                size: 18,
                color: const Color(0xD9FFFFFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 二维码占位：固定图案的黑白方块（第一期不接真实二维码数据）。
class _FakeQrPainter extends CustomPainter {
  const _FakeQrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / 25;
    final Paint dark = Paint()..color = const Color(0xFF111113);
    final Paint light = Paint()..color = const Color(0xFFFFFFFF);

    void finder(double gx, double gy) {
      canvas.drawRect(
        Rect.fromLTWH(gx * cell, gy * cell, cell * 7, cell * 7),
        dark,
      );
      canvas.drawRect(
        Rect.fromLTWH((gx + 1) * cell, (gy + 1) * cell, cell * 5, cell * 5),
        light,
      );
      canvas.drawRect(
        Rect.fromLTWH((gx + 2) * cell, (gy + 2) * cell, cell * 3, cell * 3),
        dark,
      );
    }

    finder(1, 1);
    finder(17, 1);
    finder(1, 17);

    const List<List<int>> modules = <List<int>>[
      <int>[10, 2],
      <int>[13, 3],
      <int>[15, 1],
      <int>[10, 6],
      <int>[12, 9],
      <int>[16, 10],
      <int>[19, 6],
      <int>[21, 9],
      <int>[11, 12],
      <int>[14, 13],
      <int>[18, 12],
      <int>[22, 14],
      <int>[9, 16],
      <int>[13, 17],
      <int>[16, 18],
      <int>[20, 17],
      <int>[11, 20],
      <int>[15, 21],
      <int>[18, 22],
      <int>[22, 20],
      <int>[9, 9],
      <int>[6, 11],
      <int>[3, 12],
      <int>[11, 3],
    ];
    for (final List<int> module in modules) {
      canvas.drawRect(
        Rect.fromLTWH(module[0] * cell, module[1] * cell, cell, cell),
        dark,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FakeQrPainter oldDelegate) => false;
}
