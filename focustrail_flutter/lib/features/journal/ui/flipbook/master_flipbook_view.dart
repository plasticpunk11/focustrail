import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../canvas/journal_canvas.dart';

/// 只读总手账本：左右滑动 + 明确按钮 + 页码。
class MasterFlipbookView extends StatefulWidget {
  const MasterFlipbookView({
    super.key,
    required this.pages,
    required this.initialIndex,
    required this.hasDraft,
    required this.onCreate,
    required this.onContinueDraft,
    required this.onEdit,
    required this.onDelete,
    required this.onExport,
    this.onExportBook,
    this.pageBoundaryKey,
    this.busy = false,
    this.focusVersion = 0,
  });

  final List<SavedJournalPage> pages;
  final int initialIndex;
  final bool hasDraft;
  final VoidCallback onCreate;
  final VoidCallback onContinueDraft;
  final ValueChanged<SavedJournalPage> onEdit;
  final ValueChanged<SavedJournalPage> onDelete;
  final ValueChanged<SavedJournalPage> onExport;
  final VoidCallback? onExportBook;
  final GlobalKey? pageBoundaryKey;
  final bool busy;

  /// 同一页保存后 updatedAt/排序变化但索引可能恰好不变；父级递增此值，
  /// 明确要求翻页书重新对齐 [initialIndex]。
  final int focusVersion;

  @override
  State<MasterFlipbookView> createState() => _MasterFlipbookViewState();
}

class _MasterFlipbookViewState extends State<MasterFlipbookView> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.pages.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.pages.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void didUpdateWidget(covariant MasterFlipbookView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pages.isEmpty) {
      _index = 0;
      return;
    }

    final int lastIndex = widget.pages.length - 1;
    final int requestedIndex = widget.initialIndex.clamp(0, lastIndex);
    final bool focusChanged =
        widget.initialIndex != oldWidget.initialIndex ||
        widget.focusVersion != oldWidget.focusVersion;
    if (focusChanged || _index >= widget.pages.length) {
      _index = focusChanged ? requestedIndex : lastIndex;
      if (_controller.hasClients) {
        _controller.jumpToPage(_index);
      } else {
        // 从空态切换到多页时，PageView 尚未挂载；等首轮布局后再定位。
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _controller.hasClients) {
            _controller.jumpToPage(_index);
          }
        });
      }
    }
  }

  Duration get _pageTurnDuration =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : const Duration(milliseconds: 180);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (widget.pages.isEmpty) {
      return _EmptyBook(
        onCreate: widget.hasDraft ? widget.onContinueDraft : widget.onCreate,
      );
    }

    final SavedJournalPage page = widget.pages[_index];
    return Column(
      children: <Widget>[
        Expanded(
          child: Stack(
            children: <Widget>[
              PageView.builder(
                controller: _controller,
                itemCount: widget.pages.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  final SavedJournalPage item = widget.pages[index];
                  return _PageStage(
                    page: item,
                    boundaryKey: index == _index
                        ? widget.pageBoundaryKey
                        : null,
                  );
                },
              ),
              if (_index > 0)
                Positioned(
                  left: 4,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AppIconButton(
                      icon: LucideIcons.chevronLeft,
                      label: l10n.journalPreviousPage,
                      hitSize: 48,
                      onPressed: () => _controller.previousPage(
                        duration: _pageTurnDuration,
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
                ),
              if (_index < widget.pages.length - 1)
                Positioned(
                  right: 4,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AppIconButton(
                      icon: LucideIcons.chevronRight,
                      label: l10n.journalNextPage,
                      hitSize: 48,
                      onPressed: () => _controller.nextPage(
                        duration: _pageTurnDuration,
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            l10n.journalPageCounter(_index + 1, widget.pages.length),
            style: TextStyle(
              fontSize: 11,
              color: context.tokens.inkMuted,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
        _BookActionBar(
          page: page,
          onEdit: () => widget.onEdit(page),
          onNew: widget.onCreate,
          onDelete: () => widget.onDelete(page),
          onExport: widget.busy ? null : () => widget.onExport(page),
          onExportBook: widget.busy ? null : widget.onExportBook,
        ),
      ],
    );
  }
}

class _PageStage extends StatelessWidget {
  const _PageStage({required this.page, this.boundaryKey});
  final SavedJournalPage page;
  final GlobalKey? boundaryKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = math
            .min(
              (constraints.maxWidth - 32) / kJournalCanvasWidth,
              (constraints.maxHeight - 24) / kJournalCanvasHeight,
            )
            .clamp(0.35, 1.2);
        return Center(
          child: SizedBox(
            width: kJournalCanvasWidth * scale,
            height: kJournalCanvasHeight * scale,
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: boundaryKey,
                child: JournalCanvas(
                  trip: page.trip,
                  paperStyle: page.paperStyle,
                  fontStyle: page.fontStyle,
                  elements: page.elements,
                  strokes: page.strokes,
                  showSelection: false,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BookActionBar extends StatelessWidget {
  const _BookActionBar({
    required this.page,
    required this.onEdit,
    required this.onNew,
    required this.onDelete,
    required this.onExport,
    this.onExportBook,
  });

  final SavedJournalPage page;
  final VoidCallback onEdit;
  final VoidCallback onNew;
  final VoidCallback onDelete;
  final VoidCallback? onExport;
  final VoidCallback? onExportBook;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: l10n.journalEditPage,
              height: 48,
              labelColor: context.tokens.ctaInk,
              onPressed: onEdit,
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 2,
            runSpacing: 2,
            children: <Widget>[
              AppIconButton(
                icon: LucideIcons.plus,
                label: l10n.journalNewPage,
                hitSize: 48,
                onPressed: onNew,
              ),
              AppIconButton(
                icon: LucideIcons.download,
                label: l10n.journalExportPng,
                hitSize: 48,
                onPressed: onExport,
              ),
              if (onExportBook != null)
                AppIconButton(
                  icon: LucideIcons.bookOpen,
                  label: l10n.journalExportBook,
                  hitSize: 48,
                  onPressed: onExportBook,
                ),
              AppIconButton(
                icon: LucideIcons.trash2,
                label: l10n.journalDeletePage,
                hitSize: 48,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyBook extends StatelessWidget {
  const _EmptyBook({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.journalNoPages,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.journalCreate,
              labelColor: context.tokens.ctaInk,
              onPressed: onCreate,
            ),
          ],
        ),
      ),
    );
  }
}
