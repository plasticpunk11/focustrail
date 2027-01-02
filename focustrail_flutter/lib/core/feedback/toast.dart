import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../theme/design_tokens.dart';
import '../theme/glass_tokens.dart';
import '../theme/layout.dart';
import '../theme/motion_tokens.dart';
import '../theme/text_styles.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_surface.dart';

/// 同文案防连击窗口：同一 key 在该真实时间窗口内只显示一次。
///
/// 使用时间窗口而非 Timer，避免给调用方（尤其 widget 测试）留下待清理的
/// 挂起计时器；窗口过后再次触发仍会正常显示。
const Duration _toastDedupeWindow = Duration(milliseconds: 1500);
String? _lastToastKey;
DateTime? _lastToastAt;

/// Toast 自动消失时长（`docs/design.md` §3.9.3：2.5–3s）。
const Duration _defaultToastDuration = Duration(milliseconds: 2800);

/// 同屏最多保留的 Toast 数量。
const int _maxVisibleToasts = 3;

/// 全局 Toast 入口：委托给根级 [AppToastHost]（B6 统一玻璃 Toast）。
///
/// - 非模态、不抢焦点、不阻塞操作：整个提示层不参与命中测试；
/// - `glass.thick`（含 `solid` 回退）、`radius.sm` 12、最大宽 360；
/// - 2.8s 自动消失；destructive 用 `status.danger` 图标 + `text.primary` 文字；
/// - 通过 `liveRegion` 播报；同一文案在 [dedupeKey] / 标题 + 文案去重。
void showAppToast(
  BuildContext context, {
  required String message,
  String? title,
  bool destructive = false,
  Duration? duration,
  String? dedupeKey,
}) {
  final AppToastHostState? host = AppToastHost.maybeOf(context);
  if (host == null) return;

  final String key = dedupeKey ?? '${title ?? ''}\u0000$message';
  final DateTime now = DateTime.now();
  final DateTime? lastAt = _lastToastAt;
  if (key == _lastToastKey &&
      lastAt != null &&
      now.difference(lastAt) < _toastDedupeWindow) {
    return;
  }
  _lastToastKey = key;
  _lastToastAt = now;

  host.show(
    message: message,
    title: title,
    destructive: destructive,
    duration: duration ?? _defaultToastDuration,
  );
}

class _ToastEntry {
  _ToastEntry({
    required this.id,
    required this.message,
    required this.title,
    required this.destructive,
    required this.duration,
  });

  final int id;
  final String message;
  final String? title;
  final bool destructive;
  final Duration duration;
  Timer? timer;
  bool exiting = false;
}

/// 根级 Toast 宿主：挂在 `FocusTrailApp` builder 中（AppFrame 之上），
/// 覆盖层关闭 / 路由切换时仍保持可见。
class AppToastHost extends StatefulWidget {
  const AppToastHost({super.key, required this.child});

  final Widget child;

  static AppToastHostState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<AppToastHostState>();

  @override
  State<AppToastHost> createState() => AppToastHostState();
}

class AppToastHostState extends State<AppToastHost> {
  final List<_ToastEntry> _entries = <_ToastEntry>[];
  int _nextId = 0;

  void show({
    required String message,
    String? title,
    bool destructive = false,
    required Duration duration,
  }) {
    if (!mounted) return;
    final _ToastEntry entry = _ToastEntry(
      id: _nextId++,
      message: message,
      title: title,
      destructive: destructive,
      duration: duration,
    );
    entry.timer = Timer(duration, () => _dismiss(entry.id));
    final List<_ToastEntry> next = <_ToastEntry>[..._entries, entry];
    while (next.length > _maxVisibleToasts) {
      final _ToastEntry dropped = next.removeAt(0);
      dropped.timer?.cancel();
    }
    setState(() {
      _entries
        ..clear()
        ..addAll(next);
    });
  }

  void _dismiss(int id) {
    if (!mounted) return;
    final int index = _entries.indexWhere((_ToastEntry e) => e.id == id);
    if (index < 0 || _entries[index].exiting) return;
    _entries[index].timer?.cancel();
    setState(() => _entries[index].exiting = true);
  }

  void _remove(int id) {
    if (!mounted) return;
    final int index = _entries.indexWhere((_ToastEntry e) => e.id == id);
    if (index < 0) return;
    _entries[index].timer?.cancel();
    setState(() => _entries.removeAt(index));
  }

  @override
  void dispose() {
    for (final _ToastEntry entry in _entries) {
      entry.timer?.cancel();
    }
    _entries.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 让 Toast 浮在常驻底栏上方（与 JournalFeedback 的 bottom 92 同基准），
    // 并随键盘上移；底栏让位 / 全屏覆盖层时仍保持同一安全高度。
    final double bottom =
        BottomNav.reservedHeight(context) +
        AppSpacing.s2 +
        MediaQuery.viewInsetsOf(context).bottom;
    return Stack(
      children: <Widget>[
        widget.child,
        if (_entries.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                  bottom,
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      for (final _ToastEntry entry in _entries)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.s2),
                          child: _ToastCard(
                            key: ValueKey<int>(entry.id),
                            entry: entry,
                            exiting: entry.exiting,
                            onDismissed: () => _remove(entry.id),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    super.key,
    required this.entry,
    required this.exiting,
    required this.onDismissed,
  });

  final _ToastEntry entry;
  final bool exiting;
  final VoidCallback onDismissed;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MotionTokens.toastIn,
    );
    _controller.addStatusListener(_handleStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MotionTokens.reducedMotionOf(context);
    if (_started) return;
    _started = true;
    _controller.duration = _reduceMotion
        ? MotionTokens.reducedFade
        : MotionTokens.toastIn;
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant _ToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.exiting && !oldWidget.exiting) {
      _controller.duration = _reduceMotion
          ? MotionTokens.reducedFade
          : MotionTokens.lightOut;
      _controller.animateBack(0);
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && widget.exiting) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final sem = tokens.semantic;
    final _ToastEntry entry = widget.entry;

    final Widget textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (entry.title != null) ...<Widget>[
          Text(
            entry.title!,
            style: AppTextStyles.label(color: sem.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s1),
        ],
        Text(entry.message, style: AppTextStyles.body(color: sem.textPrimary)),
      ],
    );

    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: GlassSurface(
        key: const ValueKey<String>('app-toast-surface'),
        variant: GlassVariant.thick,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        showShadow: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (entry.destructive) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: KubaiLineIcon(
                  KubaiLineIcons.triangleAlert,
                  size: 18,
                  color: sem.statusDanger,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
            ],
            Flexible(child: textBlock),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      child: FadeTransition(opacity: _controller, child: content),
    );
  }
}
