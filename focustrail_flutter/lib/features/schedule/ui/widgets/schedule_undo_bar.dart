import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/view_swap.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_undo.dart';

/// 悬浮在底部导航之上的撤销条，5 秒后自动消失。
class ScheduleUndoBar extends ConsumerWidget {
  const ScheduleUndoBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScheduleUndoCommand? command = ref.watch(scheduleUndoProvider);
    final DesignTokens tokens = context.tokens;
    return ViewSwap(
      begin: const Offset(0, 0.35),
      child: command == null
          ? const SizedBox.shrink(key: ValueKey<String>('schedule-undo-empty'))
          : Container(
              key: const ValueKey<String>('schedule-undo-bar'),
              padding: const EdgeInsets.fromLTRB(14, 9, 8, 9),
              decoration: BoxDecoration(
                color: tokens.inkPrimary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  KubaiLineIcon(
                    KubaiLineIcons.history,
                    size: 15,
                    color: tokens.bgCanvas,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      command.message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w500,
                        color: tokens.bgCanvas,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => ref.read(scheduleUndoProvider.notifier).run(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.bgCanvas.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        AppLocalizations.of(context).scheduleUndoAction,
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w600,
                          color: tokens.bgCanvas,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
