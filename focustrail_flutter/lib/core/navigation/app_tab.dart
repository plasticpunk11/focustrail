import 'package:kubai_icons/kubai_icons.dart';

import '../../l10n/generated/app_localizations.dart';

/// 5 个主 Tab：与 Web 端 `TabKey` 对应，另含 Flutter 新增的 schedule。
///
/// 覆盖层不在此枚举：所有覆盖层由 `OverlayController` 单一来源管理
/// （迁移计划 §3 规则 6）。
enum AppTab {
  home('/home', 'home'),
  explore('/explore', 'explore'),
  schedule('/schedule', 'schedule'),
  journal('/journal', 'journal'),
  archive('/archive', 'archive');

  const AppTab(this.path, this.id);

  final String path;

  /// 与语言无关的稳定标识，用于 Widget key / 测试定位。
  final String id;

  /// 当前语言下的底部导航文案。
  String label(AppLocalizations l10n) => switch (this) {
    AppTab.home => l10n.tabHome,
    AppTab.explore => l10n.tabExplore,
    AppTab.schedule => l10n.tabSchedule,
    AppTab.journal => l10n.tabJournal,
    AppTab.archive => l10n.tabArchive,
  };

  /// 底部导航统一使用 Kubai Line 图标；选中态由底部导航组件叠加墨点。
  ///
  /// 语义与 Tab 目的地一一对应：旅程 compass、探索 telescope、日程
  /// calendar-days、旅记 notebook-pen、足迹 route。
  KubaiLineIconData get icon => switch (this) {
    AppTab.home => KubaiLineIcons.compass,
    AppTab.explore => KubaiLineIcons.telescope,
    AppTab.schedule => KubaiLineIcons.calendarDays,
    AppTab.journal => KubaiLineIcons.notebookPen,
    AppTab.archive => KubaiLineIcons.route,
  };
}
