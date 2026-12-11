/// 全部业务枚举。
///
/// 与 Web 端 `src/types/focustrail.ts` 的字符串字面量一一对应，
/// `wire` 值即为持久化/接口使用的原始字符串。
library;

/// 每有效专注 1 分钟沿路线前进的固定米数。
const int kMetersPerFocusMinute = 100;

/// 历史会话换算率，仅用于读取旧数据与历史对拍；新产品会话固定为 100 米/分钟。
enum ConvertRate implements WireEnum {
  rate50(50),
  rate100(100),
  rate200(200);

  const ConvertRate(this.metersPerMinute);

  final int metersPerMinute;

  @override
  String get wire => '$metersPerMinute';

  static ConvertRate fromWire(int value) {
    for (final ConvertRate rate in values) {
      if (rate.metersPerMinute == value) return rate;
    }
    throw FormatException('未知换算率: $value'); // i18n-ignore: 内部异常消息
  }

  /// 读取路径用：未知值返回 null，由调用方决定回落策略。
  static ConvertRate? fromWireOrNull(int value) {
    for (final ConvertRate rate in values) {
      if (rate.metersPerMinute == value) return rate;
    }
    return null;
  }
}

/// 语言偏好（持久化到 `app_settings.locale`）。
///
/// `system` 表示跟随系统（DB 存 NULL）。真正的 locale 解析在展示层完成，
/// 领域层只持有这个不依赖 Flutter 的枚举。
enum AppLocalePref implements WireEnum {
  system('system'),
  zh('zh'),
  en('en'),
  ja('ja'),
  zhHant('zh_Hant');

  const AppLocalePref(this.wire);

  @override
  final String wire;

  static AppLocalePref fromWire(String value) =>
      _byWire(values, value, 'AppLocalePref');

  static AppLocalePref? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 地图样式（遗留持久化字段）。
///
/// 底图已收敛为 GoMap 家族单一样式（随主题深浅切换，
/// 见 `MapStyleRegistry.resolve`）；此枚举仅为兼容已存数据
/// 的 `mapStyle` 列保留，不再被任何 UI 或底图解析读取。
enum MapStyle implements WireEnum {
  auto('auto'),
  satellite('satellite'),
  topo('topo'),
  osm('osm'),
  cartoDark('carto_dark'),
  cartoLight('carto_light');

  const MapStyle(this.wire);

  @override
  final String wire;

  static MapStyle fromWire(String value) => _byWire(values, value, 'MapStyle');

  static MapStyle? fromWireOrNull(String value) => _byWireOrNull(values, value);
}

/// 环境声通道（9 声部）。
enum AmbientSoundChannel implements WireEnum {
  wind('wind'),
  stream('stream'),
  campfire('campfire'),
  rain('rain'),
  birds('birds'),
  footsteps('footsteps'),
  leaves('leaves'),
  snowwind('snowwind'),
  crickets('crickets');

  const AmbientSoundChannel(this.wire);

  @override
  final String wire;

  static AmbientSoundChannel fromWire(String value) =>
      _byWire(values, value, 'AmbientSoundChannel');
}

/// `AmbientSoundType = 'none' | AmbientSoundChannel`。
enum AmbientSoundType implements WireEnum {
  none('none', null),
  wind('wind', AmbientSoundChannel.wind),
  stream('stream', AmbientSoundChannel.stream),
  campfire('campfire', AmbientSoundChannel.campfire),
  rain('rain', AmbientSoundChannel.rain),
  birds('birds', AmbientSoundChannel.birds),
  footsteps('footsteps', AmbientSoundChannel.footsteps),
  leaves('leaves', AmbientSoundChannel.leaves),
  snowwind('snowwind', AmbientSoundChannel.snowwind),
  crickets('crickets', AmbientSoundChannel.crickets);

  const AmbientSoundType(this.wire, this.channel);

  @override
  final String wire;
  final AmbientSoundChannel? channel;

  static AmbientSoundType fromWire(String value) =>
      _byWire(values, value, 'AmbientSoundType');
}

/// 计时模式。
enum TimerMode implements WireEnum {
  countdown('countdown'),
  countup('countup'),
  pomodoro('pomodoro');

  const TimerMode(this.wire);

  @override
  final String wire;

  static TimerMode fromWire(String value) =>
      _byWire(values, value, 'TimerMode');

  static TimerMode? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 路线价格类型。
enum RoutePriceType implements WireEnum {
  free('free'),
  iap('iap'),
  pro('pro');

  const RoutePriceType(this.wire);

  @override
  final String wire;

  static RoutePriceType fromWire(String value) =>
      _byWire(values, value, 'RoutePriceType');
}

/// 徒步记录状态。
enum TrekStatus implements WireEnum {
  active('active'),
  paused('paused'),
  finished('finished');

  const TrekStatus(this.wire);

  @override
  final String wire;

  static TrekStatus fromWire(String value) =>
      _byWire(values, value, 'TrekStatus');

  static TrekStatus? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 里程碑图标。
enum MilestoneIcon implements WireEnum {
  start('start'),
  village('village'),
  camp('camp'),
  pass('pass'),
  peak('peak');

  const MilestoneIcon(this.wire);

  @override
  final String wire;

  static MilestoneIcon fromWire(String value) =>
      _byWire(values, value, 'MilestoneIcon');
}

/// 纪念品符号。
enum SouvenirSymbol implements WireEnum {
  peak('peak'),
  cloud('cloud'),
  compass('compass'),
  shell('shell'),
  cairn('cairn'),
  lantern('lantern'),
  ridge('ridge'),
  star('star'),
  alpine('alpine'),
  stone('stone');

