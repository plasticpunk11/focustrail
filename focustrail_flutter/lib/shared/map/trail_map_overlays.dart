// `trail_map.dart` 的覆盖层 widget part：徽标/图钉/徒步者/队友/控件等自绘组件。
part of 'trail_map.dart';

class _ProjectedMarker {
  const _ProjectedMarker({required this.spec, required this.offset});

  final TrailMarkerSpec spec;
  final Offset offset;
}

/// 聚合簇（30px 白圆 + 数量），点击放大两级。
class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({required this.label, required this.palette});

  final String label;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color background = palette.isDarkSurface
        ? const Color(0xFF1C1C1E)
        : const Color(0xFFFFFFFF);
    final Color foreground = palette.isDarkSurface
        ? const Color(0xFFFFFFFF)
        : palette.strokePrimary;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: palette.labelBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTextStyles.mono(
          size: 11,
          weight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// 漫游地点琥珀光晕圆点（与路线黑白 Pin 区分）。
class _RoamGlowDot extends StatelessWidget {
  const _RoamGlowDot({required this.highlighted, this.size});

  final bool highlighted;
  final double? size;

  static const Color _amber = Color(0xFFF59E0B);
  static const Color _glow = Color(0xFFFFB020);

  @override
  Widget build(BuildContext context) {
    final double diameter = size ?? (highlighted ? 20 : 16);
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _amber,
        border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _glow.withValues(alpha: highlighted ? 0.7 : 0.45),
            blurRadius: highlighted ? 16 : 12,
            spreadRadius: highlighted ? 3 : 1,
          ),
        ],
      ),
    );
  }
}

/// 漫游地点名胶囊（放大后显示）。
class _RoamLabel extends StatelessWidget {
  const _RoamLabel({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  static const Color _amber = Color(0xFFF59E0B);
  static const Color _ink = Color(0xFF3B2A0A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? _amber : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlighted ? _amber : _amber.withValues(alpha: 0.45),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.sans(
          size: 11,
          weight: FontWeight.w600,
          height: 1.15,
          color: highlighted ? const Color(0xFFFFFFFF) : _ink,
        ),
      ),
    );
  }
}

/// 远缩放“漫游地点”聚合胶囊（琥珀点 + 文案 + 可选数量徽标）。
class _RoamClusterCapsule extends StatelessWidget {
  const _RoamClusterCapsule({
    required this.label,
    required this.count,
    required this.highlighted,
  });

  final String label;
  final int count;
  final bool highlighted;

  static const Color _amber = Color(0xFFF59E0B);
  static const Color _ink = Color(0xFF3B2A0A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: count > 1 ? 6 : 12,
        top: 6,
        bottom: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlighted ? _amber : _amber.withValues(alpha: 0.55),
          width: highlighted ? 1.6 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _amber.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _RoamGlowDot(highlighted: false, size: 12),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              height: 1.1,
              color: _ink,
            ),
          ),
          if (count > 1) ...<Widget>[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: _amber,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: AppTextStyles.mono(
                  size: 10.5,
                  height: 1.2,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 控件让位壳：拖动地图时 220ms 淡出并禁止点击。
class _ControlsShell extends StatelessWidget {
  const _ControlsShell({required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return IgnorePointer(
      ignoring: hidden,
      child: AnimatedOpacity(
        opacity: hidden ? 0 : 1,
        duration: reduceMotion ? MotionTokens.reducedFade : MotionTokens.chrome,
        curve: Curves.linear,
        child: child,
      ),
    );
  }
}

/// 探索页 40px 圆形工具钮（图层 / 全球全览）。
class _CircleToolbarButton extends StatelessWidget {
  const _CircleToolbarButton({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.onTap,
    this.surface = MapSurfaceTokens.storybook,
  });

  final DesignTokens tokens;
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  /// 地图内控件表面：跟随底图（Storybook 亮面 / gomap 深色回退）。
  final MapSurfaceTokens surface;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: surface.surface,
            shape: BoxShape.circle,
            border: Border.all(color: surface.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: surface.shadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AppIcon(icon, size: 16, color: surface.ink),
        ),
      ),
    );
  }
}

