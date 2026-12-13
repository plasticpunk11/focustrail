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

  Future<void> _generatePoster(_PartySummary summary) async {
    if (_posterBusy) return;
    setState(() => _posterBusy = true);
    try {
      final Uint8List bytes = await renderPartyPosterPng(
        route: _result.route,
        members: summary.posterMembers,
        teamTotalMeters: summary.teamTotalMeters,
        partnerCount: summary.partnerCount,
        progressPct: summary.progressPct,
        date: DateTime.now(),
      );
      if (!mounted) return;
      setState(() => _posterBytes = bytes);
    } on Object catch (error) {
      if (mounted) {
        showAppToast(context, message: '结伴合影生成失败：$error');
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
      if (mounted) showAppToast(context, message: '已保存到相册');
    } on Object catch (error) {
      if (mounted) showAppToast(context, message: '保存失败：$error');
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
        text:
            '${_result.route.name} · '
            '今天，我们一起走了 ${formatDistance(summary.teamTotalMeters)}',
      );
    } on Object catch (error) {
      if (mounted) showAppToast(context, message: '分享失败：$error');
    } finally {
      if (mounted) setState(() => _posterBusy = false);
    }
  }

  _PartySummary _summary(PartyState party) {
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
        nickname: self?.nickname ?? '山行者',
        runMeters: selfRun,
        isSelf: true,
        avatarId: self?.avatarId ?? 'dark',
        subtitle: '队长 · 全程在线',
      ),
      for (final TeammateSnapshot t in party.teammates)
        PartyPosterMember(
          nickname: byId[t.memberId]?.nickname ?? '队友',
          runMeters: t.runWalkedMeters,
          isSelf: false,
          avatarId: byId[t.memberId]?.avatarId ?? 'soft',
          subtitle: _statusSubtitle(t.status),
        ),
    ];

    final List<_PartyRowData> rows = <_PartyRowData>[
      _PartyRowData(
        nickname: self?.nickname ?? '山行者',
        subtitle: '队长 · 全程在线',
        avatarId: self?.avatarId ?? 'dark',
        isSelf: true,
        runMeters: selfRun,
      ),
      for (final TeammateSnapshot t in party.teammates)
        _PartyRowData(
          nickname: byId[t.memberId]?.nickname ?? '队友',
          subtitle: _statusSubtitle(t.status),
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

    return _PartySummary(
      posterMembers: posterMembers,
      rows: rows,
      teamTotalMeters: teamTotal,
      partnerCount: party.members.length,
      progressPct: progressPct,
      avgFocusMinutes: avgMinutes,
    );
  }

  static String _statusSubtitle(TeammateStatus status) => switch (status) {
    TeammateStatus.focusing => '一路专注',
    TeammateStatus.resting => '中途在路边歇了一会儿',
    TeammateStatus.arrived => '已抵达终点',
    TeammateStatus.offline => '离线',
    TeammateStatus.joined => '中途加入 · 从起点出发',
  };

  @override
  Widget build(BuildContext context) {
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
                '队伍已结束',
                style: AppTextStyles.sans(
                  size: 14,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: '回到旅程',
                variant: AppButtonVariant.ghost,
                onPressed: _goHome,
              ),
            ],
          ),
        ),
      );
    }

    final _PartySummary summary = _summary(party);
    final String startLabel = _result.route.milestones.isEmpty
        ? '起点'
        : _result.route.milestones.first.name;
    final String finishLabel = _result.route.milestones.isEmpty
        ? '终点'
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
                      '今天，你们一起走了 ${formatDistance(summary.teamTotalMeters)}',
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
    final DateTime now = DateTime.now();
    final String dateStr =
        '${now.year}.${pad2(now.month)}.${pad2(now.day)}';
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
            '结伴合影 · PARTY TREK',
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
            '${route.name} · 一起走过的路',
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
            '$dateStr · $partnerCount 人同行 · '
            '${route.distanceKm.toStringAsFixed(1)}km',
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
                label: '队伍总里程',
                tokens: tokens,
              ),
              _StatItem(
                value: '${summary.avgFocusMinutes} min',
                label: '共同专注',
                tokens: tokens,
              ),
              _StatItem(
                value: '${summary.partnerCount} 人',
                label: '同行伙伴',
                tokens: tokens,
              ),
              _StatItem(
                value: '${summary.progressPct.toStringAsFixed(1)}%',
                label: '队伍进度',
                tokens: tokens,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProgressStrip(
            factor: (summary.progressPct / 100).clamp(0.0, 1.0),
            leftLabel: '$startLabel · 起点',
            rightLabel:
                '$finishLabel · 已行 ${summary.progressPct.toStringAsFixed(1)}%',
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
              style: AppTextStyles.mono(
                size: 10.5,
                color: tokens.inkSecondary,
              ),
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
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0)
              Container(height: 1, color: tokens.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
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
                              ? '${rows[i].nickname}（我）'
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
            label: '生成结伴合影',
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
                  label: '再来一次',
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: onAgain,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  key: const Key('party-settle-home'),
                  label: '回到旅程',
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
                              label: '保存到相册',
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
                              label: '分享',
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
                        label: '关闭',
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