  const SouvenirSymbol(this.wire);

  @override
  final String wire;

  static SouvenirSymbol fromWire(String value) =>
      _byWire(values, value, 'SouvenirSymbol');
}

/// 专注标签图标。
enum FocusTagIcon implements WireEnum {
  work('work'),
  study('study'),
  book('book'),
  pen('pen'),
  compass('compass'),
  spark('spark');

  const FocusTagIcon(this.wire);

  @override
  final String wire;

  static FocusTagIcon fromWire(String value) =>
      _byWire(values, value, 'FocusTagIcon');

  static FocusTagIcon? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 日程分类 / 专注标签颜色（低饱和六色）。
enum TagColorKey implements WireEnum {
  obsidian('obsidian'),
  cobalt('cobalt'),
  moss('moss'),
  amber('amber'),
  rose('rose'),
  violet('violet');

  const TagColorKey(this.wire);

  @override
  final String wire;

  /// 未知或空值回退到 [obsidian]，避免历史数据导致解析失败。
  static TagColorKey fromWire(String? value) {
    for (final TagColorKey key in values) {
      if (key.wire == value) return key;
    }
    return obsidian;
  }
}

/// 奇遇类型。
enum EncounterKind implements WireEnum {
  wildlife('wildlife'),
  vista('vista');

  const EncounterKind(this.wire);

  @override
  final String wire;

  static EncounterKind fromWire(String value) =>
      _byWire(values, value, 'EncounterKind');
}

/// 奇遇画面母题（18 种，含 vista）。
enum WildlifeMotif implements WireEnum {
  chough('chough'),
  squirrel('squirrel'),
  falcon('falcon'),
  ptarmigan('ptarmigan'),
  stork('stork'),
  hare('hare'),
  muskdeer('muskdeer'),
  monkey('monkey'),
  pheasant('pheasant'),
  gazelle('gazelle'),
  vulture('vulture'),
  redpanda('redpanda'),
  snowleopard('snowleopard'),
  ibex('ibex'),
  marmot('marmot'),
  crane('crane'),
  bharal('bharal'),
  vista('vista');

  const WildlifeMotif(this.wire);

  @override
  final String wire;

  static WildlifeMotif fromWire(String value) =>
      _byWire(values, value, 'WildlifeMotif');
}

/// 基地摆件键（5 个）。
enum CabinPropKey implements WireEnum {
  marmotFigurine('marmot_figurine'),
  craneTotem('crane_totem'),
  ibexCarving('ibex_carving'),
  alpineCairn('alpine_cairn'),
  starLantern('star_lantern');

  const CabinPropKey(this.wire);

  @override
  final String wire;

  static CabinPropKey fromWire(String value) =>
      _byWire(values, value, 'CabinPropKey');
}

/// 成就分类。
enum AchievementCategory implements WireEnum {
  route('route'),
  milestone('milestone'),
  cumulative('cumulative');

  const AchievementCategory(this.wire);

  @override
  final String wire;

  static AchievementCategory fromWire(String value) =>
      _byWire(values, value, 'AchievementCategory');
}

/// 主题。
enum AppThemeMode implements WireEnum {
  dark('dark'),
  light('light');

  const AppThemeMode(this.wire);

  @override
  final String wire;

  static AppThemeMode fromWire(String value) =>
      _byWire(values, value, 'AppThemeMode');

  static AppThemeMode? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 动画质量。
enum AnimationQuality implements WireEnum {
  high('high'),
  low('low');

  const AnimationQuality(this.wire);

  @override
  final String wire;

  static AnimationQuality fromWire(String value) =>
      _byWire(values, value, 'AnimationQuality');

  static AnimationQuality? fromWireOrNull(String value) =>
      _byWireOrNull(values, value);
}

/// 待定 moment 类型。
enum MomentKind implements WireEnum {
  journal('journal'),
  photo('photo');

  const MomentKind(this.wire);

  @override
  final String wire;

  static MomentKind fromWire(String value) =>
      _byWire(values, value, 'MomentKind');
}

/// 统计范围。
enum StatsRange implements WireEnum {
  day('day'),
  week('week'),
  month('month'),
  year('year');

  const StatsRange(this.wire);

  @override
  final String wire;

  static StatsRange fromWire(String value) =>
      _byWire(values, value, 'StatsRange');
}

T? _byWireOrNull<T extends Enum>(List<T> values, String wire) {
  for (final T value in values) {
    final String candidate = switch (value) {
      final WireEnum e => e.wire,
      _ => value.name,
    };
    if (candidate == wire) return value;
  }
  return null;
}

T _byWire<T extends Enum>(List<T> values, String wire, String label) {
  for (final T value in values) {
    final String candidate = switch (value) {
      final WireEnum e => e.wire,
      _ => value.name,
    };
    if (candidate == wire) return value;
  }
  throw FormatException('$label 未定义取值: $wire'); // i18n-ignore: 内部异常消息
}

/// 让 [_byWire] 在泛型上能读取 wire 值。
abstract interface class WireEnum {
  String get wire;
}

/// 给需要「空」语义的枚举提供 wire 名称。
extension AmbientSoundTypeWire on AmbientSoundType {
  bool get isNone => this == AmbientSoundType.none;
}
