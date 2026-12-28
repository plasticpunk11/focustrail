/// 社交平台外跳目标与协议元数据（纯 Dart）。
enum SocialKeywordKind { search, hashtag }

enum SocialLaunchStrategy { schemeThenWeb, universalLink }

enum SocialDevicePlatform { android, ios, other }

enum SocialPlatform {
  xiaohongshu(
    id: 'xiaohongshu',
    isDomestic: true,
    keywordKind: SocialKeywordKind.search,
    launchStrategy: SocialLaunchStrategy.schemeThenWeb,
    schemeTemplate: 'xhsdiscover://search/result?keyword={kw}',
    webTemplate: 'https://www.xiaohongshu.com/search_result?keyword={kw}',
  ),
  douyin(
    id: 'douyin',
    isDomestic: true,
    keywordKind: SocialKeywordKind.search,
    launchStrategy: SocialLaunchStrategy.schemeThenWeb,
    schemeTemplate: 'snssdk1128://search?keyword={kw}',
    webTemplate: 'https://www.douyin.com/search/{kw}',
  ),
  bilibili(
    id: 'bilibili',
    isDomestic: true,
    keywordKind: SocialKeywordKind.search,
    launchStrategy: SocialLaunchStrategy.schemeThenWeb,
    schemeTemplate: 'bilibili://search?keyword={kw}',
    webTemplate: 'https://search.bilibili.com/all?keyword={kw}',
  ),
  instagram(
    id: 'instagram',
    isDomestic: false,
    keywordKind: SocialKeywordKind.hashtag,
    launchStrategy: SocialLaunchStrategy.universalLink,
    schemeTemplate: 'instagram://tag?name={kw}',
    webTemplate: 'https://www.instagram.com/explore/tags/{kw}/',
  ),
  tiktok(
    id: 'tiktok',
    isDomestic: false,
    keywordKind: SocialKeywordKind.search,
    launchStrategy: SocialLaunchStrategy.schemeThenWeb,
    schemeTemplate: 'snssdk1233://search?keyword={kw}',
    iosSchemeTemplate: 'tiktok://search?keyword={kw}',
    webTemplate: 'https://www.tiktok.com/search?q={kw}',
  ),
  youtube(
    id: 'youtube',
    isDomestic: false,
    keywordKind: SocialKeywordKind.search,
    launchStrategy: SocialLaunchStrategy.universalLink,
    schemeTemplate: 'vnd.youtube://results?search_query={kw}',
    iosSchemeTemplate: 'youtube://results?search_query={kw}',
    webTemplate: 'https://www.youtube.com/results?search_query={kw}',
  );

  const SocialPlatform({
    required this.id,
    required this.isDomestic,
    required this.keywordKind,
    required this.launchStrategy,
    required this.schemeTemplate,
    required this.webTemplate,
    this.iosSchemeTemplate,
  });

  final String id;
  final bool isDomestic;
  final SocialKeywordKind keywordKind;
  final SocialLaunchStrategy launchStrategy;
  final String schemeTemplate;
  final String? iosSchemeTemplate;
  final String webTemplate;

  String schemeTemplateFor(SocialDevicePlatform device) =>
      device == SocialDevicePlatform.ios && iosSchemeTemplate != null
      ? iosSchemeTemplate!
      : schemeTemplate;
}
