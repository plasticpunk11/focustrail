import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// A 版顶部浮标：磨砂"线路卡"（下一站 + 路线名）+ 倍速胶囊 + 更多菜单。
class FocusSessionTopStatusStrip extends StatelessWidget {
  const FocusSessionTopStatusStrip({
    super.key,
    required this.title,
    this.feeling,
    required this.sublabel,
    required this.speedMultiplier,
    required this.muted,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.tokens,
  });

  final String title;

  /// §3.9 跨段感受（「天气 · 短地名」）：非空时短暂替代主标，
  /// 轻字重、淡入淡出，不抢导航信息的视觉权重。
  final String? feeling;
  final String sublabel;
  final int speedMultiplier;
  final bool muted;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.bgSurface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: tokens.bgSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: tokens.inkPrimary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: AppIcon(
                          const KubaiDuotoneIcon(KubaiDuotoneIcons.mapPin),
                          size: 16,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              sublabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.mono(
                                size: 9.5,
                                letterSpacing: 0.6,
                                color: tokens.textMuted,
                              ),
                            ),
                            const SizedBox(height: 1),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              child: feeling != null
                                  ? Text(
                                      feeling!,
                                      key: const ValueKey<String>('feeling'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.sans(
                                        size: 12.5,
                                        weight: FontWeight.w400,
                                        color: tokens.inkSecondary,
                                      ),
                                    )
                                  : Text(
                                      title,
                                      key: const ValueKey<String>('title'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.sans(
                                        size: 12.5,
                                        weight: FontWeight.w600,
                                        color: tokens.inkPrimary,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppIconButton(
            key: const Key('focus-mixer-toggle'),
            icon: muted
                ? const KubaiLineIcon(KubaiLineIcons.volumeX)
                : const KubaiLineIcon(KubaiLineIcons.volume2),
            size: 18,
            label: l10n.focusSessionMixer,
            onPressed: onOpenMixer,
          ),
          const SizedBox(width: 2),
          FocusSessionSpeedPill(
            multiplier: speedMultiplier,
            onTap: onToggleSpeed,
            tokens: tokens,
          ),
          const SizedBox(width: 2),
          AppIconButton(
            key: const Key('focus-more-toggle'),
            icon: const KubaiLineIcon(KubaiLineIcons.moreHorizontal),
            size: 18,
            label: l10n.focusSessionMoreOptions,
            onPressed: onOpenMore,
          ),
        ],
      ),
    );
  }
}

/// Demo 倍速切换胶囊：紧凑自定义视觉，键盘 Enter/Space 与语义可达。
class FocusSessionSpeedPill extends StatelessWidget {
  const FocusSessionSpeedPill({
    super.key,
    required this.multiplier,
    required this.onTap,
    required this.tokens,
  });

  final int multiplier;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool active = multiplier == 60;
    return Semantics(
      button: true,
      label: AppLocalizations.of(
        context,
      ).focusSessionSpeedSemantics(multiplier),
      child: GestureDetector(
        key: const Key('focus-speed-pill'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active
                ? tokens.ctaBg
                : tokens.bgSurface.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? const Color(0x00000000)
                  : tokens.bgSurface.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppIcon(
                const KubaiDuotoneIcon(KubaiDuotoneIcons.zap),
                size: 13,
                color: active ? tokens.ctaInk : tokens.inkPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                '$multiplier×',
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: active ? tokens.ctaInk : tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
