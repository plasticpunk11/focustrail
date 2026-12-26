import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../domain/services/journal_layout_engine.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_generation_copy_l10n.dart';
import '../../controller/journal_studio_controller.dart';
import '../../controller/journal_studio_state.dart';
import '../canvas/journal_canvas_palette.dart';
import '../journal_feedback.dart';
import '../passport/journal_achievement_l10n.dart';
import 'journal_text_editor.dart';
import 'journal_trip_picker.dart';

part 'journal_tool_panels.dart';

class JournalToolDock extends StatelessWidget {
  const JournalToolDock({
    super.key,
    required this.state,
    required this.controller,
  });

  final JournalStudioState state;
  final JournalStudioController controller;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: context.tokens.bgSurface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // 固定高度，避免按下选中时舞台收缩、拖动坐标系突然变化。
            SizedBox(
              height: 48,
              child: state.selectedId == null
                  ? null
                  : _SelectionBar(state: state, controller: controller),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              child: state.activeTool == JournalTool.none
                  ? const SizedBox(width: double.infinity)
                  : SizedBox(
                      height: 156,
                      child: _ToolPanel(state: state, controller: controller),
                    ),
            ),
            SizedBox(
              height: 66,
              child: Row(
                children: <Widget>[
                  _DockButton(
                    icon: LucideIcons.map,
                    label: l10n.journalToolTrip,
                    active: state.activeTool == JournalTool.trip,
                    onTap: () => controller.setActiveTool(JournalTool.trip),
                  ),
                  _DockButton(
                    icon: LucideIcons.layoutTemplate,
                    label: l10n.journalToolTemplate,
                    active: state.activeTool == JournalTool.template,
                    onTap: () => controller.setActiveTool(JournalTool.template),
                  ),
                  _DockButton(
                    icon: LucideIcons.imagePlus,
                    label: l10n.journalToolSticker,
                    active: state.activeTool == JournalTool.sticker,
                    onTap: () => controller.setActiveTool(JournalTool.sticker),
                  ),
                  _DockButton(
                    icon: LucideIcons.frame,
                    label: l10n.journalToolFrame,
                    active: state.activeTool == JournalTool.frame,
                    onTap: () => controller.setActiveTool(JournalTool.frame),
                  ),
                  _DockButton(
                    icon: LucideIcons.brush,
                    label: l10n.journalToolBrush,
                    active: state.activeTool == JournalTool.brush,
                    onTap: () => controller.setActiveTool(JournalTool.brush),
                  ),
                  _DockButton(
                    icon: LucideIcons.palette,
                    label: l10n.journalToolStyle,
                    active: state.activeTool == JournalTool.style,
                    onTap: () => controller.setActiveTool(JournalTool.style),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 20,
                color: active ? tokens.inkPrimary : tokens.inkMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: active ? tokens.inkPrimary : tokens.inkMuted,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.state, required this.controller});

  final JournalStudioState state;
  final JournalStudioController controller;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          AppIconButton(
            icon: LucideIcons.pencil,
            label: l10n.journalEditText,
            size: 17,
            hitSize: 48,
            onPressed: () => editSelectedJournalText(context, controller),
          ),
          AppIconButton(
            icon: LucideIcons.rotateCcw,
            label: l10n.journalRotateLeft,
            size: 17,
            hitSize: 48,
            onPressed: () => controller.rotateSelected(-5),
          ),
          AppIconButton(
            icon: LucideIcons.rotateCw,
            label: l10n.journalRotateRight,
            size: 17,
            hitSize: 48,
            onPressed: () => controller.rotateSelected(5),
          ),
          AppIconButton(
            icon: LucideIcons.arrowUp,
            label: l10n.journalLayerUp,
            size: 17,
            hitSize: 48,
            onPressed: () => controller.nudgeLayer(up: true),
          ),
          AppIconButton(
            icon: LucideIcons.arrowDown,
            label: l10n.journalLayerDown,
            size: 17,
            hitSize: 48,
            onPressed: () => controller.nudgeLayer(up: false),
          ),
          AppIconButton(
            icon: LucideIcons.trash2,
            label: l10n.journalDeleteElement,
            size: 17,
            hitSize: 48,
            onPressed: controller.deleteSelected,
          ),
        ],
      ),
    );
  }
}
