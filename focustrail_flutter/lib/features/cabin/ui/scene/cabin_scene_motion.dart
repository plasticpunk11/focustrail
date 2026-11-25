import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'cabin_layout.dart';

/// 基地场景的动效驱动：单 Ticker + 抬升阻尼。
///
/// 只 repaint 场景层（CustomPaint 的 `repaint`），不重建 Widget 树。
class CabinSceneMotion extends ChangeNotifier {
  CabinSceneMotion({required TickerProvider vsync, required this.animate}) {
    _ticker = vsync.createTicker(_onTick)..start();
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  bool animate;
  double elapsed = 0;

  /// 当前高亮 / 选中的对象。
  CabinObjectId? active;

  /// 每个对象的抬升进度 0..1。
  final Map<CabinObjectId, double> lift = <CabinObjectId, double>{
    for (final CabinObjectId id in CabinObjectId.values) id: 0,
  };

  void setActive(CabinObjectId? id) {
    if (active == id) return;
    active = id;
    notifyListeners();
  }

  void _onTick(Duration now) {
    double dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dt <= 0) return;
    if (dt > 0.05) dt = 0.05;

    bool changed = false;
    if (animate) {
      elapsed += dt;
      changed = true;
    }

    for (final CabinObjectId id in CabinObjectId.values) {
      final double target = active == id ? 1 : 0;
      final double current = lift[id] ?? 0;
      final double next =
          current + (target - current) * (1 - 1 / (1 + dt * 14));
      if ((next - current).abs() > 0.0005) {
        lift[id] = next;
        changed = true;
      } else if (next != current && (next - target).abs() < 0.001) {
        lift[id] = target;
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
