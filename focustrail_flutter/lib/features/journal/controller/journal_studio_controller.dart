import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/journal_models.dart';
import '../../../domain/models/roam_catalog.dart';
import '../../../domain/models/roam_journal.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/models/route.dart';
import '../../../domain/services/journal_generation_copy.dart';
import '../../../domain/services/journal_layout_engine.dart';
import '../../../domain/services/journal_store.dart';
import '../../../domain/services/journal_trip_factory.dart';
import '../../../domain/services/roam_journal_composer.dart';
import '../../../domain/services/roam_journal_copy.dart';
import '../../../domain/services/roam_journal_trip_factory.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_journal_copy_l10n.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import 'journal_generation_copy_l10n.dart';
import 'journal_studio_state.dart';

final AutoDisposeNotifierProvider<JournalStudioController, JournalStudioState?>
journalStudioControllerProvider =
    NotifierProvider.autoDispose<JournalStudioController, JournalStudioState?>(
      JournalStudioController.new,
    );

class JournalStudioController extends AutoDisposeNotifier<JournalStudioState?> {
  JournalStudioState? get currentState => state;

  final List<JournalEditorSnapshot> _past = <JournalEditorSnapshot>[];
  final List<JournalEditorSnapshot> _future = <JournalEditorSnapshot>[];
  Timer? _draftTimer;
  Future<void>? _draftWrite;
  int _editRevision = 0;
  int _draftPersistedRevision = -1;
  int _operation = 0;

  @override
  JournalStudioState? build() {
    ref.keepAlive();
    ref.onDispose(() {
      _draftTimer?.cancel();
      unawaited(_flushDraft());
    });
    return null;
  }

  math.Random _rng() => state?.seed == null
      ? Mulberry32(DateTime.now().microsecondsSinceEpoch)
      : Mulberry32(state!.seed! + _operation++);

  AppLocalizations get _l10n {
    final ui.Locale locale =
        ref.read(catalogLocaleProvider) ?? const ui.Locale('zh');
    return lookupAppLocalizations(locale);
  }

  JournalGenerationCopy get _copy => journalGenerationCopy(_l10n);

  JournalEditorSnapshot _generate(
    TripData trip,
    JournalTemplateId template,
    int variant, {
    bool randomize = false,
  }) {
    final List<JournalElement> elements = generateJournalLayoutElements(
      trip,
      template,
      styleVariant: variant,
      randomizeVariation: randomize,
      rng: _rng(),
      copy: _copy,
    );
    final JournalVariantTheme theme = getJournalTemplateVariantTheme(
      template,
      variant,
    );
    return JournalEditorSnapshot(
      trip: trip,
      templateId: normalizeJournalTemplateId(template),
      styleVariant: variant,
      paperStyle: theme.paperStyle,
      fontStyle: theme.fontStyle,
      elements: elements,
      strokes: const <JournalBrushStroke>[],
    );
  }

