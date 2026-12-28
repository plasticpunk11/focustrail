/// 全球视角（Z0）大区。
///
/// [id] 是稳定标识，参与 marker id、选中态与缓存键，**不随 locale 或内容层译名变化**。
/// 展示名不在这里：UI 层按 [id] 解析 `mapRegion*` ARB 键（`lib/domain/**` 禁止依赖 l10n）。
///
/// 沿用 `MapRegionPreset`（`landmark.dart`）的“稳定 id + 展示名分离”模式，
/// 但两者用途不同：`MapRegionPreset` 是探索页的 6 个取景预设（带 bounds），
/// 这里是大区聚合用的 8 个固定分区。
enum MapRegion {
  china('china', <String>['CN']),
  japan('japan', <String>['JP']),
  northAmerica('northAmerica', <String>['US', 'CA', 'MX']),
  europe('europe', <String>[
    'IT',
    'FR',
    'GB',
    'ES',
    'IS',
    'DE',
    'CH',
    'AT',
    'NO',
    'SE',
    'PT',
    'GR',
  ]),
  oceania('oceania', <String>['AU', 'NZ']),
  southAmerica('southAmerica', <String>['PE', 'CL', 'AR', 'BO', 'EC', 'CO']),
  africa('africa', <String>['TZ', 'ZA', 'MA', 'KE', 'EG', 'NA']),
  himalaya('himalaya', <String>['NP', 'BT']);

  const MapRegion(this.id, this.countryCodes);

  /// 稳定 id（marker id 为 `region-<id>`）。
  final String id;

  /// 归属该大区的 ISO 3166-1 alpha-2 国家码。
  final List<String> countryCodes;

  /// 按 ISO 国家码解析大区；未登记的国家码返回 null（调用方退化为“国家胶囊”）。
  static MapRegion? fromCountryCode(String? code) {
    if (code == null || code.isEmpty) return null;
    final String normalized = code.toUpperCase();
    for (final MapRegion region in MapRegion.values) {
      if (region.countryCodes.contains(normalized)) return region;
    }
    return null;
  }
}
