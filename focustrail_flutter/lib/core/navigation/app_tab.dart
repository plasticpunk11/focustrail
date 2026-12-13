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

  /// 与 design-demo 底部导航一致的灰底黑线图标资源。
  String get iconAsset => switch (this) {
    AppTab.home => 'assets/icons/tabbar/compass.svg',
    AppTab.explore => 'assets/icons/tabbar/search.svg',
    AppTab.schedule => 'assets/icons/tabbar/calendar.svg',
    AppTab.journal => 'assets/icons/tabbar/home.svg',
    AppTab.archive => 'assets/icons/tabbar/route.svg',
  };
}
