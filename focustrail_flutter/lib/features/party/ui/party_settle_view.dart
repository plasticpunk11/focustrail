import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/party_poster_painter.dart';
import '../../../shared/party/party_avatar.dart';
import '../../../shared/party/party_controller.dart';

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
  bool _posterBusy = false;
  Uint8List? _posterBytes;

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
    // 先关层再 reset：反过来的话结算页会在重建时读到 party==null，
    // 闪一帧「已结束」占位（A3-party-07）。
    overlay.closeIfContains<PartySettleOverlay>();
    overlay.closeIfContains<SettlementOverlay>();
    _resetParty();
    overlay.open(PartyCreateOverlay(routeId: routeId));
  }

  void _goHome() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    overlay.closeIfContains<PartySettleOverlay>();
    overlay.closeIfContains<SettlementOverlay>();
    _resetParty();
    context.go(AppTab.home.path);
  }

  Future<void> _generatePoster(_PartySummary summary) async {
    if (_posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final DateTime now = DateTime.now();
      final String dateStr = '${now.year}.${pad2(now.month)}.${pad2(now.day)}';
      final Uint8List bytes = await renderPartyPosterPng(
        route: _result.route,
        members: summary.posterMembers,
        teamTotalMeters: summary.teamTotalMeters,
        partnerCount: summary.partnerCount,
        progressPct: summary.progressPct,
        heroLabel: l10n.partySettleHeroLabel,
        metaText: l10n.posterPartyMeta(
          dateStr,
          summary.partnerCount,
          _result.route.distanceKm.toStringAsFixed(1),
        ),
        progressText: l10n.posterPartyProgress(
          summary.progressPct.toStringAsFixed(1),
        ),
        walkedText: l10n.partySettleTeamWalked(
          formatDistance(summary.teamTotalMeters),
        ),
        failureText: l10n.posterPartyFailed,
        date: now,
      );
      if (!mounted) return;
      setState(() => _posterBytes = bytes);
    } on Object catch (error) {
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(
            context,
          ).partySettlePosterFailed('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  Future<void> _savePoster() async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      await savePngToGallery(
        bytes,
        name:
            'focustrail-party-${_result.route.id}-'
            '${DateTime.now().millisecondsSinceEpoch}',
      );
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(context).settlementSavedToGallery,
        );
      }
    } on Object catch (error) {
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(context).settlementSaveFailed('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  Future<void> _sharePoster(_PartySummary summary) async {
    final Uint8List? bytes = _posterBytes;
    if (bytes == null || _posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      await sharePng(
        bytes,
        name: 'focustrail-party-${_result.route.id}',
        text: AppLocalizations.of(context).partySettleShareText(
          _result.route.name,
          formatDistance(summary.teamTotalMeters),
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(context).settlementShareFailed('$error'),
        );
      }
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  _PartySummary _summary(PartyState party, AppLocalizations l10n) {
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
    final double progressPct = _result.route.totalMeters <= 0
        ? 0
        : (selfRun / _result.route.totalMeters * 100).clamp(0.0, 100.0);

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
              byId[t.memberId]?.nickname ?? l10n.focusSessionTeammateFallback,
          runMeters: t.runWalkedMeters,
          isSelf: false,
          avatarId: byId[t.memberId]?.avatarId ?? 'soft',
          subtitle: _statusSubtitle(l10n, t.status),
        ),
    ];

    final List<_PartyRowData> rows = <_PartyRowData>[
      _PartyRowData(
        nickname: self?.nickname ?? l10n.settingsDefaultNickname,
        subtitle: l10n.partySettleSelfSubtitle,
        avatarId: self?.avatarId ?? 'dark',
        isSelf: true,
        runMeters: selfRun,
      ),
      for (final TeammateSnapshot t in party.teammates)
        _PartyRowData(
          nickname:
              byId[t.memberId]?.nickname ?? l10n.focusSessionTeammateFallback,
          subtitle: _statusSubtitle(l10n, t.status),
          avatarId: byId[t.memberId]?.avatarId ?? 'soft',
          isSelf: false,
          runMeters: t.runWalkedMeters,
        ),
    ];

    // 共同专注：在线成员（不含离线）本场平均有效分钟。
    //
    // 口径说明：本机分钟取 `session.effectiveSeconds`（唯一权威值）；
    // 队友只上报里程，分钟按 `kMetersPerFocusMinute` 反推——两条链无法
    // 合并成同一字段，这里显式写清而不是再各算一套（A3-party-03）。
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

    return _PartySummary(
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

    final _PartySummary summary = _summary(party, l10n);
    final String startLabel = _result.route.milestones.isEmpty
        ? l10n.exploreMilestoneStart
        : _result.route.milestones.first.name;
    final String finishLabel = _result.route.milestones.isEmpty
        ? l10n.exploreMilestoneFinish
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
                    _PartyHero(
                      route: _result.route,
                      members: summary.rows,
                      partnerCount: summary.partnerCount,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 14),
                    _PartyStatsCard(
                      summary: summary,
                      startLabel: startLabel,
                      finishLabel: finishLabel,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 14),
                    _PartyMemberList(rows: summary.rows, tokens: tokens),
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
              _BottomActions(
                busy: _posterBusy,
                onPoster: () => _generatePoster(summary),
                onAgain: () => _again(_result.route.id),
                onHome: _goHome,
                tokens: tokens,
              ),
            ],
          ),
          if (_posterBytes != null)
            _PosterPreview(
              bytes: _posterBytes!,
              busy: _posterBusy,
              onClose: () => setState(() => _posterBytes = null),
              onSave: _savePoster,
              onShare: () => _sharePoster(summary),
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

class _PartySummary {
  const _PartySummary({
    required this.posterMembers,
    required this.rows,
    required this.teamTotalMeters,
    required this.partnerCount,
    required this.progressPct,
    required this.avgFocusMinutes,
  });

  final List<PartyPosterMember> posterMembers;
  final List<_PartyRowData> rows;
  final double teamTotalMeters;
  final int partnerCount;
  final double progressPct;
  final int avgFocusMinutes;
}

class _PartyRowData {
  const _PartyRowData({
    required this.nickname,
    required this.subtitle,
    required this.avatarId,
    required this.isSelf,
    required this.runMeters,
  });

  final String nickname;
  final String subtitle;
  final String avatarId;
  final bool isSelf;
  final double runMeters;
}

class _PartyHero extends StatelessWidget {
  const _PartyHero({
    required this.route,
    required this.members,
    required this.partnerCount,
    required this.tokens,
  });

  final Route route;
  final List<_PartyRowData> members;
  final int partnerCount;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    const double avatarSize = 58;
    const double overlap = 12;
    final double rowWidth = members.isEmpty
        ? 0
        : avatarSize + (members.length - 1) * (avatarSize - overlap);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
      decoration: BoxDecoration(
        // 结伴合影固定深色底（对齐 design-demo `.pfs-hero` 的 --ink），
        // 白字在明暗两套主题下都可读，避免深色主题 ctaBg 变浅导致白底白字。
        color: const Color(0xFF111113),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.partySettleHeroLabel,
            style: AppTextStyles.mono(
              size: 9.5,
              letterSpacing: 2.6,
              color: const Color(0x8CFFFFFF),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: avatarSize,
            width: rowWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                for (int i = 0; i < members.length; i++)
                  Positioned(
                    left: i * (avatarSize - overlap),
                    child: _HeroAvatar(
                      avatarId: members[i].avatarId,
                      isSelf: members[i].isSelf,
                      size: avatarSize,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.partySettleHeroTitle(route.name),
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 22,
              weight: FontWeight.w800,
              letterSpacing: -0.4,
              color: const Color(0xFFFFFFFF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.partySettleHeroMeta(
              now,
              partnerCount,
              route.distanceKm.toStringAsFixed(1),
            ),
            style: AppTextStyles.mono(
              size: 11.5,
              color: const Color(0xB3FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar({
    required this.avatarId,
    required this.isSelf,
    required this.size,
  });

  final String avatarId;
  final bool isSelf;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Widget avatar = PartyAvatar(
      avatarId: isSelf ? 'dark' : avatarId,
      size: size,
    );
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelf ? const Color(0xFFFFFFFF) : const Color(0x33FFFFFF),
        border: Border.all(
          color: isSelf ? const Color(0xFFFFFFFF) : const Color(0x66FFFFFF),
          width: 1.5,
        ),
      ),
      child: avatar,
    );
  }
}

class _PartyStatsCard extends StatelessWidget {
  const _PartyStatsCard({
    required this.summary,
    required this.startLabel,
    required this.finishLabel,
    required this.tokens,
  });

  final _PartySummary summary;
  final String startLabel;
  final String finishLabel;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _StatItem(
                value: formatDistance(summary.teamTotalMeters),
                label: l10n.partySettleTotalDistance,
                tokens: tokens,
              ),
              _StatItem(
                value: '${summary.avgFocusMinutes} min',
                label: l10n.partySettleAvgFocus,
                tokens: tokens,
              ),
              _StatItem(
                value: l10n.partySizeOption(summary.partnerCount),
                label: l10n.partySettlePartners,
                tokens: tokens,
              ),
              _StatItem(
                value: '${summary.progressPct.toStringAsFixed(1)}%',
                label: l10n.partySettleProgress,
                tokens: tokens,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProgressStrip(
            factor: (summary.progressPct / 100).clamp(0.0, 1.0),
            leftLabel: l10n.partySettleStartLabel(startLabel),
            rightLabel: l10n.partySettleProgressLabel(
              finishLabel,
              summary.progressPct.toStringAsFixed(1),
            ),
            tokens: tokens,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mono(
              size: 15,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({
    required this.factor,
    required this.leftLabel,
    required this.rightLabel,
    required this.tokens,
  });

  final double factor;
  final String leftLabel;
  final String rightLabel;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 8,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: factor,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Text(
              leftLabel,
              style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
            ),
            const Spacer(),
            Text(
              rightLabel,
              style: AppTextStyles.mono(size: 10.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ],
    );
  }
}

class _PartyMemberList extends StatelessWidget {
  const _PartyMemberList({required this.rows, required this.tokens});

  final List<_PartyRowData> rows;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) Container(height: 1, color: tokens.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  PartyAvatar(avatarId: rows[i].avatarId, size: 34),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          rows[i].isSelf
                              ? l10n.partyMemberSelfName(rows[i].nickname)
                              : rows[i].nickname,
                          style: AppTextStyles.sans(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          rows[i].subtitle,
                          style: AppTextStyles.sans(
                            size: 10.5,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(rows[i].runMeters / 1000).toStringAsFixed(1)} km',
                    style: AppTextStyles.mono(
                      size: 13,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.busy,
    required this.onPoster,
    required this.onAgain,
    required this.onHome,
    required this.tokens,
  });

  final bool busy;
  final VoidCallback onPoster;
  final VoidCallback onAgain;
  final VoidCallback onHome;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.bgCanvas.withValues(alpha: 0),
            tokens.bgCanvas,
            tokens.bgCanvas,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            key: const Key('party-settle-generate'),
            label: l10n.partySettleGeneratePoster,
            expand: true,
            icon: const Icon(LucideIcons.download, size: 16),
            onPressed: busy ? null : onPoster,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const Key('party-settle-again'),
                  label: l10n.settlementAgain,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: onAgain,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  key: const Key('party-settle-home'),
                  label: l10n.partySettleGoHome,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: onHome,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PosterPreview extends StatelessWidget {
  const _PosterPreview({
    required this.bytes,
    required this.busy,
    required this.onClose,
    required this.onSave,
    required this.onShare,
    required this.tokens,
  });

  final Uint8List bytes;
  final bool busy;
  final VoidCallback onClose;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xE6000000),
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(bytes, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: l10n.partySettleSaveToGallery,
                              variant: AppButtonVariant.outline,
                              height: 44,
                              expand: true,
                              icon: const Icon(LucideIcons.download, size: 15),
                              onPressed: busy ? null : onSave,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppButton(
                              label: l10n.commonShare,
                              height: 44,
                              expand: true,
                              icon: const Icon(LucideIcons.share, size: 15),
                              onPressed: busy ? null : onShare,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppButton(
                        label: l10n.commonClose,
                        variant: AppButtonVariant.ghost,
                        onPressed: onClose,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
