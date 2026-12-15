import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/overlay/app_confirm.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_studio_controller.dart';
import '../../controller/journal_studio_state.dart';
import '../journal_feedback.dart';
import 'journal_canvas_stage.dart';
import 'journal_tool_dock.dart';

/// 沉浸式创作台。由 Hub/翻页书通过 Navigator 打开；状态保留在 provider，
/// 因此覆盖层/键盘/路由选择不会丢失画布。
class JournalStudioPage extends ConsumerWidget {
  const JournalStudioPage({super.key});

  static Future<SavedJournalPage?> open(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    // 创作台是全屏沉浸页：使用根 Navigator 覆盖 AppShell，避免外层
    // BottomNav 继续悬浮在画布和工具 dock 上方。
    //
    // 它是「一层任务」，不是「下一页」：从底部升起 340ms，退出 260ms。
    // 减弱动效时只保留 150ms 淡入，不做纵向位移。
    return Navigator.of(context, rootNavigator: true).push<SavedJournalPage>(
      PageRouteBuilder<SavedJournalPage>(
        transitionDuration: reduceMotion
            ? const Duration(milliseconds: 150)
            : MotionTokens.modalIn,
        reverseTransitionDuration: reduceMotion
            ? const Duration(milliseconds: 150)
            : MotionTokens.modalOut,
        pageBuilder: (BuildContext context, _, _) => const JournalStudioPage(),
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondary,
              Widget child,
            ) {
              if (MediaQuery.disableAnimationsOf(context)) {
                return FadeTransition(opacity: animation, child: child);
              }
              final Animation<double> curved = CurvedAnimation(
                parent: animation,
                curve: MotionTokens.easeDrawer,
                reverseCurve: MotionTokens.easeDrawer,
              );
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              );
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final JournalStudioState? state = ref.watch(
      journalStudioControllerProvider,
    );
    final JournalStudioController controller = ref.read(
      journalStudioControllerProvider.notifier,
    );

    void consumeReward(JournalRewardTarget reward) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        // build 兜底与 ref.listen 可能在同一帧都看到 target；以消费前的
        // 当前状态为准，保证一次「去使用」只添加一个奖励或切换一次纸张。
        final JournalRewardTarget? pending =
            controller.currentState?.rewardTarget;
        if (!identical(pending, reward)) return;
        if (reward.paper != null) {
          if (controller.currentState?.paperStyle != reward.paper) {
            controller.selectPaper(reward.paper!);
          }
        } else if (reward.doodle != null) {
          controller.addElement(
            JournalDoodleElement(
              id: 'doodle-${DateTime.now().microsecondsSinceEpoch}',
              x: 170,
              y: 280,
              width: 48,
              rotation: 0,
              zIndex: 20,
              kind: reward.doodle!,
              color: '#1F2924',
            ),
          );
        }
        controller.clearRewardTarget();
      });
    }

    final JournalRewardTarget? initialReward = state?.rewardTarget;
    if (initialReward != null) {
      consumeReward(initialReward);
    }

    ref.listen<JournalStudioState?>(journalStudioControllerProvider, (
      previous,
      next,
    ) {
      if (next?.error != null && previous?.error != next?.error) {
        showJournalFeedback(
          context,
          message: next!.error == 'save-failed'
              ? l10n.journalSaveFailed
              : l10n.journalDraftSaveFailed,
          destructive: true,
        );
      }
      final JournalRewardTarget? reward = next?.rewardTarget;
      if (reward != null && previous?.rewardTarget != reward) {
        consumeReward(reward);
      }
    });

    if (state == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          child: Center(
            child: AppButton(
              label: l10n.journalSelectRoute,
              labelColor: tokens.ctaInk,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: !state.isDirty,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final bool discard = await showJournalDiscardConfirm(context);
        if (discard == true && context.mounted) {
          await controller.flushDraft();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: DefaultTextStyle.merge(
        style: TextStyle(
          fontFamily: AppFonts.sans,
          fontFamilyFallback: AppFonts.sansCjkFallback,
        ),
        child: ColoredBox(
          color: tokens.bgCanvas,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                _StudioTopBar(
                  title: state.trip.title,
                  canUndo: state.canUndo,
                  canRedo: state.canRedo,
                  isSaving: state.isSaving,
                  onClose: () => Navigator.of(context).maybePop(),
                  onUndo: controller.undo,
                  onRedo: controller.redo,
                  onSave: () async {
                    final saved = await controller.save();
                    if (!context.mounted || saved == null) return;
                    // 保存期间若继续编辑，保留创作台与未保存改动，不能用旧快照
                    // 关闭页面并让用户误以为后续修改也已入册。
                    if (controller.currentState?.isDirty == true) return;
                    showJournalFeedback(context, message: l10n.journalSaved);
                    Navigator.of(context).pop<SavedJournalPage>(saved);
                  },
                ),
                Expanded(
                  child: JournalCanvasStage(
                    state: state,
                    controller: controller,
                  ),
                ),
                JournalToolDock(state: state, controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioTopBar extends StatelessWidget {
  const _StudioTopBar({
    required this.title,
    required this.canUndo,
    required this.canRedo,
    required this.isSaving,
    required this.onClose,
    required this.onUndo,
    required this.onRedo,
    required this.onSave,
  });

  final String title;
  final bool canUndo;
  final bool canRedo;
  final bool isSaving;
  final VoidCallback onClose;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return SizedBox(
      height: 56,
      child: Row(
        children: <Widget>[
          AppIconButton(
            icon: LucideIcons.chevronLeft,
            label: l10n.commonBack,
            hitSize: 48,
            onPressed: onClose,
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          AppIconButton(
            icon: LucideIcons.undo2,
            label: l10n.journalUndo,
            hitSize: 48,
            enabled: canUndo,
            onPressed: onUndo,
            size: 19,
          ),
          AppIconButton(
            icon: LucideIcons.redo2,
            label: l10n.journalRedo,
            hitSize: 48,
            enabled: canRedo,
            onPressed: onRedo,
            size: 19,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: AppButton(
              label: isSaving ? l10n.journalSaving : l10n.journalSave,
              onPressed: onSave,
              isBusy: isSaving,
              height: 48,
              labelColor: tokens.ctaInk,
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> showJournalDiscardConfirm(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showAppConfirm(
    context: context,
    title: l10n.journalDiscardTitle,
    message: l10n.journalDiscardMessage,
    confirmLabel: l10n.journalDiscard,
    cancelLabel: l10n.journalContinueEditing,
  );
}

/// 统一的旅记确认弹层，避免 feature 直接调用原始对话框 API。
Future<bool> showJournalActionConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) {
  return showAppConfirm(
    context: context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    cancelLabel: AppLocalizations.of(context).commonCancel,
    destructive: destructive,
  );
}
