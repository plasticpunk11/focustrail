import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/motion.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

/// 日 / 周 / 月 / 自定义四项等宽分段（44px 高，无「年」、无标签胶囊）。
class ArchivePeriodFilter extends StatelessWidget {
  const ArchivePeriodFilter({
    super.key,
    required this.period,
    required this.onPeriodSelected,
  });

  final ArchivePeriod period;
  final ValueChanged<ArchivePeriod> onPeriodSelected;

  static const List<ArchivePeriod> options = <ArchivePeriod>[
    ArchivePeriod.day,
    ArchivePeriod.week,
    ArchivePeriod.month,
    ArchivePeriod.custom,
  ];

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final Duration motion = media != null && media.disableAnimations
        ? Duration.zero
        : FtMotion.instant;

    return Semantics(
      label: l10n.archivePeriodSemantics,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: <Widget>[
            for (final ArchivePeriod option in options)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: option == period,
                  child: GestureDetector(
                    key: ValueKey<String>('archive-range-${option.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPeriodSelected(option),
                    child: AnimatedContainer(
                      duration: motion,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: option == period
                            ? tokens.bgSurface
                            : const Color(0x00000000),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: option == period && !tokens.isDark
                            ? const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x120B0B0C),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          archivePeriodShortLabel(l10n, option),
                          maxLines: 1,
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w500,
                            color: option == period
                                ? tokens.inkPrimary
                                : tokens.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
