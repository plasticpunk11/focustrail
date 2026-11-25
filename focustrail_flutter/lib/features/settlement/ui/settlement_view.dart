import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation_tab.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/models/trail_moment.dart';
import '../../../domain/models/trip_photo.dart';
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
    final SettlementResult result = _result;
    final double progressPct = result.route.totalMeters <= 0
        ? 0
        : (result.newWalkedMeters / result.route.totalMeters * 100)
              .clamp(0.0, 100.0)
              .toDouble();

    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    String sessionTag = '静心探索';
    for (final FocusTag tag in tags) {
      if (tag.id == result.session.tagId) {
        sessionTag = tag.name;
        break;
      }
    }

    final int todayMinutes = ref.watch(todayMinutesProvider);
    final int streakDays =
        ref.watch(appStateProvider).valueOrNull?.streakDays ?? 5;
    final bool hasMoments =
        result.newlyGeneratedJournals.isNotEmpty ||
        result.newlyCapturedPhotos.isNotEmpty;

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
                          label: '这一程的其他拾光',
                          trailing: '已收入行囊',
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
                        icon: Icons.visibility_outlined,
                        label:
                            '沿途奇遇明信片 (${result.newlyUnlockedEncounters.length})',
                        trailing: '已收入奇遇图鉴',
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
                      '今日累计专注 $todayMinutes 分钟 · 连续专注 $streakDays 天',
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
    setState(() => _posterBusy = true);
    try {
      final Uint8List bytes = await renderSharePosterPng(
        route: _result.route,
        session: _result.session,
        tagName: _sessionTagName(),
        nickname: ref.read(settingsProvider).valueOrNull?.nickname ?? '山行者',
        progressPct: _result.route.totalMeters <= 0
            ? 0
            : _result.newWalkedMeters / _result.route.totalMeters * 100,
        journal: _result.newlyGeneratedJournals.isEmpty
            ? null
            : _result.newlyGeneratedJournals.first,
        date: DateTime.now(),
      );
      if (!mounted) return;
      setState(() => _posterBytes = bytes);
    } on Object catch (error) {
      _showMessage('海报生成失败：$error');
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
    return '静心探索';
  }

  Future<void> _savePoster() async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      await savePngToGallery(
        bytes,
        name:
            'focustrail-${_result.route.id}-'
            '${DateTime.now().millisecondsSinceEpoch}',
      );
      _showMessage('已保存到相册');
    } on Object catch (error) {
      _showMessage('保存失败：$error');
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  Future<void> _sharePoster() async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      await sharePng(
        bytes,
        name: 'focustrail-${_result.route.id}',
        text:
            '${_result.route.name} · '
            '本次行进 +${formatDistance(_result.session.metersEarned)}',
      );
    } on Object catch (error) {
      _showMessage('分享失败：$error');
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
        _result.newlyGeneratedJournals.isNotEmpty ||
        _result.newlyCapturedPhotos.isNotEmpty;
    final bool openPostcards =
        !_result.justFinished && _result.newlyUnlockedEncounters.isNotEmpty;

    overlay.closeIfContains<SettlementOverlay>();
    if (openPostcards) {
      overlay.open(const BookOverlay(kind: BookKind.encounter));
    }
    context.go(goCabin ? AppTab.cabin.path : AppTab.home.path);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
            Icons.check_circle_outline,
            size: 24,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${justFinished ? '抵达路线终点' : '今日扎营休息'} · $sessionTag',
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
                  label: '有效专注',
                  value: formatTimerMmSs(result.session.effectiveSeconds),
                  tokens: tokens,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: '本次行进',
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
                '累计进度',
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
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progressPct / 100,
              minHeight: 6,
              backgroundColor: tokens.bgElevated,
              valueColor: AlwaysStoppedAnimation<Color>(tokens.inkPrimary),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                '已走 ${(result.newWalkedMeters / 1000).toStringAsFixed(2)} km',
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
              const Spacer(),
              Text(
                '全程 ${result.route.distanceKm.toStringAsFixed(1)} km',
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
          if (result.overflowMeters > 0) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              '超出终点的 ${formatDistance(result.overflowMeters)} 已计入你的累计总里程',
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
            child: Icon(
              Icons.emoji_events_outlined,
              size: 20,
              color: tokens.ctaInk,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '解锁新里程碑：$names',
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
    return Material(
      color: tokens.bgSurface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.4)),
          ),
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
                        '路线纪念品已送达',
                        style: AppTextStyles.sans(
                          size: 11,
                          letterSpacing: 2,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '轻触翻开纪念卡',
                        style: AppTextStyles.editorial(
                          size: 20,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '将自动陈列于「基地」陈列柜中',
                        style: AppTextStyles.sans(
                          size: 12,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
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
                      color: Colors.white.withValues(alpha: 0.7),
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
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        encounter.title,
                        style: AppTextStyles.editorial(
                          size: 20,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '海拔 ${encounter.elevationM.round()}m · '
                        '${encounter.milestoneName}',
                        style: AppTextStyles.mono(
                          size: 10,
                          color: Colors.white.withValues(alpha: 0.8),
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
                              Icons.landscape_outlined,
                              color: Colors.white54,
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
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            photo.caption,
                            style: AppTextStyles.sans(
                              size: 14,
                              height: 1.6,
                              color: Colors.white,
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
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xBF000000),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.memory(bytes, width: 300, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: busy ? null : () => unawaited(onSave()),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.download, size: 14),
                        label: const Text('保存卡片'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: busy ? null : () => unawaited(onShare()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0x66FFFFFF)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.share_outlined, size: 14),
                        label: const Text('分享'),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: busy ? null : onClose,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('关闭'),
                      ),
                    ],
                  ),
                  if (busy) ...<Widget>[
                    const SizedBox(height: 12),
                    const CircularProgressIndicator(color: Colors.white),
                  ],
                ],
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
    final String continueLabel = hasMoments
        ? '收入行囊'
        : justFinished
        ? '去「基地」陈列纪念品'
        : hasEncounters
        ? '去「基地」查看新奇遇明信片'
        : '回到首页';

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
                  child: OutlinedButton.icon(
                    onPressed: onReplay,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: tokens.bgSurface,
                      foregroundColor: tokens.inkPrimary,
                      side: BorderSide(color: tokens.hairline),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.refresh, size: 14),
                    label: Text(
                      '再来一次',
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: posterBusy ? null : () => unawaited(onPoster()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: tokens.bgSurface,
                      foregroundColor: tokens.inkPrimary,
                      side: BorderSide(color: tokens.hairline),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 14),
                    label: Text(
                      '生成分享卡',
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.ctaBg,
                foregroundColor: tokens.ctaInk,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.home_outlined, size: 16),
              label: Text(
                continueLabel,
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.ctaInk,
                ),
              ),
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
                                Icons.landscape_outlined,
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
                            '今日一页',
                            style: AppTextStyles.sans(
                              size: 11,
                              weight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: const Color(0xE6FFFFFF),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '路线影像',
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
                      '已收入基地「山行日记」',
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
    return Material(
      color: tokens.bgSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline),
          ),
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
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stack,
                      ) => ColoredBox(
                        color: tokens.bgElevated,
                        child: Center(
                          child: Icon(
                            Icons.landscape_outlined,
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
                      style: AppTextStyles.mono(
                        size: 10,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    return Column(
      children: <Widget>[
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: <Widget>[
                Text(
                  '本次行程数据',
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  _open ? '收起' : '展开',
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
                const SizedBox(width: 4),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  size: 16,
                  color: tokens.inkMuted,
                ),
              ],
            ),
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
  return Color(int.parse(padded, radix: 16));
}
