import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/bottom_nav.dart';
import '../domain/models/app_state_data.dart';
import '../features/explore/controller/explore_controller.dart';
import '../features/onboarding/ui/onboarding_flow.dart';
import 'app_tab_scope.dart';
import 'navigation_tab.dart';
import 'overlay_controller.dart';
import 'overlay_host.dart';
import 'providers.dart';
import 'theme/design_tokens.dart';

/// 4 Tab 的应用外壳。
///
/// 层级（自下而上，与 Web 的 z-index 一致）：
/// 当前 Tab → BottomNav → 覆盖层 → Onboarding。
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppOverlayState overlay = ref.watch(overlayControllerProvider);
    final AsyncValue<AppStateData> appState = ref.watch(appStateProvider);
    final bool exploreChromeHidden = ref.watch(
      exploreControllerProvider.select(
        (ExploreState state) => state.chromeHidden || state.searchOpen,
      ),
    );
    final bool showOnboarding =
        appState.valueOrNull?.hasSeenOnboarding == false;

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
      child: Scaffold(
        backgroundColor: tokens.bgCanvas,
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
