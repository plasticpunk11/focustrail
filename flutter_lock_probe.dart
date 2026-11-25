import 'dart:io';

void main() {
  final File f = File(r'D:\Download\flutter\bin\cache\lockfile');
  try {
    final RandomAccessFile raf = f.openSync(mode: FileMode.append);
    raf.closeSync();
    print('OK: dart.exe 可以创建 lockfile');
    f.deleteSync();
  } catch (e) {
    print('FAIL: $e');
  }
  final File tmp = File(r'D:\Download\flutter\bin\cache\probe_dart.tmp');
  try {
    tmp.writeAsStringSync('x');
    print('OK: dart.exe writeAsString 也成功');
    tmp.deleteSync();
  } catch (e) {
    print('FAIL(writeAsString): $e');
  }
}