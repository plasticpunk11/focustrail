import '../../../domain/models/journal_models.dart';

/// 创作台打开方式：新建、继续草稿或编辑已保存页。
enum JournalStudioMode { create, editPage, restoreDraft }

class JournalStudioState {
  const JournalStudioState({
    required this.editor,
    this.editingPageId,
    this.isDirty = false,
    this.selectedId,
    this.activeTool = JournalTool.none,
    this.canUndo = false,
    this.canRedo = false,
    this.isSaving = false,
    this.lastSaved,
    this.error,
    this.recentTemplates = const <JournalTemplateId>[],
    this.seed,
    this.brushColor = '#1F2924',
    this.brushWidth = 6,
    this.brushMode = JournalBrushMode.pen,
    this.rewardTarget,
  });

  final JournalEditorSnapshot editor;
  final String? editingPageId;
  final bool isDirty;
  final String? selectedId;
  final JournalTool activeTool;
  final bool canUndo;
  final bool canRedo;
  final bool isSaving;
  final DateTime? lastSaved;
  final String? error;
  final List<JournalTemplateId> recentTemplates;

  /// 仅用于测试/可重复 Remix；为空时使用随机源。
  final int? seed;

  /// 画笔当前设置（不进入画布快照，不参与撤销）。
  final String brushColor;
  final double brushWidth;
  final JournalBrushMode brushMode;

  /// 从护照「去使用」跳入时要打开的抽屉与奖励。
  final JournalRewardTarget? rewardTarget;

  TripData get trip => editor.trip;
  JournalTemplateId get templateId => editor.templateId;
  int get styleVariant => editor.styleVariant;
  JournalPaperStyle get paperStyle => editor.paperStyle;
  JournalFontStyle get fontStyle => editor.fontStyle;
  List<JournalElement> get elements => editor.elements;
  List<JournalBrushStroke> get strokes => editor.strokes;

  JournalStudioState copyWith({
    JournalEditorSnapshot? editor,
    String? editingPageId,
    bool clearEditingPageId = false,
    bool? isDirty,
    String? selectedId,
    bool clearSelectedId = false,
    JournalTool? activeTool,
    bool? canUndo,
    bool? canRedo,
    bool? isSaving,
    DateTime? lastSaved,
    String? error,
    bool clearError = false,
    List<JournalTemplateId>? recentTemplates,
    int? seed,
    String? brushColor,
    double? brushWidth,
    JournalBrushMode? brushMode,
    JournalRewardTarget? rewardTarget,
    bool clearRewardTarget = false,
  }) => JournalStudioState(
    editor: editor ?? this.editor,
    editingPageId: clearEditingPageId
        ? null
        : (editingPageId ?? this.editingPageId),
    isDirty: isDirty ?? this.isDirty,
    selectedId: clearSelectedId ? null : (selectedId ?? this.selectedId),
    activeTool: activeTool ?? this.activeTool,
    canUndo: canUndo ?? this.canUndo,
    canRedo: canRedo ?? this.canRedo,
    isSaving: isSaving ?? this.isSaving,
    lastSaved: lastSaved ?? this.lastSaved,
    error: clearError ? null : (error ?? this.error),
    recentTemplates: recentTemplates ?? this.recentTemplates,
    seed: seed ?? this.seed,
    brushColor: brushColor ?? this.brushColor,
    brushWidth: brushWidth ?? this.brushWidth,
    brushMode: brushMode ?? this.brushMode,
    rewardTarget: clearRewardTarget
        ? null
        : (rewardTarget ?? this.rewardTarget),
  );
}

class JournalRewardTarget {
  const JournalRewardTarget.paper(this.paper) : doodle = null;
  const JournalRewardTarget.doodle(this.doodle) : paper = null;

  final JournalPaperStyle? paper;
  final JournalDoodleKind? doodle;
}

enum JournalTool { none, trip, template, sticker, frame, brush, style }
