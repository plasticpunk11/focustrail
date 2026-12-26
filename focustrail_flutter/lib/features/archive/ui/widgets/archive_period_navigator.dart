import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 周期导航：‹ [ 周期标签 ⌄ ] ›，三者均 44px 热区。
class ArchivePeriodNavigator extends StatelessWidget {
  const ArchivePeriodNavigator({
    super.key,
    required this.label,
    required this.canGoPrev,
    required this.canGoNext,
    required this.onPrev,
    required this.onNext,
    required this.onOpenPicker,
  });

  final String label;
  final bool canGoPrev;
  final bool canGoNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onOpenPicker;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        _ArrowButton(
          key: const ValueKey<String>('archive-nav-prev'),
          icon: LucideIcons.chevronLeft,
          label: l10n.archivePreviousPeriod,
          enabled: canGoPrev,
          tokens: tokens,
          onTap: onPrev,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            button: true,
            label: l10n.archiveOpenDatePicker,
            child: GestureDetector(
              key: const ValueKey<String>('archive-nav-period'),
              behavior: HitTestBehavior.opaque,
              onTap: onOpenPicker,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      LucideIcons.calendar,
                      size: 15,
                      color: tokens.inkSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronDown,
                      size: 15,
                      color: tokens.inkSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _ArrowButton(
          key: const ValueKey<String>('archive-nav-next'),
          icon: LucideIcons.chevronRight,
          label: l10n.archiveNextPeriod,
          enabled: canGoNext,
          tokens: tokens,
          onTap: onNext,
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.tokens,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.hairline),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? tokens.inkPrimary
                : tokens.inkMuted.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}
