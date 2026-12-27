import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/future_letter.dart';
import '../../../domain/models/journey_whisper.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/world_now.dart';
import '../../../domain/models/world_postcard_record.dart';
import '../../../domain/services/route_progress.dart';
import '../../../domain/services/world_now_engine.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/poster_actions.dart';
import '../../../shared/painting/share_poster_painter.dart';
import '../../../shared/painting/world_postcard_painter.dart';
import 'roam_settlement_view.dart';
import 'widgets/settlement_bottom_actions.dart';
import 'widgets/settlement_camp_header.dart';
import 'widgets/settlement_future_letter_card.dart';
import 'widgets/settlement_journey_whispers_card.dart';
import 'widgets/settlement_milestone_card.dart';
import 'widgets/settlement_poster_preview.dart';
import 'widgets/settlement_stats_card.dart';
import 'widgets/world_postcard_preview.dart';

/// 结算（全屏页，对齐 `SettlementView.tsx`）。
///
/// 各区块已拆到 `ui/widgets/`（CampHeader / StatsCard / MilestoneCard /
/// PosterPreview / BottomActions）；海报生成/保存/分享由共享
/// [PosterActions] 收口（C-2）。
class SettlementView extends ConsumerStatefulWidget {
  const SettlementView({super.key, required this.result});

  final SettlementResult result;

