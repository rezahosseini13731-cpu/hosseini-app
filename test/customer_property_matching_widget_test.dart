import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/matching/matching_widgets.dart';
import 'package:hosseini_app/app/screens/customer_flows.dart';

void main() {
  testWidgets('customer need results open the canonical property record',
      (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const personId = 1;
    final need = CustomerRecords.instance.addNeed(
      personId,
      deal: 'فروش',
      propertyType: 'اداری',
      areas: 'ونک',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CustomerNeedMatchingSection(personId: personId, need: need),
      ),
    ));
    await tester.tap(find.text('املاک منطبق با این درخواست'));
    await tester.pumpAndSettle();

    expect(find.text('دفتر اداری نوساز'), findsOneWidget);
    await tester.tap(find.text('دفتر اداری نوساز'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('فروش · ۱۲۵ میلیارد تومان'));
    await tester.pumpAndSettle();
    expect(find.text('جزئیات ملک'), findsOneWidget);
  });

  testWidgets('property match results open the canonical person record',
      (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const personId = 1;
    final need = CustomerRecords.instance.addNeed(
      personId,
      deal: 'فروش',
      propertyType: 'اداری',
      areas: 'ونک',
    );

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PropertyMatchingSection(propertyId: 1)),
    ));
    await tester.tap(find.text('مشتریان منطبق با این فایل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مشتری نمونه اول'));
    await tester.pumpAndSettle();

    final before = CustomerRecords.instance.historyFor(personId).length;
    await tester.tap(find.text('نیاز شماره ' + need.id.toString() + ' · فروش'));
    await tester.pumpAndSettle();

    expect(find.text('پرونده شخص'), findsOneWidget);
    expect(CustomerRecords.instance.historyFor(personId), hasLength(before));
  });

  testWidgets('archived customers are not shown as active property suggestions',
      (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    CustomerRecords.instance.updateStage(1, 'بدون نتیجه / بایگانی');
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PropertyMatchingSection(propertyId: 1)),
    ));
    await tester.tap(find.text('مشتریان منطبق با این فایل'));
    await tester.pumpAndSettle();

    expect(find.text('مشتری نمونه اول'), findsNothing);
    expect(find.textContaining('مورد منطبق یا نیازمند بررسی پیدا نشد'), findsOneWidget);
    CustomerRecords.instance.updateStage(1, 'مشتری جدید');
  });
}
