import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_slider.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/roam_graph.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/models/world_now.dart';
import '../../../domain/services/roam_route_resolver.dart';
import '../../../domain/services/roam_walk_generator.dart';
import '../../../domain/support/format.dart';
import '../../../domain/support/roam_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/overlay/overlay_controller.dart';
import 'archive_l10n.dart';

/// 旅程报告覆盖层（Phase 7：替代 Phase 4 的页级回放入口）。
///
/// 对齐 Web `ArchiveView` 的 report modal：回放地图 + 指标 + 分段明细。
class TrekReportView extends ConsumerStatefulWidget {
  const TrekReportView({super.key, required this.trekId});

  final String trekId;

  @override
  ConsumerState<TrekReportView> createState() => _TrekReportViewState();
}

class _WorldEchoSection extends StatelessWidget {
  const _WorldEchoSection({
    required this.catalog,
    required this.route,
    required this.trek,
    required this.tokens,
  });

  final TrailCatalog catalog;
  final Route route;
  final Trek trek;
  final DesignTokens tokens;

  List<WorldAlmanacEvent> _events() {
    final WorldNowCatalog worldNow = catalog.worldNow;
    if (worldNow.isEmpty) return const <WorldAlmanacEvent>[];
    final DateTime start =
        DateTime.tryParse(trek.startedAt)?.toLocal() ?? DateTime.now();
    final DateTime end = trek.finishedAt == null
        ? DateTime.now()
        : (DateTime.tryParse(trek.finishedAt!)?.toLocal() ?? DateTime.now());
    final Set<int> months = <int>{};
    DateTime cursor = DateTime(start.year, start.month);
    final DateTime last = DateTime(end.year, end.month);
    while (!cursor.isAfter(last) && months.length < 12) {
      months.add(cursor.month);
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    final Set<String> placeIds = <String>{
      for (final WorldPlace place in worldNow.routePlacesFor(route.id))
        place.id,
      ...worldNow.worldPlaces.map((WorldPlace p) => p.id),
    };
    return worldNow.almanac
        .where(
          (WorldAlmanacEvent e) =>
              placeIds.contains(e.placeId) && e.months.any(months.contains),
        )
        .take(3)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<WorldAlmanacEvent> events = _events();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: l10n.journeyReportWorldEchoTitle,
          showDivider: false,
        ),
        const SizedBox(height: 8),
        if (events.isEmpty)
          Text(
            l10n.journeyReportWorldEchoEmpty,
            style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
          )
        else
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: tokens.bgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final WorldAlmanacEvent event in events) ...<Widget>[
                  Text(
                    '${catalog.worldNow.placeById(event.placeId)?.name ?? event.placeId} · ${event.title}',
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.line,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.4,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  if (event != events.last) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TrekReportViewState extends ConsumerState<TrekReportView> {
  double _replayMeters = 0;
  bool _isReplaying = false;
  bool _initialized = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final List<FocusSession> sessions =
        ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();

    Trek? trek;
    for (final Trek item in treks) {
      if (item.id == widget.trekId) {
        trek = item;
        break;
      }
    }
    final RoamRouteRef? roamRef = trek == null
        ? null
        : RoamRouteResolver.parse(trek.routeId);
    final RoamPlace? roamPlace = roamRef == null
        ? null
        : ref.watch(roamPlaceByIdProvider(roamRef.placeId));
    final RoamGraph? roamGraph = roamRef == null
        ? null
        : ref.watch(roamGraphProvider(roamRef.placeId));
    final List<RoamSession> roamSessions = roamRef == null
        ? const <RoamSession>[]
        : ref.watch(roamSessionsProvider).valueOrNull ?? const <RoamSession>[];
    final Route? route = trek == null
        ? null
        : roamRef != null
        ? _resolveRoamRoute(
            trek: trek,
            ref: roamRef,
            place: roamPlace,
            graph: roamGraph,
            sessions: roamSessions,
          )
        : catalog?.routeById(trek.routeId);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 24)),
      );
    }
    if (trek == null || route == null) {
      return _MissingReport(tokens: tokens, onClose: () => _close());
    }

    if (!_initialized) {
      // 打开时展示全程（对齐 Web：`setReplayMeters(route.distanceKm * 1000)`）。
      _replayMeters = route.totalMeters;
      _initialized = true;
    }

    final List<FocusSession> reportSessions = sessions
        .where((FocusSession s) => s.trekId == trek!.id)
        .toList(growable: false);

    final String title = roamPlace == null
        ? route.name
        : roamPlaceCopy(l10n, roamPlace).name;
    return FullscreenPage(
      title: title,
      subtitle: l10n.archiveReportSubtitle,
      onClose: _close,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: tokens.hairline),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 230,
                    child: TrailMap(
                      mode: TrailMapMode.replay,
                      theme: settings.theme,
                      route: route,
                      landmarks: catalog.landmarks,
                      walkedMeters: _replayMeters,
                      controlsInsets: const EdgeInsets.only(top: 10, right: 10),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.bgSurface,
                      border: Border(top: BorderSide(color: tokens.hairline)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.archiveReplayProgress(
                              (_replayMeters / 1000).toStringAsFixed(2),
                              route.distanceKm.toStringAsFixed(1),
                            ),
                            style: AppTextStyles.mono(
                              size: 11,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        ),
                        AppButton(
                          label: _isReplaying
                              ? l10n.archiveReplaying
                              : l10n.archiveReplay,
                          height: 32,
                          icon: Icon(
                            _isReplaying
                                ? LucideIcons.rotateCcw
                                : LucideIcons.play,
                            size: 13,
                          ),
                          onPressed: () => _toggleReplay(route),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppSlider(
            value: math
                .min(
                  1,
                  route.totalMeters <= 0
                      ? 0
                      : _replayMeters / route.totalMeters,
                )
                .toDouble(),
            semanticsLabel: l10n.archiveReplaySemantics,
            onChanged: (double value) {
              _timer?.cancel();
              setState(() {
                _isReplaying = false;
                _replayMeters = value * route.totalMeters;
              });
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _Metric(
                tokens: tokens,
                label: l10n.archiveTotalInvestment,
                value: formatDurationCompact(trek.focusSecondsTotal),
              ),
              const SizedBox(width: 10),
              _Metric(
                tokens: tokens,
                label: l10n.archiveDistractionCount,
                value: l10n.archiveCountTimes(trek.distractionCount),
              ),
              const SizedBox(width: 10),
              _Metric(
                tokens: tokens,
                label: l10n.archiveAbandonCount,
                value: l10n.archiveCountTimes(trek.abandonCount),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _WorldEchoSection(
            catalog: catalog,
            route: route,
            trek: trek,
            tokens: tokens,
          ),
          const SizedBox(height: 20),
          AppSectionHeader(
            title: l10n.archiveSessionSegments,
            showDivider: false,
          ),
          const SizedBox(height: 10),
          if (reportSessions.isEmpty)
            Text(
              l10n.archiveNoSegments,
              style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tokens.hairline),
              ),
              child: Column(
                children: <Widget>[
                  for (
                    int index = 0;
                    index < reportSessions.length;
                    index += 1
                  ) ...<Widget>[
                    if (index > 0) const AppSeparator(),
                    _SessionRow(
                      session: reportSessions[index],
                      tagName: _tagName(
                        l10n,
                        tags,
                        reportSessions[index].tagId,
                      ),
                      tokens: tokens,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Route? _resolveRoamRoute({
    required Trek trek,
    required RoamRouteRef ref,
    required RoamPlace? place,
    required RoamGraph? graph,
    required List<RoamSession> sessions,
  }) {
    if (place == null) return null;
    RoamSession? session;
    for (final RoamSession item in sessions) {
      if (item.trekId == trek.id || item.routeId == trek.routeId) {
        session = item;
        break;
      }
    }
    RoamRoute? roamRoute;
    final String? raw = session?.routeSnapshotJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final RoamRoute parsed = RoamRoute.fromJson(decoded);
          if (parsed.coordinates.length >= 2) roamRoute = parsed;
        }
      } on Object {
        roamRoute = null;
      }
    }
    if (roamRoute == null && graph != null) {
      final double targetM = session != null && session.distanceM > 0
          ? session.distanceM
          : trek.walkedMeters > 0
          ? trek.walkedMeters
          : roamTargetMeters(
              mode: TimerMode.countdown,
              durationMinutes: session?.durationMinutes ?? 15,
              pomoPeriod: session?.durationMinutes ?? 15,
            );
      try {
        roamRoute = const RoamWalkGenerator().generate(
          place: place,
          graph: graph,
          seed: ref.seed,
          targetM: targetM,
        );
      } on Object {
        roamRoute = null;
      }
    }
    if (roamRoute == null) return null;
    return RoamRouteResolver.buildRoute(place: place, route: roamRoute);
  }

  String _tagName(AppLocalizations l10n, List<FocusTag> tags, String? tagId) {
    for (final FocusTag tag in tags) {
      if (tag.id == tagId) return archiveFocusTagName(l10n, tag);
    }
    return l10n.settlementDefaultTag;
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .close(TrekReportOverlay(trekId: widget.trekId));
  }

  void _toggleReplay(Route route) {
    _timer?.cancel();
    if (_isReplaying) {
      setState(() => _isReplaying = false);
      return;
    }
    setState(() {
      _replayMeters = 0;
      _isReplaying = true;
    });
    // 对齐 Web：60ms 步进，60 步播完全程。
    _timer = Timer.periodic(const Duration(milliseconds: 60), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _replayMeters += route.totalMeters / 60;
        if (_replayMeters >= route.totalMeters) {
          _replayMeters = route.totalMeters;
          _isReplaying = false;
          timer.cancel();
        }
      });
    });
  }
}

class _MissingReport extends StatelessWidget {
  const _MissingReport({required this.tokens, required this.onClose});

  final DesignTokens tokens;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                AppLocalizations.of(context).archiveReportMissing,
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: AppLocalizations.of(context).commonBack,
                variant: AppButtonVariant.ghost,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final DesignTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.tagName,
    required this.tokens,
  });

  final FocusSession session;
  final String tagName;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final DateTime? ended = DateTime.tryParse(session.endedAt)?.toLocal();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String date = ended == null
        ? session.endedAt
        : archiveMediumDate(l10n, ended);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$date · $tagName',
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.archiveSessionDetail(
                    // 与 A1-09 统一：不足 1 分钟记 1 分钟，不显示 0。
                    math.max(1, (session.effectiveSeconds / 60).round()),
                    session.distractCount,
                  ),
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          Text(
            '+${formatDistance(session.metersEarned)}',
            style: AppTextStyles.mono(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
