import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/active_focus_snapshot.dart';
import '../../domain/models/departure_config.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/roam_session.dart';
import '../../domain/models/roam_session_spec.dart';
import '../../domain/models/settlement_result.dart';

/// 覆盖层类型。所有覆盖层都由 `overlayControllerProvider` 驱动，
/// 不使用额外路由（迁移计划 §3 规则 6）。
sealed class AppOverlay {
  const AppOverlay();
}

final class RouteDetailOverlay extends AppOverlay {
  const RouteDetailOverlay({required this.routeId});

  final String routeId;
}

final class DepartureConfigOverlay extends AppOverlay {
  const DepartureConfigOverlay({required this.routeId});

  final String routeId;
}

/// 漫游出发配置（复用现有出发配置的计时/标签/防分心，去掉路线进度语义）。
final class RoamDepartureConfigOverlay extends AppOverlay {
  const RoamDepartureConfigOverlay({
    required this.placeId,
    this.initialDurationMinutes = 15,
    this.initialTimerMode = TimerMode.countdown,
    this.initialPomoPeriod = 25,
  });

  final String placeId;
  final int initialDurationMinutes;
  final TimerMode initialTimerMode;
  final int initialPomoPeriod;
}

/// 漫游会话（M3 漫游专注页；载荷字段与 M2 保持一致）。
final class RoamSessionOverlay extends AppOverlay {
  const RoamSessionOverlay({required this.spec});

  final RoamSessionSpec spec;
}

/// 漫游结束占位结算（M3 最小返回；M4 替换为完整漫游结算页）。
final class RoamSettleOverlay extends AppOverlay {
  const RoamSettleOverlay({required this.session, required this.placeId});

  final RoamSession session;
  final String placeId;
}

/// 结伴徒步 · 创建房间（半屏抽屉）。
final class PartyCreateOverlay extends AppOverlay {
  const PartyCreateOverlay({required this.routeId});

  final String routeId;
}

/// 结伴徒步 · 邀请等待厅（全屏覆盖层）。
final class PartyWaitingOverlay extends AppOverlay {
  const PartyWaitingOverlay();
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
}

/// 结伴徒步 · 合影结算（全屏覆盖层）。
final class PartySettleOverlay extends AppOverlay {
  const PartySettleOverlay({required this.result});

  final SettlementResult result;
}

final class SettlementOverlay extends AppOverlay {
  const SettlementOverlay({required this.result});

  final SettlementResult result;
}

/// 旅程报告（Phase 7：替代 Phase 4 的页级回放入口）。
final class TrekReportOverlay extends AppOverlay {
  const TrekReportOverlay({required this.trekId});

  final String trekId;
}

/// 旅记 · 日记详情（纸页内页；翻页经同类型原位替换载荷）。
final class DiaryDetailOverlay extends AppOverlay {
  const DiaryDetailOverlay({required this.diaryId});

  final String diaryId;
}

/// 旅记 · 明信片详情（3:2 翻面）。
final class PostcardDetailOverlay extends AppOverlay {
  const PostcardDetailOverlay({required this.postcardId});

  final String postcardId;
}

/// 旅记 · 成就详情（全屏贴纸轮播，左右滑动切换成就）。
final class AchievementDetailOverlay extends AppOverlay {
  const AchievementDetailOverlay({required this.achievementId});

  final String achievementId;
}

final class StoreOverlay extends AppOverlay {
  const StoreOverlay();
}

final class SettingsOverlay extends AppOverlay {
  const SettingsOverlay();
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
  /// 顶层覆盖层内部的模态返回拦截器（如专注会话的结束确认 / 混音 Sheet）。
  /// 返回 `true` 表示已消费返回键 / Esc，外壳不再关闭该覆盖层。
  OverlayBackHandler? backHandler;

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

/// 顶层覆盖层内部的模态返回拦截器（如专注会话的结束确认 / 混音 Sheet）。
///
/// 返回 `true` 表示已消费返回键 / Esc，外壳不再关闭该覆盖层；返回
/// `false` 时保持原有 `closeTop()` 行为。
typedef OverlayBackHandler = bool Function();
