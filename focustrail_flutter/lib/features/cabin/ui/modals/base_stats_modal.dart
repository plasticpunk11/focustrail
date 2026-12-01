import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/derived_providers.dart';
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
import '../../controller/cabin_controller.dart';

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
    final double totalFocus = ref.watch(totalFocusSecondsProvider);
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
    final String baseTitle = switch (baseTier) {
      1 => '林间基地',
      2 => '山脊基地',
      _ => '云端基地',
    };
    final int unlockedAchievements = achievements
        .where((AchievementProgress item) => item.unlocked)
        .length;

    return FullscreenPage(
      title: '${settings.nickname}的基地',
      subtitle: 'CozyRoom 卧室 · 基地档案',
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
                            '当前基地规格',
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lv.$baseTier · $baseTitle',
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
                      '壁炉 Lv.${stats.fireLevel}',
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
                      '当前昼夜：${isNight ? '星夜' : '白昼'}',
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        '卧室场景保持固定白天',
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
                      '基地主人称呼',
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
                              settings.nickname,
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
                  label: '累计专注',
                  tokens: tokens,
                ),
                _TotalStat(
                  value: '${(totalWalked / 1000).toStringAsFixed(1)} km',
                  label: '累计里程',
                  tokens: tokens,
                ),
                _TotalStat(
                  value: '${stats.completedCount}',
                  label: '完成路线',
                  tokens: tokens,
                ),
                _TotalStat(
                  value: '${appState?.streakDays ?? 0} 天',
                  label: '连续专注',
                  tokens: tokens,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(title: 'FocusTrail 基地索引', showDivider: false),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _IndexTile(
                  icon: LucideIcons.bookOpen,
                  label: '山行日记',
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
                  label: '旅途照片',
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
                  label: '纪念品收藏册',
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
                  label: '成就图鉴',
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
            label: '奇遇明信片册 · 沿途野生物与风景',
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
                  'FocusTrail 累计数据保留在基地档案；CozyRoom 卧室家具可自由布置',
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
    final String trimmed = _name.text.trim().isEmpty
        ? '山行者'
        : _name.text.trim();
    await ref
        .read(focusStoreProvider)
        .updateSettings(
          (UserSettings current) => current.copyWith(nickname: trimmed),
        );
    if (!mounted) return;
    setState(() => _editingName = false);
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
