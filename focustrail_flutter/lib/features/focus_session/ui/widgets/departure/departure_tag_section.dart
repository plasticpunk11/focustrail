import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_action_surface.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_input.dart';
import '../../../../../domain/models/focus_tag.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import 'departure_developer_section.dart';
import 'departure_shared.dart';

/// 出发第 2 步：标签区块 + 开发者/防分心区块。
class DepartureTagStep extends StatelessWidget {
  const DepartureTagStep({
    super.key,
    required this.tags,
    required this.selectedTagId,
    required this.addingTag,
    required this.newTagController,
    required this.devExpanded,
    required this.graceSeconds,
    required this.focusModeSync,
    required this.speedMultiplier,
    required this.onToggleAddingTag,
    required this.onCreateTag,
    required this.onSelectTag,
    required this.onDeleteTag,
    required this.onToggleDevExpanded,
    required this.onFocusModeSyncChanged,
    required this.onSpeedMultiplierChanged,
  });

  final List<FocusTag> tags;
  final String selectedTagId;
  final bool addingTag;
  final TextEditingController newTagController;
  final bool devExpanded;
  final int graceSeconds;
  final bool focusModeSync;
  final int speedMultiplier;
  final VoidCallback onToggleAddingTag;
  final VoidCallback onCreateTag;
  final ValueChanged<FocusTag> onSelectTag;
  final ValueChanged<FocusTag> onDeleteTag;
  final VoidCallback onToggleDevExpanded;
  final ValueChanged<bool> onFocusModeSyncChanged;
  final ValueChanged<int> onSpeedMultiplierChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      children: <Widget>[
        DepartureTagSection(
          tags: tags,
          selectedTagId: selectedTagId,
          addingTag: addingTag,
          newTagController: newTagController,
          onToggleAddingTag: onToggleAddingTag,
          onCreateTag: onCreateTag,
          onSelectTag: onSelectTag,
          onDeleteTag: onDeleteTag,
        ),
        const SizedBox(height: 20),
        DepartureDeveloperSection(
          devExpanded: devExpanded,
          graceSeconds: graceSeconds,
          focusModeSync: focusModeSync,
          speedMultiplier: speedMultiplier,
          onToggleExpanded: onToggleDevExpanded,
          onFocusModeSyncChanged: onFocusModeSyncChanged,
          onSpeedMultiplierChanged: onSpeedMultiplierChanged,
        ),
      ],
    );
  }
}

/// 专注事务标签的选择、折叠展开与自定义标签增删。
class DepartureTagSection extends StatelessWidget {
  const DepartureTagSection({
    super.key,
    required this.tags,
    required this.selectedTagId,
    required this.addingTag,
    required this.newTagController,
    required this.onToggleAddingTag,
    required this.onCreateTag,
    required this.onSelectTag,
    required this.onDeleteTag,
  });

