import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../domain/catalog/cozy_collectible_catalog.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'cozy_catalog_l10n.dart';
import 'widgets/cozy_collectible_art.dart';

/// 宝箱奖励覆盖层：展示本次金币与可能解锁的收集品。
class CozyChestRewardView extends ConsumerWidget {
  const CozyChestRewardView({super.key, required this.reward});

  final CozyReward reward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final collectible = reward.collectibleId == null
        ? null
        : cozyCollectibles
              .where((item) => item.id == reward.collectibleId)
              .firstOrNull;

    return FullscreenPage(
      title: l10n.cozyChestTitle,
      subtitle: l10n.cozyChestSubtitle,
      onClose: () => ref
          .read(overlayAPIProvider)
          .closeIfContains<CozyChestRewardOverlay>(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          children: <Widget>[
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: tokens.bgElevated,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.gift, size: 52),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.cozyChestCoins(reward.coins),
              style: AppTextStyles.editorial(
                size: 30,
                weight: FontWeight.w700,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.cozyChestWallet,
              style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
            ),
            if (collectible != null) ...<Widget>[
              const SizedBox(height: 24),
              AppSurface(
                child: Column(
                  children: <Widget>[
                    Text(
                      l10n.cozyChestNewCollectible,
                      style: AppTextStyles.sans(
                        size: 13,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CozyCollectibleArt(item: collectible, size: 96),
                    const SizedBox(height: 12),
                    Text(
                      cozyCollectibleName(l10n, collectible.id),
                      style: AppTextStyles.sans(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            AppButton(
              key: const ValueKey<String>('chest-reward-close'),
              label: l10n.cozyChestClaim,
              expand: true,
              onPressed: () => ref
                  .read(overlayAPIProvider)
                  .closeIfContains<CozyChestRewardOverlay>(),
            ),
          ],
        ),
      ),
    );
  }
}