/// 起点：白晕 + 黑点（放大后仍清晰、不抢镜）。已完成的内点为空心环。
class _StartDot extends StatelessWidget {
  const _StartDot({
    required this.size,
    required this.completed,
    required this.palette,
  });

  final double size;
  final bool completed;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    const Color dot = Color(0xFF0B0B0C);
    final Color halo = palette.isDarkSurface
        ? const Color(0xFFFFFFFF)
        : const Color(0xFFFFFFFF);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: halo,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.18),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: completed ? halo : dot,
            border: completed ? Border.all(color: dot, width: 1.4) : null,
          ),
        ),
      ),
    );
  }
}

/// 终点：细杆三角小旗（形状天然区别于圆点）。
class _FinishFlag extends StatelessWidget {
  const _FinishFlag({required this.size, required this.palette});

  final double size;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.25,
      child: CustomPaint(
        painter: _FinishFlagPainter(
          color: const Color(0xFF0B0B0C),
          halo: palette.isDarkSurface
              ? const Color(0xFFFFFFFF)
              : const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

class _FinishFlagPainter extends CustomPainter {
  const _FinishFlagPainter({required this.color, required this.halo});

  final Color color;
  final Color halo;

  @override
  void paint(Canvas canvas, Size s) {
    final double px = s.width * 0.30;
    final Paint haloStroke = Paint()
      ..color = halo
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final Paint pole = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(px, s.height * 0.10),
      Offset(px, s.height * 0.92),
      haloStroke,
    );
    canvas.drawLine(
      Offset(px, s.height * 0.10),
      Offset(px, s.height * 0.92),
      pole,
    );
    final Path flag = Path()
      ..moveTo(px, s.height * 0.08)
      ..lineTo(s.width * 0.92, s.height * 0.22)
      ..lineTo(px, s.height * 0.36)
      ..close();
    canvas.drawPath(
      flag,
      Paint()
        ..color = halo
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(flag, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FinishFlagPainter old) =>
      old.color != color || old.halo != halo;
}

/// 环线：单点「起止合一」——白晕圆 + 环箭头 + 中心点。
class _LoopMarker extends StatelessWidget {
  const _LoopMarker({required this.size, required this.palette});

  final double size;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LoopPainter(
          color: const Color(0xFF0B0B0C),
          halo: palette.isDarkSurface
              ? const Color(0xFFFFFFFF)
              : const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

class _LoopPainter extends CustomPainter {
  const _LoopPainter({required this.color, required this.halo});

  final Color color;
  final Color halo;

  @override
  void paint(Canvas canvas, Size s) {
    final Offset center = Offset(s.width / 2, s.height / 2);
    canvas.drawCircle(center, s.width * 0.5, Paint()..color = halo);
    final double ar = s.width * 0.34;
    final Paint arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.09
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: ar),
      math.pi * 0.15,
      math.pi * 1.6,
      false,
      arcPaint,
    );
    final double ax = center.dx + ar * math.cos(math.pi * 0.15);
    final double ay = center.dy + ar * math.sin(math.pi * 0.15);
    final Path tri = Path()
      ..moveTo(ax + s.width * 0.10, ay)
      ..lineTo(ax - s.width * 0.02, ay - s.width * 0.09)
      ..lineTo(ax - s.width * 0.02, ay + s.width * 0.09)
      ..close();
    canvas.drawPath(tri, Paint()..color = color);
    canvas.drawCircle(center, s.width * 0.11, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LoopPainter old) =>
      old.color != color || old.halo != halo;
}

/// 全球视角地区入口胶囊：白底 + 地区名 + 条数徽章。
/// 地区胶囊展示名：按 [TrailMarkerSpec.region] 的稳定 id 解析 `mapRegion*` ARB 键。
///
/// `region == null` 的国家胶囊直接用 [TrailMarkerSpec.label]——那条路径的文案
/// 来自内容覆盖层，已按当前 locale 翻译过。
String _regionCapsuleLabel(AppLocalizations l10n, TrailMarkerSpec spec) {
  switch (spec.region) {
    case MapRegion.china:
      return l10n.mapRegionChina;
    case MapRegion.japan:
      return l10n.mapRegionJapan;
    case MapRegion.northAmerica:
      return l10n.mapRegionNorthAmerica;
    case MapRegion.europe:
      return l10n.mapRegionEurope;
    case MapRegion.oceania:
      return l10n.mapRegionOceania;
    case MapRegion.southAmerica:
      return l10n.mapRegionSouthAmerica;
    case MapRegion.africa:
      return l10n.mapRegionAfrica;
    case MapRegion.himalaya:
      return l10n.mapRegionHimalaya;
    case null:
      return spec.label ?? '';
  }
}

class _RegionCapsule extends StatelessWidget {
  const _RegionCapsule({
    required this.name,
    required this.count,
    required this.palette,
  });

  final String name;
  final int count;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color halo = palette.isDarkSurface
        ? const Color(0xFFFFFFFF)
        : const Color(0xFFFFFFFF);
    final Color ink = palette.isDarkSurface
        ? const Color(0xFFF4F4F2)
        : const Color(0xFF0B0B0C);
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 8, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: halo,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ink.withValues(alpha: 0.12)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            name,
            style: AppTextStyles.sans(
              size: 12.5,
              weight: FontWeight.w600,
              height: 1.1,
              color: ink,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.mono(size: 10.5, height: 1.2, color: halo),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelBadge extends StatelessWidget {
  const _LabelBadge({
    required this.label,
    required this.palette,
    this.meta,
    this.glyph,
    this.glyphColor,
    this.highlighted = false,
  });

  final String label;
  final String? meta;
  final String? glyph;
  final Color? glyphColor;
  final TrailPalette palette;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final Color background = highlighted
        ? palette.strokePrimary
        : palette.labelSurface;
    final Color textColor = highlighted
        ? (palette.isDarkSurface
              ? const Color(0xFF0A0A0B)
              : const Color(0xFFFFFFFF))
        : palette.labelText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlighted ? palette.strokePrimary : palette.labelBorder,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (glyph != null) ...<Widget>[
            Text(
              glyph!,
              style: AppTextStyles.sans(
                size: 9,
                height: 1.2,
                color: highlighted ? textColor : glyphColor,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            style: AppTextStyles.sans(
              size: 10,
              weight: FontWeight.w600,
              height: 1.2,
              color: textColor,
            ),
          ),
          if (meta != null) ...<Widget>[
            const SizedBox(width: 4),
            Text(
              meta!,
              style: AppTextStyles.mono(
                size: 9,
                height: 1.2,
                color: textColor.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 行进化身（方案 A）：近黑/浅灰实心圆 + 白色 halo + 朝北箭头 + 地面投影。
///
/// 箭头按 [bearing] 旋转（0°=正北，顺时针），让静止时也能读出「朝哪走」。
/// 脉冲环给余光一个「在流动」的暗示；地面投影圈把化身锚定到地图平面。
class _HikerMarker extends StatelessWidget {
  const _HikerMarker({
    required this.pulse,
    required this.palette,
    required this.bearing,
  });

  final Animation<double> pulse;
  final TrailPalette palette;
  final double bearing;

  @override
  Widget build(BuildContext context) {
    final Color halo = palette.isDarkSurface
        ? const Color(0xFF0A0A0B)
        : const Color(0xFFFFFFFF);
    final Color body = palette.strokePrimary; // 浅色≈#141416，深色≈#EDEDEB
    return SizedBox(
      width: 28,
      height: 28,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (BuildContext context, Widget? child) {
          final double t = pulse.value;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // 地面投影：贴在路径上的椭圆阴影。
              Positioned(
                bottom: 1,
                child: Container(
                  width: 18,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFF000000).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              // 流动暗示：脉冲环。
              Transform.scale(
                scale: 1 + t * 0.85,
                child: Opacity(
                  opacity: (1 - t) * 0.62,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: body, width: 2),
                    ),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: body,
            border: Border.all(color: halo, width: 2.5),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.35),
                blurRadius: 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          // 朝向箭头：底边三角，按 bearing 旋转（CSS demo: rotate(90-bearing)）。
          child: Center(
            child: Transform.rotate(
              angle: (90 - bearing) * math.pi / 180,
              child: CustomPaint(
                size: const Size(9, 10),
                painter: _ArrowPainter(color: halo),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 化身内的朝北箭头（等腰三角形，尖端朝上）。
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.color != color;
}

class _TeammateMarker extends StatelessWidget {
  const _TeammateMarker({required this.spec, required this.tokens});

  final TrailMarkerSpec spec;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool isSelf = spec.isSelf;
    final String statusKey = spec.statusKey ?? 'focusing';
    final bool resting = statusKey == 'resting';
    final bool offline = statusKey == 'offline';
    final bool arrived = statusKey == 'arrived';
    final bool joined = statusKey == 'joined';

    final AppLocalizations l10n = AppLocalizations.of(context);
    final String baseName = spec.label ?? '';
    String name = baseName;
    if (resting) name = l10n.mapTeammateLabelResting(baseName);
    if (offline) name = l10n.mapTeammateLabelOffline(baseName);
    if (joined) name = l10n.mapTeammateLabelJoined(baseName);

    Widget avatar = PartyAvatar(
      avatarId: spec.avatarId ?? (isSelf ? 'dark' : 'soft'),
      size: 34,
      semanticsLabel: name,
    );
    if (resting) {
      avatar = Opacity(opacity: 0.62, child: avatar);
    } else if (offline) {
      avatar = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0, //
            0.2126, 0.7152, 0.0722, 0, 0, //
            0.2126, 0.7152, 0.0722, 0, 0, //
            0, 0, 0, 1, 0, //
          ]),
          child: avatar,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(1.6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelf ? tokens.ctaBg : tokens.bgSurface,
                border: Border.all(
                  color: resting ? tokens.textMuted : tokens.inkPrimary,
                  width: 1.6,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: avatar,
            ),
            if (arrived)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: tokens.ctaBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.bgSurface, width: 1.5),
                  ),
                  child: KubaiLineIcon(
                    KubaiLineIcons.check,
                    size: 8,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(
            color: isSelf
                ? tokens.ctaBg
                : tokens.bgSurface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: isSelf ? tokens.ctaBg : tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            name,
            style: AppTextStyles.sans(
              size: 9.5,
              weight: FontWeight.w600,
              color: isSelf ? tokens.ctaInk : tokens.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.tokens});

  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tokens.hairline),
      ),
      child: Text(
        label,
        style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.tokens,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.showGlobe,
    required this.onGlobe,
    this.surface = MapSurfaceTokens.storybook,
  });

  final DesignTokens tokens;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final bool showGlobe;
  final VoidCallback onGlobe;

  /// 地图内控件表面：跟随底图。
  final MapSurfaceTokens surface;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget button(Widget icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 36,
          height: 36,
          child: AppIcon(icon, size: 16, color: surface.ink),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: surface.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: surface.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          button(
            const KubaiLineIcon(KubaiLineIcons.plus),
            l10n.mapZoomIn,
            onZoomIn,
          ),
          Container(height: 1, color: surface.hairline),
          button(
            const KubaiLineIcon(KubaiLineIcons.minus),
            l10n.mapZoomOut,
            onZoomOut,
          ),
          if (showGlobe) ...<Widget>[
            Container(height: 1, color: surface.hairline),
            button(
              const KubaiDuotoneIcon(KubaiDuotoneIcons.globe),
              l10n.mapGlobalOverview,
              onGlobe,
            ),
          ],
        ],
      ),
    );
  }
}

/// Web 端自绘署名 chip（原生 attribution 在 Web 上无法避开底部 Tab 栏）。
///
/// 收起时是 24px 圆形 `i`，点开后在 chip 上方展开完整署名文本；
/// 颜色跟随底图表面 token（Storybook 亮面 / gomap 深色回退）。
class _AttributionBadge extends StatelessWidget {
  const _AttributionBadge({
    required this.surface,
    required this.text,
    required this.open,
    required this.onToggle,
  });

  final MapSurfaceTokens surface;
  final String text;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).mapAttributionLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (open)
            Container(
              width: 248,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: surface.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: surface.hairline),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1E3040).withValues(alpha: 0.16),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                text,
                style: AppTextStyles.sans(
                  size: 10,
                  height: 1.45,
                  color: surface.inkMuted,
                ),
              ),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: surface.surface,
                shape: BoxShape.circle,
                border: Border.all(color: surface.hairline),
              ),
              child: Text(
                'i',
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: surface.inkMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