  Future<TripData> tripForRoute(Route route) async {
    final TrailCatalog catalog = await ref.read(catalogProvider.future);
    final List<FocusSession> sessions =
        ref.read(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final List<FocusSession> own = sessions
        .where((FocusSession s) => s.routeId == route.id)
        .toList(growable: false);
    DateTime? last;
    for (final FocusSession session in own) {
      final DateTime? ended = DateTime.tryParse(session.endedAt)?.toLocal();
      if (ended != null && (last == null || ended.isAfter(last))) last = ended;
    }
    return buildJournalTripData(
      route,
      segments: catalog.narrativesFor(route.id),
      history: JournalTripHistory(
        sessionCount: own.length,
        lastSessionEndedAt: last,
      ),
      copy: _copy,
    );
  }

  Future<void> startWithRoute(
    Route route, {
    JournalStudioMode mode = JournalStudioMode.create,
    int? seed,
  }) async {
    final TripData trip = await tripForRoute(route);
    final JournalEditorSnapshot editor = _generate(
      trip,
      JournalTemplateId.routeGuide,
      0,
    );
    _resetHistory();
    state = JournalStudioState(
      editor: editor,
      // 新建后尚未修改，不应在 Hub 显示“继续草稿”；切换路线则属于编辑。
      isDirty: mode != JournalStudioMode.create,
      seed: seed,
      recentTemplates: <JournalTemplateId>[editor.templateId],
    );
    _scheduleDraft();
  }

  /// 从一次已结算的漫游会话生成漫游手账（独立于官方路线手账叙事）。
  Future<void> startWithRoam(
    RoamSession session, {
    JournalStudioMode mode = JournalStudioMode.create,
    int? seed,
  }) async {
    final RoamCatalog catalog = await ref.read(roamCatalogProvider.future);
    final RoamPlace? place = catalog.placeById(session.placeId);
    if (place == null) return;
    final AppLocalizations l10n = _l10n;
    final RoamJournalCopy copy = roamJournalCopy(l10n);
    final RoamPlaceCopy placeCopy = roamPlaceCopy(l10n, place);
    final RoamJournalDraft draft = const RoamJournalComposer().compose(
      place: place,
      session: session,
      copy: copy,
      placeName: placeCopy.name,
    );
    final TripData trip = buildRoamJournalTripData(
      place: place,
      session: session,
      draft: draft,
      copy: copy,
      placeName: placeCopy.name,
      placeRegion: placeCopy.region,
    );
    final JournalEditorSnapshot editor = _generate(
      trip,
      JournalTemplateId.routeGuide,
      0,
    );
    _resetHistory();
    state = JournalStudioState(
      editor: editor,
      isDirty: mode != JournalStudioMode.create,
      seed: seed,
      recentTemplates: <JournalTemplateId>[editor.templateId],
    );
    _scheduleDraft();
  }

  Future<void> changeRoute(Route route) async {
    final JournalStudioState? current = state;
    if (current == null) return;
    final TripData trip = await tripForRoute(route);
    final List<JournalElement> elements = generateJournalLayoutElements(
      trip,
      current.templateId,
      styleVariant: current.styleVariant,
      copy: _copy,
    );
    _commit(
      current.editor.copyWith(
        trip: trip,
        elements: elements,
        strokes: const <JournalBrushStroke>[],
      ),
    );
    // 路线已变，继续保存到旧页面会把原页替换成另一条路线。
    state = state?.copyWith(clearEditingPageId: true);
  }

  void restorePage(SavedJournalPage page, {int? seed}) {
    _resetHistory();
    state = JournalStudioState(
      editor: page.editor,
      editingPageId: page.id,
      isDirty: false,
      seed: seed,
      recentTemplates: <JournalTemplateId>[page.templateId],
    );
  }

  void restoreDraft(JournalDraft draft, {int? seed}) {
    _resetHistory();
    state = JournalStudioState(
      editor: draft.editor,
      editingPageId: draft.editingPageId,
      isDirty: draft.isDirty,
      seed: seed,
      recentTemplates: <JournalTemplateId>[draft.editor.templateId],
    );
  }

  void adoptExternalSnapshot(JournalEditorSnapshot editor) {
    _resetHistory();
    state = JournalStudioState(
      editor: editor,
      recentTemplates: <JournalTemplateId>[editor.templateId],
    );
  }

  void _resetHistory() {
    _past.clear();
    _future.clear();
    _operation = 0;
    _editRevision++;
    _draftPersistedRevision = -1;
  }

  void _emit(JournalEditorSnapshot editor, {bool dirty = true}) {
    final JournalStudioState? current = state;
    if (current == null) return;
    if (!identical(editor, current.editor) && editor != current.editor) {
      _editRevision++;
    }
    state = current.copyWith(
      editor: editor,
      isDirty: dirty || current.isDirty,
      clearError: true,
      canUndo: _past.isNotEmpty,
      canRedo: _future.isNotEmpty,
    );
    if (dirty) _scheduleDraft();
  }

  void _commit(JournalEditorSnapshot next, {bool clearSelection = true}) {
    final JournalStudioState? current = state;
    if (current == null) return;
    if (next != current.editor) _editRevision++;
    _past.add(current.editor);
    if (_past.length > 30) _past.removeAt(0);
    _future.clear();
    state = current.copyWith(
      editor: next,
      isDirty: true,
      selectedId: clearSelection ? null : current.selectedId,
      clearSelectedId: clearSelection,
      canUndo: true,
      canRedo: false,
      clearError: true,
    );
    _scheduleDraft();
  }

  void selectElement(String? id) {
    final JournalStudioState? current = state;
    if (current == null || current.selectedId == id) return;
    state = current.copyWith(selectedId: id, clearSelectedId: id == null);
  }

  void setTool(JournalTool tool) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(
      activeTool: current.activeTool == tool ? JournalTool.none : tool,
    );
  }

