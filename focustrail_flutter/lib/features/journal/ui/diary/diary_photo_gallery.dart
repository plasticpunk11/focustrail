import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 详情页横滑照片印画廊：4:3 白边照片印、右下页码、底部圆点。
class DiaryPhotoGallery extends StatefulWidget {
  const DiaryPhotoGallery({
    super.key,
    required this.images,
    required this.onOpenPreview,
  });

  final List<String> images;
  final ValueChanged<int> onOpenPreview;

  @override
  State<DiaryPhotoGallery> createState() => _DiaryPhotoGalleryState();
}

class _DiaryPhotoGalleryState extends State<DiaryPhotoGallery> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void didUpdateWidget(covariant DiaryPhotoGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.length != widget.images.length ||
        !_sameImages(oldWidget.images, widget.images)) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToPage(0);
      });
    }
  }

  static bool _sameImages(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i += 1) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();
    final int total = images.length;
    final int safeIndex = _index.clamp(0, total - 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            return AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: PageView.builder(
                      key: const ValueKey<String>('diary-gallery'),
                      controller: _controller,
                      itemCount: total,
                      onPageChanged: (int value) =>
                          setState(() => _index = value),
                      itemBuilder: (BuildContext context, int i) {
                        return Padding(
                          padding: const EdgeInsets.all(3),
                          child: Semantics(
                            button: true,
                            label: l10n.journalDiaryPhotoAria(i + 1, total),
                            excludeSemantics: true,
                            child: AppPressable(
                              key: ValueKey<String>('diary-gallery-photo-$i'),
                              onTap: () => widget.onOpenPreview(i),
                              pressedScale: 0.99,
                              child: _GallerySlide(
                                assetPath: images[i],
                                tokens: tokens,
                                cacheWidth: (width * 2.5).round(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      key: const ValueKey<String>('diary-gallery-counter'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${safeIndex + 1} / $total',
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
            );
          },
        ),
        if (total > 1)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < total; i += 1)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == safeIndex
                          ? tokens.inkPrimary
                          : tokens.inkPrimary.withValues(alpha: 0.24),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GallerySlide extends StatelessWidget {
  const _GallerySlide({
    required this.assetPath,
    required this.tokens,
    required this.cacheWidth,
  });

  final String assetPath;
  final DesignTokens tokens;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: tokens.hairline, width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tokens.isDark
                ? const Color(0x80000000)
                : const Color(0x26111112),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ColoredBox(
          color: tokens.bgElevated,
          child: SizedBox.expand(
            child: InvertedImage(
              assetPath: assetPath,
              cacheWidth: cacheWidth,
              fallback: ColoredBox(color: tokens.bgElevated),
            ),
          ),
        ),
      ),
    );
  }
}
