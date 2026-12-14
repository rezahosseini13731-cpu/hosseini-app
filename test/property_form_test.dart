import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';

Future<void> scrollFormTo(WidgetTester tester, Finder target) async {
  final form = find.byType(Form).last;
  final formList = find.descendant(
    of: form,
    matching: find.byType(ListView),
  );
  final scrollable = find.ancestor(
    of: formList,
    matching: find.byType(Scrollable),
  ).first;
  await tester.scrollUntilVisible(target, 250, scrollable: scrollable);
}

Future<void> openPropertyForm(WidgetTester tester) async {
  await tester.pumpWidget(const HosseiniApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('ایجاد مورد جدید'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ثبت ملک'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('transaction type must be explicitly selected', (tester) async {
    await openPropertyForm(tester);
    await scrollFormTo(tester, find.byKey(const Key('property-save')));
    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();

    await scrollFormTo(tester, find.byKey(const Key('property-type')));
    expect(find.text('دسته‌بندی نوع ملک'), findsOneWidget);
    expect(find.text('این فیلد الزامی است.'), findsAtLeastNWidgets(1));

    await scrollFormTo(tester, find.byKey(const Key('property-deal')));
    expect(find.text('نوع معامله'), findsOneWidget);
    expect(find.text('این فیلد الزامی است.'), findsAtLeastNWidgets(2));
  });

  testWidgets('old-property form keeps participation intent explicitly unknown', (tester) async {
    await openPropertyForm(tester);
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کلنگی').last);
    await tester.pumpAndSettle();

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
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تجاری').last);
    await tester.pumpAndSettle();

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
