import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../core/widgets/modal_ui.dart';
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
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  String? _notice;
  bool _confirmReset = false;
  bool _confirmClear = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return FullscreenPage(
      title: '设置',
      onClose: _close,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          if (_notice != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: tokens.inkPrimary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _notice!,
                style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 1. 显示与地图
          const ModalSectionTitle(text: '显示与地图'),
          const SizedBox(height: 8),
          _Group(
            tokens: tokens,
            children: <Widget>[
              _LabelRow(
                label: '极简黑白主题',
                tokens: tokens,
                trailing: _SegmentedPair(
                  tokens: tokens,
                  first: _Choice(
                    label: '深色黑曜',
                    icon: Icons.dark_mode_outlined,
                    selected: settings.theme == AppThemeMode.dark,
                    onTap: () => _setTheme(AppThemeMode.dark),
                  ),
                  second: _Choice(
                    label: '浅色素纸',
                    icon: Icons.light_mode_outlined,
                    selected: settings.theme == AppThemeMode.light,
                    onTap: () => _setTheme(AppThemeMode.light),
                  ),
                ),
              ),
              _RowDivider(tokens: tokens),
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
              _RowDivider(tokens: tokens),
              _LabelRow(
                label: '基地微动画',
                tokens: tokens,
                trailing: GestureDetector(
                  onTap: () => _update(
                    (UserSettings current) => current.copyWith(
                      animationQuality:
                          current.animationQuality == AnimationQuality.high
                          ? AnimationQuality.low
                          : AnimationQuality.high,
                    ),
                  ),
                  child: Text(
                    settings.animationQuality == AnimationQuality.high
                        ? '开启 (高)'
                        : '节能 (关闭)',
                    style: AppTextStyles.mono(
                      size: 12,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 2. 专注规则
          const ModalSectionTitle(text: '专注规则'),
          const SizedBox(height: 8),
          _Group(
            tokens: tokens,
            children: <Widget>[
              _LabelRow(
                label: '换算档位',
                tokens: tokens,
                trailing: _SegmentedPair(
                  tokens: tokens,
                  first: _Choice(
                    label: '50m',
                    selected: settings.convertRate == ConvertRate.rate50,
                    onTap: () => _update(
                      (UserSettings current) =>
                          current.copyWith(convertRate: ConvertRate.rate50),
                    ),
                  ),
                  second: _Choice(
                    label: '100m',
                    selected: settings.convertRate == ConvertRate.rate100,
                    onTap: () => _update(
                      (UserSettings current) =>
                          current.copyWith(convertRate: ConvertRate.rate100),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _Choice(
                    label: '200m',
                    selected: settings.convertRate == ConvertRate.rate200,
                    tokens: tokens,
                    small: true,
                    onTap: () => _update(
                      (UserSettings current) =>
                          current.copyWith(convertRate: ConvertRate.rate200),
                    ),
                  ),
                ),
              ),
              _RowDivider(tokens: tokens),
              _LabelRow(
                label: '每日专注目标',
                tokens: tokens,
                trailing: Row(
                  children: <Widget>[
                    _StepButton(
                      tokens: tokens,
                      icon: Icons.remove,
                      onTap: () => _update(
                        (UserSettings current) => current.copyWith(
                          dailyGoalMinutes: (current.dailyGoalMinutes - 15)
                              .clamp(15, 240),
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
                    _StepButton(
                      tokens: tokens,
                      icon: Icons.add,
                      onTap: () => _update(
                        (UserSettings current) => current.copyWith(
                          dailyGoalMinutes: (current.dailyGoalMinutes + 15)
                              .clamp(15, 240),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _RowDivider(tokens: tokens),
              _LabelRow(
                label: '切出宽限期',
                tokens: tokens,
                trailing: Row(
                  children: <Widget>[
                    for (final int seconds in <int>[10, 20, 60, 0])
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: _Choice(
                          label: seconds == 0 ? '关' : '${seconds}s',
                          selected: settings.graceSeconds == seconds,
                          tokens: tokens,
                          small: true,
                          onTap: () => _update(
                            (UserSettings current) =>
                                current.copyWith(graceSeconds: seconds),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _RowDivider(tokens: tokens),
              _LabelRow(
                label: '分心宽限判定',
                tokens: tokens,
                trailing: _Switch(
                  tokens: tokens,
                  value: settings.focusModeSync,
                  onChanged: (bool value) => _update(
                    (UserSettings current) =>
                        current.copyWith(focusModeSync: value),
                  ),
                ),
              ),
              _RowDivider(tokens: tokens),
              _LabelRow(
                label: '专注时屏幕常亮',
                tokens: tokens,
                trailing: _Switch(
                  tokens: tokens,
                  value: settings.screenAlwaysOn,
                  onChanged: (bool value) => _update(
                    (UserSettings current) =>
                        current.copyWith(screenAlwaysOn: value),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. 账号与云同步
          const ModalSectionTitle(text: '账号与云同步'),
          const SizedBox(height: 8),
          _Group(
            tokens: tokens,
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.cloud_outlined, size: 17, color: tokens.inkMuted),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          settings.cloudSyncedEmail ?? '本地单机运行中',
                          style: AppTextStyles.sans(
                            size: 12,
                            weight: FontWeight.w500,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          settings.lastSyncedAt == null
                              ? '不登录不影响任何核心功能'
                              : '上次同步：${_timeLabel(settings.lastSyncedAt!)}',
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _update(
                      (UserSettings current) => current.cloudSyncedEmail == null
                          ? current.copyWith(
                              cloudSyncedEmail: 'walker@focustrail.app',
                              lastSyncedAt: DateTime.now()
                                  .toUtc()
                                  .toIso8601String(),
                            )
                          : current.copyWith(
                              clearCloudSyncedEmail: true,
                              clearLastSyncedAt: true,
                            ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Text(
                        settings.cloudSyncedEmail == null ? '演示登录' : '退出',
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w500,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 4. 数据与关于
          const ModalSectionTitle(text: '数据与关于'),
          const SizedBox(height: 8),
          _Group(
            tokens: tokens,
            children: <Widget>[
              _ActionRow(
                icon: Icons.download_outlined,
                label: '导出旅程记录 (JSON)',
                trailing: '分享',
                tokens: tokens,
                onTap: _exportJson,
              ),
              _RowDivider(tokens: tokens),
              _ActionRow(
                icon: Icons.replay,
                label: '重看首次引导页',
                trailing: '查看',
                tokens: tokens,
                onTap: _replayOnboarding,
              ),
              _RowDivider(tokens: tokens),
              _ActionRow(
                icon: Icons.restore,
                label: '恢复购买',
                trailing: '同步权益',
                tokens: tokens,
                onTap: _restorePurchases,
              ),
              _RowDivider(tokens: tokens),
              if (!_confirmReset)
                _ActionRow(
                  icon: Icons.restore_from_trash_outlined,
                  label: '重置 Demo 初始数据',
                  tokens: tokens,
                  muted: true,
                  onTap: () => setState(() {
                    _confirmReset = true;
                    _confirmClear = false;
                  }),
                )
              else
                _ConfirmRow(
                  tokens: tokens,
                  text: '确认重置为初始示例状态？',
                  confirmLabel: '确认',
                  onCancel: () => setState(() => _confirmReset = false),
                  onConfirm: _resetDemo,
                ),
              _RowDivider(tokens: tokens),
              if (!_confirmClear)
                _ActionRow(
                  icon: Icons.delete_outline,
                  label: '清空全部数据（空态走查）',
                  tokens: tokens,
                  muted: true,
                  onTap: () => setState(() {
                    _confirmClear = true;
                    _confirmReset = false;
                  }),
                )
              else
                _ConfirmRow(
                  tokens: tokens,
                  text: '确认清空全部旅程、日记与照片？',
                  confirmLabel: '清空',
                  onCancel: () => setState(() => _confirmClear = false),
                  onConfirm: _clearAll,
                ),
            ],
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

  Future<void> _exportJson() async {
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
      if (mounted) _toast('已导出专注与旅程数据 (JSON)');
    } catch (error) {
      if (mounted) _toast('导出失败：$error');
    }
  }

  Future<void> _replayOnboarding() async {
    _close();
    await ref.read(focusStoreProvider).setHasSeenOnboarding(false);
  }

  Future<void> _restorePurchases() async {
    final int count = await ref.read(focusStoreProvider).restorePurchases();
    if (mounted) _toast('已验证 $count 条已解锁路线权益');
  }

  Future<void> _resetDemo() async {
    setState(() => _confirmReset = false);
    await ref.read(focusStoreProvider).resetDemoData();
    if (mounted) _toast('已重置为初始 Demo 数据');
  }

  Future<void> _clearAll() async {
    setState(() => _confirmClear = false);
    await ref.read(focusStoreProvider).clearAllData();
    if (mounted) _toast('已清空全部数据');
  }

  void _toast(String message) => setState(() => _notice = message);

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<SettingsOverlay>();
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.tokens,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final DesignTokens tokens;
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(children: children),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: tokens.hairline);
}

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

class _SegmentedPair extends StatelessWidget {
  const _SegmentedPair({
    required this.tokens,
    required this.first,
    required this.second,
  });

  final DesignTokens tokens;
  final _Choice first;
  final _Choice second;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          _Choice(
            label: first.label,
            icon: first.icon,
            selected: first.selected,
            tokens: tokens,
            onTap: first.onTap,
            small: true,
          ),
          Container(width: 1, height: 30, color: tokens.hairline),
          _Choice(
            label: second.label,
            icon: second.icon,
            selected: second.selected,
            tokens: tokens,
            onTap: second.onTap,
            small: true,
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    this.tokens,
    this.onTap,
    this.icon,
    this.small = false,
  });

  final String label;
  final bool selected;
  final DesignTokens? tokens;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final DesignTokens t = tokens ?? context.tokens;
    final Widget content = Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 10 : 12, vertical: 7),
      color: selected ? t.ctaBg : Colors.transparent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: selected ? t.ctaInk : t.inkMuted),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.sans(
              size: 11,
              weight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? t.ctaInk : t.inkMuted,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.tokens,
    required this.icon,
    required this.onTap,
  });

  final DesignTokens tokens;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokens.hairline),
        ),
        child: Icon(icon, size: 14, color: tokens.inkSecondary),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.tokens,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 42,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? tokens.ctaBg : tokens.bgElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.hairline),
        ),
        child: Align(
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: value ? tokens.ctaInk : tokens.inkMuted,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.tokens,
    required this.onTap,
    this.trailing,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final String? trailing;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 16, color: tokens.inkMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.sans(
                  size: 12,
                  color: muted ? tokens.inkMuted : tokens.inkPrimary,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({
    required this.tokens,
    required this.text,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final DesignTokens tokens;
  final String text;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
            ),
          ),
          GestureDetector(
            onTap: onCancel,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: tokens.hairline),
              ),
              child: Text(
                '取消',
                style: AppTextStyles.sans(size: 11, color: tokens.inkSecondary),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onConfirm,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: tokens.ctaBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                confirmLabel,
                style: AppTextStyles.sans(size: 11, color: tokens.ctaInk),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
