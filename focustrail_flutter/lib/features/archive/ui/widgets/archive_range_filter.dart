import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/motion.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

class ArchiveRangeFilter extends StatelessWidget {
  const ArchiveRangeFilter({
    super.key,
    required this.range,
    required this.tagFilter,
    required this.tags,
    required this.onRangeChanged,
    required this.onTagSelected,
  });

  final StatsRange range;
  final String tagFilter;
  final List<FocusTag> tags;
  final ValueChanged<StatsRange> onRangeChanged;
  final ValueChanged<String> onTagSelected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration motion = _motion(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          label: l10n.archiveRangeSemantics,
          container: true,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                for (final StatsRange option in StatsRange.values)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: option == range,
                      child: GestureDetector(
                        key: ValueKey<String>('archive-range-${option.wire}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onRangeChanged(option),
                        child: AnimatedContainer(
                          duration: motion,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: option == range
                                ? tokens.bgSurface
                                : const Color(0x00000000),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: option == range && !tokens.isDark
                                ? const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x120B0B0C),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            archiveRangeShortLabel(l10n, option),
                            style: AppTextStyles.sans(
                              size: 14,
                              weight: FontWeight.w500,
                              color: option == range
                                  ? tokens.inkPrimary
                                  : tokens.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                _TagChip(
                  key: const ValueKey<String>('archive-tag-all'),
                  label: l10n.archiveAllTags,
                  selected: tagFilter == ArchiveAnalytics.allTags,
                  tokens: tokens,
                  motion: motion,
                  onTap: () => onTagSelected(ArchiveAnalytics.allTags),
                ),
                for (final FocusTag tag in tags)
                  _TagChip(
                    key: ValueKey<String>('archive-tag-${tag.id}'),
                    label: archiveFocusTagName(l10n, tag),
                    selected: tagFilter == tag.id,
                    tokens: tokens,
                    motion: motion,
                    onTap: () => onTagSelected(tag.id),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Duration _motion(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    return media != null && media.disableAnimations
        ? Duration.zero
        : FtMotion.instant;
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    super.key,
    required this.label,
    required this.selected,
    required this.tokens,
    required this.motion,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final Duration motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: motion,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? tokens.bgElevated : const Color(0x00000000),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? const Color(0x00000000) : tokens.hairline,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w500,
                color: selected ? tokens.inkPrimary : tokens.inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