  void setActiveTool(JournalTool tool) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(activeTool: tool, clearRewardTarget: true);
  }

  void setBrushColor(String color) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(brushColor: color);
  }

  void setBrushWidth(double width) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(brushWidth: width);
  }

  void setBrushMode(JournalBrushMode mode) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(brushMode: mode);
  }

  void openReward(JournalRewardTarget target) {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(
      activeTool: target.paper != null
          ? JournalTool.style
          : JournalTool.sticker,
      rewardTarget: target,
    );
  }

  void clearRewardTarget() {
    final JournalStudioState? current = state;
    if (current == null || current.rewardTarget == null) return;
    state = current.copyWith(clearRewardTarget: true);
  }

  void undo() {
    final JournalStudioState? current = state;
    if (current == null || _past.isEmpty) return;
    final JournalEditorSnapshot previous = _past.removeLast();
    _future.add(current.editor);
    _editRevision++;
    state = current.copyWith(
      editor: previous,
      isDirty: true,
      clearSelectedId: true,
      canUndo: _past.isNotEmpty,
      canRedo: true,
    );
    _scheduleDraft();
  }

  void redo() {
    final JournalStudioState? current = state;
    if (current == null || _future.isEmpty) return;
    final JournalEditorSnapshot next = _future.removeLast();
    _past.add(current.editor);
    _editRevision++;
    state = current.copyWith(
      editor: next,
      isDirty: true,
      clearSelectedId: true,
      canUndo: true,
      canRedo: _future.isNotEmpty,
    );
    _scheduleDraft();
  }

  void selectTemplate(JournalTemplateId rawId) {
    final JournalStudioState? current = state;
    if (current == null) return;
    final JournalTemplateId id = normalizeJournalTemplateId(rawId);
    final bool same = current.templateId == id;
    final int variant = same ? (current.styleVariant + 1) % 3 : 0;
    final JournalEditorSnapshot next = _generate(current.trip, id, variant);
    _commit(next);
    _rememberTemplate(id);
    unawaited(
      ref.read(journalStoreProvider).recordTemplateUsed(id, remix: false),
    );
  }

  void cycleVariant() {
    final JournalStudioState? current = state;
    if (current == null) return;
    final JournalTemplateId id = normalizeJournalTemplateId(current.templateId);
    final int variant = (current.styleVariant + 1) % 3;
    _commit(_generate(current.trip, id, variant));
    // 与参考实现一致：同版换风不写入最近模板历史，避免挤掉真正的换版记录。
    unawaited(
      ref.read(journalStoreProvider).recordTemplateUsed(id, remix: false),
    );
  }

  void randomRemix() {
    final JournalStudioState? current = state;
    if (current == null) return;
    final JournalHighContrastPick pick = pickHighContrastJournalTemplate(
      current.templateId,
      recentHistory: current.recentTemplates,
      rng: _rng(),
    );
    final JournalEditorSnapshot next = _generate(
      current.trip,
      pick.template.id,
      pick.styleVariant,
      randomize: true,
    );
    _commit(next);
    _rememberTemplate(pick.template.id);
    unawaited(
      ref
          .read(journalStoreProvider)
          .recordTemplateUsed(pick.template.id, remix: true),
    );
  }

  void selectDiverseMix(String mixId) {
    final JournalStudioState? current = state;
    if (current == null) return;
    final JournalDiverseMixResult next = generateJournalDiverseMixElements(
      current.trip,
      mixId,
      rng: _rng(),
      copy: _copy,
    );
    _commit(
      current.editor.copyWith(
        templateId: next.templateId,
        styleVariant: 0,
        paperStyle: next.paperStyle,
        fontStyle: next.fontStyle,
        elements: next.elements,
        strokes: const <JournalBrushStroke>[],
      ),
    );
    _rememberTemplate(next.templateId);
    unawaited(
      ref
          .read(journalStoreProvider)
          .recordTemplateUsed(next.templateId, remix: true),
    );
  }

  void _rememberTemplate(JournalTemplateId id) {
    final JournalStudioState? current = state;
    if (current == null) return;
    final List<JournalTemplateId> recent = <JournalTemplateId>[
      ...current.recentTemplates,
      id,
    ];
    if (recent.length > 6) recent.removeAt(0);
    state = current.copyWith(recentTemplates: recent);
  }

  void selectPaper(JournalPaperStyle paper) {
    final JournalStudioState? current = state;
    if (current == null || current.paperStyle == paper) return;
    _commit(current.editor.copyWith(paperStyle: paper));
  }

  void selectFont(JournalFontStyle font) {
    final JournalStudioState? current = state;
    if (current == null || current.fontStyle == font) return;
    _commit(current.editor.copyWith(fontStyle: font));
  }

  void replaceElement(JournalElement element, {bool countFrame = false}) {
    final JournalStudioState? current = state;
    if (current == null) return;
    final List<JournalElement> elements = current.elements
        .map((JournalElement e) => e.id == element.id ? element : e)
        .toList(growable: false);
    _commit(current.editor.copyWith(elements: elements), clearSelection: false);
    if (countFrame) {
      unawaited(
        ref
            .read(journalStoreProvider)
            .recordCreativeEvent(JournalCreativeEvent.frame),
      );
    }
  }

  void updateSelectedText(JournalElement Function(JournalElement) transform) {
    final JournalStudioState? current = state;
    if (current == null || current.selectedId == null) return;
    final int index = current.elements.indexWhere(
      (JournalElement e) => e.id == current.selectedId,
    );
    if (index < 0) return;
    final List<JournalElement> elements = <JournalElement>[...current.elements];
    elements[index] = transform(elements[index]);
    _emit(current.editor.copyWith(elements: elements));
  }

  void commitTextEdit() {
    final JournalStudioState? current = state;
    if (current == null) return;
    // 文本输入期间用 _emit 实时更新；编辑结束时把起始状态补入历史由
    // beginTextEdit 记录。这里仅确保草稿立即落盘。
    _scheduleDraft(immediate: true);
  }

  void beginTextEdit() {
    final JournalStudioState? current = state;
    if (current == null) return;
    _past.add(current.editor);
    if (_past.length > 30) _past.removeAt(0);
    _future.clear();
    state = current.copyWith(canUndo: true, canRedo: false);
  }

  void moveElement(String id, double x, double y) {
    final JournalStudioState? current = state;
    if (current == null) return;
    final List<JournalElement> elements = current.elements
        .map((JournalElement e) {
          if (e.id != id) return e;
          return e.copyWithPosition(x: x, y: y);
        })
        .toList(growable: false);
    _emit(current.editor.copyWith(elements: elements));
  }

  void moveSelected(double x, double y) {
    if (state?.selectedId == null) return;
    moveElement(state!.selectedId!, x, y);
  }

  void beginGesture() {
    final JournalStudioState? current = state;
    if (current == null) return;
    _past.add(current.editor);
    if (_past.length > 30) _past.removeAt(0);
    _future.clear();
  }

  void endGesture() {
    final JournalStudioState? current = state;
    if (current == null) return;
    state = current.copyWith(
      isDirty: true,
      canUndo: _past.isNotEmpty,
      canRedo: _future.isNotEmpty,
    );
    _scheduleDraft(immediate: true);
  }

  void nudgeLayer({required bool up}) {
    final JournalStudioState? current = state;
    if (current == null || current.selectedId == null) return;
    final List<JournalElement> elements = current.elements
        .map((JournalElement e) {
          if (e.id != current.selectedId) return e;
          return e.copyWithZIndex(
            up ? math.min(35, e.zIndex + 2) : math.max(1, e.zIndex - 2),
          );
        })
        .toList(growable: false);
    _commit(current.editor.copyWith(elements: elements), clearSelection: false);
  }

  void rotateSelected(double delta) {
    final JournalStudioState? current = state;
    if (current == null || current.selectedId == null) return;
    final List<JournalElement> elements = current.elements
        .map((JournalElement e) {
          if (e.id != current.selectedId) return e;
          return e.copyWithRotation(e.rotation + delta);
        })
        .toList(growable: false);
    _commit(current.editor.copyWith(elements: elements), clearSelection: false);
  }

  void deleteSelected() {
    final JournalStudioState? current = state;
    if (current == null || current.selectedId == null) return;
    final List<JournalElement> elements = current.elements
        .where((JournalElement e) => e.id != current.selectedId)
        .toList(growable: false);
    _commit(current.editor.copyWith(elements: elements));
  }

  String addElement(JournalElement element, {bool sticker = true}) {
    final JournalStudioState? current = state;
    if (current == null) return element.id;
    final int maxZ = current.elements.fold<int>(
      15,
      (int max, JournalElement e) => math.max(max, e.zIndex),
    );
    final JournalElement placed = element.copyWithZIndex(maxZ + 1);
    _commit(
      current.editor.copyWith(
        elements: <JournalElement>[...current.elements, placed],
      ),
      clearSelection: false,
    );
    selectElement(placed.id);
    if (sticker) {
      unawaited(
        ref
            .read(journalStoreProvider)
            .recordCreativeEvent(JournalCreativeEvent.sticker),
      );
    }
    return placed.id;
  }

  void addStroke(JournalBrushStroke stroke) {
    final JournalStudioState? current = state;
    if (current == null) return;
    _commit(
      current.editor.copyWith(
        strokes: <JournalBrushStroke>[...current.strokes, stroke],
      ),
      clearSelection: false,
    );
    unawaited(
      ref
          .read(journalStoreProvider)
          .recordCreativeEvent(JournalCreativeEvent.stroke),
    );
  }

  void undoLastStroke() {
    final JournalStudioState? current = state;
    if (current == null || current.strokes.isEmpty) return;
    _commit(
      current.editor.copyWith(
        strokes: current.strokes.sublist(0, current.strokes.length - 1),
      ),
    );
  }

  void clearStrokes() {
    final JournalStudioState? current = state;
    if (current == null || current.strokes.isEmpty) return;
    _commit(current.editor.copyWith(strokes: const <JournalBrushStroke>[]));
  }

  Future<SavedJournalPage?> save() async {
    final JournalStudioState? current = state;
    if (current == null || current.isSaving) return null;
    final JournalEditorSnapshot savingEditor = current.editor;
    final int revisionAtStart = _editRevision;
    state = current.copyWith(isSaving: true, clearError: true);
    try {
      final SavedJournalPage saved = await ref
          .read(journalStoreProvider)
          .savePage(savingEditor, pageId: current.editingPageId);
      final RoamJournalSnapshot? roam = savingEditor.trip.roam;
      if (roam != null) {
        await _linkRoamJournalPage(roam, saved.id);
      }
      // 等待已经开始的草稿写入结束，避免 clearDraft 后旧请求又写回。
      await _draftWrite;
      JournalStudioState? latest = state;
      if (latest == null) return saved;
      _draftTimer?.cancel();
      if (_editRevision == revisionAtStart) {
        await ref.read(journalStoreProvider).clearDraft();
      }
      // clearDraft 本身也是异步的；await 后重新读取版本，覆盖其间的新编辑。
      final bool changedDuringSave = _editRevision != revisionAtStart;
      if (!changedDuringSave) {
        _draftPersistedRevision = revisionAtStart;
      }
      latest = state;
      if (latest == null) return saved;
      state = latest.copyWith(
        editingPageId: saved.id,
        isDirty: changedDuringSave,
        isSaving: false,
        lastSaved: saved.updatedAtDateTime,
        canUndo: _past.isNotEmpty,
        canRedo: _future.isNotEmpty,
      );
      if (changedDuringSave) _scheduleDraft(immediate: true);
      return saved;
    } on Object {
      final JournalStudioState? latest = state;
      if (latest != null) {
        state = latest.copyWith(
          isSaving: false,
          error: 'save-failed', // i18n-ignore: controller 错误码，UI 本地化
        );
      }
      return null;
    }
  }

  Future<void> _linkRoamJournalPage(
    RoamJournalSnapshot roam,
    String pageId,
  ) async {
    try {
      final store = ref.read(focusStoreProvider);
      final List<RoamSession> sessions = await store.watchRoamSessions().first;
      RoamSession? target;
      for (final RoamSession session in sessions) {
        final bool matches = roam.sessionId != null
            ? session.id == roam.sessionId
            : session.routeId == roam.routeId;
        if (matches) {
          target = session;
          break;
        }
      }
      if (target == null || target.journalPageId == pageId) return;
      await store.saveRoamSession(target.copyWith(journalPageId: pageId));
    } on Object {
      // 回写失败不阻塞手账保存；下次保存会重试。
    }
  }

  void _scheduleDraft({bool immediate = false}) {
    _draftTimer?.cancel();
    _draftTimer = Timer(
      Duration(milliseconds: immediate ? 0 : 150),
      _flushDraft,
    );
  }

  Future<void> _flushDraft() => _drainDrafts();

  /// 将调用时已经排队/产生的最新快照依次写完；若写入期间又有编辑，
  /// 继续写最新版本。调用方等待本方法返回后可直接读取仓库。
  Future<void> _drainDrafts() async {
    while (true) {
      if (_draftTimer?.isActive == true) {
        _draftTimer!.cancel();
        _draftTimer = null;
      }
      final Future<void>? active = _draftWrite;
      if (active != null) {
        await active;
        continue;
      }
      final JournalStudioState? current = state;
      if (current == null || _draftPersistedRevision == _editRevision) return;

      final int revision = _editRevision;
      final JournalDraft draft = JournalDraft(
        editor: current.editor,
        editingPageId: current.editingPageId,
        isDirty: current.isDirty,
        updatedAt: DateTime.now().toUtc(),
      );
      final Future<void> write = _persistDraft(draft, revision);
      _draftWrite = write;
      try {
        await write;
      } finally {
        if (identical(_draftWrite, write)) _draftWrite = null;
      }
      if (revision == _editRevision) return;
    }
  }

  Future<void> _persistDraft(JournalDraft draft, int revision) async {
    try {
      await ref.read(journalStoreProvider).saveDraft(draft);
      _draftPersistedRevision = revision;
    } on Object {
      final JournalStudioState? latest = state;
      if (latest != null) {
        state = latest.copyWith(error: 'draft-save-failed'); // i18n-ignore
      }
    }
  }

  Future<void> flushDraft() => _flushDraft();

  Future<void> discardDraft() async {
    _draftTimer?.cancel();
    await ref.read(journalStoreProvider).clearDraft();
  }
}

extension on SavedJournalPage {
  DateTime get updatedAtDateTime =>
      DateTime.tryParse(updatedAt)?.toLocal() ?? DateTime.now();
}
