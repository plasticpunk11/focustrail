/// 语言偏好（持久化到 `app_settings.locale`）。
///
/// `system` 表示跟随系统（DB 存 NULL）。真正的 locale 解析在展示层完成，
/// 领域层只持有这个不依赖 Flutter 的枚举。
enum AppLocalePref {
  system('system'),
  zh('zh'),
  en('en'),
  ja('ja'),
  zhHant('zh_Hant');

  const AppLocalePref(this.wire);

  final String wire;

  static AppLocalePref fromWire(String value) {
    for (final AppLocalePref pref in values) {
      if (pref.wire == value) return pref;
    }
    throw FormatException('AppLocalePref 未定义取值: $value'); // i18n-ignore: 内部异常消息
  }

  static AppLocalePref? fromWireOrNull(String value) {
    for (final AppLocalePref pref in values) {
      if (pref.wire == value) return pref;
    }
    return null;
  }
}
