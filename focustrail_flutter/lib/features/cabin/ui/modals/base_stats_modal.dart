import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/feedback/toast.dart';
import '../../../../core/l10n/app_locale.dart';
import '../../../../core/overlay/overlay_controller.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../../../core/widgets/fullscreen_page.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/achievement.dart';
import '../../../../domain/models/app_state_data.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/cabin_controller.dart';
import '../../controller/cabin_mutations.dart';

/// FocusTrail 基地档案；保留累计数据，并说明 CozyRoom 固定白天场景。
class BaseStatsModal extends ConsumerStatefulWidget {
  const BaseStatsModal({super.key});

  @override
  ConsumerState<BaseStatsModal> createState() => _BaseStatsModalState();
}

class _BaseStatsModalState extends ConsumerState<BaseStatsModal> {
  final TextEditingController _name = TextEditingController();
  bool _editingName = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final CabinStats stats = ref.watch(cabinStatsProvider);
    final bool isNight = ref.watch(cabinIsNightProvider);
    // 与壁炉等级同源：统一取 trek 聚合，避免同屏两套「累计专注」（A3-cabin-03）。
    final double totalFocus = stats.totalFocusSeconds;
    final double totalWalked = ref.watch(totalWalkedMetersProvider);
    final List<AchievementProgress> achievements = ref.watch(
      achievementProgressProvider,
    );

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    final int baseTier = stats.baseTier;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String baseTitle = switch (baseTier) {
      1 => l10n.cabinBaseTierForest,
      2 => l10n.cabinBaseTierRidge,
      _ => l10n.cabinBaseTierCloud,
    };
    final int unlockedAchievements = achievements
        .where((AchievementProgress item) => item.unlocked)
        .length;

    final String nickname = displayNickname(l10n, settings.nickname);

    return FullscreenPage(
      title: l10n.cabinBaseTitle(nickname),
      subtitle: l10n.cabinBaseSubtitle,
      onClose: _close,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          AppSurface(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.cabinBaseSpecLabel,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.cabinBaseLevelTitle(baseTier, baseTitle),
                            style: AppTextStyles.editorial(
                              size: 16,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      LucideIcons.flame,
                      size: 16,
                      color: Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.cabinFireplaceLevel(stats.fireLevel),
                      style: AppTextStyles.mono(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Icon(
                      isNight ? LucideIcons.moon : LucideIcons.sun,
                      size: 15,
                      color: tokens.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isNight ? l10n.cabinDayNightNight : l10n.cabinDayNightDay,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        l10n.cabinBedroomFixedDaylight,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.sans(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const AppSeparator(),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Text(
                      l10n.cabinOwnerLabel,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const Spacer(),
                    if (_editingName)
                      Row(
                        children: <Widget>[
                          SizedBox(
                            width: 112,
                            child: AppInput(
                              controller: _name,
                              maxLength: 12,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _saveName(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: _saveName,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: tokens.ctaBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                LucideIcons.check,
                                size: 16,
                                color: tokens.ctaInk,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: () => setState(() {
                          _name.text = settings.nickname;
                          _editingName = true;
                        }),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: <Widget>[
                            Text(
                              nickname,
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w500,
                                color: tokens.inkPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              LucideIcons.penLine,
                              size: 14,
                              color: tokens.inkMuted,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: <Widget>[
                _TotalStat(
                  value: formatDurationCompact(totalFocus),
                  label: l10n.cabinTotalFocus,
                  tokens: tokens,
                ),
                _TotalStat(
                  value: '${(totalWalked / 1000).toStringAsFixed(1)} km',
                  label: l10n.cabinTotalDistance,
                  tokens: tokens,
                ),
                _TotalStat(
                  value: '${stats.completedCount}',
                  label: l10n.cabinRoutesCompleted,
                  tokens: tokens,
                ),
                _TotalStat(
                  value: l10n.cabinStreakDays(appState?.streakDays ?? 0),
                  label: l10n.cabinStreakLabel,
                  tokens: tokens,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppSectionHeader(title: l10n.cabinIndexTitle, showDivider: false),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _IndexTile(
                  icon: LucideIcons.bookOpen,
                  label: l10n.cabinIndexJournal,
                  count: '${stats.journalCount}',
                  tokens: tokens,
                  onTap: () => _jump(
                    const BaseModalOverlay(kind: BaseModalKind.journal),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IndexTile(
                  icon: LucideIcons.camera,
                  label: l10n.cabinIndexPhotos,
                  count: '${stats.photoCount}',
                  tokens: tokens,
                  onTap: () =>
                      _jump(const BaseModalOverlay(kind: BaseModalKind.photo)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _IndexTile(
                  icon: LucideIcons.sparkles,
                  label: l10n.cabinIndexSouvenirs,
                  count: '${stats.souvenirCount}/${catalog.routes.length}',
                  tokens: tokens,
                  onTap: () =>
                      _jump(const BookOverlay(kind: BookKind.souvenir)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IndexTile(
                  icon: LucideIcons.award,
                  label: l10n.cabinIndexAchievements,
                  count: '$unlockedAchievements/${achievements.length}',
                  tokens: tokens,
                  onTap: () =>
                      _jump(const BookOverlay(kind: BookKind.achievement)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _IndexTile(
            icon: LucideIcons.eye,
            label: l10n.cabinIndexEncounters,
            count: '${stats.encounterCount}/${catalog.encounters.length}',
            tokens: tokens,
            onTap: () => _jump(const BookOverlay(kind: BookKind.encounter)),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(LucideIcons.calendar, size: 13, color: tokens.inkMuted),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  l10n.cabinIndexFootnote,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveName() async {
    // 清空即「未设置」，保存空串，展示层回落当前语言默认名。
    final String trimmed = _name.text.trim();
    try {
      await ref.read(cabinMutationsProvider).updateNickname(trimmed);
      if (!mounted) return;
      setState(() => _editingName = false);
    } on Object {
      // 写库失败：保持编辑态可重试，并给出反馈（A3-cabin-01）。
      if (!mounted) return;
      showAppToast(
        context,
        message: AppLocalizations.of(context).commonSaveFailed,
        destructive: true,
      );
    }
  }

  void _jump(AppOverlay overlay) {
    final OverlayController controller = ref.read(
      overlayControllerProvider.notifier,
    );
    controller.closeIfContains<BaseModalOverlay>();
    controller.open(overlay);
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<BaseModalOverlay>();
  }
}

class _TotalStat extends StatelessWidget {
  const _TotalStat({
    required this.value,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            style: AppTextStyles.mono(
              size: 13,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _IndexTile extends StatelessWidget {
  const _IndexTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.tokens,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String count;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 15, color: tokens.inkMuted),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w500,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              count,
              style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
