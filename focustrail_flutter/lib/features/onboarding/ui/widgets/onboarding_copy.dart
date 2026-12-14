import 'package:flutter/widgets.dart';

import '../../../../core/theme/text_styles.dart';
import '../onboarding_theme.dart';
import '../onboarding_timeline.dart';

/// 通用「上浮淡入」：位移 10px + 透明度，页内文案统一用它。
class OnbRise extends StatelessWidget {
  const OnbRise({
    super.key,
    required this.progress,
    required this.child,
    this.distance = 10,
  });

  final Animation<double> progress;
  final Widget child;
  final double distance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double t = progress.value.clamp(0.0, 1.0).toDouble();
        if (t >= 1) {
          return child!;
        }
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, distance * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

/// 眉标：`01 选路`。序号用强调色，标签用弱化墨色。
class OnbKicker extends StatelessWidget {
  const OnbKicker({
    super.key,
    required this.index,
    required this.label,
    required this.progress,
  });

  final String index;
  final String label;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return OnbRise(
      progress: progress,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            index,
            style: AppTextStyles.mono(
              size: 10,
              weight: FontWeight.w600,
              letterSpacing: 1,
              color: palette.accent,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppTextStyles.mono(
              size: 10,
              height: 1.4,
              letterSpacing: 1.3,
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 两行标题：每行在遮罩里向上浮出，行间错峰 [staggerMs]。
///
/// 文案用 `\n` 分行；万一某语言自动折行，`FractionalTranslation` 仍按实际
/// 行高位移，不会出现半截被裁掉的情况。
class OnbTitle extends StatefulWidget {
  const OnbTitle({
    super.key,
    required this.text,
    required this.controller,
    required this.timelineMs,
    this.startMs = 160,
    this.durationMs = 900,
    this.staggerMs = 70,
    this.size = 30,
    this.height = 1.32,
    this.color,
  });

  final String text;
  final AnimationController controller;
  final int timelineMs;
  final int startMs;
  final int durationMs;
  final int staggerMs;
  final double size;
  final double height;
  final Color? color;

  @override
  State<OnbTitle> createState() => _OnbTitleState();
}

class _OnbTitleState extends State<OnbTitle> {
  late List<String> _lines;
  late List<CurvedAnimation> _linesProgress;

  @override
  void initState() {
    super.initState();
    _buildAnimations();
  }

  @override
  void didUpdateWidget(OnbTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.startMs != widget.startMs ||
        oldWidget.staggerMs != widget.staggerMs) {
      _disposeAnimations();
      _buildAnimations();
    }
  }

  void _buildAnimations() {
    _lines = widget.text.split('\n');
    _linesProgress = <CurvedAnimation>[
      for (int i = 0; i < _lines.length; i += 1)
        CurvedAnimation(
          parent: widget.controller,
          curve: onbInterval(
            widget.startMs + i * widget.staggerMs,
            widget.startMs + i * widget.staggerMs + widget.durationMs,
            widget.timelineMs,
          ),
        ),
    ];
  }

  void _disposeAnimations() {
    for (final CurvedAnimation animation in _linesProgress) {
      animation.dispose();
    }
  }

  @override
  void dispose() {
    _disposeAnimations();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    final TextStyle style = AppTextStyles.editorial(
      size: widget.size,
      weight: FontWeight.w600,
      height: widget.height,
      letterSpacing: -0.02 * widget.size,
      color: widget.color ?? palette.ink,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < _lines.length; i += 1)
          ClipRect(
            child: AnimatedBuilder(
              animation: _linesProgress[i],
              builder: (BuildContext context, Widget? child) =>
                  FractionalTranslation(
                    translation: Offset(0, 1 - _linesProgress[i].value),
                    child: child,
                  ),
              child: Text(_lines[i], style: style),
            ),
          ),
      ],
    );
  }
}

/// 正文：最多两行，行高 1.78，宽度上限 306。
class OnbBody extends StatelessWidget {
  const OnbBody({
    super.key,
    required this.text,
    required this.progress,
    this.maxWidth = 306,
  });

  final String text;
  final Animation<double> progress;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return OnbRise(
      progress: progress,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Text(
          text,
          style: AppTextStyles.sans(
            size: 13,
            height: 1.78,
            color: palette.inkSecondary,
          ),
        ),
      ),
    );
  }
}

/// 页脚小字：等宽、字距略宽、弱化色。
class OnbFootnote extends StatelessWidget {
  const OnbFootnote({super.key, required this.text, required this.progress});

  final String text;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return OnbRise(
      progress: progress,
      child: Text(
        text,
        style: AppTextStyles.mono(
          size: 9.5,
          height: 1.5,
          letterSpacing: 0.8,
          color: palette.inkMuted.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}
