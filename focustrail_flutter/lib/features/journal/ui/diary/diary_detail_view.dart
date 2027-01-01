import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../core/widgets/view_swap.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import '../../controller/diary_providers.dart';
import 'diary_entry_parts.dart';
import 'diary_l10n.dart';
import 'diary_photo_gallery.dart';
import 'diary_round_button.dart';

/// 日记内页：只读详情（日志行 / 衬线标题 / 专注行 / 照片印画廊 / 正文）。
///
/// 由 `DiaryDetailOverlay(diaryId: …)` 驱动。翻页（上一篇 / 下一篇）默认经
/// `overlayControllerProvider.open(DiaryDetailOverlay(...))` 原位替换载荷；
/// 也可通过 [onOpenDiary]、[onClose] 注入回调（独立测试 / 复用场景）。
/// 全屏图片预览是详情内部的 Stack 层，不改动 OverlayController 栈。
class DiaryDetailView extends ConsumerStatefulWidget {
  const DiaryDetailView({
    super.key,
    required this.diaryId,
    this.onOpenDiary,
    this.onClose,
  });

  final String diaryId;

  /// 翻页目标回访；为空时经覆盖层控制器原位替换。
  final ValueChanged<String>? onOpenDiary;

  /// 关闭回调；为空时 `overlayControllerProvider.notifier.closeTop()`。
  final VoidCallback? onClose;

  @override
  ConsumerState<DiaryDetailView> createState() => _DiaryDetailViewState();
}

class _DiaryDetailViewState extends ConsumerState<DiaryDetailView> {
  final ScrollController _scroll = ScrollController();
  int _direction = 0;
  int? _previewIndex;

