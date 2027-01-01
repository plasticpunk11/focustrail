import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/party/party_controller.dart';
import 'party_widgets.dart';
import 'widgets/party_waiting_chrome_section.dart';
import 'widgets/party_waiting_invite_section.dart';
import 'widgets/party_waiting_member_section.dart';

/// 邀请与等待厅（全屏覆盖层，视觉对齐 design-demo `#party-waiting`）。
class PartyWaitingView extends ConsumerStatefulWidget {
  const PartyWaitingView({super.key});

  @override
  ConsumerState<PartyWaitingView> createState() => _PartyWaitingViewState();
}

class _PartyWaitingViewState extends ConsumerState<PartyWaitingView> {
  Timer? _countdownTimer;
  int? _countdown;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _back(String routeId) {
    ref.read(overlayControllerProvider.notifier)
      ..closeIfContains<PartyWaitingOverlay>()
      ..open(PartyCreateOverlay(routeId: routeId));
  }

  Future<void> _copyCode(BuildContext context, String code) async {
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } catch (_) {
      // 测试 / 无平台通道环境下忽略剪贴板写入失败。
    }
    if (context.mounted) {
      showAppToast(
        context,
        message: AppLocalizations.of(context).partyWaitingCodeCopied,
      );
    }
  }

  void _share(BuildContext context) {
    showAppToast(
      context,
      message: AppLocalizations.of(context).partyWaitingShareReady,
    );
  }

  void _startCountdown() {
    if (_countdown != null) return;
    setState(() => _countdown = 3);
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 700), (
      Timer timer,
    ) {
      final int next = (_countdown ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        _fire();
        return;
      }
      if (mounted) setState(() => _countdown = next);
    });
  }

  void _fire() {
    // 倒计时期间房间可能已被清空（返回 / 重置），此处兜底避免抛 StateError。
    if (ref.read(partyControllerProvider) == null) {
      return;
    }
    final PartyState started = ref
        .read(partyControllerProvider.notifier)
        .start();
    final PartyGoal? goal = started.room.goal;
    final int targetMinutes =
        goal != null && goal.kind == PartyGoalKind.duration
        ? goal.targetMinutes
        : 60;
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final String tagId = tags.isNotEmpty ? tags.first.id : 'tag-work';
    final DepartureConfig config = DepartureConfig(
      durationMinutes: targetMinutes,
      timerMode: TimerMode.countup,
      tagId: tagId,
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: false,
      demoSpeedMultiplier: 1,
    );
    ref.read(overlayControllerProvider.notifier)
      ..closeIfContains<PartyWaitingOverlay>()
      ..closeIfContains<DepartureConfigOverlay>()
      ..open(
        FocusSessionOverlay(
          routeId: started.room.routeId,
          config: config,
          isParty: true,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final PartyState? state = ref.watch(partyControllerProvider);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;

    if (state == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.partyWaitingInvalid,
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                key: const Key('party-waiting-invalid-back'),
                label: l10n.commonBack,
                variant: AppButtonVariant.ghost,
                onPressed: () => ref
                    .read(overlayControllerProvider.notifier)
                    .closeIfContains<PartyWaitingOverlay>(),
              ),
            ],
          ),
        ),
      );
    }

    final Route? route = catalog?.routeById(state.room.routeId);
    final String code = state.room.inviteCode;
    final int readyCount = state.members
        .where((PartyMember m) => m.isReady)
        .length;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  children: <Widget>[
                    PartyWaitingTopBar(
                      onBack: () => _back(state.room.routeId),
                      onShare: () => _share(context),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            PartyInviteCodeCard(
                              code: code,
                              onCopy: () => _copyCode(context, code),
                              onShare: () => _share(context),
                            ),
                            const SizedBox(height: 14),
                            PartyInviteTools(
                              onCopy: () => _copyCode(context, code),
                            ),
                            const SizedBox(height: 20),
                            PartySectionLabel(
                              icon: const KubaiDuotoneIcon(
                                KubaiDuotoneIcons.usersRound,
                              ),
                              label: l10n.partyWaitingMembersSection,
                              trailing: Text(
                                l10n.partyWaitingReadyCount(
                                  readyCount,
                                  state.room.maxMembers,
                                ),
                                style: AppTextStyles.sans(
                                  size: 11,
                                  color: tokens.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            PartyMemberWall(
                              state: state,
                              onInvite: () => _copyCode(context, code),
                            ),
                            const SizedBox(height: 14),
                            PartyPlanCard(route: route, room: state.room),
                          ],
                        ),
                      ),
                    ),
                    PartyWaitingBottomBar(
                      enabled: state.allReady,
                      onStart: _startCountdown,
                      onInvite: () => _copyCode(context, code),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_countdown != null)
            Positioned.fill(
              child: PartyCountdownOverlay(
                count: _countdown ?? 0,
                routeName: route?.name ?? l10n.partyTitle,
              ),
            ),
        ],
      ),
    );
  }
}
