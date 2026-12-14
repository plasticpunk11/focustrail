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

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_progress.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/share_poster_painter.dart';

/// 结算（全屏页，对齐 `SettlementView.tsx`）。
class SettlementView extends ConsumerStatefulWidget {
  const SettlementView({super.key, required this.result});

  final SettlementResult result;

  @override
  ConsumerState<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends ConsumerState<SettlementView> {
  bool _posterBusy = false;
  Uint8List? _posterBytes;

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
                    _StatsCard(
                      result: result,
                      progressPct: progressPct,
                      tokens: tokens,
                    ),
                    if (result.newlyHitMilestones.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 20),
                      _MilestoneCard(result: result, tokens: tokens),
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

                posterBusy: _posterBusy,
                onReplay: _replay,
                onPoster: _generatePoster,
                onContinue: _continue,
                tokens: tokens,
              ),
            ],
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
        l10n.settlementSaveFailed(
          error is GalleryPermissionDenied
              ? l10n.galleryPermissionDenied
              : error.toString(),
        ),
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
    overlay.closeIfContains<SettlementOverlay>();
    context.go(_result.justFinished ? AppTab.journal.path : AppTab.home.path);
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
    required this.posterBusy,
    required this.onReplay,
    required this.onPoster,
    required this.onContinue,
    required this.tokens,
  });

  final bool justFinished;
  final bool posterBusy;
  final VoidCallback onReplay;
  final Future<void> Function() onPoster;
  final VoidCallback onContinue;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String continueLabel = justFinished
        ? l10n.settlementContinueSouvenir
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
