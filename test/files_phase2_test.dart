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
  testWidgets('card view uses compact 178px full-width property cards', (tester) async {
    await pumpFiles(tester);

    final card = find.byKey(const Key('property-card-4'));
    await tester.ensureVisible(card);
    expect(card, findsOneWidget);
    expect(tester.getSize(card).height, 178);
    expect(find.text('رهن ۸ میلیارد · اجاره ۸۰ میلیون'), findsOneWidget);
  });

  testWidgets('files screen removes the redundant title panel and uses home-style listing plaques', (tester) async {
    await pumpFiles(tester);

    expect(find.text('پرونده املاک'), findsNothing);
    expect(find.text('جست‌وجو و مدیریت فایل‌ها'), findsNothing);
    final plaque = find.byKey(const Key('property-card-plaque-4'));
    await tester.ensureVisible(plaque);
    expect(plaque, findsOneWidget);
    expect(find.byKey(const Key('files-search')), findsOneWidget);
  });

  testWidgets('list view uses 54px property thumbnails and retains offer details', (tester) async {
    await pumpFiles(tester);

    await tester.tap(find.byIcon(Icons.view_list_rounded));
    await tester.pumpAndSettle();

    final row = find.byKey(const Key('property-list-row-4'));
    await tester.ensureVisible(row);
    expect(row, findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('property-thumbnail-4'))), const Size(54, 54));
    expect(find.textContaining('اجاره · رهن ۸ میلیارد'), findsOneWidget);
  });

  testWidgets('sort sheet uses glass styling and preserves existing sort values', (tester) async {
    await pumpFiles(tester);

    await tester.tap(find.byKey(const Key('files-sort')));
    await tester.pumpAndSettle();

    expect(find.text('مرتب‌سازی پرونده‌ها'), findsOneWidget);
    expect(find.text('آخرین ویرایش'), findsOneWidget);
    expect(find.byKey(const Key('files-sort-option-آخرین به‌روزرسانی')), findsOneWidget);

    await tester.tap(find.byKey(const Key('files-sort-option-آخرین به‌روزرسانی')));
    await tester.pumpAndSettle();

    expect(find.text('مرتب‌سازی: آخرین ویرایش'), findsOneWidget);
  });

  testWidgets('FILES Phase 2 has no overflow at 360/390px and 1.3 text scale', (tester) async {
    for (final width in [360.0, 390.0]) {
      await pumpFiles(tester, width: width, textScale: 1.3);
      expect(tester.takeException(), isNull,
        reason: 'Unexpected FILES Phase 2 layout exception at width $width and text scale 1.3');

      await tester.tap(find.byKey(const Key('files-sort')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
        reason: 'Sort sheet overflow at width $width and text scale 1.3');
      await tester.tap(find.byKey(const Key('files-sort-option-جدیدترین')));
      await tester.pumpAndSettle();
    }
  });
}
