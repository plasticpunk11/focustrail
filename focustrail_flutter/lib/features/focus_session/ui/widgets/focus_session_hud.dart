import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 海拔/天气感官条（暂停遮罩之下，地图之上）。
class FocusSessionSensoryStrip extends StatelessWidget {
  const FocusSessionSensoryStrip({
    super.key,
    required this.elevationM,
    required this.weather,
    required this.tokens,
  });

  final double elevationM;
  final String weather;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.bgSurface.withValues(alpha: 0.7)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(LucideIcons.mountain, size: 15, color: tokens.inkSecondary),
            const SizedBox(width: 7),
            Text(
              AppLocalizations.of(
                context,
              ).commonElevationMeters(elevationM.round()),
              style: AppTextStyles.mono(size: 11.5, color: tokens.inkPrimary),
            ),
            Text(
              ' · ',
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            Text(
              weather,
              style: AppTextStyles.sans(size: 11.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// 暂停时全屏遮罩：标题 + 提示。
class FocusSessionPauseMask extends StatelessWidget {
  const FocusSessionPauseMask({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: const Color(0xFF000000).withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.focusSessionPausedTitle,
              style: AppTextStyles.editorial(
                size: 20,
                weight: FontWeight.w600,
                color: const Color(0xFFFFFFFF),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.focusSessionPausedHint,
              style: AppTextStyles.sans(
                size: 12,
                color: const Color(0xFFFFFFFF).withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
