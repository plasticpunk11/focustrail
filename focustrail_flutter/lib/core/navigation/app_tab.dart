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

  /// 与 design-demo 底部导航语义一致的 Kubai Two-tone 图标（底栏区域统一风格）。
  KubaiDuotoneIconData get icon => switch (this) {
    AppTab.home => KubaiDuotoneIcons.compass,
    AppTab.explore => KubaiDuotoneIcons.search,
    AppTab.schedule => KubaiDuotoneIcons.calendar,
    AppTab.journal => KubaiDuotoneIcons.home,
    AppTab.archive => KubaiDuotoneIcons.route,
  };
}
