import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/assistant_screen.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  testWidgets('assistant preview clearly shows offline sandbox state', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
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
    expect(find.byKey(const Key('assistant-environment-status')), findsOneWidget);
    expect(find.text('محیط آزمایشی · آفلاین'), findsOneWidget);
    expect(find.text('اتصال غیرفعال'), findsOneWidget);
    expect(find.byKey(const Key('assistant-send-disabled')), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('assistant-send-disabled'))).onPressed, isNull);
  });

  testWidgets('suggestion only fills a local draft and does not send it', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    final suggestion = find.text('بررسی وضعیت پروژه');
    expect(suggestion, findsOneWidget);
    await tester.ensureVisible(suggestion);
    await tester.pumpAndSettle();
    await tester.tap(suggestion);
    await tester.pump();

    expect(find.text('بررسی وضعیت پروژه'), findsWidgets);
    expect(tester.widget<IconButton>(find.byKey(const Key('assistant-send-disabled'))).onPressed, isNull);
  });

  testWidgets('environment details state no real data or deployment access', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      locale: const Locale('fa'),
      home: const AssistantScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('assistant-info-button')));
    await tester.pumpAndSettle();

    expect(find.text('دسترسی به دیتابیس واقعی'), findsOneWidget);
    expect(find.text('ندارد'), findsOneWidget);
    expect(find.text('Merge و Deploy'), findsOneWidget);
    expect(find.text('غیرفعال'), findsWidgets);
  });
}
