# onboarding

对应 Web 源：components/OnboardingFlow.tsx（已重写为手记式引导，见 `docs/onboarding-redesign.md`）

## 结构

- `ui/onboarding_flow.dart`：外壳。顶栏（返回 / 跳过）、页面槽位、圆点 + CTA；完成时调用
  `onboardingControllerProvider.complete()`（seed 侧幂等）。
- `ui/onboarding_pages.dart`：7 屏（封面 / 选路 / 换算 / 宽限 / 收录 / 隐私 / 开始）。
- `ui/onboarding_timeline.dart`：每屏一个 `AnimationController` 的时间轴基类，元素按毫秒取分段进度。
- `ui/onboarding_theme.dart`：纸张、墨色、阴影与四类动效常量，深色随主题切换。
- `ui/widgets/`：`paper_scene`（纸面与颗粒）、`trail_line`（生长的路线）、`photo_print`（显影照片）、
  `stamp_mark`（纪念章）、`onboarding_copy`（眉标 / 标题 / 正文 / 小字）。
- `controller/onboarding_controller.dart`：`hasSeenOnboarding` 写入与 demo seed。

## 行为

- 可跳过、可回看；返回键逐屏回退，封面再返回不退出。
- 页面一旦访问过就常驻，只有当前屏与正在退出的那一屏的 `Ticker` 在跑；`MediaQuery.disableAnimations`
  为真时直接停在终态。
- 通知权限只在最后一屏的开关里请求，三分支：授予 → 开启；被拒 / 平台不支持 → 保持关闭并提示。

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导；引导页里的 25:00 / 2.50 km / 60%
  是演示用的静态数值（不读业务数据），集中写在 `onboarding_pages.dart` 的页面常量里。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。