  @override
  ConsumerState<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends ConsumerState<SettlementView> {
  late final PosterActions _poster = PosterActions(
    fileNameBase: 'focustrail-${widget.result.route.id}',
    specBuilder: _posterSpec,
    onStateChanged: () {
      if (mounted) setState(() {});
    },
    isMounted: () => mounted,
    showMessage: _showMessage,
  );

  late final PosterActions _worldPoster = PosterActions(
    fileNameBase: 'focustrail-world-${widget.result.route.id}',
    specBuilder: _worldPosterSpec,
    onStateChanged: () {
      if (mounted) setState(() {});
    },
    isMounted: () => mounted,
    showMessage: _showMessage,
  );

  bool get _posterBusy => _poster.busy;
  Uint8List? get _posterBytes => _poster.bytes;
  bool get _worldPosterBusy => _worldPoster.busy;
  Uint8List? get _worldPosterBytes => _worldPoster.bytes;
  String _worldBackNote = '';
  int _worldFinishedCount = 0;
  DateTime? _worldCreatedAt;
  final Set<String> _openedLetterIds = <String>{};

  SettlementResult get _result => widget.result;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SettlementResult result = _result;
    final RoamSession? roamSession = result.roamSession;
    if (roamSession != null) {
      return RoamSettlementView(
        session: roamSession,
        placeId: roamSession.placeId,
      );
    }
    final double progressPct = routeProgressPct(
      metersEarned: result.newWalkedMeters,
      totalMeters: result.route.totalMeters,
    );

    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    String sessionTag = l10n.settlementDefaultTag;
    for (final FocusTag tag in tags) {
      if (tag.id == result.session.tagId) {
        sessionTag = tag.name;
        break;
      }
    }

    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    _worldFinishedCount = treks
        .where(
          (Trek trek) =>
              trek.routeId == result.route.id &&
              trek.status == TrekStatus.finished,
        )
        .length;
    final int todayMinutes = ref.watch(todayMinutesProvider);
    // 流未就绪时显示 0，不能拿演示默认值冒充真实 streak（A3-settle-02）。
    final int streakDays =
        ref.watch(appStateProvider).valueOrNull?.streakDays ?? 0;
    final List<FutureLetter> letters =
        ref.watch(futureLettersProvider).valueOrNull ?? const <FutureLetter>[];
    FutureLetter? routeLetter;
    for (final FutureLetter letter in letters) {
      if (letter.routeId == result.route.id) {
        routeLetter = letter;
        break;
      }
    }
    if (routeLetter != null && !routeLetter.isOpened) {
      final FutureLetter toOpen = routeLetter;
      if (_openedLetterIds.add(toOpen.id)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(
            ref
                .read(futureLetterStoreProvider)
                .upsert(
                  toOpen.copyWith(
                    openedAt: DateTime.now().toUtc().toIso8601String(),
                  ),
                ),
          );
        });
      }
    }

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
                    SettlementCampHeader(
                      justFinished: result.justFinished,
                      sessionTag: sessionTag,
                      routeName: result.route.name,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 20),
                    SettlementStatsCard(
                      result: result,
                      progressPct: progressPct,
                      tokens: tokens,
                    ),
                    if (result.newlyHitMilestones.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 20),
                      SettlementMilestoneCard(result: result, tokens: tokens),
                    ],
                    const SizedBox(height: 20),
                    SettlementJourneyWhispersCard(
                      whispers: result.journeyWhispers,
                      tokens: tokens,
                    ),
                    if (routeLetter != null) ...<Widget>[
                      const SizedBox(height: 12),
                      SettlementFutureLetterCard(
                        letter: routeLetter,
                        tokens: tokens,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      l10n.settlementTodayStats(todayMinutes, streakDays),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mono(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SettlementBottomActions(
                justFinished: result.justFinished,

                posterBusy: _posterBusy,
                onReplay: _replay,
                onPoster: () {
                  _worldPoster.close();
                  return _poster.generate();
                },
                onWorldPostcard: _openWorldPostcard,
                worldPostcardBusy: _worldPosterBusy,
                onContinue: _continue,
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
          if (_worldPosterBytes != null)
            WorldPostcardPreview(
              bytes: _worldPosterBytes!,
              busy: _worldPosterBusy,
              encouragements: <String>[
                for (final WorldEncouragement item
                    in ref
                            .watch(catalogProvider)
                            .valueOrNull
                            ?.worldNow
                            .encouragements ??
                        const <WorldEncouragement>[])
                  item.text,
              ],
              whispers: <String>[
                for (final JourneyWhisper whisper in result.journeyWhispers)
                  whisper.text,
              ],
              backNote: _worldBackNote,
              onBackNoteChanged: _onWorldBackNoteChanged,
              onSave: _worldPoster.save,
              onShare: _worldPoster.share,
              onClose: _worldPoster.close,
            ),
        ],
      ),
    );
  }

  void _replay() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay.closeIfContains<SettlementOverlay>();
    overlay.open(DepartureConfigOverlay(routeId: _result.route.id));
  }

  /// 每次海报动作开始时构造：读取当前 locale 与数据，注入 renderer 与文案。
  PosterActionSpec _posterSpec() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SettlementResult result = _result;
    return PosterActionSpec(
      render: () => renderSharePosterPng(
        route: result.route,
        session: result.session,
        tagName: _sessionTagName(),
        nickname: displayNickname(
          l10n,
          ref.read(settingsProvider).valueOrNull?.nickname,
        ),
        progressPct: routeProgressPct(
          metersEarned: result.newWalkedMeters,
          totalMeters: result.route.totalMeters,
        ),
        journal: result.newlyGeneratedJournals.isEmpty
            ? null
            : result.newlyGeneratedJournals.first,
        date: DateTime.now(),
        l10n: l10n,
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
        shareText: l10n.settlementShareText(
          result.route.name,
          formatDistance(result.session.metersEarned),
        ),
      ),
    );
  }

  Future<void> _openWorldPostcard() async {
    final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
    if (catalog == null || catalog.worldNow.isEmpty) {
      _showMessage(AppLocalizations.of(context).postcardNotYet);
      return;
    }
    final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
    if (!engine.shouldGeneratePostcard(
      route: _result.route,
      finishedCount: _worldFinishedCount,
    )) {
      _showMessage(
        _worldFinishedCount <= 0
            ? AppLocalizations.of(context).postcardNotYet
            : AppLocalizations.of(context).postcardAlready,
      );
      return;
    }
    _poster.close();
    await _worldPoster.generate();
  }

  void _onWorldBackNoteChanged(String note) {
    if (_worldBackNote == note) return;
    setState(() => _worldBackNote = note);
    if (_worldPoster.bytes != null && !_worldPoster.busy) {
      unawaited(_worldPoster.generate());
    }
  }

  PosterActionSpec _worldPosterSpec() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
    final SettlementResult result = _result;
    return PosterActionSpec(
      render: () {
        if (catalog == null || catalog.worldNow.isEmpty) {
          throw StateError('world now catalog missing'); // i18n-ignore: 内部异常消息
        }
        final WorldPostcardData? data = WorldNowEngine(catalog: catalog)
            .postcardFor(
              completedAt: DateTime.now(),
              effectiveSeconds: result.session.effectiveSeconds,
              route: result.route,
              completionCount: _worldFinishedCount,
            );
        if (data == null) {
          throw StateError('world postcard unavailable'); // i18n-ignore: 内部异常消息
        }
        final DateTime createdAt = _worldCreatedAt ??= DateTime.now();
        final WorldPostcardRecord record = WorldPostcardRecord(
          id: 'world-${result.session.id}',
          routeId: result.route.id,
          trekId: result.session.trekId,
          completionCount: _worldFinishedCount,
          placeId: data.place.id,
          eventId: data.event?.id,
          note: _worldBackNote.trim().isEmpty ? null : _worldBackNote.trim(),
          effectiveSeconds: result.session.effectiveSeconds,
          frontText: data.frontText,
          createdAt: createdAt.toUtc().toIso8601String(),
        );
        unawaited(ref.read(worldPostcardStoreProvider).upsert(record));
        return renderWorldPostcardPng(
          data: data,
          catalog: catalog.worldNow,
          route: result.route,
          backNote: _worldBackNote,
          l10n: l10n,
        );
      },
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
        shareText: l10n.settlementShareText(
          result.route.name,
          formatDistance(result.session.metersEarned),
        ),
      ),
    );
  }

  String _sessionTagName() {
    final String? tagId = _result.session.tagId;
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    for (final FocusTag tag in tags) {
      if (tag.id == tagId) return tag.name;
    }
    return AppLocalizations.of(context).settlementDefaultTag;
  }

  void _continue() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay.closeIfContains<SettlementOverlay>();
    context.go(_result.justFinished ? AppTab.journal.path : AppTab.home.path);
  }

  void _showMessage(String message, {bool destructive = false}) {
    if (!mounted) return;
    showAppToast(context, message: message, destructive: destructive);
  }
}
