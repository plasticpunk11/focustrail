import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/services/notification_permission.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../controller/onboarding_controller.dart';
import 'onboarding_pages.dart';
import 'onboarding_theme.dart';
import 'widgets/paper_scene.dart';

/// 引导流程：一本刚翻开的旅行手记（7 屏，被动观看）。
///
/// 封面 → 选路 → 换算 → 宽限 → 收录 → 隐私 → 开始。每屏只播一次动效，
/// 可跳过、可回看；通知权限只在最后一屏、用户已知全部价值后请求。
/// 完成后写 `hasSeenOnboarding=true` 并落 demo seed（seed 侧幂等）。
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _switch = AnimationController(
    vsync: this,
    duration: OnbMotion.settle,
    value: 1,
  );
  late final CurvedAnimation _inCurve = CurvedAnimation(
    parent: _switch,
    curve: const Interval(0, 0.82, curve: Curves.easeOut),
  );
  late final CurvedAnimation _outCurve = CurvedAnimation(
    parent: _switch,
    curve: const Interval(0, 0.86, curve: Curves.easeIn),
  );
  late final Animation<double> _outFade = ReverseAnimation(_outCurve);
  late final Animation<Offset> _inSlide = Tween<Offset>(
    begin: const Offset(0, 0.022),
    end: Offset.zero,
  ).animate(_inCurve);
  late final Animation<Offset> _outSlide = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(0, -0.016),
  ).animate(_outFade);

  int _step = 0;
  int? _outgoing;
  final Set<int> _visited = <int>{0};
  bool _notifyRequested = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _switch.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed && _outgoing != null) {
        setState(() => _outgoing = null);
        _switch.value = 1;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) {
      return;
    }
    _precached = true;
    // 首帧之后再把照片读进内存：翻到第 2 / 5 屏时是显影，而不是等加载。
    for (final String asset in onbImages) {
      precacheImage(
        AssetImage(asset),
        context,
        onError: (Object error, StackTrace? stackTrace) {},
      );
    }
  }

  @override
  void dispose() {
    _inCurve.dispose();
    _outCurve.dispose();
    _switch.dispose();
    super.dispose();
  }

  bool get _isLast => _step == onbPageCount - 1;

  Future<void> _requestNotificationPermission() async {
    if (_notifyRequested) {
      return;
    }
    final NotificationPermissionStatus status = await ref
        .read(notificationPermissionRequesterProvider)
        .request();
    if (!mounted) {
      return;
    }
    // 三分支：只有真正授予才显示「已开启」；被拒/平台不支持都保持未开启，
    // 并如实提示（否则用户拒绝系统弹窗后仍看到「已开启 ✓」）。
    if (status == NotificationPermissionStatus.granted) {
      setState(() => _notifyRequested = true);
      return;
    }
    setState(() => _notifyRequested = false);
    showAppToast(
      context,
      message: AppLocalizations.of(context).onboardingNotifyDenied,
      destructive: true,
    );
  }

  Future<void> _finish() async {
    await ref.read(onboardingControllerProvider.notifier).complete();
  }

  void _goTo(int next) {
    if (next == _step || next < 0 || next >= onbPageCount) {
      return;
    }
    _switch.stop();
    setState(() {
      _outgoing = _step;
      _step = next;
      _visited.add(next);
    });
    _switch.forward(from: 0);
  }

  void _back() => _goTo(_step - 1);

  void _primary() {
    if (_isLast) {
      _finish();
      return;
    }
    _goTo(_step + 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<void> completion = ref.watch(onboardingControllerProvider);
    final bool busy = completion.isLoading;

    return OnbPaper(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (didPop) {
            return;
          }
          _back();
        },
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _Header(
                step: _step,
                onBack: _back,
                onSkip: busy ? null : _finish,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRect(
                    child: Stack(
                      children: <Widget>[
                        for (int index = 0; index < onbPageCount; index += 1)
                          if (_visited.contains(index)) _slot(index),
                      ],
                    ),
                  ),
                ),
              ),
              _Footer(
                step: _step,
                busy: busy,
                hasError: completion.hasError,
                label: busy
                    ? l10n.onboardingPreparing
                    : _isLast
                    ? l10n.onboardingBeginCta
                    : _step == 0
                    ? l10n.onboardingCoverCta
                    : l10n.onboardingContinue,
                onSelect: busy ? null : _goTo,
                onPrimary: busy ? null : _primary,
                onRetry: busy ? null : _primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 每一屏一个槽位：页面一旦访问过就常驻，避免切换时重建 State 导致动画
  /// 从头重播；同时只有当前屏（以及正在退出的那一屏）的 Ticker 在跑。
  Widget _slot(int index) {
    final bool isActive = index == _step;
    final bool isOutgoing = index == _outgoing;
    final Animation<double> opacity = isActive
        ? _inCurve
        : isOutgoing
        ? _outFade
        : const AlwaysStoppedAnimation<double>(0);
    final Animation<Offset> slide = isActive
        ? _inSlide
        : isOutgoing
        ? _outSlide
        : const AlwaysStoppedAnimation<Offset>(Offset.zero);
    return Positioned.fill(
      key: ValueKey<int>(index),
      child: IgnorePointer(
        ignoring: !isActive,
        child: TickerMode(
          enabled: isActive || isOutgoing,
          child: FadeTransition(
            opacity: opacity,
            child: SlideTransition(position: slide, child: _page(index)),
          ),
        ),
      ),
    );
  }

  Widget _page(int index) {
    return OnboardingPage(
      index: index,
      notifyRequested: _notifyRequested,
      onRequestNotify: _requestNotificationPermission,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.step,
    required this.onBack,
    required this.onSkip,
  });

  final int step;
  final VoidCallback onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 34,
              height: 34,
              child: Opacity(
                opacity: step > 0 ? 1 : 0,
                child: IgnorePointer(
                  ignoring: step == 0,
                  child: Semantics(
                    button: true,
                    label: l10n.onboardingBackSemantics,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onBack,
                      child: Center(
                        child: AppIcon(
                          const KubaiLineIcon(KubaiLineIcons.chevronLeft),
                          size: 17,
                          color: palette.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 18,
              height: 1,
              child: ColoredBox(color: palette.ink.withValues(alpha: 0.45)),
            ),
            const SizedBox(width: 9),
            Text(
              'FOCUSTRAIL',
              style: AppTextStyles.mono(
                size: 10,
                height: 1.4,
                letterSpacing: 2.2,
                color: palette.inkSecondary,
              ),
            ),
            const Spacer(),
            Semantics(
              button: true,
              label: l10n.onboardingSkipSemantics,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.onboardingSkip,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      color: palette.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.step,
    required this.busy,
    required this.hasError,
    required this.label,
    required this.onSelect,
    required this.onPrimary,
    required this.onRetry,
  });

  final int step;
  final bool busy;
  final bool hasError;
  final String label;
  final ValueChanged<int>? onSelect;
  final VoidCallback? onPrimary;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRetry,
                child: Text(
                  l10n.onboardingInitFailedRetry,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: palette.isDark
                        ? const Color(0xFFE0A198)
                        : const Color(0xFF9B463D),
                  ),
                ),
              ),
            ),
          Row(
            children: <Widget>[
              for (int index = 0; index < onbPageCount; index += 1)
                Semantics(
                  button: onSelect != null,
                  label: l10n.onboardingPageSemantics(index + 1),
                  selected: index == step,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onSelect == null ? null : () => onSelect!(index),
                    child: SizedBox(
                      width: 22,
                      height: 44,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 320),
                          curve: OnbMotion.settleCurve,
                          width: index == step ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: index == step
                                ? palette.accent
                                : palette.ink.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              _CtaButton(label: label, busy: busy, onTap: onPrimary),
            ],
          ),
        ],
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({
    required this.label,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.only(left: 19, right: 17),
        decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: BorderRadius.circular(999),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.ink.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w500,
                color: palette.paper,
              ),
            ),
            const SizedBox(width: 10),
            if (busy)
              AppSpinner(size: 15, color: palette.paper)
            else
              KubaiLineIcon(
                KubaiLineIcons.arrowRight,
                size: 15,
                color: palette.paper,
              ),
          ],
        ),
      ),
    );
  }
}
