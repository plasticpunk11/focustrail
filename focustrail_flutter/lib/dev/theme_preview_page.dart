import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/design_tokens.dart';
import '../core/theme/layout.dart';
import '../core/theme/motion.dart';
import '../core/theme/text_styles.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/app_icon_button.dart';
import '../domain/models/enums.dart';
import 'cozyroom_preview_page.dart';
import 'map_style_smoke_page.dart';
import 'theme_mode_controller.dart';

/// Phase 0 的主题基线页：核对 9 个 token、三族字体与明暗切换。
///
/// 仅用于工程验收，Phase 2 起由 Onboarding / 4 Tab 取代。
class ThemePreviewPage extends ConsumerWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppThemeMode mode = ref.watch(themeModeProvider);
    final DesignTokens tokens = context.tokens;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'FocusTrail',
                              style: AppTextStyles.editorial(
                                size: 32,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Phase 0 · 主题基线 / Design tokens',
                              style: AppTextStyles.sans(
                                size: 12,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppIconButton(
                        icon: mode == AppThemeMode.dark
                            ? LucideIcons.sun
                            : LucideIcons.moon,
                        label: mode == AppThemeMode.dark ? '切换到浅色' : '切换到深色',
                        onPressed: () =>
                            ref.read(themeModeProvider.notifier).toggle(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _TokenSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _TypographySection(tokens: tokens),
                  const SizedBox(height: 28),
                  _MotionSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _MapEntry(tokens: tokens),
                  const SizedBox(height: 12),
                  _CozyRoomEntry(tokens: tokens),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.caption});

  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.sans(
            size: 16,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          caption,
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
      ],
    );
  }
}

class _TokenSection extends StatelessWidget {
  const _TokenSection({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Map<String, Color> values = tokens.byName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          title: '9 个设计 token',
          caption: '与 src/index.css 的 CSS 变量逐项一致（含 alpha）。',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final String name in DesignTokens.tokenOrder)
              _TokenChip(name: name, color: values[name]!),
          ],
        ),
      ],
    );
  }
}

/// 按 CSS 习惯展示色值：不透明用 `#RRGGBB`，半透明用 `rgba(r, g, b, a)`。
String _formatTokenColor(Color color) {
  final int argb = color.toARGB32();
  final int alpha = (argb >> 24) & 0xFF;
  final int red = (argb >> 16) & 0xFF;
  final int green = (argb >> 8) & 0xFF;
  final int blue = argb & 0xFF;
  if (alpha == 0xFF) {
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
  return 'rgba($red, $green, $blue, ${(alpha / 255).toStringAsFixed(2)})';
}

class _TokenChip extends StatelessWidget {
  const _TokenChip({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final String hex = _formatTokenColor(color);

    return Container(
      width: 126,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tokens.hairline),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: AppTextStyles.mono(size: 10, color: tokens.inkPrimary),
          ),
          const SizedBox(height: 2),
          Text(hex, style: AppTextStyles.mono(size: 9, color: tokens.inkMuted)),
        ],
      ),
    );
  }
}

class _TypographySection extends StatelessWidget {
  const _TypographySection({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          title: '三族字体',
          caption:
              '正文 Plus Jakarta Sans + Noto Sans SC；衬线 Playfair Display + Noto Serif SC；等宽 JetBrains Mono。',
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '在真实世界地图上徒步专注',
                style: AppTextStyles.sans(
                  size: 22,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '把专注时长换算成里程，沿着真实路线一步步走完全程。',
                style: AppTextStyles.sans(size: 14, color: tokens.inkPrimary),
              ),
              const SizedBox(height: 14),
              Text(
                'The quiet ridge before sunrise',
                style: AppTextStyles.editorial(
                  size: 22,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '山脊上的清晨，比闹钟更早抵达。',
                style: AppTextStyles.editorial(
                  size: 18,
                  color: tokens.inkSecondary,
                  italic: true,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '48:32',
                    style: AppTextStyles.mono(
                      size: 34,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      '12.40 km · 427 m',
                      style: AppTextStyles.mono(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MotionSection extends StatelessWidget {
  const _MotionSection({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          title: '动效基线',
          caption: '对应 index.css 的 hikerPulse（2.4s）与 flameFlicker（1.8s）。',
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: tokens.inkMuted, width: 1.2),
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '脉冲 ${FtMotion.hikerPulse.inMilliseconds} ms · 曲线 ${FtMotion.hikerPulseCurve}',
                  style: AppTextStyles.sans(
                    size: 12,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CozyRoomEntry extends StatelessWidget {
  const _CozyRoomEntry({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'CozyRoom 场景（阶段 6/7）',
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '完整卧室、只读合并展示与 FocusTrail 基地能力；Web 使用内存 Provider。',
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: '打开 CozyRoom 场景预览',
            onPressed: () {
              Navigator.of(context).push<void>(
                PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => const CozyRoomPreviewPage(),
                  transitionsBuilder: (_, animation, _, child) =>
                      FadeTransition(opacity: animation, child: child),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MapEntry extends StatelessWidget {
  const _MapEntry({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '地图样式冒烟（Web / 真机）',
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '加载 soft_dark 与 nav_dark，用 getLayerIds 核验 water / park / road / building / place。',
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: '打开地图冒烟页',
            onPressed: () {
              Navigator.of(context).push<void>(
                PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => const MapStyleSmokePage(),
                  transitionsBuilder: (_, animation, _, child) =>
                      FadeTransition(opacity: animation, child: child),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
