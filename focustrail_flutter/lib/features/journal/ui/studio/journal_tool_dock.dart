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

class _ToolPanel extends ConsumerWidget {
  const _ToolPanel({required this.state, required this.controller});

  final JournalStudioState state;
  final JournalStudioController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (state.activeTool) {
      case JournalTool.trip:
        return _HorizontalOptions(
          title: l10n.journalToolTrip,
          children: <Widget>[
            _ActionChip(
              key: const ValueKey<String>('journal-trip-picker'),
              label: state.trip.title,
              icon: LucideIcons.route,
              onTap: () async {
                final route = await showJournalTripPicker(context, ref);
                if (route != null) {
                  await controller.changeRoute(route);
                }
              },
            ),
            for (final (String, String, String) mix
                in <(String, String, String)>[
                  ('mix-1p-3t', l10n.journalMix1p, l10n.journalMix1pDesc),
                  ('mix-2p-map', l10n.journalMix2p, l10n.journalMix2pDesc),
                  ('mix-3p-2t', l10n.journalMix3p, l10n.journalMix3pDesc),
                  ('mix-4p-1t', l10n.journalMix4p, l10n.journalMix4pDesc),
                ])
              _MixChip(
                key: ValueKey<String>('journal-mix-${mix.$1}'),
                label: mix.$2,
                description: mix.$3,
                onTap: () => controller.selectDiverseMix(mix.$1),
              ),
          ],
        );
      case JournalTool.template:
        final JournalTemplateId activeId = normalizeJournalTemplateId(
          state.templateId,
        );
        final JournalVariantTheme activeTheme = getJournalTemplateVariantTheme(
          activeId,
          state.styleVariant,
        );
        final int variantNum = ((state.styleVariant % 3) + 3) % 3 + 1;
        return _HorizontalOptions(
          title: l10n.journalToolTemplate,
          children: <Widget>[
            _RemixActionChip(
              key: const ValueKey<String>('journal-random-remix'),
              label: l10n.journalRemix,
              onTap: controller.randomRemix,
            ),
            _CycleVariantChip(
              key: const ValueKey<String>('journal-cycle-variant'),
              label: l10n.journalSameLayoutCycle,
              subtitle:
                  '${journalVariantLabel(l10n, activeTheme.label)} $variantNum/3',
              onTap: controller.cycleVariant,
            ),
            const _ToolDivider(),
            for (final JournalTemplateBlueprint blueprint
                in kJournalLayoutTemplates)
              _TemplateCard(
                key: ValueKey<String>('journal-template-${blueprint.id.wire}'),
                blueprint: blueprint,
                selected: activeId == blueprint.id,
                title: journalTemplateLabel(l10n, blueprint.label),
                description: journalTemplateDescription(l10n, blueprint.desc),
                subtitle: activeId == blueprint.id
                    ? '${journalVariantLabel(l10n, activeTheme.label)} · '
                          '${l10n.journalStyleVariantCount(variantNum)}'
                    : '${journalGenreLabel(l10n, blueprint.genre)} · '
                          '${l10n.journalPhotoCountUnit(blueprint.photoCount)}'
                          '${blueprint.hasMap ? ' · ${l10n.journalHasMapBadge}' : ''}',
                onTap: () => controller.selectTemplate(blueprint.id),
              ),
          ],
        );
      case JournalTool.style:
        return _PanelShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _PanelTitle(l10n.journalPaper),
              const SizedBox(height: 6),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    for (final JournalPaperStyle paper
                        in JournalPaperStyle.values)
                      _SwatchChip(
                        selected: state.paperStyle == paper,
                        color: journalPaperSpec(paper).background,
                        label: journalOptionLabel(l10n, paper),
                        locked:
                            _paperAchievement(paper) != null &&
                            !(ref
                                    .watch(journalClaimedAchievementsProvider)
                                    .valueOrNull
                                    ?.containsKey(_paperAchievement(paper)) ??
                                false),
                        onTap: () {
                          final String? achievement = _paperAchievement(paper);
                          final claimed = ref
                              .read(journalClaimedAchievementsProvider)
                              .valueOrNull;
                          if (achievement != null &&
                              !(claimed?.containsKey(achievement) ?? false)) {
                            _showLockedReward(context, achievement);
                            return;
                          }
                          controller.selectPaper(paper);
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    for (final JournalFontStyle font in JournalFontStyle.values)
                      _ActionChip(
                        label: journalOptionLabel(l10n, font),
                        selected: state.fontStyle == font,
                        onTap: () => controller.selectFont(font),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      case JournalTool.frame:
        final JournalElement? selected = state.selectedId == null
            ? null
            : state.elements
                  .where((JournalElement e) => e.id == state.selectedId)
                  .firstOrNull;
        if (selected is! JournalPhotoElement) {
          return _PanelShell(
            child: Center(child: Text(l10n.journalReplacePhoto)),
          );
        }
        return _HorizontalOptions(
          title: l10n.journalFrame,
          children: <Widget>[
            _ActionChip(
              key: const ValueKey<String>('journal-replace-photo'),
              label: l10n.journalReplacePhoto,
              icon: LucideIcons.image,
              onTap: () async {
                final photo = await showJournalPhotoPicker(context, state.trip);
                if (photo != null && context.mounted) {
                  controller.replaceElement(
                    _copyPhoto(
                      selected,
                      src: photo.src,
                      alt: photo.alt,
                      caption: photo.caption,
                    ),
                  );
                }
              },
            ),
            for (final JournalPhotoFrameStyle frame
                in JournalPhotoFrameStyle.values)
              _ActionChip(
                label: journalOptionLabel(l10n, frame),
                selected: selected.frameStyle == frame,
                onTap: () => controller.replaceElement(
                  _copyPhoto(selected, frameStyle: frame),
                  countFrame: true,
                ),
              ),
            for (final JournalTapeStyle tape in JournalTapeStyle.values)
              _ActionChip(
                label: journalOptionLabel(l10n, tape),
                selected: selected.tapeStyle == tape,
                onTap: () => controller.replaceElement(
                  _copyPhoto(selected, tapeStyle: tape),
                  countFrame: true,
                ),
              ),
          ],
        );
      case JournalTool.brush:
        return _HorizontalOptions(
          title: l10n.journalToolBrush,
          children: <Widget>[
            _ActionChip(
              label: state.brushMode == JournalBrushMode.highlighter
                  ? l10n.journalBrushHighlighter
                  : l10n.journalBrushPen,
              icon: LucideIcons.highlighter,
              selected: state.brushMode == JournalBrushMode.highlighter,
              onTap: () => controller.setBrushMode(
                state.brushMode == JournalBrushMode.highlighter
                    ? JournalBrushMode.pen
                    : JournalBrushMode.highlighter,
              ),
            ),
            for (final String color in const <String>[
              '#42C74E',
              '#D14545',
              '#EAB308',
              '#2563EB',
              '#1F2924',
              '#EC6D84',
            ])
              _ColorChip(
                color: color,
                selected: state.brushColor.toUpperCase() == color,
                onTap: () => controller.setBrushColor(color),
              ),
            for (final (double width, String label) in <(double, String)>[
              (3, l10n.journalBrushWidthFine),
              (6, l10n.journalBrushWidthMedium),
              (10, l10n.journalBrushWidthBold),
            ])
              _ActionChip(
                label: label,
                selected: state.brushWidth == width,
                onTap: () => controller.setBrushWidth(width),
              ),
            _ActionChip(
              label: l10n.journalBrushUndo,
              icon: LucideIcons.undo2,
              onTap: controller.undoLastStroke,
            ),
            _ActionChip(
              label: l10n.journalBrushClear,
              icon: LucideIcons.trash2,
              onTap: controller.clearStrokes,
            ),
          ],
        );
      case JournalTool.sticker:
        return _HorizontalOptions(
          title: l10n.journalToolSticker,
          children: <Widget>[
            for (final JournalDoodleKind kind in JournalDoodleKind.values)
              _ActionChip(
                label: journalOptionLabel(l10n, kind),
                icon:
                    _doodleAchievement(kind) != null &&
                        !(ref
                                .watch(journalClaimedAchievementsProvider)
                                .valueOrNull
                                ?.containsKey(_doodleAchievement(kind)) ??
                            false)
                    ? LucideIcons.lock
                    : LucideIcons.sparkles,
                onTap: () {
                  final String? achievement = _doodleAchievement(kind);
                  final claimed = ref
                      .read(journalClaimedAchievementsProvider)
                      .valueOrNull;
                  if (achievement != null &&
                      !(claimed?.containsKey(achievement) ?? false)) {
                    _showLockedReward(context, achievement);
                    return;
                  }
                  controller.addElement(
                    JournalDoodleElement(
                      id: 'doodle-${DateTime.now().microsecondsSinceEpoch}',
                      x: 170,
                      y: 280,
                      width: 48,
                      rotation: 0,
                      zIndex: 20,
                      kind: kind,
                      color: '#1F2924',
                    ),
                  );
                },
              ),
            _ActionChip(
              label: l10n.journalAddPhoto,
              icon: LucideIcons.image,
              onTap: () async {
                final photo = await showJournalPhotoPicker(context, state.trip);
                if (photo != null) {
                  controller.addElement(
                    JournalPhotoElement(
                      id: 'photo-${DateTime.now().microsecondsSinceEpoch}',
                      x: 112,
                      y: 230,
                      width: 174,
                      rotation: 0,
                      zIndex: 20,
                      src: photo.src,
                      alt: photo.alt,
                      caption: photo.caption,
                      frameStyle: JournalPhotoFrameStyle.polaroid,
                      tapeStyle: JournalTapeStyle.yellowDots,
                      height: 142,
                    ),
                  );
                }
              },
            ),
          ],
        );
      case JournalTool.none:
        return const SizedBox.shrink();
    }
  }

  JournalPhotoElement _copyPhoto(
    JournalPhotoElement photo, {
    JournalPhotoFrameStyle? frameStyle,
    JournalTapeStyle? tapeStyle,
    String? src,
    String? alt,
    String? caption,
  }) {
    final json = photo.toJson();
    if (frameStyle != null) json['frameStyle'] = frameStyle.wire;
    if (tapeStyle != null) json['tapeStyle'] = tapeStyle.wire;
    if (src != null) json['src'] = src;
    if (alt != null) json['alt'] = alt;
    if (caption != null) json['caption'] = caption;
    return JournalElement.fromJson(json) as JournalPhotoElement;
  }
}

class _PanelShell extends StatelessWidget {
  const _PanelShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: child);
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: context.tokens.inkSecondary,
    ),
  );
}

