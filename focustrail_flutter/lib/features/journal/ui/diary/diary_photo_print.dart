import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 白边照片印：单图直出；多图在背后叠两张偏移照片并带张数角标。
class DiaryPhotoPrint extends StatelessWidget {
  const DiaryPhotoPrint({super.key, required this.entry, this.size = 92});

  final DiaryEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final List<String> urls = entry.imageUrls;
    if (urls.isEmpty) return const SizedBox.shrink();
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool multi = urls.length > 1;
    final double scale = size / 92;
    final double frontSize = size - (multi ? 12 : 6);
    final double backSize = size - 12;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            if (multi) ...<Widget>[
              Positioned(
                left: 9 * scale,
                top: 7 * scale,
                child: Opacity(
                  opacity: 0.8,
                  child: Transform.rotate(
                    angle: 4.5 * math.pi / 180,
                    child: _BackLayer(
                      size: backSize,
                      tokens: tokens,
                      radius: 5 * scale,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 5 * scale,
                top: 4 * scale,
                child: Transform.rotate(
                  angle: 2.5 * math.pi / 180,
                  child: _BackLayer(
                    size: backSize,
                    tokens: tokens,
                    radius: 5 * scale,
                  ),
                ),
              ),
            ],
            Positioned(
              left: 0,
              top: 0,
              child: _FrontPrint(
                assetPath: urls.first,
                size: frontSize,
                tokens: tokens,
                radius: 5 * scale,
              ),
            ),
            if (multi)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 20,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tokens.bgSurface, width: 1.5),
                  ),
                  child: Text(
                    l10n.journalDiaryPhotoCount(urls.length),
                    maxLines: 1,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      weight: FontWeight.w600,
                      color: tokens.bgSurface,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FrontPrint extends StatelessWidget {
  const _FrontPrint({
    required this.assetPath,
    required this.size,
    required this.tokens,
    required this.radius,
  });

  final String assetPath;
  final double size;
  final DesignTokens tokens;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.hairline, width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tokens.isDark
                ? const Color(0x80000000)
                : const Color(0x24111112),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 2),
        child: ColoredBox(
          color: tokens.bgElevated,
          child: SizedBox.expand(
            child: InvertedImage(
              assetPath: assetPath,
              cacheWidth: (size * 3).round(),
              fallback: ColoredBox(color: tokens.bgElevated),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackLayer extends StatelessWidget {
  const _BackLayer({
    required this.size,
    required this.tokens,
    required this.radius,
  });

  final double size;
  final DesignTokens tokens;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.hairline, width: 1),
      ),
    );
  }
}
