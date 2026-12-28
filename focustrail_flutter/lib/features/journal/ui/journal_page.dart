import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/view_swap.dart';
import '../../../data/providers.dart';
import '../../../domain/models/diary.dart';
import '../../../domain/models/roam_session.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/diary_providers.dart';
import '../controller/journal_achievements_controller.dart';
import '../controller/journal_studio_state.dart';
import 'diary/diary_calendar_view.dart';
import 'diary/diary_notebook_view.dart';
import 'journal_feedback.dart';
import 'passport/achievement_passport_view.dart';
import 'postcards/postcard_gallery_view.dart';

/// 第 4 Tab「旅记」：日记 / 成就 / 明信片 三分区。
///
/// - 日记：时间流 / 日历二级切换（同一行右侧图标开关），打开内页走
///   `DiaryDetailOverlay`；
/// - 成就：原样接入 `AchievementPassportView`，回调按 D6 降级；
/// - 明信片：画廊，打开详情走 `PostcardDetailOverlay`；
/// - 漫游结算写入的 `roamJournalRequestProvider` 消费后切到日记分区并打开对应日记。
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  static const int _sectionDiary = 0;
  static const int _sectionAchievements = 1;
  static const int _sectionPostcards = 2;

  static const int _modeTimeline = 0;
  static const int _modeCalendar = 1;

  int _section = _sectionDiary;
  int _sectionDirection = 0;
  int _mode = _modeTimeline;
  int _modeDirection = 0;

  @override
  void initState() {
    super.initState();
    // 结算页可能在旅记页首次构建前就写入请求（惰性分支尚未监听），
    // 因此首帧后补查一次待消费请求。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _consumePendingRoamRequest();
    });
  }

  void _selectSection(int value) {
    if (value == _section) return;
    setState(() {
      _sectionDirection = value - _section;
      _section = value;
    });
  }

  void _selectMode(int value) {
    if (value == _mode) return;
    setState(() {
      _modeDirection = value - _mode;
      _mode = value;
    });
  }

  void _openDiaryById(String diaryId) {
    ref
        .read(overlayControllerProvider.notifier)
        .open(DiaryDetailOverlay(diaryId: diaryId));
  }

  void _openPostcardById(String postcardId) {
    ref
        .read(overlayControllerProvider.notifier)
        .open(PostcardDetailOverlay(postcardId: postcardId));
  }

  void _consumePendingRoamRequest() {
    final RoamSession? pending = ref.read(roamJournalRequestProvider);
    if (pending == null) return;
    _openRoamDiary(pending);
  }

  void _openRoamDiary(RoamSession session) {
    ref.read(roamJournalRequestProvider.notifier).state = null;
    if (_section != _sectionDiary) {
      setState(() {
        _sectionDirection = _sectionDiary - _section;
        _section = _sectionDiary;
      });
    }
    _openDiaryById('diary-${session.id}');
  }

  void _useReward(JournalRewardTarget target) {
    // 手账创作台已下线：奖励回调按 D6 降级为轻提示，不改成就页文案。
    showJournalFeedback(
      context,
      message: AppLocalizations.of(context).journalStudioUnavailable,
    );
  }

  void _goToDiary() => _selectSection(_sectionDiary);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    ref.listen<RoamSession?>(roamJournalRequestProvider, (
      RoamSession? previous,
      RoamSession? next,
    ) {
      if (next != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _consumePendingRoamRequest();
        });
      }
    });

    final DiaryBook book = ref.watch(diaryBookProvider);
    final int claimableCount = ref.watch(journalClaimableCountProvider);

    return DefaultTextStyle.merge(
      style: TextStyle(
        fontFamily: AppFonts.sans,
        fontFamilyFallback: AppFonts.sansCjkFallback,
      ),
      child: ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              _JournalHeader(title: l10n.tabJournal, tokens: tokens),
              _SectionRow(
                section: _section,
                diaryCount: book.entries.length,
                postcardCount: book.postcards.length,
                claimableCount: claimableCount,
                mode: _mode,
                onSection: _selectSection,
                onMode: _selectMode,
                tokens: tokens,
                l10n: l10n,
              ),
              Expanded(
                child: DirectionalViewSwap(
                  direction: _sectionDirection,
                  child: KeyedSubtree(
                    key: ValueKey<int>(_section),
                    child: _sectionBody(l10n),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionBody(AppLocalizations l10n) {
    switch (_section) {
      case _sectionAchievements:
        return AchievementPassportView(
          onUseReward: _useReward,
          onGoToStudio: _goToDiary,
        );
      case _sectionPostcards:
        return PostcardGalleryView(
          onOpenPostcard: (DiaryPostcard postcard) =>
              _openPostcardById(postcard.id),
        );
      default:
        return DirectionalViewSwap(
          direction: _modeDirection,
          child: KeyedSubtree(
            key: ValueKey<int>(_mode),
            child: _mode == _modeCalendar
                ? DiaryCalendarView(
                    onOpenDiary: (DiaryEntry entry) => _openDiaryById(entry.id),
                    onShowAll: () => _selectMode(_modeTimeline),
                  )
                : DiaryNotebookView(
                    onOpenDiary: (DiaryEntry entry) => _openDiaryById(entry.id),
                    onEmptyCta: () => context.go(AppTab.explore.path),
                  ),
          ),
        );
    }
  }
}

/// 单行大标题「旅记」（对齐足迹等 Tab 的页头规格）。
class _JournalHeader extends StatelessWidget {
  const _JournalHeader({required this.title, required this.tokens});

  final String title;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 34,
                  weight: FontWeight.w600,
                  height: 1.2,
                  letterSpacing: -1.19,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 一级分段（日记 / 成就 / 明信片）+ 二级模式开关（时间流 / 日历）。
///
/// 宽屏（390 等）同排；窄屏（≤340 或大字号）把模式开关换到下一行右侧，
/// 避免三段标签被挤到不可读。
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.section,
    required this.diaryCount,
    required this.postcardCount,
    required this.claimableCount,
    required this.mode,
    required this.onSection,
    required this.onMode,
    required this.tokens,
    required this.l10n,
  });

  final int section;
  final int diaryCount;
  final int postcardCount;
  final int claimableCount;
  final int mode;
  final ValueChanged<int> onSection;
  final ValueChanged<int> onMode;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool showMode = section == 0;
    final Widget switcher = _SectionSwitch(
      section: section,
      diaryCount: diaryCount,
      postcardCount: postcardCount,
      claimableCount: claimableCount,
      onChanged: onSection,
      tokens: tokens,
      l10n: l10n,
    );
    final Widget? modeSwitch = showMode
        ? _ModeSwitch(mode: mode, onChanged: onMode, tokens: tokens, l10n: l10n)
        : null;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stacked = constraints.maxWidth < 356 || scale > 1.2;
        if (stacked) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Align(alignment: Alignment.centerLeft, child: switcher),
                if (modeSwitch != null)
                  Align(alignment: Alignment.centerRight, child: modeSwitch),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 8, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: switcher),
              ),
              if (modeSwitch != null) ...<Widget>[
                const SizedBox(width: 4),
                modeSwitch,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SectionSwitch extends StatelessWidget {
  const _SectionSwitch({
    required this.section,
    required this.diaryCount,
    required this.postcardCount,
    required this.claimableCount,
    required this.onChanged,
    required this.tokens,
    required this.l10n,
  });

  final int section;
  final int diaryCount;
  final int postcardCount;
  final int claimableCount;
  final ValueChanged<int> onChanged;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: _SectionPill(
            key: const ValueKey<String>('journal-section-diary'),
            label: l10n.journalSectionDiaryCount(diaryCount),
            selected: section == 0,
            onTap: () => onChanged(0),
            tokens: tokens,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: _SectionPill(
            key: const ValueKey<String>('journal-section-achievements'),
            label: l10n.journalSectionAchievements,
            selected: section == 1,
            badgeCount: claimableCount,
            onTap: () => onChanged(1),
            tokens: tokens,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: _SectionPill(
            key: const ValueKey<String>('journal-section-postcards'),
            label: l10n.journalSectionPostcardsCount(postcardCount),
            selected: section == 2,
            onTap: () => onChanged(2),
            tokens: tokens,
          ),
        ),
      ],
    );
  }
}

