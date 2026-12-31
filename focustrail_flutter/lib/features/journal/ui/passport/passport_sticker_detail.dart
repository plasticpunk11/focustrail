import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import '../../controller/journal_achievements_controller.dart';
import '../journal_feedback.dart';
import 'holo_sticker_card.dart';
import 'journal_achievement_l10n.dart';
import 'journal_passport_l10n.dart';
import 'passport_palette.dart';
import 'passport_wall.dart';

/// 成就详情：全屏贴纸轮播（对应图 2）。
///
/// - 中间当前成就最大，左右邻贴纸缩小并在屏幕两侧只露边缘；
/// - 左右滑动切换成就，点击侧边贴纸也可居中；
/// - 贴纸保留指针/传感器 3D 倾斜，轮播叠加透视旋转与缩放；
/// - 只做展示与既有「揭开并收录」，不提供穿戴/分享/奖励使用入口。
class PassportStickerDetail extends ConsumerStatefulWidget {
  const PassportStickerDetail({
    super.key,
    required this.achievementId,
    this.onClose,
  });

  final String achievementId;

  /// 关闭回调；为空时 `overlayControllerProvider.notifier.closeTop()`。
  final VoidCallback? onClose;

  @override
  ConsumerState<PassportStickerDetail> createState() =>
      _PassportStickerDetailState();
}

class _PassportStickerDetailState extends ConsumerState<PassportStickerDetail> {
  static const double _viewportFraction = 0.66;

  PageController? _pageController;
  int _currentIndex = 0;
  Timer? _claimTimer;
  bool _justClaimed = false;

