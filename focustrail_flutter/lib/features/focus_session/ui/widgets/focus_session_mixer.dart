import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_slider.dart';
import '../../../../domain/models/departure_config.dart';
import '../../../../domain/models/enums.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 混音台的固定声道顺序与图标；展示名由 `focusSessionSound*` 键解析。
const List<({AmbientSoundChannel channel, Widget icon})>
focusSessionSoundChannels = <({AmbientSoundChannel channel, Widget icon})>[
  (
    channel: AmbientSoundChannel.wind,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.wind),
  ),
  (
    channel: AmbientSoundChannel.stream,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.waves),
  ),
  (
    channel: AmbientSoundChannel.campfire,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.flame),
  ),
  (
    channel: AmbientSoundChannel.rain,
    icon: KubaiLineIcon(KubaiLineIcons.cloudDrizzle),
  ),
  (
    channel: AmbientSoundChannel.birds,
    icon: KubaiLineIcon(KubaiLineIcons.bird),
  ),
  (
    channel: AmbientSoundChannel.footsteps,
    icon: KubaiLineIcon(KubaiLineIcons.footprints),
  ),
  (
    channel: AmbientSoundChannel.leaves,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.leaf),
  ),
  (
    channel: AmbientSoundChannel.snowwind,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.snowflake),
  ),
  (
    channel: AmbientSoundChannel.crickets,
    icon: KubaiDuotoneIcon(KubaiDuotoneIcons.bug),
  ),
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

/// 环境音混音 Sheet：实心 `surface.default` 模态底部 Sheet（320ms easeDrawer）。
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
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    return FocusScope(
      autofocus: true,
      child: Container(
        key: const Key('focus-mixer-sheet'),
        constraints: BoxConstraints(maxHeight: maxHeight),
        padding: EdgeInsets.fromLTRB(18, 14, 18, 24 + bottomInset),
        decoration: BoxDecoration(
          color: tokens.surfaceDefault,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg),
          ),
          boxShadow: AppShadows.glass(tokens),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.focusSessionMixerTitle,
                    style: AppTextStyles.title(color: tokens.textPrimary),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                AppIconButton(
                  key: const Key('mixer-done'),
                  icon: const KubaiLineIcon(KubaiLineIcons.x),
                  label: l10n.commonClose,
                  size: 20,
                  onPressed: onDone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s1),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                key: const Key('mixer-toggle-mute'),
                label: muted
                    ? l10n.focusSessionUnmute
                    : l10n.focusSessionMuteAll,
                variant: AppButtonVariant.ghost,
                height: 44,
                onPressed: onToggleMute,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    for (final ({AmbientSoundChannel channel, Widget icon}) c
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
              ),
            ),
          ],
        ),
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
  final Widget icon;
  final double level;
  final ValueChanged<double> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Row(
              children: <Widget>[
                AppIcon(icon, size: 18, color: tokens.textSecondary),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label(color: tokens.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            flex: 4,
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
        ],
      ),
    );
  }
}
