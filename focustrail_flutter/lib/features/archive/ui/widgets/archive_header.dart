import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

class ArchiveHeader extends StatelessWidget {
  const ArchiveHeader({super.key, required this.window});

  final ArchiveRangeWindow window;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    LucideIcons.barChart3,
                    size: 14,
                    color: tokens.inkPrimary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.archiveDataLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w500,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                l10n.archiveAnalysisTitle,
                style: AppTextStyles.sans(
                  size: 34,
                  weight: FontWeight.w600,
                  height: 1.2,
                  letterSpacing: -1.19,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // P5-5：区间标签在 2.0× 下比剩余空间宽，改为等比缩小。
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topRight,
            child: Container(
              constraints: const BoxConstraints(minHeight: 34),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: tokens.bgSurface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: tokens.hairline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    LucideIcons.calendar,
                    size: 13,
                    color: tokens.inkSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    archiveRangeLabel(context, window),
                    maxLines: 1,
                    style: AppTextStyles.sans(
                      size: 12,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
