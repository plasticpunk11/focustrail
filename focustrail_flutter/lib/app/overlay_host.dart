import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/overlay/overlay_controller.dart';

import '../features/archive/ui/trek_report_view.dart';
import '../features/cabin/ui/modals/base_stats_modal.dart';
import '../features/cabin/ui/modals/journal_modal.dart';
import '../features/cabin/ui/modals/photo_album_modal.dart';
import '../features/collection/ui/achievement_book_view.dart';
import '../features/collection/ui/encounter_book_view.dart';
import '../features/collection/ui/souvenir_book_view.dart';
import '../features/cozyroom/ui/chest_reward_view.dart';
import '../features/cozyroom/ui/collectibles_view.dart';
import '../features/cozyroom/ui/diary_view.dart';
import '../features/cozyroom/ui/wardrobe_view.dart';
import '../features/explore/ui/route_detail_sheet.dart';
import '../features/focus_session/ui/departure_config_sheet.dart';
import '../features/focus_session/ui/focus_session_view.dart';
import '../features/party/ui/party_create_sheet.dart';
import '../features/party/ui/party_settle_view.dart';
import '../features/party/ui/party_waiting_view.dart';
import '../features/settings/ui/settings_view.dart';
import '../features/settlement/ui/settlement_view.dart';
import '../features/store/ui/store_view.dart';

/// 覆盖层挂载点：读取 `overlayControllerProvider` 的栈并渲染。
///
/// Phase 7 起所有覆盖层均为真实页面，仍保持「单一状态源」结构。
class OverlayHost extends ConsumerWidget {
  const OverlayHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppOverlayState overlay = ref.watch(overlayControllerProvider);
    if (overlay.isEmpty) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: <Widget>[
        for (final AppOverlay layer in overlay.layers)
          Positioned.fill(child: _buildLayer(context, ref, layer)),
      ],
    );
  }

  Widget _buildLayer(BuildContext context, WidgetRef ref, AppOverlay layer) {
    switch (layer) {
      case DepartureConfigOverlay(:final String routeId):
        return DepartureConfigSheet(
          key: ValueKey<String>('departure-$routeId'),
          routeId: routeId,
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
        return const PartyWaitingView(key: ValueKey<String>('party-waiting'));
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
        return const StoreView(key: ValueKey<String>('store'));
      case SettingsOverlay():
        return const SettingsView(key: ValueKey<String>('settings'));
      case CozyWardrobeOverlay():
        return const CozyWardrobeView(key: ValueKey<String>('cozy-wardrobe'));
      case CozyCollectiblesOverlay():
        return const CozyCollectiblesView(
          key: ValueKey<String>('cozy-collectibles'),
        );
      case CozyDiaryOverlay(:final initialTrailEntryId):
        // 带实例参数：key 必须随参数变化，避免 OverlayController 按类型去重时
        // 复用旧 State 导致 initialTrailEntryId 被忽略。
        return CozyDiaryView(
          key: ValueKey<String>('diary-${initialTrailEntryId ?? ''}'),
          initialTrailEntryId: initialTrailEntryId,
        );
      case CozyChestRewardOverlay(:final reward):
        return CozyChestRewardView(
          key: ValueKey<String>(
            'chest-${reward.collectibleId ?? reward.coins}',
          ),
          reward: reward,
        );
      case BookOverlay(:final BookKind kind, :final initialEncounterId):
        return switch (kind) {
          BookKind.souvenir => const SouvenirBookView(
            key: ValueKey<String>('book-souvenir'),
          ),
          BookKind.achievement => const AchievementBookView(
            key: ValueKey<String>('book-achievement'),
          ),
          BookKind.encounter => EncounterBookView(
            key: ValueKey<String>('book-encounter-${initialEncounterId ?? ''}'),
            initialEncounterId: initialEncounterId,
          ),
        };
      case BaseModalOverlay(:final BaseModalKind kind, :final initialPhotoId):
        return switch (kind) {
          BaseModalKind.journal => const JournalModal(
            key: ValueKey<String>('modal-journal'),
          ),
          BaseModalKind.photo => PhotoAlbumModal(
            key: ValueKey<String>('modal-photo-${initialPhotoId ?? ''}'),
            initialPhotoId: initialPhotoId,
          ),
          BaseModalKind.handbook => const BaseStatsModal(
            key: ValueKey<String>('modal-handbook'),
          ),
        };
    }
  }
}
