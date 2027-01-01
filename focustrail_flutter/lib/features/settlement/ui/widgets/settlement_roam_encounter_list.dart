import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/roam_encounter.dart';
import '../../../../domain/models/roam_graph.dart';
import '../../../../l10n/generated/app_localizations.dart';

Widget roamCategoryIcon(RoamPoiCategory category) => switch (category) {
  RoamPoiCategory.cafe => const KubaiDuotoneIcon(KubaiDuotoneIcons.coffee),
  RoamPoiCategory.bakery => const KubaiLineIcon(KubaiLineIcons.croissant),
  RoamPoiCategory.bookshop => const KubaiDuotoneIcon(
    KubaiDuotoneIcons.bookOpen,
  ),
  RoamPoiCategory.sight => const KubaiDuotoneIcon(KubaiDuotoneIcons.mountain),
  RoamPoiCategory.heritage => const KubaiDuotoneIcon(
    KubaiDuotoneIcons.landmark,
  ),
  RoamPoiCategory.museum => const KubaiLineIcon(KubaiLineIcons.building),
  RoamPoiCategory.park => const KubaiDuotoneIcon(KubaiDuotoneIcons.trees),
  RoamPoiCategory.food => const KubaiDuotoneIcon(KubaiDuotoneIcons.utensils),
  RoamPoiCategory.bar => const KubaiDuotoneIcon(KubaiDuotoneIcons.wine),
  RoamPoiCategory.sweets => const KubaiLineIcon(KubaiLineIcons.cakeSlice),
  RoamPoiCategory.shop => const KubaiDuotoneIcon(KubaiDuotoneIcons.shoppingBag),
  RoamPoiCategory.culture => const KubaiDuotoneIcon(KubaiDuotoneIcons.landmark),
};

String roamCategoryLabel(AppLocalizations l10n, RoamPoiCategory category) =>
    switch (category) {
      RoamPoiCategory.cafe => l10n.roamPoiCategoryCafe,
      RoamPoiCategory.bakery => l10n.roamPoiCategoryBakery,
      RoamPoiCategory.bookshop => l10n.roamPoiCategoryBookshop,
      RoamPoiCategory.sight => l10n.roamPoiCategorySight,
      RoamPoiCategory.heritage => l10n.roamPoiCategoryHeritage,
      RoamPoiCategory.museum => l10n.roamPoiCategoryMuseum,
      RoamPoiCategory.park => l10n.roamPoiCategoryPark,
      RoamPoiCategory.food => l10n.roamPoiCategoryFood,
      RoamPoiCategory.bar => l10n.roamPoiCategoryBar,
      RoamPoiCategory.sweets => l10n.roamPoiCategorySweets,
      RoamPoiCategory.shop => l10n.roamPoiCategoryShop,
      RoamPoiCategory.culture => l10n.roamPoiCategoryCulture,
    };

/// 漫游结算页路过列表：图标 + 名称 + 类别 + 一句路过句。
class SettlementRoamEncounterList extends StatelessWidget {
  const SettlementRoamEncounterList({
    super.key,
    required this.encounters,
    required this.lines,
    required this.tokens,
  });

  final List<RoamEncounter> encounters;
  final List<String> lines;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.roamSettlementEncounters,
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              Text(
                l10n.roamSettlementEncounterCount(encounters.length),
                style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (encounters.isEmpty)
            Text(
              l10n.roamSettlementNoEncounters,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.5,
                color: tokens.inkSecondary,
              ),
            )
          else
            for (int i = 0; i < encounters.length; i += 1) ...<Widget>[
              if (i > 0) const SizedBox(height: 12),
              _EncounterRow(
                encounter: encounters[i],
                line: i < lines.length ? lines[i] : '',
                tokens: tokens,
              ),
            ],
        ],
      ),
    );
  }
}

class _EncounterRow extends StatelessWidget {
  const _EncounterRow({
    required this.encounter,
    required this.line,
    required this.tokens,
  });

  final RoamEncounter encounter;
  final String line;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: tokens.hairline),
          ),
          child: AppIcon(
            roamCategoryIcon(encounter.category),
            size: 16,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      encounter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    roamCategoryLabel(l10n, encounter.category),
                    style: AppTextStyles.sans(
                      size: 10,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
              if (line.isNotEmpty) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  line,
                  style: AppTextStyles.sans(
                    size: 11,
                    height: 1.45,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
