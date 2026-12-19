import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

Future<void> pumpFiles(WidgetTester tester, {double width = 400, double textScale = 1}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: HosseiniTheme.light,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 900),
        textScaler: TextScaler.linear(textScale),
      ),
      child: const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PropertiesScreen()),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Files Phase 1 renders the compact header, search and eight category tiles', (tester) async {
    await pumpFiles(tester);

    expect(find.text('پرونده املاک'), findsOneWidget);
    expect(find.text('جست‌وجو و مدیریت فایل‌ها'), findsOneWidget);
    expect(find.byKey(const Key('files-search')), findsOneWidget);
    expect(find.byKey(const Key('files-deal-filter')), findsOneWidget);
    expect(find.byKey(const Key('files-category-grid')), findsOneWidget);

    for (final category in [
      'همه', 'اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی',
    ]) {
      expect(find.byKey(Key('files-category-$category')), findsOneWidget);
    }

    final grid = tester.widget<GridView>(find.byKey(const Key('files-category-grid')));
    final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 4);
    expect(delegate.crossAxisSpacing, 8);
    expect(delegate.mainAxisSpacing, 8);
    expect(delegate.mainAxisExtent, 62);
    expect(tester.getSize(find.byKey(const Key('files-search'))).height, 44);
    expect(tester.getSize(find.byKey(const Key('files-deal-filter'))).height, 36);
    expect(tester.getSize(find.byKey(const Key('files-category-همه'))).height, 62);
  });

  testWidgets('category selection and search chips remain interactive', (tester) async {
    await pumpFiles(tester);

    await tester.tap(find.byKey(const Key('files-category-مسکونی')));
    await tester.pumpAndSettle();
    expect(find.text('فایل‌های فعال مسکونی'), findsOneWidget);

    await tester.tap(find.byKey(const Key('files-category-همه')));
    await tester.pumpAndSettle();
    expect(find.text('نتایج فایل‌های فعال'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('files-search')), 'ونک');
    await tester.pumpAndSettle();
    expect(find.text('جست‌وجو: ونک'), findsOneWidget);
    await tester.tap(find.byTooltip('پاک‌کردن جست‌وجو'));
    await tester.pumpAndSettle();
    expect(find.text('جست‌وجو: ونک'), findsNothing);
  });

  testWidgets('archive mode is represented by a removable active filter chip', (tester) async {
    await pumpFiles(tester);

    final archiveToggle = find.byKey(const Key('files-archive-toggle'));
    await tester.ensureVisible(archiveToggle);
    await tester.tap(find.text('بایگانی همه املاک'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('files-filter-archive')), findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byKey(const Key('files-filter-archive')),
      matching: find.byIcon(Icons.cancel),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('files-filter-archive')), findsNothing);
    final toggle = tester.widget<SegmentedButton<bool>>(archiveToggle);
    expect(toggle.selected, {false});
  });

  testWidgets('archive toggle preserves the selected category', (tester) async {
    await pumpFiles(tester);

    await tester.tap(find.byKey(const Key('files-category-مسکونی')));
    await tester.pumpAndSettle();

    final archiveToggle = find.byKey(const Key('files-archive-toggle'));
    await tester.ensureVisible(archiveToggle);
    await tester.tap(find.text('بایگانی همه املاک'));
    await tester.pumpAndSettle();

    expect(find.text('بایگانی مسکونی'), findsOneWidget);
    expect(tester.widget<SegmentedButton<bool>>(archiveToggle).selected, {true});

    await tester.ensureVisible(find.byKey(const Key('files-filter-archive')));
    await tester.tap(find.descendant(
      of: find.byKey(const Key('files-filter-archive')),
      matching: find.byIcon(Icons.cancel),
    ));
    await tester.pumpAndSettle();

    expect(find.text('فایل‌های فعال مسکونی'), findsOneWidget);
  });

  testWidgets('Files Phase 1 has no layout overflow at 360/390px and 1.3 text scale', (tester) async {
    for (final width in [360.0, 390.0]) {
      await pumpFiles(tester, width: width, textScale: 1.3);
      expect(tester.takeException(), isNull,
        reason: 'Unexpected Files layout exception at width $width and text scale 1.3');
    }
  });
}
