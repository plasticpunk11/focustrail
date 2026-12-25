import 'package:drift/drift.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';

/// 设置仓库（单行）。
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Stream<UserSettings> watch() =>
      (_db.select(_db.appSettings)..limit(1)).watchSingle().map(_toModel);

  Future<UserSettings> get() async {
    final AppSettingsRow row = await (_db.select(
      _db.appSettings,
    )..limit(1)).getSingle();
    return _toModel(row);
  }

  Future<void> save(UserSettings settings) => (_db.update(
    _db.appSettings,
  )..where((t) => t.id.equals(1))).write(_toCompanion(settings));

  Future<void> resetToDefaults() => save(UserSettings.defaults());

  UserSettings _toModel(AppSettingsRow row) => UserSettings(
    theme: AppThemeMode.fromWireOrNull(row.theme) ?? AppThemeMode.light,
    mapStyle: MapStyle.fromWireOrNull(row.mapStyle) ?? MapStyle.auto,
    convertRate:
        ConvertRate.fromWireOrNull(row.convertRate) ?? ConvertRate.rate100,
    dailyGoalMinutes: row.dailyGoalMinutes,
    graceSeconds: row.graceSeconds,
    lockScreenCountsAsDistraction: row.lockScreenCountsAsDistraction,
    focusModeSync: row.focusModeSync,
    scheduleEnabled: row.scheduleEnabled,
    animationQuality:
        AnimationQuality.fromWireOrNull(row.animationQuality) ??
        AnimationQuality.high,
    nickname: row.nickname,
    cloudSyncedEmail: row.cloudSyncedEmail,
    lastSyncedAt: row.lastSyncedAt,
    screenAlwaysOn: row.screenAlwaysOn,
    locale: row.locale == null
        ? AppLocalePref.system
        : AppLocalePref.fromWireOrNull(row.locale!) ?? AppLocalePref.system,
  );

  AppSettingsCompanion _toCompanion(UserSettings s) => AppSettingsCompanion(
    theme: Value<String>(s.theme.wire),
    mapStyle: Value<String>(s.mapStyle.wire),
    convertRate: Value<int>(s.convertRate.metersPerMinute),
    dailyGoalMinutes: Value<int>(s.dailyGoalMinutes),
    graceSeconds: Value<int>(s.graceSeconds),
    lockScreenCountsAsDistraction: Value<bool>(s.lockScreenCountsAsDistraction),
    focusModeSync: Value<bool>(s.focusModeSync),
    scheduleEnabled: Value<bool>(s.scheduleEnabled),
    animationQuality: Value<String>(s.animationQuality.wire),
    nickname: Value<String>(s.nickname),
    cloudSyncedEmail: Value<String?>(s.cloudSyncedEmail),
    lastSyncedAt: Value<String?>(s.lastSyncedAt),
    screenAlwaysOn: Value<bool>(s.screenAlwaysOn),
    locale: Value<String?>(
      s.locale == AppLocalePref.system ? null : s.locale.wire,
    ),
  );
}
