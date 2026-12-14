import 'package:flutter/material.dart' show Form, Key, Localizations, MaterialLocalizations, Scaffold, ListView, Scrollable;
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

void main() {
  testWidgets('Persian Material localizations are available', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(context).languageCode, 'fa');
    expect(MaterialLocalizations.of(context), isA<MaterialLocalizations>());
  });

  testWidgets('dashboard renders the HOSSEINI UI foundation', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    expect(find.text('روز کاری خوبی داشته باشید'), findsOneWidget);
    expect(find.text('نمای کلی'), findsOneWidget);
  });

  testWidgets('primary navigation opens the properties screen', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('املاک'));
    await tester.pumpAndSettle();
    expect(find.text('پرونده املاک'), findsOneWidget);
  });

  testWidgets('property form validates and adds an in-memory record', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    await scrollFormTo(tester, find.byKey(const Key('property-save')));
    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();

    await scrollFormTo(tester, find.byKey(const Key('property-title')));
    expect(find.text('این فیلد الزامی است.'), findsAtLeastNWidgets(1));
    await tester.enterText(find.byKey(const Key('property-title')), 'دفتر تست UI');
    await scrollFormTo(tester, find.byKey(const Key('property-neighborhood')));
    await tester.enterText(find.byKey(const Key('property-neighborhood')), 'ونک');
    await scrollFormTo(tester, find.byKey(const Key('property-size')));
    await tester.enterText(find.byKey(const Key('property-size')), '۱۲۰');
    await scrollFormTo(tester, find.byKey(const Key('property-price')));
    await tester.enterText(find.byKey(const Key('property-price')), 'قیمت توافقی');
    await scrollFormTo(tester, find.byKey(const Key('property-type')));
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اداری').last);
    await tester.pumpAndSettle();

    await scrollFormTo(tester, find.byKey(const Key('property-deal')));
    await tester.tap(find.byKey(const Key('property-deal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فروش').last);
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-save')));
    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();
    expect(find.text('دفتر تست UI'), findsOneWidget);
  });

  testWidgets('person form supports both owner and customer roles', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ایجاد مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت شخص یا مشتری'));
    await tester.pumpAndSettle();
    expect(find.text('ثبت شخص جدید'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('person-name')), 'شخص تست UI');
    await tester.enterText(find.byKey(const Key('person-phone')), '09120000004');
    await tester.tap(find.text('مالک'));
    await tester.tap(find.text('مشتری'));
    await tester.tap(find.byKey(const Key('person-save')));
    await tester.pumpAndSettle();
    expect(find.text('شخص تست UI'), findsOneWidget);
  });

  testWidgets('assistant entry opens the assistant placeholder', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('دستیار هوشمند'));
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });
}
