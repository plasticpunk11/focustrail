/// 4 个主 Tab。路由路径与 Web 端 `TabKey` 一一对应。
///
/// 覆盖层不在此枚举：所有覆盖层由 `OverlayController` 单一来源管理
/// （迁移计划 §3 规则 6）。
enum AppTab {
  home('/home', '旅程'),
  explore('/explore', '探索'),
  archive('/archive', '足迹'),
  cabin('/cabin', '基地');

  const AppTab(this.path, this.label);

  final String path;
  final String label;

  /// 与 design-demo 底部导航一致的灰底黑线图标资源。
  String get iconAsset => switch (this) {
    AppTab.home => 'assets/icons/tabbar/compass.svg',
    AppTab.explore => 'assets/icons/tabbar/search.svg',
    AppTab.archive => 'assets/icons/tabbar/route.svg',
    AppTab.cabin => 'assets/icons/tabbar/home.svg',
  };

  /// 桌面/无障碍工具中使用的完整名称。
  String get semanticsLabel => '$label Tab';
}
