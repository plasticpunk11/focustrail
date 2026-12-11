/// 布局常量：手机画框宽度与抽屉高度。
///
/// Web 端用 `max-w-[430px]` 约束内容宽度；Flutter 侧同一数值散落在
/// 页面骨架、Sheet、详情抽屉等多处，集中到这里避免「改一次设计改 13 处」。
library;

/// 内容最大宽度（Web `max-w-[430px]`）。
const double kAppMaxWidth = 430;

/// 普通底部 Sheet 的最大高度比例。
const double kSheetHeightRatio = 0.9;

/// 编辑器类 Sheet（固定底栏 + 内部滚动）的高度比例。
///
/// 该值同时决定 `ShadSheet` 的 `maxHeight` 与内容 `SizedBox` 的高度，
/// 避免出现「约束 0.92、内容 0.8」这种永远不生效的死配置。
const double kSheetFrameHeightRatio = 0.8;
