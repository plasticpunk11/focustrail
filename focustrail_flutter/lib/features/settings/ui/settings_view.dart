import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/services/notification_permission.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../controller/settings_controller.dart';
import '../../../core/theme/layout.dart';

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;

    if (settings == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 24)),
      );
    }

    final String accountText = settings.cloudSyncedEmail != null
        ? l10n.settingsAccountDemoConnected(
            settings.lastSyncedAt == null
                ? l10n.settingsAccountJustNow
                : _timeLabel(settings.lastSyncedAt!),
          )
        : l10n.settingsAccountLocalOnly;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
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
                        nickname: displayNickname(l10n, settings.nickname),
                        accountText: accountText,
                        cloudConnected: settings.cloudSyncedEmail != null,
                        onSync: () => _toggleCloudSync(settings),
                      ),
                      _StSection(
                        label: l10n.settingsSectionFocus,
                        meta: 'FOCUS',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.target,
                              title: l10n.settingsDailyGoalTitle,
                              subtitle: l10n.settingsDailyGoalSubtitle,
                              trailing: _StStepper(
                                tokens: tokens,
                                value: l10n.settingsDailyGoalValue(
                                  settings.dailyGoalMinutes,
                                ),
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
                              title: l10n.settingsGraceTitle,
                              subtitle: l10n.settingsGraceSubtitle,
                            ),
                            _StSubBlock(
                              child: _StSeg<int>(
                                tokens: tokens,
                                value: settings.graceSeconds,
                                onChanged: (int seconds) => _update(
                                  (UserSettings c) =>
                                      c.copyWith(graceSeconds: seconds),
                                ),
                                options: <int, String>{
                                  10: l10n.settingsGraceSeconds(10),
                                  20: l10n.settingsGraceSeconds(20),
                                  60: l10n.settingsGraceSeconds(60),
                                  0: l10n.settingsGraceOff,
                                },
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.shield,
                              title: l10n.settingsDistractionTitle,
                              subtitle: l10n.settingsDistractionSubtitle,
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: l10n.settingsDistractionTitle,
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
                              title: l10n.settingsScreenOnTitle,
                              subtitle: l10n.settingsScreenOnSubtitle,
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: l10n.settingsScreenOnTitle,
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
                        label: l10n.settingsSectionSchedule,
                        meta: 'SCHEDULE',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.calendar,
                              title: l10n.settingsReminderTitle,
                              subtitle: l10n.settingsReminderSubtitle,
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: l10n.settingsReminderTitle,
                                value: settings.scheduleEnabled,
                                onChanged: (bool value) async {
                                  if (!value) {
                                    await _update(
                                      (UserSettings c) =>
                                          c.copyWith(scheduleEnabled: false),
                                    );
                                    return;
                                  }
                                  final NotificationPermissionStatus
                                  status = await ref
                                      .read(
                                        notificationPermissionRequesterProvider,
                                      )
                                      .request();
                                  if (!mounted) return;
                                  // 权限三分支：只有 granted 才是真的开启；
                                  // denied / unsupported 都回落 false 并提示，
                                  // 不能静默把开关拨回去（A3-settings-02）。
                                  final bool granted =
                                      status ==
                                      NotificationPermissionStatus.granted;
                                  await _update(
                                    (UserSettings c) =>
                                        c.copyWith(scheduleEnabled: granted),
                                  );
                                  if (!granted && mounted) {
                                    _toast(
                                      AppLocalizations.of(
                                        context,
                                      ).settingsReminderPermissionDenied,
                                      destructive: true,
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: l10n.settingsSectionAppearance,
                        meta: 'APPEARANCE',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.languages,
                              title: l10n.settingsLanguage,
                              subtitle: l10n.settingsLanguageSubtitle,
                              trailingLabel: _languageLabel(
                                l10n,
                                settings.locale,
                              ),
                              onTap: () => _pickLanguage(),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.sun,
                              title: l10n.settingsThemeTitle,
                              subtitle: l10n.settingsThemeSubtitle,
                            ),
                            _StSubBlock(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _StThemeCard(
                                      tokens: tokens,
                                      label: l10n.settingsThemeLight,
                                      dark: false,
                                      selected:
                                          settings.theme == AppThemeMode.light,
                                      onTap: () =>
                                          _setTheme(AppThemeMode.light),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StThemeCard(
                                      tokens: tokens,
                                      label: l10n.settingsThemeDark,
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
                              title: l10n.settingsMapTitle,
                              subtitle: l10n.settingsMapSubtitle,
                              trailing: Text(
                                l10n.settingsMapFollowTheme,
                                style: AppTextStyles.sans(
                                  size: 12,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ),
                            _StRow(
                              tokens: tokens,
                              icon: LucideIcons.sparkles,
                              title: l10n.settingsAnimationTitle,
                              subtitle: l10n.settingsAnimationSubtitle,
                              trailing: _StSwitch(
                                tokens: tokens,
                                label: l10n.settingsAnimationTitle,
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
                        label: l10n.settingsSectionData,
                        meta: 'DATA',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          children: <Widget>[
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.download,
                              title: l10n.settingsExportTitle,
                              subtitle: l10n.settingsExportSubtitle,
                              trailingLabel: _exporting
                                  ? l10n.settingsExportBusy
                                  : l10n.settingsExportAction,
                              busy: _exporting,
                              onTap: _exporting ? null : _exportJson,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.refreshCw,
                              title: l10n.settingsRestoreTitle,
                              subtitle: l10n.settingsRestoreSubtitle,
                              trailingLabel: _restoring
                                  ? l10n.settingsRestoreBusy
                                  : l10n.settingsRestoreAction,
                              busy: _restoring,
                              onTap: _restoring ? null : _restorePurchases,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.undo2,
                              title: l10n.settingsReplayTitle,
                              subtitle: l10n.settingsReplaySubtitle,
                              trailingLabel: l10n.settingsViewAction,
                              onTap: _replayOnboarding,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.info,
                              title: l10n.settingsPrivacyTitle,
                              subtitle: l10n.settingsPrivacySubtitle,
                              trailingLabel: l10n.settingsPrivacyAction,
                              onTap: _showPrivacy,
                            ),
                          ],
                        ),
                      ),
                      _StSection(
                        label: l10n.settingsSectionDanger,
                        meta: 'DEMO ONLY',
                        tokens: tokens,
                        child: _StCard(
                          tokens: tokens,
                          danger: true,
                          children: <Widget>[
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.rotateCcw,
                              title: l10n.settingsResetDemoTitle,
                              subtitle: l10n.settingsResetDemoSubtitle,
                              destructive: true,
                              onTap: _resetDemo,
                            ),
                            _StAction(
                              tokens: tokens,
                              icon: LucideIcons.trash2,
                              title: l10n.settingsClearAllTitle,
                              subtitle: l10n.settingsClearAllSubtitle,
                              destructive: true,
                              onTap: _clearAll,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(child: _StFooter(tokens: tokens)),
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

  /// 同步时间：当天只给 HH:mm，跨天补日期，避免「昨天 14:30」显示成今天。
  String _timeLabel(String iso) {
    final DateTime? value = DateTime.tryParse(iso)?.toLocal();
    if (value == null) return iso;
    String two(int v) => v.toString().padLeft(2, '0');
    final String time = '${two(value.hour)}:${two(value.minute)}';
    final DateTime now = DateTime.now();
    final bool sameDay =
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
    if (sameDay) return time;
    // 与语言无关的日期口径（A3-settings-03）。
    return '${two(value.month)}-${two(value.day)} $time';
  }

  Future<void> _update(UserSettings Function(UserSettings current) transform) =>
      _actions.update(transform);

  Future<void> _setTheme(AppThemeMode theme) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await _actions.setTheme(theme);
    _toast(
      theme == AppThemeMode.dark
          ? l10n.settingsThemeSelectedDark
          : l10n.settingsThemeSelectedLight,
    );
  }

  String _languageLabel(AppLocalizations l10n, AppLocalePref pref) =>
      switch (pref) {
        AppLocalePref.system => l10n.settingsLanguageSystem,
        AppLocalePref.zh => l10n.settingsLanguageZh,
        AppLocalePref.en => l10n.settingsLanguageEn,
        AppLocalePref.ja => l10n.settingsLanguageJa,
        AppLocalePref.zhHant => l10n.settingsLanguageZhHant,
      };

  Future<void> _pickLanguage() async {
    final AppLocalePref current =
        ref.read(settingsProvider).valueOrNull?.locale ?? AppLocalePref.system;
    await showAppSheet<void>(
      context,
      builder: (BuildContext sheetContext) => _LanguageSheet(
        current: current,
        onSelected: (AppLocalePref pref) async {
          Navigator.of(sheetContext).pop();
          await _update(
            (UserSettings settings) => settings.copyWith(locale: pref),
          );
        },
      ),
    );
  }

  Future<void> _toggleCloudSync(UserSettings settings) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (settings.cloudSyncedEmail != null) {
      final bool confirmed = await showAppConfirm(
        context: context,
        title: l10n.settingsSignOutTitle,
        message: l10n.settingsSignOutMessage,
        confirmLabel: l10n.settingsSignOutConfirm,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
      await _update(
        (UserSettings current) => current.copyWith(
          clearCloudSyncedEmail: true,
          clearLastSyncedAt: true,
        ),
      );
      _toast(l10n.settingsSignOutDone);
      return;
    }
    await _update(
      (UserSettings current) => current.copyWith(
        cloudSyncedEmail: 'walker@focustrail.app',
        lastSyncedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    _toast(l10n.settingsSyncConnected);
  }

  void _showPrivacy() {
    _toast(AppLocalizations.of(context).settingsPrivacyToast);
  }

  Future<void> _exportJson() async {
    setState(() => _exporting = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      // 全部集合读取「流的最新值」而不是内存缓存：冷启动直达设置页时缓存
      // 可能未就绪，导出空数组会产出看似成功的坏备份（A3-settings-01）。
      final List<Trek> treks = await ref.read(treksProvider.future);
      final List<FocusSession> sessions = await ref.read(
        sessionsProvider.future,
      );
      final List<JournalEntry> journals = await ref.read(
        journalEntriesProvider.future,
      );
      final List<TripPhoto> photos = await ref.read(tripPhotosProvider.future);
      final List<UnlockedEncounter> encounters = await ref.read(
        unlockedEncountersProvider.future,
      );
      final List<FocusTag> tags = await ref.read(focusTagsProvider.future);
      final List<PlanItem> planItems = await ref.read(planItemsProvider.future);
      final List<PlanOccurrenceOverride> planOverrides = await ref.read(
        planOccurrenceOverridesProvider.future,
      );
      final UserSettings settings = await ref.read(settingsProvider.future);
      final AppStateData appState = await ref.read(appStateProvider.future);
      final Set<String> souvenirIds = await ref.read(
        souvenirIdsProvider.future,
      );
      final Set<String> unlockedRouteIds = await ref.read(
        unlockedRouteIdsProvider.future,
      );
      final DateTime now = DateTime.now();

      final Map<String, Object?> payload = <String, Object?>{
        // 没有版本号的导出无法判断兼容性（A3-settings-05）。
        'schemaVersion': 1,
        'appVersion': const String.fromEnvironment(
          'FLUTTER_BUILD_NAME',
          defaultValue: 'dev',
        ),
        'exportedAt': now.toUtc().toIso8601String(),
        'settings': settings.toJson(),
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
        'planItems': planItems.map((PlanItem item) => item.toJson()).toList(),
        'planOccurrenceOverrides': planOverrides
            .map((PlanOccurrenceOverride o) => o.toJson())
            .toList(),
        'souvenirIds': souvenirIds.toList(),
        'unlockedRouteIds': unlockedRouteIds.toList(),
      };

      await shareText(
        const JsonEncoder.withIndent('  ').convert(payload),
        subject:
            'focustrail-export-'
            '${now.year}-${now.month.toString().padLeft(2, '0')}-'
            '${now.day.toString().padLeft(2, '0')}.json',
      );
      _toast(l10n.settingsExportDone);
    } catch (error) {
      _toast(l10n.settingsExportFailed('$error'), destructive: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _replayOnboarding() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 重播会打断当前使用（并可能触发引导完成动作），与同列表的危险操作
    // 一样先确认（A3-onboard-03）。
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.settingsReplayConfirmTitle,
      message: l10n.settingsReplayConfirmMessage,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) return;
    _close();
    await _actions.replayOnboarding();
  }

  Future<void> _restorePurchases() async {
    setState(() => _restoring = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final int count = await _actions.restorePurchases();
      _toast(l10n.settingsRestoreDone(count));
    } catch (error) {
      _toast(l10n.settingsRestoreFailed('$error'), destructive: true);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _resetDemo() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.settingsResetDemoTitle,
      message: l10n.settingsResetDemoMessage,
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed || !mounted) return;
    await _actions.resetDemoData();
    _toast(l10n.settingsResetDemoDone);
  }

  Future<void> _clearAll() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.settingsClearAllTitle,
      message: l10n.settingsClearAllMessage,
      confirmLabel: l10n.settingsClearAllConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _actions.clearAllData();
    _toast(l10n.settingsClearAllDone);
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const Key('settings-back'),
            icon: LucideIcons.chevronLeft,
            label: l10n.commonBack,
            variant: AppIconButtonVariant.outline,
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.settingsHeaderKicker,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.settingsTitle,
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
            AppLocalizations.of(context).settingsLocalFirst,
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
    final String initial = nickname.characters.first;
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
    final String label = connected
        ? AppLocalizations.of(context).settingsSyncDisconnect
        : AppLocalizations.of(context).settingsSyncConnect;
    return Semantics(
      button: true,
      label: label,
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
            label,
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
      color: _pressed && actionable ? tokens.hairline : const Color(0x00000000),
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
      return Semantics(enabled: false, child: content);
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
            label: l10n.settingsDecrease,
            onTap: onDecrement,
          ),
          Container(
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
            label: l10n.settingsIncrease,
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
          TextSpan(text: AppLocalizations.of(context).settingsFooterTagline),
        ],
      ),
    );
  }
}

/// 语言选择 Sheet：跟随系统 + 四种语言，选中即生效。
class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({required this.current, required this.onSelected});

  final AppLocalePref current;
  final ValueChanged<AppLocalePref> onSelected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    String label(AppLocalePref pref) => switch (pref) {
      AppLocalePref.system => l10n.settingsLanguageSystem,
      AppLocalePref.zh => l10n.settingsLanguageZh,
      AppLocalePref.en => l10n.settingsLanguageEn,
      AppLocalePref.ja => l10n.settingsLanguageJa,
      AppLocalePref.zhHant => l10n.settingsLanguageZhHant,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.settingsLanguage,
            style: AppTextStyles.sans(
              size: 16,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        for (final AppLocalePref pref in AppLocalePref.values)
          _StAction(
            tokens: tokens,
            icon: pref == current ? LucideIcons.check : LucideIcons.languages,
            title: label(pref),
            subtitle: pref == AppLocalePref.system
                ? l10n.settingsLanguageFollowSystemHint
                : null,
            onTap: () => onSelected(pref),
          ),
      ],
    );
  }
}
