import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';
import 'archive_card.dart';

class ArchiveTrendCard extends StatelessWidget {
  const ArchiveTrendCard({
    super.key,
    required this.items,
    required this.maxMinutes,
    required this.rangeLabel,
    required this.selectedBarKey,
    required this.onSelectBar,
  });

  final List<ArchiveTrendItem> items;
  final int maxMinutes;
  final String rangeLabel;
  final String? selectedBarKey;
  final ValueChanged<String> onSelectBar;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration motion = _motion(context);
    final ArchiveTrendItem? selected = _selected(items, selectedBarKey);
    final String detail = selected == null
        ? l10n.archiveTrendSelectHint
        : l10n.archiveTrendDetail(
            archiveTrendLabel(l10n, selected),
            selected.minutes,
            selected.sessionsCount,
          );

    return ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ArchiveSectionHead(
            title: l10n.archiveTrendTitle,
            subtitle: l10n.archiveTrendSubtitle(rangeLabel),
            trailing: Icon(
              LucideIcons.barChart3,
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.bgElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                detail,
                style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int index = 0; index < items.length; index += 1)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: items.length > 10 ? 1 : 3,
                      ),
                      child: _TrendBar(
                        item: items[index],
                        maxMinutes: maxMinutes,
                        selected: items[index].key == selectedBarKey,
                        tokens: tokens,
                        motion: motion,
                        onTap: () => onSelectBar(items[index].key),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ArchiveTrendItem? _selected(
    List<ArchiveTrendItem> items,
    String? key,
  ) {
    if (key == null) return null;
    for (final ArchiveTrendItem item in items) {
      if (item.key == key) return item;
    }
    return null;
  }

  static Duration _motion(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    return media != null && media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({
    required this.item,
    required this.maxMinutes,
    required this.selected,
    required this.tokens,
    required this.motion,
    required this.onTap,
  });

  final ArchiveTrendItem item;
  final int maxMinutes;
  final bool selected;
  final DesignTokens tokens;
  final Duration motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double pct = item.minutes <= 0
        ? 0.02
        : (item.minutes / maxMinutes).clamp(0.08, 1.0);
    return Semantics(
      button: true,
      selected: selected,
      label: AppLocalizations.of(context).archiveTrendBarSemantics(
        archiveTrendLabel(AppLocalizations.of(context), item),
        item.minutes,
      ),
      child: GestureDetector(
        key: ValueKey<String>('archive-trend-${item.key}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double height = math.max(
                    3,
                    constraints.maxHeight * pct,
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 24),
                      child: AnimatedContainer(
                        duration: motion,
                        height: height,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: item.minutes <= 0
                              ? tokens.bgElevated
                              : (selected
                                    ? tokens.inkPrimary
                                    : tokens.inkPrimary.withValues(
                                        alpha: item.isCurrent ? 0.45 : 0.28,
                                      )),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                            bottomLeft: Radius.circular(3),
                            bottomRight: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 12,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Text(
                  archiveTrendAxisLabel(AppLocalizations.of(context), item),
                  maxLines: 1,
                  style: AppTextStyles.sans(
                    size: 11,
                    height: 1,
                    color: selected ? tokens.inkPrimary : tokens.inkMuted,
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
