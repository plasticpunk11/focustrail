import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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

  /// Lucide 图标（导航统一 20dp 线宽由 BottomNav 控制）。
  /// Lucide 无实心变体，选中态由 BottomNav 的圆形底与文字区分。
  IconData get icon => switch (this) {
    AppTab.home => LucideIcons.compass,
    AppTab.explore => LucideIcons.map,
    AppTab.archive => LucideIcons.footprints,
    AppTab.cabin => LucideIcons.house,
  };

  /// 选中态图标（与 [icon] 相同，保留语义位以便后续实心字型接入）。
  IconData get filledIcon => icon;

  /// 桌面/无障碍工具中使用的完整名称。
  String get semanticsLabel => '$label Tab';
}
