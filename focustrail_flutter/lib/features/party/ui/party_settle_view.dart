import 'dart:typed_data';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/feedback/toast.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/services/route_progress.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/party_poster_painter.dart';
import '../../../shared/painting/poster_actions.dart';
import '../../../shared/party/party_controller.dart';
import 'widgets/party_settle_actions_section.dart';
import 'widgets/party_settle_hero_section.dart';
import 'widgets/party_settle_member_section.dart';
import 'widgets/party_settle_models.dart';
import 'widgets/party_settle_stats_section.dart';

/// 结伴徒步 · 合影结算（对齐 design-demo `#party-settle`）。
///
/// 复用单人结算链路产出的 [SettlementResult]（个人专注记录不丢），
/// 额外从独立 [PartyController] 读取队友本场里程与队伍汇总，生成多人合影。
class PartySettleView extends ConsumerStatefulWidget {
  const PartySettleView({super.key, required this.result});

  final SettlementResult result;

  @override
  ConsumerState<PartySettleView> createState() => _PartySettleViewState();
}

class _PartySettleViewState extends ConsumerState<PartySettleView> {
  late final PosterActions _poster = PosterActions(
    fileNameBase: 'focustrail-party-${widget.result.route.id}',
    specBuilder: _posterSpec,
    onStateChanged: () {
      if (mounted) setState(() {});
    },
    isMounted: () => mounted,
    showMessage: _showMessage,
  );

  bool get _posterBusy => _poster.busy;
  Uint8List? get _posterBytes => _poster.bytes;

  SettlementResult get _result => widget.result;

