import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/feedback/toast.dart';
import '../../../app/overlay/app_confirm.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/widgets/app_action_row.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../domain/models/user_settings.dart';
import '../../../shared/painting/export.dart';

/// 设置（对齐 `SettingsModal.tsx` 的 12 项设置）。
///
/// 全部控件来自 core 公共层（P3），本页面零 Material 引用；
/// provider 与持久化逻辑与迁移前保持一致（S14）。
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  bool _exporting = false;
  bool _restoring = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 24)),
      );
    }

    return FullscreenPage(
      title: '设置',
      onClose: _close,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          // 1. 显示与地图
          const AppSectionHeader(title: '显示与地图', showDivider: false),
          const SizedBox(height: 8),
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: <Widget>[
                _LabelRow(
                  label: '极简黑白主题',
                  tokens: tokens,
                  trailing: AppSegmentedControl<AppThemeMode>(
                    label: '极简黑白主题',
                    options: const <AppThemeMode, String>{
                      AppThemeMode.dark: '深色黑曜',
                      AppThemeMode.light: '浅色素纸',
                    },
                    icons: const <AppThemeMode, IconData>{
                      AppThemeMode.dark: LucideIcons.moon,
                      AppThemeMode.light: LucideIcons.sun,
                    },
                    value: settings.theme,
                    onChanged: (AppThemeMode theme) => _setTheme(theme),
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '地图底图',
                  tokens: tokens,
                  trailing: Text(
                    '标准路网 · Liberty',
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w500,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                  child: Text(
                    '底图统一为 OpenFreeMap Liberty 标准路网（OpenStreetMap 数据，免授权、无 API key）；卫星 / 地形等栅格底图不提供。',
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '基地微动画',
                  tokens: tokens,
                  trailing: AppSegmentedControl<AnimationQuality>(
                    label: '基地微动画',
                    options: const <AnimationQuality, String>{
                      AnimationQuality.high: '开启 (高)',
                      AnimationQuality.low: '节能 (关闭)',
                    },
                    value: settings.animationQuality,
                    onChanged: (AnimationQuality quality) => _update(
                      (UserSettings current) =>
                          current.copyWith(animationQuality: quality),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. 专注规则
          const AppSectionHeader(title: '专注规则', showDivider: false),
          const SizedBox(height: 8),
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: <Widget>[
                _LabelRow(
                  label: '换算档位',
                  tokens: tokens,
                  trailing: AppSegmentedControl<ConvertRate>(
                    label: '换算档位',
                    options: const <ConvertRate, String>{
                      ConvertRate.rate50: '50m',
                      ConvertRate.rate100: '100m',
                      ConvertRate.rate200: '200m',
                    },
                    value: settings.convertRate,
                    onChanged: (ConvertRate rate) => _update(
                      (UserSettings current) =>
                          current.copyWith(convertRate: rate),
                    ),
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '每日专注目标',
                  tokens: tokens,
                  trailing: Row(
                    children: <Widget>[
                      AppIconButton(
                        key: const Key('settings-goal-decrement'),
                        icon: LucideIcons.minus,
                        label: '减少 15 分钟',
                        size: 14,
                        onPressed: settings.dailyGoalMinutes <= 15
                            ? null
                            : () => _update(
                                (UserSettings current) => current.copyWith(
                                  dailyGoalMinutes:
                                      (current.dailyGoalMinutes - 15).clamp(
                                        15,
                                        240,
                                      ),
                                ),
                              ),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text(
                          '${settings.dailyGoalMinutes} 分',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.mono(
                            size: 12,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                      AppIconButton(
                        key: const Key('settings-goal-increment'),
                        icon: LucideIcons.plus,
                        label: '增加 15 分钟',
                        size: 14,
                        onPressed: settings.dailyGoalMinutes >= 240
                            ? null
                            : () => _update(
                                (UserSettings current) => current.copyWith(
                                  dailyGoalMinutes:
                                      (current.dailyGoalMinutes + 15).clamp(
                                        15,
                                        240,
                                      ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '切出宽限期',
                  tokens: tokens,
                  trailing: AppSegmentedControl<int>(
                    label: '切出宽限期',
                    options: const <int, String>{
                      10: '10s',
                      20: '20s',
                      60: '60s',
                      0: '关',
                    },
                    value: settings.graceSeconds,
                    onChanged: (int seconds) => _update(
                      (UserSettings current) =>
                          current.copyWith(graceSeconds: seconds),
                    ),
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '分心宽限判定',
                  tokens: tokens,
                  trailing: AppSwitch(
                    label: '分心宽限判定',
                    showLabel: false,
                    value: settings.focusModeSync,
                    onChanged: (bool value) => _update(
                      (UserSettings current) =>
                          current.copyWith(focusModeSync: value),
                    ),
                  ),
                ),
                const AppSeparator(),
                _LabelRow(
                  label: '专注时屏幕常亮',
                  tokens: tokens,
                  trailing: AppSwitch(
                    label: '专注时屏幕常亮',
                    showLabel: false,
                    value: settings.screenAlwaysOn,
                    onChanged: (bool value) => _update(
                      (UserSettings current) =>
                          current.copyWith(screenAlwaysOn: value),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. 账号与云同步
          const AppSectionHeader(title: '账号与云同步', showDivider: false),
          const SizedBox(height: 8),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AppActionRow(
              leadingIcon: LucideIcons.cloud,
              label: settings.cloudSyncedEmail ?? '本地单机运行中',
              subtitle: settings.lastSyncedAt == null
                  ? '不登录不影响任何核心功能'
                  : '上次同步：${_timeLabel(settings.lastSyncedAt!)}',
              trailing: Text(
                settings.cloudSyncedEmail == null ? '演示登录' : '退出',
                style: AppTextStyles.sans(size: 11, color: tokens.inkSecondary),
              ),
              onTap: () => _toggleCloudSync(settings),
            ),
          ),
          const SizedBox(height: 20),

          // 4. 数据与关于
          const AppSectionHeader(title: '数据与关于', showDivider: false),
          const SizedBox(height: 8),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: <Widget>[
                AppActionRow(
                  leadingIcon: LucideIcons.download,
                  label: '导出旅程记录 (JSON)',
                  trailing: _exporting
                      ? const AppSpinner(size: 14, semanticsLabel: '导出中')
                      : Text(
                          '分享',
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                  onTap: _exportJson,
                  enabled: !_exporting,
                ),
                const AppSeparator(),
                AppActionRow(
                  leadingIcon: LucideIcons.rotateCcw,
                  label: '重看首次引导页',
                  trailing: Text(
                    '查看',
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                  onTap: _replayOnboarding,
                ),
                const AppSeparator(),
                AppActionRow(
                  leadingIcon: LucideIcons.refreshCw,
                  label: '恢复购买',
                  trailing: _restoring
                      ? const AppSpinner(size: 14, semanticsLabel: '验证中')
                      : Text(
                          '同步权益',
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                  onTap: _restorePurchases,
                  enabled: !_restoring,
                ),
                const AppSeparator(),
                AppActionRow(
                  leadingIcon: LucideIcons.undo2,
                  label: '重置 Demo 初始数据',
                  onTap: _resetDemo,
                ),
                const AppSeparator(),
                AppActionRow(
                  leadingIcon: LucideIcons.trash2,
                  label: '清空全部数据（空态走查）',
                  destructive: true,
                  onTap: _clearAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'FocusTrail Demo v1.2 · 纯净无社交 · 隐私零位置采集',
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }

  String _timeLabel(String iso) {
    final DateTime? value = DateTime.tryParse(iso)?.toLocal();
    if (value == null) return iso;
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}:'
        '${value.second.toString().padLeft(2, '0')}';
  }

  Future<void> _update(
    UserSettings Function(UserSettings current) transform,
  ) async {
    await ref.read(focusStoreProvider).updateSettings(transform);
  }

  Future<void> _setTheme(AppThemeMode theme) async {
    await _update((UserSettings current) {
      MapStyle style = current.mapStyle;
      if (theme == AppThemeMode.dark && style == MapStyle.cartoLight) {
        style = MapStyle.cartoDark;
      } else if (theme == AppThemeMode.light && style == MapStyle.cartoDark) {
        style = MapStyle.cartoLight;
      }
      return current.copyWith(theme: theme, mapStyle: style);
    });
  }

  /// 登录 / 退出演示账号：退出前经统一确认框（危险操作不静默执行）。
  Future<void> _toggleCloudSync(UserSettings settings) async {
    if (settings.cloudSyncedEmail != null) {
      final bool confirmed = await showAppConfirm(
        context: context,
        title: '退出演示账号',
        message: '退出后将停止云同步演示，本地数据不受影响。',
        confirmLabel: '退出',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
      await _update(
        (UserSettings current) => current.copyWith(
          clearCloudSyncedEmail: true,
          clearLastSyncedAt: true,
        ),
      );
      _toast('已退出演示账号');
      return;
    }
    await _update(
      (UserSettings current) => current.copyWith(
        cloudSyncedEmail: 'walker@focustrail.app',
        lastSyncedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    _toast('已登录演示账号');
  }

  Future<void> _exportJson() async {
    setState(() => _exporting = true);
    final List<Trek> treks =
        ref.read(treksProvider).valueOrNull ?? const <Trek>[];
    final List<FocusSession> sessions =
        ref.read(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final List<JournalEntry> journals =
        ref.read(journalEntriesProvider).valueOrNull ?? const <JournalEntry>[];
    final List<TripPhoto> photos =
        ref.read(tripPhotosProvider).valueOrNull ?? const <TripPhoto>[];
    final List<UnlockedEncounter> encounters =
        ref.read(unlockedEncountersProvider).valueOrNull ??
        const <UnlockedEncounter>[];
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final UserSettings settings =
        ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? appState = ref.read(appStateProvider).valueOrNull;
    final DateTime now = DateTime.now();

    final Map<String, Object?> payload = <String, Object?>{
      'exportedAt': now.toUtc().toIso8601String(),
      'settings': settings.toJson(),
      if (appState != null)
        'appState': <String, Object?>{
          'hasSeenOnboarding': appState.hasSeenOnboarding,
          'isPro': appState.isPro,
          'streakDays': appState.streakDays,
          'lastActiveDate': appState.lastActiveDate,
          'lastTagId': appState.lastTagId,
          'lastTimerMode': appState.lastTimerMode.wire,
        },
      'focusTags': tags.map((FocusTag tag) => tag.toJson()).toList(),
      'treks': treks.map((Trek trek) => trek.toJson()).toList(),
      'sessions': sessions.map((FocusSession s) => s.toJson()).toList(),
      'journalEntries': journals.map((JournalEntry e) => e.toJson()).toList(),
      'tripPhotos': photos.map((TripPhoto p) => p.toJson()).toList(),
      'unlockedEncounters': encounters
          .map((UnlockedEncounter e) => e.toJson())
          .toList(),
      'souvenirIds':
          (ref.read(souvenirIdsProvider).valueOrNull ?? const <String>{})
              .toList(),
      'unlockedRouteIds':
          (ref.read(unlockedRouteIdsProvider).valueOrNull ?? const <String>{})
              .toList(),
    };

    try {
      await shareText(
        const JsonEncoder.withIndent('  ').convert(payload),
        subject:
            'focustrail-export-'
            '${now.year}-${now.month.toString().padLeft(2, '0')}-'
            '${now.day.toString().padLeft(2, '0')}.json',
      );
      _toast('已导出专注与旅程数据 (JSON)');
    } catch (error) {
      _toast('导出失败：$error', destructive: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _replayOnboarding() async {
    _close();
    await ref.read(focusStoreProvider).setHasSeenOnboarding(false);
  }

  Future<void> _restorePurchases() async {
    setState(() => _restoring = true);
    try {
      final int count = await ref.read(focusStoreProvider).restorePurchases();
      _toast('已验证 $count 条已解锁路线权益');
    } catch (error) {
      _toast('恢复购买失败：$error', destructive: true);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  /// 重置 Demo：统一确认框（初始焦点在取消），确认后执行并反馈。
  Future<void> _resetDemo() async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '重置 Demo 数据',
      message: '确认重置为初始示例状态？当前所有改动将被覆盖。',
      confirmLabel: '确认',
    );
    if (!confirmed || !mounted) return;
    await ref.read(focusStoreProvider).resetDemoData();
    _toast('已重置为初始 Demo 数据');
  }

  /// 清空全部数据：统一确认框，危险操作红色语义，确认后执行并反馈。
  Future<void> _clearAll() async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '清空全部数据',
      message: '确认清空全部旅程、日记与照片？',
      confirmLabel: '清空',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(focusStoreProvider).clearAllData();
    _toast('已清空全部数据');
  }

  void _toast(String message, {bool destructive = false}) {
    if (!mounted) return;
    showAppToast(context, message: message, destructive: destructive);
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<SettingsOverlay>();
  }
}

/// 行布局助手：左 label、右控件（非标准控件，仅供本页组合使用）。
class _LabelRow extends StatelessWidget {
  const _LabelRow({
    required this.label,
    required this.tokens,
    required this.trailing,
  });

  final String label;
  final DesignTokens tokens;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w500,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
