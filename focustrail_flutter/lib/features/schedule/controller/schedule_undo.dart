import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 一次可撤销的日程操作（只保留最近一次）。
@immutable
class ScheduleUndoCommand {
  const ScheduleUndoCommand({required this.message, required this.undo});

  final String message;
  final Future<void> Function() undo;
}

/// 撤销条状态：5 秒后自动消失；新命令覆盖旧命令。
class ScheduleUndoController extends Notifier<ScheduleUndoCommand?> {
  Timer? _timer;

  @override
  ScheduleUndoCommand? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void push(ScheduleUndoCommand command) {
    _timer?.cancel();
    state = command;
    _timer = Timer(const Duration(seconds: 5), () {
      state = null;
    });
  }

  Future<void> run() async {
    final ScheduleUndoCommand? command = state;
    _timer?.cancel();
    _timer = null;
    state = null;
    await command?.undo();
  }
}

final NotifierProvider<ScheduleUndoController, ScheduleUndoCommand?>
scheduleUndoProvider =
    NotifierProvider<ScheduleUndoController, ScheduleUndoCommand?>(
      ScheduleUndoController.new,
    );
