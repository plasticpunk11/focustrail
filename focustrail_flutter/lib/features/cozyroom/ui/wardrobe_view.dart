import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/catalog/cozy_outfit_catalog.dart';
import '../../../domain/models/cozy_outfit.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../scene/cozy_room_palette.dart';
import '../scene/iso_character_renderer.dart';
import '../scene/iso_math.dart';
import 'cozy_catalog_l10n.dart';

/// 衣柜覆盖层：分类换装与实时 2.5D 角色预览。
class CozyWardrobeView extends ConsumerStatefulWidget {
  const CozyWardrobeView({super.key});

  @override
  ConsumerState<CozyWardrobeView> createState() => _CozyWardrobeViewState();
}

class _CozyWardrobeViewState extends ConsumerState<CozyWardrobeView> {
  int _category = 0;
  String? _busyOptionId;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<CozyProfile> profileAsync = ref.watch(cozyProfileProvider);
    final CozyProfile? profile = profileAsync.valueOrNull;

    return FullscreenPage(
      title: l10n.cozyWardrobeTitle,
      subtitle: l10n.cozyWardrobeSubtitle,
      onClose: _close,
      child: profileAsync.isLoading
          ? const Center(child: AppSpinner(size: 24))
          : profileAsync.hasError
          ? _WardrobeError(onRetry: () => ref.invalidate(cozyProfileProvider))
          : profile == null
          ? const SizedBox.shrink()
          : Column(
              children: <Widget>[
                AppSurface(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    height: 220,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomPaint(
                        key: const ValueKey<String>(
                          'wardrobe-character-preview',
                        ),
                        painter: _WardrobePreviewPainter(profile),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: AppSegmentedControl<int>(
                    label: l10n.cozyWardrobeCategoryLabel,
                    value: _category,
                    options: <int, String>{
                      0: l10n.cozyWardrobeCategoryHat,
                      1: l10n.cozyWardrobeCategoryHair,
                      2: l10n.cozyWardrobeCategoryTop,
                      3: l10n.cozyWardrobeCategoryBottom,
                    },
                    onChanged: (int value) => setState(() => _category = value),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    key: const ValueKey<String>('wardrobe-options'),
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _options.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final CozyOutfitOption option = _options[index];
                      final String optionName = cozyOutfitName(l10n, option.id);
                      final bool selected = _activeId(profile) == option.id;
                      final bool busy = _busyOptionId == option.id;
                      return AppActionSurface(
                        key: ValueKey<String>('outfit-option-${option.id}'),
                        enabled: !busy,
                        semanticsLabel: selected
                            ? l10n.cozyWardrobeWearing(optionName)
                            : optionName,
                        onTap: () => _select(profile, option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(option.primaryArgb),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: tokens.bgSurface,
                                    width: 2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  optionName,
                                  style: AppTextStyles.sans(
                                    size: 15,
                                    weight: FontWeight.w600,
                                    color: tokens.inkPrimary,
                                  ),
                                ),
                              ),
                              if (busy)
                                const AppSpinner(size: 18)
                              else if (selected)
                                Icon(
                                  LucideIcons.check,
                                  size: 20,
                                  color: tokens.inkPrimary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  List<CozyOutfitOption> get _options => switch (_category) {
    0 => cozyHats,
    1 => cozyHairs,
    2 => cozyTops,
    _ => cozyBottoms,
  };

  String _activeId(CozyProfile profile) => switch (_category) {
    0 => profile.hatId,
    1 => profile.hairId,
    2 => profile.topColorId,
    _ => profile.bottomColorId,
  };

  Future<void> _select(CozyProfile profile, CozyOutfitOption option) async {
    if (_activeId(profile) == option.id || _busyOptionId != null) return;
    setState(() => _busyOptionId = option.id);
    final CozyOutfit outfit = switch (_category) {
      0 => CozyOutfit(
        hatId: option.id,
        hairId: profile.hairId,
        topColorId: profile.topColorId,
        bottomColorId: profile.bottomColorId,
      ),
      1 => CozyOutfit(
        hatId: profile.hatId,
        hairId: option.id,
        topColorId: profile.topColorId,
        bottomColorId: profile.bottomColorId,
      ),
      2 => CozyOutfit(
        hatId: profile.hatId,
        hairId: profile.hairId,
        topColorId: option.id,
        bottomColorId: profile.bottomColorId,
      ),
      _ => CozyOutfit(
        hatId: profile.hatId,
        hairId: profile.hairId,
        topColorId: profile.topColorId,
        bottomColorId: option.id,
      ),
    };
    try {
      await ref.read(cozyRoomStoreProvider).updateOutfit(outfit);
      if (!mounted) return;
      showAppToast(
        context,
        message: AppLocalizations.of(context).cozyWardrobeEquipped(
          cozyOutfitName(AppLocalizations.of(context), option.id),
        ),
      );
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(context).cozyWardrobeUpdateFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busyOptionId = null);
    }
  }

  void _close() {
    ref.read(overlayAPIProvider).closeIfContains<CozyWardrobeOverlay>();
  }
}

class _WardrobeError extends StatelessWidget {
  const _WardrobeError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.cozyWardrobeLoadFailed),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.commonRetry,
            variant: AppButtonVariant.outline,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _WardrobePreviewPainter extends CustomPainter {
  const _WardrobePreviewPainter(this.profile);

  final CozyProfile profile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = CozyRoomPalette.pureWhite,
    );
    final double tileW = math.min(size.width, size.height) * 0.56;
    final IsoMetrics metrics = IsoMetrics(
      origin: Offset(size.width * 0.5, size.height * 0.68),
      tileW: tileW,
      tileH: tileW * 0.5,
      elevScale: tileW * 0.58,
    );
    const List<Color> tileColors = <Color>[
      Color(0xFFFFFDF8),
      Color(0xFFF3EEE4),
    ];
    for (int gx = -1; gx <= 0; gx += 1) {
      for (int gy = -1; gy <= 0; gy += 1) {
        final Path path = Path()
          ..addPolygon(<Offset>[
            metrics.project(gx.toDouble(), gy.toDouble()),
            metrics.project(gx + 1.0, gy.toDouble()),
            metrics.project(gx + 1.0, gy + 1.0),
            metrics.project(gx.toDouble(), gy + 1.0),
          ], true);
        canvas.drawPath(path, Paint()..color = tileColors[(gx + gy) % 2]);
      }
    }
    drawCozyCharacter(canvas, metrics, profile: profile);
  }

  @override
  bool shouldRepaint(_WardrobePreviewPainter oldDelegate) =>
      oldDelegate.profile != profile;
}
