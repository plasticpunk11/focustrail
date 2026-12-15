import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_slider.dart';
import '../../../../domain/models/departure_config.dart';
import '../../../../domain/models/enums.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 混音台的固定声道顺序与图标；展示名由 `focusSessionSound*` 键解析。
const List<({AmbientSoundChannel channel, IconData icon})>
focusSessionSoundChannels = <({AmbientSoundChannel channel, IconData icon})>[
  (channel: AmbientSoundChannel.wind, icon: LucideIcons.wind),
  (channel: AmbientSoundChannel.stream, icon: LucideIcons.waves),
  (channel: AmbientSoundChannel.campfire, icon: LucideIcons.flame),
  (channel: AmbientSoundChannel.rain, icon: LucideIcons.cloudDrizzle),
  (channel: AmbientSoundChannel.birds, icon: LucideIcons.bird),
  (channel: AmbientSoundChannel.footsteps, icon: LucideIcons.footprints),
  (channel: AmbientSoundChannel.leaves, icon: LucideIcons.leaf),
  (channel: AmbientSoundChannel.snowwind, icon: LucideIcons.snowflake),
  (channel: AmbientSoundChannel.crickets, icon: LucideIcons.bug),
];

String focusSessionSoundChannelLabel(
  AppLocalizations l10n,
  AmbientSoundChannel channel,
) => switch (channel) {
  AmbientSoundChannel.wind => l10n.focusSessionSoundWind,
  AmbientSoundChannel.stream => l10n.focusSessionSoundStream,
  AmbientSoundChannel.campfire => l10n.focusSessionSoundCampfire,
  AmbientSoundChannel.rain => l10n.focusSessionSoundRain,
  AmbientSoundChannel.birds => l10n.focusSessionSoundBirds,
  AmbientSoundChannel.footsteps => l10n.focusSessionSoundFootsteps,
  AmbientSoundChannel.leaves => l10n.focusSessionSoundLeaves,
  AmbientSoundChannel.snowwind => l10n.focusSessionSoundSnowWind,
  AmbientSoundChannel.crickets => l10n.focusSessionSoundCrickets,
};

/// 环境音混音台浮层：九声道滑杆 + 全局静音。
class FocusSessionMixerPopover extends StatelessWidget {
  const FocusSessionMixerPopover({
    super.key,
    required this.mix,
    required this.muted,
    required this.onToggleMute,
    required this.onChanged,
    required this.onDone,
    required this.tokens,
  });

  final AmbientMixLevels mix;
  final bool muted;
  final VoidCallback onToggleMute;
  final ValueChanged<AmbientMixLevels> onChanged;
  final VoidCallback onDone;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.focusSessionMixerTitle,
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              AppButton(
                key: const Key('mixer-toggle-mute'),
                label: muted
                    ? l10n.focusSessionUnmute
                    : l10n.focusSessionMuteAll,
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onToggleMute,
              ),
              AppButton(
                key: const Key('mixer-done'),
                label: l10n.commonDone,
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onDone,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final ({AmbientSoundChannel channel, IconData icon}) c
              in focusSessionSoundChannels)
            FocusSessionMixRow(
              label: focusSessionSoundChannelLabel(l10n, c.channel),
              icon: c.icon,
              level: mix.levelFor(c.channel),
              onChanged: (double value) =>
                  onChanged(mix.withChannel(c.channel, value)),
              tokens: tokens,
            ),
        ],
      ),
    );
  }
}

class FocusSessionMixRow extends StatelessWidget {
  const FocusSessionMixRow({
    super.key,
    required this.label,
    required this.icon,
    required this.level,
    required this.onChanged,
    required this.tokens,
  });

  final String label;
  final IconData icon;
  final double level;
  final ValueChanged<double> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: tokens.inkMuted),
        const SizedBox(width: 6),
        SizedBox(
          width: 32,
          child: Text(
            label,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
        ),
        Expanded(
          child: AppSlider(
            value: level.clamp(0.0, 1.0).toDouble(),
            min: 0,
            max: 1,
            divisions: 20,
            semanticsLabel: AppLocalizations.of(
              context,
            ).focusSessionVolumeSemantics(label),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            '${(level * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
          ),
        ),
      ],
    );
  }
}
