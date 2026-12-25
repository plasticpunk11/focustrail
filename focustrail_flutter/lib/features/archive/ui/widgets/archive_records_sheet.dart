import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/models/focus_session.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../domain/support/date_key.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

class ArchiveRecordsSheet extends StatelessWidget {
  const ArchiveRecordsSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.sessions,
    required this.tags,
  });

  final String title;
  final String subtitle;
  final List<FocusSession> sessions;
  final List<FocusTag> tags;

  static const ArchiveAnalytics _analytics = ArchiveAnalytics();

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<FocusSession> sessions,
    required List<FocusTag> tags,
  }) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) => ArchiveRecordsSheet(
      title: title,
      subtitle: subtitle,
      sessions: sessions,
      tags: tags,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FocusSession> sorted = List<FocusSession>.of(sessions)
      ..sort(
        (FocusSession a, FocusSession b) => _endedAt(b).compareTo(_endedAt(a)),
      );
    final Map<String, String> tagNames = <String, String>{
      for (final FocusTag tag in tags) tag.id: tag.name,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTextStyles.sans(
                        size: 18,
                        weight: FontWeight.w600,
                        letterSpacing: -0.36,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: l10n.archiveCloseRecords,
                child: GestureDetector(
                  key: const ValueKey<String>('archive-records-close'),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tokens.bgSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: tokens.hairline),
                    ),
                    child: Icon(
                      LucideIcons.x,
                      size: 17,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(height: 1, color: tokens.hairline),
        if (sorted.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 8),
            child: Text(
              l10n.archiveRecordsEmpty,
              style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
            ),
          )
        else
          for (int index = 0; index < sorted.length; index += 1) ...<Widget>[
            _RecordRow(
              session: sorted[index],
              tagName: archiveTagName(
                l10n,
                _analytics.sessionTagId(sorted[index]),
                tagNames[_analytics.sessionTagId(sorted[index])] ?? '',
              ),
              tokens: tokens,
            ),
            if (index < sorted.length - 1)
              Container(height: 1, color: tokens.hairline),
          ],
      ],
    );
  }

  static DateTime _endedAt(FocusSession session) => parseIsoLocal(
    session.endedAt.isNotEmpty ? session.endedAt : session.startedAt,
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.session,
    required this.tagName,
    required this.tokens,
  });

  final FocusSession session;
  final String tagName;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final DateTime started = parseIsoLocal(
      session.startedAt.isNotEmpty ? session.startedAt : session.endedAt,
    );
    final DateTime ended = parseIsoLocal(
      session.endedAt.isNotEmpty ? session.endedAt : session.startedAt,
    );
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = ArchiveRecordsSheet._analytics.sessionMinutes(session);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.clock, size: 17, color: tokens.inkPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tagName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.archiveRecordDateDistractions(
                    archiveMediumDate(l10n, ended),
                    session.distractCount,
                  ),
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                formatDurationMinutes(minutes),
                style: AppTextStyles.mono(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatHmRange(started, ended),
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
