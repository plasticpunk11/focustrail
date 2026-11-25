import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 可注入的墙钟（测试用）。
///
/// 专注计时、结算、快照都通过它取当前时刻，避免 Widget 测试依赖真实时间。
final Provider<DateTime Function()> clockProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);
