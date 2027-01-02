import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/support/billing_policy.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/explore_controller.dart';

/// 探索页筛选与图例抽屉（对齐 Web `Filter & Legend Bottom Sheet`）。
class ExploreFilterSheet extends ConsumerWidget {
  const ExploreFilterSheet({super.key});

  static Future<void> show(BuildContext context) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) => const ExploreFilterSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final ExploreState state = ref.watch(exploreControllerProvider);
    final ExploreController controller = ref.read(
      exploreControllerProvider.notifier,
    );
    final RouteSearchIndex? searchIndex = ref
        .watch(routeSearchIndexProvider)
        .valueOrNull;
    final List<Route> filtered = catalog == null
        ? const <Route>[]
        : filterRoutes(catalog.routes, state, searchIndex: searchIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.exploreFilterTitle,
                  style: AppTextStyles.title(color: tokens.textPrimary),
                ),
              ),
            ),
            AppButton(
              label: l10n.commonReset,
              variant: AppButtonVariant.ghost,
              height: 44,
              onPressed: controller.resetFilters,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s3),
        _FilterGroup(
          title: l10n.exploreRegion,
          tokens: tokens,
          children: <Widget>[
            _OptionChip(
              label: l10n.exploreRegionAll,
              selected: state.regionFilter == RegionFilter.all,
              tokens: tokens,
              onTap: () => controller.setRegionFilter(RegionFilter.all),
            ),
            _OptionChip(
              label: l10n.exploreRegionChina,
              selected: state.regionFilter == RegionFilter.china,
              tokens: tokens,
              onTap: () => controller.setRegionFilter(RegionFilter.china),
            ),
            _OptionChip(
              label: l10n.exploreRegionIntl,
              selected: state.regionFilter == RegionFilter.intl,
              tokens: tokens,
              onTap: () => controller.setRegionFilter(RegionFilter.intl),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        _FilterGroup(
          title: l10n.exploreDifficulty,
          tokens: tokens,
          children: <Widget>[
            _OptionChip(
              label: l10n.commonAll,
              selected: state.difficultyFilter == DifficultyFilter.all,
              tokens: tokens,
              onTap: () => controller.setDifficultyFilter(DifficultyFilter.all),
            ),
            _OptionChip(
              label: l10n.exploreDifficultyEasy,
              selected: state.difficultyFilter == DifficultyFilter.easy,
              tokens: tokens,
              onTap: () =>
                  controller.setDifficultyFilter(DifficultyFilter.easy),
            ),
            _OptionChip(
              label: l10n.exploreDifficultyMid,
              selected: state.difficultyFilter == DifficultyFilter.mid,
              tokens: tokens,
              onTap: () => controller.setDifficultyFilter(DifficultyFilter.mid),
            ),
            _OptionChip(
              label: l10n.exploreDifficultyHard,
              selected: state.difficultyFilter == DifficultyFilter.hard,
              tokens: tokens,
              onTap: () =>
                  controller.setDifficultyFilter(DifficultyFilter.hard),
            ),
          ],
        ),
        // 明确免费策略下全部路线免费开放，不再展示解锁方式筛选（ADR-0011）。
        if (kIapEnabled) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          _FilterGroup(
            title: l10n.exploreAccess,
            tokens: tokens,
            children: <Widget>[
              _OptionChip(
                label: l10n.commonAll,
                selected: state.priceFilter == PriceFilter.all,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.all),
              ),
              _OptionChip(
                label: l10n.explorePriceFree,
                selected: state.priceFilter == PriceFilter.free,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.free),
              ),
              _OptionChip(
                label: l10n.explorePricePaid,
                selected: state.priceFilter == PriceFilter.paid,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.paid),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        const AppSeparator(),
        const SizedBox(height: AppSpacing.s4),
        Wrap(
          spacing: AppSpacing.s3,
          runSpacing: AppSpacing.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _LegendItem(
              tokens: tokens,
              label: l10n.exploreLegendCompleted,
              child: Container(
                width: 16,
                height: 2,
                color: tokens.actionPrimary,
              ),
            ),
            _LegendItem(
              tokens: tokens,
              label: l10n.exploreLegendPending,
              child: _DashedLegendLine(color: tokens.textMuted),
            ),
            Text(
              l10n.exploreLegendStartFinish,
              style: AppTextStyles.caption(color: tokens.textMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        AppButton(
          label: l10n.exploreViewRoutesCount(filtered.length),
          variant: AppButtonVariant.primary,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.children,
    required this.tokens,
  });

  final String title;
  final List<Widget> children;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.label(size: 13, color: tokens.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: children,
        ),
      ],
    );
  }
}

/// 筛选选项 chip：统一 44dp 热区、选中语义与键盘可达；样式来自语义 token。
class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticsLabel: label,
      semanticsSelected: selected,
      excludeChildSemantics: true,
      pressedScale: 0.98,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        decoration: BoxDecoration(
          color: selected ? tokens.actionPrimary : tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(
            color: selected ? tokens.actionPrimary : tokens.borderHairline,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.label(
            size: 13,
            color: selected ? tokens.actionPrimaryInk : tokens.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.tokens,
    required this.label,
    required this.child,
  });

  final DesignTokens tokens;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        child,
        const SizedBox(width: AppSpacing.s2),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.caption(color: tokens.textMuted),
          ),
        ),
      ],
    );
  }
}

class _DashedLegendLine extends StatelessWidget {
  const _DashedLegendLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < 3; i += 1) ...<Widget>[
          if (i > 0) const SizedBox(width: 2),
          Container(width: 4, height: 2, color: color),
        ],
      ],
    );
  }
}
