import '../../../../domain/services/journal_achievement_defs.dart';

/// 贴纸墙状态筛选（对应源项目 FilterTab）。
enum PassportFilter { all, claimable, claimed, locked }

enum PassportStickerStatus { locked, claimable, claimed }

/// 源项目 STICKER_TILTS：贴纸固定错落倾角。
const List<double> kPassportStickerTilts = <double>[-2.5, 2.0, -1.8, 2.2];

/// 源项目 DOMAIN_GROUPS 顺序。
const List<JournalAchievementDomain> kPassportDomainOrder =
    <JournalAchievementDomain>[
      JournalAchievementDomain.focus,
      JournalAchievementDomain.rhythm,
      JournalAchievementDomain.route,
      JournalAchievementDomain.collection,
    ];

class PassportWallItem {
  const PassportWallItem({
    required this.definition,
    required this.evaluation,
    required this.status,
  });

  final JournalAchievementDefinition definition;
  final JournalAchievementEvaluation evaluation;
  final PassportStickerStatus status;

  bool get isClaimable => status == PassportStickerStatus.claimable;
  bool get isClaimed => status == PassportStickerStatus.claimed;
  bool get isLocked => status == PassportStickerStatus.locked;
}

class PassportDomainGroup {
  const PassportDomainGroup({
    required this.domain,
    required this.items,
    required this.totalCount,
    required this.claimedCount,
  });

  final JournalAchievementDomain domain;
  final List<PassportWallItem> items;
  final int totalCount;
  final int claimedCount;
}

PassportStickerStatus _statusOf(JournalAchievementEvaluation evaluation) {
  if (evaluation.claimed) return PassportStickerStatus.claimed;
  if (evaluation.unlocked) return PassportStickerStatus.claimable;
  return PassportStickerStatus.locked;
}

/// 按 `kJournalAchievementDefinitions` 顺序生成 24 条贴纸墙数据；
/// 缺少评估记录时按未解锁处理，保证图鉴不重不漏。
List<PassportWallItem> buildPassportWallItems(
  List<JournalAchievementEvaluation> evaluations,
) {
  final Map<String, JournalAchievementEvaluation> byId =
      <String, JournalAchievementEvaluation>{
        for (final JournalAchievementEvaluation evaluation in evaluations)
          evaluation.id: evaluation,
      };
  return <PassportWallItem>[
    for (final JournalAchievementDefinition definition
        in kJournalAchievementDefinitions)
      PassportWallItem(
        definition: definition,
        evaluation: byId[definition.id] ?? _fallbackEvaluation(definition),
        status: _statusOf(
          byId[definition.id] ?? _fallbackEvaluation(definition),
        ),
      ),
  ];
}

JournalAchievementEvaluation _fallbackEvaluation(
  JournalAchievementDefinition definition,
) => JournalAchievementEvaluation(
  id: definition.id,
  code: definition.code,
  current: 0,
  target: definition.target,
  unlocked: false,
);

/// 按状态筛选后的可见贴纸，保持定义顺序（拼贴墙用）。
List<PassportWallItem> filterPassportWallItems(
  List<PassportWallItem> items,
  PassportFilter filter,
) {
  if (filter == PassportFilter.all) {
    return List<PassportWallItem>.unmodifiable(items);
  }
  final PassportStickerStatus status = _statusForFilter(filter);
  return items
      .where((PassportWallItem item) => item.status == status)
      .toList(growable: false);
}

/// 拼贴墙每 3 枚一组：2 枚左右错落 + 1 枚居中。
const int kPassportCollageBlockSize = 3;

/// 按拼贴块切分可见贴纸（保持顺序，最后一块可不足 3 枚）。
List<List<PassportWallItem>> groupPassportCollage(
  List<PassportWallItem> items,
) {
  return <List<PassportWallItem>>[
    for (int i = 0; i < items.length; i += kPassportCollageBlockSize)
      items.sublist(
        i,
        i + kPassportCollageBlockSize > items.length
            ? items.length
            : i + kPassportCollageBlockSize,
      ),
  ];
}

/// 按领域分组并按状态筛选；空分组不返回。
List<PassportDomainGroup> groupPassportWallItems(
  List<PassportWallItem> items,
  PassportFilter filter,
) {
  final List<PassportDomainGroup> groups = <PassportDomainGroup>[];
  for (final JournalAchievementDomain domain in kPassportDomainOrder) {
    final List<PassportWallItem> allInGroup = items
        .where((PassportWallItem item) => item.definition.domain == domain)
        .toList();
    final List<PassportWallItem> visible = filter == PassportFilter.all
        ? allInGroup
        : allInGroup
              .where(
                (PassportWallItem item) =>
                    item.status == _statusForFilter(filter),
              )
              .toList();
    if (visible.isEmpty) continue;
    groups.add(
      PassportDomainGroup(
        domain: domain,
        items: visible,
        totalCount: allInGroup.length,
        claimedCount: allInGroup
            .where((PassportWallItem item) => item.isClaimed)
            .length,
      ),
    );
  }
  return groups;
}

PassportStickerStatus _statusForFilter(PassportFilter filter) =>
    switch (filter) {
      PassportFilter.all => PassportStickerStatus.locked,
      PassportFilter.claimable => PassportStickerStatus.claimable,
      PassportFilter.claimed => PassportStickerStatus.claimed,
      PassportFilter.locked => PassportStickerStatus.locked,
    };
