import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ArchiveHeader extends StatelessWidget {
  const ArchiveHeader({
    super.key,
    required this.rangeLabel,
    required this.onOpenPicker,
  });

  /// 右侧当前选中的时间或时间范围；空串表示首次使用态，不显示入口。
  final String rangeLabel;
  final VoidCallback onOpenPicker;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            l10n.tabArchive,
            style: AppTextStyles.sans(
              size: 34,
              weight: FontWeight.w600,
              height: 1.2,
              letterSpacing: -1.19,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        if (rangeLabel.isNotEmpty) ...<Widget>[
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: '${l10n.archiveOpenDatePicker}：$rangeLabel',
            child: GestureDetector(
              key: const ValueKey<String>('archive-range-trigger'),
              behavior: HitTestBehavior.opaque,
              onTap: onOpenPicker,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, maxWidth: 186),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppIcon(
                        const KubaiDuotoneIcon(KubaiDuotoneIcons.calendar),
                        size: 14,
                        color: tokens.inkSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        rangeLabel,
                        maxLines: 1,
                        style: AppTextStyles.sans(
                          size: 13,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AppIcon(
                        const KubaiLineIcon(KubaiLineIcons.chevronDown),
                        size: 14,
                        color: tokens.inkSecondary,
                      ),
                    ],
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
