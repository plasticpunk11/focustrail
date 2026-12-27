import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/roam_session.dart';

/// 跨 feature 的「打开漫游手账」请求：结算页写入一次会话，旅记页消费后清空。
///
/// 放在 data 层避免 `features/settlement` 直接 import `features/journal`
/// （分层规则：feature 之间禁止交叉 import）。
final StateProvider<RoamSession?> roamJournalRequestProvider =
    StateProvider<RoamSession?>((ref) => null);
