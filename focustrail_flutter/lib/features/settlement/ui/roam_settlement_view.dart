import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/roam_encounter.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/models/route.dart';
import '../../../domain/services/roam_journal_composer.dart';
import '../../../domain/services/roam_journal_copy.dart';
import '../../../domain/services/roam_route_resolver.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_journal_copy_l10n.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/poster_actions.dart';
import '../../../shared/painting/share_poster_painter.dart';
import 'widgets/settlement_poster_preview.dart';
import 'widgets/settlement_roam_bottom_actions.dart';
import 'widgets/settlement_roam_encounter_list.dart';
import 'widgets/settlement_roam_header.dart';
import 'widgets/settlement_roam_journal_preview.dart';
import 'widgets/settlement_roam_stats_card.dart';

/// 漫游结算页（无终点/无进度条）：时长、已漫游里程、路过列表、手账预览、
/// 海报与「再漫游一次 / 查看日记 / 返回首页」。
class RoamSettlementView extends ConsumerStatefulWidget {
  const RoamSettlementView({
    super.key,
    required this.session,
    required this.placeId,
  });

  final RoamSession session;
  final String placeId;

  @override
  ConsumerState<RoamSettlementView> createState() => _RoamSettlementViewState();
}

class _RoamSettlementViewState extends ConsumerState<RoamSettlementView> {
  late final PosterActions _poster = PosterActions(
    fileNameBase: 'focustrail-${widget.session.routeId}',
    specBuilder: _posterSpec,
    onStateChanged: () {
      if (mounted) setState(() {});
    },
    isMounted: () => mounted,
    showMessage: _showMessage,
  );

  bool get _posterBusy => _poster.busy;
  Uint8List? get _posterBytes => _poster.bytes;

