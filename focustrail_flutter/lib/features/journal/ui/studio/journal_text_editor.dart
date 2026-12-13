import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_studio_controller.dart';
import '../../controller/journal_studio_state.dart';

class _Field {
  const _Field(this.key, this.label, this.value, {this.multiline = false});

  final String key;
  final String label;
  final String value;
  final bool multiline;
}

/// 按元素类型收集可编辑字段。标题/正文等自动生成内容也完全可改。
Future<void> editSelectedJournalText(
  BuildContext context,
  JournalStudioController controller,
) async {
  final JournalStudioState? studio = controller.currentState;
  final JournalElement? element = studio?.elements
      .where((JournalElement e) => e.id == studio.selectedId)
      .firstOrNull;
  if (element == null) return;
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<_Field> fields = _fieldsFor(element, l10n);
  if (fields.isEmpty) return;
  final Map<String, TextEditingController> editors =
      <String, TextEditingController>{
        for (final _Field field in fields)
          field.key: TextEditingController(text: field.value),
      };

  try {
    await showAppSheet<void>(
      context,
      builder: (BuildContext sheetContext) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final _Field field in fields) ...<Widget>[
              Text(
                field.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              AppInput(
                controller: editors[field.key],
                label: field.label,
                maxLines: field.multiline ? 5 : 1,
              ),
              const SizedBox(height: 14),
            ],
            AppButton(
              label: l10n.journalOk,
              expand: true,
              labelColor: context.tokens.ctaInk,
              onPressed: () {
                final Map<String, String> values = <String, String>{
                  for (final _Field field in fields)
                    field.key: editors[field.key]!.text,
                };
                final String? selectedId = controller.currentState?.selectedId;
                final JournalElement? current = controller
                    .currentState
                    ?.elements
                    .where((JournalElement e) => e.id == selectedId)
                    .firstOrNull;
                if (current != null) {
                  controller.replaceElement(_applyValues(current, values));
                }
                Navigator.of(sheetContext).pop();
              },
            ),
          ],
        );
      },
    );
  } finally {
    for (final TextEditingController editor in editors.values) {
      editor.dispose();
    }
  }
}

List<_Field> _fieldsFor(JournalElement element, AppLocalizations l10n) {
  return switch (element) {
    final JournalHeaderElement e => <_Field>[
      _Field('dayNumber', l10n.journalTextMeta, e.dayNumber),
      _Field('title', l10n.journalTextTitle, e.title),
      _Field('subtitle', l10n.journalTextSubtitle, e.subtitle),
      if (e.kicker != null) _Field('kicker', l10n.journalTextMeta, e.kicker!),
    ],
    final JournalPhotoElement e => <_Field>[
      _Field('caption', l10n.journalTextCaption, e.caption, multiline: true),
      _Field('alt', l10n.journalTextMeta, e.alt),
      if (e.filmCode != null)
        _Field('filmCode', l10n.journalTextMeta, e.filmCode!),
    ],
    final JournalHighlightsElement e => <_Field>[
      _Field('heading', l10n.journalHeading, e.heading),
      _Field(
        'items',
        l10n.journalTextBody,
        e.items.join('\n'),
        multiline: true,
      ),
    ],
    final JournalScheduleElement e => <_Field>[
      _Field('dayLabel', l10n.journalTextMeta, e.dayLabel),
      for (int i = 0; i < e.items.length; i++) ...<_Field>[
        _Field('item-$i-time', l10n.journalTextMeta, e.items[i].time),
        _Field('item-$i-title', l10n.journalTextTitle, e.items[i].title),
        _Field('item-$i-sub', l10n.journalTextCaption, e.items[i].sub),
      ],
    ],
    final JournalEditorialProseElement e => <_Field>[
      if (e.kicker != null) _Field('kicker', l10n.journalTextMeta, e.kicker!),
      _Field('heading', l10n.journalTextTitle, e.heading),
      _Field('body', l10n.journalTextBody, e.body, multiline: true),
      if (e.pullQuote != null)
        _Field(
          'pullQuote',
          l10n.journalTextCaption,
          e.pullQuote!,
          multiline: true,
        ),
    ],
    final JournalMinimalCaptionElement e => <_Field>[
      _Field('text', l10n.journalTextCaption, e.text, multiline: true),
      if (e.meta != null) _Field('meta', l10n.journalTextMeta, e.meta!),
    ],
    final JournalStickyNoteElement e => <_Field>[
      _Field('text', l10n.journalTextBody, e.text, multiline: true),
    ],
    final JournalTornNoteElement e => <_Field>[
      _Field('text', l10n.journalTextBody, e.text, multiline: true),
    ],
    final JournalTicketElement e => <_Field>[
      _Field('title', l10n.journalTextTitle, e.title),
      _Field('serial', l10n.journalTextMeta, e.serial),
    ],
    final JournalStampElement e => <_Field>[
      _Field('mainText', l10n.journalTextTitle, e.mainText),
      _Field('subText', l10n.journalTextSubtitle, e.subText),
    ],
    _ => const <_Field>[],
  };
}

JournalElement _applyValues(
  JournalElement element,
  Map<String, String> values,
) {
  final Map<String, dynamic> json = element.toJson();
  for (final MapEntry<String, String> entry in values.entries) {
    if (!entry.key.startsWith('item-')) json[entry.key] = entry.value;
  }
  if (element is JournalHighlightsElement) {
    json['items'] = values['items']!
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
  }
  if (element is JournalScheduleElement) {
    final List<Map<String, String>> items = <Map<String, String>>[
      for (int i = 0; i < element.items.length; i++)
        <String, String>{
          'time': values['item-$i-time']!,
          'title': values['item-$i-title']!,
          'sub': values['item-$i-sub']!,
        },
    ];
    json['items'] = items;
  }
  return JournalElement.fromJson(json);
}
