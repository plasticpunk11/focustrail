import 'package:flutter/widgets.dart' hide Route;
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/party/party_avatar.dart';
import 'party_settle_models.dart';

/// 结伴结算路线/合影摘要头卡。
class PartySettleHeroSection extends StatelessWidget {
  const PartySettleHeroSection({
    super.key,
    required this.route,
    required this.members,
    required this.partnerCount,
    required this.tokens,
  });

  final Route route;
  final List<PartyMemberRowData> members;
  final int partnerCount;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    const double avatarSize = 58;
    const double overlap = 12;
    final double rowWidth = members.isEmpty
        ? 0
        : avatarSize + (members.length - 1) * (avatarSize - overlap);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
      decoration: BoxDecoration(
        // 结伴合影固定深色底（对齐 design-demo `.pfs-hero` 的 --ink），
        // 白字在明暗两套主题下都可读，避免深色主题 ctaBg 变浅导致白底白字。
        color: const Color(0xFF111113),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.partySettleHeroLabel,
            style: AppTextStyles.mono(
              size: 9.5,
              letterSpacing: 2.6,
              color: const Color(0x8CFFFFFF),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: avatarSize,
            width: rowWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                for (int i = 0; i < members.length; i++)
                  Positioned(
                    left: i * (avatarSize - overlap),
                    child: _HeroAvatar(
                      avatarId: members[i].avatarId,
                      isSelf: members[i].isSelf,
                      size: avatarSize,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.partySettleHeroTitle(route.name),
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 22,
              weight: FontWeight.w800,
              letterSpacing: -0.4,
              color: const Color(0xFFFFFFFF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.partySettleHeroMeta(
              now,
              partnerCount,
              route.distanceKm.toStringAsFixed(1),
            ),
            style: AppTextStyles.mono(
              size: 11.5,
              color: const Color(0xB3FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar({
    required this.avatarId,
    required this.isSelf,
    required this.size,
  });

  final String avatarId;
  final bool isSelf;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Widget avatar = PartyAvatar(
      avatarId: isSelf ? 'dark' : avatarId,
      size: size,
    );
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelf ? const Color(0xFFFFFFFF) : const Color(0x33FFFFFF),
        border: Border.all(
          color: isSelf ? const Color(0xFFFFFFFF) : const Color(0x66FFFFFF),
          width: 1.5,
        ),
      ),
      child: avatar,
    );
  }
}
