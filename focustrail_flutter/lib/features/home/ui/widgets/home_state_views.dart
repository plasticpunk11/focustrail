import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 首页首屏加载骨架：保持今日卡 / 旅程卡 / 主 CTA / 内容卡的布局节奏。
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      key: const Key('home-loading-skeleton'),
      label: label,
      liveRegion: true,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SkeletonBlock(tokens: tokens, height: 124, radius: AppRadii.md),
            const SizedBox(height: AppSpacing.s3),
            _SkeletonBlock(tokens: tokens, height: 80, radius: AppRadii.md),
            const SizedBox(height: AppSpacing.s3),
            _SkeletonBlock(tokens: tokens, height: 52, radius: AppRadii.pill),
            const SizedBox(height: AppSpacing.s6),
            Align(
              alignment: Alignment.centerLeft,
              child: _SkeletonBlock(
                tokens: tokens,
                width: 96,
                height: 20,
                radius: AppRadii.xs,
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: <Widget>[
                  _SkeletonBlock(
                    tokens: tokens,
                    width: 300,
                    height: 214,
                    radius: AppRadii.lg,
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  _SkeletonBlock(
                    tokens: tokens,
                    width: 120,
                    height: 214,
                    radius: AppRadii.lg,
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

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.tokens,
    required this.height,
    required this.radius,
    this.width,
  });

  final DesignTokens tokens;
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// 首页加载失败：说明原因并提供重试，不只依赖颜色表达错误。
class HomeErrorState extends StatelessWidget {
  const HomeErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Semantics(
      key: const Key('home-error-state'),
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: _HomeStateCard(
          icon: const KubaiLineIcon(KubaiLineIcons.triangleAlert),
          iconColor: tokens.statusDanger,
          title: l10n.homeLoadErrorTitle,
          body: l10n.homeLoadErrorBody,
          actionKey: const Key('home-retry'),
          actionLabel: l10n.commonRetry,
          actionIcon: const KubaiLineIcon(KubaiLineIcons.rotateCcw),
          onAction: onRetry,
        ),
      ),
    );
  }
}

/// 首页空态：路线库为空时给出下一步行动（去探索）。
class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Semantics(
      key: const Key('home-empty-state'),
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: _HomeStateCard(
          icon: const KubaiLineIcon(KubaiLineIcons.compass),
          iconColor: tokens.textSecondary,
          title: l10n.homeEmptyTitle,
          body: l10n.homeEmptyBody,
          actionKey: const Key('home-empty-cta'),
          actionLabel: l10n.homeExploreCta,
          actionIcon: const KubaiLineIcon(KubaiLineIcons.arrowRight),
          onAction: onExplore,
        ),
      ),
    );
  }
}

class _HomeStateCard extends StatelessWidget {
  const _HomeStateCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.actionKey,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final Widget icon;
  final Color iconColor;
  final String title;
  final String body;
  final Key actionKey;
  final String actionLabel;
  final Widget actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      decoration: homeCardDecoration(tokens, radius: AppRadii.md),
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(icon, size: 28, color: iconColor),
          const SizedBox(height: AppSpacing.s3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.title(color: tokens.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            key: actionKey,
            label: actionLabel,
            icon: AppIcon(actionIcon, size: 18, color: tokens.textOnCta),
            expand: true,
            height: 48,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
