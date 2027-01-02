import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/app_tab.dart';
import '../core/navigation/app_tab_scope.dart';
import '../core/widgets/bottom_nav.dart';
import '../data/providers.dart';
import '../domain/models/app_state_data.dart';
import '../features/explore/controller/explore_controller.dart';
import '../features/journal/controller/journal_achievements_controller.dart';
import '../features/onboarding/ui/onboarding_flow.dart';
import '../features/schedule/controller/schedule_view_controller.dart';
import '../shared/overlay/overlay_controller.dart';
import '../shared/overlay/overlay_motion.dart';
import '../shared/overlay/overlay_presentation.dart';
import 'onboarding_host.dart';
import 'overlay_host.dart';
import 'plan_reminder_coordinator.dart';
import 'scaffolding/app_scaffold.dart';

/// 5 Tab 的应用外壳。
///
/// 层级（自下而上，与 Web 的 z-index 一致）：
/// 当前 Tab（含底栏，随下钻整体视差）→ 覆盖层 → Onboarding。
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// 下钻进度（由覆盖层舞台写入，驱动 Tab 壳视差）。
  final ValueNotifier<double> _drillProgress = ValueNotifier<double>(0);

  /// 呈现态是否为空（含退场帧），驱动探索地图交互门禁。
  final ValueNotifier<bool> _presentedEmpty = ValueNotifier<bool>(true);

  bool _appStateResolved = false;
  bool _lastShowOnboarding = false;
  bool _animateOnboardingIn = false;

  @override
  void dispose() {
    _drillProgress.dispose();
    _presentedEmpty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StatefulNavigationShell navigationShell = widget.navigationShell;
    final AppOverlayState overlay = ref.watch(overlayControllerProvider);
    // 常驻 watch 以保持课表提醒协调器存活（数据变化时重排提醒）。
    ref.watch(planReminderCoordinatorProvider);
    final AsyncValue<AppStateData> appState = ref.watch(appStateProvider);
    final bool exploreSearchOpen = ref.watch(
      exploreControllerProvider.select(
        (ExploreState state) => state.searchOpen,
      ),
    );
    final bool resolved = appState.valueOrNull != null;
    final bool showOnboarding =
        appState.valueOrNull?.hasSeenOnboarding == false;
    if (resolved) {
      if (!_appStateResolved) {
        _appStateResolved = true;
        _animateOnboardingIn = false;
      } else if (showOnboarding && !_lastShowOnboarding) {
        // 设置里「重播引导」：回放打开时淡入；首次冷启动不淡入。
        _animateOnboardingIn = true;
      }
      _lastShowOnboarding = showOnboarding;
    }
    final int journalClaimable = ref.watch(journalClaimableCountProvider);
    final bool scheduleFullscreen = ref.watch(
      scheduleViewProvider.select(
        (ScheduleViewState state) => state.fullscreen,
      ),
    );
    final bool onSchedule =
        navigationShell.currentIndex == AppTab.schedule.index;
    final bool onExplore = navigationShell.currentIndex == AppTab.explore.index;

    bool handleOverlayBack() {
      final OverlayBackHandler? handler = ref
          .read(overlayControllerProvider.notifier)
          .backHandler;
      return handler != null && handler();
    }

    void handleEscape() {
      if (overlay.isNotEmpty) {
        if (handleOverlayBack()) return;
        ref.read(overlayControllerProvider.notifier).closeTop();
        return;
      }
      if (onExplore && exploreSearchOpen) {
        ref.read(exploreControllerProvider.notifier).closeSearch();
        return;
      }
      if (onSchedule && scheduleFullscreen) {
        ref.read(scheduleViewProvider.notifier).setFullscreen(false);
      }
    }

    return PopScope(
      // 全屏课表 / 探索搜索不是路由：返回键先收起展开，再轮到 Tab / 覆盖层。
      canPop:
          overlay.isEmpty &&
          !showOnboarding &&
          !(onSchedule && scheduleFullscreen) &&
          !(onExplore && exploreSearchOpen),
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        if (overlay.isNotEmpty) {
          if (handleOverlayBack()) return;
          ref.read(overlayControllerProvider.notifier).closeTop();
          return;
        }
        if (onExplore && exploreSearchOpen) {
          ref.read(exploreControllerProvider.notifier).closeSearch();
          return;
        }
        if (onSchedule && scheduleFullscreen) {
          ref.read(scheduleViewProvider.notifier).setFullscreen(false);
        }
      },
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double shellWidth = constraints.maxWidth;
          final Widget shell = Stack(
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
                // 1.4：底栏让位只重建底栏自身（不连带 ExploreView 整树）。
                child: ValueListenableBuilder<bool>(
                  valueListenable: ref
                      .read(exploreControllerProvider.notifier)
                      .chromeHidden,
                  builder:
                      (BuildContext context, bool chromeHidden, Widget? _) {
                        return BottomNav(
                          currentIndex: navigationShell.currentIndex,
                          onSelect: (int index) => _onSelect(ref, index),
                          hidden:
                              overlay.isNotEmpty ||
                              showOnboarding ||
                              (navigationShell.currentIndex ==
                                      AppTab.explore.index &&
                                  (chromeHidden || exploreSearchOpen)) ||
                              (onSchedule && scheduleFullscreen),
                          journalClaimableCount: journalClaimable,
                        );
                      },
                ),
              ),
            ],
          );
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.escape): handleEscape,
            },
            child: AppScaffold(
              body: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: Listenable.merge(<Listenable>[
                        _drillProgress,
                        _presentedEmpty,
                      ]),
                      child: RepaintBoundary(child: shell),
                      builder: (BuildContext context, Widget? child) {
                        final double progress = _drillProgress.value;
                        final DrillLowerStyle style = DrillLowerStyle.at(
                          progress,
                          fadeForwards: useFadeForwardsDrill,
                          direction: Directionality.of(context),
                        );
                        final bool shellInert =
                            !_presentedEmpty.value || showOnboarding;
                        return OverlayPresentationScope(
                          isEmpty: _presentedEmpty.value && !showOnboarding,
                          child: IgnorePointer(
                            ignoring: shellInert,
                            child: ExcludeSemantics(
                              excluding: shellInert,
                              child: ExcludeFocus(
                                excluding: shellInert,
                                child: Transform.translate(
                                  offset: Offset(
                                    style.translationFraction * shellWidth,
                                    0,
                                  ),
                                  child: Opacity(
                                    opacity: style.opacity,
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: OverlayHost(
                      drillProgress: _drillProgress,
                      presentedEmpty: _presentedEmpty,
                    ),
                  ),
                  Positioned.fill(
                    child: OnboardingHost(
                      visible: showOnboarding,
                      animateIn: _animateOnboardingIn,
                      child: const OnboardingFlow(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onSelect(WidgetRef ref, int index) {
    // 离开日程页时收起全屏态，避免下次回来仍是展开的。
    if (index != AppTab.schedule.index) {
      ref.read(scheduleViewProvider.notifier).setFullscreen(false);
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }
}
