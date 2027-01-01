import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 路线详情不可用态：目录加载中显示 spinner，路线不存在显示文案。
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
      color: tokens.bgCanvas,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
          child: SizedBox.expand(
            child: Stack(
              children: <Widget>[
                Center(
                  child: catalogLoading
                      ? const AppSpinner(size: 22)
                      : Text(
                          l10n.exploreRouteNotFound(routeId),
                          style: AppTextStyles.sans(
                            size: 12,
                            color: tokens.textMuted,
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
