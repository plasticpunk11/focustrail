import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/active_focus_snapshot.dart';
import '../../domain/models/departure_config.dart';
import '../../domain/models/settlement_result.dart';
import '../../domain/services/cozy_room_rules.dart';

/// 覆盖层类型。所有覆盖层都由 `overlayControllerProvider` 驱动，
/// 不使用额外路由（迁移计划 §3 规则 6）。
sealed class AppOverlay {
  const AppOverlay();

  /// 返回键 / 关闭按钮使用的可读标题。
  String get title;
}

final class RouteDetailOverlay extends AppOverlay {
  const RouteDetailOverlay({required this.routeId});

  final String routeId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '路线详情';
}

final class DepartureConfigOverlay extends AppOverlay {
  const DepartureConfigOverlay({required this.routeId});

  final String routeId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '出发配置';
}

/// 结伴徒步 · 创建房间（半屏抽屉）。
final class PartyCreateOverlay extends AppOverlay {
  const PartyCreateOverlay({required this.routeId});

  final String routeId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '结伴徒步';
}

/// 结伴徒步 · 邀请等待厅（全屏覆盖层）。
final class PartyWaitingOverlay extends AppOverlay {
  const PartyWaitingOverlay();

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '邀请等待厅';
}

final class FocusSessionOverlay extends AppOverlay {
  const FocusSessionOverlay({
    required this.routeId,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
  });

  final String routeId;
  final DepartureConfig config;

  /// 恢复会话时携带完整快照；非空时视图按快照重建（对齐 Web 的 `key`）。
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴徒步：地图队友头像 / 队伍条，本场里程从 0 起。
  final bool isParty;

  int? get restoredSnapshotSavedAtMs => restoredSnapshot?.savedAtMs;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '专注会话';
}

/// 结伴徒步 · 合影结算（全屏覆盖层）。
final class PartySettleOverlay extends AppOverlay {
  const PartySettleOverlay({required this.result});

  final SettlementResult result;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '结伴合影';
}

final class SettlementOverlay extends AppOverlay {
  const SettlementOverlay({required this.result});

  final SettlementResult result;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '结算';
}

/// 旅程报告（Phase 7：替代 Phase 4 的页级回放入口）。
final class TrekReportOverlay extends AppOverlay {
  const TrekReportOverlay({required this.trekId});

  final String trekId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '旅程报告';
}

final class StoreOverlay extends AppOverlay {
  const StoreOverlay();

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '商店';
}

final class CozyWardrobeOverlay extends AppOverlay {
  const CozyWardrobeOverlay();

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '我的衣柜';
}

final class CozyCollectiblesOverlay extends AppOverlay {
  const CozyCollectiblesOverlay();

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '卧室收集品';
}

final class CozyDiaryOverlay extends AppOverlay {
  const CozyDiaryOverlay({this.initialTrailEntryId});

  /// 打卡后直接定位到某条日记（可选）。
  final String? initialTrailEntryId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '生活日记';
}

final class CozyChestRewardOverlay extends AppOverlay {
  const CozyChestRewardOverlay({required this.reward});

  final CozyReward reward;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '惊喜宝箱';
}

final class SettingsOverlay extends AppOverlay {
  const SettingsOverlay();

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '设置';
}

/// 3 本图鉴。
enum BookKind {
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  souvenir('纪念品'),
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  achievement('成就'),
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  encounter('奇遇');

  const BookKind(this.label);

  final String label;
}

final class BookOverlay extends AppOverlay {
  const BookOverlay({required this.kind, this.initialEncounterId});

  final BookKind kind;

  /// 打卡后直接定位到某条奇遇（可选）；仅 encounter 图鉴使用。
  final String? initialEncounterId;

  @override
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  String get title => '${kind.label}图鉴';
}

/// 基地三件套（日记本 / 影集 / 基地手账）。
enum BaseModalKind {
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  journal('日记本'),
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  photo('影集'),
  // i18n-ignore（调试可读标题，暂无 UI 消费方；键设计后接入 l10n）
  handbook('基地手账');

  const BaseModalKind(this.label);

  final String label;
}

final class BaseModalOverlay extends AppOverlay {
  const BaseModalOverlay({required this.kind, this.initialPhotoId});

  final BaseModalKind kind;

  /// 打卡后直接定位到某张照片（可选）；仅 photo 影集使用。
  final String? initialPhotoId;

  @override
  String get title => kind.label;
}

/// 覆盖层栈（后进者在上）。
///
/// Web 端用 9 个独立布尔/ID 表示覆盖层；这里收敛为一个有序栈，
/// 既保证「单一导航源」，也让 Android 返回键有确定的关闭顺序。
class AppOverlayState {
  const AppOverlayState(this.layers);

  static const AppOverlayState empty = AppOverlayState(<AppOverlay>[]);

  final List<AppOverlay> layers;

  bool get isEmpty => layers.isEmpty;

  bool get isNotEmpty => layers.isNotEmpty;

  AppOverlay? get top => layers.isEmpty ? null : layers.last;

  bool contains<T extends AppOverlay>() => layers.any((AppOverlay o) => o is T);
}

class OverlayController extends Notifier<AppOverlayState> {
  @override
  AppOverlayState build() => AppOverlayState.empty;

  /// 打开覆盖层：同类型只保留一个实例，并置于栈顶（对齐 Web 的单例语义）。
  void open(AppOverlay overlay) {
    final List<AppOverlay> next = state.layers
        .where((AppOverlay layer) => layer.runtimeType != overlay.runtimeType)
        .toList();
    next.add(overlay);
    state = AppOverlayState(List<AppOverlay>.unmodifiable(next));
  }

  /// 关闭指定实例（不存在时无副作用）。
  void close(AppOverlay overlay) {
    if (!state.layers.contains(overlay)) {
      return;
    }
    final List<AppOverlay> next = state.layers
        .where((AppOverlay layer) => layer != overlay)
        .toList();
    state = AppOverlayState(List<AppOverlay>.unmodifiable(next));
  }

  /// 关闭栈顶；返回是否有覆盖层被关闭。
  bool closeTop() {
    if (state.isEmpty) {
      return false;
    }
    final List<AppOverlay> next = state.layers.sublist(
      0,
      state.layers.length - 1,
    );
    state = AppOverlayState(List<AppOverlay>.unmodifiable(next));
    return true;
  }

  bool closeIfContains<T extends AppOverlay>() {
    if (!state.contains<T>()) {
      return false;
    }
    final List<AppOverlay> next = state.layers
        .where((AppOverlay layer) => layer is! T)
        .toList();
    state = AppOverlayState(List<AppOverlay>.unmodifiable(next));
    return true;
  }

  void closeAll() {
    if (state.isEmpty) {
      return;
    }
    state = AppOverlayState.empty;
  }
}

final NotifierProvider<OverlayController, AppOverlayState>
overlayControllerProvider =
    NotifierProvider<OverlayController, AppOverlayState>(OverlayController.new);
