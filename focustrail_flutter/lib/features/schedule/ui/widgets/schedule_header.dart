import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/clock.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';

/// 日程页单行页头：`12月9日 周三 ⌄` + 日/三日/周 分段 + 新建。
///
/// 低频操作（回今天 / 上一周期 / 折叠 / 弹性待办 / 筛选 / 全屏）收进标题
/// 菜单，页头只留「看哪天、看几天、新建」三件事，日期不再出现两次。
class ScheduleHeader extends ConsumerWidget {
  const ScheduleHeader({
    super.key,
    required this.onToggleFullscreen,
    required this.onFilter,
    required this.onCreate,
    required this.onOpenFlexible,
    this.fullscreen = false,
    this.onExitFullscreen,
  });

  final VoidCallback onToggleFullscreen;
  final VoidCallback onFilter;
  final VoidCallback onCreate;
  final VoidCallback onOpenFlexible;

  /// 全屏课表是同一页面的就地展开：页头多一个收起入口，隐藏次要操作。
  final bool fullscreen;
  final VoidCallback? onExitFullscreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final ScheduleViewController controller = ref.read(
      scheduleViewProvider.notifier,
    );
    final List<DateTime> dates = ref.watch(scheduleVisibleDatesProvider);
    final AppLocalizations l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.bgCanvas,
        border: Border(bottom: BorderSide(color: tokens.hairline, width: 0.8)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
        child: Row(
          children: <Widget>[
            if (fullscreen && onExitFullscreen != null)
              AppIconButton(
                key: const Key('schedule-collapse'),
                icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
                label: l10n.commonBack,
                size: 20,
                onPressed: onExitFullscreen!,
              ),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _TitleButton(
                  label: _titleLabel(l10n, dates, view.mode),
                  active: view.hasFilter,
                  onTap: () => _HeaderMenuSheet.show(
                    context,
                    onFilter: onFilter,
                    onFullscreen: onToggleFullscreen,
                    onFlexible: onOpenFlexible,
                  ),
                ),
              ),
            ),
            if (!fullscreen) ...<Widget>[
              _ModeSegmented(mode: view.mode, onSelect: controller.setMode),
              const SizedBox(width: 4),
              _CreateButton(onTap: onCreate),
            ],
          ],
        ),
      ),
    );
  }
}

String _titleLabel(
  AppLocalizations l10n,
  List<DateTime> dates,
  ScheduleViewMode mode,
) {
  final String range = _rangeTitle(l10n, dates);
  if (mode != ScheduleViewMode.day || dates.isEmpty) return range;
  return l10n.scheduleHeaderDayTitle(
    range,
    scheduleWeekdayLabel(l10n, dates.first.weekday),
  );
}

String _rangeTitle(AppLocalizations l10n, List<DateTime> dates) {
  if (dates.isEmpty) return '';
  final DateTime first = dates.first;
  if (dates.length == 1) return l10n.scheduleDateMonthDay(first);
  final DateTime last = dates.last;
  if (first.month == last.month) {
    return l10n.scheduleDateRangeSameMonth(first, last.day);
  }
  return l10n.scheduleDateRange(first, last);
}

