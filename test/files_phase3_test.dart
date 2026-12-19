import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

Future<void> pumpFilesPhase3(WidgetTester tester, {double width = 400, double textScale = 1}) async {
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
  testWidgets('advanced filters are staged until Apply and discarded by Cancel', (tester) async {
    await pumpFilesPhase3(tester);

    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('files-status-option-ناموجود')), findsOneWidget);
    expect(find.byKey(const Key('files-status-option-فروخته‌شده')), findsNothing);

    await tester.tap(find.byKey(const Key('files-status-option-ناموجود')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('files-filter-cancel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('files-filter-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('ناموجود'), findsNothing);

    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-status-option-ناموجود')));
    await tester.tap(find.byKey(const Key('files-filter-apply')));
    await tester.pumpAndSettle();

    expect(find.text('ناموجود'), findsOneWidget);
  });

  testWidgets('archived filter options match archive context', (tester) async {
    await pumpFilesPhase3(tester);

    await tester.ensureVisible(find.byKey(const Key('files-archive-toggle')));
    await tester.tap(find.byKey(const Key('files-archive-toggle')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('files-advanced-filters')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('files-status-option-فروخته‌شده')), findsOneWidget);
    expect(find.byKey(const Key('files-status-option-اجاره‌رفته')), findsOneWidget);
    expect(find.byKey(const Key('files-status-option-فعال')), findsNothing);
    expect(find.byKey(const Key('files-status-option-ناموجود')), findsNothing);
  });

  testWidgets('clear filters resets query and selections but preserves archive view', (tester) async {
    await pumpFilesPhase3(tester);

    await tester.enterText(find.byKey(const Key('files-search')), 'ونک');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('فروش'),
      250,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.text('فروش'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('files-category-اداری')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.byKey(const Key('files-category-اداری')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('files-sort')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.byKey(const Key('files-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-sort-option-متراژ')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('files-archive-toggle')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.byKey(const Key('files-archive-toggle')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('files-clear-filters')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    await tester.tap(find.byKey(const Key('files-clear-filters')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('files-search')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    expect(tester.widget<TextField>(find.byKey(const Key('files-search'))).controller!.text, isEmpty);
    expect(find.text('مرتب‌سازی: متراژ'), findsNothing);
    expect(find.text('ونک'), findsNothing);
    expect(tester.widget<SegmentedButton<String>>(find.byKey(const Key('files-deal-filter'))).selected,
      contains('همه معاملات'));
    expect(find.byKey(const Key('files-filter-type')), findsNothing);
    expect(find.byKey(const Key('files-filter-deal')), findsNothing);
    expect(find.byKey(const Key('files-filter-status')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('files-archive-toggle')),
      300,
      scrollable: find.byKey(const Key('files-screen')),
    );
    expect(tester.widget<SegmentedButton<bool>>(find.byKey(const Key('files-archive-toggle'))).selected,
      contains(true));
  });

  testWidgets('clear filters does not leave stale text in the search field', (tester) async {
    await pumpFilesPhase3(tester);

    await tester.enterText(find.byKey(const Key('files-search')), 'جردن');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-filter-query-delete')));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byKey(const Key('files-search'))).controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('advanced filter sheet stays within narrow layouts', (tester) async {
    for (final width in [360.0, 390.0]) {
      await pumpFilesPhase3(tester, width: width, textScale: 1.3);
      await tester.scrollUntilVisible(
        find.byKey(const Key('files-advanced-filters')),
        300,
        scrollable: find.byKey(const Key('files-screen')),
      );
      await tester.tap(find.byKey(const Key('files-advanced-filters')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
        reason: 'Advanced filter sheet overflowed at width $width');
      await tester.tap(find.byKey(const Key('files-filter-cancel')));
      await tester.pumpAndSettle();
    }
  });
}
