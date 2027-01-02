import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/glass_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 专注会话计时卡（不透明 `surface.default`，`docs/design.md` §3.5.2）。
///
/// 计时 64/800 Allo tabular（E8：200% 上限 104px），模式 + 下一站一行，
/// 山径线 + 已走/剩余 + 百分比；漫游隐藏进度与剩余，只显示已漫游里程。
class FocusSessionTimerCard extends StatelessWidget {
  const FocusSessionTimerCard({
    super.key,
    required this.timerText,
    required this.modeCopy,
    required this.nextStopLabel,
    required this.whisper,
    required this.progressPct,
    required this.sessionMeters,
    required this.remainingMeters,
    required this.paused,
    required this.tokens,
    this.roam = false,
  });

  final String timerText;
  final String modeCopy;
  final String? nextStopLabel;
  final String? whisper;
  final double progressPct;
  final double sessionMeters;
  final double remainingMeters;
  final bool paused;
  final DesignTokens tokens;

  /// 漫游模式：隐藏进度条与剩余里程，只显示「已漫游 X」。
  final bool roam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double ratio = (progressPct / 100).clamp(0.0, 1.0).toDouble();
    final Duration motion = MotionTokens.adaptive(
      context,
      MotionTokens.pagePush,
      reduced: Duration.zero,
    );
    return AnimatedOpacity(
      opacity: paused ? 0.25 : 1,
      duration: MotionTokens.adaptive(context, MotionTokens.scrim),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: tokens.borderHairline),
          boxShadow: AppShadows.md(tokens),
        ),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 104 / 64,
              child: Text(
                timerText,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: AppTextStyles.numericTimer(color: tokens.textPrimary),
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: <Widget>[
                Text(
                  modeCopy,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
                if (nextStopLabel != null) ...<Widget>[
                  Text(
                    '·',
                    style: AppTextStyles.caption(
                      color: tokens.textMuted.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    nextStopLabel!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(color: tokens.textMuted),
                  ),
                ],
              ],
            ),
            if (whisper != null && whisper!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.s1),
              Text(
                whisper!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(color: tokens.textMuted),
              ),
            ],
            const SizedBox(height: AppSpacing.s4),
            if (roam)
              Text(
                l10n.roamWalkedKm(formatDistance(sessionMeters)),
                key: const Key('roam-walked-distance'),
                textAlign: TextAlign.center,
                style: AppTextStyles.numericMd(color: tokens.textSecondary),
              )
            else ...<Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: ratio),
                duration: motion,
                curve: MotionTokens.easeOutStrong,
                builder: (BuildContext context, double value, Widget? child) =>
                    _TimerTrail(tokens: tokens, ratio: value),
              ),
              const SizedBox(height: AppSpacing.s2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.focusSessionProgressStats(
                        formatDistance(sessionMeters),
                        formatDistance(remainingMeters),
                      ),
                      style: AppTextStyles.caption(color: tokens.textMuted),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Text(
                    '${progressPct.toStringAsFixed(1)}%',
                    style: AppTextStyles.numericSm(color: tokens.textMuted),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 山径线：4dp 轨道 + 墨线 + 10dp 琥珀点。
class _TimerTrail extends StatelessWidget {
  const _TimerTrail({required this.tokens, required this.ratio});

  final DesignTokens tokens;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 10,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final double filled = (width * ratio.clamp(0.0, 1.0)).clamp(
            0.0,
            width,
          );
          final double dotLeft = (filled - 5).clamp(
            0.0,
            width > 10 ? width - 10 : 0,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                left: 0,
                right: 0,
                top: 3,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.surfaceRaised,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              if (filled > 0)
                Positioned(
                  left: 0,
                  top: 3,
                  width: filled,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.actionPrimary,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
              if (ratio > 0)
                Positioned(
                  left: dotLeft,
                  top: 0,
                  width: 10,
                  height: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.statusWarning,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: tokens.surfaceDefault,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 底部玻璃控制坞（`glass.thick`）：暂停 / 结束专注。
class FocusSessionControlDock extends StatelessWidget {
  const FocusSessionControlDock({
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
    final bool reduced = MotionTokens.reducedMotionOf(context);
    return IgnorePointer(
      ignoring: paused,
      child: ExcludeFocus(
        excluding: paused,
        child: ExcludeSemantics(
          excluding: paused,
          child: AnimatedOpacity(
            opacity: paused ? 0.35 : 1,
            duration: reduced ? Duration.zero : MotionTokens.scrim,
            child: GlassSurface(
              variant: GlassVariant.thick,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              showShadow: true,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      key: paused ? null : const Key('focus-toggle-pause'),
                      label: paused
                          ? l10n.focusSessionResume
                          : l10n.focusSessionPause,
                      variant: AppButtonVariant.outline,
                      height: 48,
                      icon: AppIcon(
                        paused
                            ? const KubaiLineIcon(KubaiLineIcons.play)
                            : const KubaiLineIcon(KubaiLineIcons.pause),
                        size: 18,
                        color: tokens.textPrimary,
                      ),
                      expand: true,
                      onPressed: onTogglePause,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: AppButton(
                      key: const Key('focus-end'),
                      label: l10n.focusSessionEnd,
                      variant: AppButtonVariant.destructive,
                      height: 48,
                      icon: AppIcon(
                        const KubaiLineIcon(KubaiLineIcons.square),
                        size: 18,
                        color: tokens.actionDestructiveInk,
                      ),
                      expand: true,
                      onPressed: onEnd,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
