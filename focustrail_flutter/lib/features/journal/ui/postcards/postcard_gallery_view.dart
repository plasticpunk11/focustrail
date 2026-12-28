import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/dashed_rounded_box.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/diary_providers.dart';
import '../diary/diary_l10n.dart';

/// 明信片筛选：全部 / 行程 / 路过。
enum PostcardFilter { all, trip, encounter }

/// 明信片画廊：说明行 + 筛选胶囊（含张数）+ 两列网格 + 空态。
///
/// 只做显示（执行计划 D5）：不提供导出 / 保存 / 分享。
class PostcardGalleryView extends ConsumerStatefulWidget {
  const PostcardGalleryView({
    super.key,
    required this.onOpenPostcard,
    this.initialFilter = PostcardFilter.all,
  });

  final ValueChanged<DiaryPostcard> onOpenPostcard;
  final PostcardFilter initialFilter;

  @override
  ConsumerState<PostcardGalleryView> createState() =>
      _PostcardGalleryViewState();
}

class _PostcardGalleryViewState extends ConsumerState<PostcardGalleryView> {
  late PostcardFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);
    final List<DiaryPostcard> all = book.postcards;

    if (loading) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const SafeArea(
          bottom: false,
          child: Center(child: AppSpinner(size: 24)),
        ),
      );
    }
    if (error != null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: AppPage(
            errorMessage: l10n.journalLoadFailed,
            onRetry: () => ref.invalidate(sessionsProvider),
            child: const SizedBox.shrink(),
          ),
        ),
      );
    }

    final List<DiaryPostcard> visible = _filter == PostcardFilter.all
        ? all
        : all
              .where(
                (DiaryPostcard p) =>
                    p.type ==
                    (_filter == PostcardFilter.trip
                        ? DiaryPostcardType.trip
                        : DiaryPostcardType.encounter),
              )
              .toList(growable: false);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          key: const PageStorageKey<String>('journal-postcards-gallery'),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 118),
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            Text(
              l10n.journalPostcardIntro,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.65,
                color: tokens.inkSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _FilterChip(
                  key: const ValueKey<String>('postcard-filter-all'),
                  label: l10n.journalPostcardFilterAll(all.length),
                  selected: _filter == PostcardFilter.all,
                  onTap: () => setState(() => _filter = PostcardFilter.all),
                  tokens: tokens,
                ),
                _FilterChip(
                  key: const ValueKey<String>('postcard-filter-trip'),
                  label: l10n.journalPostcardFilterTrip(book.tripPostcardCount),
                  selected: _filter == PostcardFilter.trip,
                  onTap: () => setState(() => _filter = PostcardFilter.trip),
                  tokens: tokens,
                ),
                _FilterChip(
                  key: const ValueKey<String>('postcard-filter-encounter'),
                  label: l10n.journalPostcardFilterEncounter(
                    book.encounterPostcardCount,
                  ),
                  selected: _filter == PostcardFilter.encounter,
                  onTap: () =>
                      setState(() => _filter = PostcardFilter.encounter),
                  tokens: tokens,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              DashedRoundedBox(
                radius: 14,
                color: tokens.hairline,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Text(
                  l10n.journalPostcardEmpty,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.7,
                    color: tokens.inkSecondary,
                  ),
                ),
              )
            else
              _PostcardGrid(
                cards: visible,
                onTap: widget.onOpenPostcard,
                tokens: tokens,
                l10n: l10n,
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.97,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? tokens.ctaBg : tokens.bgSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.ctaBg : diaryHairlineSoft(tokens),
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              height: 1.4,
              color: selected ? tokens.ctaInk : tokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 两列网格：按 2 的倍数拆行，保证 320dp 下也不溢出（不用 GridView 的懒加载，
/// 明信片数量有限且外层已是 ListView）。
class _PostcardGrid extends StatelessWidget {
  const _PostcardGrid({
    required this.cards,
    required this.onTap,
    required this.tokens,
    required this.l10n,
  });

  final List<DiaryPostcard> cards;
  final ValueChanged<DiaryPostcard> onTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < cards.length; i += 2) {
      final DiaryPostcard left = cards[i];
      final DiaryPostcard? right = i + 1 < cards.length ? cards[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _PostcardCard(
                  postcard: left,
                  onTap: () => onTap(left),
                  tokens: tokens,
                  l10n: l10n,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _PostcardCard(
                        postcard: right,
                        onTap: () => onTap(right),
                        tokens: tokens,
                        l10n: l10n,
                      ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _PostcardCard extends StatelessWidget {
  const _PostcardCard({
    required this.postcard,
    required this.onTap,
    required this.tokens,
    required this.l10n,
  });

  final DiaryPostcard postcard;
  final VoidCallback onTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String kindLabel = postcard.type == DiaryPostcardType.trip
        ? l10n.journalPostcardStampTrip
        : l10n.journalPostcardStampPassBy;
    return Semantics(
      button: true,
      label: l10n.journalPostcardOpenAria(postcard.title),
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: diaryHairlineSoft(tokens), width: 1),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x080B0B0C),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        ColoredBox(
                          color: tokens.bgElevated,
                          child: postcard.image.isEmpty
                              ? const SizedBox.expand()
                              : InvertedImage(
                                  assetPath: postcard.image,
                                  cacheWidth: 480,
                                  fallback: ColoredBox(
                                    color: tokens.bgElevated,
                                  ),
                                ),
                        ),
                        Positioned(
                          left: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.bgCanvas.withValues(alpha: 0.86),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              kindLabel,
                              style: AppTextStyles.sans(
                                size: 11.5,
                                weight: FontWeight.w600,
                                height: 1.4,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 9, 3, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        postcard.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 13.5,
                          weight: FontWeight.w600,
                          height: 1.45,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${diaryMonthDayLabel(l10n, postcard.date)} · ${postcard.routeName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.4,
                          color: tokens.inkSecondary,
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
    );
  }
}
