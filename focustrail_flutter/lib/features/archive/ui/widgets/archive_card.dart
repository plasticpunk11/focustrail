import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../archive_palette.dart';

class ArchiveCard extends StatelessWidget {
  const ArchiveCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ArchivePalette.cardPadding),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(ArchivePalette.cardRadius),
        border: Border.all(color: tokens.hairline),
        boxShadow: tokens.isDark
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x060B0B0C),
                  blurRadius: 18,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }
}

class ArchiveSectionHead extends StatelessWidget {
  const ArchiveSectionHead({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.titleStyle,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style:
                    titleStyle ??
                    AppTextStyles.sans(
                      size: 16,
                      weight: FontWeight.w600,
                      height: 1.35,
                      letterSpacing: -0.16,
                      color: tokens.inkPrimary,
                    ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.5,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}