  @override
  void didUpdateWidget(covariant DiaryDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.diaryId != widget.diaryId) {
      _previewIndex = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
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

  void _open(String diaryId, int direction) {
    if (diaryId == widget.diaryId) return;
    _direction = direction;
    final ValueChanged<String>? onOpenDiary = widget.onOpenDiary;
    if (onOpenDiary != null) {
      onOpenDiary(diaryId);
      return;
    }
    ref
        .read(overlayControllerProvider.notifier)
        .open(DiaryDetailOverlay(diaryId: diaryId));
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);
    final DiaryEntry? entry = book.entryById(widget.diaryId);

    if (entry == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              _DiaryTopBar(
                title: l10n.journalDiaryTitle,
                countLabel: null,
                onBack: _close,
              ),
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

    final List<DiaryEntry> sorted = book.entries;
    final int idx = sorted.indexWhere((DiaryEntry e) => e.id == entry.id);
    // 列表按 endedAt 倒序：idx+1 是更旧（上一篇），idx-1 是更新（下一篇）。
    final DiaryEntry? older = idx >= 0 && idx + 1 < sorted.length
        ? sorted[idx + 1]
        : null;
    final DiaryEntry? newer = idx > 0 ? sorted[idx - 1] : null;
    final int pageNo = idx >= 0 ? idx + 1 : 1;
    final int total = sorted.length;
    final List<String> urls = entry.imageUrls;
    final int? previewIndex = _previewIndex;

    return ColoredBox(
      key: const ValueKey<String>('diary-detail'),
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: SafeArea(
              bottom: true,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                  child: Column(
                    children: <Widget>[
                      _DiaryTopBar(
                        title: l10n.journalDiaryTitle,
                        countLabel: '$pageNo / $total',
                        onBack: _close,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scroll,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                          child: DirectionalViewSwap(
                            direction: _direction,
                            duration: const Duration(milliseconds: 180),
                            reverseDuration: const Duration(milliseconds: 180),
                            child: _DiaryDetailBody(
                              key: ValueKey<String>('diary-page-${entry.id}'),
                              entry: entry,
                              onOpenPreview: (int index) =>
                                  setState(() => _previewIndex = index),
                            ),
                          ),
                        ),
                      ),
                      _PageBar(
                        pageNo: pageNo,
                        total: total,
                        onPrev: older == null
                            ? null
                            : () => _open(older.id, -1),
                        onNext: newer == null ? null : () => _open(newer.id, 1),
                        tokens: tokens,
                        l10n: l10n,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (previewIndex != null && urls.isNotEmpty)
            Positioned.fill(
              child: _PhotoPreviewLayer(
                key: ValueKey<String>('diary-preview-${entry.id}'),
                urls: urls,
                initialIndex: previewIndex.clamp(0, urls.length - 1),
                onClose: () => setState(() => _previewIndex = null),
              ),
            ),
        ],
      ),
    );
  }
}

class _DiaryTopBar extends StatelessWidget {
  const _DiaryTopBar({
    required this.title,
    required this.countLabel,
    required this.onBack,
  });

  final String title;
  final String? countLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: <Widget>[
            DiaryRoundButton(
              key: const ValueKey<String>('diary-topbar-back'),
              icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
              label: l10n.commonBack,
              onPressed: onBack,
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.editorial(
                    size: 17,
                    weight: FontWeight.w600,
                    height: 1.3,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: countLabel == null
                  ? null
                  : Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          countLabel!,
                          maxLines: 1,
                          style: AppTextStyles.mono(
                            size: 10.5,
                            weight: FontWeight.w500,
                            height: 1.2,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({
    required this.pageNo,
    required this.total,
    required this.onPrev,
    required this.onNext,
    required this.tokens,
    required this.l10n,
  });

  final int pageNo;
  final int total;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('diary-page-bar'),
      height: 54,
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        border: Border(
          top: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
        ),
      ),
      child: Row(
        children: <Widget>[
          Text(
            l10n.journalDiaryTitle,
            maxLines: 1,
            style: AppTextStyles.sans(
              size: 12.5,
              weight: FontWeight.w600,
              height: 1.4,
              color: tokens.inkSecondary,
            ),
          ),
          const Spacer(),
          _PagerButton(
            key: const ValueKey<String>('diary-pager-prev'),
            icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
            label: l10n.journalDiaryPrevAria,
            onPressed: onPrev,
            tokens: tokens,
          ),
          SizedBox(
            width: 120,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                l10n.journalDiaryPageOfTotal(pageNo, total),
                maxLines: 1,
                style: AppTextStyles.mono(
                  size: 10.5,
                  weight: FontWeight.w500,
                  height: 1.4,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          ),
          _PagerButton(
            key: const ValueKey<String>('diary-pager-next'),
            icon: const KubaiLineIcon(KubaiLineIcons.chevronRight),
            label: l10n.journalDiaryNextAria,
            onPressed: onNext,
            tokens: tokens,
          ),
        ],
      ),
    );
  }
}

class _PagerButton extends StatelessWidget {
  const _PagerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.tokens,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.3,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: AppPressable(
          enabled: enabled,
          onTap: onPressed,
          pressedScale: 0.94,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Align(
              alignment: Alignment.center,
              child: AppIcon(icon, size: 18, color: tokens.inkSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiaryDetailBody extends StatelessWidget {
  const _DiaryDetailBody({
    super.key,
    required this.entry,
    required this.onOpenPreview,
  });

  final DiaryEntry entry;
  final ValueChanged<int> onOpenPreview;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> urls = entry.imageUrls;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DiaryLogHead(entry: entry),
        const SizedBox(height: 8),
        Text(
          entry.title,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            height: 1.38,
            letterSpacing: 0.12,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        DiaryFocusRow(entry: entry, large: true),
        const SizedBox(height: 10),
        _FactsRow(entry: entry, tokens: tokens, l10n: l10n),
        if (urls.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 16),
            child: DiaryPhotoGallery(
              images: urls,
              onOpenPreview: onOpenPreview,
            ),
          )
        else
          const SizedBox(height: 14),
        ..._bodyBlocks(l10n, tokens),
        if (entry.kind == DiaryKind.hike && entry.encounters.isNotEmpty)
          _EncounterExtra(encounters: entry.encounters, tokens: tokens),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
            ),
          ),
          child: Text(
            l10n.journalDiarySourceNote,
            style: AppTextStyles.sans(
              size: 11.5,
              height: 1.7,
              color: tokens.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _bodyBlocks(AppLocalizations l10n, DesignTokens tokens) {
    final TextStyle lineStyle = AppTextStyles.sans(
      size: 14.5,
      height: 1.84,
      color: tokens.inkPrimary,
    );
    final TextStyle labelStyle = AppTextStyles.mono(
      size: 10,
      weight: FontWeight.w600,
      height: 1.4,
      color: tokens.warning,
    );
    final TextStyle subLabelStyle = AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      height: 1.4,
      color: tokens.inkSecondary,
    );

    if (entry.isFactOnly) {
      return <Widget>[
        Text(
          l10n.journalDiaryShortTripNote,
          style: AppTextStyles.sans(
            size: 14.5,
            height: 1.84,
            color: tokens.inkSecondary,
          ),
        ),
      ];
    }

    if (entry.kind == DiaryKind.roam) {
      final List<Widget> blocks = <Widget>[];
      final String? opening = entry.opening;
      if (opening != null && opening.trim().isNotEmpty) {
        blocks.add(Text(opening, style: lineStyle));
      }
      for (final DiaryEncounter encounter in entry.encounters) {
        if (blocks.isNotEmpty) blocks.add(const SizedBox(height: 12));
        blocks.add(
          _EntryLabel(
            primary: l10n.journalDiaryPassBy,
            secondary: encounter.name,
            primaryStyle: labelStyle,
            secondaryStyle: subLabelStyle,
          ),
        );
        if (encounter.line.trim().isNotEmpty) {
          blocks.add(const SizedBox(height: 5));
          blocks.add(Text(encounter.line, style: lineStyle));
        }
      }
      final String? closing = entry.closing;
      if (closing != null && closing.trim().isNotEmpty) {
        if (blocks.isNotEmpty) blocks.add(const SizedBox(height: 12));
        blocks.add(Text(closing, style: lineStyle));
      }
      return blocks;
    }

    final List<Widget> blocks = <Widget>[];
    for (int i = 0; i < entry.moments.length; i += 1) {
      final DiaryMoment moment = entry.moments[i];
      if (blocks.isNotEmpty) blocks.add(const SizedBox(height: 12));
      blocks.add(
        _EntryLabel(
          primary: moment.timeLabel,
          secondary: moment.placeLabel,
          primaryStyle: labelStyle,
          secondaryStyle: subLabelStyle,
        ),
      );
      if (moment.content.trim().isNotEmpty) {
        blocks.add(const SizedBox(height: 5));
        blocks.add(Text(moment.content, style: lineStyle));
      }
    }
    return blocks;
  }
}

class _FactsRow extends StatelessWidget {
  const _FactsRow({
    required this.entry,
    required this.tokens,
    required this.l10n,
  });

  final DiaryEntry entry;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String location = diaryLocationLabel(entry);
    final String distance = diaryDistanceLabel(l10n, entry.distanceM);
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (location.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppIcon(
                const KubaiLineIcon(KubaiLineIcons.mapPin),
                size: 12,
                color: tokens.inkSecondary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  location,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.5,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        Text(
          distance,
          maxLines: 1,
          style: AppTextStyles.mono(
            size: 10.5,
            weight: FontWeight.w500,
            height: 1.5,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _EntryLabel extends StatelessWidget {
  const _EntryLabel({
    required this.primary,
    required this.secondary,
    required this.primaryStyle,
    required this.secondaryStyle,
  });

  final String primary;
  final String secondary;
  final TextStyle primaryStyle;
  final TextStyle secondaryStyle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(primary, style: primaryStyle),
        if (secondary.trim().isNotEmpty) Text(secondary, style: secondaryStyle),
      ],
    );
  }
}

class _EncounterExtra extends StatelessWidget {
  const _EncounterExtra({required this.encounters, required this.tokens});

  final List<DiaryEncounter> encounters;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.55),
        border: Border(
          top: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          bottom: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          right: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          left: BorderSide(color: tokens.warning, width: 2),
        ),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              l10n.journalDiaryEncounterHeading,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
          ),
          for (final DiaryEncounter encounter in encounters)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 2),
              child: Wrap(
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    encounter.name,
                    style: AppTextStyles.sans(
                      size: 13,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  if (encounter.line.trim().isNotEmpty)
                    Text(
                      encounter.line,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkSecondary,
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

/// 全屏图片预览层（详情内部 Stack 层）：深色底、关闭、页码、缩放、左右切换。
class _PhotoPreviewLayer extends StatefulWidget {
  const _PhotoPreviewLayer({
    super.key,
    required this.urls,
    required this.initialIndex,
    required this.onClose,
  });

  final List<String> urls;
  final int initialIndex;
  final VoidCallback onClose;

  @override
  State<_PhotoPreviewLayer> createState() => _PhotoPreviewLayerState();
}

class _PhotoPreviewLayerState extends State<_PhotoPreviewLayer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.urls.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final int next = (_index + delta).clamp(0, widget.urls.length - 1);
    if (next == _index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(next);
      return;
    }
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    const DesignTokens dark = DesignTokens.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int total = widget.urls.length;
    final int index = _index.clamp(0, total - 1);
    return ColoredBox(
      key: const ValueKey<String>('diary-photo-preview'),
      color: dark.bgCanvas,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 50,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    DiaryRoundButton(
                      key: const ValueKey<String>('diary-photo-preview-close'),
                      icon: const KubaiLineIcon(KubaiLineIcons.x),
                      label: l10n.journalDiaryPhotoPreviewClose,
                      onPressed: widget.onClose,
                      size: 36,
                      iconSize: 17,
                      backgroundColor: dark.inkPrimary.withValues(alpha: 0.13),
                      borderColor: const Color(0x00000000),
                      foregroundColor: dark.inkPrimary,
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '${index + 1} / $total',
                          maxLines: 1,
                          style: AppTextStyles.mono(
                            size: 11,
                            weight: FontWeight.w600,
                            height: 1.2,
                            color: dark.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: PageView.builder(
                      key: const ValueKey<String>('diary-photo-preview-pages'),
                      controller: _controller,
                      itemCount: total,
                      onPageChanged: (int value) =>
                          setState(() => _index = value),
                      itemBuilder: (BuildContext context, int i) {
                        return InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child: AspectRatio(
                                aspectRatio: 4 / 3,
                                child: _PreviewFrame(
                                  assetPath: widget.urls[i],
                                  dark: dark,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: DiaryRoundButton(
                        key: const ValueKey<String>('diary-photo-preview-prev'),
                        icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
                        label: l10n.journalDiaryPrevAria,
                        onPressed: index > 0 ? () => _go(-1) : null,
                        size: 36,
                        iconSize: 17,
                        backgroundColor: dark.inkPrimary.withValues(
                          alpha: 0.22,
                        ),
                        borderColor: const Color(0x00000000),
                        foregroundColor: dark.inkPrimary,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: DiaryRoundButton(
                        key: const ValueKey<String>('diary-photo-preview-next'),
                        icon: const KubaiLineIcon(KubaiLineIcons.chevronRight),
                        label: l10n.journalDiaryNextAria,
                        onPressed: index < total - 1 ? () => _go(1) : null,
                        size: 36,
                        iconSize: 17,
                        backgroundColor: dark.inkPrimary.withValues(
                          alpha: 0.22,
                        ),
                        borderColor: const Color(0x00000000),
                        foregroundColor: dark.inkPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (total > 1) ...<Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (int i = 0; i < total; i += 1)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == index
                                  ? dark.inkPrimary
                                  : dark.inkPrimary.withValues(alpha: 0.28),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    l10n.journalDiaryPhotoPreviewHint,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.sans(
                      size: 11,
                      height: 1.5,
                      color: dark.inkPrimary.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewFrame extends StatelessWidget {
  const _PreviewFrame({required this.assetPath, required this.dark});

  final String assetPath;
  final DesignTokens dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: DesignTokens.light.ctaInk,
        borderRadius: BorderRadius.circular(7),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x8C000000),
            blurRadius: 50,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ColoredBox(
          color: dark.bgElevated,
          child: SizedBox.expand(
            child: InvertedImage(
              assetPath: assetPath,
              cacheWidth: 1080,
              fallback: ColoredBox(color: dark.bgElevated),
            ),
          ),
        ),
      ),
    );
  }
}
