import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/aspiration.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/future_letter.dart';
import '../../../domain/models/world_now.dart';
import '../../../domain/services/aspiration_engine.dart';
import '../../../domain/services/future_letter_engine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import 'widgets/aspiration_copy.dart';

/// 心愿覆盖层：列表 / 添加 / 编辑 / 删除 / 标记做到 + 未来信回显。
class AspirationsView extends ConsumerStatefulWidget {
  const AspirationsView({super.key});

  @override
  ConsumerState<AspirationsView> createState() => _AspirationsViewState();
}

class _AspirationsViewState extends ConsumerState<AspirationsView> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Aspiration> aspirations =
        ref.watch(aspirationsProvider).valueOrNull ?? const <Aspiration>[];
    final List<FutureLetter> letters =
        ref.watch(futureLettersProvider).valueOrNull ?? const <FutureLetter>[];
    final double totalKm = (ref.watch(totalWalkedMetersProvider)) / 1000;
    final double totalFocusMinutes = ref.watch(totalFocusSecondsProvider) / 60;
    final DateTime now = DateTime.now();
    final List<FutureLetter> unowned = letters
        .where((FutureLetter l) => l.aspirationId == null)
        .toList(growable: false);

    return FullscreenPage(
      title: l10n.aspirationsTitle,
      subtitle: l10n.aspirationsSubtitle,
      onClose: _close,
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: AppButton(
          key: const Key('aspirations-add'),
          label: l10n.aspirationsAdd,
          icon: const Icon(LucideIcons.plus, size: 16),
          expand: true,
          onPressed: _busy ? null : () => _openEditor(),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: <Widget>[
          if (aspirations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.aspirationsEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 12.5,
                  height: 1.5,
                  color: tokens.inkMuted,
                ),
              ),
            ),
          for (final Aspiration aspiration in aspirations) ...<Widget>[
            _AspirationCard(
              aspiration: aspiration,
              letter: _letterFor(letters, aspiration.id),
              totalKm: totalKm,
              totalFocusMinutes: totalFocusMinutes,
              now: now,
              busy: _busy,
              onEdit: () => _openEditor(existing: aspiration),
              onAchieve: () => _markAchieved(aspiration),
              onDelete: () => _deleteAspiration(aspiration),
              onOpenLetter: (FutureLetter letter) => _openLetter(letter),
              onDeleteLetter: (FutureLetter letter) => _deleteLetter(letter),
            ),
            const SizedBox(height: 10),
          ],
          if (unowned.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.futureLettersTitle,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
            const SizedBox(height: 8),
            for (final FutureLetter letter in unowned) ...<Widget>[
              _FutureLetterCard(
                letter: letter,
                now: now,
                onOpen: () => _openLetter(letter),
                onDelete: () => _deleteLetter(letter),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  FutureLetter? _letterFor(List<FutureLetter> letters, String aspirationId) {
    for (final FutureLetter letter in letters) {
      if (letter.aspirationId == aspirationId) return letter;
    }
    return null;
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<AspirationsOverlay>();
  }

  Future<void> _openEditor({Aspiration? existing}) async {
    final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
    final List<WorldPlace> places =
        catalog?.worldNow.worldPlaces ?? const <WorldPlace>[];
    final _AspirationDraft? draft = await showAppSheet<_AspirationDraft>(
      context,
      builder: (BuildContext sheetContext) =>
          _AspirationEditorSheet(existing: existing, places: places),
    );
    if (draft == null || !mounted) return;
    await _saveDraft(draft, existing: existing);
  }

  Future<void> _saveDraft(
    _AspirationDraft draft, {
    Aspiration? existing,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final DateTime now = DateTime.now();
      final String nowIso = now.toUtc().toIso8601String();
      final double totalKm = ref.read(totalWalkedMetersProvider) / 1000;
      final double totalFocusMinutes = ref.read(totalFocusSecondsProvider) / 60;
      final Aspiration aspiration = existing == null
          ? Aspiration(
              id: 'asp-${now.microsecondsSinceEpoch}',
              kind: draft.kind,
              title: draft.title,
              placeId: draft.placeId,
              countryCode: draft.countryCode,
              lat: draft.lat,
              lng: draft.lng,
              utcOffsetMinutes: draft.utcOffsetMinutes,
              note: draft.note,
              targetDate: draft.targetDate,
              targetKm: draft.targetKm,
              targetFocusMinutes: draft.targetFocusMinutes,
              baselineKm: totalKm,
              baselineFocusMinutes: totalFocusMinutes,
              createdAt: nowIso,
              updatedAt: nowIso,
            )
          : existing.copyWith(
              kind: draft.kind,
              title: draft.title,
              placeId: draft.placeId,
              countryCode: draft.countryCode,
              lat: draft.lat,
              lng: draft.lng,
              utcOffsetMinutes: draft.utcOffsetMinutes,
              note: draft.note,
              targetDate: draft.targetDate,
              targetKm: draft.targetKm,
              targetFocusMinutes: draft.targetFocusMinutes,
              updatedAt: nowIso,
              clearPlaceId: draft.placeId == null,
              clearCountryCode: draft.countryCode == null,
              clearLat: draft.lat == null,
              clearLng: draft.lng == null,
              clearUtcOffsetMinutes: draft.utcOffsetMinutes == null,
              clearNote: draft.note == null,
              clearTargetDate: draft.targetDate == null,
              clearTargetKm: draft.targetKm == null,
              clearTargetFocusMinutes: draft.targetFocusMinutes == null,
            );
      await ref.read(aspirationStoreProvider).upsert(aspiration);
      final String letterBody = draft.letterBody?.trim() ?? '';
      if (letterBody.isNotEmpty) {
        final FutureLetter letter = FutureLetter(
          id: 'letter-${now.microsecondsSinceEpoch}',
          aspirationId: aspiration.id,
          body: letterBody,
          createdAt: nowIso,
        );
        await ref.read(futureLetterStoreProvider).upsert(letter);
      }
      if (!mounted) return;
      showAppToast(
        context,
        message: letterBody.isNotEmpty
            ? l10n.aspirationFutureLetterSaved
            : l10n.aspirationSaved,
      );
    } on Object {
      if (mounted) {
        showAppToast(
          context,
          message: l10n.commonSaveFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markAchieved(Aspiration aspiration) async {
    if (_busy) return;
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final String nowIso = DateTime.now().toUtc().toIso8601String();
      await ref
          .read(aspirationStoreProvider)
          .upsert(
            aspiration.copyWith(
              status: AspirationStatus.achieved,
              achievedAt: nowIso,
              updatedAt: nowIso,
            ),
          );
      if (!mounted) return;
      showAppToast(
        context,
        message: aspiration.isPlace
            ? l10n.aspirationArrivedToast
            : l10n.aspirationAchievedToast,
      );
    } on Object {
      if (mounted) {
        showAppToast(
          context,
          message: l10n.commonSaveFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAspiration(Aspiration aspiration) async {
    if (_busy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.aspirationDeleteTitle,
      message: l10n.aspirationDeleteMessage,
      confirmLabel: l10n.aspirationDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      final List<FutureLetter> letters =
          ref.read(futureLettersProvider).valueOrNull ?? const <FutureLetter>[];
      for (final FutureLetter letter in letters) {
        if (letter.aspirationId == aspiration.id) {
          await ref.read(futureLetterStoreProvider).delete(letter.id);
        }
      }
      await ref.read(aspirationStoreProvider).delete(aspiration.id);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openLetter(FutureLetter letter) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool deliverable = const FutureLetterEngine().isDeliverable(
      letter,
      aspirationAchieved: true,
      now: DateTime.now(),
    );
    if (!deliverable && !letter.isOpened) {
      showAppToast(context, message: l10n.futureLetterLocked);
      return;
    }
    if (!letter.isOpened) {
      await ref
          .read(futureLetterStoreProvider)
          .upsert(
            letter.copyWith(openedAt: DateTime.now().toUtc().toIso8601String()),
          );
    }
    if (!mounted) return;
    await showAppSheet<void>(
      context,
      builder: (BuildContext sheetContext) => _LetterReaderSheet(
        body: letter.body,
        title: l10n.futureLetterOpenedToast,
      ),
    );
  }

  Future<void> _deleteLetter(FutureLetter letter) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.futureLetterDeleteTitle,
      message: l10n.futureLetterDeleteMessage,
      confirmLabel: l10n.futureLetterDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(futureLetterStoreProvider).delete(letter.id);
  }
}

class _AspirationCard extends StatelessWidget {
  const _AspirationCard({
    required this.aspiration,
    required this.letter,
    required this.totalKm,
    required this.totalFocusMinutes,
    required this.now,
    required this.busy,
    required this.onEdit,
    required this.onAchieve,
    required this.onDelete,
    required this.onOpenLetter,
    required this.onDeleteLetter,
  });

  final Aspiration aspiration;
  final FutureLetter? letter;
  final double totalKm;
  final double totalFocusMinutes;
  final DateTime now;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onAchieve;
  final VoidCallback onDelete;
  final ValueChanged<FutureLetter> onOpenLetter;
  final ValueChanged<FutureLetter> onDeleteLetter;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String line = aspiration.isAchieved
        ? aspirationAchievedLine(l10n, aspiration, locale: l10n.localeName)
        : aspirationProgressLine(
            l10n,
            aspiration,
            totalKm: totalKm,
            totalFocusMinutes: totalFocusMinutes,
            now: now,
          );
    final FutureLetter? attached = letter;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                aspiration.isPlace ? LucideIcons.mapPin : LucideIcons.sparkles,
                size: 16,
                color: tokens.inkPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      aspiration.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      aspiration.isPlace
                          ? l10n.aspirationKindPlace
                          : l10n.aspirationKindEvent,
                      style: AppTextStyles.sans(
                        size: 10.5,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!aspiration.isAchieved)
                AppButton(
                  key: ValueKey<String>('aspiration-achieve-${aspiration.id}'),
                  label: aspiration.isPlace
                      ? l10n.aspirationMarkArrived
                      : l10n.aspirationMarkAchieved,
                  variant: AppButtonVariant.outline,
                  height: 36,
                  onPressed: busy ? null : onAchieve,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            line,
            style: AppTextStyles.sans(
              size: 12,
              height: 1.4,
              color: aspiration.isAchieved
                  ? tokens.inkPrimary
                  : tokens.inkSecondary,
            ),
          ),
          if (aspiration.note != null &&
              aspiration.note!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              aspiration.note!,
              style: AppTextStyles.sans(
                size: 11.5,
                height: 1.4,
                color: tokens.inkMuted,
              ),
            ),
          ],
          if (attached != null) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tokens.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    aspiration.isAchieved
                        ? l10n.aspirationFutureLetterEcho
                        : l10n.aspirationFutureLetterSealed,
                    style: AppTextStyles.sans(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  if (aspiration.isAchieved) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      attached.body,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.5,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      if (aspiration.isAchieved)
                        AppButton(
                          label: l10n.aspirationFutureLetterOpen,
                          variant: AppButtonVariant.ghost,
                          height: 32,
                          onPressed: () => onOpenLetter(attached),
                        ),
                      AppButton(
                        label: l10n.aspirationFutureLetterDelete,
                        variant: AppButtonVariant.ghost,
                        height: 32,
                        onPressed: () => onDeleteLetter(attached),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              AppButton(
                key: ValueKey<String>('aspiration-edit-${aspiration.id}'),
                label: l10n.aspirationEdit,
                variant: AppButtonVariant.ghost,
                height: 34,
                onPressed: busy ? null : onEdit,
              ),
              AppButton(
                key: ValueKey<String>('aspiration-delete-${aspiration.id}'),
                label: l10n.aspirationDelete,
                variant: AppButtonVariant.ghost,
                height: 34,
                onPressed: busy ? null : onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FutureLetterCard extends StatelessWidget {
  const _FutureLetterCard({
    required this.letter,
    required this.now,
    required this.onOpen,
    required this.onDelete,
  });

  final FutureLetter letter;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool deliverable = const FutureLetterEngine().isDeliverable(
      letter,
      aspirationAchieved: false,
      now: now,
    );
    final DateTime? deliverAt = AspirationEngine.parseDate(letter.deliverAt);
    final String subtitle = letter.isOpened
        ? letter.body
        : deliverable
        ? l10n.futureLetterOpen
        : deliverAt != null
        ? l10n.futureLetterLockedUntil(
            '${deliverAt.year}-${deliverAt.month.toString().padLeft(2, '0')}-${deliverAt.day.toString().padLeft(2, '0')}',
          )
        : l10n.futureLetterLocked;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            letter.isOpened ? LucideIcons.mailOpen : LucideIcons.mail,
            size: 16,
            color: tokens.inkSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  letter.routeId != null
                      ? l10n.futureLetterRouteLinked
                      : l10n.futureLettersTitle,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.4,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (deliverable && !letter.isOpened)
            AppButton(
              label: l10n.futureLetterOpen,
              variant: AppButtonVariant.outline,
              height: 34,
              onPressed: onOpen,
            ),
          AppButton(
            label: l10n.futureLetterDelete,
            variant: AppButtonVariant.ghost,
            height: 34,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _LetterReaderSheet extends StatelessWidget {
  const _LetterReaderSheet({required this.body, required this.title});

  final String body;
  final String title;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          body,
          style: AppTextStyles.sans(
            size: 14,
            height: 1.6,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: AppLocalizations.of(context).postcardClose,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _AspirationDraft {
  const _AspirationDraft({
    required this.kind,
    required this.title,
    this.placeId,
    this.countryCode,
    this.lat,
    this.lng,
    this.utcOffsetMinutes,
    this.note,
    this.targetDate,
    this.targetKm,
    this.targetFocusMinutes,
    this.letterBody,
  });

  final AspirationKind kind;
  final String title;
  final String? placeId;
  final String? countryCode;
  final double? lat;
  final double? lng;
  final int? utcOffsetMinutes;
  final String? note;
  final String? targetDate;
  final double? targetKm;
  final int? targetFocusMinutes;
  final String? letterBody;
}

class _AspirationEditorSheet extends StatefulWidget {
  const _AspirationEditorSheet({required this.existing, required this.places});

  final Aspiration? existing;
  final List<WorldPlace> places;

  @override
  State<_AspirationEditorSheet> createState() => _AspirationEditorSheetState();
}

class _AspirationEditorSheetState extends State<_AspirationEditorSheet> {
  late AspirationKind _kind;
  WorldPlace? _place;
  late final TextEditingController _customPlace;
  late final TextEditingController _eventTitle;
  late final TextEditingController _targetDate;
  late final TextEditingController _targetKm;
  late final TextEditingController _targetFocus;
  late final TextEditingController _note;
  late final TextEditingController _letter;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Aspiration? existing = widget.existing;
    _kind = existing?.kind ?? AspirationKind.place;
    _place = existing?.placeId == null ? null : _findPlace(existing!.placeId!);
    _customPlace = TextEditingController(
      text: existing != null && existing.isPlace && _place == null
          ? existing.title
          : '',
    );
    _eventTitle = TextEditingController(
      text: existing != null && existing.isEvent ? existing.title : '',
    );
    _targetDate = TextEditingController(text: existing?.targetDate ?? '');
    _targetKm = TextEditingController(
      text: existing?.targetKm == null ? '' : '${existing!.targetKm}',
    );
    _targetFocus = TextEditingController(
      text: existing?.targetFocusMinutes == null
          ? ''
          : '${existing!.targetFocusMinutes}',
    );
    _note = TextEditingController(text: existing?.note ?? '');
    _letter = TextEditingController();
  }

  WorldPlace? _findPlace(String id) {
    for (final WorldPlace place in widget.places) {
      if (place.id == id) return place;
    }
    return null;
  }

  @override
  void dispose() {
    _customPlace.dispose();
    _eventTitle.dispose();
    _targetDate.dispose();
    _targetKm.dispose();
    _targetFocus.dispose();
    _note.dispose();
    _letter.dispose();
    super.dispose();
  }

  void _submit() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = _kind == AspirationKind.place
        ? (_place?.name ?? _customPlace.text.trim())
        : _eventTitle.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.aspirationEventTitleLabel);
      return;
    }
    final String dateText = _targetDate.text.trim();
    if (dateText.isNotEmpty && AspirationEngine.parseDate(dateText) == null) {
      setState(() => _error = l10n.aspirationTargetDateHint);
      return;
    }
    final double? km = double.tryParse(_targetKm.text.trim());
    final int? focus = int.tryParse(_targetFocus.text.trim());
    final String letterText = _letter.text.trim();
    if (letterText.length > 200) {
      setState(() => _error = l10n.futureLetterTooLong);
      return;
    }
    final WorldPlace? place = _kind == AspirationKind.place ? _place : null;
    Navigator.of(context).pop(
      _AspirationDraft(
        kind: _kind,
        title: title,
        placeId: place?.id,
        countryCode: place?.countryCode,
        lat: place?.lat,
        lng: place?.lng,
        utcOffsetMinutes: place?.utcOffsetMinutes,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        targetDate: dateText.isEmpty ? null : dateText,
        targetKm: km,
        targetFocusMinutes: focus,
        letterBody: letterText.isEmpty ? null : letterText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasExistingLetter = widget.existing != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          widget.existing == null ? l10n.aspirationsAdd : l10n.aspirationEdit,
          style: AppTextStyles.sans(
            size: 16,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        AppSegmentedControl<AspirationKind>(
          value: _kind,
          expand: true,
          onChanged: (AspirationKind value) => setState(() {
            _kind = value;
            _error = null;
          }),
          options: <AspirationKind, String>{
            AspirationKind.place: l10n.aspirationKindPlace,
            AspirationKind.event: l10n.aspirationKindEvent,
          },
        ),
        const SizedBox(height: 14),
        if (_kind == AspirationKind.place) ...<Widget>[
          Text(
            l10n.aspirationPlaceLabel,
            style: AppTextStyles.sans(size: 11.5, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final WorldPlace place in widget.places)
                _PlaceChip(
                  label: place.name,
                  selected: _place?.id == place.id,
                  onTap: () => setState(() {
                    _place = place;
                    _customPlace.clear();
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 10),
          AppInput(
            key: const Key('aspiration-custom-place'),
            controller: _customPlace,
            placeholder: l10n.aspirationPlaceCustomHint,
            label: l10n.aspirationPlaceCustom,
            onChanged: (_) {
              if (_place != null) setState(() => _place = null);
            },
          ),
        ] else ...<Widget>[
          AppInput(
            key: const Key('aspiration-event-title'),
            controller: _eventTitle,
            placeholder: l10n.aspirationEventTitleHint,
            label: l10n.aspirationEventTitleLabel,
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
        const SizedBox(height: 12),
        AppInput(
          key: const Key('aspiration-target-date'),
          controller: _targetDate,
          placeholder: l10n.aspirationTargetDateHint,
          label: l10n.aspirationTargetDateLabel,
        ),
        const SizedBox(height: 12),
        if (_kind == AspirationKind.place)
          AppInput(
            key: const Key('aspiration-target-km'),
            controller: _targetKm,
            placeholder: '50',
            label: l10n.aspirationTargetKmLabel,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          )
        else
          AppInput(
            key: const Key('aspiration-target-focus'),
            controller: _targetFocus,
            placeholder: '600',
            label: l10n.aspirationTargetFocusLabel,
            keyboardType: TextInputType.number,
          ),
        const SizedBox(height: 12),
        AppInput(
          key: const Key('aspiration-note'),
          controller: _note,
          placeholder: l10n.aspirationNoteHint,
          label: l10n.aspirationNoteLabel,
          maxLines: 2,
        ),
        if (!hasExistingLetter) ...<Widget>[
          const SizedBox(height: 14),
          Text(
            l10n.aspirationFutureLetterLabel,
            style: AppTextStyles.sans(size: 11.5, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 6),
          AppInput(
            key: const Key('aspiration-future-letter'),
            controller: _letter,
            placeholder: l10n.aspirationFutureLetterHint,
            label: l10n.aspirationFutureLetterLabel,
            maxLines: 3,
            maxLength: 200,
          ),
        ],
        if (_error != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: AppTextStyles.sans(size: 11.5, color: tokens.danger),
          ),
        ],
        const SizedBox(height: 16),
        AppButton(
          key: const Key('aspiration-save'),
          label: l10n.aspirationSave,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _PlaceChip extends StatelessWidget {
  const _PlaceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? tokens.inkPrimary : tokens.bgElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? tokens.inkPrimary : tokens.hairline,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 11.5,
            color: selected ? tokens.bgSurface : tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
