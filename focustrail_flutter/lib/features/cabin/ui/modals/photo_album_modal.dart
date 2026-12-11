import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/feedback/toast.dart';
import '../../../../core/overlay/app_confirm.dart';
import '../../../../core/overlay/overlay_controller.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_select.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../../../core/widgets/fullscreen_page.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trip_photo.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/cabin_mutations.dart';

/// 表单校验错误文案颜色：来自主题 destructive，保持单一主题来源。
Color _formErrorColor(BuildContext context) =>
    ShadTheme.of(context).colorScheme.destructive;

/// 模态表单字段标签（原 ModalFieldLabel 的排版）。
Widget _fieldLabel(String text, DesignTokens tokens) => Text(
  text,
  style: AppTextStyles.sans(
    size: 12,
    weight: FontWeight.w500,
    color: tokens.inkMuted,
  ),
);

/// 影集可选预设图（移动端不做本地上传，见附录 A）。
///
/// 路径是**持久化值**（写入 `trip_photos.image_url`），展示标签走 ARB。
const List<String> kPresetImagePaths = <String>[
  'assets/images/route_wugongshan_1795256401142.jpg',
  'assets/images/route_pilgrim_valley_1795256400874.jpg',
  'assets/images/route_alpine_snow_1795256401267.jpg',
  'assets/images/splash_mist_forest_1795256401111.jpg',
];

/// 预设图展示标签，顺序与 [kPresetImagePaths] 一致。
String _presetImageLabel(AppLocalizations l10n, int index) => switch (index) {
  0 => l10n.cabinPhotoPresetMeadow,
  1 => l10n.cabinPhotoPresetValley,
  2 => l10n.cabinPhotoPresetSnowline,
  _ => l10n.cabinPhotoPresetFir,
};

/// 旅途照片 · 山野影集（对齐 `BaseModals.tsx` 的 `PhotoAlbumModal`）。
class PhotoAlbumModal extends ConsumerStatefulWidget {
  const PhotoAlbumModal({super.key, this.initialPhotoId});

  /// 可选：从基地最近照片直接打开对应详情。
  final String? initialPhotoId;

  @override
  ConsumerState<PhotoAlbumModal> createState() => _PhotoAlbumModalState();
}

class _PhotoAlbumModalState extends ConsumerState<PhotoAlbumModal> {
  final TextEditingController _location = TextEditingController();
  final TextEditingController _elevation = TextEditingController();
  final TextEditingController _caption = TextEditingController();
  bool _adding = false;
  bool _saving = false;
  String? _routeId;
  String _imageUrl = kPresetImagePaths.first;
  String? _selectedPhotoId;
  String? _error;
  bool _initialPhotoResolved = false;

  void _resolveInitialPhoto(AsyncValue<List<TripPhoto>> photosAsync) {
    if (_initialPhotoResolved || widget.initialPhotoId == null) return;
    final List<TripPhoto>? photos = photosAsync.valueOrNull;
    if (photos == null && !photosAsync.hasError) return;
    _initialPhotoResolved = true;
    final String id = widget.initialPhotoId!;
    if ((photos ?? const <TripPhoto>[]).any(
      (TripPhoto photo) => photo.id == id,
    )) {
      _selectedPhotoId = id;
    }
  }

  @override
  void dispose() {
    _location.dispose();
    _elevation.dispose();
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final AsyncValue<List<TripPhoto>> photosAsync = ref.watch(
      tripPhotosProvider,
    );
    _resolveInitialPhoto(photosAsync);
    final List<TripPhoto> photos =
        photosAsync.valueOrNull ?? const <TripPhoto>[];

    if (catalog == null || catalog.routes.isEmpty) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }
    _routeId ??= catalog.routes.first.id;

    TripPhoto? selected;
    if (_selectedPhotoId != null) {
      for (final TripPhoto photo in photos) {
        if (photo.id == _selectedPhotoId) {
          selected = photo;
          break;
        }
      }
    }