  @override
  void initState() {
    super.initState();
    // 冻结队伍：把机器人里程停在结束时刻，避免观看合影时继续推进。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final PartyState? party = ref.read(partyControllerProvider);
      if (party != null && party.room.status == PartyStatus.running) {
        ref.read(partyControllerProvider.notifier).finish();
      }
    });
  }

  void _resetParty() {
    ref.read(partyControllerProvider.notifier).reset();
  }

  void _again(String routeId) {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    _resetParty();
    overlay.closeIfContains<PartySettleOverlay>();
    overlay.closeIfContains<SettlementOverlay>();
    overlay.open(PartyCreateOverlay(routeId: routeId));
  }

  void _goHome() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    _resetParty();
    overlay.closeIfContains<PartySettleOverlay>();
    overlay.closeIfContains<SettlementOverlay>();
    context.go(AppTab.home.path);
  }

  /// 每次海报动作开始时构造：重读当前 locale，复用 build 时缓存的摘要。
  /// 海报按钮只在 party 非空时出现；触发动作时 party 已被 _again/_goHome
  /// 重置的风险由缓存摘要兜底，避免空指针且保持文案口径一致。
  PosterActionSpec _posterSpec() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PartyState? live = ref.read(partyControllerProvider);
    final PartySettleSummary summary = live != null
        ? _summary(l10n, live)
        : (_cachedSummary ?? _summary(l10n, _asParty(l10n)));
    return PosterActionSpec(
      render: () => renderPartyPosterPng(
        route: _result.route,
        members: summary.posterMembers,
        teamTotalMeters: summary.teamTotalMeters,
        progressPct: summary.progressPct,
        copy: _posterCopy(l10n, summary),
      ),
      messages: PosterMessages(
        generateFailed: (Object error) =>
            l10n.partySettlePosterFailed(_errorText(l10n, error)),
        saveFailed: (Object error) =>
            l10n.partySettleSaveFailed(_errorText(l10n, error)),
        shareFailed: (Object error) =>
            l10n.partySettleShareFailed(_errorText(l10n, error)),
        saved: l10n.partySettleSaved,
        shareText: l10n.partySettleShareText(
          _result.route.name,
          formatDistance(summary.teamTotalMeters),
        ),
      ),
    );
  }

  /// 仅作最后兜底：无 live 队伍且无缓存时，造一个只有自己、0 里程的最小队伍。
  PartyState _asParty(AppLocalizations l10n) => PartyState(
    room: PartyRoom(
      id: '',
      inviteCode: '',
      routeId: _result.route.id,
      hostMemberId: '',
      createdAt: DateTime.now().toUtc(),
    ),
    members: <PartyMember>[
      PartyMember(
        memberId: 'self',
        nickname: l10n.settingsDefaultNickname,
        avatarId: 'dark',
        isHost: true,
      ),
    ],
    teammates: const <TeammateSnapshot>[],
    selfMemberId: 'self',
  );

  PartySettleSummary? _cachedSummary;

  /// 海报文案快照：painter 不读 Locale，由调用方按当前语言解析后传入。
  PartyPosterCopy _posterCopy(
    AppLocalizations l10n,
    PartySettleSummary summary,
  ) {
    final DateTime now = DateTime.now();
    final String dateStr = '${now.year}.${pad2(now.month)}.${pad2(now.day)}';
    return PartyPosterCopy(
      label: l10n.posterPartyLabel,
      meta: l10n.posterPartyMeta(
        dateStr,
        summary.partnerCount,
        _result.route.distanceKm.toStringAsFixed(1),
      ),
      progress: l10n.posterPartyProgress(
        summary.progressPct.toStringAsFixed(1),
      ),
      footer: l10n.posterPartyFooter(formatDistance(summary.teamTotalMeters)),
    );
  }

  /// `{error}` 直接拼进本地化文案：相册权限异常要映射成可翻译文案。
  String _errorText(AppLocalizations l10n, Object error) =>
      error is GalleryPermissionDenied
      ? l10n.galleryPermissionDenied
      : '$error';

  void _showMessage(String message, {bool destructive = false}) {
    if (!mounted) return;
    showAppToast(context, message: message, destructive: destructive);
  }

  PartySettleSummary _summary(AppLocalizations l10n, PartyState party) {
    final Map<String, PartyMember> byId = <String, PartyMember>{
      for (final PartyMember member in party.members) member.memberId: member,
    };
    final PartyMember? self = party.selfMember;
    final double selfRun = _result.session.metersEarned;
    final double teamTotal =
        selfRun +
        party.teammates.fold<double>(
          0,
          (double sum, TeammateSnapshot t) => sum + t.runWalkedMeters,
        );
    final double progressPct = routeProgressPct(
      metersEarned: selfRun,
      totalMeters: _result.route.totalMeters,
    );

    final List<PartyPosterMember> posterMembers = <PartyPosterMember>[
      PartyPosterMember(
        nickname: self?.nickname ?? l10n.settingsDefaultNickname,
        runMeters: selfRun,
        isSelf: true,
        avatarId: self?.avatarId ?? 'dark',
        subtitle: l10n.partySettleSelfSubtitle,
      ),
      for (final TeammateSnapshot t in party.teammates)
        PartyPosterMember(
          nickname:
              byId[t.memberId]?.nickname ?? l10n.partySettleTeammateFallback,
          runMeters: t.runWalkedMeters,
          isSelf: false,
          avatarId: byId[t.memberId]?.avatarId ?? 'soft',
          subtitle: _statusSubtitle(l10n, t.status),
        ),
    ];

    final List<PartyMemberRowData> rows = <PartyMemberRowData>[
      PartyMemberRowData(
        nickname: self?.nickname ?? l10n.settingsDefaultNickname,
        subtitle: l10n.partySettleSelfSubtitle,
        avatarId: self?.avatarId ?? 'dark',
        isSelf: true,
        runMeters: selfRun,
      ),
      for (final TeammateSnapshot t in party.teammates)
        PartyMemberRowData(
          nickname:
              byId[t.memberId]?.nickname ?? l10n.partySettleTeammateFallback,
          subtitle: _statusSubtitle(l10n, t.status),
          avatarId: byId[t.memberId]?.avatarId ?? 'soft',
          isSelf: false,
          runMeters: t.runWalkedMeters,
        ),
    ];

    // 共同专注：在线成员（不含离线）本场平均有效分钟。
    final double selfMinutes = _result.session.effectiveSeconds / 60;
    double minutesSum = selfMinutes;
    int onlineCount = 1;
    for (final TeammateSnapshot t in party.teammates) {
      if (t.isOnline) {
        minutesSum += t.runMinutes;
        onlineCount += 1;
      }
    }
    final int avgMinutes = (minutesSum / onlineCount).round();

    return PartySettleSummary(
      posterMembers: posterMembers,
      rows: rows,
      teamTotalMeters: teamTotal,
      partnerCount: party.members.length,
      progressPct: progressPct,
      avgFocusMinutes: avgMinutes,
    );
  }

  static String _statusSubtitle(AppLocalizations l10n, TeammateStatus status) =>
      switch (status) {
        TeammateStatus.focusing => l10n.partySettleStatusFocusing,
        TeammateStatus.resting => l10n.partySettleStatusResting,
        TeammateStatus.arrived => l10n.partySettleStatusArrived,
        TeammateStatus.offline => l10n.partySettleStatusOffline,
        TeammateStatus.joined => l10n.partySettleStatusJoined,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final PartyState? party = ref.watch(partyControllerProvider);

    if (party == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.partySettleEnded,
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: l10n.partySettleGoHome,
                variant: AppButtonVariant.ghost,
                onPressed: _goHome,
              ),
            ],
          ),
        ),
      );
    }

    final PartySettleSummary summary = _summary(l10n, party);
    _cachedSummary = summary;
    final String startLabel = _result.route.milestones.isEmpty
        ? l10n.partySettleStart
        : _result.route.milestones.first.name;
    final String finishLabel = _result.route.milestones.isEmpty
        ? l10n.partySettleFinish
        : _result.route.milestones.last.name;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  children: <Widget>[
                    PartySettleHeroSection(
                      route: _result.route,
                      members: summary.rows,
                      partnerCount: summary.partnerCount,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 14),
                    PartySettleStatsSection(
                      summary: summary,
                      startLabel: startLabel,
                      finishLabel: finishLabel,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 14),
                    PartySettleMemberSection(
                      rows: summary.rows,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.partySettleTeamWalked(
                        formatDistance(summary.teamTotalMeters),
                      ),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.editorial(
                        size: 15,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              PartySettleBottomActions(
                busy: _posterBusy,
                onPoster: _poster.generate,
                onAgain: () => _again(_result.route.id),
                onHome: _goHome,
                tokens: tokens,
              ),
            ],
          ),
          if (_posterBytes != null)
            PartySettlePosterPreview(
              bytes: _posterBytes!,
              busy: _posterBusy,
              onClose: _poster.close,
              onSave: _poster.save,
              onShare: _poster.share,
              tokens: tokens,
            ),
          if (_posterBusy)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x66000000),
                child: Center(child: AppSpinner(size: 22)),
              ),
            ),
        ],
      ),
    );
  }
}
