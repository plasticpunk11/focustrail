import 'dart:math' as math;

/// 漫游专用可种子随机源（mulberry32，与构建/测试约定一致）。
class RoamRandom implements math.Random {
  factory RoamRandom(int seed) => RoamRandom._(seed & 0xFFFFFFFF);

  RoamRandom._(int seed) : _a = seed;

  int _a;

  @override
  double nextDouble() {
    _a = (_a + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _a;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >> 7), t | 1)) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    final int r = (t ^ (t >> 14)) & 0xFFFFFFFF;
    return r / 4294967296;
  }

  @override
  int nextInt(int max) => (nextDouble() * max).floor();

  @override
  bool nextBool() => nextDouble() < 0.5;

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;
}

/// 把任意字符串 seed 稳定映射为 32 位整数（FNV-1a）。
int roamSeedFromString(String seed) {
  int hash = 0x811C9DC5;
  for (final int code in seed.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
