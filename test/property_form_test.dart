import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

Future<void> scrollFormTo(WidgetTester tester, Finder target) async {
  final scrollable = find.byType(Scrollable).last;
  await tester.dragUntilVisible(target, scrollable, const Offset(0, -260));
  await tester.pumpAndSettle();
}

Future<void> openPropertyForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const HosseiniApp(showLaunch: false));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('ثبت مورد جدید'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ثبت ملک'));
  await tester.pumpAndSettle();
}

Future<void> chooseCategoryAndReachSpecificDetails(
  WidgetTester tester, String category,
) async {
  await tester.tap(find.byKey(const Key('property-type')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(category).last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('property-deal')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('فروش').last);
  await tester.pumpAndSettle();

  await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
  await tester.tap(find.byKey(const Key('property-wizard-next')));
  await tester.pumpAndSettle();

  await tester.enterText(find.byKey(const Key('property-neighborhood')), 'ونک');
  await tester.enterText(find.byKey(const Key('property-size')), '۱۲۰');
  await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
  await tester.tap(find.byKey(const Key('property-wizard-next')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty property draft is rejected without creating a blank record', (tester) async {
    await openPropertyForm(tester);
    final draftsBefore = DemoRecords.instance.propertyDrafts.length;
    await tester.tap(find.byKey(const Key('property-save-draft')));
    await tester.pumpAndSettle();
    expect(DemoRecords.instance.propertyDrafts, hasLength(draftsBefore));
    expect(find.text('پیش‌نویس خالی ثبت نمی‌شود؛ ابتدا حداقل یک مشخصه وارد کنید.'), findsWidgets);
    expect(find.text('ثبت ملک جدید'), findsOneWidget);
  });

  testWidgets('property category and transaction are required in the first wizard step', (tester) async {
    await openPropertyForm(tester);
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    expect(find.text('این فیلد الزامی است.'), findsNWidgets(2));

    // Both category and transaction remain required; the display title is derived.
    expect(find.byKey(const Key('property-title')), findsNothing);
  });

  testWidgets('old-property form keeps participation intent explicitly unknown', (tester) async {
    await openPropertyForm(tester);
    await chooseCategoryAndReachSpecificDetails(tester, 'کلنگی');

    for (final label in [
      'مساحت زمین (مترمربع)',
      'عرض بر (متر)',
      'تمایل مالک به مشارکت',
    ]) {
      await scrollFormTo(tester, find.text(label));
      expect(find.text(label), findsOneWidget);
    }
    await scrollFormTo(tester, find.text('نامشخص'));
    expect(find.text('نامشخص'), findsWidgets);
    await scrollFormTo(tester, find.text('کلنگی بودن ملک به‌معنی تمایل مالک به مشارکت نیست؛ این موضوع مستقل و صریح ثبت می‌شود.'));
    expect(find.text('کلنگی بودن ملک به‌معنی تمایل مالک به مشارکت نیست؛ این موضوع مستقل و صریح ثبت می‌شود.'), findsOneWidget);
  });

  testWidgets('commercial form exposes commercial-only dimensions, not residential fields', (tester) async {
    await openPropertyForm(tester);
    await chooseCategoryAndReachSpecificDetails(tester, 'تجاری');

    for (final label in [
      'ارتفاع سقف اصلی (متر)',
      'ارتفاع مفید زیر سقف کاذب (متر)',
      'عرض دهنه (متر)',
    ]) {
      await scrollFormTo(tester, find.text(label));
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('تعداد اتاق'), findsNothing);
  });

  testWidgets('property type selector exposes all seven approved categories', (tester) async {
    await openPropertyForm(tester);
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    for (final category in ['اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی']) {
      expect(find.text(category), findsWidgets);
    }
  });
}
