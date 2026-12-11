/// 计划条目的显示标题回落规则（`PlanItem` 与 `PlanOccurrence` 共用一份）。
///
/// 领域层不持有展示串：无标题且无标签时返回调用方提供的 [fallback]（ARB）。
String resolvePlanTitle({
  String? title,
  String? tagName,
  required String fallback,
}) {
  final String explicit = title?.trim() ?? '';
  if (explicit.isNotEmpty) return explicit;
  final String tag = tagName?.trim() ?? '';
  return tag.isEmpty ? fallback : tag;
}
