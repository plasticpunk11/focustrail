import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';

/// 测试机 sqlite3 动态库定位：
/// - Windows 使用系统自带 `winsqlite3.dll`（无需额外安装）；
/// - Linux 使用 `libsqlite3.so.0`（GitHub Actions runner 自带）；
/// - macOS 使用系统默认解析。
void configureTestSqlite() {
  if (Platform.isWindows) {
    open.overrideFor(
      OperatingSystem.windows,
      () => DynamicLibrary.open('winsqlite3.dll'),
    );
  } else if (Platform.isLinux) {
    open.overrideFor(
      OperatingSystem.linux,
      () => DynamicLibrary.open('libsqlite3.so.0'),
    );
  }
}
