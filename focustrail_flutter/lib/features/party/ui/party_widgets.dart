import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';

// 头像 / 徒步小人线描已下沉到 shared，供地图与专注页跨 feature 复用；
// 这里再导出，保持等待厅 / 创建房间既有的 `import 'party_widgets.dart'` 不变。
export '../../../shared/party/party_avatar.dart';

/// 共同目标分段（黑白灰：灰底、选中白底阴影黑字，对齐 HTML .party-goal-seg）。
class PartyGoalSegment extends StatelessWidget {
  const PartyGoalSegment({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                label: labels[i],
                child: GestureDetector(
                  onTap: () => onChanged(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selectedIndex
                          ? tokens.bgSurface
                          : const Color(0x00000000),
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: i == selectedIndex
                          ? const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 12,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      labels[i],
                      style: AppTextStyles.sans(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: i == selectedIndex
                            ? tokens.inkPrimary
                            : tokens.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 人数分段（黑白灰：选中黑底白字 mono，对齐 HTML .party-size）。
class PartySizeSegment extends StatelessWidget {
  const PartySizeSegment({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onChanged,
  });

  final List<int> sizes;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Row(
      children: <Widget>[
        for (int i = 0; i < sizes.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: sizes[i] == selected,
              label: l10n.partySizeOption(sizes[i]),
              child: GestureDetector(
                onTap: () => onChanged(sizes[i]),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sizes[i] == selected
                        ? tokens.ctaBg
                        : tokens.bgSurface,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: sizes[i] == selected
                          ? tokens.ctaBg
                          : tokens.hairline,
                    ),
                  ),
                  child: Text(
                    l10n.partySizeOption(sizes[i]),
                    style: AppTextStyles.mono(
                      size: 16,
                      weight: FontWeight.w600,
                      color: sizes[i] == selected
                          ? tokens.ctaInk
                          : tokens.inkPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 分区小标题（图标 + 文案 + 可选右侧内容）。
class PartySectionLabel extends StatelessWidget {
  const PartySectionLabel({
    super.key,
    required this.icon,
    required this.label,
    this.trailing,
  });

  final Widget icon;
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      children: <Widget>[
        AppIcon(icon, size: 14, color: tokens.inkSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
        if (trailing != null) ...<Widget>[const Spacer(), trailing!],
      ],
    );
  }
}