    return FullscreenPage(
      title: l10n.cabinPhotoTitleCount(photos.length),
      subtitle: l10n.cabinPhotoSubtitle,
      onClose: _close,
      trailing: selected == null
          ? AppButton(
              label: _adding
                  ? l10n.cabinPhotoBackToAlbum
                  : l10n.cabinPhotoAddNew,
              variant: AppButtonVariant.outline,
              height: 40,
              icon: Icon(
                _adding ? LucideIcons.arrowLeft : LucideIcons.imagePlus,
                size: 14,
              ),
              onPressed: () => setState(() {
                _adding = !_adding;
                _error = null;
              }),
            )
          : null,
      child: _adding && selected == null
          ? _buildAddForm(catalog)
          : selected != null
          ? _buildDetail(selected, catalog, tokens)
          : _buildGrid(photos, tokens),
    );
  }

  Widget _buildAddForm(TrailCatalog catalog) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        _fieldLabel(l10n.cabinFieldPhotoScene, tokens),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 176,
            width: double.infinity,
            child: Image.asset(
              _imageUrl,
              fit: BoxFit.cover,
              cacheWidth: 700,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stack) =>
                      ColoredBox(color: tokens.bgElevated),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            for (int i = 0; i < kPresetImagePaths.length; i += 1) ...<Widget>[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _imageUrl = kPresetImagePaths[i]),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _imageUrl == kPresetImagePaths[i]
                            ? tokens.inkPrimary
                            : tokens.hairline,
                        width: _imageUrl == kPresetImagePaths[i] ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          height: 44,
                          width: double.infinity,
                          child: Image.asset(
                            kPresetImagePaths[i],
                            fit: BoxFit.cover,
                            cacheWidth: 200,
                            errorBuilder:
                                (
                                  BuildContext context,
                                  Object error,
                                  StackTrace? stack,
                                ) => ColoredBox(color: tokens.bgElevated),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            _presetImageLabel(l10n, i),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 10,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        _fieldLabel(l10n.cabinFieldRoute, tokens),
        const SizedBox(height: 6),
        AppSelect<String>(
          initialValue: _routeId,
          options: <String, String>{
            for (final Route route in catalog.routes) route.id: route.name,
          },
          onChanged: (String value) => setState(() => _routeId = value),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _fieldLabel(l10n.cabinFieldLocation, tokens),
                  const SizedBox(height: 6),
                  AppInput(
                    controller: _location,
                    placeholder: l10n.cabinPhotoLocationPlaceholder,
                    maxLength: 28,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _fieldLabel(l10n.cabinFieldElevation, tokens),
                  const SizedBox(height: 6),
                  AppInput(
                    controller: _elevation,
                    placeholder: '3400',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _fieldLabel(l10n.cabinFieldCaption, tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _caption,
          placeholder: l10n.cabinPhotoCaptionPlaceholder,
          maxLength: 180,
          maxLines: 3,
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: AppTextStyles.sans(
              size: 12,
              color: _formErrorColor(context),
            ),
          ),
        ],
        const SizedBox(height: 20),
        AppButton(
          label: l10n.cabinPhotoSave,
          expand: true,
          isBusy: _saving,
          onPressed: _save,
        ),
      ],
    );
  }

  Widget _buildDetail(
    TripPhoto photo,
    TrailCatalog catalog,
    DesignTokens tokens,
  ) {
    final Route? route = catalog.routeById(photo.routeId);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              onTap: () => setState(() => _selectedPhotoId = null),
              child: Text(
                l10n.cabinPhotoBackToList,
                style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _delete(photo.id),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(LucideIcons.trash2, size: 14, color: tokens.inkMuted),
                    const SizedBox(width: 5),
                    Text(
                      l10n.cabinPhotoRemove,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                height: 260,
                width: double.infinity,
                child: Image.asset(
                  photo.imageUrl,
                  fit: BoxFit.cover,
                  cacheWidth: 800,
                  errorBuilder:
                      (BuildContext context, Object error, StackTrace? stack) =>
                          ColoredBox(color: tokens.bgElevated),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.mapPin,
                          size: 12,
                          color: tokens.inkMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            photo.locationLabel,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                        ),
                        Text(
                          _elevationDateLabel(l10n, photo),
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      photo.caption,
                      style: AppTextStyles.sans(
                        size: 14,
                        height: 1.6,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    if (route != null) ...<Widget>[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          _close();
                          ref
                              .read(overlayControllerProvider.notifier)
                              .open(RouteDetailOverlay(routeId: route.id));
                        },
                        child: Text(
                          l10n.cabinPhotoRouteLink(route.name),
                          style: AppTextStyles.sans(
                            size: 12,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(List<TripPhoto> photos, DesignTokens tokens) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (photos.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: <Widget>[
                Icon(LucideIcons.camera, size: 26, color: tokens.inkMuted),
                const SizedBox(height: 8),
                Text(
                  l10n.cabinPhotoEmptyTitle,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.cabinPhotoEmptyBody,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final List<List<TripPhoto>> rows = <List<TripPhoto>>[];
    for (int i = 0; i < photos.length; i += 2) {
      rows.add(
        photos.sublist(i, i + 2 > photos.length ? photos.length : i + 2),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        for (final List<TripPhoto> row in rows) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < row.length; i += 1) ...<Widget>[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _PhotoTile(
                    photo: row[i],
                    tokens: tokens,
                    onTap: () => setState(() => _selectedPhotoId = row[i].id),
                  ),
                ),
              ],
              if (row.length == 1) const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _save() async {
    final String caption = _caption.text.trim();
    final String location = _location.text.trim();
    if (caption.isEmpty || location.isEmpty) {
      setState(
        () => _error = AppLocalizations.of(context).cabinPhotoValidation,
      );
      return;
    }
    final double? elevation = double.tryParse(_elevation.text.trim());
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(cabinMutationsProvider)
          .addPhoto(
            routeId: _routeId!,
            imageUrl: _imageUrl,
            caption: caption,
            locationLabel: location,
            elevationM: elevation != null && elevation > 0 ? elevation : null,
          );
      if (!mounted) return;
      _location.clear();
      _elevation.clear();
      _caption.clear();
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = AppLocalizations.of(context).commonSaveFailed;
      });
    } finally {
      // 无论成败都要复位 busy（A3-cabin-01）。
      if (mounted) {
        setState(() {
          _saving = false;
          _adding = false;
        });
      }
    }
  }

  Future<void> _delete(String id) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 删除不可撤销：先确认（A3-cabin-04）。
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.cabinDeletePhotoTitle,
      message: l10n.cabinDeletePhotoMessage,
      confirmLabel: l10n.commonDelete,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(cabinMutationsProvider).deletePhoto(id);
      if (!mounted) return;
      setState(() => _selectedPhotoId = null);
    } on Object {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.commonDeleteFailed,
        destructive: true,
      );
    }
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<BaseModalOverlay>();
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.tokens,
    required this.onTap,
  });

  final TripPhoto photo;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 120,
              width: double.infinity,
              child: Image.asset(
                photo.imageUrl,
                fit: BoxFit.cover,
                cacheWidth: 400,
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stack) =>
                        ColoredBox(color: tokens.bgElevated),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    photo.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 12,
                      height: 1.35,
                      weight: FontWeight.w500,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    photo.locationLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 拍摄信息：`3400m · 11月2日`；缺项时只保留有值的一段。
String _elevationDateLabel(AppLocalizations l10n, TripPhoto photo) {
  final String elevation = photo.elevationM == null
      ? ''
      : l10n.cabinPhotoElevation(photo.elevationM!.round());
  final DateTime? takenAt = DateTime.tryParse(photo.takenAt)?.toLocal();
  final String date = takenAt == null ? '' : l10n.cabinPhotoMonthDay(takenAt);
  if (elevation.isEmpty) return date;
  return l10n.cabinPhotoElevationDate(elevation, date);
}
