import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';

void main() {
  testWidgets('old-property form keeps participation intent explicitly unknown', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('اداری / تجاری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کلنگی / مشارکت').last);
    await tester.pumpAndSettle();

    expect(find.text('مساحت زمین (مترمربع)'), findsOneWidget);
    expect(find.text('عرض بر (متر)'), findsOneWidget);
    expect(find.text('تمایل مالک به مشارکت'), findsOneWidget);
    expect(find.text('نامشخص', skipOffstage: false), findsOneWidget);
    expect(find.text('ثبت ملک کلنگی به‌معنی تمایل به مشارکت نیست؛ این گزینه باید جداگانه و صریح مشخص شود.'), findsOneWidget);
  });

  testWidgets('office form exposes ceiling height but not residential bedroom fields', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    expect(find.text('ارتفاع سقف (متر)'), findsOneWidget);
    expect(find.text('تعداد اتاق خواب'), findsNothing);
  });
}
