import 'package:flutter/material.dart';

/// 4 个主 Tab。路由路径与 Web 端 `TabKey` 一一对应。
///
/// 覆盖层不在此枚举内：所有覆盖层由 `OverlayController` 单一来源管理
/// （迁移计划 §3 规则 6）。
enum AppTab {
  home('/home', '旅程'),
  explore('/explore', '探索'),
  archive('/archive', '足迹'),
  cabin('/cabin', '基地');

  const AppTab(this.path, this.label);

  final String path;
  final String label;

  IconData get icon => switch (this) {
    AppTab.home => Icons.explore_outlined,
    AppTab.explore => Icons.map_outlined,
    AppTab.archive => Icons.hiking_outlined,
    AppTab.cabin => Icons.home_outlined,
  };

  /// 选中态的实心版本（与 [icon] 一一对应）。
  IconData get filledIcon => switch (this) {
    AppTab.home => Icons.explore,
    AppTab.explore => Icons.map,
    AppTab.archive => Icons.hiking,
    AppTab.cabin => Icons.home,
  };

  /// 桌面/无障碍工具中使用的完整名称。
  String get semanticsLabel => '$label Tab';
}
