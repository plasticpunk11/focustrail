import 'package:flutter/widgets.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';

/// Phase 2 的 Tab 占位页骨架。
///
/// 每个 Tab 的真实内容在后续阶段替换；此处保留页面标题、Web 源文件与阶段标记，
/// 便于逐阶段对照验收。
class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({
    super.key,
    required this.title,
    required this.subtitle,
    required this.phaseLabel,
    required this.webSource,
    this.icon,
    this.extra,
  });

  final String title;
  final String subtitle;
  final String phaseLabel;
  final String webSource;
  final IconData? icon;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 64 + bottomInset + 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'FOCUSTRAIL',
                        style: AppTextStyles.sans(
                          size: 11,
                          weight: FontWeight.w600,
                          letterSpacing: 2.2,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const Spacer(),
                      _PhasePill(label: phaseLabel),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (icon != null) ...<Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: tokens.bgElevated,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, color: tokens.inkPrimary, size: 22),
                        ),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: AppTextStyles.editorial(
                                size: 32,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              style: AppTextStyles.sans(
                                size: 14,
                                height: 1.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: tokens.bgSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: tokens.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '页面骨架已就位',
                          style: AppTextStyles.sans(
                            size: 13,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Web 源：$webSource\n当前阶段仅交付导航、覆盖层与安全区骨架；页面内容按阶段计划接入。',
                          style: AppTextStyles.sans(
                            size: 12,
                            height: 1.5,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (extra != null) ...<Widget>[
                    const SizedBox(height: 16),
                    extra!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.sans(
          size: 10,
          weight: FontWeight.w600,
          letterSpacing: 0.4,
          color: tokens.inkSecondary,
        ),
      ),
    );
  }
}
