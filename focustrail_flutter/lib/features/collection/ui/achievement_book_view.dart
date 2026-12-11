import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/derived_providers.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_progress.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/achievement.dart';
import '../../../domain/models/catalog.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 壁炉微光 · 成就图鉴（对齐 `CollectionModals.tsx` 的 `AchievementBookModal`）。
class AchievementBookView extends ConsumerWidget {
  const AchievementBookView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<AchievementProgress> progress = ref.watch(
      achievementProgressProvider,
    );

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    return FullscreenPage(
      title: l10n.collectionAchievementTitle,
      subtitle: l10n.collectionAchievementSubtitle,
      onClose: () => ref
          .read(overlayControllerProvider.notifier)
          .closeIfContains<BookOverlay>(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          for (final AchievementDef achievement
              in catalog.achievements) ...<Widget>[
            _AchievementCard(
              achievement: achievement,
              progress: _progressFor(progress, achievement.id),
              tokens: tokens,
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  AchievementProgress? _progressFor(
    List<AchievementProgress> items,
    String id,
  ) {
    for (final AchievementProgress item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.achievement,
    required this.progress,
    required this.tokens,
  });

  final AchievementDef achievement;
  final AchievementProgress? progress;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final int current = progress?.current ?? 0;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool unlocked = progress?.unlocked ?? false;
    final double pct = achievement.target <= 0
        ? 0
        : (current / achievement.target * 100).clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: unlocked ? tokens.ctaBg : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: unlocked ? const Color(0x00000000) : tokens.hairline,
                  ),
                ),
                child: Icon(
                  unlocked ? LucideIcons.check : LucideIcons.award,
                  size: 17,
                  color: unlocked ? tokens.ctaInk : tokens.inkMuted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      achievement.title,
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      achievement.description,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$current/${achievement.target} ${achievement.unit}',
                maxLines: 1,
                style: AppTextStyles.mono(size: 12, color: tokens.inkSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgress(
            value: pct / 100,
            height: 4,
            semanticsLabel: l10n.collectionAchievementProgressSemantics(
              achievement.title,
              current,
              achievement.target,
            ),
          ),
        ],
      ),
    );
  }
}
