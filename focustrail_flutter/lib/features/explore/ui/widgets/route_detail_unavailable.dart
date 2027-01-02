import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:focustrail_flutter/core/widgets/app_spinner.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 路线详情不可用态：目录加载中显示 spinner，路线不存在显示空态。
class RouteDetailUnavailable extends StatelessWidget {
  const RouteDetailUnavailable({
    super.key,
    required this.tokens,
    required this.topInset,
    required this.routeId,
    required this.catalogLoading,
    required this.backButton,
  });

  final DesignTokens tokens;
  final double topInset;
  final String routeId;
  final bool catalogLoading;
  final Widget backButton;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: tokens.surfaceCanvas,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
          child: SizedBox.expand(
            child: Stack(
              children: <Widget>[
                Center(
                  child: catalogLoading
                      ? Semantics(
                          label: l10n.commonLoading,
                          liveRegion: true,
                          child: AppSpinner(size: 22, color: tokens.textMuted),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(AppSpacing.s6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AppIcon(
                                const KubaiLineIcon(KubaiLineIcons.compass),
                                size: 28,
                                color: tokens.textMuted,
                              ),
                              const SizedBox(height: AppSpacing.s3),
                              Text(
                                l10n.exploreRouteNotFoundTitle,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.title(
                                  size: 18,
                                  color: tokens.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Text(
                                l10n.exploreRouteNotFound(routeId),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body(
                                  size: 14,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                Positioned(top: topInset + 8, left: 12, child: backButton),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
