import 'package:flutter/widgets.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_input.dart';
import '../../../../../l10n/generated/app_localizations.dart';

/// 出发配置里的「写给做到那天的自己」输入 Sheet；返回正文或 null。
class DepartureFutureLetterSheet extends StatefulWidget {
  const DepartureFutureLetterSheet({super.key});

  @override
  State<DepartureFutureLetterSheet> createState() =>
      _DepartureFutureLetterSheetState();
}

class _DepartureFutureLetterSheetState
    extends State<DepartureFutureLetterSheet> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String body = _controller.text.trim();
    if (body.isEmpty) {
      setState(() => _error = l10n.futureLetterBodyRequired);
      return;
    }
    if (body.length > 200) {
      setState(() => _error = l10n.futureLetterTooLong);
      return;
    }
    Navigator.of(context).pop(body);
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.futureLetterWriteTitle,
          style: AppTextStyles.sans(
            size: 16,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.futureLetterRouteLinked,
          style: AppTextStyles.sans(size: 11.5, color: tokens.inkMuted),
        ),
        const SizedBox(height: 12),
        AppInput(
          key: const Key('departure-future-letter-input'),
          controller: _controller,
          placeholder: l10n.futureLetterBodyHint,
          label: l10n.futureLetterBodyLabel,
          maxLines: 4,
          maxLength: 200,
          onChanged: (_) => setState(() => _error = null),
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            _error!,
            style: AppTextStyles.sans(size: 11.5, color: tokens.danger),
          ),
        ],
        const SizedBox(height: 14),
        AppButton(
          key: const Key('departure-future-letter-save'),
          label: l10n.futureLetterWriteSave,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
