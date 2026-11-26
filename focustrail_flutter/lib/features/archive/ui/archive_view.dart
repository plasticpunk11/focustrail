import 'dart:async';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/app_tab_scope.dart';
import '../../../app/feedback/toast.dart';
import '../../../app/navigation_tab.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/inverted_image.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/trek_progress_engine.dart';
import '../../../shared/map/trail_map.dart';
import '../controller/archive_controller.dart';
import 'widgets/focus_analytics_panel.dart';

const TrekProgressEngine _progress = TrekProgressEngine();

/// 足迹 Tab（Phase 7：统计洞察 / 旅程档案双视图 + 报告覆盖层回放）。
class ArchiveView extends ConsumerWidget {
  const ArchiveView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final bool overlayEmpty = ref.watch(
      overlayControllerProvider.select(
        (AppOverlayState value) => value.isEmpty,
      ),
    );
    final bool tabActive = AppTabScope.of(context) == AppTab.archive.index;
    final ArchiveSubView subView = ref.watch(archiveSubViewProvider);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 24)),
      );
    }

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: AppPage(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '足迹与统计',
                style: AppTextStyles.editorial(
                  size: 24,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '每一步专注重走山河 · 专注洞察与档案永久留存',
                style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
              ),
              const SizedBox(height: 16),
              _SubViewSwitcher(current: subView),
              const SizedBox(height: 24),
              if (subView == ArchiveSubView.stats)
                const FocusAnalyticsPanel()
              else
                ..._buildTreks(
                  context: context,
                  ref: ref,
                  tokens: tokens,
                  catalog: catalog,
                  settings: settings,
                  treks: treks,
                  appState: appState,
                  overlayEmpty: overlayEmpty,
                  tabActive: tabActive,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTreks({
    required BuildContext context,
    required WidgetRef ref,
    required DesignTokens tokens,
    required TrailCatalog catalog,
    required UserSettings settings,
    required List<Trek> treks,
    required AppStateData? appState,
    required bool overlayEmpty,
    required bool tabActive,
  }) {
    final List<Trek> completed = _progress.completedTreks(treks);
    final Set<String> completedRouteIds = <String>{
      for (final Trek trek in completed) trek.routeId,
    };
    final List<Trek> ongoing = <Trek>[
      ...treks.where((Trek trek) => trek.status == TrekStatus.active),
      ...treks.where((Trek trek) => trek.status == TrekStatus.paused),
    ];
    final Set<String> countries = <String>{
      for (final Trek trek in completed)
        if (catalog.routeById(trek.routeId) != null)
          catalog.routeById(trek.routeId)!.country,
    };
    final Set<String> ranges = <String>{
      for (final Trek trek in completed)
        if (catalog.routeById(trek.routeId) != null)
          catalog.routeById(trek.routeId)!.mountainRange,
    };

    return <Widget>[
      Container(
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tokens.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 192,
              child: TrailMap(
                mode: TrailMapMode.footprint,
                mapStyle: settings.mapStyle,
                theme: settings.theme,
                routes: catalog.routes,
                landmarks: catalog.landmarks,
                shortPlaceLabels: catalog.routeShortPlaceLabels,
                completedRouteIds: completedRouteIds,
                onChangeMapStyle: (MapStyle style) {
                  _updateMapStyle(ref, style);
                },
                controlsInsets: const EdgeInsets.only(top: 10, right: 10),
                active: tabActive && overlayEmpty,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: <Widget>[
                  Text(
                    '世界足迹总览',
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w500,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${countries.length} 个国家 · ${ranges.length} 条山脉',
                    style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      if (ongoing.isNotEmpty) ...<Widget>[
        const SizedBox(height: 24),
        AppSectionHeader(
          title: '进行中与搁置旅程 (${ongoing.length})',
          showDivider: false,
        ),
        const SizedBox(height: 10),
        for (final Trek trek in ongoing) ...<Widget>[
          _OngoingTrekCard(
            trek: trek,
            route: catalog.routeById(trek.routeId),
            tokens: tokens,
            onOpen: () {
              final Route? route = catalog.routeById(trek.routeId);
              if (route == null) return;
              ref
                  .read(overlayControllerProvider.notifier)
                  .open(RouteDetailOverlay(routeId: route.id));
            },
            onResume: () => _resume(
              context,
              ref,
              trek.routeId,
              isPro: appState?.isPro ?? false,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
      const SizedBox(height: 24),
      AppSectionHeader(
        title: '已完成旅程 (${completed.length})',
        showDivider: false,
      ),
      const SizedBox(height: 10),
      if (completed.isEmpty)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            children: <Widget>[
              Text(
                '你还没有走过任何路线，去地图上选一条吧',
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: '前往探索地图',
                height: 40,
                onPressed: () => context.go(AppTab.explore.path),
              ),
            ],
          ),
        )
      else
        for (final Trek trek in completed) ...<Widget>[
          _CompletedTrekCard(
            trek: trek,
            route: catalog.routeById(trek.routeId),
            tokens: tokens,
            onOpen: () => ref
                .read(overlayControllerProvider.notifier)
                .open(TrekReportOverlay(trekId: trek.id)),
          ),
          const SizedBox(height: 10),
        ],
    ];
  }

  void _updateMapStyle(WidgetRef ref, MapStyle style) {
    unawaited(
      ref
          .read(focusStoreProvider)
          .updateSettings(
            (UserSettings current) => current.copyWith(mapStyle: style),
          ),
    );
  }

  Future<void> _resume(
    BuildContext context,
    WidgetRef ref,
    String routeId, {
    required bool isPro,
  }) async {
    final TrekSelectionResult result = await ref
        .read(focusStoreProvider)
        .selectOrResumeRoute(routeId, isPro: isPro);
    if (!context.mounted || result.ok) return;
    showAppToast(
      context,
      message: result.reason ?? '无法恢复该路线',
      destructive: true,
    );
  }
}

class _SubViewSwitcher extends ConsumerWidget {
  const _SubViewSwitcher({required this.current});

  final ArchiveSubView current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSegmentedControl<ArchiveSubView>(
      label: '足迹视图',
      expand: true,
      options: const <ArchiveSubView, String>{
        ArchiveSubView.stats: '统计洞察',
        ArchiveSubView.treks: '旅程档案',
      },
      value: current,
      onChanged: (ArchiveSubView view) =>
          ref.read(archiveSubViewProvider.notifier).select(view),
    );
  }
}

class _OngoingTrekCard extends StatelessWidget {
  const _OngoingTrekCard({
    required this.trek,
    required this.route,
    required this.tokens,
    required this.onOpen,
    required this.onResume,
  });

  final Trek trek;
  final Route? route;
  final DesignTokens tokens;
  final VoidCallback onOpen;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    if (route == null) return const SizedBox.shrink();
    final bool active = trek.status == TrekStatus.active;
    final double pct = (trek.walkedMeters / route!.totalMeters * 100).clamp(
      0.0,
      100.0,
    );
    return AppActionSurface(
      radius: 16,
      semanticsLabel: '${route!.name}，${active ? '当前进行中' : '已搁置'}',
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        active ? '当前进行中' : '已搁置',
                        style: AppTextStyles.sans(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· ${pct.toStringAsFixed(1)}%',
                        style: AppTextStyles.mono(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    route!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 16,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(trek.walkedMeters / 1000).toStringAsFixed(2)} / '
                    '${route!.distanceKm.toStringAsFixed(1)} km · '
                    '${formatDurationCompact(trek.focusSecondsTotal)}',
                    style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (!active)
              AppButton(
                label: '切回此路',
                variant: AppButtonVariant.outline,
                height: 40,
                onPressed: onResume,
              )
            else
              Icon(LucideIcons.chevronRight, size: 18, color: tokens.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _CompletedTrekCard extends StatelessWidget {
  const _CompletedTrekCard({
    required this.trek,
    required this.route,
    required this.tokens,
    required this.onOpen,
  });

  final Trek trek;
  final Route? route;
  final DesignTokens tokens;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (route == null) return const SizedBox.shrink();
    final DateTime? finishedAt = DateTime.tryParse(
      trek.finishedAt ?? trek.updatedAt,
    )?.toLocal();
    final String dateLabel = finishedAt == null
        ? trek.updatedAt
        : '${finishedAt.year}年${finishedAt.month}月${finishedAt.day}日';
    return AppActionSurface(
      radius: 16,
      semanticsLabel: '${route!.name}，已完成旅程',
      onTap: onOpen,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 96,
            height: 98,
            child: InvertedImage(
              assetPath: route!.coverImage,
              cacheWidth: 192,
              invertInDark: false,
              fallback: ColoredBox(color: tokens.bgElevated),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '$dateLabel 抵达',
                        style: AppTextStyles.mono(
                          size: 10,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        route!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.editorial(
                          size: 16,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${route!.distanceKm.toStringAsFixed(1)} km · '
                          '${formatDurationCompact(trek.focusSecondsTotal)}',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ),
                      Text(
                        '分心 ${trek.distractionCount} 次',
                        style: AppTextStyles.mono(
                          size: 11,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
