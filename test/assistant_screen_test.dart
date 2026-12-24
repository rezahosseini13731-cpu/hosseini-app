import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/assistant_screen.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

bool _assistantHasText(WidgetTester tester, String value) =>
    tester.widgetList<SelectableText>(find.byType(SelectableText)).any(
      (widget) => widget.data?.contains(value) ?? false,
    );

void main() {
  testWidgets('assistant accepts a Persian message and displays a local result', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('HOSSEINI AI'), findsOneWidget);
    expect(find.text('دستیار محلی · داده‌های ساختگی'), findsOneWidget);
    final input = find.byKey(const Key('assistant-message-input'));
    await tester.enterText(input, 'ملک ۱۰۱ رو نشون بده');
    await tester.tap(find.byKey(const Key('assistant-send-button')));
    await tester.pumpAndSettle();

    expect(find.text('ملک ۱۰۱ رو نشون بده'), findsOneWidget);
    expect(_assistantHasText(tester, 'دفتر اداری آزمایشی ونک'), isTrue);
    expect(_assistantHasText(tester, 'اطلاعات واقعی دفتر نیستند'), isTrue);
  });

  testWidgets('suggestion fills the draft and send executes locally', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    final suggestion = find.text('قیمت هر متر ملک ۱۰۱ چقدره؟');
    await tester.ensureVisible(suggestion);
    await tester.tap(suggestion);
    await tester.pump();
    expect(find.text('قیمت هر متر ملک ۱۰۱ چقدره؟'), findsWidgets);

    await tester.tap(find.byKey(const Key('assistant-send-button')));
    await tester.pumpAndSettle();
    expect(_assistantHasText(tester, '300,000,000'), isTrue);
  });

  testWidgets('GitHub request offers a safe manual handoff', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('assistant-message-input')), 'اجرای تست گیتهاب');
    await tester.tap(find.byKey(const Key('assistant-send-button')));
    await tester.pumpAndSettle();

    expect(find.text('کپی لینک GitHub Actions'), findsOneWidget);
    expect(_assistantHasText(tester, 'توکن یا دسترسی مخفی ندارد'), isTrue);
  });

  testWidgets('environment details accurately disclose test boundaries', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('assistant-info-button')));
    await tester.pumpAndSettle();

    expect(find.text('نوع موتور'), findsOneWidget);
    expect(find.text('قواعد قطعی؛ نه مدل زبانی'), findsOneWidget);
    expect(find.text('اتصال به دیتابیس واقعی'), findsOneWidget);
    expect(find.text('ندارد'), findsWidgets);
  });
}
