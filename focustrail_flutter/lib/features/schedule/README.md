# 日程页（Schedule）

移动端优先的时间块日程：**日 / 三日 / 周** 三种网格视图 + 每日弹性待办 + 冲突分栏 / 集群卡 + 拖拽调时 + 重复系列三档作用域。执行计划见 `docs/schedule-timetable-flutter-execution-plan.md`。

## 分层

```
lib/features/schedule/
├─ controller/
│  ├─ schedule_view_controller.dart   # 锚点日期、视图、折叠、手动展开、筛选、搜索
│  ├─ schedule_actions.dart           # 增删改 / 移动 / 缩放 / 完成 / 跳过 / 专注预填 / 撤销注册
│  └─ schedule_undo.dart              # 5 秒撤销命令（命令 + 反向操作）
└─ ui/
   ├─ schedule_view.dart              # 页面骨架：单行页头 / 周条 / 现在条 + 预算轨 / 网格 / 撤销条
   ├─ theme/schedule_palette.dart     # TagColorKey → 点色 / 浅底 / 描边
   └─ widgets/
      ├─ schedule_header.dart         # 单行：标题（菜单入口）+ 日/三日/周 + 新建；筛选·折叠·全屏·弹性在菜单里
      ├─ schedule_week_strip.dart     # 单日模式 7 天条（星期 / 日期 / 已排时长 + 左右滑动翻页）
      ├─ schedule_now_bar.dart        # 现在条 + 时间预算轨（已过 / 接下来已排 / 自由）
      ├─ schedule_grid.dart           # 时间轴 + 日期表头 + 当前线 + 折叠段 + 就地空档 + 拖拽
      ├─ schedule_block_tile.dart     # 白卡 + 3px 色条：标题 / 时间 / 圆形勾选 / 进行中剩余
      ├─ schedule_editor_sheet.dart   # 新建 / 编辑：速记识别、重复、时间标尺、作用范围
      ├─ schedule_filter_sheet.dart   # 搜索 + 标签多选 + 统计卡 + 标签管理入口
      ├─ schedule_tag_manager_sheet.dart
      ├─ schedule_overlap_sheet.dart  # 重叠簇详情
      ├─ schedule_scope_sheet.dart    # 仅本次 / 本次及以后 / 整个系列
      ├─ schedule_flexible_sheet.dart # 弹性抽屉：排入空档 / 顺延明天 / 新增
      └─ schedule_undo_bar.dart
```

纯领域逻辑在 `lib/domain/`：

- `models/plan_item.dart`：可重复条目（`startMinute == null` 即弹性待办）。
- `models/plan_occurrence.dart`：展开后的实例（`originalDate` + `scheduledDate` + 覆盖 + 实际专注）。
- `models/plan_occurrence_override.dart`：单次覆盖（改期 / 改时 / 标题 / 完成 / 跳过 / 删除）。
- `services/plan_occurrence_expander.dart`：按重复规则展开窗口内实例并聚合专注秒数。
- `services/plan_item_split.dart`：「本次及以后」拆分系列 + 清理失效覆盖。
- `services/timeline_layout.dart`：64px/小时、连续 ≥2h 空白折叠成 40px 条、分钟↔像素。
- `services/occurrence_packing.dart`：单日分栏、三日/周集群、空闲档期查找。
- `services/quick_schedule_parser.dart`：标题里的自然语言时间（「明天 14:30 周会 45 分钟」）。

## 关键行为

- **折叠**：默认把连续 ≥2 小时的空白折成 40px 空闲条，点条展开；任何有安排的时段不折叠。
- **拖拽**：长按 260ms 进入移动，15 分钟吸附，跨列改日期；底边手柄缩放，最短 15 分钟。
- **重复作用域**：仅本次写覆盖；本次及以后拆分为新系列；整个系列改系列并清理失效覆盖。
- **撤销**：命令式反向操作，撤销条悬浮在 BottomNav 之上 5 秒。
- **专注**：编辑器「专注」写入 `pendingScheduleDepartureProvider` 并抑制当天提醒，跳探索页选路线；结算按 `plan_occurrence_id` 回写实际时长，完成态按「跳过 > 手动覆盖 > 实际达标 > 部分完成」判定。
- **分类**：`FocusTag` 即分类（含 `colorKey`）；删除为软删除，历史会话仍可解析。

## 测试

- 纯领域：`test/domain/recurrence_rule_test.dart`、`plan_occurrence_expander_test.dart`、`plan_item_split_test.dart`、`timeline_layout_test.dart`、`occurrence_packing_test.dart`、`quick_schedule_parser_test.dart`。
- Widget：`test/features/schedule/schedule_drag_test.dart`、`schedule_editor_test.dart`、`schedule_sheets_test.dart`。
- 视觉基线：`test/golden/schedule_golden_test.dart`（日 / 三日 / 周 / 拖动预览 / 撤销条 / 编辑器 / 深色）。

## 提醒与出发（沿用）

- 到点提醒由 `PlanReminderPlanner` 按展开后的实例规划，跳过 / 删除 / 改期 / 单次关闭都会生效；总开关关闭或正在专注时不排。
- 通知点击按 `occurrenceId` 定位实例，写入出发预填后进入探索页。