class _HorizontalOptions extends StatelessWidget {
  const _HorizontalOptions({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _PanelShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _PanelTitle(title),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                for (final Widget child in children) ...<Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: child,
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? tokens.inkPrimary : tokens.bgCanvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.hairline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? tokens.bgSurface : tokens.inkSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? tokens.bgSurface : tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MixChip extends StatelessWidget {
  const _MixChip({
    super.key,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: '$label, $description',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64, maxWidth: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  height: 1.2,
                  color: tokens.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolDivider extends StatelessWidget {
  const _ToolDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: context.tokens.hairline);
}

class _RemixActionChip extends StatelessWidget {
  const _RemixActionChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: tokens.ctaBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(LucideIcons.shuffle, size: 16, color: tokens.ctaInk),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: tokens.ctaInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CycleVariantChip extends StatelessWidget {
  const _CycleVariantChip({
    super.key,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: '$label, $subtitle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.inkPrimary),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(LucideIcons.palette, size: 16, color: tokens.inkPrimary),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(fontSize: 9.5, color: tokens.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    super.key,
    required this.blueprint,
    required this.selected,
    required this.title,
    required this.description,
    required this.subtitle,
    required this.onTap,
  });

  final JournalTemplateBlueprint blueprint;
  final bool selected;
  final String title;
  final String description;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $subtitle, $description',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64, maxWidth: 210),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : tokens.bgCanvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? tokens.inkPrimary : tokens.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _TemplateWireframeThumb(blueprint: blueprint),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1.2,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateWireframeThumb extends StatelessWidget {
  const _TemplateWireframeThumb({required this.blueprint});

  final JournalTemplateBlueprint blueprint;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Color rawPaper = JournalCanvasPalette.parseHex(blueprint.paperSwatch);
    final Color paper = Color.lerp(tokens.bgSurface, rawPaper, 0.35)!;
    final Color accent = JournalCanvasPalette.remapDecorative(
      JournalCanvasPalette.parseHex(blueprint.accentSwatch),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: 32,
        height: 48,
        child: CustomPaint(
          painter: _TemplateWireframePainter(
            wireframe: blueprint.wireframe,
            paper: paper,
            surface: tokens.bgSurface,
            accent: accent,
            ink: tokens.inkPrimary,
            block: tokens.inkPrimary.withValues(
              alpha: tokens.isDark ? 0.22 : 0.14,
            ),
          ),
        ),
      ),
    );
  }
}

class _TemplateWireframePainter extends CustomPainter {
  const _TemplateWireframePainter({
    required this.wireframe,
    required this.paper,
    required this.surface,
    required this.accent,
    required this.ink,
    required this.block,
  });

  final JournalTemplateWireframe wireframe;
  final Color paper;
  final Color surface;
  final Color accent;
  final Color ink;
  final Color block;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    final Paint softLine = Paint()..color = ink.withValues(alpha: 0.26);
    final Paint strongLine = Paint()..color = ink.withValues(alpha: 0.42);
    final Paint blockPaint = Paint()..color = block;
    final Paint surfacePaint = Paint()..color = surface.withValues(alpha: 0.8);
    final Paint accentPaint = Paint()..color = accent.withValues(alpha: 0.7);
    final Paint darkStrip = Paint()..color = const Color(0xFF151716);

    void box(
      double x,
      double y,
      double w,
      double h,
      Paint paint, {
      double radius = 1,
    }) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        paint,
      );
    }

    void line(double x, double y, double w, {double h = 1.5, Paint? paint}) {
      box(x, y, w, h, paint ?? softLine, radius: h / 2);
    }

    void rotatedBox(
      Offset center,
      double w,
      double h,
      double angle,
      Paint paint,
    ) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        paint,
      );
      canvas.restore();
    }

