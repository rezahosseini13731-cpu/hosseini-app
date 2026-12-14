import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';

void main() {
  testWidgets('transaction type must be explicitly selected', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();

    expect(find.text('نوع معامله'), findsOneWidget);
    expect(find.text('این فیلد الزامی است.'), findsAtLeastNWidgets(1));
  });

  testWidgets('old-property form keeps participation intent explicitly unknown', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کلنگی').last);
    await tester.pumpAndSettle();

    expect(find.text('مساحت زمین (مترمربع)'), findsOneWidget);
    expect(find.text('عرض بر (متر)'), findsOneWidget);
    expect(find.text('تمایل مالک به مشارکت'), findsOneWidget);
    expect(find.text('نامشخص', skipOffstage: false), findsOneWidget);
    expect(find.text('ثبت ملک کلنگی به‌معنی تمایل به مشارکت نیست؛ این گزینه باید جداگانه و صریح مشخص شود.'), findsOneWidget);
  });

  testWidgets('commercial form exposes commercial-only dimensions, not residential fields', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تجاری').last);
    await tester.pumpAndSettle();
    expect(find.text('ارتفاع سقف اصلی (متر)'), findsOneWidget);
    expect(find.text('ارتفاع مفید زیر سقف کاذب (متر)'), findsOneWidget);
    expect(find.text('عرض دهنه (متر)'), findsOneWidget);
    expect(find.text('تعداد اتاق'), findsNothing);
  });

  testWidgets('property type selector exposes all seven approved categories', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    for (final category in ['اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی']) {
      expect(find.text(category), findsWidgets);
    }
  });
}
