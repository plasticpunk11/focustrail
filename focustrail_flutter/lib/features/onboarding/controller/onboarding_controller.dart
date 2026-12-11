import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';

/// 完成引导：写入 `hasSeenOnboarding=true` 并落 demo seed
/// （对齐 Web 的「引导结束后才写入首启数据」）。
///
/// 平台差异由 `providers.dart` 的条件导出承担：IO 平台真实落库，
/// Web 预览仅切换内存状态。
final NotifierProvider<OnboardingController, AsyncValue<void>>
onboardingControllerProvider =
    NotifierProvider<OnboardingController, AsyncValue<void>>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  Future<void> complete() async {
    if (state.isLoading) {
      return;
    }
    state = const AsyncLoading<void>();
    state = await AsyncValue.guard(() async {
      // 「完成引导」是可重复发生的事件，不能读 FutureProvider 的缓存值：
      // 重播引导时缓存命中会让 hasSeenOnboarding 永远写不回 true（A3-onboard-01）。
      // 重新执行是安全的——seed 侧走 seedIfEmpty 幂等铺底，不会清库（A1-01）。
      ref.invalidate(onboardingSeedProvider);
      await ref.read(onboardingSeedProvider.future);
      // 双保险：即便 seed 因并发/异常提前返回，完成动作本身也必须落标记。
      await ref.read(focusStoreProvider).setHasSeenOnboarding(true);
    });
  }
}