  @override
  void dispose() {
    _claimTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  void _close() {
    final VoidCallback? onClose = widget.onClose;
    if (onClose != null) {
      onClose();
      return;
    }
    ref.read(overlayControllerProvider.notifier).closeTop();
  }

  void _selectPage(int index) {
    final PageController? controller = _pageController;
    if (controller == null || index == _currentIndex) return;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion || !controller.hasClients) {
      if (controller.hasClients) controller.jumpToPage(index);
      setState(() => _currentIndex = index);
      return;
    }
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _claim(String achievementId, String title) async {
    final bool ok = await ref
        .read(journalAchievementActionsProvider)
        .claim(achievementId);
    if (!mounted || !ok) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _justClaimed = true);
    _claimTimer?.cancel();
    _claimTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _justClaimed = false);
    });
    showJournalFeedback(
      context,
      message: l10n.journalPassportClaimSuccess(title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PassportWallItem> items = buildPassportWallItems(
      ref.watch(journalAchievementEvaluationsProvider),
    );
    if (items.isEmpty) return const SizedBox.shrink();
    int initialIndex = items.indexWhere(
      (PassportWallItem item) => item.definition.id == widget.achievementId,
    );
    if (initialIndex < 0) initialIndex = 0;
    if (_pageController == null) {
      _currentIndex = initialIndex;
      _pageController = PageController(
        initialPage: initialIndex,
        viewportFraction: _viewportFraction,
      );
    }
    final int safeIndex = _currentIndex.clamp(0, items.length - 1);
    final PassportWallItem current = items[safeIndex];
    final int claimedCount = items
        .where((PassportWallItem item) => item.isClaimed)
        .length;

    return DefaultTextStyle.merge(
      style: TextStyle(
        fontFamily: PassportFonts.sans,
        fontFamilyFallback: AppFonts.sansCjkFallback,
      ),
      child: ColoredBox(
        key: const ValueKey<String>('journal-passport-detail-canvas'),
        color: PassportPalette.canvas,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
              child: Column(
                children: <Widget>[
                  _DetailHeader(
                    l10n: l10n,
                    current: current,
                    claimedCount: claimedCount,
                    total: items.length,
                    onBack: _close,
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final double carouselHeight =
                                (constraints.maxHeight * 0.47).clamp(
                                  200.0,
                                  420.0,
                                );
                            final double pageWidth =
                                constraints.maxWidth * _viewportFraction;
                            final double stickerSize = math.min(
                              math.min(pageWidth * 0.90, carouselHeight * 0.86),
                              236.0,
                            );
                            return Column(
                              children: <Widget>[
                                SizedBox(
                                  height: carouselHeight,
                                  child: _StickerCarousel(
                                    l10n: l10n,
                                    items: items,
                                    controller: _pageController!,
                                    currentIndex: safeIndex,
                                    stickerSize: stickerSize,
                                    viewportFraction: _viewportFraction,
                                    justClaimedId: _justClaimed
                                        ? current.definition.id
                                        : null,
                                    onPageChanged: (int index) =>
                                        setState(() => _currentIndex = index),
                                    onSelect: _selectPage,
                                  ),
                                ),
                                Expanded(
                                  child: LayoutBuilder(
                                    builder:
                                        (
                                          BuildContext context,
                                          BoxConstraints infoConstraints,
                                        ) {
                                          return SingleChildScrollView(
                                            padding: const EdgeInsets.fromLTRB(
                                              24,
                                              4,
                                              24,
                                              24,
                                            ),
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                minHeight: math.max(
                                                  0,
                                                  infoConstraints.maxHeight -
                                                      28,
                                                ),
                                              ),
                                              child: Center(
                                                child: _DetailInfo(
                                                  l10n: l10n,
                                                  item: current,
                                                  onClaim: current.isClaimable
                                                      ? () => _claim(
                                                          current.definition.id,
                                                          current.definition
                                                              .title(l10n),
                                                        )
                                                      : null,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                  ),
                                ),
                              ],
                            );
                          },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.l10n,
    required this.current,
    required this.claimedCount,
    required this.total,
    required this.onBack,
  });

  final AppLocalizations l10n;
  final PassportWallItem current;
  final int claimedCount;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const ValueKey<String>('passport-detail-back'),
            icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
            label: l10n.commonBack,
            hitSize: 48,
            onPressed: onBack,
          ),
          const SizedBox(width: 4),
          Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE6E2D9)),
            ),
            child: Image.asset(
              current.definition.stickerAssetPath,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Color(0xFFE7E5DF)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.journalSectionAchievements,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PassportFonts.literary,
                    fontFamilyFallback: AppFonts.serifCjkFallback,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    color: PassportPalette.ink,
                  ),
                ),
                Text(
                  '$claimedCount / $total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: PassportPalette.inkSecondary,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StickerCarousel extends StatelessWidget {
  const _StickerCarousel({
    required this.l10n,
    required this.items,
    required this.controller,
    required this.currentIndex,
    required this.stickerSize,
    required this.viewportFraction,
    required this.justClaimedId,
    required this.onPageChanged,
    required this.onSelect,
  });

  final AppLocalizations l10n;
  final List<PassportWallItem> items;
  final PageController controller;
  final int currentIndex;
  final double stickerSize;
  final double viewportFraction;
  final String? justClaimedId;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double pageWidth = constraints.maxWidth * viewportFraction;
        final bool reduceMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        return PageView.builder(
          controller: controller,
          itemCount: items.length,
          onPageChanged: onPageChanged,
          itemBuilder: (BuildContext context, int index) {
            final PassportWallItem item = items[index];
            final bool isCurrent = index == currentIndex;
            return AnimatedBuilder(
              animation: controller,
              builder: (BuildContext context, Widget? child) {
                double page = currentIndex.toDouble();
                if (controller.hasClients &&
                    controller.position.hasContentDimensions) {
                  page = controller.page ?? page;
                }
                final double delta = (index - page).clamp(-1.0, 1.0).toDouble();
                final double scale = reduceMotion
                    ? 1.0
                    : 1.0 - 0.40 * delta.abs();
                final double tx = reduceMotion
                    ? 0.0
                    : -delta * pageWidth * 0.13;
                final double rotY = reduceMotion ? 0.0 : delta * 0.42;
                final Matrix4 matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..translateByDouble(tx, 0, 0, 1)
                  ..rotateY(rotY)
                  ..scaleByDouble(scale, scale, 1, 1);
                return Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: child,
                );
              },
              child: Center(
                child: HoloStickerCard(
                  key: ValueKey<String>(
                    'passport-detail-sticker-${item.definition.id}',
                  ),
                  assetPath: item.definition.stickerAssetPath,
                  claimed: item.isClaimed,
                  claimable: item.isClaimable,
                  size: stickerSize,
                  interactive: true,
                  tiltWhenLocked: true,
                  maxTilt: 18,
                  showSparkles: item.isClaimable,
                  tiltDeg: isCurrent ? 0 : (index.isEven ? -4.0 : 4.0),
                  justClaimed: justClaimedId == item.definition.id,
                  semanticLabel: item.definition.title(l10n),
                  onTap: isCurrent ? null : () => onSelect(index),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DetailInfo extends StatelessWidget {
  const _DetailInfo({
    required this.l10n,
    required this.item,
    required this.onClaim,
  });

  final AppLocalizations l10n;
  final PassportWallItem item;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    final JournalAchievementDefinition definition = item.definition;
    final JournalAchievementEvaluation evaluation = item.evaluation;
    final String unit = journalPassportUnitLabel(l10n, definition.unit);
    final bool locked = item.isLocked;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '${definition.code} · ${journalAchievementDomainLabel(l10n, definition.domain)}'
              ' · ${journalPassportRhythmLabel(l10n, definition.rhythm)}',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: PassportFonts.sans,
                fontFamilyFallback: AppFonts.sansCjkFallback,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: const Color(0xFF7D796F),
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              definition.title(l10n),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: PassportFonts.literary,
                fontFamilyFallback: AppFonts.serifCjkFallback,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                height: 1.15,
                color: PassportPalette.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              definition.description(l10n),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: PassportFonts.sans,
                fontFamilyFallback: AppFonts.sansCjkFallback,
                fontSize: 13.5,
                height: 1.5,
                color: PassportPalette.inkSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.journalPassportDetailProgress(
                journalPassportNumber(evaluation.current),
                evaluation.target,
                unit,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: PassportFonts.sans,
                fontFamilyFallback: AppFonts.sansCjkFallback,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6C6A62),
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            if (evaluation.claimed && evaluation.claimedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  l10n.journalPassportClaimedOn(
                    journalPassportDate(evaluation.claimedAt!),
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 11,
                    color: const Color(0xFF807C71),
                  ),
                ),
              ),
            if (locked) ...<Widget>[
              const SizedBox(height: 8),
              SizedBox(
                width: 220,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      children: <Widget>[
                        const Positioned.fill(
                          child: ColoredBox(color: Color(0xFFE8E2D4)),
                        ),
                        FractionallySizedBox(
                          widthFactor: evaluation.progress.clamp(0, 1),
                          child: const ColoredBox(color: Color(0xB3395A4F)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (onClaim != null) ...<Widget>[
              const SizedBox(height: 18),
              SizedBox(
                width: 280,
                child: PassportDetailButton(
                  label: l10n.journalPassportClaimReveal,
                  icon: const KubaiLineIcon(KubaiLineIcons.stamp),
                  primary: true,
                  onPressed: onClaim,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PassportDetailButton extends StatelessWidget {
  const PassportDetailButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.busy = false,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !busy;
    final Color foreground = primary
        ? const Color(0xFFFFFFFF)
        : PassportPalette.deepGreen;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: primary ? PassportPalette.accent : const Color(0xFFFFFFFF),
            border: Border.all(
              color: primary ? PassportPalette.accent : const Color(0xFFDDD6C6),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AppIcon(icon, size: 15, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