    switch (wireframe) {
      case JournalTemplateWireframe.mapHero:
        box(3, 3, 26, 12, blockPaint, radius: 2);
        box(23, 3, 6, 6, accentPaint);
        line(3, 18, 20, h: 2, paint: strongLine);
        box(3, 23, 10, 12, surfacePaint);
        line(16, 25, 9);
        line(16, 29, 7);
        line(3, 39, 19);
        break;
      case JournalTemplateWireframe.atlasSplit:
        line(3, 4, 20, h: 2, paint: strongLine);
        box(3, 8, 26, 14, blockPaint, radius: 2);
        line(3, 25, 10);
        line(3, 29, 8);
        line(3, 33, 10);
        box(18, 26, 11, 10, accentPaint);
        break;
      case JournalTemplateWireframe.magazine:
        line(3, 4, 20, h: 2, paint: strongLine);
        box(3, 8, 26, 18, surfacePaint);
        box(5, 10, 22, 14, blockPaint);
        line(3, 30, 26);
        line(3, 34, 22);
        line(3, 38, 14);
        break;
      case JournalTemplateWireframe.triptych:
        line(9, 4, 14, h: 2, paint: strongLine);
        box(4, 8, 24, 11, surfacePaint);
        box(6, 10, 20, 7, blockPaint, radius: 0.5);
        box(4, 22, 11, 9, surfacePaint);
        box(17, 22, 11, 9, surfacePaint);
        line(8, 35, 16);
        break;
      case JournalTemplateWireframe.film:
        line(4, 4, 20, h: 2, paint: accentPaint);
        box(6, 9, 22, 7, darkStrip);
        box(4, 18, 22, 7, darkStrip);
        box(7, 27, 20, 7, darkStrip);
        line(4, 38, 18);
        break;
      case JournalTemplateWireframe.postcard:
        line(4, 4, 16, h: 2, paint: accentPaint);
        box(4, 8, 24, 15, surfacePaint);
        box(6, 10, 20, 11, blockPaint, radius: 0.5);
        line(4, 27, 12);
        line(4, 31, 10);
        box(19, 26, 9, 8, accentPaint);
        line(4, 38, 18);
        break;
      case JournalTemplateWireframe.mosaic:
        rotatedBox(const Offset(9, 10), 13, 10, -0.12, surfacePaint);
        rotatedBox(const Offset(9, 10), 9, 6, -0.12, blockPaint);
        canvas.drawCircle(const Offset(24, 10), 6, blockPaint);
        box(3, 21, 12, 9, accentPaint);
        rotatedBox(const Offset(23, 25), 13, 10, 0.12, surfacePaint);
        line(3, 37, 20);
        break;
      case JournalTemplateWireframe.quad:
        box(3, 3, 12, 10, surfacePaint);
        box(17, 3, 12, 10, accentPaint);
        box(3, 15, 12, 10, blockPaint);
        box(17, 15, 12, 10, surfacePaint);
        box(3, 29, 10, 4, accentPaint);
        box(15, 29, 14, 4, blockPaint);
        line(3, 37, 20);
        break;
      case JournalTemplateWireframe.timeline:
        line(3, 4, 10, h: 2, paint: accentPaint);
        line(3, 9, 12);
        line(3, 13, 9);
        box(3, 17, 12, 5, accentPaint);
        box(17, 5, 12, 9, surfacePaint);
        box(17, 17, 12, 9, surfacePaint);
        box(17, 29, 12, 9, surfacePaint);
        line(17, 40, 12);
        break;
    }

