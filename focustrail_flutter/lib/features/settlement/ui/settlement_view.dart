import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_action_row.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_progress.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/models/trail_moment.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/postcard_painter.dart';
import '../../../shared/painting/share_poster_painter.dart';

/// 结算（全屏页，对齐 `SettlementView.tsx`）。
class SettlementView extends ConsumerStatefulWidget {
  const SettlementView({super.key, required this.result});

  final SettlementResult result;

  @override
  ConsumerState<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends ConsumerState<SettlementView> {
  bool _cardFlipped = false;
  bool _posterBusy = false;
  Uint8List? _posterBytes;
  TripPhoto? _lightboxPhoto;

  SettlementResult get _result => widget.result;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SettlementResult result = _result;
    final double progressPct = result.route.totalMeters <= 0
        ? 0
        : (result.newWalkedMeters / result.route.totalMeters * 100)
              .clamp(0.0, 100.0)
              .toDouble();

    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    String sessionTag = l10n.settlementDefaultTag;
    for (final FocusTag tag in tags) {
      if (tag.id == result.session.tagId) {
        sessionTag = tag.name;
        break;
      }
    }

    final int todayMinutes = ref.watch(todayMinutesProvider);
    // 流未就绪时显示 0，不能拿演示默认值冒充真实 streak（A3-settle-02）。
    final int streakDays =
        ref.watch(appStateProvider).valueOrNull?.streakDays ?? 0;
    // 「有拾光」只以 moments 为准：Web 内存 store 的 journals/photos 与
    // moments 可能分裂，用两套判定会出现「按钮说去拾光袋、页面没有卡」
    // 的错位（A3-settle-01）。
    final bool hasMoments = result.moments.isNotEmpty;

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
                    _CampHeader(
                      justFinished: result.justFinished,
                      sessionTag: sessionTag,
                      routeName: result.route.name,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 20),
                    if (result.moments.isNotEmpty) ...<Widget>[
                      _DayPageCard(
                        moment: result.moments.first,
                        tokens: tokens,
                        onPhotoTap: () => setState(
                          () => _lightboxPhoto = result.moments.first.photo,
                        ),
                      ),
                      if (result.moments.length > 1) ...<Widget>[
                        const SizedBox(height: 18),
                        _SectionHeader(
                          label: l10n.settlementOtherMoments,
                          trailing: l10n.settlementStoredInBag,
                          tokens: tokens,
                        ),
                        const SizedBox(height: 10),
                        _MomentStrip(
                          moments: result.moments.skip(1).toList(),
                          tokens: tokens,
                          onTap: (TripPhoto photo) =>
                              setState(() => _lightboxPhoto = photo),
                        ),
                      ],
                      const SizedBox(height: 18),
                      _CollapsibleStats(
                        result: result,
                        progressPct: progressPct,
                        tokens: tokens,
                      ),
                    ] else ...<Widget>[
                      _StatsCard(
                        result: result,
                        progressPct: progressPct,
                        tokens: tokens,
                      ),
                    ],
                    if (result.newlyUnlockedEncounters.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 20),
                      _SectionHeader(
                        icon: LucideIcons.eye,
                        label: l10n.settlementEncounterPostcards(
                          result.newlyUnlockedEncounters.length,
                        ),
                        trailing: l10n.settlementEncountersCollected,
                        tokens: tokens,
                      ),
                      const SizedBox(height: 12),
                      for (final TrailEncounter encounter
                          in result.newlyUnlockedEncounters)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: EncounterPostcardCard(
                            encounter: encounter,
                            routeName: result.route.name,
                            tokens: tokens,
                          ),
                        ),
                    ],
                    if (result.newlyHitMilestones.isNotEmpty &&
                        result.newlyUnlockedEncounters.isEmpty) ...<Widget>[
                      const SizedBox(height: 20),
                      _MilestoneCard(result: result, tokens: tokens),
                    ],
                    if (result.justFinished) ...<Widget>[
                      const SizedBox(height: 20),
                      _SouvenirCard(
                        flipped: _cardFlipped,
                        result: result,
                        onTap: () =>
                            setState(() => _cardFlipped = !_cardFlipped),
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
              _BottomActions(
                justFinished: result.justFinished,
                hasEncounters: result.newlyUnlockedEncounters.isNotEmpty,
                hasMoments: hasMoments,
                posterBusy: _posterBusy,
                onReplay: _replay,
                onPoster: _generatePoster,
                onContinue: _continue,
                tokens: tokens,
              ),
            ],
          ),
          if (_lightboxPhoto != null)
            _PhotoLightbox(
              photo: _lightboxPhoto!,
              onClose: () => setState(() => _lightboxPhoto = null),
            ),
          if (_posterBytes != null)
            _PosterPreview(
              bytes: _posterBytes!,
              busy: _posterBusy,
              onSave: _savePoster,
              onShare: _sharePoster,
              onClose: () => setState(() => _posterBytes = null),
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

  Future<void> _generatePoster() async {
    if (_posterBusy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _posterBusy = true);
    try {
      final Uint8List bytes = await renderSharePosterPng(
        route: _result.route,
        session: _result.session,
        tagName: _sessionTagName(),
        nickname: displayNickname(
          AppLocalizations.of(context),
          ref.read(settingsProvider).valueOrNull?.nickname,
        ),
        progressPct: _result.route.totalMeters <= 0
            ? 0
            : _result.newWalkedMeters / _result.route.totalMeters * 100,
        journal: _result.newlyGeneratedJournals.isEmpty
            ? null
            : _result.newlyGeneratedJournals.first,
        date: DateTime.now(),
        l10n: l10n,
      );
      if (!mounted) return;
      setState(() => _posterBytes = bytes);
    } on Object catch (error) {
      _showMessage(
        l10n.settlementPosterFailed(error.toString()),
        destructive: true,
      );
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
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

  Future<void> _savePoster() async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _posterBusy = true);
    try {
      await savePngToGallery(
        bytes,
        name:
            'focustrail-${_result.route.id}-'
            '${DateTime.now().millisecondsSinceEpoch}',
      );
      _showMessage(l10n.settlementSavedToGallery);
    } on Object catch (error) {
      _showMessage(
        l10n.settlementSaveFailed(error.toString()),
        destructive: true,
      );
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  Future<void> _sharePoster() async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _posterBusy = true);
    try {
      await sharePng(
        bytes,
        name: 'focustrail-${_result.route.id}',
        text: l10n.settlementShareText(
          _result.route.name,
          formatDistance(_result.session.metersEarned),
        ),
      );
    } on Object catch (error) {
      _showMessage(
        l10n.settlementShareFailed(error.toString()),
        destructive: true,
      );
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  void _continue() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    final bool goCabin =
        _result.justFinished ||
        _result.newlyUnlockedEncounters.isNotEmpty ||
        _result.moments.isNotEmpty;
    final bool openPostcards =
        !_result.justFinished && _result.newlyUnlockedEncounters.isNotEmpty;

    overlay.closeIfContains<SettlementOverlay>();
    if (openPostcards) {
      overlay.open(const BookOverlay(kind: BookKind.encounter));
    }
    context.go(goCabin ? AppTab.cabin.path : AppTab.home.path);
  }

  void _showMessage(String message, {bool destructive = false}) {
    if (!mounted) return;
    showAppToast(context, message: message, destructive: destructive);
  }
}

class _CampHeader extends StatelessWidget {
  const _CampHeader({
    required this.justFinished,
    required this.sessionTag,
    required this.routeName,
    required this.tokens,
  });

  final bool justFinished;
  final String sessionTag;
  final String routeName;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Icon(
            LucideIcons.circleCheck,
            size: 24,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.settlementCampHeader(
            justFinished ? l10n.settlementArrived : l10n.settlementCampRested,
            sessionTag,
          ),
          style: AppTextStyles.sans(
            size: 11,
            letterSpacing: 1.2,
            color: tokens.inkMuted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          routeName,
          textAlign: TextAlign.center,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.result,
    required this.progressPct,
    required this.tokens,
  });

  final SettlementResult result;
  final double progressPct;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _Stat(
                  label: l10n.settlementEffectiveFocus,
                  value: formatTimerMmSs(result.session.effectiveSeconds),
                  tokens: tokens,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: l10n.settlementSessionDistance,
                  value: '+${formatDistance(result.session.metersEarned)}',
                  tokens: tokens,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Text(
                l10n.settlementCumulativeProgress,
                style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
              ),
              const Spacer(),
              Text(
                '${progressPct.toStringAsFixed(1)}%',
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgress(
            value: (progressPct / 100).clamp(0.0, 1.0),
            height: 6,
            semanticsLabel: l10n.settlementProgressSemantics(
              progressPct.toStringAsFixed(1),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                l10n.settlementWalkedKm(
                  (result.newWalkedMeters / 1000).toStringAsFixed(2),
                ),
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
              const Spacer(),
              Text(
                l10n.settlementTotalKm(
                  result.route.distanceKm.toStringAsFixed(1),
                ),
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
          if (!result.justFinished) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.settlementCheckpointSaved,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(
                size: 11,
                height: 1.5,
                color: tokens.inkSecondary,
              ),
            ),
          ],
          if (result.overflowMeters > 0) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.settlementOverflow(formatDistance(result.overflowMeters)),
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.tokens});

  final String label;
  final String value;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTextStyles.mono(
              size: 24,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.trailing,
    required this.tokens,
    this.icon,
  });

  final String label;
  final String trailing;
  final IconData? icon;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: tokens.inkSecondary),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
          ),
          Text(
            trailing,
            style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.result, required this.tokens});

  final SettlementResult result;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String names = result.newlyHitMilestones
        .map((m) => m.name)
        .join(' · ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.ctaBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.trophy, size: 20, color: tokens.ctaInk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.settlementMilestoneUnlocked(names),
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  result.newlyHitMilestones.last.note,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SouvenirCard extends StatelessWidget {
  const _SouvenirCard({
    required this.flipped,
    required this.result,
    required this.onTap,
    required this.tokens,
  });

  final bool flipped;
  final SettlementResult result;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppActionSurface(
      radius: 24,
      semanticsLabel: flipped
          ? l10n.settlementSouvenirBackSemantics
          : l10n.settlementSouvenirFrontSemantics,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: flipped
              ? Column(
                  key: const ValueKey<String>('back'),
                  children: <Widget>[
                    Text(
                      result.route.souvenir.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mono(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      result.route.souvenir.name,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.editorial(
                        size: 20,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      result.route.souvenir.story,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey<String>('front'),
                  children: <Widget>[
                    Text(
                      l10n.settlementSouvenirDelivered,
                      style: AppTextStyles.sans(
                        size: 11,
                        letterSpacing: 2,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.settlementTapToFlip,
                      style: AppTextStyles.editorial(
                        size: 20,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.settlementSouvenirBaseHint,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// 奇遇明信片（Phase 3 结算展示；Phase 7 增加 720×900 导出）。
class EncounterPostcardCard extends StatelessWidget {
  const EncounterPostcardCard({
    super.key,
    required this.encounter,
    required this.routeName,
    required this.tokens,
  });

  final TrailEncounter encounter;
  final String routeName;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color skyTop = _hexColor(encounter.palette.skyTop);
    final Color skyBottom = _hexColor(encounter.palette.skyBottom);

    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[skyTop, skyBottom],
                    ),
                  ),
                ),
                CustomPaint(
                  painter: EncounterPostcardArtPainter(
                    palette: encounter.palette,
                    motif: encounter.motif,
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 14,
                  child: Text(
                    routeName,
                    style: AppTextStyles.mono(
                      size: 10,
                      color: const Color(0xB3FFFFFF),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        encounter.subtitle,
                        style: AppTextStyles.mono(
                          size: 10,
                          color: const Color(0xD9FFFFFF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        encounter.title,
                        style: AppTextStyles.editorial(
                          size: 20,
                          weight: FontWeight.w600,
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.commonElevationMeters(encounter.elevationM.round())} · '
                        '${encounter.milestoneName}',
                        style: AppTextStyles.mono(
                          size: 10,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              encounter.story,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.65,
                color: tokens.inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoLightbox extends StatelessWidget {
  const _PhotoLightbox({required this.photo, required this.onClose});

  final TripPhoto photo;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xD9000000),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: 380,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF121316),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0x26FFFFFF)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Image.asset(
                      photo.imageUrl,
                      cacheWidth: 860,
                      height: 320,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stack,
                          ) => const SizedBox(
                            height: 200,
                            child: Icon(
                              LucideIcons.image,
                              color: Color(0x8AFFFFFF),
                              size: 32,
                            ),
                          ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${photo.locationLabel}'
                            '${photo.elevationM == null ? '' : ' · ${photo.elevationM!.round()}m'}',
                            style: AppTextStyles.mono(
                              size: 11,
                              color: const Color(0xA6FFFFFF),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            photo.caption,
                            style: AppTextStyles.sans(
                              size: 14,
                              height: 1.6,
                              color: const Color(0xFFFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PosterPreview extends StatelessWidget {
  const _PosterPreview({
    required this.bytes,
    required this.busy,
    required this.onSave,
    required this.onShare,
    required this.onClose,
  });

  final Uint8List bytes;
  final bool busy;
  final Future<void> Function() onSave;
  final Future<void> Function() onShare;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xBF000000),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                constraints: const BoxConstraints(maxWidth: 348),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.memory(
                        bytes,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: <Widget>[
                        AppButton(
                          label: l10n.settlementSaveCard,
                          height: 40,
                          icon: const Icon(LucideIcons.download, size: 14),
                          isBusy: busy,
                          onPressed: () => unawaited(onSave()),
                        ),
                        AppButton(
                          label: l10n.commonShare,
                          variant: AppButtonVariant.outline,
                          height: 40,
                          icon: const Icon(LucideIcons.share, size: 14),
                          onPressed: busy ? null : () => unawaited(onShare()),
                        ),
                        AppButton(
                          label: l10n.commonClose,
                          variant: AppButtonVariant.ghost,
                          height: 40,
                          onPressed: busy ? null : onClose,
                        ),
                      ],
                    ),
                    if (busy) ...<Widget>[
                      const SizedBox(height: 12),
                      const AppSpinner(size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.justFinished,
    required this.hasEncounters,
    required this.hasMoments,
    required this.posterBusy,
    required this.onReplay,
    required this.onPoster,
    required this.onContinue,
    required this.tokens,
  });

  final bool justFinished;
  final bool hasEncounters;
  final bool hasMoments;
  final bool posterBusy;
  final VoidCallback onReplay;
  final Future<void> Function() onPoster;
  final VoidCallback onContinue;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String continueLabel = hasMoments
        ? l10n.settlementContinueBag
        : justFinished
        ? l10n.settlementContinueSouvenir
        : hasEncounters
        ? l10n.settlementContinuePostcards
        : l10n.settlementBackHome;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: tokens.bgCanvas,
          border: Border(top: BorderSide(color: tokens.hairline)),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: l10n.settlementAgain,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(LucideIcons.refreshCw, size: 14),
                    onPressed: onReplay,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: l10n.settlementGenerateShareCard,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(LucideIcons.share, size: 14),
                    isBusy: posterBusy,
                    onPressed: () => unawaited(onPoster()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              label: continueLabel,
              expand: true,
              icon: const Icon(LucideIcons.house, size: 16),
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

/// 「今日一页」：本次专注的第一段拾光，大图 + 手记，作为结算首屏主角。
class _DayPageCard extends StatelessWidget {
  const _DayPageCard({
    required this.moment,
    required this.tokens,
    required this.onPhotoTap,
  });

  final TrailMoment moment;
  final DesignTokens tokens;
  final VoidCallback onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GestureDetector(
            onTap: onPhotoTap,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOut,
              builder: (BuildContext context, double value, Widget? child) =>
                  Opacity(opacity: value, child: child),
              child: SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Image.asset(
                      moment.photo.imageUrl,
                      cacheWidth: 900,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stack,
                          ) => ColoredBox(
                            color: tokens.bgElevated,
                            child: Center(
                              child: Icon(
                                LucideIcons.image,
                                color: tokens.inkMuted,
                              ),
                            ),
                          ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0x33000000),
                            Color(0x00000000),
                            Color(0x99000000),
                          ],
                          stops: <double>[0, 0.45, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 14,
                      right: 14,
                      child: Row(
                        children: <Widget>[
                          Text(
                            l10n.settlementTodayPage,
                            style: AppTextStyles.sans(
                              size: 11,
                              weight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: const Color(0xE6FFFFFF),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            l10n.settlementRoutePhotos,
                            style: AppTextStyles.mono(
                              size: 10,
                              color: const Color(0xB3FFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Text(
                        '${moment.placeLabel} · ${moment.timeLabel}'
                        ' · ${moment.elevationM.round()} m',
                        style: AppTextStyles.sans(
                          size: 11,
                          weight: FontWeight.w600,
                          color: const Color(0xE6FFFFFF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  moment.journal.title,
                  style: AppTextStyles.editorial(
                    size: 21,
                    weight: FontWeight.w600,
                    height: 1.35,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  moment.journal.content,
                  style: AppTextStyles.sans(
                    size: 13,
                    height: 1.85,
                    color: tokens.inkSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: tokens.hairline),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Text(
                      l10n.settlementSavedDiary,
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${moment.timeLabel} · ${moment.photo.elevationM?.round() ?? 0} m',
                      style: AppTextStyles.mono(
                        size: 10,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 其余拾光的横向卡片流。
class _MomentStrip extends StatelessWidget {
  const _MomentStrip({
    required this.moments,
    required this.tokens,
    required this.onTap,
  });

  final List<TrailMoment> moments;
  final DesignTokens tokens;
  final ValueChanged<TripPhoto> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 214,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: moments.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          final TrailMoment moment = moments[index];
          return SizedBox(
            width: 232,
            child: _MomentTile(
              moment: moment,
              tokens: tokens,
              onTap: () => onTap(moment.photo),
            ),
          );
        },
      ),
    );
  }
}

class _MomentTile extends StatelessWidget {
  const _MomentTile({
    required this.moment,
    required this.tokens,
    required this.onTap,
  });

  final TrailMoment moment;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppActionSurface(
      radius: 20,
      semanticsLabel: l10n.settlementMomentSemantics(
        moment.journal.title,
        moment.placeLabel,
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: 118,
            width: double.infinity,
            child: Image.asset(
              moment.photo.imageUrl,
              cacheWidth: 520,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stack) =>
                      ColoredBox(
                        color: tokens.bgElevated,
                        child: Center(
                          child: Icon(
                            LucideIcons.image,
                            size: 20,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  moment.journal.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.editorial(
                    size: 14,
                    weight: FontWeight.w600,
                    height: 1.35,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${moment.placeLabel} · ${moment.timeLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 统计折叠：首屏让位给照片与手记，数据按需展开。
class _CollapsibleStats extends StatefulWidget {
  const _CollapsibleStats({
    required this.result,
    required this.progressPct,
    required this.tokens,
  });

  final SettlementResult result;
  final double progressPct;
  final DesignTokens tokens;

  @override
  State<_CollapsibleStats> createState() => _CollapsibleStatsState();
}

class _CollapsibleStatsState extends State<_CollapsibleStats> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = widget.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        AppActionRow(
          key: const Key('settlement-stats-toggle'),
          label: l10n.settlementTripData,
          onTap: () => setState(() => _open = !_open),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _open ? l10n.commonCollapse : l10n.commonExpand,
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
              const SizedBox(width: 4),
              Icon(
                _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 16,
                color: tokens.inkMuted,
              ),
            ],
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _StatsCard(
              result: widget.result,
              progressPct: widget.progressPct,
              tokens: tokens,
            ),
          ),
          crossFadeState: _open
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
        ),
      ],
    );
  }
}

Color _hexColor(String value) {
  final String cleaned = value.replaceFirst('#', '');
  final String padded = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
  // 坏值（外置/云端 palette）不能让整页崩掉（A3-settle-03）。
  final int? parsed = int.tryParse(padded, radix: 16);
  return parsed == null ? const Color(0xFF1F2937) : Color(parsed);
}
