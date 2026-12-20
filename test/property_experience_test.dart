import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('property creation and edits maintain explicit prototype timestamps', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0,
        title: 'Timestamp test property',
        type: 'اداری',
        neighborhood: 'ونک',
        size: '۱۲۰',
        status: 'فعال',
      ),
      deal: 'فروش',
      price: '۷۰ میلیارد تومان',
    );
    final property = records.properties.first;
    expect(property.createdAt, isNotNull);
    expect(property.updatedAt, isNotNull);
    final createdAt = property.createdAt;
    records.updateProperty(property.copyWith(title: 'Timestamp test property edited'));
    final updated = records.properties.firstWhere((item) => item.id == property.id);
    expect(updated.createdAt, createdAt);
    expect(updated.updatedAt, isNotNull);
    expect(updated.title, 'Timestamp test property edited');
  });

  test('offer has its own append-only prototype history', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0,
        title: 'Offer history test property',
        type: 'اداری',
        neighborhood: 'جردن',
        size: '۱۱۰',
        status: 'فعال',
      ),
      deal: 'فروش',
      price: '۶۵ میلیارد تومان',
    );
    final property = records.properties.first;
    final offer = records.offersFor(property.id).single;
    expect(records.offerHistoryFor(offer.id), hasLength(1));
    records.updateOffer(offer.copyWith(price: '۶۷ میلیارد تومان'));
    final history = records.offerHistoryFor(offer.id);
    expect(history, hasLength(2));
    expect(history.first.action, 'پیشنهاد ویرایش شد');
    expect(history.first.detail, contains('۶۵ میلیارد تومان'));
    expect(history.first.detail, contains('۶۷ میلیارد تومان'));
  });
  testWidgets('horizontal swipe outside the hero navigates within the current property list', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: PropertyDetailScreen(id: 1, propertyIds: const [1, 2]),
    ));
    await tester.pumpAndSettle();
    expect(find.text('دفتر اداری نوساز'), findsWidgets);

    final footer = find.text('پرونده نمایشی؛ هنوز به اطلاعات سرور متصل نیست.');
    await tester.drag(find.byKey(const Key('property-detail-screen')), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(footer, findsOneWidget);
    final swipeStart = tester.getCenter(footer);
    await tester.flingFrom(swipeStart, const Offset(-520, 0), 1800);
    await tester.pumpAndSettle();
    expect(find.text('واحد اداری بازسازی‌شده'), findsWidgets);

    final reverseFooter = find.text('پرونده نمایشی؛ هنوز به اطلاعات سرور متصل نیست.');
    await tester.drag(find.byKey(const Key('property-detail-screen')), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(reverseFooter, findsOneWidget);
    await tester.flingFrom(tester.getCenter(reverseFooter), const Offset(520, 0), 1800);
    await tester.pumpAndSettle();
    expect(find.text('دفتر اداری نوساز'), findsWidgets);
  });


  testWidgets('offer archive status filter uses the offer status, not property status', (tester) async {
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

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PropertiesScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بایگانی پیشنهادها'));
    await tester.pumpAndSettle();
    final filesScrollable = find.descendant(
      of: find.byKey(const Key('files-screen')),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Archive filter independence test'),
      280,
      scrollable: filesScrollable,
      maxScrolls: 12,
    );
    await tester.pumpAndSettle();
    expect(find.text('Archive filter independence test'), findsWidgets);

    await tester.scrollUntilVisible(
      find.byKey(const Key('files-advanced-filters')),
      280,
      scrollable: filesScrollable,
      maxScrolls: 12,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-advanced-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('files-status-option-بایگانی')));
    await tester.tap(find.byKey(const Key('files-filter-apply')));
    await tester.pumpAndSettle();

    expect(find.text('Archive filter independence test'), findsWidgets);
  });

}
