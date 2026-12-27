import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/world_now.dart';
import '../../../../domain/services/world_now_engine.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 探索页「远方此刻」底部悬浮卡：始终显示世界地点，不随选中路线切换。
///
/// 约 6–8 秒轮换一条（按 [WorldNowEngine.rotationIndex] 确定性选择）；
/// 展开后暂停轮换；空目录时隐藏；尊重减少动效。
class ExploreWorldNowCard extends StatefulWidget {
  const ExploreWorldNowCard({super.key, required this.catalog, this.clock});

  final TrailCatalog catalog;
  final DateTime Function()? clock;

  @override
  State<ExploreWorldNowCard> createState() => _ExploreWorldNowCardState();
}

class _ExploreWorldNowCardState extends State<ExploreWorldNowCard> {
  Timer? _timer;
  bool _expanded = false;
  bool _reduceMotion = false;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: WorldNowEngine.rotationSlotSeconds),
      (_) {
        if (!mounted || _expanded || _reduceMotion) return;
        setState(() {});
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WorldNowEngine engine = WorldNowEngine(catalog: widget.catalog);
    final List<WorldMoment> moments = engine.exploreMoments(_now);
    if (moments.isEmpty) return const SizedBox.shrink();
    final int index = engine.rotationIndex(_now, moments.length);
    final WorldMoment current = moments[index];
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GestureDetector(
                key: const Key('explore-world-now-toggle'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  children: <Widget>[
                    Icon(
                      LucideIcons.globe,
                      size: 15,
                      color: tokens.inkSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.exploreWorldNowTitle,
                      style: AppTextStyles.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _expanded
                          ? const SizedBox.shrink()
                          : AnimatedSwitcher(
                              duration: _reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 300),
                              child: Text(
                                '${current.place.shortLabel} · ${WorldNowEngine.formatLocalTime(current.localTime)} · ${current.event?.title ?? ''}',
                                key: ValueKey<String>(current.place.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.sans(
                                  size: 11.5,
                                  color: tokens.inkPrimary,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _expanded
                          ? LucideIcons.chevronDown
                          : LucideIcons.chevronUp,
                      size: 15,
                      color: tokens.inkMuted,
                    ),
                  ],
                ),
              ),
              if (!_expanded) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  current.event?.line ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ] else ...<Widget>[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final WorldMoment moment in moments)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                SizedBox(
                                  width: 44,
                                  child: Text(
                                    WorldNowEngine.formatLocalTime(
                                      moment.localTime,
                                    ),
                                    style: AppTextStyles.mono(
                                      size: 10,
                                      color: tokens.inkMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        '${moment.place.shortLabel} · ${moment.event?.title ?? ''}',
                                        style: AppTextStyles.sans(
                                          size: 11.5,
                                          weight: FontWeight.w600,
                                          color: tokens.inkPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        moment.event?.line ?? '',
                                        style: AppTextStyles.sans(
                                          size: 10.5,
                                          height: 1.4,
                                          color: tokens.inkSecondary,
                                        ),
                                      ),
                                      if (moment.event != null) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Text(
                                          '${l10n.worldNowSeasonTag} · ${moment.event!.sourceNote}',
                                          style: AppTextStyles.sans(
                                            size: 9.5,
                                            color: tokens.inkMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
