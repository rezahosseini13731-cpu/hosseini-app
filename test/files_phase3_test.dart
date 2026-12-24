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


Future<void> scrollFilesTo(WidgetTester tester, Finder target) async {
  final filesScrollable = find.descendant(
    of: find.byKey(const Key('files-screen')),
    matching: find.byType(Scrollable),
  ).first;
  await tester.scrollUntilVisible(
    target,
    280,
    scrollable: filesScrollable,
    maxScrolls: 12,
  );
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

    await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
    await tester.tap(find.descendant(
      of: find.byKey(const Key('files-archive-toggle')),
      matching: find.text('بایگانی پیشنهادها'),
    ));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('files-archive-toggle')),
      ).selected,
      contains(true),
    );
    await scrollFilesTo(tester, find.byKey(const Key('files-advanced-filters')));
    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('files-status-option-فروخته‌شده')), findsOneWidget);
    expect(find.byKey(const Key('files-status-option-اجاره‌رفته')), findsOneWidget);
    expect(find.byKey(const Key('files-status-option-فعال')), findsNothing);
    expect(find.byKey(const Key('files-status-option-ناموجود')), findsNothing);
  });

  testWidgets('clear filters resets query and selections but preserves archive view', (tester) async {
    await pumpFilesPhase3(tester);
    final searchController = tester.widget<TextField>(find.byKey(const Key('files-search'))).controller!;

    await tester.enterText(find.byKey(const Key('files-search')), 'ونک');
    await tester.pumpAndSettle();
    final saleSegment = find.descendant(
      of: find.byKey(const Key('files-deal-filter')),
      matching: find.text('فروش'),
    );
    expect(saleSegment, findsOneWidget);
    await tester.tap(saleSegment);
    await tester.pumpAndSettle();
    await scrollFilesTo(tester, find.byKey(const Key('files-category-اداری')));
    await tester.tap(find.byKey(const Key('files-category-اداری')));
    await tester.pumpAndSettle();
    await scrollFilesTo(tester, find.byKey(const Key('files-sort')));
    await tester.tap(find.byKey(const Key('files-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-sort-option-متراژ')));
    await tester.pumpAndSettle();
    await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
    await tester.tap(find.text('بایگانی پیشنهادها'));
    await tester.pumpAndSettle();

    await scrollFilesTo(tester, find.byKey(const Key('files-clear-filters')));
    await tester.tap(find.byKey(const Key('files-clear-filters')));
    await tester.pumpAndSettle();

    expect(searchController.text, isEmpty);
    expect(find.text('مرتب‌سازی: متراژ'), findsNothing);
    expect(find.text('ونک'), findsNothing);
    // The deal selector is near the top. Drag the primary list directly back
    // instead of asking scrollUntilVisible to resolve a lazy child after reset.
    await tester.drag(find.byKey(const Key('files-screen')), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(tester.widget<SegmentedButton<String>>(find.byKey(const Key('files-deal-filter'))).selected,
      contains('همه معاملات'));
    expect(find.byKey(const Key('files-filter-type')), findsNothing);
    expect(find.byKey(const Key('files-filter-deal')), findsNothing);
    expect(find.byKey(const Key('files-filter-status')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('files-archive-toggle')));
    expect(
      tester.widget<SegmentedButton<bool>>(
        find.byKey(const Key('files-archive-toggle')),
      ).selected,
      contains(true),
    );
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
      await tester.ensureVisible(find.byKey(const Key('files-advanced-filters')));
      await tester.tap(find.byKey(const Key('files-advanced-filters')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
        reason: 'Advanced filter sheet overflowed at width $width');
      await tester.tap(find.byKey(const Key('files-filter-cancel')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('paused restore requires a choice and supports active, unavailable and archive destinations', (tester) async {
    final records = DemoRecords.instance;
    final original = records.properties.firstWhere((property) => property.id == 1);
    final originalOffer = records.offersFor(1).firstWhere((offer) => offer.deal == 'فروش');
    addTearDown(() {
      records.updateProperty(original);
      records.updateOffer(originalOffer);
    });
    records.updateProperty(original.copyWith(status: 'متوقف'));
    records.updateOffer(originalOffer.copyWith(status: 'متوقف'));

    await pumpFilesPhase3(tester);
    await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
    await tester.tap(find.text('بایگانی پیشنهادها'));
    await tester.pumpAndSettle();
    await scrollFilesTo(tester, find.byKey(const Key('property-restore-paused-1')));

    await tester.tap(find.byKey(const Key('property-restore-paused-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('paused-restore-dialog')), findsOneWidget);
    expect(find.byKey(const Key('paused-restore-option-فعال')), findsOneWidget);
    expect(find.byKey(const Key('paused-restore-option-ناموجود')), findsOneWidget);
    expect(find.byKey(const Key('paused-restore-option-بایگانی')), findsOneWidget);
    await tester.tap(find.byKey(const Key('paused-restore-cancel')));
    await tester.pumpAndSettle();
    expect(records.properties.firstWhere((property) => property.id == 1).status, 'متوقف');

    await tester.tap(find.byKey(const Key('property-restore-paused-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paused-restore-option-فعال')));
    await tester.pumpAndSettle();
    expect(records.properties.firstWhere((property) => property.id == 1).status, 'فعال');

    records.updateProperty(original.copyWith(status: 'متوقف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-restore-paused-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paused-restore-option-ناموجود')));
    await tester.pumpAndSettle();
    expect(records.properties.firstWhere((property) => property.id == 1).status, 'ناموجود');

    records.updateProperty(original.copyWith(status: 'متوقف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-restore-paused-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('paused-restore-option-بایگانی')));
    await tester.pumpAndSettle();
    expect(records.properties.firstWhere((property) => property.id == 1).status, 'بایگانی');
  });

  testWidgets('sold and rented properties do not expose a restore action', (tester) async {
    final records = DemoRecords.instance;
    final original = records.properties.firstWhere((property) => property.id == 1);
    final originalSale = records.offersFor(1).firstWhere((offer) => offer.deal == 'فروش');
    records.addOffer(propertyId: 1, deal: 'اجاره', price: 'رهن ۲ میلیارد · اجاره ۵۰ میلیون');
    final rentOffer = records.offersFor(1).firstWhere((offer) => offer.deal == 'اجاره');
    addTearDown(() {
      records.updateProperty(original);
      records.updateOffer(originalSale);
      records.updateOffer(rentOffer);
    });

    await pumpFilesPhase3(tester);
    await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
    for (final status in ['فروخته‌شده', 'اجاره‌رفته']) {
      records.updateProperty(original.copyWith(status: status));
      records.updateOffer(status == 'فروخته‌شده'
          ? originalSale.copyWith(status: 'فروخته‌شده')
          : rentOffer.copyWith(status: 'اجاره‌رفته'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('بایگانی پیشنهادها'));
      await tester.pumpAndSettle();
      await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
      expect(find.byKey(const Key('property-restore-paused-1')), findsNothing);
      expect(find.byKey(const Key('property-unarchive-1')), findsNothing);
      await tester.tap(find.text('فایل‌های فعال'));
      await tester.pumpAndSettle();
      await scrollFilesTo(tester, find.byKey(const Key('files-archive-toggle')));
    }
  });

  test('paused restore rejects invalid destinations and non-paused records', () {
    final records = DemoRecords.instance;
    final original = records.properties.firstWhere((property) => property.id == 1);
    addTearDown(() => records.updateProperty(original));
    records.updateProperty(original.copyWith(status: 'فعال'));

    expect(() => records.restorePausedProperty(1, 'فروخته‌شده'), throwsArgumentError);
    expect(() => records.restorePausedProperty(1, 'فعال'), throwsStateError);
  });

  testWidgets('archive list and status filter follow the selected offer status', (tester) async {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0,
        title: 'Archive filter independence test',
        type: 'اداری',
        neighborhood: 'ونک',
        size: '۱۲۰',
        status: 'فعال',
      ),
      deal: 'فروش',
      price: '۷۰ میلیارد تومان',
    );
    final property = records.properties.firstWhere(
      (item) => item.title == 'Archive filter independence test');
    final offer = records.offersFor(property.id).single;
    records.archiveOffer(offer.id);

    await pumpFilesPhase3(tester);
    await scrollFilesTo(tester, find.text('بایگانی پیشنهادها'));
    await tester.tap(find.text('بایگانی پیشنهادها'));
    await tester.pumpAndSettle();

    await scrollFilesTo(tester, find.text('Archive filter independence test'));
    expect(find.text('Archive filter independence test'), findsWidgets);

    await scrollFilesTo(tester, find.byKey(const Key('files-advanced-filters')));
    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-status-option-بایگانی')));
    await tester.tap(find.byKey(const Key('files-filter-apply')));
    await tester.pumpAndSettle();

    await scrollFilesTo(tester, find.text('Archive filter independence test'));
    expect(find.text('Archive filter independence test'), findsWidgets);
  });

}
