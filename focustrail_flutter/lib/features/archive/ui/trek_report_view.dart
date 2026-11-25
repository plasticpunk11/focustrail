import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../shared/map/trail_map.dart';

/// 旅程报告覆盖层（Phase 7：替代 Phase 4 的页级回放入口）。
///
/// 对齐 Web `ArchiveView` 的 report modal：回放地图 + 指标 + 分段明细。
class TrekReportView extends ConsumerStatefulWidget {
  const TrekReportView({super.key, required this.trekId});

  final String trekId;

  @override
  ConsumerState<TrekReportView> createState() => _TrekReportViewState();
}

class _TrekReportViewState extends ConsumerState<TrekReportView> {
  double _replayMeters = 0;
  bool _isReplaying = false;
  bool _initialized = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final List<FocusSession> sessions =
        ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();

    Trek? trek;
    for (final Trek item in treks) {
      if (item.id == widget.trekId) {
        trek = item;
        break;
      }
    }
    final Route? route = trek == null ? null : catalog?.routeById(trek.routeId);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (trek == null || route == null) {
      return _MissingReport(tokens: tokens, onClose: () => _close());
    }

    if (!_initialized) {
      // 打开时展示全程（对齐 Web：`setReplayMeters(route.distanceKm * 1000)`）。
      _replayMeters = route.totalMeters;
      _initialized = true;
    }

    final List<FocusSession> reportSessions = sessions
        .where((FocusSession s) => s.trekId == trek!.id)
        .toList(growable: false);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 56,
                  child: Row(
                    children: <Widget>[
                      Semantics(
                        button: true,
                        label: '返回',
                        child: InkResponse(
                          onTap: _close,
                          radius: 22,
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(Icons.arrow_back_ios_new, size: 18),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '旅程报告',
                              style: AppTextStyles.sans(
                                size: 11,
                                color: tokens.inkMuted,
                              ),
                            ),
                            Text(
                              route.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.editorial(
                                size: 17,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: tokens.hairline),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: <Widget>[
                              SizedBox(
                                height: 230,
                                child: TrailMap(
                                  mode: TrailMapMode.replay,
                                  mapStyle: settings.mapStyle,
                                  theme: settings.theme,
                                  route: route,
                                  landmarks: catalog.landmarks,
                                  walkedMeters: _replayMeters,
                                  onChangeMapStyle: _onMapStyle,
                                  controlsInsets: const EdgeInsets.only(
                                    top: 10,
                                    right: 10,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.bgSurface,
                                  border: Border(
                                    top: BorderSide(color: tokens.hairline),
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        '回放进度：'
                                        '${(_replayMeters / 1000).toStringAsFixed(2)} / '
                                        '${route.distanceKm.toStringAsFixed(1)} km',
                                        style: AppTextStyles.mono(
                                          size: 11,
                                          color: tokens.inkSecondary,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _toggleReplay(route),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: tokens.ctaBg,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Icon(
                                              _isReplaying
                                                  ? Icons.replay
                                                  : Icons.play_arrow,
                                              size: 13,
                                              color: tokens.ctaInk,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              _isReplaying ? '重播中' : '回放轨迹',
                                              style: AppTextStyles.sans(
                                                size: 11,
                                                weight: FontWeight.w500,
                                                color: tokens.ctaInk,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Slider(
                        value: math
                            .min(
                              1,
                              route.totalMeters <= 0
                                  ? 0
                                  : _replayMeters / route.totalMeters,
                            )
                            .toDouble(),
                        onChanged: (double value) {
                          _timer?.cancel();
                          setState(() {
                            _isReplaying = false;
                            _replayMeters = value * route.totalMeters;
                          });
                        },
                        activeColor: tokens.inkPrimary,
                        inactiveColor: tokens.bgElevated,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          _Metric(
                            tokens: tokens,
                            label: '总投入',
                            value: formatDurationCompact(
                              trek.focusSecondsTotal,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _Metric(
                            tokens: tokens,
                            label: '分心次数',
                            value: '${trek.distractionCount} 次',
                          ),
                          const SizedBox(width: 10),
                          _Metric(
                            tokens: tokens,
                            label: '放弃断点',
                            value: '${trek.abandonCount} 次',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '专注分段记录',
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w500,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (reportSessions.isEmpty)
                        Text(
                          '暂无分段明细',
                          style: AppTextStyles.sans(
                            size: 12,
                            color: tokens.inkMuted,
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: tokens.bgSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: tokens.hairline),
                          ),
                          child: Column(
                            children: <Widget>[
                              for (
                                int index = 0;
                                index < reportSessions.length;
                                index += 1
                              ) ...<Widget>[
                                if (index > 0)
                                  Divider(height: 1, color: tokens.hairline),
                                _SessionRow(
                                  session: reportSessions[index],
                                  tagName: _tagName(
                                    tags,
                                    reportSessions[index].tagId,
                                  ),
                                  tokens: tokens,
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
      ),
    );
  }

  String _tagName(List<FocusTag> tags, String? tagId) {
    for (final FocusTag tag in tags) {
      if (tag.id == tagId) return tag.name;
    }
    return '静心探索';
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .close(TrekReportOverlay(trekId: widget.trekId));
  }

  void _onMapStyle(MapStyle style) {
    unawaited(
      ref
          .read(focusStoreProvider)
          .updateSettings(
            (UserSettings current) => current.copyWith(mapStyle: style),
          ),
    );
  }

  void _toggleReplay(Route route) {
    _timer?.cancel();
    if (_isReplaying) {
      setState(() => _isReplaying = false);
      return;
    }
    setState(() {
      _replayMeters = 0;
      _isReplaying = true;
    });
    // 对齐 Web：60ms 步进，60 步播完全程。
    _timer = Timer.periodic(const Duration(milliseconds: 60), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _replayMeters += route.totalMeters / 60;
        if (_replayMeters >= route.totalMeters) {
          _replayMeters = route.totalMeters;
          _isReplaying = false;
          timer.cancel();
        }
      });
    });
  }
}

class _MissingReport extends StatelessWidget {
  const _MissingReport({required this.tokens, required this.onClose});

  final DesignTokens tokens;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                '报告已不存在',
                style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: onClose, child: const Text('返回')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final DesignTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.tagName,
    required this.tokens,
  });

  final FocusSession session;
  final String tagName;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final DateTime? ended = DateTime.tryParse(session.endedAt)?.toLocal();
    final String date = ended == null ? session.endedAt : formatMonthDay(ended);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$date · $tagName',
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '有效 ${(session.effectiveSeconds / 60).round()} 分钟 · '
                  '分心 ${session.distractCount} 次',
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          Text(
            '+${formatDistance(session.metersEarned)}',
            style: AppTextStyles.mono(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
