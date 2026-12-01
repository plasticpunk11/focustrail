import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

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
const List<(String, String)> kPresetImages = <(String, String)>[
  ('武功山草甸', 'assets/images/route_wugongshan_1795256401142.jpg'),
  ('山谷秋林', 'assets/images/route_pilgrim_valley_1795256400874.jpg'),
  ('雪线砾石', 'assets/images/route_alpine_snow_1795256401267.jpg'),
  ('冷杉晨雾', 'assets/images/splash_mist_forest_1795256401111.jpg'),
];

/// 旅途照片 · 山野影集（对齐 `BaseModals.tsx` 的 `PhotoAlbumModal`）。
class PhotoAlbumModal extends ConsumerStatefulWidget {
  const PhotoAlbumModal({super.key});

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
  String _imageUrl = kPresetImages.first.$2;
  String? _selectedPhotoId;
  String? _error;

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
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<TripPhoto> photos =
        ref.watch(tripPhotosProvider).valueOrNull ?? const <TripPhoto>[];

    if (catalog == null) {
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
      title: '山野影集 (${photos.length})',
      subtitle: '旅途照片 · 记忆定格',
      onClose: _close,
      trailing: selected == null
          ? AppButton(
              label: _adding ? '返回影集' : '挂上新照片',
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        _fieldLabel('选择照片画面', tokens),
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
            for (int i = 0; i < kPresetImages.length; i += 1) ...<Widget>[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _imageUrl = kPresetImages[i].$2),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _imageUrl == kPresetImages[i].$2
                            ? tokens.inkPrimary
                            : tokens.hairline,
                        width: _imageUrl == kPresetImages[i].$2 ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          height: 44,
                          width: double.infinity,
                          child: Image.asset(
                            kPresetImages[i].$2,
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
                            kPresetImages[i].$1,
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
        _fieldLabel('关联路线', tokens),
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
                  _fieldLabel('地点标注', tokens),
                  const SizedBox(height: 6),
                  AppInput(
                    controller: _location,
                    placeholder: '例如：四姑娘山 · 长坪沟',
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
                  _fieldLabel('海拔 (m)', tokens),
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
        _fieldLabel('照片配文', tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _caption,
          placeholder: '写下这张照片背后的风景与时刻…',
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
          label: '挂到旅途照片',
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
    final DateTime? takenAt = DateTime.tryParse(photo.takenAt)?.toLocal();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              onTap: () => setState(() => _selectedPhotoId = null),
              child: Text(
                '← 返回照片列表',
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
                      '取下照片',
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
                          '${photo.elevationM == null ? '' : '${photo.elevationM!.round()}m · '}'
                          '${takenAt == null ? '' : '${takenAt.month}月${takenAt.day}日'}',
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
                          '所属路线：${route.name} →',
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
                  '还没有旅途照片',
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '点击右上角「挂上新照片」，收藏沿途定格的山野光影。',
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
      setState(() => _error = '请填写拍摄地点与照片配文');
      return;
    }
    final double? elevation = double.tryParse(_elevation.text.trim());
    setState(() {
      _saving = true;
      _error = null;
    });
    await ref
        .read(focusStoreProvider)
        .addTripPhoto(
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
    setState(() {
      _saving = false;
      _adding = false;
    });
  }

  Future<void> _delete(String id) async {
    await ref.read(focusStoreProvider).deleteTripPhoto(id);
    if (!mounted) return;
    setState(() => _selectedPhotoId = null);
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
