import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/user_settings.dart';

/// 基地（cabin）写路径的统一入口。
///
/// 三个覆盖层原来是 UI 直接调 `focusStoreProvider` 写库，既绕过 controller
/// 也各自重复错误处理；收敛到这里与 settings 的 `SettingsActions` 同构
/// （A3-cabin-02）。
class CabinMutations {
  const CabinMutations(this._ref);

  final Ref _ref;

  Future<void> updateNickname(String nickname) => _ref
      .read(focusStoreProvider)
      .updateSettings(
        (UserSettings current) => current.copyWith(nickname: nickname),
      );

  Future<void> addJournal({
    required String routeId,
    required String title,
    required String content,
    required String mood,
    required String weather,
  }) => _ref
      .read(focusStoreProvider)
      .addJournalEntry(
        routeId: routeId,
        title: title,
        content: content,
        mood: mood,
        weather: weather,
      );

  Future<void> deleteJournal(String id) =>
      _ref.read(focusStoreProvider).deleteJournalEntry(id);

  Future<void> addPhoto({
    required String routeId,
    required String imageUrl,
    required String caption,
    required String locationLabel,
    double? elevationM,
  }) => _ref
      .read(focusStoreProvider)
      .addTripPhoto(
        routeId: routeId,
        imageUrl: imageUrl,
        caption: caption,
        locationLabel: locationLabel,
        elevationM: elevationM,
      );

  Future<void> deletePhoto(String id) =>
      _ref.read(focusStoreProvider).deleteTripPhoto(id);
}

final Provider<CabinMutations> cabinMutationsProvider =
    Provider<CabinMutations>(CabinMutations.new);