class _SectionPill extends StatelessWidget {
  const _SectionPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final DesignTokens tokens;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.97,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.segment,
          curve: Curves.linear,
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.hairline : const Color(0x00000000),
              width: 1,
            ),
            boxShadow: selected
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0D111112),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    height: 1.3,
                    color: selected ? tokens.inkPrimary : tokens.inkSecondary,
                  ),
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -6,
                  top: -8,
                  child: Container(
                    key: const ValueKey<String>(
                      'journal-section-claimable-badge',
                    ),
                    constraints: const BoxConstraints(minWidth: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.danger,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppTextStyles.sans(
                        size: 11.5,
                        weight: FontWeight.w700,
                        height: 1.25,
                        color: tokens.bgSurface,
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

/// 日记二级图标切换：时间流 / 日历（44×44）。
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.mode,
    required this.onChanged,
    required this.tokens,
    required this.l10n,
  });

  final int mode;
  final ValueChanged<int> onChanged;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _ModeButton(
          key: const ValueKey<String>('journal-mode-timeline'),
          icon: const KubaiLineIcon(KubaiLineIcons.list),
          label: l10n.journalDiaryModeTimeline,
          selected: mode == 0,
          onTap: () => onChanged(0),
          tokens: tokens,
        ),
        const SizedBox(width: 2),
        _ModeButton(
          key: const ValueKey<String>('journal-mode-calendar'),
          icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.calendar),
          label: l10n.journalDiaryModeCalendar,
          selected: mode == 1,
          onTap: () => onChanged(1),
          tokens: tokens,
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.segment,
          curve: Curves.linear,
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.bgSurface : const Color(0x00000000),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.hairline : const Color(0x00000000),
              width: 1,
            ),
          ),
          child: AppIcon(
            icon,
            size: 18,
            color: selected ? tokens.inkPrimary : tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
