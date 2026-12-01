import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/theme/app_shad_theme.dart';
import '../core/theme/design_tokens.dart';
import '../core/widgets/app_action_row.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/app_icon_button.dart';
import '../core/widgets/app_input.dart';
import '../core/widgets/app_progress.dart';
import '../core/widgets/app_section_header.dart';
import '../core/widgets/app_segmented_control.dart';
import '../core/widgets/app_separator.dart';
import '../core/widgets/app_spinner.dart';
import '../core/widgets/app_surface.dart';
import '../core/widgets/app_switch.dart';

/// 组件画廊：标准控件的唯一参考样式（迁移计划 §7.1 第 7 项）。
///
/// 只在 dev 预览入口使用，不注册到生产 GoRouter。
/// 每个控件展示默认/选中/禁用/加载状态，明暗由外层主题切换控制。
class ComponentGalleryPage extends StatefulWidget {
  const ComponentGalleryPage({super.key});

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  bool _switchOn = false;
  String _segment = 'a';
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '组件画廊',
              style: AppShadTheme.of(
                MediaQuery.platformBrightnessOf(context),
              ).textTheme.h2,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(title: 'Button'),
            AppButton(label: 'Primary', onPressed: () {}),
            const SizedBox(height: 8),
            AppButton(
              label: 'Outline',
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Ghost',
              variant: AppButtonVariant.ghost,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Destructive',
              variant: AppButtonVariant.destructive,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            const AppButton(label: 'Disabled', onPressed: null),
            const SizedBox(height: 8),
            AppButton(label: 'Loading', onPressed: () {}, isBusy: true),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'IconButton'),
            Row(
              children: <Widget>[
                AppIconButton(
                  icon: LucideIcons.settings,
                  label: '设置',
                  onPressed: () {},
                ),
                const AppIconButton(icon: LucideIcons.settings, label: '禁用'),
              ],
            ),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'SegmentedControl'),
            AppSegmentedControl<String>(
              options: const <String, String>{'a': '选项 A', 'b': '选项 B'},
              value: _segment,
              label: '示例分段',
              onChanged: (String v) => setState(() => _segment = v),
            ),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'Switch'),
            AppSwitch(
              label: '示例开关',
              value: _switchOn,
              onChanged: (bool v) => setState(() => _switchOn = v),
            ),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'Input'),
            AppInput(
              controller: _controller,
              placeholder: '输入内容',
              label: '示例输入',
              onChanged: (_) {},
            ),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'Surface / ActionRow'),
            AppSurface(
              semanticsLabel: '示例卡片',
              child: Text(
                '卡片内容',
                style: TextStyle(color: tokens.inkPrimary, fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            AppActionRow(label: '普通行', onTap: () {}),
            AppActionRow(label: '危险行', destructive: true, onTap: () {}),
            const SizedBox(height: 24),

            const AppSectionHeader(title: 'Progress / Spinner'),
            const AppProgress(value: 0.6),
            const SizedBox(height: 8),
            const AppSpinner(size: 24),
            const AppSeparator(),
          ],
        ),
      ),
    );
  }
}
