import '../../domain/models/focus_tag.dart';
import '../../l10n/generated/app_localizations.dart';

/// 内置标签展示名（D6 / P3-7）：`isCustom == false` 时忽略 DB 里的
/// `name`（历史中文值），按 id 查 ARB；自定义标签用 name。
///
/// `rawName` 传 DB 兜底值（历史行的 name），未知内置 id 时回落它。
String focusTagLabel(AppLocalizations l10n, FocusTag tag) {
  if (tag.isCustom) return tag.name;
  return builtInTagLabel(l10n, tag.id, fallback: tag.name);
}

/// 按 id 解析内置标签展示名；未知 id（历史数据/异常）回落 [fallback]。
String builtInTagLabel(
  AppLocalizations l10n,
  String? tagId, {
  String fallback = '',
}) {
  switch (tagId) {
    case 'tag-work':
      return l10n.focusSessionDefaultTag;
    case 'tag-study':
      return l10n.archiveTagStudy;
    case 'tag-read':
      return l10n.archiveTagRead;
    case 'tag-write':
      return l10n.archiveTagWrite;
    case 'tag-explore':
      return l10n.settlementDefaultTag;
    default:
      return fallback;
  }
}

/// 按 id 解析内置标签名，id 为空或未知时回落当前语言的默认标签。
String focusTagLabelById(AppLocalizations l10n, String? tagId) =>
    builtInTagLabel(l10n, tagId, fallback: l10n.focusDefaultTagName);
