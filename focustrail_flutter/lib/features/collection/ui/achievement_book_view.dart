import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/derived_providers.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../domain/models/achievement.dart';
import '../../../domain/models/catalog.dart';

/// 壁炉微光 · 成就图鉴（对齐 `CollectionModals.tsx` 的 `AchievementBookModal`）。
class AchievementBookView extends ConsumerWidget {
  const AchievementBookView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<AchievementProgress> progress = ref.watch(
      achievementProgressProvider,
    );

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return FullscreenPage(
      title: '成就图鉴',
      subtitle: '壁炉微光 · 历程印记',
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
                  color: unlocked ? tokens.ctaBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: unlocked ? Colors.transparent : tokens.hairline,
                  ),
                ),
                child: Icon(
                  unlocked ? Icons.check : Icons.workspace_premium_outlined,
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
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 4,
              backgroundColor: tokens.bgElevated,
              valueColor: AlwaysStoppedAnimation<Color>(tokens.inkPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
