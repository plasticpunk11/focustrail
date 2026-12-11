import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../domain/models/encounter.dart';
import '../../../../domain/models/enums.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/painting/postcard_painter.dart';

/// 奇遇明信片卡片（对齐 Web `EncounterPostcard.tsx`）。
class EncounterPostcardCard extends StatelessWidget {
  const EncounterPostcardCard({
    super.key,
    required this.encounter,
    this.routeName,
    this.obtainedAt,
    this.compact = false,
  });

  final TrailEncounter encounter;
  final String? routeName;
  final String? obtainedAt;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color skyTop = encounterColor(encounter.palette.skyTop);
    final Color skyBottom = encounterColor(encounter.palette.skyBottom);
    final bool wildlife = encounter.kind == EncounterKind.wildlife;

    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: compact ? 128 : 176,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[skyTop, skyBottom],
                    ),
                  ),
                ),
                CustomPaint(
                  painter: EncounterPostcardArtPainter(
                    palette: encounter.palette,
                    motif: encounter.motif,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: <Color>[
                        const Color(0xFF000000).withValues(alpha: 0.55),
                        const Color(0x00000000),
                        const Color(0xFF000000).withValues(alpha: 0.2),
                      ],
                      stops: const <double>[0, 0.5, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  top: 12,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        wildlife ? LucideIcons.eye : LucideIcons.mountain,
                        size: 13,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          wildlife
                              ? l10n.collectionPostcardWildlife
                              : l10n.collectionPostcardVista,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 11,
                            weight: FontWeight.w500,
                            color: const Color(
                              0xFFFFFFFF,
                            ).withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${encounter.elevationM.round()} m',
                        style: AppTextStyles.mono(
                          size: 11,
                          color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${encounter.milestoneName} · ${encounter.subtitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mono(
                          size: 10,
                          color: const Color(0xFFFFFFFF).withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        encounter.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.editorial(
                          size: 18,
                          weight: FontWeight.w600,
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!compact)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    encounter.story,
                    style: AppTextStyles.sans(
                      size: 12,
                      height: 1.6,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const AppSeparator(),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          routeName ?? l10n.collectionFallbackRoute,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ),
                      Text(
                        obtainedAt == null
                            ? l10n.collectionNewlyCollected
                            : _obtainedDate(l10n, obtainedAt!),
                        style: AppTextStyles.mono(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _obtainedDate(AppLocalizations l10n, String value) {
  final DateTime? date = DateTime.tryParse(value);
  if (date == null) {
    // 按字符簇截断，避免切断 UTF-16 代理对（A1-11 / A3-coll-03）。
    return value.characters.take(10).toString();
  }
  final DateTime local = date.toLocal();
  return l10n.collectionObtainedDate(local);
}
