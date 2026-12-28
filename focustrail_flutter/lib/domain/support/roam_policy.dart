import '../models/enums.dart';

/// 漫游模式编译期开关：`--dart-define=ROAM_MODE_ENABLED=false` 可关闭探索页入口。
const bool kRoamModeEnabled = bool.fromEnvironment(
  'ROAM_MODE_ENABLED',
  defaultValue: true,
);

/// 漫游自由选时口径（与徒步专注对齐，正计时上限统一为 90 分钟）。
const int kRoamMinMinutes = 5;
const int kRoamMaxMinutes = 90;
const int kRoamMinuteStep = 5;
const int kRoamCountupCapMinutes = 90;
const int kRoamPomodoroMinMinutes = 10;
const int kRoamPomodoroMaxMinutes = 60;

/// 目标里程换算：100 米/分钟 × 1.2 余量。
const double kRoamMetersPerMinute = 100;
const double kRoamTargetMargin = 1.2;

/// POI 吸附到图边 / 轨迹的最大距离（米），与构建期 `--poi-radius-m` 默认值一致。
const double kRoamMaxPoiDistanceM = 50;

/// 漫游计划时长（分钟）：倒计时 5–90；正计时按 90 分钟上限；番茄 10–60。
int roamPlannedMinutes({
  required TimerMode mode,
  required int durationMinutes,
  required int pomoPeriod,
}) => switch (mode) {
  TimerMode.countdown => durationMinutes.clamp(
    kRoamMinMinutes,
    kRoamMaxMinutes,
  ),
  TimerMode.countup => kRoamCountupCapMinutes,
  TimerMode.pomodoro => pomoPeriod.clamp(
    kRoamPomodoroMinMinutes,
    kRoamPomodoroMaxMinutes,
  ),
};

/// 漫游正计时是否到达 90 分钟上限（到点自动结束，不折返、不自动结算路线）。
bool roamCountupCapReached(double effectiveSeconds) =>
    effectiveSeconds >= kRoamCountupCapMinutes * 60;

/// 目标里程 = 分钟 × 100 m/min × 1.2 余量。
double roamTargetMeters({
  required TimerMode mode,
  required int durationMinutes,
  required int pomoPeriod,
}) =>
    roamPlannedMinutes(
      mode: mode,
      durationMinutes: durationMinutes,
      pomoPeriod: pomoPeriod,
    ) *
    kRoamMetersPerMinute *
    kRoamTargetMargin;
