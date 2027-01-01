import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';
import '../archive_palette.dart';
import 'archive_card.dart';

class ArchiveTagCard extends StatelessWidget {
  const ArchiveTagCard({
    super.key,
    required this.items,
    required this.selectedTag,
    required this.filteredTagName,
    required this.onSelectTag,
  });

  final List<ArchiveTagItem> items;
  final String selectedTag;
  final String? filteredTagName;
  final ValueChanged<String> onSelectTag;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ArchiveSectionHead(
            title: l10n.archiveTagTitle,
            subtitle: filteredTagName == null
                ? l10n.archiveTagSubtitle
                : l10n.archiveTagFilteredSubtitle(filteredTagName!),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              l10n.archiveTagEmpty,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.5,
                color: tokens.textMuted,
              ),
            )
          else
            for (int index = 0; index < items.length; index += 1) ...<Widget>[
              if (index > 0) Container(height: 1, color: tokens.hairline),
              _TagRow(
                item: items[index],
                selected: items[index].tagId == selectedTag,
                tokens: tokens,
                onTap: () => onSelectTag(items[index].tagId),
              ),
            ],
        ],
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.item,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final ArchiveTagItem item;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.archiveTagMinutesPercent(item.minutes, item.pct),
      child: GestureDetector(
        key: ValueKey<String>('archive-tag-row-${item.tagId}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? tokens.bgElevated : const Color(0x00000000),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: ArchivePalette.colorFor(item.tagId, tokens),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      archiveTagName(l10n, item.tagId, item.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w500,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        l10n.archiveTagMinutesPercent(item.minutes, item.pct),
                        maxLines: 1,
                        style: AppTextStyles.mono(
                          size: 12,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 4,
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) =>
                            Container(
                              width: constraints.maxWidth * (item.pct / 100),
                              decoration: BoxDecoration(
                                color: selected
                                    ? tokens.inkPrimary
                                    : ArchivePalette.colorFor(
                                        item.tagId,
                                        tokens,
                                      ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
