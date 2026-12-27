import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../domain/models/roam_session_spec.dart';
import '../../../domain/support/roam_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/overlay/overlay_controller.dart';

/// 漫游会话入口占位（M2）：展示已生成的 `RoamSessionSpec`（地点、合成路线、
/// 目标里程、路过点数量），不实现 M3 的 3D 追尾相机 / HUD / encounter toast / 快照。
///
/// M3 用真正的漫游专注页替换本视图，`RoamSessionOverlay` 载荷保持不变。
class RoamSessionPlaceholderView extends ConsumerWidget {
  const RoamSessionPlaceholderView({super.key, required this.spec});

  final RoamSessionSpec spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlaceCopy copy = roamPlaceCopy(l10n, spec.place);
    final int plannedMinutes = roamPlannedMinutes(
      mode: spec.config.timerMode,
      durationMinutes: spec.config.durationMinutes,
      pomoPeriod: spec.config.pomodoroFocusMinutes,
    );
    final String km = (spec.targetMeters / 1000).toStringAsFixed(1);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      AppIconButton(
                        key: const Key('roam-session-close'),
                        icon: LucideIcons.x,
                        label: l10n.roamSessionClose,
                        size: 20,
                        onPressed: () => ref
                            .read(overlayControllerProvider.notifier)
                            .closeIfContains<RoamSessionOverlay>(),
                      ),
                      const Spacer(),
                      Text(
                        l10n.roamFocusTitle,
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w600,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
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
                                      0xFFFFB020,
                                    ).withValues(alpha: 0.5),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${copy.englishName} · ${copy.region}',
                                style: AppTextStyles.sans(
                                  size: 11.5,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          copy.name,
                          key: const Key('roam-session-place-name'),
                          style: AppTextStyles.editorial(
                            size: 28,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.roamNoDestinationHint,
                          style: AppTextStyles.sans(
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: tokens.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StatRow(
                          icon: LucideIcons.timer,
                          label: l10n.roamDurationMinutes(plannedMinutes),
                        ),
                        const SizedBox(height: 8),
                        _StatRow(
                          icon: LucideIcons.footprints,
                          label: l10n.roamTargetDistance(km),
                        ),
                        const SizedBox(height: 8),
                        _StatRow(
                          icon: LucideIcons.mapPin,
                          label: l10n.roamSessionEncounters(
                            spec.encounters.length,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.roamSessionPlaceholderTitle,
                          key: const Key('roam-session-placeholder-title'),
                          style: AppTextStyles.sans(
                            size: 13,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.roamSessionPlaceholderBody,
                          style: AppTextStyles.sans(
                            size: 11.5,
                            height: 1.5,
                            color: tokens.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          spec.routeId,
                          key: const Key('roam-session-route-id'),
                          style: AppTextStyles.mono(
                            size: 10,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AppButton(
                    key: const Key('roam-session-done'),
                    label: l10n.commonClose,
                    variant: AppButtonVariant.outline,
                    expand: true,
                    onPressed: () => ref
                        .read(overlayControllerProvider.notifier)
                        .closeIfContains<RoamSessionOverlay>(),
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
