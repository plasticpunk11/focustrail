import 'package:flutter/widgets.dart' hide Route;
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/party/party_avatar.dart';
import 'party_settle_models.dart';

/// 结伴结算成员里程列表区块。
class PartySettleMemberSection extends StatelessWidget {
  const PartySettleMemberSection({
    super.key,
    required this.rows,
    required this.tokens,
  });

  final List<PartyMemberRowData> rows;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) Container(height: 1, color: tokens.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  PartyAvatar(avatarId: rows[i].avatarId, size: 34),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          rows[i].isSelf
                              ? l10n.partyMemberSelfName(rows[i].nickname)
                              : rows[i].nickname,
                          style: AppTextStyles.sans(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          rows[i].subtitle,
                          style: AppTextStyles.sans(
                            size: 10.5,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(rows[i].runMeters / 1000).toStringAsFixed(1)} km',
                    style: AppTextStyles.mono(
                      size: 13,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
