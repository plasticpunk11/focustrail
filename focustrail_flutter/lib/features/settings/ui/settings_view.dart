import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/services/notification_permission.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../domain/models/user_settings.dart';
import '../../../shared/painting/export.dart';
import '../controller/settings_controller.dart';

/// 设置（视觉对齐 design-demo `renderSettings` 的 st-* 体系）。
///
/// 页面骨架、卡片、行、开关、步进器、主题预览卡均为本页自建组件，
/// 只依赖 DesignTokens / AppTextStyles，保持黑白灰精装观感；
/// 持久化动作仍由 [SettingsActions] 收口，纯数据绑定以现有模型为准。
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  SettingsActions get _actions => ref.read(settingsActionsProvider);
  bool _exporting = false;
  bool _restoring = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;

    if (settings == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 24)),
      );
    }

    final String accountText = settings.cloudSyncedEmail != null
        ? '演示账号已连接 · 上次同步 ${settings.lastSyncedAt == null ? '刚刚' : _timeLabel(settings.lastSyncedAt!)}'
        : '本地模式 · 数据仅保存在此设备';

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: <Widget>[
                _StHeader(tokens: tokens, onBack: _close),
                Expanded(
                  child: ListView(
                    key: const Key('settings-scroll'),
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 40),
                    children: <Widget>[
                      _StProfile(
                        tokens: tokens,
                        nickname: settings.nickname,
                        accountText: accountText,
                        cloudConnected: settings.cloudSyncedEmail != null,
                        onSync: () => _toggleCloudSync(settings),
                      ),
                      _StSection(
                        label: '专注',
                        meta: 'FOCUS',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.target,
                              title: '每日专注目标',
                              subtitle: '按自己的节奏积累',
                              trailing: _StStepper(
                                tokens: tokens,
                                value: '${settings.dailyGoalMinutes} 分',
                                onDecrement: settings.dailyGoalMinutes <= 15
                                    ? null
                                    : () => _update(
                                        (UserSettings c) => c.copyWith(
                                          dailyGoalMinutes:
                                              (c.dailyGoalMinutes - 15).clamp(
                                                15,
                                                240,
                                              ),
                                        ),
                                      ),
                                onIncrement: settings.dailyGoalMinutes >= 240
                                    ? null
                                    : () => _update(
                                        (UserSettings c) => c.copyWith(
                                          dailyGoalMinutes:
                                              (c.dailyGoalMinutes + 15).clamp(
                                                15,
                                                240,
                                              ),
                                        ),
                                      ),
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.timer,
                              title: '切出宽限期',
                              subtitle: '超过等待时间后记为一次分心',
                            ),
                            _StSubBlock(
                              child: _StSeg<int>(
                                tokens: tokens,
                                value: settings.graceSeconds,
                                onChanged: (int seconds) => _update(
                                  (UserSettings c) =>
                                      c.copyWith(graceSeconds: seconds),
                                ),
                                options: const <int, String>{
                                  10: '10 秒',
                                  20: '20 秒',
                                  60: '60 秒',
                                  0: '关闭',
                                },
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.shield,
                              title: '分心监测',
                              subtitle: '切出应用时温和提醒并记录',
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: '分心监测',
                                value: settings.focusModeSync,
                                onChanged: (bool v) => _update(
                                  (UserSettings c) =>
                                      c.copyWith(focusModeSync: v),
                                ),
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.smartphone,
                              title: '专注时屏幕常亮',
                              subtitle: '避免计时过程中自动息屏',
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: '专注时屏幕常亮',
                                value: settings.screenAlwaysOn,
                                onChanged: (bool v) => _update(
                                  (UserSettings c) =>
                                      c.copyWith(screenAlwaysOn: v),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: '课表与提醒',
                        meta: 'SCHEDULE',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.calendar,
                              title: '课表提醒',
                              subtitle: '到点轻提醒；专注中 / 当天已出发不打扰',
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: '课表提醒',
                                value: settings.scheduleEnabled,
                                onChanged: (bool value) async {
                                  if (!value) {
                                    await _update(
                                      (UserSettings c) =>
                                          c.copyWith(scheduleEnabled: false),
                                    );
                                    return;
                                  }
                                  final NotificationPermissionStatus status =
                                      await ref
                                          .read(
                                            notificationPermissionRequesterProvider,
                                          )
                                          .request();
                                  if (!mounted) return;
                                  await _update(
                                    (UserSettings c) => c.copyWith(
                                      scheduleEnabled:
                                          status !=
                                          NotificationPermissionStatus.denied,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: '外观与体验',
                        meta: 'APPEARANCE',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.sun,
                              title: '主题',
                              subtitle: '选择更适合当前环境的显示方式',
                            ),
                            _StSubBlock(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _StThemeCard(
                                      tokens: tokens,
                                      label: '浅色素纸',
                                      dark: false,
                                      selected:
                                          settings.theme == AppThemeMode.light,
                                      onTap: () => _setTheme(AppThemeMode.light),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StThemeCard(
                                      tokens: tokens,
                                      label: '深色山夜',
                                      dark: true,
                                      selected:
                                          settings.theme == AppThemeMode.dark,
                                      onTap: () => _setTheme(AppThemeMode.dark),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.map,
                              title: '地图底图',
                              subtitle: 'OpenFreeMap Liberty 标准路网',
                              trailing: Text(
                                '随主题',
                                style: AppTextStyles.sans(
                                  size: 12,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.sparkles,
                              title: '基地微动画',
                              subtitle: '关闭后可减少动态效果与耗电',
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: '基地微动画',
                                value:
                                    settings.animationQuality ==
                                    AnimationQuality.high,
                                onChanged: (bool v) => _update(
                                  (UserSettings c) => c.copyWith(
                                    animationQuality: v
                                        ? AnimationQuality.high
                                        : AnimationQuality.low,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: '数据与支持',
                        meta: 'DATA',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.download,
                              title: '导出设置与记录',
                              subtitle: '生成 JSON 文件，保留专注与旅程数据',
                              trailingLabel: _exporting ? '导出中' : '导出',
                              busy: _exporting,
                              onTap: _exporting ? null : _exportJson,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.refreshCw,
                              title: '恢复购买',
                              subtitle: '重新验证已解锁的路线权益',
                              trailingLabel: _restoring ? '验证中' : '同步',
                              busy: _restoring,
                              onTap: _restoring ? null : _restorePurchases,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.undo2,
                              title: '重看首次引导',
                              subtitle: '重新了解专注与旅程的基本用法',
                              trailingLabel: '查看',
                              onTap: _replayOnboarding,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.info,
                              title: '关于与隐私',
                              subtitle: '查看数据存储与隐私说明',
                              trailingLabel: '了解',
                              onTap: _showPrivacy,
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: '危险操作',
                        meta: 'DEMO ONLY',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          danger: true,
                          children: <Widget>[
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.rotateCcw,
                              title: '重置 Demo 数据',
                              subtitle: '恢复初始示例状态，当前改动将被覆盖',
                              destructive: true,
                              onTap: _resetDemo,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.trash2,
                              title: '清空全部数据',
                              subtitle: '删除旅程、日记、照片与专注记录',
                              destructive: true,
                              onTap: _clearAll,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: _StFooter(tokens: tokens),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _timeLabel(String iso) {
    final DateTime? value = DateTime.tryParse(iso)?.toLocal();
    if (value == null) return iso;
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _update(UserSettings Function(UserSettings current) transform) =>
      _actions.update(transform);

  Future<void> _setTheme(AppThemeMode theme) async {
    await _actions.setTheme(theme);
    _toast(theme == AppThemeMode.dark ? '已选择深色山夜主题' : '已选择浅色素纸主题');
  }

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
    _toast('已连接演示云同步');
  }

  void _showPrivacy() {
    _toast('不采集位置信息，数据默认仅存本设备；连接云同步后演示数据才标记为已同步');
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
    await _actions.replayOnboarding();
  }

  Future<void> _restorePurchases() async {
    setState(() => _restoring = true);
    try {
      final int count = await _actions.restorePurchases();
      _toast('已验证 $count 条已解锁路线权益');
    } catch (error) {
      _toast('恢复购买失败：$error', destructive: true);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _resetDemo() async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '重置 Demo 数据',
      message: '确认重置为初始示例状态？当前所有改动将被覆盖。',
      confirmLabel: '确认',
    );
    if (!confirmed || !mounted) return;
    await _actions.resetDemoData();
    _toast('已重置为初始 Demo 数据');
  }

  Future<void> _clearAll() async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '清空全部数据',
      message: '确认清空全部旅程、日记与照片？',
      confirmLabel: '清空',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _actions.clearAllData();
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

/// 顶部标题区：返回圆钮 + kicker/大标题 + 「本地优先」徽章。
class _StHeader extends StatelessWidget {
  const _StHeader({required this.tokens, required this.onBack});

  final DesignTokens tokens;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const Key('settings-back'),
            icon: LucideIcons.chevronLeft,
            label: '返回',
            variant: AppIconButtonVariant.outline,
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '偏好与账户',
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '设置',
                  style: AppTextStyles.sans(
                    size: 30,
                    weight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -1,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          _LocalFirstBadge(tokens: tokens),
        ],
      ),
    );
  }
}

class _LocalFirstBadge extends StatelessWidget {
  const _LocalFirstBadge({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(LucideIcons.shieldCheck, size: 13, color: tokens.inkPrimary),
          const SizedBox(width: 5),
          Text(
            '本地优先',
            style: AppTextStyles.sans(
              size: 11,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 用户资料卡：头像 + 昵称 + 账号状态 + 连接同步。
class _StProfile extends StatelessWidget {
  const _StProfile({
    required this.tokens,
    required this.nickname,
    required this.accountText,
    required this.cloudConnected,
    required this.onSync,
  });

  final DesignTokens tokens;
  final String nickname;
  final String accountText;
  final bool cloudConnected;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final String initial = nickname.isEmpty ? '山' : nickname.characters.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0B0B0C).withValues(alpha: 0.025),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              initial,
              style: AppTextStyles.sans(
                size: 18,
                weight: FontWeight.w700,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  nickname,
                  style: AppTextStyles.sans(
                    size: 15,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  accountText,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.45,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StSyncButton(
            tokens: tokens,
            connected: cloudConnected,
            onTap: onSync,
          ),
        ],
      ),
    );
  }
}

class _StSyncButton extends StatelessWidget {
  const _StSyncButton({
    required this.tokens,
    required this.connected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final bool connected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: connected ? '断开同步' : '连接同步',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: tokens.hairline),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            connected ? '断开同步' : '连接同步',
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 分组：标题 + 右侧 mono meta + 卡片内容。
class _StSection extends StatelessWidget {
  const _StSection({
    required this.label,
    required this.meta,
    required this.child,
    required this.tokens,
  });

  final String label;
  final String meta;
  final Widget child;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      label,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ),
                Text(
                  meta,
                  style: AppTextStyles.mono(
                    size: 10,
                    letterSpacing: 1.2,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 卡片容器：圆角 + 描边；子项之间自动插入分隔线。
class _StCard extends StatelessWidget {
  const _StCard({
    required this.children,
    required this.tokens,
    this.danger = false,
  });

  final List<Widget> children;
  final DesignTokens tokens;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i += 1) {
      rows.add(children[i]);
      if (i != children.length - 1) {
        rows.add(Container(height: 1, color: tokens.hairline));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: danger
              ? const Color(0xFFC42B32).withValues(alpha: 0.22)
              : tokens.hairline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}

/// 展示行：圆角图标块 + 标题/副标题 + 右侧 trailing。
class _StRow extends StatelessWidget {
  const _StRow({
    required this.tokens,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final DesignTokens tokens;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: <Widget>[
            _StRowIcon(tokens: tokens, icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.4,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// 可点击行：展示 + 点击反馈 + 键盘回车。
class _StAction extends StatefulWidget {
  const _StAction({
    required this.tokens,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingLabel,
    this.busy = false,
    this.destructive = false,
    this.onTap,
  });

  final DesignTokens tokens;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingLabel;
  final bool busy;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  State<_StAction> createState() => _StActionState();
}

class _StActionState extends State<_StAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = widget.tokens;
    final Color titleColor = widget.destructive
        ? const Color(0xFFC42B32)
        : tokens.inkPrimary;
    final bool actionable = widget.onTap != null;

    final Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      color: _pressed && actionable
          ? tokens.hairline
          : const Color(0x00000000),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              _StRowIcon(tokens: tokens, icon: widget.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: AppTextStyles.sans(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    if (widget.subtitle != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.4,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.busy)
                const AppSpinner(size: 14)
              else if (widget.trailingLabel != null)
                Text(
                  widget.trailingLabel!,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
            ],
          ),
        ),
      ),
    );

    if (!actionable) {
      return Semantics(
        enabled: false,
        child: content,
      );
    }
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: content,
      ),
    );
  }
}

class _StRowIcon extends StatelessWidget {
  const _StRowIcon({required this.tokens, required this.icon});

  final DesignTokens tokens;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 18, color: tokens.inkPrimary),
    );
  }
}

/// 子区块：行内下方带内边距的控件（如分段、主题卡）。
class _StSubBlock extends StatelessWidget {
  const _StSubBlock({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: child,
    );
  }
}

/// 步进器：减 / 值 / 加。
class _StStepper extends StatelessWidget {
  const _StStepper({
    required this.tokens,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final DesignTokens tokens;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: tokens.hairline),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepperButton(
            key: const Key('settings-goal-decrement'),
            tokens: tokens,
            icon: LucideIcons.minus,
            label: '减少',
            onTap: onDecrement,
          ),          Container(
            constraints: const BoxConstraints(minWidth: 58),
            alignment: Alignment.center,
            child: Text(
              value,
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          _StepperButton(
            key: const Key('settings-goal-increment'),
            tokens: tokens,
            icon: LucideIcons.plus,
            label: '增加',
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    super.key,
    required this.tokens,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final DesignTokens tokens;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 15,
            color: enabled
                ? tokens.inkPrimary
                : tokens.inkMuted.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

/// 分段选择（等分 2–4 项）。
class _StSeg<T extends Object> extends StatelessWidget {
  const _StSeg({
    required this.tokens,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          for (final MapEntry<T, String> entry in options.entries)
            Expanded(
              child: _StSegItem(
                tokens: tokens,
                label: entry.value,
                selected: entry.key == value,
                onTap: () => onChanged(entry.key),
              ),
            ),
        ],
      ),
    );
  }
}

class _StSegItem extends StatelessWidget {
  const _StSegItem({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF0B0B0C).withValues(alpha: 0.06),
                      blurRadius: 7,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? tokens.inkPrimary : tokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// 自建开关：46×27 胶囊 + 圆点。
class _StSwitch extends StatelessWidget {
  const _StSwitch({
    required this.tokens,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = value ? tokens.ctaBg : tokens.bgElevated;
    final Color knobColor = value ? tokens.ctaInk : tokens.bgSurface;
    return Semantics(
      toggled: value,
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 27,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: value ? const Color(0x00000000) : tokens.hairline,
            ),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                color: knobColor,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 主题预览卡：缩略版式示意 + 名称 + 选中勾。
class _StThemeCard extends StatelessWidget {
  const _StThemeCard({
    required this.tokens,
    required this.label,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color previewBg = dark
        ? const Color(0xFF171717)
        : const Color(0xFFF4F4F2);
    final Color barStrong = dark
        ? const Color(0xFF777777)
        : const Color(0xFFB9B9B5);
    final Color barMid = dark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFD7D7D4);
    final Color barSoft = dark
        ? const Color(0xFF262626)
        : const Color(0xFFECECEA);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: selected
                ? tokens.bgElevated.withValues(alpha: 0.8)
                : tokens.bgElevated.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? tokens.inkPrimary : tokens.hairline,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 62,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: const Color(0xFF0B0B0C).withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: barStrong,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barMid,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            flex: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barSoft,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(LucideIcons.check, size: 15, color: tokens.inkPrimary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StFooter extends StatelessWidget {
  const _StFooter({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
        children: <InlineSpan>[
          TextSpan(
            text: 'FocusTrail Demo v1.2  ',
            style: AppTextStyles.sans(
              size: 10,
              weight: FontWeight.w600,
              color: tokens.inkSecondary,
            ),
          ),
          const TextSpan(text: '纯净无社交 · 隐私零位置采集'),
        ],
      ),
    );
  }
}
