import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/bottom_sheet.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../controller/explore_controller.dart';

/// 探索页筛选与图例抽屉（对齐 Web `Filter & Legend Bottom Sheet`）。
class ExploreFilterSheet extends ConsumerWidget {
  const ExploreFilterSheet({super.key});

  static Future<void> show(BuildContext context) => showAppBottomSheet<void>(
    context,
    builder: (BuildContext sheetContext) => const ExploreFilterSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final ExploreState state = ref.watch(exploreControllerProvider);
    final ExploreController controller = ref.read(
      exploreControllerProvider.notifier,
    );
    final List<Route> filtered = catalog == null
        ? const <Route>[]
        : filterRoutes(catalog.routes, state);

    return AppBottomSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '筛选与图例',
                style: AppTextStyles.editorial(
                  size: 18,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              AppButton(
                label: '重置',
                variant: AppButtonVariant.ghost,
                height: 36,
                onPressed: controller.resetFilters,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _FilterGroup(
            title: '地区',
            tokens: tokens,
            children: <Widget>[
              _OptionChip(
                label: '全部地区',
                selected: state.regionFilter == RegionFilter.all,
                tokens: tokens,
                onTap: () => controller.setRegionFilter(RegionFilter.all),
              ),
              _OptionChip(
                label: '中国境内',
                selected: state.regionFilter == RegionFilter.china,
                tokens: tokens,
                onTap: () => controller.setRegionFilter(RegionFilter.china),
              ),
              _OptionChip(
                label: '海外经典',
                selected: state.regionFilter == RegionFilter.intl,
                tokens: tokens,
                onTap: () => controller.setRegionFilter(RegionFilter.intl),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _FilterGroup(
            title: '难度等级',
            tokens: tokens,
            wrap: true,
            children: <Widget>[
              _OptionChip(
                label: '全部',
                selected: state.difficultyFilter == DifficultyFilter.all,
                tokens: tokens,
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.all),
              ),
              _OptionChip(
                label: '入门 1-2★',
                selected: state.difficultyFilter == DifficultyFilter.easy,
                tokens: tokens,
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.easy),
              ),
              _OptionChip(
                label: '进阶 3★',
                selected: state.difficultyFilter == DifficultyFilter.mid,
                tokens: tokens,
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.mid),
              ),
              _OptionChip(
                label: '挑战 4-5★',
                selected: state.difficultyFilter == DifficultyFilter.hard,
                tokens: tokens,
                onTap: () =>
                    controller.setDifficultyFilter(DifficultyFilter.hard),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _FilterGroup(
            title: '解锁方式',
            tokens: tokens,
            children: <Widget>[
              _OptionChip(
                label: '全部',
                selected: state.priceFilter == PriceFilter.all,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.all),
              ),
              _OptionChip(
                label: '免费路线',
                selected: state.priceFilter == PriceFilter.free,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.free),
              ),
              _OptionChip(
                label: '精品 / Pro',
                selected: state.priceFilter == PriceFilter.paid,
                tokens: tokens,
                onTap: () => controller.setPriceFilter(PriceFilter.paid),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const AppSeparator(),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _LegendItem(
                tokens: tokens,
                label: '已完成路线',
                child: Container(
                  width: 16,
                  height: 2,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 14),
              _LegendItem(
                tokens: tokens,
                label: '待探索轨迹',
                child: _DashedLegendLine(color: tokens.inkMuted),
              ),
              const Spacer(),
              Text(
                '▲ 起点 · ✓ 抵达',
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: '查看 ${filtered.length} 条路线',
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
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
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
