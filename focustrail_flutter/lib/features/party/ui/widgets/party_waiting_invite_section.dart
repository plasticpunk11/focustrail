import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 等待厅邀请码卡片与复制/分享工具区。
class PartyInviteCodeCard extends StatelessWidget {
  const PartyInviteCodeCard({
    super.key,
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
              color: tokens.textMuted,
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
            style: AppTextStyles.sans(size: 11.5, color: tokens.textMuted),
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
                  icon: const KubaiLineIcon(KubaiLineIcons.copy, size: 15),
                  onPressed: onCopy,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppButton(
                  key: const Key('party-waiting-share-btn'),
                  label: l10n.partyWaitingShareLink,
                  height: 44,
                  icon: const KubaiLineIcon(KubaiLineIcons.share, size: 15),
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

class PartyInviteTools extends StatelessWidget {
  const PartyInviteTools({super.key, required this.onCopy});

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
                    color: tokens.textMuted,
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
