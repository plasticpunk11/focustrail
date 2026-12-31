import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/roam_session_spec.dart';
import '../features/archive/ui/trek_report_view.dart';
import '../features/explore/ui/route_detail_sheet.dart';
import '../features/focus_session/ui/departure_config_sheet.dart';
import '../features/focus_session/ui/focus_session_view.dart';
import '../features/focus_session/ui/roam_departure_config_sheet.dart';
import '../features/journal/ui/diary/diary_detail_view.dart';
import '../features/journal/ui/passport/passport_sticker_detail.dart';
import '../features/journal/ui/postcards/postcard_detail_view.dart';
import '../features/party/ui/party_create_sheet.dart';
import '../features/party/ui/party_settle_view.dart';
import '../features/party/ui/party_waiting_view.dart';
import '../features/settings/ui/settings_view.dart';
import '../features/settlement/ui/roam_settlement_view.dart';
import '../features/settlement/ui/settlement_view.dart';
import '../features/store/ui/store_view.dart';
import '../l10n/generated/app_localizations.dart';
import '../shared/overlay/overlay_controller.dart';
import 'overlay_stage.dart';

/// 覆盖层挂载点：读取 `overlayControllerProvider` 的栈并交给 [OverlayStage]。
///
/// 始终构建舞台（不能在逻辑栈为空时返回 `SizedBox.shrink()`）：退场动画
/// 进行中逻辑栈已为空，舞台必须在场才能播完最后一帧并正常卸载。
class OverlayHost extends ConsumerWidget {
  const OverlayHost({super.key, this.drillProgress, this.presentedEmpty});

  /// 下钻进度（供 `AppShell` 的 Tab 壳视差使用）。
  final ValueNotifier<double>? drillProgress;

  /// 呈现态是否为空（供探索地图交互门禁使用）。
  final ValueNotifier<bool>? presentedEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppOverlayState overlay = ref.watch(overlayControllerProvider);
    return OverlayStage(
      layers: overlay.layers,
      layerBuilder: (BuildContext context, AppOverlay layer) =>
          _buildLayer(context, ref, layer),
      drillProgress: drillProgress,
      presentedEmpty: presentedEmpty,
      onDismissOverlay: (AppOverlay layer) {
        ref.read(overlayControllerProvider.notifier).close(layer);
      },
      semanticLabelBuilder: (BuildContext context, AppOverlay layer) =>
          _semanticLabel(ref, context, layer),
    );
  }

  String _semanticLabel(
    WidgetRef ref,
    BuildContext context,
    AppOverlay overlay,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (overlay) {
      RouteDetailOverlay(:final String routeId) =>
        ref.read(catalogProvider).valueOrNull?.routeById(routeId)?.name ??
            l10n.motionOverlayRouteDetail,
      DepartureConfigOverlay() => l10n.motionOverlayDeparture,
      RoamDepartureConfigOverlay() => l10n.roamDepartureTitle,
      RoamSessionOverlay() => l10n.roamFocusTitle,
      RoamSettleOverlay() => l10n.roamSettleTitle,
      PartyCreateOverlay() => l10n.partyTitle,
      FocusSessionOverlay() => l10n.motionOverlayFocusSession,
      PartyWaitingOverlay() => l10n.motionOverlayPartyWaiting,
      SettlementOverlay() => l10n.motionOverlaySettlement,
      PartySettleOverlay() => l10n.motionOverlayPartySettle,
      TrekReportOverlay() => l10n.archiveReportSubtitle,
      StoreOverlay() => l10n.storeTitle,
      SettingsOverlay() => l10n.settingsTitle,
      DiaryDetailOverlay() => l10n.tabJournal,
      PostcardDetailOverlay() => l10n.journalPostcardDetailTitle,
      AchievementDetailOverlay() => l10n.journalSectionAchievements,
    };
  }

  Widget _buildLayer(BuildContext context, WidgetRef ref, AppOverlay layer) {
    switch (layer) {
      case DepartureConfigOverlay(:final String routeId):
        return DepartureConfigSheet(
          key: ValueKey<String>('departure-$routeId'),
          routeId: routeId,
        );
      case RoamDepartureConfigOverlay(
        :final String placeId,
        :final int initialDurationMinutes,
        :final TimerMode initialTimerMode,
        :final int initialPomoPeriod,
      ):
        return RoamDepartureConfigSheet(
          key: ValueKey<String>('roam-departure-$placeId'),
          placeId: placeId,
          initialDurationMinutes: initialDurationMinutes,
          initialTimerMode: initialTimerMode,
          initialPomoPeriod: initialPomoPeriod,
        );
      case RoamSessionOverlay(:final RoamSessionSpec spec):
        return FocusSessionView(
          key: ValueKey<String>('roam-session-${spec.routeId}'),
          routeId: spec.routeId,
          config: spec.config,
          roamSpec: spec,
          roamGraph: ref.watch(roamGraphProvider(spec.placeId)),
        );
      case RoamSettleOverlay(:final session, :final String placeId):
        return RoamSettlementView(
          key: ValueKey<String>('roam-settle-${session.id}'),
          session: session,
          placeId: placeId,
        );
      case FocusSessionOverlay(
        :final String routeId,
        :final config,
        :final restoredSnapshot,
        :final bool isParty,
      ):
        return FocusSessionView(
          key: ValueKey<String>(
            'focus-$routeId-${restoredSnapshot?.savedAtMs ?? 0}',
          ),
          routeId: routeId,
          config: config,
          restoredSnapshot: restoredSnapshot,
          isParty: isParty,
        );
      case PartyCreateOverlay(:final String routeId):
        return PartyCreateSheet(
          key: ValueKey<String>('party-create-$routeId'),
          routeId: routeId,
        );
      case PartyWaitingOverlay():
        return const PartyWaitingView();
      case PartySettleOverlay(:final result):
        return PartySettleView(
          key: ValueKey<String>('party-settle-${result.session.id}'),
          result: result,
        );
      case SettlementOverlay(:final result):
        return SettlementView(
          key: ValueKey<String>('settlement-${result.session.id}'),
          result: result,
        );
      case RouteDetailOverlay(:final String routeId):
        return RouteDetailSheet(
          key: ValueKey<String>('detail-$routeId'),
          routeId: routeId,
        );
      case TrekReportOverlay(:final String trekId):
        return TrekReportView(
          key: ValueKey<String>('report-$trekId'),
          trekId: trekId,
        );
      case StoreOverlay():
        return const StoreView();
      case SettingsOverlay():
        return const SettingsView(key: ValueKey<String>('settings'));
      case DiaryDetailOverlay(:final String diaryId):
        return DiaryDetailView(
          key: ValueKey<String>('diary-$diaryId'),
          diaryId: diaryId,
        );
      case PostcardDetailOverlay(:final String postcardId):
        return PostcardDetailView(
          key: ValueKey<String>('postcard-$postcardId'),
          postcardId: postcardId,
        );
      case AchievementDetailOverlay(:final String achievementId):
        return PassportStickerDetail(
          key: ValueKey<String>('achievement-$achievementId'),
          achievementId: achievementId,
        );
    }
  }
}
