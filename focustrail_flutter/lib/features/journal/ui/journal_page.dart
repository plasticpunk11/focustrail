import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/view_swap.dart';
import '../../../data/providers.dart';
import '../../../domain/models/diary.dart';
import '../../../domain/models/roam_session.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/dev/dev_mock_bar.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/diary_providers.dart';
import '../controller/journal_achievements_controller.dart';
import '../controller/journal_mock_controller.dart';
import '../controller/journal_studio_state.dart';
import 'diary/diary_l10n.dart';
import 'diary/diary_notebook_view.dart';
import 'journal_feedback.dart';
import 'passport/achievement_passport_view.dart';
import 'postcards/postcard_gallery_view.dart';

/// 第 4 Tab「旅记」：日记 / 成就 / 明信片 三分区。
///
/// - 日记：山径手记（衬线刊头 + 路标尺 + 行山记录卡），月历改为底部弹窗，
///   打开内页走 `DiaryDetailOverlay`；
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

  int _section = _sectionDiary;
  int _sectionDirection = 0;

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
    final bool devToolsEnabled = ref.watch(journalDevToolsEnabledProvider);
    final bool mockActive = ref.watch(journalMockEnabledProvider);
    final int mockSessionCount = ref.watch(journalMockSessionsProvider).length;
    final Widget tabs = _SectionTabs(
      section: _section,
      diaryCount: book.entries.length,
      postcardCount: book.postcards.length,
      claimableCount: claimableCount,
      onChanged: _selectSection,
      tokens: tokens,
      l10n: l10n,
    );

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
              if (devToolsEnabled) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: DevMockBar(
                    keyPrefix: 'journal-dev-mock',
                    active: mockActive,
                    count: mockSessionCount,
                    onFill: ref.read(journalMockEnabledProvider.notifier).fill,
                    onClear:
                        ref.read(journalMockEnabledProvider.notifier).clear,
                  ),
                ),
              ],
              Expanded(
                child: DirectionalViewSwap(
                  direction: _sectionDirection,
                  child: KeyedSubtree(
                    key: ValueKey<int>(_section),
                    child: _sectionBody(l10n, tokens, tabs),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionBody(AppLocalizations l10n, DesignTokens tokens, Widget tabs) {
    switch (_section) {
      case _sectionAchievements:
        return Column(
          children: <Widget>[
            tabs,
            Expanded(
              child: AchievementPassportView(
                onUseReward: _useReward,
                onGoToStudio: _goToDiary,
              ),
            ),
          ],
        );
      case _sectionPostcards:
        return Column(
          children: <Widget>[
            tabs,
            Expanded(
              child: PostcardGalleryView(
                onOpenPostcard: (DiaryPostcard postcard) =>
                    _openPostcardById(postcard.id),
              ),
            ),
          ],
        );
      default:
        return DiaryNotebookView(
          tabs: tabs,
          onOpenDiary: (DiaryEntry entry) => _openDiaryById(entry.id),
          onEmptyCta: () => context.go(AppTab.explore.path),
        );
    }
  }
}

/// 一级分区页签（日记 / 成就 / 明信片）：细下划线，选中项加粗描线。
class _SectionTabs extends StatelessWidget {
  const _SectionTabs({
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
        ),
      ),
      child: Row(
        children: <Widget>[
          Flexible(
            child: _SectionTab(
              key: const ValueKey<String>('journal-section-diary'),
              label: l10n.journalSectionDiaryCount(diaryCount),
              selected: section == 0,
              onTap: () => onChanged(0),
              tokens: tokens,
            ),
          ),
          const SizedBox(width: 18),
          Flexible(
            child: _SectionTab(
              key: const ValueKey<String>('journal-section-achievements'),
              label: l10n.journalSectionAchievements,
              selected: section == 1,
              badgeCount: claimableCount,
              onTap: () => onChanged(1),
              tokens: tokens,
            ),
          ),
          const SizedBox(width: 18),
          Flexible(
            child: _SectionTab(
              key: const ValueKey<String>('journal-section-postcards'),
              label: l10n.journalSectionPostcardsCount(postcardCount),
              selected: section == 2,
              onTap: () => onChanged(2),
              tokens: tokens,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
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
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.97,
      semanticsLabel: label,
      semanticsSelected: selected,
      excludeChildSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.bottomLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomLeft,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: AppTextStyles.sans(
                          size: 12.5,
                          weight: FontWeight.w600,
                          height: 1.3,
                          color: selected
                              ? tokens.inkPrimary
                              : tokens.inkSecondary,
                        ),
                      ),
                      if (badgeCount > 0) ...<Widget>[
                        const SizedBox(width: 4),
                        Container(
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
                              size: 10,
                              weight: FontWeight.w700,
                              height: 1.25,
                              color: tokens.bgSurface,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: selected
                        ? tokens.inkPrimary
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
