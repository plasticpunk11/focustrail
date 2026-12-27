import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/providers.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/overlay/overlay_controller.dart';

/// 漫游结束占位结算（M3 最小返回）：展示时长 / 已漫游里程 / 路过数量，
/// 返回首页。M4 会替换为完整漫游结算页（路过列表 / 手账预览 / 海报 / 再漫游）。
class RoamSettlePlaceholderView extends ConsumerWidget {
  const RoamSettlePlaceholderView({
    super.key,
    required this.session,
    required this.placeId,
  });

  final RoamSession session;
  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlace? place = ref.watch(roamPlaceByIdProvider(placeId));
    final String placeName = place == null
        ? placeId
        : roamPlaceCopy(l10n, place).name;
    final int minutes = math
        .max(1, (session.effectiveSeconds / 60).round())
        .toInt();

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: tokens.bgSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: tokens.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: const Color(
                                      0xFFF59E0B,
                                    ).withValues(alpha: 0.45),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.roamSettleTitle,
                                key: const Key('roam-settle-title'),
                                style: AppTextStyles.sans(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          placeName,
                          key: const Key('roam-settle-place-name'),
                          style: AppTextStyles.editorial(
                            size: 28,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.roamSettleSubtitle(placeName),
                          style: AppTextStyles.sans(
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: tokens.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StatRow(
                          icon: LucideIcons.timer,
                          label: l10n.roamSettleDuration(minutes),
                        ),
                        const SizedBox(height: 8),
                        _StatRow(
                          icon: LucideIcons.footprints,
                          label: l10n.roamWalkedKm(
                            formatDistance(session.distanceM),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _StatRow(
                          icon: LucideIcons.mapPin,
                          label: l10n.roamSettleEncounters(
                            session.encounters.length,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AppButton(
                    key: const Key('roam-settle-back-home'),
                    label: l10n.roamSettleBackHome,
                    expand: true,
                    onPressed: () {
                      ref
                          .read(overlayControllerProvider.notifier)
                          .closeIfContains<RoamSettleOverlay>();
                      context.go(AppTab.home.path);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: tokens.inkSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12.5,
              weight: FontWeight.w500,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
