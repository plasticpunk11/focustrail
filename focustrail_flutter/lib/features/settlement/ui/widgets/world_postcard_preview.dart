import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 世界明信片预览浮层：预览图 + 背面寄语 chips / 换一批 / 自己改 + 保存/分享/关闭。
class WorldPostcardPreview extends StatefulWidget {
  const WorldPostcardPreview({
    super.key,
    required this.bytes,
    required this.busy,
    required this.encouragements,
    this.whispers = const <String>[],
    required this.backNote,
    required this.onBackNoteChanged,
    required this.onSave,
    required this.onShare,
    required this.onClose,
  });

  final Uint8List bytes;
  final bool busy;
  final List<String> encouragements;
  final List<String> whispers;
  final String backNote;
  final ValueChanged<String> onBackNoteChanged;
  final Future<void> Function() onSave;
  final Future<void> Function() onShare;
  final VoidCallback onClose;

  @override
  State<WorldPostcardPreview> createState() => _WorldPostcardPreviewState();
}

class _WorldPostcardPreviewState extends State<WorldPostcardPreview> {
  late final TextEditingController _controller;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.backNote);
  }

  @override
  void didUpdateWidget(WorldPostcardPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.backNote != widget.backNote &&
        _controller.text != widget.backNote) {
      _controller.text = widget.backNote;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> get _chips {
    if (widget.encouragements.isEmpty) return const <String>[];
    final int count = widget.encouragements.length < 4
        ? widget.encouragements.length
        : 4;
    return <String>[
      for (int i = 0; i < count; i += 1)
        widget.encouragements[(_offset + i) % widget.encouragements.length],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onClose,
        child: ColoredBox(
          color: const Color(0xBF000000),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                constraints: const BoxConstraints(maxWidth: 360),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.hairline),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          widget.bytes,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.postcardBackTitle,
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.postcardBackHint,
                        style: AppTextStyles.sans(
                          size: 10.5,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (widget.whispers.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          l10n.postcardPickWhisper,
                          style: AppTextStyles.sans(
                            size: 10.5,
                            color: tokens.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final String whisper in widget.whispers)
                              GestureDetector(
                                key: ValueKey<String>(
                                  'postcard-whisper-$whisper',
                                ),
                                onTap: widget.busy
                                    ? null
                                    : () {
                                        _controller.text = whisper;
                                        widget.onBackNoteChanged(whisper);
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.bgSurface,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: tokens.hairline),
                                  ),
                                  child: Text(
                                    whisper,
                                    style: AppTextStyles.sans(
                                      size: 10.5,
                                      color: tokens.inkSecondary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (_chips.isNotEmpty)
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final String chip in _chips)
                              GestureDetector(
                                key: ValueKey<String>('postcard-chip-$chip'),
                                onTap: widget.busy
                                    ? null
                                    : () {
                                        _controller.text = chip;
                                        widget.onBackNoteChanged(chip);
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.bgElevated,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: tokens.hairline),
                                  ),
                                  child: Text(
                                    chip,
                                    style: AppTextStyles.sans(
                                      size: 10.5,
                                      color: tokens.inkSecondary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppInput(
                              key: const Key('postcard-back-note'),
                              controller: _controller,
                              placeholder: l10n.postcardBackPlaceholder,
                              maxLength: 60,
                              maxLines: 2,
                              onSubmitted: (String value) =>
                                  widget.onBackNoteChanged(value.trim()),
                            ),
                          ),
                          const SizedBox(width: 6),
                          AppButton(
                            label: l10n.postcardBackShuffle,
                            variant: AppButtonVariant.ghost,
                            height: 36,
                            onPressed: widget.busy
                                ? null
                                : () => setState(() => _offset += 4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          AppButton(
                            label: l10n.postcardSave,
                            height: 40,
                            icon: const Icon(LucideIcons.download, size: 14),
                            isBusy: widget.busy,
                            onPressed: () => unawaited(widget.onSave()),
                          ),
                          AppButton(
                            label: l10n.postcardShare,
                            variant: AppButtonVariant.outline,
                            height: 40,
                            icon: const Icon(LucideIcons.share, size: 14),
                            onPressed: widget.busy
                                ? null
                                : () => unawaited(widget.onShare()),
                          ),
                          AppButton(
                            label: l10n.postcardClose,
                            variant: AppButtonVariant.ghost,
                            height: 40,
                            onPressed: widget.busy ? null : widget.onClose,
                          ),
                        ],
                      ),
                      if (widget.busy) ...<Widget>[
                        const SizedBox(height: 10),
                        const AppSpinner(size: 20),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
