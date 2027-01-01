import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../theme/schedule_palette.dart';

/// 标签管理：改名、换色、新增与删除（被引用时归档）。
class ScheduleTagManagerSheet extends ConsumerStatefulWidget {
  const ScheduleTagManagerSheet({super.key});

  static Future<void> show(BuildContext context) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) => const ScheduleTagManagerSheet(),
  );

  @override
  ConsumerState<ScheduleTagManagerSheet> createState() =>
      _ScheduleTagManagerSheetState();
}

class _ScheduleTagManagerSheetState
    extends ConsumerState<ScheduleTagManagerSheet> {
  final TextEditingController _editName = TextEditingController();
  final TextEditingController _newName = TextEditingController();
  String? _editingId;
  String? _confirmDeleteId;
  TagColorKey _draftColor = TagColorKey.obsidian;

  @override
  void dispose() {
    _editName.dispose();
    _newName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FocusTag> tags = ref.watch(selectableFocusTagsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.scheduleTagManagerTitle,
          style: AppTextStyles.editorial(
            size: 20,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.scheduleTagManagerSubtitle,
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 14),
        for (final FocusTag tag in tags) ...<Widget>[
          _TagRow(
            tag: tag,
            tokens: tokens,
            editing: _editingId == tag.id,
            confirming: _confirmDeleteId == tag.id,
            onEdit: () {
              setState(() {
                if (_editingId == tag.id) {
                  _editingId = null;
                } else {
                  _editingId = tag.id;
                  _confirmDeleteId = null;
                  _editName.text = tag.name;
                  _draftColor = tag.colorKey;
                }
              });
            },
            onDelete: () {
              if (_confirmDeleteId == tag.id) {
                ref.read(focusStoreProvider).deleteFocusTag(tag.id);
                setState(() {
                  _confirmDeleteId = null;
                  if (_editingId == tag.id) _editingId = null;
                });
                return;
              }
              setState(() {
                _confirmDeleteId = tag.id;
                _editingId = null;
              });
            },
          ),
          if (_editingId == tag.id)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppInput(
                    controller: _editName,
                    label: l10n.scheduleTagManagerNameLabel,
                    placeholder: l10n.scheduleTagManagerNamePlaceholder,
                  ),
                  const SizedBox(height: 8),
                  _ColorPicker(
                    selected: _draftColor,
                    tokens: tokens,
                    onSelect: (TagColorKey key) =>
                        setState(() => _draftColor = key),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          label: l10n.commonCancel,
                          variant: AppButtonVariant.ghost,
                          height: 38,
                          onPressed: () => setState(() => _editingId = null),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: l10n.commonSave,
                          height: 38,
                          labelColor: tokens.ctaInk,
                          onPressed: () {
                            final String name = _editName.text.trim();
                            if (name.isEmpty) return;
                            ref
                                .read(focusStoreProvider)
                                .updateFocusTag(
                                  tag.copyWith(
                                    name: name,
                                    colorKey: _draftColor,
                                  ),
                                );
                            setState(() => _editingId = null);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: tokens.bgElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tokens.hairline, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.scheduleTagManagerAddSection,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppInput(
                      controller: _newName,
                      label: l10n.scheduleTagManagerNewLabel,
                      placeholder: l10n.scheduleTagManagerNewPlaceholder,
                      onSubmitted: (String value) => _addTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: l10n.scheduleTagManagerAddButton,
                    height: 40,
                    labelColor: tokens.ctaInk,
                    onPressed: _addTag,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _addTag() {
    final String name = _newName.text.trim();
    if (name.isEmpty) return;
    ref.read(focusStoreProvider).addFocusTag(name);
    _newName.clear();
    setState(() {});
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.tag,
    required this.tokens,
    required this.editing,
    required this.confirming,
    required this.onEdit,
    required this.onDelete,
  });

  final FocusTag tag;
  final DesignTokens tokens;
  final bool editing;
  final bool confirming;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Color dot = scheduleTagTheme(context, tag.colorKey).dot;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: editing ? tokens.bgElevated : tokens.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              tag.name,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          if (confirming) ...<Widget>[
            GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: tokens.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalizations.of(context).scheduleTagManagerConfirmDelete,
                  style: AppTextStyles.sans(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: tokens.danger,
                  ),
                ),
              ),
            ),
          ] else ...<Widget>[
            GestureDetector(
              onTap: onEdit,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: AppIcon(
                  editing
                      ? const KubaiLineIcon(KubaiLineIcons.chevronUp)
                      : const KubaiLineIcon(KubaiLineIcons.pencil),
                  size: 14,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
            GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: AppIcon(
                  const KubaiLineIcon(KubaiLineIcons.trash),
                  size: 14,
                  color: tokens.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.selected,
    required this.tokens,
    required this.onSelect,
  });

  final TagColorKey selected;
  final DesignTokens tokens;
  final ValueChanged<TagColorKey> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final TagColorKey key in TagColorKey.values)
          GestureDetector(
            onTap: () => onSelect(key),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: scheduleTagTheme(context, key).dot,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected == key ? tokens.inkPrimary : tokens.bgSurface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
