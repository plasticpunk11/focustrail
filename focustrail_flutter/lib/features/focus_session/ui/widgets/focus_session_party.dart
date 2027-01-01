import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/party.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/party/party_avatar.dart';

/// 结伴专注底部「队伍信息条」：重叠小头像 + 在线人数 / 队伍总里程 / 目标还差。
class FocusSessionPartyTeamStrip extends StatelessWidget {
  const FocusSessionPartyTeamStrip({
    super.key,
    required this.party,
    required this.tokens,
  });

  final PartyState party;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PartyMember> members = party.members;
    final int online = party.onlineTeammates.length;
    final String km = (party.teamTotalMeters / 1000).toStringAsFixed(1);
    final String goalTail = _goalRemainingText(l10n, party);
    final Widget avatars = SizedBox(
      height: 28,
      width: members.isEmpty ? 0 : 28 + (members.length - 1) * 20.0,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < members.length; i++)
            Positioned(
              left: i * 20.0,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  shape: BoxShape.circle,
                ),
                child: PartyAvatar(avatarId: members[i].avatarId, size: 25),
              ),
            ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          avatars,
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.focusSessionPartyOnline(online),
                  style: AppTextStyles.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.focusSessionPartyWalked(km, goalTail),
                  style: AppTextStyles.sans(
                    size: 11,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _goalRemainingText(AppLocalizations l10n, PartyState party) {
    final PartyGoal? goal = party.room.goal;
    if (goal == null) return '';
    final double progress = party.goalProgress ?? 0;
    if (goal.kind == PartyGoalKind.duration) {
      final int remaining = (goal.targetMinutes * (1 - progress)).round();
      return l10n.focusSessionPartyGoalRemainingMinutes(remaining);
    }
    final String remaining = (goal.targetKm * (1 - progress)).toStringAsFixed(
      1,
    );
    return l10n.focusSessionPartyGoalRemainingKm(remaining);
  }
}

/// 结伴专注「队伍目标进度条」：细进度条 + 两端文案。
class FocusSessionPartyGoalStrip extends StatelessWidget {
  const FocusSessionPartyGoalStrip({
    super.key,
    required this.party,
    required this.tokens,
  });

  final PartyState party;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PartyGoal? goal = party.room.goal;
    final double factor = (party.goalProgress ?? 0).clamp(0.0, 1.0);
    String goalLabel = '';
    String doneLabel = '';
    if (goal != null) {
      if (goal.kind == PartyGoalKind.duration) {
        goalLabel = l10n.focusSessionPartyGoalMinutes(goal.targetMinutes);
        doneLabel = l10n.focusSessionPartyGoalDoneMinutes(
          (goal.targetMinutes * factor).round(),
        );
      } else {
        goalLabel = l10n.focusSessionPartyGoalKm(_km(goal.targetKm));
        doneLabel = l10n.focusSessionPartyGoalDoneKm(
          _km(goal.targetKm * factor),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 8,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: factor,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Text(
              goalLabel,
              style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
            ),
            const Spacer(),
            Text(
              doneLabel,
              style: AppTextStyles.mono(size: 10.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ],
    );
  }

  static String _km(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}
