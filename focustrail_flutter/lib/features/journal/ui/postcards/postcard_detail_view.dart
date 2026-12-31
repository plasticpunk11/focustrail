import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import '../../controller/diary_providers.dart';
import '../diary/diary_l10n.dart';
import 'postcard_paper.dart';

/// 明信片详情：正面 / 背面 3:2 翻面（减弱动效下不做 3D 旋转，直接切面）。
///
/// 只做显示（执行计划 D5）：不提供导出 / 保存 / 分享。
class PostcardDetailView extends ConsumerStatefulWidget {
  const PostcardDetailView({super.key, required this.postcardId, this.onClose});

  final String postcardId;

  /// 关闭回调；为空时 `overlayControllerProvider.notifier.closeTop()`。
  final VoidCallback? onClose;

  @override
  ConsumerState<PostcardDetailView> createState() => _PostcardDetailViewState();
}

class _PostcardDetailViewState extends ConsumerState<PostcardDetailView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip;
  late String _currentId;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _currentId = widget.postcardId;
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didUpdateWidget(covariant PostcardDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postcardId != widget.postcardId) {
      _currentId = widget.postcardId;
      _flipped = false;
      _flip.value = 0;
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _navigate(int delta) {
    final List<DiaryPostcard> cards = ref.read(diaryBookProvider).postcards;
    if (cards.length < 2) return;
    final int index = cards.indexWhere((DiaryPostcard p) => p.id == _currentId);
    if (index < 0) return;
    final int next = (index + delta + cards.length) % cards.length;
    if (next == index) return;
    setState(() {
      _currentId = cards[next].id;
      _flipped = false;
    });
    _flip.value = 0;
  }

  void _toggle() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    setState(() => _flipped = !_flipped);
    if (reduceMotion) {
      _flip.value = _flipped ? 1 : 0;
      return;
    }
    if (_flipped) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  void _close() {
    final VoidCallback? onClose = widget.onClose;
    if (onClose != null) {
      onClose();
      return;
    }
    ref.read(overlayControllerProvider.notifier).closeTop();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);
    final DiaryPostcard? postcard =
        book.postcardById(_currentId) ?? book.postcardById(widget.postcardId);
    final int cardCount = book.postcards.length;

    if (postcard == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _PostcardHead(onBack: _close, tokens: tokens, l10n: l10n),
              Expanded(
                child: loading
                    ? const Center(child: AppSpinner(size: 24))
                    : error != null
                    ? AppPage(
                        errorMessage: l10n.journalLoadFailed,
                        onRetry: () => ref.invalidate(sessionsProvider),
                        child: const SizedBox.shrink(),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return ColoredBox(
      key: const ValueKey<String>('postcard-detail'),
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Column(
              children: <Widget>[
                _PostcardHead(onBack: _close, tokens: tokens, l10n: l10n),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    child: Column(
                      children: <Widget>[
                        _PostcardStage(
                          postcard: postcard,
                          flipped: _flipped,
                          flip: _flip,
                          onTap: _toggle,
                          onPrevious: cardCount > 1
                              ? () => _navigate(-1)
                              : null,
                          onNext: cardCount > 1 ? () => _navigate(1) : null,
                          tokens: tokens,
                          l10n: l10n,
                        ),
                        const SizedBox(height: 18),
                        Semantics(
                          button: true,
                          label: _flipped
                              ? l10n.journalPostcardFlipToFront
                              : l10n.journalPostcardFlipToBack,
                          excludeSemantics: true,
                          child: AppPressable(
                            key: const ValueKey<String>('postcard-flip-button'),
                            onTap: _toggle,
                            pressedScale: 0.98,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 330,
                                minHeight: 44,
                              ),
                              child: Container(
                                width: double.infinity,
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.ctaBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _flipped
                                      ? l10n.journalPostcardFlipToFront
                                      : l10n.journalPostcardFlipToBack,
                                  style: AppTextStyles.sans(
                                    size: 12.5,
                                    weight: FontWeight.w600,
                                    height: 1.4,
                                    color: tokens.ctaInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _PostcardHead extends StatelessWidget {
  const _PostcardHead({
    required this.onBack,
    required this.tokens,
    required this.l10n,
  });

  final VoidCallback onBack;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: <Widget>[
            AppIconButton(
              key: const ValueKey<String>('postcard-back'),
              icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
              label: l10n.commonBack,
              size: 20,
              onPressed: onBack,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.journalPostcardDetailTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 16,
                  weight: FontWeight.w600,
                  letterSpacing: -0.16,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 44),
          ],
        ),
      ),
    );
  }
}

class _PostcardStage extends StatelessWidget {
  const _PostcardStage({
    required this.postcard,
    required this.flipped,
    required this.flip,
    required this.onTap,
    required this.onPrevious,
    required this.onNext,
    required this.tokens,
    required this.l10n,
  });

  final DiaryPostcard postcard;
  final bool flipped;
  final AnimationController flip;
  final VoidCallback onTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 330),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          _PostcardFlip(
            postcard: postcard,
            flipped: flipped,
            flip: flip,
            onTap: onTap,
            tokens: tokens,
            l10n: l10n,
          ),
          if (!flipped && onPrevious != null)
            Positioned(
              left: -20,
              top: 0,
              bottom: 0,
              child: Center(
                child: _PostcardNavButton(
                  key: const ValueKey<String>('postcard-prev'),
                  icon: const KubaiLineIcon(
                    KubaiLineIcons.chevronLeft,
                    size: 18,
                    color: PostcardPalette.arrowInk,
                    strokeWidth: 2,
                  ),
                  label: l10n.journalPostcardPrevious,
                  onTap: onPrevious!,
                ),
              ),
            ),
          if (!flipped && onNext != null)
            Positioned(
              right: -20,
              top: 0,
              bottom: 0,
              child: Center(
                child: _PostcardNavButton(
                  key: const ValueKey<String>('postcard-next'),
                  icon: const KubaiLineIcon(
                    KubaiLineIcons.chevronRight,
                    size: 18,
                    color: PostcardPalette.arrowInk,
                    strokeWidth: 2,
                  ),
                  label: l10n.journalPostcardNext,
                  onTap: onNext!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PostcardNavButton extends StatelessWidget {
  const _PostcardNavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.94,
      semanticsLabel: label,
      excludeChildSemantics: true,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: PostcardPalette.arrowBg,
          shape: BoxShape.circle,
          border: Border.all(color: PostcardPalette.arrowBorder, width: 1),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x1A2A241E),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x0F2A241E),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: icon,
      ),
    );
  }
}

/// 3:2 卡片翻面：`rotateY` 0 → π，前后两面按 `backface` 显隐。
class _PostcardFlip extends StatelessWidget {
  const _PostcardFlip({
    required this.postcard,
    required this.flipped,
    required this.flip,
    required this.onTap,
    required this.tokens,
    required this.l10n,
  });

  final DiaryPostcard postcard;
  final bool flipped;
  final AnimationController flip;
  final VoidCallback onTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      label: l10n.journalPostcardFlipAria,
      excludeSemantics: true,
      child: AppPressable(
        key: const ValueKey<String>('postcard-flip'),
        onTap: onTap,
        pressedScale: 0.99,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: reduceMotion
                ? (flipped
                      ? _BackFace(
                          postcard: postcard,
                          tokens: tokens,
                          l10n: l10n,
                        )
                      : _FrontFace(postcard: postcard, l10n: l10n))
                : AnimatedBuilder(
                    animation: flip,
                    builder: (BuildContext context, Widget? child) {
                      final double value = flip.value;
                      final double angle = value * math.pi;
                      final bool showBack = value >= 0.5;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        child: showBack
                            ? Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..rotateY(math.pi),
                                child: _BackFace(
                                  postcard: postcard,
                                  tokens: tokens,
                                  l10n: l10n,
                                ),
                              )
                            : _FrontFace(postcard: postcard, l10n: l10n),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({required this.postcard, required this.l10n});

  final DiaryPostcard postcard;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return PostcardCardFace(
      key: ValueKey<String>('postcard-face-${postcard.id}'),
      postcard: postcard,
      l10n: l10n,
    );
  }
}

class _BackFace extends StatelessWidget {
  const _BackFace({
    required this.postcard,
    required this.tokens,
    required this.l10n,
  });

  final DiaryPostcard postcard;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final Color paper = diaryPaperColor(tokens);
    final Color hairlineSoft = diaryHairlineSoft(tokens);
    final String stampKind = postcard.type == DiaryPostcardType.trip
        ? l10n.journalPostcardStampTrip
        : l10n.journalPostcardStampPassBy;
    final String md =
        '${_pad2(postcard.date.month)}.${_pad2(postcard.date.day)}';
    final String year = '${postcard.date.year}';
    final List<String> facts = <String>[
      diaryDurationLabel(l10n, postcard.durationMinutes),
      diaryDistanceLabel(l10n, postcard.distanceM),
    ];
    final String? region = postcard.region.trim().isEmpty
        ? null
        : postcard.region;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hairlineSoft, width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x29111112),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Postmark(tokens: tokens, l10n: l10n, md: md, year: year),
                  const Spacer(),
                  _StampBox(
                    tokens: tokens,
                    paper: paper,
                    kind: stampKind,
                    region: region ?? '',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      flex: 62,
                      child: Container(
                        padding: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: hairlineSoft, width: 1),
                          ),
                        ),
                        child: Text(
                          postcard.message,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 12.5,
                            height: 1.7,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 38,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.journalPostcardToLabel,
                            style: AppTextStyles.sans(
                              size: 11.5,
                              color: tokens.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            l10n.journalPostcardToSelf,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                          if (region != null) ...<Widget>[
                            const SizedBox(height: 3),
                            Text(
                              region,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sans(
                                size: 11.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: hairlineSoft, width: 1),
                  ),
                ),
                child: Text(
                  facts.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 11.5,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _pad2(int value) => value.toString().padLeft(2, '0');
}

/// 邮戳：64 圆、1.5 虚线边框、warning 色、三行（旅记 / MM.dd / yyyy）。
class _Postmark extends StatelessWidget {
  const _Postmark({
    required this.tokens,
    required this.l10n,
    required this.md,
    required this.year,
  });

  final DesignTokens tokens;
  final AppLocalizations l10n;
  final String md;
  final String year;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: tokens.warning.withValues(alpha: 0.85),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.tabJournal,
            style: AppTextStyles.sans(
              size: 11.5,
              weight: FontWeight.w700,
              height: 1.2,
              letterSpacing: 0.23,
              color: tokens.warning,
            ),
          ),
          Text(
            md,
            style: AppTextStyles.sans(
              size: 11.5,
              weight: FontWeight.w700,
              height: 1.2,
              letterSpacing: 0.23,
              color: tokens.warning,
            ),
          ),
          Text(
            year,
            style: AppTextStyles.sans(
              size: 11.5,
              weight: FontWeight.w700,
              height: 1.2,
              letterSpacing: 0.23,
              color: tokens.warning,
            ),
          ),
        ],
      ),
    );
  }
}

/// 邮票框：60×72、warning 1px 边、radius 4、两行（类型 / 地区）。
class _StampBox extends StatelessWidget {
  const _StampBox({
    required this.tokens,
    required this.paper,
    required this.kind,
    required this.region,
  });

  final DesignTokens tokens;
  final Color paper;
  final String kind;
  final String region;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 72,
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: tokens.warning, width: 1),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            kind,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 11.5,
              weight: FontWeight.w700,
              height: 1.3,
              color: tokens.warning,
            ),
          ),
          if (region.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              region,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                height: 1.3,
                color: tokens.warning,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
