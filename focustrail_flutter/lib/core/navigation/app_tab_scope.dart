import 'package:flutter/widgets.dart';

/// 当前激活的主 Tab 索引（由 `AppShell` 注入）。
///
/// `StatefulShellRoute` 会保留所有分支的状态，Explore 需要据此在切走时
/// 卸载地图平台视图（迁移计划 Phase 4-1 单实例约束）。
class AppTabScope extends InheritedWidget {
  const AppTabScope({super.key, required this.index, required super.child});

  final int index;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppTabScope>()?.index ?? 0;

  @override
  bool updateShouldNotify(AppTabScope oldWidget) => oldWidget.index != index;
}
