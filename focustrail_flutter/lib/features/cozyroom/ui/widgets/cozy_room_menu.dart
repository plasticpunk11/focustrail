import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_action_row.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../domain/models/cozy_furniture.dart';

/// 基地快捷菜单动作；页面层负责执行动作，菜单只返回选择结果。
enum CozyRoomMenuAction {
  wardrobe,
  collectibles,
  diary,
  daily,
  furniture,
  reset,
  journal,
  photo,
  souvenir,
  encounter,
  achievement,
  handbook,
  store,
  archive,
  settings,
}

Future<CozyRoomMenuAction?> showCozyRoomMenu(
  BuildContext context, {
  required bool showFurnitureLabels,
  required ValueChanged<bool> onShowFurnitureLabelsChanged,
}) => showAppSheet<CozyRoomMenuAction>(
  context,
  builder: (BuildContext sheetContext) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        '卧室基地快捷入口',
        style: AppTextStyles.sans(
          size: 20,
          weight: FontWeight.w700,
          color: sheetContext.tokens.inkPrimary,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'CozyRoom 卧室功能与 FocusTrail 原有基地能力都从这里进入。',
        style: AppTextStyles.sans(
          size: 13,
          color: sheetContext.tokens.inkSecondary,
        ),
      ),
      const SizedBox(height: 12),
      _sheetSection(sheetContext, '我的卧室'),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-wardrobe',
        title: '我的衣柜',
        subtitle: '更换发型、帽子与穿搭',
        icon: LucideIcons.shirt,
        value: CozyRoomMenuAction.wardrobe,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-collectibles',
        title: '卧室收集品',
        subtitle: '查看珍藏或解锁收集品',
        icon: LucideIcons.layoutGrid,
        value: CozyRoomMenuAction.collectibles,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-diary',
        title: '生活日记',
        subtitle: '记录今日小确幸',
        icon: LucideIcons.bookOpen,
        value: CozyRoomMenuAction.diary,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-daily',
        title: '领取今日生活补给',
        subtitle: '+200 金币与 1 个惊喜宝箱',
        icon: LucideIcons.gift,
        value: CozyRoomMenuAction.daily,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-furniture',
        title: '家具列表',
        subtitle: '键盘与屏幕阅读器快捷入口',
        icon: LucideIcons.sofa,
        value: CozyRoomMenuAction.furniture,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-reset-layout',
        title: '恢复默认卧室布局',
        subtitle: '将所有家具放回初始位置',
        icon: LucideIcons.refreshCw,
        value: CozyRoomMenuAction.reset,
      ),
      const SizedBox(height: 8),
      _sheetSection(sheetContext, 'FocusTrail 基地能力'),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-journal',
        title: '山行日记',
        subtitle: '旅程中的文字记录',
        icon: LucideIcons.notebookPen,
        value: CozyRoomMenuAction.journal,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-photo',
        title: '旅途照片',
        subtitle: '足迹里的旅途照片',
        icon: LucideIcons.camera,
        value: CozyRoomMenuAction.photo,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-souvenir',
        title: '纪念品收藏册',
        subtitle: '路线完成后的收藏',
        icon: LucideIcons.sparkles,
        value: CozyRoomMenuAction.souvenir,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-encounter',
        title: '奇遇明信片册',
        subtitle: '沿途野生物与风景奇遇',
        icon: LucideIcons.mail,
        value: CozyRoomMenuAction.encounter,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-achievement',
        title: '成就图鉴',
        subtitle: '专注与旅程成就',
        icon: LucideIcons.trophy,
        value: CozyRoomMenuAction.achievement,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-handbook',
        title: '基地档案',
        subtitle: '昵称、累计专注、里程与基地等级',
        icon: LucideIcons.house,
        value: CozyRoomMenuAction.handbook,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-store',
        title: '山野商店',
        subtitle: '路线与专注装备',
        icon: LucideIcons.store,
        value: CozyRoomMenuAction.store,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-archive',
        title: '足迹档案',
        subtitle: '关闭菜单后前往足迹 Tab',
        icon: LucideIcons.footprints,
        value: CozyRoomMenuAction.archive,
      ),
      _sheetAction(
        context: context,
        key: 'cozyroom-menu-settings',
        title: '设置',
        subtitle: '主题、提醒与专注偏好',
        icon: LucideIcons.settings,
        value: CozyRoomMenuAction.settings,
      ),
      const SizedBox(height: 8),
      AppActionRow(
        key: const ValueKey<String>('cozyroom-menu-labels'),
        label: '显示家具标签',
        subtitle: '在场景中显示家具名称',
        leadingIcon: LucideIcons.tag,
        trailing: AppSwitch(
          key: const ValueKey<String>('cozyroom-labels-switch'),
          label: '显示家具标签',
          showLabel: false,
          value: showFurnitureLabels,
          onChanged: onShowFurnitureLabelsChanged,
        ),
        onTap: () => onShowFurnitureLabelsChanged(!showFurnitureLabels),
      ),
    ],
  ),
);

Future<CozyFurnitureItem?> showCozyFurnitureList(
  BuildContext context,
  List<CozyFurnitureItem> furniture,
) => showAppSheet<CozyFurnitureItem>(
  context,
  builder: (BuildContext sheetContext) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        '家具列表',
        style: AppTextStyles.sans(
          size: 20,
          weight: FontWeight.w700,
          color: sheetContext.tokens.inkPrimary,
        ),
      ),
      const SizedBox(height: 12),
      for (final CozyFurnitureItem item in furniture)
        _sheetAction(
          context: context,
          key: 'cozyroom-furniture-list-${item.id}',
          title: item.type.displayName,
          subtitle: '位置 ${item.gx + 1}, ${item.gy + 1}',
          icon: LucideIcons.sofa,
          value: item,
        ),
    ],
  ),
);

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
