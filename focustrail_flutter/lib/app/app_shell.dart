import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_tab.dart';
import '../core/navigation/app_tab_scope.dart';
import '../core/overlay/overlay_controller.dart';
import '../core/widgets/bottom_nav.dart';
import '../data/providers.dart';
import '../domain/models/app_state_data.dart';
import '../features/explore/controller/explore_controller.dart';
import '../features/journal/controller/journal_achievements_controller.dart';
import '../features/onboarding/ui/onboarding_flow.dart';
import 'overlay_host.dart';
import 'plan_reminder_coordinator.dart';
import 'scaffolding/app_scaffold.dart';

/// 5 Tab 的应用外壳。
///
/// 层级（自下而上，与 Web 的 z-index 一致）：
/// 当前 Tab → BottomNav → 覆盖层 → Onboarding。
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppOverlayState overlay = ref.watch(overlayControllerProvider);
    // 常驻 watch 以保持课表提醒协调器存活（数据变化时重排提醒）。
    ref.watch(planReminderCoordinatorProvider);
    final AsyncValue<AppStateData> appState = ref.watch(appStateProvider);
    final bool exploreChromeHidden = ref.watch(
      exploreControllerProvider.select(
        (ExploreState state) => state.chromeHidden || state.searchOpen,
      ),
    );
    final bool showOnboarding =
        appState.valueOrNull?.hasSeenOnboarding == false;
    final int journalClaimable = ref.watch(journalClaimableCountProvider);

    return PopScope(
      canPop: overlay.isEmpty && !showOnboarding,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        if (overlay.isNotEmpty) {
          ref.read(overlayControllerProvider.notifier).closeTop();
        }
      },
      child: AppScaffold(
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: AppTabScope(
                index: navigationShell.currentIndex,
                child: navigationShell,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNav(
                currentIndex: navigationShell.currentIndex,
                onSelect: _onSelect,
                hidden:
                    navigationShell.currentIndex == AppTab.explore.index &&
                    exploreChromeHidden,
                journalClaimableCount: journalClaimable,
              ),
            ),
            const Positioned.fill(child: OverlayHost()),
            if (showOnboarding) const Positioned.fill(child: OnboardingFlow()),
          ],
        ),
      ),
    );
  }

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
