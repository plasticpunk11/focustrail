import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/feedback/toast.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../domain/models/social_platform.dart';
import '../../../../domain/services/social_link_builder.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/social/social_launcher.dart';

/// 社交平台实景面板：按地区排序的平台列表 + 复制关键词。
class SocialScenerySheet extends StatefulWidget {
  const SocialScenerySheet({super.key, required this.target, this.launcher});

  final SocialTarget target;
  final SocialLauncher? launcher;

  static Future<void> show(
    BuildContext context, {
    required SocialTarget target,
    SocialLauncher? launcher,
  }) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) =>
        SocialScenerySheet(target: target, launcher: launcher),
  );

  @override
  State<SocialScenerySheet> createState() => _SocialScenerySheetState();
}

class _SocialScenerySheetState extends State<SocialScenerySheet> {
  late final SocialLauncher _launcher = widget.launcher ?? SocialLauncher();
  SocialPlatform? _launchingPlatform;

  Future<void> _open(SocialPlatform platform) async {
    if (_launchingPlatform != null) return;
    final String keyword = SocialLinkBuilder.resolveKeyword(
      platform,
      widget.target,
    );
    setState(() => _launchingPlatform = platform);
    final SocialLaunchResult result = await _launcher.open(platform, keyword);
    if (!mounted) return;
    setState(() => _launchingPlatform = null);
    if (result == SocialLaunchResult.failed) {
      await Clipboard.setData(ClipboardData(text: keyword));
      if (!mounted) return;
      showAppToast(
        context,
        message: AppLocalizations.of(context).exploreSceneryLaunchFailed,
      );
    }
  }

  Future<void> _copyKeyword() async {
    final String keyword = SocialLinkBuilder.resolveSearchKeyword(
      widget.target,
      domestic: widget.target.isDomestic,
    );
    await Clipboard.setData(ClipboardData(text: keyword));
    if (!mounted) return;
    showAppToast(
      context,
      message: AppLocalizations.of(context).exploreSceneryKeywordCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SocialPlatform> platforms = SocialLinkBuilder.orderedPlatforms(
      domestic: widget.target.isDomestic,
    );

    return Column(
      key: const Key('social-scenery-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.exploreScenerySheetTitle,
                    style: AppTextStyles.editorial(
                      size: 22,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.exploreScenerySheetSubtitle(widget.target.name),
                    style: AppTextStyles.sans(
                      size: 12,
                      height: 1.5,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppIconButton(
              key: const Key('social-scenery-close'),
              icon: const KubaiLineIcon(KubaiLineIcons.x),
              label: l10n.commonClose,
              size: 18,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final SocialPlatform platform in platforms)
          _SocialPlatformRow(
            platform: platform,
            keyword: SocialLinkBuilder.resolveKeyword(platform, widget.target),
            busy: _launchingPlatform == platform,
            enabled: _launchingPlatform == null,
            onTap: () => _open(platform),
          ),
        const SizedBox(height: 4),
        AppButton(
          key: const Key('social-scenery-copy'),
          label: l10n.exploreSceneryCopyAction,
          variant: AppButtonVariant.ghost,
          expand: true,
          height: 44,
          icon: const KubaiLineIcon(KubaiLineIcons.copy, size: 15),
          onPressed: _copyKeyword,
        ),
      ],
    );
  }
}

class _SocialPlatformRow extends StatelessWidget {
  const _SocialPlatformRow({
    required this.platform,
    required this.keyword,
    required this.busy,
    required this.enabled,
    required this.onTap,
  });

  final SocialPlatform platform;
  final String keyword;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = _platformName(l10n, platform);
    final String hint = platform.keywordKind == SocialKeywordKind.hashtag
        ? l10n.exploreSceneryHashtagHint(keyword)
        : l10n.exploreScenerySearchHint(keyword);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppPressable(
        key: Key('social-scenery-platform-${platform.id}'),
        onTap: enabled ? onTap : null,
        semanticsLabel: '$name，$hint',
        excludeChildSemantics: true,
        pressedScale: 0.98,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.bgElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Row(
            children: <Widget>[
              _PlatformBadge(platform: platform),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11.5,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (busy)
                const AppSpinner(size: 16)
              else
                KubaiLineIcon(
                  KubaiLineIcons.chevronRight,
                  size: 16,
                  color: tokens.inkMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformBadge extends StatelessWidget {
  const _PlatformBadge({required this.platform});

  final SocialPlatform platform;

  Color get _color => switch (platform) {
    SocialPlatform.xiaohongshu => const Color(0xFFFF2442),
    SocialPlatform.douyin => const Color(0xFF111111),
    SocialPlatform.bilibili => const Color(0xFFFB7299),
    SocialPlatform.instagram => const Color(0xFFC13584),
    SocialPlatform.tiktok => const Color(0xFF111111),
    SocialPlatform.youtube => const Color(0xFFFF0000),
  };

  String get _label => switch (platform) {
    SocialPlatform.xiaohongshu => 'XHS',
    SocialPlatform.douyin => 'DY',
    SocialPlatform.bilibili => 'B',
    SocialPlatform.instagram => 'IG',
    SocialPlatform.tiktok => 'TT',
    SocialPlatform.youtube => 'YT',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _label,
        style: AppTextStyles.sans(
          size: 10.5,
          weight: FontWeight.w700,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

String _platformName(AppLocalizations l10n, SocialPlatform platform) =>
    switch (platform) {
      SocialPlatform.xiaohongshu => l10n.socialPlatformXiaohongshu,
      SocialPlatform.douyin => l10n.socialPlatformDouyin,
      SocialPlatform.bilibili => l10n.socialPlatformBilibili,
      SocialPlatform.instagram => l10n.socialPlatformInstagram,
      SocialPlatform.tiktok => l10n.socialPlatformTiktok,
      SocialPlatform.youtube => l10n.socialPlatformYoutube,
    };
