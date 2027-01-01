import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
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

    return AppSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.exploreFilterTitle,
                style: AppTextStyles.editorial(
                  size: 18,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              AppButton(
                label: l10n.commonReset,
                variant: AppButtonVariant.ghost,
                height: 36,
                onPressed: controller.resetFilters,
              ),
            ],
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 14),
          _FilterGroup(
            title: l10n.exploreDifficulty,
            tokens: tokens,
            wrap: true,
            children: <Widget>[
              _OptionChip(
                label: l10n.commonAll,
                selected: state.difficultyFilter == DifficultyFilter.all,
                tokens: tokens,
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.all),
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
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.mid),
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
            const SizedBox(height: 14),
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
          const SizedBox(height: 16),
          const AppSeparator(),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _LegendItem(
                tokens: tokens,
                label: l10n.exploreLegendCompleted,
                child: Container(
                  width: 16,
                  height: 2,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 14),
              _LegendItem(
                tokens: tokens,
                label: l10n.exploreLegendPending,
                child: _DashedLegendLine(color: tokens.textMuted),
              ),
              const Spacer(),
              Text(
                l10n.exploreLegendStartFinish,
                style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.exploreViewRoutesCount(filtered.length),
            variant: AppButtonVariant.primary,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.children,
    required this.tokens,
    this.wrap = false,
  });

  final String title;
  final List<Widget> children;
  final DesignTokens tokens;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 8),
        if (wrap)
          Wrap(spacing: 8, runSpacing: 8, children: children)
        else
          Row(
            children: <Widget>[
              for (int i = 0; i < children.length; i += 1) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                children[i],
              ],
            ],
          ),
      ],
    );
  }
}

/// 筛选选项 chip：公共层暂无对应标准控件（§5.5），由 Semantics + Focus +
/// GestureDetector 组合提供选中语义与键盘可达；样式仍来自 token。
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
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? tokens.ctaBg : const Color(0x00000000),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? const Color(0x00000000) : tokens.hairline,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.sans(
                size: 12,
                color: selected ? tokens.ctaInk : tokens.inkSecondary,
              ),
            ),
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
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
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
