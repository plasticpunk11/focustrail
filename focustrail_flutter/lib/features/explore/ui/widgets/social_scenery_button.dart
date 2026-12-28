import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../domain/models/social_keywords.dart';
import '../../../../domain/services/social_link_builder.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/social_keywords_provider.dart';
import 'social_scenery_sheet.dart';

/// 「看实景」入口：打开社交平台面板。
class SocialSceneryButton extends ConsumerWidget {
  const SocialSceneryButton({super.key, required this.target});

  final SocialTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SocialKeywordsCatalog catalog =
        ref.watch(socialKeywordsCatalogProvider).valueOrNull ??
        SocialKeywordsCatalog.empty;
    final SocialKeywordSet? keywords = target.kind == SocialTargetKind.route
        ? catalog.forRoute(target.id)
        : catalog.forPlace(target.id);
    final SocialTarget resolved = target.withKeywords(keywords);

    return AppButton(
      label: l10n.exploreSceneryButton,
      variant: AppButtonVariant.outline,
      expand: true,
      icon: const KubaiLineIcon(KubaiLineIcons.globe, size: 16),
      onPressed: () => SocialScenerySheet.show(context, target: resolved),
    );
  }
}
