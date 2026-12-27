import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// A 版底部磨砂浮层卡：任务行 + 大计时 + 行走进度 + 本次已走 + 暂停/结束。
class FocusSessionSheet extends StatelessWidget {
  const FocusSessionSheet({
    super.key,
    required this.taskLine,
    required this.timerText,
    required this.whisper,
    required this.progressPct,
    required this.sessionMeters,
    required this.remainingMeters,
    required this.paused,
    required this.onTogglePause,
    required this.onEnd,
    required this.bottomInset,
    required this.tokens,
    this.skyTop,
    this.skyBottom,
    this.partyPanel,
    this.roam = false,
  });

  final String taskLine;
  final String timerText;
  final String? whisper;
  final double progressPct;
  final double sessionMeters;
  final double remainingMeters;
  final bool paused;
  final VoidCallback onTogglePause;
  final VoidCallback onEnd;
  final double bottomInset;
  final DesignTokens tokens;

  /// 目的地当地时刻的天空色（极淡背景；null 时不渲染）。
  final Color? skyTop;
  final Color? skyBottom;

  /// 漫游模式：隐藏进度条与剩余里程，只显示「已漫游 X」。
  final bool roam;

  /// 结伴模式下插入的队伍信息条 + 目标进度（单人模式为 null）。
  final Widget? partyPanel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double factor = (progressPct / 100).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.86),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(color: tokens.bgSurface.withValues(alpha: 0.8)),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.1),
                blurRadius: 36,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.inkPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: skyTop != null && skyBottom != null
                    ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
                    : EdgeInsets.zero,
                decoration: skyTop != null && skyBottom != null
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            skyTop!.withValues(alpha: 0.16),
                            skyBottom!.withValues(alpha: 0.05),
                          ],
                        ),
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      taskLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 12.5,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        timerText,
                        maxLines: 1,
                        style: AppTextStyles.mono(
                          // L3：60→52px，给地图多留空间；计时器仍是核心承诺。
                          size: 52,
                          weight: FontWeight.w600,
                          height: 0.95,
                          letterSpacing: -2.0,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ),
                    if (whisper != null && whisper!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: Text(
                          whisper!,
                          key: ValueKey<String>(whisper!),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.sans(
                            size: 11.5,
                            height: 1.35,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (roam)
                Text(
                  l10n.roamWalkedKm(formatDistance(sessionMeters)),
                  key: const Key('roam-walked-distance'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mono(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: tokens.inkSecondary,
                  ),
                )
              else ...<Widget>[
                SizedBox(
                  height: 8,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: tokens.inkPrimary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: factor,
                            heightFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: tokens.inkPrimary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.focusSessionProgressStats(
                    formatDistance(sessionMeters),
                    progressPct.toStringAsFixed(0),
                    formatDistance(remainingMeters),
                  ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mono(
                    size: 11.5,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (partyPanel != null) ...<Widget>[
                partyPanel!,
                const SizedBox(height: 14),
              ],
              FocusSessionPrimaryActions(
                paused: paused,
                onTogglePause: onTogglePause,
                onEnd: onEnd,
                tokens: tokens,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FocusSessionPrimaryActions extends StatelessWidget {
  const FocusSessionPrimaryActions({
    super.key,
    required this.paused,
    required this.onTogglePause,
    required this.onEnd,
    required this.tokens,
  });

  final bool paused;
  final VoidCallback onTogglePause;
  final VoidCallback onEnd;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ColoredBox(
                color: tokens.bgElevated,
                child: AppButton(
                  key: const Key('focus-toggle-pause'),
                  label: paused
                      ? l10n.focusSessionResume
                      : l10n.focusSessionPause,
                  variant: AppButtonVariant.ghost,
                  labelColor: tokens.inkPrimary,
                  icon: Icon(
                    paused ? LucideIcons.play : LucideIcons.pause,
                    size: 15,
                    color: tokens.inkPrimary,
                  ),
                  expand: true,
                  onPressed: onTogglePause,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              key: const Key('focus-end'),
              label: l10n.focusSessionEnd,
              labelColor: tokens.ctaInk,
              icon: Icon(LucideIcons.square, size: 14, color: tokens.ctaInk),
              expand: true,
              onPressed: onEnd,
            ),
          ),
        ],
      ),
    );
  }
}
