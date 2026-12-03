import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_tab.dart';
import '../features/archive/ui/archive_view.dart';
import '../features/cozyroom/ui/cozy_room_base_view.dart';
import '../features/explore/ui/explore_view.dart';
import '../features/home/ui/home_view.dart';
import '../features/schedule/ui/schedule_view.dart';
import 'app_shell.dart';

/// 路由只承载 4 个主 Tab（`StatefulShellRoute` + `NoTransitionPage`）。
///
/// 覆盖层一律不注册路由，由 `overlayControllerProvider` 驱动（§3 规则 6）。
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  final GoRouter router = GoRouter(
    initialLocation: AppTab.home.path,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => AppShell(navigationShell: navigationShell),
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
  AppTab.cabin => const CozyRoomBaseView(),
  AppTab.archive => const ArchiveView(),
};
