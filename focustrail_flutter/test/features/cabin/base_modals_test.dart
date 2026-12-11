import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  Future<void> open(
    WidgetTester tester,
    AppHarness harness,
    AppOverlay overlay,
  ) async {
    harness.container.read(overlayControllerProvider.notifier).open(overlay);
    await tester.pumpAndSettle();
  }

  testWidgets('日记本：新建 → 落库 → 列表可见 → 删除', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(
      tester,
      harness,
      const BaseModalOverlay(kind: BaseModalKind.journal),
    );

    expect(find.text('山行日记 (3)'), findsOneWidget);

    await tester.tap(find.text('写一篇日记'));
    await tester.pumpAndSettle();

    // AppInput（ShadInput/ShadTextarea）内部统一走 EditableText。
    final Finder fields = find.byType(EditableText);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '测试日记 · 山脊黄昏');
    await tester.enterText(fields.at(1), '今天专注了两小时，风穿过林线的时候心很静。');

    await tester.ensureVisible(find.text('合上日记本并保存'));
    await tester.tap(find.text('合上日记本并保存'));
    await tester.pumpAndSettle();

    expect(find.text('山行日记 (4)'), findsOneWidget);
    expect(find.text('测试日记 · 山脊黄昏'), findsOneWidget);

    final List<JournalEntryRow> rows = await harness.db
        .select(harness.db.journalEntries)
        .get();
    expect(rows.length, 4);
    expect(
      rows.any((JournalEntryRow row) => row.title == '测试日记 · 山脊黄昏'),
      isTrue,
    );

    // 删除刚建的那篇（删除不可撤销，需在确认框中确认，见 A3-cabin-04）。
    await tester.tap(find.byIcon(LucideIcons.trash2).first);
    await tester.pumpAndSettle();
    expect(find.text('删除这篇随记？'), findsOneWidget);
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('山行日记 (3)'), findsOneWidget);
    final List<JournalEntryRow> after = await harness.db
        .select(harness.db.journalEntries)
        .get();
    expect(after.length, 3);
  });

  testWidgets('日记本：空标题/正文给出校验提示且不落库', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(
      tester,
      harness,
      const BaseModalOverlay(kind: BaseModalKind.journal),
    );
    await tester.tap(find.text('写一篇日记'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('合上日记本并保存'));
    await tester.tap(find.text('合上日记本并保存'));
    await tester.pumpAndSettle();

    expect(find.text('请填写日记标题和正文内容'), findsOneWidget);
    final List<JournalEntryRow> rows = await harness.db
        .select(harness.db.journalEntries)
        .get();
    expect(rows.length, 3);
  });

  testWidgets('影集：预设图新增 → 落库 → 大图删除', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(
      tester,
      harness,
      const BaseModalOverlay(kind: BaseModalKind.photo),
    );

    expect(find.text('山野影集 (4)'), findsOneWidget);
    await tester.tap(find.text('挂上新照片'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(EditableText);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), '川西 · 测试山谷');
    await tester.enterText(fields.at(1), '3400');
    await tester.enterText(fields.at(2), '测试照片配文，记录晨雾中的山脊。');

    await tester.ensureVisible(find.text('挂到旅途照片'));
    await tester.tap(find.text('挂到旅途照片'));
    await tester.pumpAndSettle();

    expect(find.text('山野影集 (5)'), findsOneWidget);
    expect(find.text('测试照片配文，记录晨雾中的山脊。'), findsOneWidget);

    final List<TripPhotoRow> rows = await harness.db
        .select(harness.db.tripPhotos)
        .get();
    expect(rows.length, 5);
    final TripPhotoRow created = rows.firstWhere(
      (TripPhotoRow row) => row.caption.startsWith('测试照片配文'),
    );
    expect(created.locationLabel, '川西 · 测试山谷');
    expect(created.elevationM, 3400);
    expect(created.imageUrl, startsWith('assets/images/'));

    await tester.tap(find.text('测试照片配文，记录晨雾中的山脊。'));
    await tester.pumpAndSettle();
    expect(find.text('取下照片'), findsOneWidget);
    await tester.tap(find.text('取下照片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();

    expect(find.text('山野影集 (4)'), findsOneWidget);
  });

  testWidgets('基地手账：昵称修改即时持久化', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      locale: AppLocalePref.zh,
    );
    await open(
      tester,
      harness,
      const BaseModalOverlay(kind: BaseModalKind.handbook),
    );

    expect(find.text('山行者的基地'), findsWidgets);
    expect(find.text('Lv.2 · 山脊基地'), findsOneWidget);
    expect(find.text('壁炉 Lv.2'), findsOneWidget);
    expect(find.text('当前昼夜：白昼'), findsOneWidget);
    expect(find.text('卧室场景保持固定白天'), findsOneWidget);
    expect(find.text('每完成 2 条或 5 条徒步路线，基地将解锁更高阶的室内陈设'), findsNothing);

    await tester.tap(find.byIcon(LucideIcons.penLine));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '雪线行者');
    await tester.tap(find.byIcon(LucideIcons.check));
    await tester.pumpAndSettle();

    final UserSettings saved = await SettingsRepository(harness.db).get();
    expect(saved.nickname, '雪线行者');
    // 重设计后默认浅色主题（UserSettings.defaults）。
    expect(saved.theme, AppThemeMode.light);
    expect(find.text('雪线行者的基地'), findsWidgets);
  });
}
