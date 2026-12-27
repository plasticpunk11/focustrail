import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/view_swap.dart';
import '../../../data/providers.dart';
import '../../../domain/models/journal_models.dart';
import '../../../domain/models/roam_session.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/journal_achievements_controller.dart';
import '../controller/journal_studio_controller.dart';
import '../controller/journal_studio_state.dart';
import 'export/journal_book_export_sheet.dart';
import 'flipbook/master_flipbook_view.dart';
import 'journal_export_coordinator.dart';
import 'passport/achievement_passport_view.dart';
import 'studio/journal_studio_page.dart';
import 'studio/journal_trip_picker.dart';

/// 第 4 Tab「旅记」：手账本 + 成就护照。
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  int _section = 0;
  int _sectionDirection = 0;
  int _initialIndex = 0;
  int _focusVersion = 0;
  String? _pendingFocusPageId;
  final GlobalKey _pageBoundaryKey = GlobalKey();
  bool _exportingCurrent = false;
  bool _exportingBook = false;
  List<SavedJournalPage>? _bookExportPages;

  Future<void> _createOrContinue(JournalDraft? draft) async {
    final controller = ref.read(journalStudioControllerProvider.notifier);
    if (draft != null && draft.isDirty) {
      controller.restoreDraft(draft);
    } else {
      final route = await showJournalTripPicker(context, ref);
      if (route == null) return;
      await controller.startWithRoute(route);
    }
    if (!mounted) return;
    final SavedJournalPage? saved = await JournalStudioPage.open(context);
    _focusSavedPage(saved);
  }

  Future<void> _edit(SavedJournalPage page) async {
    ref.read(journalStudioControllerProvider.notifier).restorePage(page);
    final SavedJournalPage? saved = await JournalStudioPage.open(context);
    _focusSavedPage(saved);
  }

  Future<void> _openRoamJournal(RoamSession session) async {
    ref.read(roamJournalRequestProvider.notifier).state = null;
    final controller = ref.read(journalStudioControllerProvider.notifier);
    await controller.startWithRoam(session);
    if (!mounted || controller.currentState == null) return;
    final SavedJournalPage? saved = await JournalStudioPage.open(context);
    _focusSavedPage(saved);
  }

  void _focusSavedPage(SavedJournalPage? saved) {
    if (saved == null || !mounted) return;
    final List<SavedJournalPage> pages =
        ref.read(journalPagesProvider).valueOrNull?.pages ??
        const <SavedJournalPage>[];
    final int index = pages.indexWhere(
      (SavedJournalPage p) => p.id == saved.id,
    );
    if (index >= 0) {
      setState(() {
        _initialIndex = index;
        _focusVersion++;
        _pendingFocusPageId = null;
      });
    } else {
      // drift 的 watch 可能尚未发出保存后的新排序；下一次 build 再对齐，
      // 不能拿着旧列表把新页定位到错误索引。
      _pendingFocusPageId = saved.id;
    }
  }

  void _selectSection(int value) {
    if (value == _section) return;
    setState(() {
      _sectionDirection = value - _section;
      _section = value;
    });
  }

  Future<void> _useReward(JournalRewardTarget target) async {
    final controller = ref.read(journalStudioControllerProvider.notifier);
    final existing = ref.read(journalStudioControllerProvider);
    var opened = existing?.editor != null;
    if (!opened) {
      final draft = await ref.read(journalDraftProvider.future);
      if (!mounted) return;
      if (draft != null) {
        controller.restoreDraft(draft);
        opened = true;
      } else {
        final route = await showJournalTripPicker(context, ref);
        if (route == null || !mounted) return;
        await controller.startWithRoute(route);
        opened = true;
      }
    }
    if (!opened || !mounted) return;
    if (_section != 0) {
      setState(() {
        _sectionDirection = -_section;
        _section = 0;
      });
    }
    // 先推入创作台再携带奖励目标，避免 build 阶段同步消费并连续弹出两次。
    final Future<SavedJournalPage?> studio = JournalStudioPage.open(context);
    controller.openReward(target);
    final SavedJournalPage? saved = await studio;
    _focusSavedPage(saved);
  }

  Future<void> _delete(SavedJournalPage page) async {
    final l10n = AppLocalizations.of(context);
    final bool confirmed = await showJournalActionConfirm(
      context,
      title: l10n.journalDeletePageTitle,
      message: l10n.journalDeletePageMessage,
      confirmLabel: l10n.journalDeletePage,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(journalStoreProvider).deletePage(page.id);
  }

  Future<void> _exportCurrent(SavedJournalPage page) async {
    if (_exportingCurrent || _exportingBook) return;
    setState(() => _exportingCurrent = true);
    try {
      await exportJournalCurrentPage(
        context,
        ref,
        _pageBoundaryKey,
        'focustrail-journal-${page.id}',
      );
    } finally {
      if (mounted) setState(() => _exportingCurrent = false);
    }
  }

  Future<void> _exportBook(List<SavedJournalPage> pages) async {
    if (_exportingBook || _exportingCurrent || pages.isEmpty) return;
    setState(() {
      _exportingBook = true;
      _bookExportPages = pages;
    });
  }

  Future<void> _onBookImagesReady(List<ui.Image> images) async {
    await exportJournalBookImages(
      context,
      ref,
      images,
      pages: _bookExportPages ?? const <SavedJournalPage>[],
    );
    if (mounted) {
      setState(() {
        _exportingBook = false;
        _bookExportPages = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    ref.listen<RoamSession?>(roamJournalRequestProvider, (
      RoamSession? previous,
      RoamSession? next,
    ) {
      if (next != null) unawaited(_openRoamJournal(next));
    });
    final AsyncValue<JournalPageBatch> pagesAsync = ref.watch(
      journalPagesProvider,
    );
    final JournalDraft? draft = ref.watch(journalDraftProvider).valueOrNull;
    final int claimableCount = ref.watch(journalClaimableCountProvider);
    final JournalPageBatch? pageBatch = pagesAsync.valueOrNull;
    final List<SavedJournalPage> pages =
        pageBatch?.pages ?? const <SavedJournalPage>[];
    final int corruptedCount = pageBatch?.corruptedPageIds.length ?? 0;
    final String? pendingFocusId = _pendingFocusPageId;
    if (pendingFocusId != null) {
      final int index = pages.indexWhere(
        (SavedJournalPage page) => page.id == pendingFocusId,
      );
      if (index >= 0) {
        _initialIndex = index;
        _focusVersion++;
        _pendingFocusPageId = null;
      }
    }

    return DefaultTextStyle.merge(
      style: TextStyle(
        fontFamily: AppFonts.sans,
        fontFamilyFallback: AppFonts.sansCjkFallback,
      ),
      child: ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: <Widget>[
              Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          l10n.journalHubTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        _SectionSwitch(
                          index: _section,
                          pageCount: pages.length,
                          claimableCount: claimableCount,
                          onChanged: _selectSection,
                        ),
                        AppButton(
                          key: const Key('journal-world-mailbox'),
                          label: l10n.worldMailboxEntry,
                          icon: const Icon(LucideIcons.mail, size: 15),
                          variant: AppButtonVariant.outline,
                          height: 48,
                          onPressed: () => ref
                              .read(overlayControllerProvider.notifier)
                              .open(const WorldMailboxOverlay()),
                        ),
                        AppButton(
                          label: draft?.isDirty == true
                              ? l10n.journalContinueDraft
                              : l10n.journalCreate,
                          icon: Icon(
                            draft?.isDirty == true
                                ? LucideIcons.penLine
                                : LucideIcons.plus,
                            size: 15,
                          ),
                          height: 48,
                          labelColor: tokens.ctaInk,
                          onPressed: () => _createOrContinue(draft),
                        ),
                      ],
                    ),
                  ),
                  if (pagesAsync.hasError)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.journalLoadFailed),
                    )
                  else
                    Expanded(
                      child: DirectionalViewSwap(
                        direction: _sectionDirection,
                        child: KeyedSubtree(
                          key: ValueKey<int>(_section),
                          child: _section == 0
                              ? Column(
                                  children: <Widget>[
                                    if (corruptedCount > 0)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          0,
                                          16,
                                          6,
                                        ),
                                        child: Text(
                                          l10n.journalCorruptedPages(
                                            corruptedCount,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: tokens.inkSecondary,
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: MasterFlipbookView(
                                        pages: pages,
                                        initialIndex: _initialIndex,
                                        focusVersion: _focusVersion,
                                        hasDraft: draft?.isDirty ?? false,
                                        busy:
                                            _exportingCurrent || _exportingBook,
                                        onCreate: () => _createOrContinue(null),
                                        onContinueDraft: () =>
                                            _createOrContinue(draft),
                                        onEdit: _edit,
                                        onDelete: _delete,
                                        pageBoundaryKey: _pageBoundaryKey,
                                        onExport: _exportCurrent,
                                        onExportBook: () => _exportBook(pages),
                                      ),
                                    ),
                                  ],
                                )
                              : AchievementPassportView(
                                  onUseReward: _useReward,
                                  onGoToStudio: () => _createOrContinue(draft),
                                ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_exportingBook && _bookExportPages != null)
                JournalBookExporter(
                  pages: _bookExportPages!,
                  onComplete: _onBookImagesReady,
                  onFailure: () {
                    if (mounted) {
                      setState(() {
                        _exportingBook = false;
                        _bookExportPages = null;
                      });
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionSwitch extends StatelessWidget {
  const _SectionSwitch({
    required this.index,
    required this.pageCount,
    required this.claimableCount,
    required this.onChanged,
  });

  final int index;
  final int pageCount;
  final int claimableCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: context.tokens.bgElevated,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Expanded(
            child: _Segment(
              label: l10n.journalSectionPages(pageCount),
              selected: index == 0,
              onTap: () => onChanged(0),
            ),
          ),
          Expanded(
            child: _Segment(
              label: l10n.journalSectionAchievements,
              selected: index == 1,
              badgeCount: claimableCount,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.segment,
          curve: Curves.linear,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? context.tokens.bgSurface
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -7,
                  top: -6,
                  child: Container(
                    key: const ValueKey<String>(
                      'journal-section-claimable-badge',
                    ),
                    constraints: const BoxConstraints(minWidth: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.tokens.danger,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontSize: 8.5,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: context.tokens.bgSurface,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
