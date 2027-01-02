import 'package:flutter/widgets.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/theme/text_styles.dart';

/// 通用横向标尺（time-scrubber 视觉，参考 bencho.dev；只取视觉、不引库）。
///
/// 供「出发配置」时长标尺使用（课表编辑已改为自绘时刻轴）。
/// 通过 [format] 定制刻度文本、[suffixBuilder] 追加区间尾标（如 `→ 20:45`）。
class AppScrubber extends StatefulWidget {
  const AppScrubber({
    super.key,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.onChanged,
    this.majorEvery = 30,
    this.tickWidth = 16,
    this.rulerHeight = 74,
    this.format,
    this.unitLabel,
    this.suffixBuilder,
    this.valueKey,
    this.rulerKey,
    this.valueFontSize = 42,
  });

  final int min;
  final int max;
  final int step;
  final int value;
  final ValueChanged<int> onChanged;
  final int majorEvery;
  final double tickWidth;
  final double rulerHeight;
  final String Function(int value)? format;
  final String? unitLabel;
  final String Function(int value)? suffixBuilder;
  final Key? valueKey;
  final Key? rulerKey;
  final double valueFontSize;

  @override
  State<AppScrubber> createState() => _AppScrubberState();
}

class _AppScrubberState extends State<AppScrubber> {
  late final ScrollController _controller;
  late int _index;

  int get _count => ((widget.max - widget.min) / widget.step).round();

  int _indexForValue(int v) =>
      (((v - widget.min) / widget.step).round()).clamp(0, _count).toInt();

  String _format(int v) => widget.format?.call(v) ?? _defaultFormat(v);

  static String _defaultFormat(int minutes) {
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    return '$h:${m.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _index = _indexForValue(widget.value);
    _controller = ScrollController(
      initialScrollOffset: _index * widget.tickWidth,
    );
    _controller.addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(covariant AppScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool geometryChanged =
        oldWidget.min != widget.min ||
        oldWidget.max != widget.max ||
        oldWidget.step != widget.step;
    if (!geometryChanged && oldWidget.value == widget.value) return;

    // 外部写入的值（预设 / 撤销 / 快照恢复）要同步到标尺。
    // 拖动产生的重建里 `_index` 已经等于目标值，这里会跳过，不打断手势。
    final int target = _indexForValue(widget.value);
    if (target == _index) return;
    _index = target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      _controller.jumpTo(
        (target * widget.tickWidth)
            .clamp(0.0, _controller.position.maxScrollExtent)
            .toDouble(),
      );
    });
  }

  void _handleScroll() {
    if (!_controller.hasClients) return;
    final int idx = (_controller.offset / widget.tickWidth)
        .round()
        .clamp(0, _count)
        .toInt();
    if (idx != _index) {
      setState(() => _index = idx);
      widget.onChanged(widget.min + idx * widget.step);
    }
  }

  Future<void> _snap() async {
    if (!_controller.hasClients) return;
    final int idx = (_controller.offset / widget.tickWidth)
        .round()
        .clamp(0, _count)
        .toInt();
    final double target = (idx * widget.tickWidth)
        .clamp(0.0, _controller.position.maxScrollExtent)
        .toDouble();
    if ((_controller.offset - target).abs() > 0.5) {
      if (MotionTokens.reducedMotionOf(context)) {
        _controller.jumpTo(target);
        return;
      }
      await _controller.animateTo(
        target,
        duration: MotionTokens.viewIn,
        curve: MotionTokens.easeOutStrong,
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final int current = widget.min + _index * widget.step;
    final String? suffix = widget.suffixBuilder?.call(current);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 6,
          runSpacing: 2,
          children: <Widget>[
            Text(
              _format(current),
              key: widget.valueKey,
              style: AppTextStyles.numeric(
                size: widget.valueFontSize,
                weight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            if (suffix != null)
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Text(
                  suffix,
                  style: AppTextStyles.numeric(
                    size: 16,
                    color: tokens.textMuted,
                  ),
                ),
              ),
            if (widget.unitLabel != null)
              Text(
                widget.unitLabel!,
                style: AppTextStyles.caption(color: tokens.textMuted),
              ),
          ],
        ),
        SizedBox(
          height: widget.rulerHeight,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double pad = ((constraints.maxWidth - widget.tickWidth) / 2)
                  .clamp(0.0, double.infinity)
                  .toDouble();
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification notification) {
                        if (notification is ScrollEndNotification) {
                          _snap();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        key: widget.rulerKey,
                        controller: _controller,
                        scrollDirection: Axis.horizontal,
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: pad),
                        itemExtent: widget.tickWidth,
                        itemCount: _count + 1,
                        itemBuilder: (BuildContext context, int i) {
                          final int m = widget.min + i * widget.step;
                          final bool major = m % widget.majorEvery == 0;
                          return Align(
                            alignment: Alignment.bottomCenter,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: major ? 1.5 : 1,
                                  height: major ? 22 : 10,
                                  color: major
                                      ? tokens.textSecondary
                                      : tokens.borderHairline,
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  height: 16,
                                  child: major
                                      ? OverflowBox(
                                          maxWidth: 72,
                                          child: Text(
                                            _format(m),
                                            style: AppTextStyles.numeric(
                                              size: 11,
                                              color: tokens.textMuted,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 2,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 2,
                        height: 48,
                        decoration: BoxDecoration(
                          color: tokens.textPrimary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
