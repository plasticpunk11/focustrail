/// 内容覆盖层唯一契约（D4）。
///
/// 声明每个基线 JSON 里「可翻译字段路径 + 合并对齐方式」。提取、合并、
/// 校验、骨架生成、翻译清单全部读这一份 schema——以后加字段只改一行。
///
/// 纯 Dart、无 Flutter：`lib/data`（运行时合并）与 `tool/i18n.dart`
/// （scaffold / check-content / stamp）共用，保证两侧永不漂移。
library;

/// 一个「可翻译段」：基线 JSON 里的一段同构数据。
class TranslatableSection {
  const TranslatableSection(
    this.key, {
    this.joinKey,
    this.fields = const <String>[],
    this.isMap = false,
    this.isScalar = false,
  });

  /// 基线 JSON 顶层键；空串表示整个根是数组。
  final String key;

  /// 列表元素合并键；null = 按数组下标对齐（叙事段 / 天气档）。
  ///
  /// joinKey 只用于校验与骨架对齐，合并一律按下标（基线顺序即权威）。
  final String? joinKey;

  /// 可翻译字段路径，支持 `field` / `a[]`（整个数组元素均为字符串）/
  /// `a[].b`（数组元素内的字段）。
  final List<String> fields;

  /// true = 字符串映射（如 `routeShortPlaceLabels`：键不可翻，值可翻）。
  final bool isMap;

  /// true = 顶层标量字符串本身可翻译（如 `fallbackJournalTitleTemplate`）。
  final bool isScalar;
}

/// 一个基线文件的翻译契约。
class TranslatableDoc {
  const TranslatableDoc(this.file, this.sections);

  final String file;
  final List<TranslatableSection> sections;
}

/// 全部基线内容文件（唯一事实源：`assets/data/*.json` 中文基线）。
class ContentSchema {
  const ContentSchema._();

  /// 覆盖层目录（中文不建目录，S1）。
  static const List<String> overlayLocales = <String>['en', 'ja', 'zh_Hant'];

  /// 路线（36 条）：展示字段可翻译，结构字段（countryCode/terrain/
  /// themeCodes/regionParts）不进覆盖层。
  static const TranslatableDoc routes = TranslatableDoc(
    'routes.json',
    <TranslatableSection>[
      TranslatableSection(
        '',
        joinKey: 'id',
        fields: <String>[
          'name',
          'intro',
          'bestSeason',
          'disclaimer',
          'country',
          'region',
          'mountainRange',
          'themes[]',
          'milestones[].name',
          'milestones[].note',
        ],
      ),
    ],
  );

  /// 叙事段（按 routeId 分桶、段按下标对齐）。
  static const TranslatableDoc narrativeSegments = TranslatableDoc(
    'narrative_segments.json',
    <TranslatableSection>[
      TranslatableSection(
        'narratives',
        fields: <String>[
          'placeLabel',
          'weatherPool[]',
          'journalTitles[]',
          'sensoryDetails[]',
          'reflectionHooks[]',
          'photoCaptions[]',
          'firstPersonLines[]',
        ],
      ),
    ],
  );

  /// 通用拾光模板（无叙事路线的占位内容，D8）。
  static const TranslatableDoc narrativeGeneric = TranslatableDoc(
    'narrative_generic.json',
    <TranslatableSection>[
      TranslatableSection(
        'segments',
        fields: <String>[
          'placeLabel',
          'weatherPool[]',
          'journalTitles[]',
          'sensoryDetails[]',
          'reflectionHooks[]',
          'photoCaptions[]',
        ],
      ),
    ],
  );

  /// 内置标签名（标签名仅作 DB 历史兜底，展示按 id 查 ARB，P3-7）。
  static const TranslatableDoc focusTags = TranslatableDoc(
    'focus_tags.json',
    <TranslatableSection>[
      TranslatableSection('focusTags', joinKey: 'id', fields: <String>['name']),
    ],
  );

  /// 地标 + 地图大区预设 + 路线短地名。
  static const TranslatableDoc trailLandmarks = TranslatableDoc(
    'trail_landmarks.json',
    <TranslatableSection>[
      TranslatableSection(
        'landmarks',
        joinKey: 'id',
        fields: <String>['name', 'subtitle'],
      ),
      TranslatableSection(
        'regionPresets',
        joinKey: 'id',
        fields: <String>['label'],
      ),
      TranslatableSection('routeShortPlaceLabels', isMap: true),
    ],
  );

  /// 时段/天气词池（P3-6：叙事引擎的中文常量迁入内容层）。
  static const TranslatableDoc dayparts = TranslatableDoc(
    'dayparts.json',
    <TranslatableSection>[
      TranslatableSection(
        'dayparts',
        joinKey: 'id',
        fields: <String>['label', 'moodAdj'],
      ),
      TranslatableSection('routeWeatherTiers', fields: <String>['label']),
      TranslatableSection('focusWeatherTiers', fields: <String>['label']),
      TranslatableSection('fallbackJournalTitleTemplate', isScalar: true),
      TranslatableSection(
        'firstPersonPools',
        joinKey: 'id',
        fields: <String>['lines[]'],
      ),
    ],
  );

  /// 「此刻的远方」：世界地点 / 时令事件 / 文案模板 / 明信片寄语。
  static const TranslatableDoc worldNow = TranslatableDoc(
    'world_now.json',
    <TranslatableSection>[
      TranslatableSection(
        'places',
        joinKey: 'id',
        fields: <String>['name', 'shortLabel'],
      ),
      TranslatableSection(
        'almanac',
        joinKey: 'id',
        fields: <String>['title', 'line', 'sourceNote'],
      ),
      TranslatableSection('templates', isMap: true),
      TranslatableSection(
        'encouragements',
        joinKey: 'id',
        fields: <String>['text'],
      ),
    ],
  );

  /// 全部文档（scaffold / check-content / stamp 按此遍历）。
  static const List<TranslatableDoc> docs = <TranslatableDoc>[
    routes,
    narrativeSegments,
    narrativeGeneric,
    focusTags,
    trailLandmarks,
    dayparts,
    worldNow,
  ];

  static TranslatableDoc docFor(String file) => docs.firstWhere(
    (TranslatableDoc doc) => doc.file == file,
    // i18n-ignore: 内部异常消息
    orElse: () => throw ArgumentError('未知内容文件: $file'),
  );
}
