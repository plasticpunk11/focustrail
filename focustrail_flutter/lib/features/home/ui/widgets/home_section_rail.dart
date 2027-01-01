import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

/// 内容区小节标题：eyebrow mono + editorial 标题 + 右侧 more。
class HomeSectionHead extends StatelessWidget {
  const HomeSectionHead({
    super.key,
    required this.eyebrow,
    required this.title,
    this.more,
  });

  final String eyebrow;
  final String title;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  eyebrow,
                  style: AppTextStyles.sans(
                    size: 10,
                    weight: FontWeight.w600,
                    letterSpacing: 1.6,
                    color: tokens.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: AppTextStyles.editorial(
                    size: 19,
                    weight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (more != null)
            Text(
              more!,
              style: AppTextStyles.mono(size: 10, color: tokens.textMuted),
            ),
        ],
      ),
    );
  }
}

/// 横滑轨道：统一左右留白与卡间距；空时占位。
class HomeRail extends StatelessWidget {
  const HomeRail({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox(height: 8);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 12),
            children[i],
          ],
        ],
      ),
    );
  }
}
