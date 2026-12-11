import 'dart:convert';
import 'dart:io';

/// 一次性迁移（P3-5）：给 routes.json 每条路线补结构化字段
/// `terrain`（TerrainTag 名单）/ `themeCodes`（稳定主题代码）/
/// `regionParts`（region 拆分）。
///
/// terrain 推导**复刻**原 TerrainProfileBuilder._keywordTags 的全文
/// 关键词匹配（name + englishName + intro + themes），保证行为不变；
/// 迁移后 builder 改读 route.terrain，彻底断开与文案的耦合（L2）。
///
/// 跑一次即可：dart run tool/migrate_structured_fields.dart
void main() {
  final File file = File('assets/data/routes.json');
  final List<dynamic> routes =
      jsonDecode(file.readAsStringSync()) as List<dynamic>;

  const Map<String, String> themeCodes = <String, String>{
    '森林': 'forest',
    '峡谷': 'canyon',
    '冰川湖': 'glacier-lake',
    '高山草甸': 'alpine-meadow',
    '乡村': 'village',
    '云海': 'sea-of-clouds',
    '冰川山谷': 'glacier-valley',
    '瀑布': 'waterfall',
    '山屋': 'mountain-hut',
    '高山': 'alpine',
    '火山': 'volcano',
    '冰川': 'glacier',
    '海滩': 'beach',
    '朝圣': 'pilgrimage',
    '海岸悬崖': 'coastal-cliff',
    '山岳文化': 'mountain-culture',
    '古文明': 'ancient-civilization',
    '高地荒原': 'highland-moor',
    '狭缝峡谷': 'slot-canyon',
    '黑沙荒原': 'black-sand-moor',
    '红色岩壁': 'red-rock-wall',
    '三国穿越': 'three-kingdoms-trail',
    '地热': 'geothermal',
    '火山口': 'volcanic-crater',
    '阿尔卑斯': 'the-alps',
    '生态带变化': 'ecological-zonation',
    '转山': 'kora',
    '热带山谷': 'tropical-valley',
    '城市全景': 'city-panorama',
    '高原': 'plateau',
    '雪峰': 'snow-peak',
    '原始森林': 'primeval-forest',
    '高山登顶': 'summit',
    '湖泊': 'lake',
    '历史驿道': 'historical-post-road',
    '奇松': 'peculiar-pines',
    '高山湖': 'alpine-lake',
    '火山登山': 'volcano-climb',
    '原始雨林': 'primeval-rainforest',
    '内陆荒野': 'inland-wilderness',
    '花岗岩峡谷': 'granite-canyon',
    '翡翠湖': 'emerald-lake',
    '岩石荒原': 'rocky-moor',
    '花岗岩山峰': 'granite-peak',
    '遗址': 'ruins',
    '河流徒步': 'river-walk',
    '观景脊线': 'panoramic-ridge',
    '雪山': 'snow-mountain',
    '柏柏尔村落': 'berber-village',
    '山口': 'mountain-pass',
    '溪流': 'creek',
    '梯田': 'terrace',
    '日出': 'sunrise',
    '雨林': 'rainforest',
    '草原': 'steppe',
    '高山荒野': 'alpine-wilderness',
    '标志性山峰': 'iconic-summit',
    '古道': 'ancient-trail',
    '怪石': 'bizarre-rocks',
    '城市近郊': 'urban-outskirts',
    '极地雪峰': 'polar-snow-peak',
    '历史城镇': 'historic-town',
    '石林': 'stone-forest',
    '高山村落': 'alpine-village',
    '山脊': 'mountain-ridge',
    '红色沙漠': 'red-desert',
    '彩色村庄': 'painted-village',
    '海岸线': 'coastline',
    '喜马拉雅': 'himalaya',
    '山地': 'mountainous',
    '海岸': 'coast',
    '红岩层': 'red-rock-strata',
    '侵蚀地貌': 'eroded-landform',
    '花岗岩尖峰': 'granite-spire',
    '高山圣湖': 'sacred-alpine-lake',
    '山地云雾林': 'cloud-forest',
    '山村': 'mountain-village',
    '江河': 'river',
    '高山穿越': 'alpine-traverse',
    '石灰岩峰群': 'karst-peaks',
    '彩色流纹岩': 'painted-rhyolite',
  };

  int missingThemeCode = 0;
  final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
  for (final dynamic raw in routes) {
    final Map<String, dynamic> route = raw as Map<String, dynamic>;
    final String name = route['name'] as String? ?? '';
    final String englishName = route['englishName'] as String? ?? '';
    final String intro = route['intro'] as String? ?? '';
    final List<String> themes =
        (route['themes'] as List<dynamic>? ?? <dynamic>[]).cast<String>();

    // 复刻原 _keywordTags：全文小写匹配（行为不变）。
    final String text = '$name $englishName $intro ${themes.join(' ')}'
        .toLowerCase();
    bool has(List<String> words) => words.any(text.contains);
    final Set<String> terrain = <String>{
      if (has(<String>['溪', 'creek', 'stream', 'valley', 'river', '峡谷']))
        'creek',
      if (has(<String>['林', 'forest', 'wood', 'jungle'])) 'forest',
      if (has(<String>['草甸', 'meadow'])) 'meadow',
      if (has(<String>['冰川', 'glacier', '雪', 'snow'])) 'snow',
      if (has(<String>['碎石', 'scree', 'rubble', 'rocky'])) 'scree',
      if (has(<String>['营地', 'camp'])) 'camp',
      if (has(<String>['村', 'village'])) 'village',
    };

    final List<String> codes = <String>[];
    for (final String theme in themes) {
      final String? code = themeCodes[theme];
      if (code == null) {
        missingThemeCode++;
        stderr.writeln('[migrate] 未映射主题: $theme (${route['id']})');
        continue;
      }
      codes.add(code);
    }

    final Map<String, dynamic> structured = <String, dynamic>{
      'themeCodes': codes,
      'regionParts': (route['region'] as String? ?? '').split('·'),
      'terrain': terrain.toList()..sort(),
    };

    // 保持字段顺序：插在 themes 之后。
    final Map<String, dynamic> merged = <String, dynamic>{};
    route.forEach((String key, dynamic value) {
      merged[key] = value;
      if (key == 'themes') merged.addAll(structured);
    });
    if (!merged.containsKey('terrain')) merged.addAll(structured);
    out.add(merged);
  }

  const JsonEncoder encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(out)}\n');
  stdout.writeln(
    '[migrate] 已写入 ${out.length} 条路线的结构化字段'
    '（缺映射主题 $missingThemeCode 处）',
  );
}
