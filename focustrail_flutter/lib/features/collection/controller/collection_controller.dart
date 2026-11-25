import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 奇遇图鉴筛选（对齐 Web `EncounterFilter`）。
enum EncounterBookFilter {
  all('全部'),
  wildlife('野生物'),
  vista('风景'),
  unlocked('已解锁');

  const EncounterBookFilter(this.label);

  final String label;
}

/// 图鉴内的瞬态选择状态（关掉覆盖层即丢弃，不落库）。
class EncounterBookController extends Notifier<EncounterBookFilter> {
  @override
  EncounterBookFilter build() => EncounterBookFilter.all;

  void select(EncounterBookFilter value) => state = value;
}

final NotifierProvider<EncounterBookController, EncounterBookFilter>
encounterBookFilterProvider =
    NotifierProvider<EncounterBookController, EncounterBookFilter>(
      EncounterBookController.new,
    );

/// 当前打开的奇遇明信片 id（null 表示列表态）。
class EncounterSelectionController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? encounterId) => state = encounterId;
}

final NotifierProvider<EncounterSelectionController, String?>
encounterSelectionProvider =
    NotifierProvider<EncounterSelectionController, String?>(
      EncounterSelectionController.new,
    );

/// 纪念品册当前打开的路线 id（null 表示列表态）。
class SouvenirSelectionController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? routeId) => state = routeId;
}

final NotifierProvider<SouvenirSelectionController, String?>
souvenirSelectionProvider =
    NotifierProvider<SouvenirSelectionController, String?>(
      SouvenirSelectionController.new,
    );