  final List<FocusTag> tags;
  final String selectedTagId;
  final bool addingTag;
  final TextEditingController newTagController;
  final VoidCallback onToggleAddingTag;
  final VoidCallback onCreateTag;
  final ValueChanged<FocusTag> onSelectTag;
  final ValueChanged<FocusTag> onDeleteTag;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            DepartureSectionLabel(
              icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.tag),
              label: l10n.focusSessionTagsSection,
            ),
            const Spacer(),
            AppButton(
              key: const Key('departure-toggle-add-tag'),
              label: addingTag ? l10n.commonCancel : l10n.focusSessionNewTag,
              variant: AppButtonVariant.ghost,
              height: 32,
              icon: addingTag
                  ? const KubaiLineIcon(KubaiLineIcons.x, size: 13)
                  : const KubaiLineIcon(KubaiLineIcons.plus, size: 13),
              onPressed: onToggleAddingTag,
            ),
          ],
        ),
        if (addingTag) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AppInput(
                  key: const Key('departure-new-tag-input'),
                  controller: newTagController,
                  maxLength: 10,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (String _) => onCreateTag(),
                  placeholder: l10n.focusSessionTagPlaceholder,
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                key: const Key('departure-add-tag'),
                label: l10n.commonAdd,
                height: 40,
                onPressed: onCreateTag,
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        _TagSelector(
          tags: tags,
          selectedTagId: selectedTagId,
          onSelect: onSelectTag,
          onDelete: onDeleteTag,
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.tag,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  final FocusTag tag;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: selected
          ? l10n.focusSessionTagSelected(tag.name)
          : tag.name,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0x00000000) : tokens.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              tag.name,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: selected ? tokens.ctaInk : tokens.inkSecondary,
              ),
            ),
            if (onDelete != null)
              GestureDetector(
                key: Key('departure-tag-delete-${tag.id}'),
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.x),
                    size: 13,
                    color: selected
                        ? tokens.ctaInk.withValues(alpha: 0.65)
                        : tokens.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TagSelector extends StatefulWidget {
  const _TagSelector({
    required this.tags,
    required this.selectedTagId,
    required this.onSelect,
    required this.onDelete,
  });

  final List<FocusTag> tags;
  final String selectedTagId;
  final ValueChanged<FocusTag> onSelect;
  final ValueChanged<FocusTag> onDelete;

  @override
  State<_TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<_TagSelector> {
  bool _expanded = false;

  static const double _runSpacing = 8;
  static const double _gap = 8;

  double _measure(String text, TextStyle style, {double extra = 0}) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width + extra;
  }

  double _chipWidth(FocusTag tag) => _measure(
    tag.name,
    AppTextStyles.sans(size: 12, weight: FontWeight.w600),
    extra: 24 + (tag.isCustom ? 17 : 0),
  );

  double _moreWidth(AppLocalizations l10n, int rest) => _measure(
    l10n.focusSessionMoreTags(rest),
    AppTextStyles.sans(size: 12, weight: FontWeight.w600),
    extra: 24,
  );

  int _rowsFor(List<double> widths, double maxWidth) {
    double line = 0;
    int rows = 1;
    for (final double w in widths) {
      if (line == 0) {
        line = w;
        continue;
      }
      if (line + _gap + w <= maxWidth) {
        line += _gap + w;
      } else {
        rows += 1;
        line = w;
        if (rows > 2) return rows;
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FocusTag> tags = widget.tags;
    if (tags.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final List<double> widths = <double>[
          for (final FocusTag tag in tags) _chipWidth(tag),
        ];
        final bool fitsTwoRows =
            maxWidth <= 0 || _rowsFor(widths, maxWidth) <= 2;

        if (_expanded || fitsTwoRows) {
          return Wrap(
            spacing: _gap,
            runSpacing: _runSpacing,
            children: <Widget>[
              for (final FocusTag tag in tags) _chip(tag),
              if (_expanded && !fitsTwoRows)
                _MoreChip(
                  label: l10n.commonCollapse,
                  onTap: () => setState(() => _expanded = false),
                ),
            ],
          );
        }

        int displayCount = 0;
        for (int i = tags.length; i >= 0; i--) {
          final int rest = tags.length - i;
          final List<double> candidate = <double>[
            ...widths.sublist(0, i),
            _moreWidth(l10n, rest),
          ];
          if (_rowsFor(candidate, maxWidth) <= 2) {
            displayCount = i;
            break;
          }
        }
        final int rest = tags.length - displayCount;
        return Wrap(
          spacing: _gap,
          runSpacing: _runSpacing,
          children: <Widget>[
            for (final FocusTag tag in tags.take(displayCount)) _chip(tag),
            _MoreChip(
              label: l10n.focusSessionMoreTags(rest),
              onTap: () => setState(() => _expanded = true),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(FocusTag tag) => _TagChip(
    tag: tag,
    selected: tag.id == widget.selectedTagId,
    onTap: () => widget.onSelect(tag),
    onDelete: tag.isCustom ? () => widget.onDelete(tag) : null,
  );
}

class _MoreChip extends StatelessWidget {
  const _MoreChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return AppActionSurface(
      onTap: onTap,
      radius: 12,
      semanticsLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.hairline),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
