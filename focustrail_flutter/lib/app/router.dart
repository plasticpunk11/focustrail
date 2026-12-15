import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_tab.dart';
import '../features/archive/ui/archive_view.dart';
import '../features/explore/ui/explore_view.dart';
import '../features/home/ui/home_view.dart';
import '../features/journal/ui/journal_page.dart';
import '../features/schedule/ui/schedule_view.dart';
import 'app_shell.dart';
import 'tab_branch_container.dart';

/// 路由只承载 4 个主 Tab（`StatefulShellRoute` + `NoTransitionPage`）。
///
/// 覆盖层一律不注册路由，由 `overlayControllerProvider` 驱动（§3 规则 6）。
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  final GoRouter router = GoRouter(
    initialLocation: AppTab.home.path,
    routes: <RouteBase>[
      StatefulShellRoute(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => AppShell(navigationShell: navigationShell),
        // 默认的 indexedStack 容器是硬切；换成带交叉淡入的容器，
        // 各分支的导航栈与状态仍由 go_router 持有。
        navigatorContainerBuilder:
            (
              BuildContext context,
              StatefulNavigationShell navigationShell,
              List<Widget> children,
            ) => TabBranchContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: <StatefulShellBranch>[
          for (final AppTab tab in AppTab.values)
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: tab.path,
                  pageBuilder: (BuildContext context, GoRouterState state) =>
                      NoTransitionPage<void>(
                        key: state.pageKey,
                        child: _viewFor(tab),
                      ),
                ),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Widget _viewFor(AppTab tab) => switch (tab) {
  AppTab.home => const HomeView(),
  AppTab.explore => const ExploreView(),
  AppTab.schedule => const ScheduleView(),
  AppTab.journal => const JournalPage(),
  AppTab.archive => const ArchiveView(),
};
