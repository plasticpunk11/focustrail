import 'dart:io';

void main(List<String> args) {
  final File tmp = File(args[0]);
  try {
    tmp.writeAsStringSync('x');
    print('OK: ${args[0]} 可写');
    tmp.deleteSync();
  } catch (e) {
    print('FAIL: $e');
  }
}