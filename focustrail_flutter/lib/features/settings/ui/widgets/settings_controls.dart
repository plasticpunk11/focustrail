import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 步进器：减 / 值 / 加。
class SettingsStepper extends StatelessWidget {
  const SettingsStepper({
    super.key,
    required this.tokens,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final DesignTokens tokens;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: tokens.hairline),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SettingsStepperButton(
            key: const Key('settings-goal-decrement'),
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.minus),
            label: l10n.settingsDecrease,
            onTap: onDecrement,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 58),
            alignment: Alignment.center,
            child: Text(
              value,
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          SettingsStepperButton(
            key: const Key('settings-goal-increment'),
            tokens: tokens,
            icon: const KubaiLineIcon(KubaiLineIcons.plus),
            label: l10n.settingsIncrease,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class SettingsStepperButton extends StatelessWidget {
  const SettingsStepperButton({
    super.key,
    required this.tokens,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final DesignTokens tokens;
  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 34,
          height: 34,
          child: AppIcon(
            icon,
            size: 15,
            color: enabled
                ? tokens.inkPrimary
                : tokens.textMuted.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

/// 分段选择（等分 2–4 项）。
class SettingsSegmented<T extends Object> extends StatelessWidget {
  const SettingsSegmented({
    super.key,
    required this.tokens,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          for (final MapEntry<T, String> entry in options.entries)
            Expanded(
              child: SettingsSegmentedItem(
                tokens: tokens,
                label: entry.value,
                selected: entry.key == value,
                onTap: () => onChanged(entry.key),
              ),
            ),
        ],
      ),
    );
  }
}

class SettingsSegmentedItem extends StatelessWidget {
  const SettingsSegmentedItem({
    super.key,
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF0B0B0C).withValues(alpha: 0.06),
                      blurRadius: 7,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? tokens.inkPrimary : tokens.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// 自建开关：46×27 胶囊 + 圆点。
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.tokens,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = value ? tokens.ctaBg : tokens.bgElevated;
    final Color knobColor = value ? tokens.ctaInk : tokens.bgSurface;
    return Semantics(
      toggled: value,
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 27,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: value ? const Color(0x00000000) : tokens.hairline,
            ),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                color: knobColor,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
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

/// 主题预览卡：缩略版式示意 + 名称 + 选中勾。
class SettingsThemeCard extends StatelessWidget {
  const SettingsThemeCard({
    super.key,
    required this.tokens,
    required this.label,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color previewBg = dark
        ? const Color(0xFF171717)
        : const Color(0xFFF4F4F2);
    final Color barStrong = dark
        ? const Color(0xFF777777)
        : const Color(0xFFB9B9B5);
    final Color barMid = dark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFD7D7D4);
    final Color barSoft = dark
        ? const Color(0xFF262626)
        : const Color(0xFFECECEA);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: selected
                ? tokens.bgElevated.withValues(alpha: 0.8)
                : tokens.bgElevated.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? tokens.inkPrimary : tokens.hairline,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 62,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: const Color(0xFF0B0B0C).withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: barStrong,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barMid,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            flex: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barSoft,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  if (selected)
                    KubaiLineIcon(
                      KubaiLineIcons.check,
                      size: 15,
                      color: tokens.inkPrimary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
