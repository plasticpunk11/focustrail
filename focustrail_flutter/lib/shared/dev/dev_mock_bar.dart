import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';

/// 开发者模拟数据浮层：一键填充 / 一键清除模拟数据。
///
/// 纯展示组件（不 watch Provider），是否显示由页面按 debug 开关决定；
/// 足迹页与旅记页共用同一套布局与文案，通过 [keyPrefix] 区分测试 Key。
class DevMockBar extends StatelessWidget {
  const DevMockBar({
    super.key,
    required this.keyPrefix,
    required this.active,
    required this.count,
    required this.onFill,
    required this.onClear,
  });

  final String keyPrefix;
  final bool active;
  final int count;
  final VoidCallback onFill;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Container(
      key: ValueKey<String>('$keyPrefix-bar'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'DEV',
                  style: AppTextStyles.mono(
                    size: 9,
                    letterSpacing: 1.0,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  active ? l10n.devMockActive(count) : l10n.devMockTitle,
                  style: AppTextStyles.sans(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            l10n.devMockHint,
            style: AppTextStyles.sans(
              size: 11.5,
              height: 1.4,
              color: tokens.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: _DevActionButton(
              key: ValueKey<String>(
                active ? '$keyPrefix-clear' : '$keyPrefix-fill',
              ),
              label: active ? l10n.devMockClear : l10n.devMockFill,
              icon: active
                  ? const KubaiLineIcon(KubaiLineIcons.trash)
                  : const KubaiLineIcon(KubaiLineIcons.plus),
              tokens: tokens,
              destructive: active,
              onTap: active ? onClear : onFill,
            ),
          ),
        ],
      ),
    );
  }
}

class _DevActionButton extends StatelessWidget {
  const _DevActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.tokens,
    required this.destructive,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final DesignTokens tokens;
  final bool destructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = destructive ? tokens.danger : tokens.inkPrimary;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: destructive
                  ? tokens.danger.withValues(alpha: 0.35)
                  : tokens.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppIcon(icon, size: 13, color: foreground),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