    canvas.drawRect(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant _TemplateWireframePainter oldDelegate) =>
      oldDelegate.wireframe != wireframe ||
      oldDelegate.paper != paper ||
      oldDelegate.surface != surface ||
      oldDelegate.accent != accent ||
      oldDelegate.ink != ink ||
      oldDelegate.block != block;
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color parsed = JournalCanvasPalette.parseHex(color);
    return Semantics(
      button: true,
      selected: selected,
      label: color,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? context.tokens.inkPrimary
                  : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: parsed,
              shape: BoxShape.circle,
              border: Border.all(color: context.tokens.hairline),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchChip extends StatelessWidget {
  const _SwatchChip({
    required this.selected,
    required this.color,
    required this.label,
    required this.onTap,
    this.locked = false,
  });

  final bool selected;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: _ActionChip(
        label: label,
        selected: selected,
        onTap: onTap,
        icon: locked ? LucideIcons.lock : LucideIcons.circle,
      ),
    );
  }
}

String? _doodleAchievement(JournalDoodleKind kind) => switch (kind) {
  JournalDoodleKind.daisy => 'ach-dawn-focus',
  JournalDoodleKind.boardingPass => 'ach-first-finish',
  JournalDoodleKind.starOrbit => 'ach-hundred-km',
  JournalDoodleKind.postPigeon => 'ach-ten-encounters',
  JournalDoodleKind.waxSeal => 'ach-first-journal',
  _ => null,
};

String? _paperAchievement(JournalPaperStyle paper) => switch (paper) {
  JournalPaperStyle.cyanotypeStar => 'ach-night-focus',
  JournalPaperStyle.parchmentMap => 'ach-three-peaks',
  JournalPaperStyle.sakuraLetter => 'ach-ten-journals',
  _ => null,
};

void _showLockedReward(BuildContext context, String achievementId) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final JournalAchievementDefinition? definition =
      journalAchievementDefinitionById(achievementId);
  showJournalFeedback(
    context,
    message: definition == null
        ? l10n.journalLockedReward
        : l10n.journalLockedRewardCondition(
            definition.title(l10n),
            definition.description(l10n),
          ),
  );
}

/// 轻量按钮，仅用于工具抽屉，不另建视觉体系。
class AppButtonLite extends StatelessWidget {
  const AppButtonLite({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) =>
      _ActionChip(label: label, icon: icon, onTap: onPressed);
}
