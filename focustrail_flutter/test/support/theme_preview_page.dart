import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/theme/layout.dart';
import 'package:focustrail_flutter/core/theme/motion.dart';
import 'package:focustrail_flutter/core/theme/semantic_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_icon_button.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';
import 'package:focustrail_flutter/dev/map_style_smoke_page.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:kubai_icons/kubai_icons.dart';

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
                              // i18n-ignore: 仅开发预览页，不进 ARB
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
                            ? const KubaiDuotoneIcon(KubaiDuotoneIcons.sun)
                            : const KubaiLineIcon(KubaiLineIcons.moon),
                        // i18n-ignore: 仅开发预览页，不进 ARB
                        label: mode == AppThemeMode.dark ? '切换到浅色' : '切换到深色',
                        onPressed: () =>
                            ref.read(themeModeProvider.notifier).toggle(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _TokenSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _SemanticSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _TypographySection(tokens: tokens),
                  const SizedBox(height: 28),
                  _GlassSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _MotionSection(tokens: tokens),
                  const SizedBox(height: 28),
                  _MapEntry(tokens: tokens),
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
        Text(caption, style: AppTextStyles.caption(color: tokens.textMuted)),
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
          // i18n-ignore: 仅开发预览页，不进 ARB
          title: '9 个设计 token',
          // i18n-ignore: 仅开发预览页，不进 ARB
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
          Text(
            hex,
            style: AppTextStyles.mono(size: 9, color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

class _SemanticSection extends StatelessWidget {
  const _SemanticSection({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppSemanticTokens sem = tokens.semantic;
    final List<(String, Color)> swatches = <(String, Color)>[
      ('text.muted', sem.textMuted),
      ('action.destructive', sem.actionDestructive),
      ('action.destructiveInk', sem.actionDestructiveInk),
      ('border.control', sem.borderControl),
      ('status.successSoft', sem.statusSuccessSoft),
      ('status.warningSoft', sem.statusWarningSoft),
      ('status.dangerSoft', sem.statusDangerSoft),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          // i18n-ignore: 仅开发预览页，不进 ARB
          title: '语义色与按钮前景（B0 A1 / A2 回归）',
          // i18n-ignore: 仅开发预览页，不进 ARB
          caption: 'text.muted 替代 legacy inkMuted；按钮按 variant 取前景色。',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final (String name, Color color) in swatches)
              Container(
                width: 126,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(AppRadii.xs),
                        border: Border.all(color: tokens.hairline),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      name,
                      style: AppTextStyles.mono(
                        size: 10,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            AppButton(
              // i18n-ignore: 仅开发预览页，不进 ARB
              label: '主行动',
              onPressed: () {},
            ),
            AppButton(
              // i18n-ignore: 仅开发预览页，不进 ARB
              label: '危险操作',
              variant: AppButtonVariant.destructive,
              onPressed: () {},
            ),
            AppButton(
              // i18n-ignore: 仅开发预览页，不进 ARB
              label: '描边按钮',
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassSection extends StatelessWidget {
  const _GlassSection({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle(
          // i18n-ignore: 仅开发预览页，不进 ARB
          title: '毛玻璃材质（glass.regular / thick / solid 回退）',
          // i18n-ignore: 仅开发预览页，不进 ARB
          caption: '最坏背景对比度由 contrast_matrix_test 守护；Web / 高对比走 solid 回退。',
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GlassSurface(
                variant: GlassVariant.regular,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Text(
                  // i18n-ignore: 仅开发预览页，不进 ARB
                  'glass.regular · text.primary',
                  style: AppTextStyles.label(color: tokens.textPrimary),
                ),
              ),
              const SizedBox(height: 10),
              GlassSurface(
                variant: GlassVariant.thick,
                borderRadius: BorderRadius.circular(AppRadii.md),
                padding: const EdgeInsets.all(12),
                child: Text(
                  // i18n-ignore: 仅开发预览页，不进 ARB
                  'glass.thick · text.primary / text.muted',
                  style: AppTextStyles.body(color: tokens.textPrimary),
                ),
              ),
              const SizedBox(height: 10),
              GlassSurface(
                variant: GlassVariant.regular,
                quality: GlassQuality.solid,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Text(
                  // i18n-ignore: 仅开发预览页，不进 ARB
                  'solid fallback · surface.default',
                  style: AppTextStyles.label(color: tokens.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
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
          // i18n-ignore: 仅开发预览页，不进 ARB
          title: '三族字体',
          caption:
              // i18n-ignore: 仅开发预览页，不进 ARB
              'UI 拉丁与数字 Allo + Noto Sans SC；衬线 Playfair Display + Noto Serif SC；等宽 JetBrains Mono 仅技术元信息。',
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
                // i18n-ignore: 仅开发预览页，不进 ARB
                '在真实世界地图上徒步专注',
                style: AppTextStyles.headline(color: tokens.inkPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                // i18n-ignore: 仅开发预览页，不进 ARB
                '把专注时长换算成里程，沿着真实路线一步步走完全程。',
                style: AppTextStyles.body(color: tokens.inkPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                // i18n-ignore: 仅开发预览页，不进 ARB
                '辅助说明 · caption 12/500',
                style: AppTextStyles.caption(color: tokens.textMuted),
              ),
              const SizedBox(height: 14),
              Text(
                'The quiet ridge before sunrise',
                style: AppTextStyles.display(color: tokens.inkPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                // i18n-ignore: 仅开发预览页，不进 ARB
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
                    style: AppTextStyles.numericXl(color: tokens.inkPrimary),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      '12.40 km · 427 m',
                      style: AppTextStyles.numeric(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                // i18n-ignore: 仅开发预览页，不进 ARB
                'FOCUSTRAIL · mono 技术元信息',
                style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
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
          // i18n-ignore: 仅开发预览页，不进 ARB
          title: '动效基线',
          // i18n-ignore: 仅开发预览页，不进 ARB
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
                        border: Border.all(color: tokens.textMuted, width: 1.2),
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
                  // i18n-ignore: 仅开发预览页，不进 ARB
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
            // i18n-ignore: 仅开发预览页，不进 ARB
            '地图样式冒烟（Web / 真机）',
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            // i18n-ignore: 仅开发预览页，不进 ARB
            '加载 soft_dark 与 nav_dark，用 getLayerIds 核验 water / park / road / building / place。',
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(
            // i18n-ignore: 仅开发预览页，不进 ARB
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