/// 标题即入口：点开是视图菜单，chevron 只是可点提示。
class _TitleButton extends StatelessWidget {
  const _TitleButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      container: true,
      excludeSemantics: true,
      label: active
          ? AppLocalizations.of(context).scheduleHeaderMenuFilteredSemantics
          : AppLocalizations.of(context).scheduleHeaderMenuSemantics,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (active) ...<Widget>[
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 15,
                    weight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              KubaiLineIcon(
                KubaiLineIcons.chevronDown,
                size: 13,
                color: tokens.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 新建：页头右端的黑色方形按钮（替掉原来的浮动按钮）。
class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).scheduleHeaderCreateSemantics,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              key: const ValueKey<String>('schedule-create-fab'),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: tokens.ctaBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: KubaiLineIcon(
                KubaiLineIcons.plus,
                size: 17,
                color: tokens.ctaInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeSegmented extends StatelessWidget {
  const _ModeSegmented({required this.mode, required this.onSelect});

  final ScheduleViewMode mode;
  final ValueChanged<ScheduleViewMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: tokens.inkPrimary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Segment(
            label: l10n.scheduleModeDay,
            selected: mode == ScheduleViewMode.day,
            onTap: () => onSelect(ScheduleViewMode.day),
          ),
          _Segment(
            label: l10n.scheduleModeThreeDay,
            selected: mode == ScheduleViewMode.threeDay,
            onTap: () => onSelect(ScheduleViewMode.threeDay),
          ),
          _Segment(
            label: l10n.scheduleModeWeek,
            selected: mode == ScheduleViewMode.week,
            onTap: () => onSelect(ScheduleViewMode.week),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: AppLocalizations.of(context).scheduleModeSemantics(label),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.09),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: selected ? tokens.inkPrimary : tokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 视图菜单：低频操作都放这里，点完先关闭菜单再执行。
class _HeaderMenuSheet extends ConsumerWidget {
  const _HeaderMenuSheet({
    required this.onFilter,
    required this.onFullscreen,
    required this.onFlexible,
  });

  final VoidCallback onFilter;
  final VoidCallback onFullscreen;
  final VoidCallback onFlexible;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onFilter,
    required VoidCallback onFullscreen,
    required VoidCallback onFlexible,
  }) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) => _HeaderMenuSheet(
      onFilter: onFilter,
      onFullscreen: onFullscreen,
      onFlexible: onFlexible,
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final ScheduleViewController controller = ref.read(
      scheduleViewProvider.notifier,
    );
    final List<DateTime> dates = ref.watch(scheduleVisibleDatesProvider);
    final DateTime today = dateOnly(ref.watch(clockProvider)());
    final bool isDay = view.mode == ScheduleViewMode.day;
    final bool viewingToday = dates.any(
      (DateTime date) => isSameDate(date, today),
    );

    void run(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _titleLabel(l10n, dates, view.mode),
          style: AppTextStyles.editorial(
            size: 19,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          isDay
              ? l10n.scheduleMenuDayView
              : l10n.scheduleMenuDaysView(dates.length),
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 12),
        if (!viewingToday)
          _MenuRow(
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.calendarCheck),
            label: l10n.scheduleMenuToday,
            tokens: tokens,
            onTap: () => run(controller.goToday),
          ),
        if (!isDay) ...<Widget>[
          _MenuRow(
            icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
            label: l10n.scheduleMenuPrevious,
            tokens: tokens,
            onTap: () => run(controller.previous),
          ),
          _MenuRow(
            icon: const KubaiLineIcon(KubaiLineIcons.chevronRight),
            label: l10n.scheduleMenuNext,
            tokens: tokens,
            onTap: () => run(controller.next),
          ),
        ],
        _MenuRow(
          icon: view.collapseEmpty
              ? const KubaiLineIcon(KubaiLineIcons.chevronsUpDown)
              : const KubaiLineIcon(KubaiLineIcons.chevronsDownUp),
          label: view.collapseEmpty
              ? l10n.scheduleMenuExpandAll
              : l10n.scheduleMenuCollapseEmpty,
          tokens: tokens,
          onTap: () =>
              run(() => controller.setCollapseEmpty(!view.collapseEmpty)),
        ),
        _MenuRow(
          icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.inbox),
          label: l10n.scheduleFlexibleTitle,
          tokens: tokens,
          onTap: () => run(onFlexible),
        ),
        _MenuRow(
          icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.search),
          label: view.hasFilter
              ? l10n.scheduleMenuFilterActive
              : l10n.scheduleFilterTitle,
          tokens: tokens,
          trailing: view.hasFilter ? l10n.scheduleMenuFilterEnabled : null,
          onTap: () => run(onFilter),
        ),
        if (!view.fullscreen)
          _MenuRow(
            icon: const KubaiLineIcon(KubaiLineIcons.maximize),
            label: l10n.scheduleMenuFullscreen,
            tokens: tokens,
            onTap: () => run(onFullscreen),
          ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.tokens,
    required this.onTap,
    this.trailing,
  });

  final Widget icon;
  final String label;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      container: true,
      excludeSemantics: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44,
          child: Row(
            children: <Widget>[
              AppIcon(icon, size: 16, color: tokens.inkSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
                ),
              KubaiLineIcon(
                KubaiLineIcons.chevronRight,
                size: 14,
                color: tokens.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
