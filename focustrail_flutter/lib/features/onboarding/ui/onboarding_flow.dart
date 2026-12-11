import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/services/notification_permission.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../controller/onboarding_controller.dart';

/// 引导流程（对应 `components/OnboardingFlow.tsx`）。
///
/// 3 页、页面内淡入上移动画、可选的通知权限请求；完成后写
/// `hasSeenOnboarding=true` 并落 demo seed。
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  static const Color _bg = Color(0xFF09090A);
  static const Color _fg = Color(0xFFF5F5F3);
  static const String _splashArtwork =
      'assets/images/splash_mist_forest_1795256401111.jpg';

  static const int _slideCount = 3;

  int _step = 0;
  bool _notifyRequested = false;

  _OnboardingSlide _slideAt(AppLocalizations l10n, int index) {
    switch (index) {
      case 0:
        return _OnboardingSlide(
          kicker: l10n.onboardingSlide1Kicker,
          title: l10n.onboardingSlide1Title,
          body: l10n.onboardingSlide1Body,
          visual: _SlideVisual.splash,
        );
      case 1:
        return _OnboardingSlide(
          kicker: l10n.onboardingSlide2Kicker,
          title: l10n.onboardingSlide2Title,
          body: l10n.onboardingSlide2Body,
          visual: _SlideVisual.rule,
        );
      default:
        return _OnboardingSlide(
          kicker: l10n.onboardingSlide3Kicker,
          title: l10n.onboardingSlide3Title,
          body: l10n.onboardingSlide3Body,
          visual: _SlideVisual.ready,
        );
    }
  }

  bool get _isLast => _step == _slideCount - 1;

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
    // 并如实提示（否则用户拒绝系统弹窗后仍看到「已开启 ✓」，A3-onboard-02）。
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

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      setState(() => _step += 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<void> completion = ref.watch(onboardingControllerProvider);
    final bool busy = completion.isLoading;
    final _OnboardingSlide current = _slideAt(l10n, _step);

    return ColoredBox(
      color: _bg,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(
            child: Opacity(
              opacity: 0.55,
              child: Image.asset(
                _splashArtwork,
                cacheWidth: 860,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stack) =>
                        const ColoredBox(color: Color(0xFF141618)),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0xBF09090A),
                  Color(0x7309090A),
                  Color(0xFF09090A),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                _TopBar(onSkip: busy ? null : _finish, foreground: _fg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              final Animation<Offset> offset = Tween<Offset>(
                                begin: const Offset(0, 0.035),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: offset,
                                  child: child,
                                ),
                              );
                            },
                        child: KeyedSubtree(
                          key: ValueKey<int>(_step),
                          child: _StageVisual(
                            visual: current.visual,
                            notifyRequested: _notifyRequested,
                            onRequestNotification:
                                _requestNotificationPermission,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    MediaQuery.paddingOf(context).bottom + 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        current.kicker,
                        style: AppTextStyles.sans(
                          size: 11,
                          weight: FontWeight.w500,
                          letterSpacing: 2,
                          color: _fg.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        current.title,
                        style: AppTextStyles.editorial(
                          size: 30,
                          weight: FontWeight.w600,
                          height: 1.2,
                          color: _fg,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Text(
                          current.body,
                          style: AppTextStyles.sans(
                            size: 14,
                            height: 1.6,
                            color: _fg.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      if (completion.hasError) ...<Widget>[
                        const SizedBox(height: 10),
                        Text(
                          l10n.onboardingInitFailedRetry,
                          style: AppTextStyles.sans(
                            size: 11,
                            color: const Color(0xFFFF8A80),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          _Dots(
                            count: _slideCount,
                            current: _step,
                            onSelect: busy
                                ? null
                                : (int index) => setState(() => _step = index),
                          ),
                          const Spacer(),
                          _CtaButton(
                            label: _isLast
                                ? l10n.onboardingStart
                                : l10n.onboardingContinue,
                            busy: busy,
                            onTap: _next,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _SlideVisual { splash, rule, ready }

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.kicker,
    required this.title,
    required this.body,
    required this.visual,
  });

  final String kicker;
  final String title;
  final String body;
  final _SlideVisual visual;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onSkip, required this.foreground});

  final VoidCallback? onSkip;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 16, 0),
      child: Row(
        children: <Widget>[
          Container(
            width: 20,
            height: 1,
            color: foreground.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 8),
          Text(
            'FOCUSTRAIL',
            style: AppTextStyles.sans(
              size: 11,
              weight: FontWeight.w500,
              letterSpacing: 2.4,
              color: foreground.withValues(alpha: 0.7),
            ),
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: l10n.onboardingSkipSemantics,
            child: GestureDetector(
              onTap: onSkip,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: Text(
                      l10n.onboardingSkip,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: foreground.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageVisual extends StatelessWidget {
  const _StageVisual({
    required this.visual,
    required this.notifyRequested,
    required this.onRequestNotification,
  });

  final _SlideVisual visual;
  final bool notifyRequested;
  final Future<void> Function() onRequestNotification;

  @override
  Widget build(BuildContext context) {
    return switch (visual) {
      _SlideVisual.splash => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFFFFFFF).withValues(alpha: 0.2),
            ),
          ),
          child: const Icon(
            LucideIcons.compass,
            size: 24,
            color: Color(0xFFF5F5F3),
          ),
        ),
      ),
      _SlideVisual.rule => const _RuleCard(),
      _SlideVisual.ready => _ReadyCard(
        notifyRequested: notifyRequested,
        onRequestNotification: onRequestNotification,
      ),
    };
  }
}

class _FrostedCard extends StatelessWidget {
  const _FrostedCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF000000).withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFFFFFFF).withValues(alpha: 0.15),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const Color muted = Color(0xB3FFFFFF);
    return _FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.onboardingRuleTitle,
                style: AppTextStyles.sans(size: 11, color: muted),
              ),
              const Spacer(),
              Text(
                l10n.onboardingRuleTier,
                style: AppTextStyles.mono(size: 11, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '25:00',
                  style: AppTextStyles.mono(
                    size: 30,
                    weight: FontWeight.w600,
                    color: const Color(0xFFF5F5F3),
                  ),
                ),
                const SizedBox(width: 8),
                Text('→', style: AppTextStyles.sans(size: 12, color: muted)),
                const SizedBox(width: 8),
                Text(
                  '2.50 km',
                  style: AppTextStyles.mono(
                    size: 20,
                    weight: FontWeight.w500,
                    color: const Color(0xFFF5F5F3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: <Widget>[
                  ColoredBox(
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.15),
                    child: const SizedBox.expand(),
                  ),
                  const FractionallySizedBox(
                    widthFactor: 0.6,
                    child: ColoredBox(
                      color: Color(0xFFFFFFFF),
                      child: SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.onboardingRuleHint,
            style: AppTextStyles.sans(size: 11, height: 1.5, color: muted),
          ),
        ],
      ),
    );
  }
}

class _ReadyCard extends StatelessWidget {
  const _ReadyCard({
    required this.notifyRequested,
    required this.onRequestNotification,
  });

  final bool notifyRequested;
  final Future<void> Function() onRequestNotification;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const Color muted = Color(0xB3FFFFFF);
    return _FrostedCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.2),
                  ),
                ),
                child: const Icon(
                  LucideIcons.mountainSnow,
                  size: 20,
                  color: Color(0xFFF5F5F3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.onboardingNoLocationTitle,
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w500,
                        color: const Color(0xFFF5F5F3),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.onboardingNoLocationBody,
                      style: AppTextStyles.sans(size: 11, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            button: true,
            label: l10n.onboardingNotifySemantics,
            child: GestureDetector(
              onTap: notifyRequested ? null : onRequestNotification,
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      LucideIcons.bell,
                      size: 16,
                      color: Color(0xFFF5F5F3),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notifyRequested
                            ? l10n.onboardingNotifyEnabled
                            : l10n.onboardingNotifyAction,
                        style: AppTextStyles.sans(
                          size: 12,
                          color: const Color(0xFFF5F5F3),
                        ),
                      ),
                    ),
                    Text(
                      notifyRequested ? '✓' : l10n.onboardingNotifyGrant,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.current,
    required this.onSelect,
  });

  final int count;
  final int current;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        for (int index = 0; index < count; index++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Semantics(
              button: onSelect != null,
              label: l10n.onboardingPageSemantics(index + 1),
              selected: index == current,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSelect == null ? null : () => onSelect!(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: index == current ? 24 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: index == current
                        ? const Color(0xFFFFFFFF)
                        : const Color(0xFFFFFFFF).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
      ],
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(999),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              busy ? AppLocalizations.of(context).onboardingPreparing : label,
              style: AppTextStyles.sans(
                size: 14,
                weight: FontWeight.w500,
                color: _OnboardingFlowState._bg,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 16,
              height: 16,
              child: busy
                  ? const AppSpinner(size: 16, color: _OnboardingFlowState._bg)
                  : const Icon(
                      LucideIcons.arrowRight,
                      size: 16,
                      color: _OnboardingFlowState._bg,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
