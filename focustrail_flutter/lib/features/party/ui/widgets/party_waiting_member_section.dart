import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/dashed_rounded_box.dart';
import '../../../../domain/models/party.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../party_widgets.dart';

/// 等待厅成员墙与路线/目标计划区块。
class PartyMemberWall extends StatelessWidget {
  const PartyMemberWall({
    super.key,
    required this.state,
    required this.onInvite,
  });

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
                      ? l10n.partyMemberSelfName(member.nickname)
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
                  style: AppTextStyles.sans(
                    size: 10.5,
                    color: tokens.textMuted,
                  ),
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
                child: KubaiLineIcon(
                  KubaiLineIcons.plus,
                  size: 18,
                  color: tokens.textMuted,
                ),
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
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.partyWaitingTapToInvite,
                      style: AppTextStyles.sans(
                        size: 10.5,
                        color: tokens.textMuted,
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

class PartyPlanCard extends StatelessWidget {
  const PartyPlanCard({super.key, required this.route, required this.room});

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
            child: AppIcon(
              const KubaiDuotoneIcon(KubaiDuotoneIcons.mountain),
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
                  route?.name ?? l10n.partyTitle,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.partyWaitingPlanMeta(_goalText(l10n)),
                  style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
