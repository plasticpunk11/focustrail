import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cabin/controller/base_overview_controller.dart';

/// 陈列面板可能在无 Localizations 的宿主里单独渲染，缺失时回落到简体中文。
AppLocalizations _panelL10n(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations) ??
    lookupAppLocalizations(const Locale('zh'));

/// 基地陈列面板的唯一内容入口。
enum BaseDestination {
  journal,
  photo,
  souvenir,
  encounter,
  achievement,
  wardrobe,
  cozyDiary,
  handbook,
}

/// B 版基地的上滑陈列面板：最近内容、收藏摘要和次要个性化操作。
class BaseCollectionPanel extends StatelessWidget {
  const BaseCollectionPanel({
    super.key,
    required this.overview,
    required this.expanded,
    required this.onToggle,
    required this.onOpenRecent,
    required this.onOpenDestination,
    required this.onOpenArchive,
    required this.onStartBuild,
    required this.onExplore,
    required this.onStartFocus,
    this.onRetry,
  });

  final BaseOverview overview;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<BaseRecentItem> onOpenRecent;
  final ValueChanged<BaseDestination> onOpenDestination;
  final VoidCallback onOpenArchive;
  final VoidCallback onStartBuild;
  final VoidCallback onExplore;
  final VoidCallback onStartFocus;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = _panelL10n(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border.all(color: tokens.hairline),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 30,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          _PanelHandle(expanded: expanded, onToggle: onToggle),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              child: CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: _SectionHeading(
                      eyebrow: 'RECENT FINDS',
                      title: l10n.cozyBaseRecentTitle,
                      actionLabel: l10n.commonAll,
                      onAction: onOpenArchive,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  if (overview.isLoading && overview.recent.isEmpty)
                    const SliverToBoxAdapter(
                      child: SizedBox(
                        height: 112,
                        child: Center(child: AppSpinner(size: 22)),
                      ),
                    )
                  else if (overview.recent.isEmpty)
                    SliverToBoxAdapter(child: _buildEmptyRecent(tokens, l10n))
                  else
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: _recentCardHeight(context),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: overview.recent.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (BuildContext context, int index) {
                            final BaseRecentItem item = overview.recent[index];
                            return _RecentCard(
                              item: item,
                              onTap: () => onOpenRecent(item),
                            );
                          },
                        ),
                      ),
                    ),
                  if (overview.hasError)
                    SliverToBoxAdapter(child: _LoadWarning(onRetry: onRetry)),
                  SliverToBoxAdapter(
                    child: _SectionHeading(
                      eyebrow: 'MY COLLECTION',
                      title: l10n.cozyBaseCollectionTitle,
                      actionLabel: l10n.cozyBaseCollectionBook,
                      onAction: () =>
                          onOpenDestination(BaseDestination.souvenir),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(child: _buildCollectionGrid(tokens, l10n)),
                  if (overview.isEmpty && !overview.isLoading)
                    SliverToBoxAdapter(child: _buildFirstTrailActions(l10n))
                  else ...<Widget>[
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverToBoxAdapter(child: _buildSecondaryActions(l10n)),
                  ],
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Center(
                        child: Text(
                          l10n.cozyBaseArchiveFooter,
                          style: AppTextStyles.sans(
                            size: 10,
                            color: tokens.inkMuted,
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
    );
  }

  Widget _buildEmptyRecent(DesignTokens tokens, AppLocalizations l10n) =>
      Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tokens.bgCanvas,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              l10n.cozyBaseRecentEmptyTitle,
              style: AppTextStyles.editorial(
                size: 16,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.cozyBaseRecentEmptyBody,
              style: AppTextStyles.sans(size: 11.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      );

  Widget _buildCollectionGrid(DesignTokens tokens, AppLocalizations l10n) {
    final String achievementValue = overview.achievementTotal == 0
        ? '${overview.achievementCount}'
        : '${overview.achievementCount} / ${overview.achievementTotal}';
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _CollectionCard(
                label: l10n.cozyBaseMetricSouvenir,
                value: '${overview.souvenirCount}',
                unit: l10n.cozyBaseUnitSouvenir,
                note: l10n.cozyBaseNoteSouvenir,
                icon: LucideIcons.sparkles,
                onTap: () => onOpenDestination(BaseDestination.souvenir),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CollectionCard(
                label: l10n.cozyBaseMetricEncounter,
                value: '${overview.encounterCount}',
                unit: l10n.cozyBaseUnitEncounter,
                note: l10n.cozyBaseNoteEncounter,
                icon: LucideIcons.mail,
                onTap: () => onOpenDestination(BaseDestination.encounter),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _CollectionCard(
                label: l10n.cozyBaseMetricAchievement,
                value: achievementValue,
                unit: '',
                note: l10n.cozyBaseNoteAchievement,
                icon: LucideIcons.trophy,
                onTap: () => onOpenDestination(BaseDestination.achievement),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CollectionCard(
                label: l10n.cozyBaseMetricPhotoJournal,
                value: '${overview.photoCount}',
                unit: l10n.cozyBasePhotoJournalUnit(overview.journalCount),
                note: l10n.cozyBaseNotePhotoJournal,
                icon: LucideIcons.camera,
                onTap: onOpenArchive,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSecondaryActions(AppLocalizations l10n) => Row(
    children: <Widget>[
      Expanded(
        child: AppButton(
          key: const ValueKey<String>('base-start-build'),
          label: l10n.cozyBaseEditTitle,
          variant: AppButtonVariant.outline,
          height: 46,
          icon: const Icon(LucideIcons.hammer, size: 16),
          onPressed: onStartBuild,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: AppButton(
          key: const ValueKey<String>('base-open-wardrobe'),
          label: l10n.cozyWardrobeTitle,
          variant: AppButtonVariant.outline,
          height: 46,
          icon: const Icon(LucideIcons.shirt, size: 16),
          onPressed: () => onOpenDestination(BaseDestination.wardrobe),
        ),
      ),
    ],
  );

  Widget _buildFirstTrailActions(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      children: <Widget>[
        AppButton(
          key: const ValueKey<String>('base-empty-explore'),
          label: l10n.cozyBaseFirstTrail,
          expand: true,
          icon: const Icon(LucideIcons.route, size: 17),
          onPressed: onExplore,
        ),
        const SizedBox(height: 8),
        AppButton(
          key: const ValueKey<String>('base-empty-focus'),
          label: l10n.cozyBaseStartFocus,
          variant: AppButtonVariant.ghost,
          expand: true,
          icon: const Icon(LucideIcons.compass, size: 17),
          onPressed: onStartFocus,
        ),
      ],
    ),
  );
}

class _PanelHandle extends StatelessWidget {
  const _PanelHandle({required this.expanded, required this.onToggle});

  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = _panelL10n(context);
    return Semantics(
      button: true,
      expanded: expanded,
      label: expanded ? l10n.cozyBasePanelCollapse : l10n.cozyBasePanelExpand,
      onTap: onToggle,
      child: GestureDetector(
        key: const ValueKey<String>('base-panel-handle'),
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        onVerticalDragEnd: (DragEndDetails details) {
          final double velocity = details.primaryVelocity ?? 0;
          if (velocity < -120 && !expanded) onToggle();
          if (velocity > 120 && expanded) onToggle();
        },
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.inkMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String eyebrow;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                eyebrow,
                style: AppTextStyles.mono(
                  size: 8,
                  letterSpacing: 1.2,
                  color: tokens.inkMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: AppTextStyles.editorial(
                  size: 19,
                  weight: FontWeight.w600,
                  letterSpacing: -0.4,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        AppButton(
          label: actionLabel,
          variant: AppButtonVariant.link,
          height: 44,
          onPressed: onAction,
        ),
      ],
    );
  }
}

/// 最近卡片高度：随字体缩放增长，列表与该卡片必须用同一公式（P5-5）。
double _recentCardHeight(BuildContext context) {
  final double scale = MediaQuery.textScalerOf(context).scale(1);
  return 164 + (scale.clamp(1, 2) - 1) * 48;
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.item, required this.onTap});

  final BaseRecentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = _panelL10n(context);
    // 照片无配文时 provider 给空串，兜底标题按当前语言补。
    final String title = item.title.isEmpty
        ? l10n.cabinBaseRecentPhotoFallback
        : item.title;
    final bool hasPhoto = item.imageUrl?.isNotEmpty == true;
    final String kindLabel = switch (item.kind) {
      BaseRecentKind.journal => l10n.cozyBaseRecentJournal,
      BaseRecentKind.photo => l10n.cozyBaseRecentPhoto,
      BaseRecentKind.encounter => l10n.cozyBaseMetricEncounter,
    };
    final String date = item.occurredAt == null
        ? l10n.cozyBaseRecentDateUnknown
        : _formatDate(l10n, item.occurredAt!.toLocal());
    return Semantics(
      button: true,
      label: l10n.cozyBaseRecentSemantics(kindLabel, title, date),
      child: GestureDetector(
        key: ValueKey<String>('base-recent-${item.kind.name}-${item.id}'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 176,
          height: _recentCardHeight(context),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (hasPhoto)
                Image.asset(
                  item.imageUrl!,
                  height: 72,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  cacheWidth: 420,
                  errorBuilder: (_, _, _) =>
                      _RecentArt(kind: item.kind, height: 72),
                )
              else if (item.kind != BaseRecentKind.journal)
                _RecentArt(kind: item.kind, height: 64),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
                  // P5-5：卡片宽度固定 176，字体放大时文字块等比缩小，
                  // 不让 4 行文字把固定高度撑破。
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 150,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            kindLabel,
                            maxLines: 1,
                            style: AppTextStyles.mono(
                              size: 8.5,
                              letterSpacing: 0.7,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.editorial(
                              size: 15,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (item.kind == BaseRecentKind.journal)
                            Text(
                              item.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sans(
                                size: 10.5,
                                height: 1.5,
                                color: tokens.inkSecondary,
                              ),
                            )
                          else
                            Text(
                              item.routeName.isEmpty
                                  ? l10n.cozyBaseRecentFallbackRoute
                                  : item.routeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sans(
                                size: 10.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          const SizedBox(height: 5),
                          Text(
                            date,
                            maxLines: 1,
                            style: AppTextStyles.mono(
                              size: 8.5,
                              color: tokens.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `MMMd · HH:mm`，月份名随当前语言（D7 统一 intl 格式化，替代「M月D日」）。
  static String _formatDate(AppLocalizations l10n, DateTime date) =>
      '${DateFormat.MMMd(l10n.localeName).format(date)} · '
      '${pad2(date.hour)}:${pad2(date.minute)}';
}

class _RecentArt extends StatelessWidget {
  const _RecentArt({required this.kind, required this.height});

  final BaseRecentKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      height: height,
      width: double.infinity,
      color: tokens.bgElevated,
      child: Icon(
        kind == BaseRecentKind.encounter ? LucideIcons.mail : LucideIcons.image,
        size: 26,
        color: tokens.inkMuted,
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final String unit;
  final String note;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: '$label，$value$unit',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                  Icon(icon, size: 15, color: tokens.inkMuted),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: value,
                  children: <InlineSpan>[
                    if (unit.isNotEmpty)
                      TextSpan(
                        text: ' $unit',
                        style: AppTextStyles.sans(
                          size: 9.5,
                          color: tokens.inkMuted,
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mono(size: 22, color: tokens.inkPrimary),
              ),
              const SizedBox(height: 3),
              Text(
                note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(size: 9, color: tokens.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadWarning extends StatelessWidget {
  const _LoadWarning({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = _panelL10n(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.cozyBaseLoadPartial,
              style: AppTextStyles.sans(size: 10, color: tokens.inkSecondary),
            ),
          ),
          if (onRetry != null)
            AppButton(
              label: l10n.commonRetry,
              variant: AppButtonVariant.link,
              height: 40,
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }
}
