import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_action_row.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../domain/models/cozy_furniture.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cozy_furniture_l10n.dart';

/// 基地快捷菜单动作；页面层负责执行动作，菜单只返回选择结果。
enum CozyRoomMenuAction {
  wardrobe,
  collectibles,
  diary,
  furniture,
  reset,
  journal,
  photo,
  souvenir,
  encounter,
  achievement,
  handbook,
  archive,
}

Future<CozyRoomMenuAction?> showCozyRoomMenu(
  BuildContext context, {
  required bool showFurnitureLabels,
  required ValueChanged<bool> onShowFurnitureLabelsChanged,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showAppSheet<CozyRoomMenuAction>(
    context,
    builder: (BuildContext sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.cozyMenuTitle,
          style: AppTextStyles.sans(
            size: 20,
            weight: FontWeight.w700,
            color: sheetContext.tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.cozyMenuSubtitle,
          style: AppTextStyles.sans(
            size: 13,
            color: sheetContext.tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _sheetSection(sheetContext, l10n.cozyMenuSectionCozy),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-wardrobe',
          title: l10n.cozyWardrobeTitle,
          subtitle: l10n.cozyMenuWardrobeSubtitle,
          icon: LucideIcons.shirt,
          value: CozyRoomMenuAction.wardrobe,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-collectibles',
          title: l10n.cozyCollectiblesTitle,
          subtitle: l10n.cozyMenuCollectiblesSubtitle,
          icon: LucideIcons.layoutGrid,
          value: CozyRoomMenuAction.collectibles,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-diary',
          title: l10n.cozyDiaryTitle,
          subtitle: l10n.cozyMenuDiarySubtitle,
          icon: LucideIcons.bookOpen,
          value: CozyRoomMenuAction.diary,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-furniture',
          title: l10n.cozyMenuFurnitureTitle,
          subtitle: l10n.cozyMenuFurnitureSubtitle,
          icon: LucideIcons.sofa,
          value: CozyRoomMenuAction.furniture,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-reset-layout',
          title: l10n.cozyMenuResetTitle,
          subtitle: l10n.cozyMenuResetSubtitle,
          icon: LucideIcons.refreshCw,
          value: CozyRoomMenuAction.reset,
        ),
        const SizedBox(height: 8),
        _sheetSection(sheetContext, l10n.cozyMenuSectionTrail),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-journal',
          title: l10n.cozyDiaryTrail,
          subtitle: l10n.cozyMenuJournalSubtitle,
          icon: LucideIcons.notebookPen,
          value: CozyRoomMenuAction.journal,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-photo',
          title: l10n.cozyMenuPhotoTitle,
          subtitle: l10n.cozyMenuPhotoSubtitle,
          icon: LucideIcons.camera,
          value: CozyRoomMenuAction.photo,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-souvenir',
          title: l10n.cozyMenuSouvenirTitle,
          subtitle: l10n.cozyMenuSouvenirSubtitle,
          icon: LucideIcons.sparkles,
          value: CozyRoomMenuAction.souvenir,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-encounter',
          title: l10n.cozyMenuEncounterTitle,
          subtitle: l10n.cozyMenuEncounterSubtitle,
          icon: LucideIcons.mail,
          value: CozyRoomMenuAction.encounter,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-achievement',
          title: l10n.cozyMenuAchievementTitle,
          subtitle: l10n.cozyMenuAchievementSubtitle,
          icon: LucideIcons.trophy,
          value: CozyRoomMenuAction.achievement,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-handbook',
          title: l10n.cozyMenuHandbookTitle,
          subtitle: l10n.cozyMenuHandbookSubtitle,
          icon: LucideIcons.house,
          value: CozyRoomMenuAction.handbook,
        ),
        _sheetAction(
          // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
          // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
          context: sheetContext,
          key: 'cozyroom-menu-archive',
          title: l10n.cozyMenuArchiveTitle,
          subtitle: l10n.cozyMenuArchiveSubtitle,
          icon: LucideIcons.footprints,
          value: CozyRoomMenuAction.archive,
        ),
        const SizedBox(height: 8),
        AppActionRow(
          key: const ValueKey<String>('cozyroom-menu-labels'),
          label: l10n.cozyMenuShowLabels,
          subtitle: l10n.cozyMenuShowLabelsSubtitle,
          leadingIcon: LucideIcons.tag,
          trailing: AppSwitch(
            key: const ValueKey<String>('cozyroom-labels-switch'),
            label: l10n.cozyMenuShowLabels,
            showLabel: false,
            value: showFurnitureLabels,
            onChanged: onShowFurnitureLabelsChanged,
          ),
          onTap: () => onShowFurnitureLabelsChanged(!showFurnitureLabels),
        ),
      ],
    ),
  );
}

Future<CozyFurnitureItem?> showCozyFurnitureList(
  BuildContext context,
  List<CozyFurnitureItem> furniture,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showAppSheet<CozyFurnitureItem>(
    context,
    builder: (BuildContext sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.cozyMenuFurnitureTitle,
          style: AppTextStyles.sans(
            size: 20,
            weight: FontWeight.w700,
            color: sheetContext.tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        for (final CozyFurnitureItem item in furniture)
          _sheetAction(
            // pop 必须用 sheet 自身的 context：showAppSheet 走根导航器，
            // 外层页面 context 会解析到 Shell 导航器，误弹 go_router 页面。
            context: sheetContext,
            key: 'cozyroom-furniture-list-${item.id}',
            title: cozyFurnitureTypeName(l10n, item.type),
            subtitle: l10n.cozyMenuFurniturePosition(item.gx + 1, item.gy + 1),
            icon: LucideIcons.sofa,
            value: item,
          ),
      ],
    ),
  );
}

Widget _sheetSection(BuildContext context, String title) => Padding(
  padding: const EdgeInsets.only(top: 8, bottom: 4),
  child: Text(
    title,
    style: AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      color: context.tokens.inkMuted,
    ),
  ),
);

Widget _sheetAction({
  required BuildContext context,
  required String key,
  required String title,
  required String subtitle,
  required Object value,
  IconData icon = LucideIcons.house,
}) => AppActionRow(
  key: ValueKey<String>(key),
  label: title,
  subtitle: subtitle,
  leadingIcon: icon,
  onTap: () => Navigator.of(context).pop(value),
);