  RoamSession get _session => widget.session;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<RoamPlace>> placesAsync = ref.watch(
      roamPlacesProvider,
    );
    final RoamPlace? place = ref.watch(roamPlaceByIdProvider(widget.placeId));
    if (place == null) {
      if (placesAsync.isLoading) {
        return ColoredBox(
          color: tokens.bgCanvas,
          child: const Center(child: AppSpinner(size: 24)),
        );
      }
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: Text(
            l10n.roamRouteMissing,
            style: AppTextStyles.sans(size: 13, color: tokens.inkSecondary),
          ),
        ),
      );
    }

    final RoamPlaceCopy placeCopy = roamPlaceCopy(l10n, place);
    final RoamJournalCopy copy = roamJournalCopy(l10n);
    final RoamJournalDraft draft = const RoamJournalComposer().compose(
      place: place,
      session: _session,
      copy: copy,
      placeName: placeCopy.name,
    );
    final String sessionTag = _sessionTagName(l10n);
    final int todayMinutes = ref.watch(todayMinutesProvider);
    final int streakDays =
        ref.watch(appStateProvider).valueOrNull?.streakDays ?? 0;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  children: <Widget>[
                    SettlementRoamHeader(
                      placeName: placeCopy.name,
                      sessionTag: sessionTag,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 20),
                    SettlementRoamStatsCard(
                      effectiveSeconds: _session.effectiveSeconds,
                      walkedMeters: _session.distanceM,
                      encounterCount: _session.encounters.length,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 20),
                    SettlementRoamEncounterList(
                      encounters: draft.encounters,
                      lines: draft.encounterLines,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 20),
                    SettlementRoamJournalPreview(draft: draft, tokens: tokens),
                    const SizedBox(height: 20),
                    Text(
                      l10n.settlementTodayStats(todayMinutes, streakDays),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mono(
                        size: 12,
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SettlementRoamBottomActions(
                posterBusy: _posterBusy,
                onReplay: _replay,
                onPoster: _poster.generate,
                onViewJournal: _viewJournal,
                onBackHome: _backHome,
                tokens: tokens,
              ),
            ],
          ),
          if (_posterBytes != null)
            SettlementPosterPreview(
              bytes: _posterBytes!,
              busy: _posterBusy,
              onSave: _poster.save,
              onShare: _poster.share,
              onClose: _poster.close,
            ),
        ],
      ),
    );
  }

  String _sessionTagName(AppLocalizations l10n) {
    final List<FocusSession> sessions =
        ref.read(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    String? tagId;
    for (final FocusSession session in sessions) {
      if (session.id == _session.sessionId) {
        tagId = session.tagId;
        break;
      }
    }
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    for (final FocusTag tag in tags) {
      if (tag.id == tagId) return tag.name;
    }
    return l10n.settlementDefaultTag;
  }

  void _replay() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay.closeTop();
    overlay.open(
      RoamDepartureConfigOverlay(
        placeId: widget.placeId,
        initialDurationMinutes: _session.durationMinutes,
        initialTimerMode:
            TimerMode.fromWireOrNull(_session.timerMode) ?? TimerMode.countdown,
        initialPomoPeriod: _session.durationMinutes,
      ),
    );
  }

  /// 写入跨 feature 请求并跳旅记页：由 `JournalPage` 监听后切到日记分区
  /// 并打开 `diary-<roamSession.id>` 详情（不再开创作台，见 D8）。
  void _viewJournal() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay.closeTop();
    ref.read(roamJournalRequestProvider.notifier).state = _session;
    context.go(AppTab.journal.path);
  }

  void _backHome() {
    ref.read(overlayControllerProvider.notifier).closeTop();
    context.go(AppTab.home.path);
  }

  PosterActionSpec _posterSpec() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlace? place = ref.read(roamPlaceByIdProvider(widget.placeId));
    final RoamPlaceCopy placeCopy = place == null
        ? RoamPlaceCopy(
            name: widget.placeId,
            englishName: widget.placeId,
            region: '',
            blurb: '',
            tags: const <String>[],
            bestTime: '',
          )
        : roamPlaceCopy(l10n, place);
    final RoamJournalCopy copy = roamJournalCopy(l10n);
    final RoamJournalDraft draft = place == null
        ? RoamJournalDraft(
            title: placeCopy.name,
            opening: '',
            encounterLines: const <String>[],
            closing: '',
            routeCoordinates: const <LatLngPoint>[],
            encounters: const <RoamEncounter>[],
            distanceM: _session.distanceM,
            durationMinutes: _session.durationMinutes,
            timeOfDay: RoamTimeOfDay.afternoon,
          )
        : const RoamJournalComposer().compose(
            place: place,
            session: _session,
            copy: copy,
            placeName: placeCopy.name,
          );
    final Route route = _syntheticRoute(place, placeCopy);
    final FocusSession focusSession = _focusSession();
    return PosterActionSpec(
      render: () => renderSharePosterPng(
        route: route,
        session: focusSession,
        tagName: _sessionTagName(l10n),
        nickname: displayNickname(
          l10n,
          ref.read(settingsProvider).valueOrNull?.nickname,
        ),
        progressPct: 0,
        date: DateTime.now(),
        l10n: l10n,
        roam: RoamPosterData(
          placeName: placeCopy.name,
          placeRegion: placeCopy.region,
          walkedMeters: _session.distanceM,
          effectiveSeconds: _session.effectiveSeconds,
          encounterCount: _session.encounters.length,
          encounterLines: draft.encounterLines,
          routeCoordinates: draft.routeCoordinates,
        ),
      ),
      messages: PosterMessages(
        generateFailed: (Object error) =>
            l10n.settlementPosterFailed(error.toString()),
        saveFailed: (Object error) => l10n.settlementSaveFailed(
          error is GalleryPermissionDenied
              ? l10n.galleryPermissionDenied
              : error.toString(),
        ),
        shareFailed: (Object error) =>
            l10n.settlementShareFailed(error.toString()),
        saved: l10n.settlementSavedToGallery,
        shareText: l10n.roamSettlementShareText(
          placeCopy.name,
          _session.encounters.length,
        ),
      ),
    );
  }

  Route _syntheticRoute(RoamPlace? place, RoamPlaceCopy placeCopy) {
    final String? raw = _session.routeSnapshotJson;
    if (place != null && raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final RoamRoute roamRoute = RoamRoute.fromJson(decoded);
          return RoamRouteResolver.buildRoute(place: place, route: roamRoute);
        }
      } on Object {
        // 快照损坏时退回最小合成路线（海报 roam 分支不依赖路线字段）。
      }
    }
    return Route(
      id: _session.routeId,
      name: placeCopy.name,
      englishName: placeCopy.englishName,
      region: placeCopy.region,
      country: place?.country ?? '',
      countryCode: place?.countryCode,
      mountainRange: '',
      themes: const <String>[],
      difficulty: 1,
      distanceKm: _session.distanceM / 1000,
      elevationGainM: 0,
      daysSuggested: 1,
      coverImage: place?.coverAsset ?? '',
      priceType: RoutePriceType.free,
      intro: place?.blurb ?? '',
      bestSeason: place?.bestTime ?? '',
      disclaimer: '',
      coordinates: const <LatLngPoint>[],
      milestones: const <Milestone>[],
    );
  }

  FocusSession _focusSession() => FocusSession(
    id: _session.sessionId ?? _session.id,
    trekId: _session.trekId ?? '',
    routeId: _session.routeId,
    startedAt: _session.startedAt,
    endedAt: _session.endedAt,
    effectiveSeconds: _session.effectiveSeconds,
    metersEarned: _session.distanceM,
    pauseSeconds: 0,
    distractSeconds: 0,
    distractCount: 0,
    convertRate: ConvertRate.rate100,
  );

  void _showMessage(String message, {bool destructive = false}) {
    if (!mounted) return;
    showAppToast(context, message: message, destructive: destructive);
  }
}
