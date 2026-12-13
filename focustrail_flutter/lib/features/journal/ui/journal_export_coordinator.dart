import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/journal_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'export/journal_export.dart';
import 'export/journal_export_service.dart';
import 'journal_feedback.dart';

/// 保存当前可见页：[boundaryKey] 必须包住只读画布。
Future<bool> exportJournalCurrentPage(
  BuildContext context,
  WidgetRef ref,
  GlobalKey boundaryKey,
  String name,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ref
        .read(journalExportServiceProvider)
        .exportCurrent(boundaryKey, name);
    if (context.mounted) {
      showJournalFeedback(context, message: l10n.journalExportSuccess);
    }
    return true;
  } on Object {
    if (context.mounted) {
      showJournalFeedback(
        context,
        message: l10n.journalExportFailed,
        destructive: true,
      );
    }
    return false;
  }
}

Future<bool> exportJournalBookImages(
  BuildContext context,
  WidgetRef ref,
  List<ui.Image> images, {
  List<SavedJournalPage> pages = const <SavedJournalPage>[],
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    try {
      await ref
          .read(journalExportServiceProvider)
          .exportBook(
            images,
            l10n.journalBookExportTitle,
            l10n.journalBookExportSubtitle(images.length),
            pageCaptions: <JournalBookPageCaption>[
              for (int i = 0; i < pages.length; i++)
                JournalBookPageCaption(
                  title: pages[i].tripTitle,
                  route: pages[i].location,
                  pageLabel: l10n.journalPageCounter(i + 1, pages.length),
                ),
            ],
          );
      if (context.mounted) {
        showJournalFeedback(context, message: l10n.journalExportSuccess);
      }
      return true;
    } on Object {
      if (context.mounted) {
        showJournalFeedback(
          context,
          message: l10n.journalExportFailed,
          destructive: true,
        );
      }
      return false;
    }
  } finally {
    for (final ui.Image image in images) {
      image.dispose();
    }
  }
}
