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
    state = await AsyncValue.guard(
      () => ref.read(onboardingSeedProvider.future),
    );
  }
}
