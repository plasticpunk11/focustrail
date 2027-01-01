import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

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

    final Map<String, List<FocusSession>> groups =
        <String, List<FocusSession>>{};
    for (final FocusSession session in sorted) {
      final String key = sessionDateKey(
        endedAt: session.endedAt,
        startedAt: session.startedAt,
      );
      groups.putIfAbsent(key, () => <FocusSession>[]).add(session);
    }
    final List<String> dayKeys = groups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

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
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tokens.bgSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: tokens.hairline),
                    ),
                    child: AppIcon(
                      const KubaiLineIcon(KubaiLineIcons.x),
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
              style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
            ),
          )
        else
          for (final String dayKey in dayKeys) ...<Widget>[
            _DayGroup(
              key: ValueKey<String>('archive-records-day-$dayKey'),
              dayKey: dayKey,
              sessions: groups[dayKey]!,
              tagNames: tagNames,
              tokens: tokens,
            ),
          ],
      ],
    );
  }

  static DateTime _endedAt(FocusSession session) => parseIsoLocal(
    session.endedAt.isNotEmpty ? session.endedAt : session.startedAt,
  );
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({
    super.key,
    required this.dayKey,
    required this.sessions,
    required this.tagNames,
    required this.tokens,
  });

  final String dayKey;
  final List<FocusSession> sessions;
  final Map<String, String> tagNames;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime date = DateTime.parse(dayKey);
    final int totalMinutes = sessions.fold<int>(
      0,
      (int sum, FocusSession s) =>
          sum + ArchiveRecordsSheet._analytics.sessionMinutes(s),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.archiveRecordDayTotal(
                archiveDateMedium(l10n, date),
                archiveWeekdayFull(l10n, date),
                formatDurationMinutes(totalMinutes),
                sessions.length,
              ),
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
          ),
        ),
        for (int index = 0; index < sessions.length; index += 1) ...<Widget>[
          _RecordRow(
            session: sessions[index],
            tagName: archiveTagName(
              l10n,
              ArchiveRecordsSheet._analytics.sessionTagId(sessions[index]),
              tagNames[ArchiveRecordsSheet._analytics.sessionTagId(
                    sessions[index],
                  )] ??
                  '',
            ),
            tokens: tokens,
          ),
          if (index < sessions.length - 1)
            Container(height: 1, color: tokens.hairline),
        ],
      ],
    );
  }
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: KubaiLineIcon(
              KubaiLineIcons.clock,
              size: 17,
              color: tokens.inkPrimary,
            ),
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
                    formatHmRange(started, ended),
                    session.distractCount,
                  ),
                  style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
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
            ],
          ),
        ],
      ),
    );
  }
}
