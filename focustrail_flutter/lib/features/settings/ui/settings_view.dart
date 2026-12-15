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
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../controller/settings_controller.dart';
import 'widgets/settings_controls.dart';
import 'widgets/settings_footer.dart';
import 'widgets/settings_header.dart';
import 'widgets/settings_language_sheet.dart';
import 'widgets/settings_profile_card.dart';
import 'widgets/settings_rows.dart';
import 'widgets/settings_section_card.dart';

/// 设置（视觉对齐 design-demo `renderSettings` 的 st-* 体系）。
///
/// 页面骨架、卡片、行、开关、步进器、主题预览卡拆在 `ui/widgets/`
/// （SettingsHeader / SettingsSection / SettingsCard / SettingsRow 等），
/// 只依赖 DesignTokens / AppTextStyles，保持黑白灰精装观感；
/// 持久化与导出动作由 [SettingsActions] 收口，view 只保留展示、
/// 本地瞬态（导出中 / 恢复中）与确认弹层编排。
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
                SettingsHeader(tokens: tokens, onBack: _close),
                Expanded(
                  child: ListView(
                    key: const Key('settings-scroll'),
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 40),
                    children: <Widget>[
                      SettingsProfileCard(
                        tokens: tokens,
                        nickname: displayNickname(l10n, settings.nickname),
                        accountText: accountText,
                        cloudConnected: settings.cloudSyncedEmail != null,
                        onSync: () => _toggleCloudSync(settings),
                      ),
                      SettingsSection(
                        label: l10n.settingsSectionFocus,
                        meta: 'FOCUS',
                        tokens: tokens,
                        child: SettingsCard(
                          tokens: tokens,
                          children: <Widget>[
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.target,
                              title: l10n.settingsDailyGoalTitle,
                              subtitle: l10n.settingsDailyGoalSubtitle,
                              trailing: SettingsStepper(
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
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.timer,
                              title: l10n.settingsGraceTitle,
                              subtitle: l10n.settingsGraceSubtitle,
                            ),
                            SettingsSubBlock(
                              child: SettingsSegmented<int>(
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
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.shield,
                              title: l10n.settingsDistractionTitle,
                              subtitle: l10n.settingsDistractionSubtitle,
                              trailing: SettingsSwitch(
                                tokens: tokens,
                                label: l10n.settingsDistractionTitle,
                                value: settings.focusModeSync,
                                onChanged: (bool v) => _update(
                                  (UserSettings c) =>
                                      c.copyWith(focusModeSync: v),
                                ),
                              ),
                            ),
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.smartphone,
                              title: l10n.settingsScreenOnTitle,
                              subtitle: l10n.settingsScreenOnSubtitle,
                              trailing: SettingsSwitch(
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
                      SettingsSection(
                        label: l10n.settingsSectionSchedule,
                        meta: 'SCHEDULE',
                        tokens: tokens,
                        child: SettingsCard(
                          tokens: tokens,
                          children: <Widget>[
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.calendar,
                              title: l10n.settingsReminderTitle,
                              subtitle: l10n.settingsReminderSubtitle,
                              trailing: SettingsSwitch(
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
                                  // 文案在 await 之前取好：
                                  // 后续分支不再跨异步边界读 context。
                                  final String deniedText =
                                      l10n.settingsReminderPermissionDenied;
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
                                  if (!mounted) return;
                                  if (!granted) {
                                    _toast(deniedText, destructive: true);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      SettingsSection(
                        label: l10n.settingsSectionAppearance,
                        meta: 'APPEARANCE',
                        tokens: tokens,
                        child: SettingsCard(
                          tokens: tokens,
                          children: <Widget>[
                            SettingsActionRow(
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
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.sun,
                              title: l10n.settingsThemeTitle,
                              subtitle: l10n.settingsThemeSubtitle,
                            ),
                            SettingsSubBlock(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: SettingsThemeCard(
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
                                    child: SettingsThemeCard(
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
                            SettingsRow(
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
                            SettingsRow(
                              tokens: tokens,
                              icon: LucideIcons.sparkles,
                              title: l10n.settingsAnimationTitle,
                              subtitle: l10n.settingsAnimationSubtitle,
                              trailing: SettingsSwitch(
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
                      SettingsSection(
                        label: l10n.settingsSectionData,
                        meta: 'DATA',
                        tokens: tokens,
                        child: SettingsCard(
                          tokens: tokens,
                          children: <Widget>[
                            SettingsActionRow(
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
                            SettingsActionRow(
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
                            SettingsActionRow(
                              tokens: tokens,
                              icon: LucideIcons.undo2,
                              title: l10n.settingsReplayTitle,
                              subtitle: l10n.settingsReplaySubtitle,
                              trailingLabel: l10n.settingsViewAction,
                              onTap: _replayOnboarding,
                            ),
                            SettingsActionRow(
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
                      SettingsSection(
                        label: l10n.settingsSectionDanger,
                        meta: 'DEMO ONLY',
                        tokens: tokens,
                        child: SettingsCard(
                          tokens: tokens,
                          danger: true,
                          children: <Widget>[
                            SettingsActionRow(
                              tokens: tokens,
                              icon: LucideIcons.rotateCcw,
                              title: l10n.settingsResetDemoTitle,
                              subtitle: l10n.settingsResetDemoSubtitle,
                              destructive: true,
                              onTap: _resetDemo,
                            ),
                            SettingsActionRow(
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
                      Center(child: SettingsFooter(tokens: tokens)),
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
      builder: (BuildContext sheetContext) => SettingsLanguageSheet(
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
      await _actions.disconnectCloudSync();
      _toast(l10n.settingsSignOutDone);
      return;
    }
    await _actions.connectCloudSync();
    _toast(l10n.settingsSyncConnected);
  }

  void _showPrivacy() {
    _toast(AppLocalizations.of(context).settingsPrivacyToast);
  }

  Future<void> _exportJson() async {
    setState(() => _exporting = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final DateTime now = DateTime.now();
      final Map<String, Object?> payload = await _actions.buildExportPayload();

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
